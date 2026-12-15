# V6: radiograph annotation round-trip on FracAtlas.
#
# Data: FracAtlas (Abedeen et al. 2023, Scientific Data 10:521,
# doi:10.1038/s41597-023-02432-4; figshare 22363012 v7), CC BY 4.0.
# 4,083 musculoskeletal radiographs (JPG) with fracture boxes and polygons in
# four formats: COCO JSON, VGG JSON, Pascal VOC XML and YOLO txt.
#
# Checks: read_annotations() reads all four formats; every COCO box has a
# counterpart in the other formats (coordinate difference in px, IoU via
# box_iou()); detection_metrics() of YOLO boxes (score 1) against COCO boxes
# must be perfect; read_radiograph() on a sample of JPGs.
#
# Set FRX_FRACATLAS_DIR to the folder holding FracAtlas.zip, then
#   Rscript validation/v6-fracatlas-annotations.R
# The archive is extracted to a temporary folder under /data/tmp (or
# FRX_TMP) that is removed afterwards. Only numbers are written.
devtools::load_all("/data/GitHub/CTTIR/public/fracimagR", quiet = TRUE)
# (library(fracimagR) once the package is installed)

dir <- Sys.getenv("FRX_FRACATLAS_DIR")
zip <- file.path(dir, "FracAtlas.zip")
if (!nzchar(dir) || !file.exists(zip)) {
  message("FRX_FRACATLAS_DIR not set or FracAtlas.zip missing: skipping V6.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tmp <- tempfile("v6_", tmpdir = Sys.getenv("FRX_TMP", "/data/tmp"))
dir.create(tmp, recursive = TRUE)
# on.exit() does not run at top level of a script: use an exit finalizer
reg.finalizer(environment(), function(e) unlink(tmp, recursive = TRUE), onexit = TRUE)
t0 <- Sys.time()
utils::unzip(zip, exdir = tmp)
root <- file.path(tmp, "FracAtlas")
ann <- file.path(root, "Annotations")

res <- list()
add <- function(metric, value, note = "") {
  res[[length(res) + 1L]] <<- data.frame(metric = metric, value = value, note = note)
}

coco <- read_annotations(file.path(ann, "COCO JSON", "COCO_fracture_masks.json"))
vgg <- read_annotations(file.path(ann, "VGG JSON", "VGG_fracture_masks.json"))
voc <- read_annotations(file.path(ann, "PASCAL VOC"), format = "voc")
sizes <- unique(coco[, c("image", "image_width", "image_height")])
names(sizes) <- c("image", "width", "height")
# YOLO files are named like the images; sizes from the COCO image table.
yolo <- read_annotations(file.path(ann, "YOLO"), format = "yolo",
                         image_size = transform(sizes, image = sub("\\.[^.]+$", "", image)))
stem <- function(x) sub("\\.[^.]+$", "", basename(x))
for (nm in c("coco", "vgg", "voc", "yolo")) {
  x <- get(nm)
  add(paste0(nm, "_objects"), nrow(x))
  add(paste0(nm, "_images_with_objects"), length(unique(stem(x$image))))
}
imgs <- list.files(file.path(root, "images"), recursive = TRUE, pattern = "\\.jpe?g$",
                   ignore.case = TRUE)
add("images_total", length(imgs))
add("images_fractured_folder", sum(grepl("^Fractured/", imgs)))

compare <- function(ref, other, label) {
  ref$stem <- stem(ref$image)
  other$stem <- stem(other$image)
  d <- c()
  io <- c()
  for (s in unique(ref$stem)) {
    a <- ref[ref$stem == s, ]
    b <- other[other$stem == s, ]
    if (!nrow(b)) {
      d <- c(d, rep(NA, nrow(a)))
      io <- c(io, rep(0, nrow(a)))
      next
    }
    m <- box_iou(a, b)
    j <- apply(m, 1, which.max)
    io <- c(io, m[cbind(seq_len(nrow(a)), j)])
    cols <- c("xmin", "ymin", "xmax", "ymax")
    d <- c(d, apply(abs(as.matrix(a[, cols]) - as.matrix(b[j, cols])), 1, max))
  }
  add(paste0(label, "_unmatched"), sum(is.na(d)))
  add(paste0(label, "_max_abs_coord_diff_px"), max(d, na.rm = TRUE))
  add(paste0(label, "_median_abs_coord_diff_px"), stats::median(d, na.rm = TRUE))
  add(paste0(label, "_min_iou"), min(io))
  add(paste0(label, "_median_iou"), stats::median(io))
}
compare(coco, vgg, "coco_vs_vgg")
compare(coco, voc, "coco_vs_voc")
compare(coco, yolo, "coco_vs_yolo")

pred <- data.frame(image = stem(yolo$image), xmin = yolo$xmin, ymin = yolo$ymin,
                   xmax = yolo$xmax, ymax = yolo$ymax, score = 1)
truth <- data.frame(image = stem(coco$image), xmin = coco$xmin, ymin = coco$ymin,
                    xmax = coco$xmax, ymax = coco$ymax)
dm <- detection_metrics(pred, truth, iou = 0.5, by_class = FALSE)
add("yolo_vs_coco_precision", dm$precision, "iou 0.5")
add("yolo_vs_coco_recall", dm$recall, "iou 0.5")
add("yolo_vs_coco_ap", dm$ap, "iou 0.5")
dm9 <- detection_metrics(pred, truth, iou = 0.9, by_class = FALSE)
add("yolo_vs_coco_ap_iou90", dm9$ap, "iou 0.9")

set.seed(6)
smp <- sample(imgs, 200)
ok <- 0L
dims_match <- 0L
for (f in smp) {
  r <- tryCatch(read_radiograph(file.path(root, "images", f)), error = function(e) NULL)
  if (is.null(r)) next
  ok <- ok + 1L
  s <- sizes[stem(sizes$image) == stem(f), ]
  if (nrow(s) && s$width[1] == ncol(r$data) && s$height[1] == nrow(r$data)) {
    dims_match <- dims_match + 1L
  }
}
add("jpg_sample_read", ok, "of 200 random images")
add("jpg_sample_dims_match_coco", dims_match,
    "of sampled images listed in COCO (fractured only)")
add("jpg_sample_in_coco", sum(stem(smp) %in% stem(sizes$image)))
add("runtime_s", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
out <- do.call(rbind, res)
utils::write.csv(out, file.path(out_dir, "v6-fracatlas-annotations.csv"), row.names = FALSE)
print(out)
