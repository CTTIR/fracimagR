# V7: AO/OTA code parsing and annotation reading on GRAZPEDWRI-DX.
#
# Data: GRAZPEDWRI-DX (Nagy et al. 2022, Scientific Data 9:222,
# doi:10.1038/s41597-022-01328-z; figshare 14825193), CC BY 4.0.
# 20,327 paediatric wrist radiographs (16-bit PNG) from 6,091 children;
# dataset.csv holds AO/OTA (paediatric) codes for 14,158 images;
# folder_structure.zip holds Supervisely JSON, Pascal VOC and YOLO labels.
#
# Checks: ao_parse() on every code (share parsed and valid, distribution);
# read_annotations() of Supervisely and YOLO labels on a random sample of
# images (fracture boxes compared between the two formats); read_radiograph()
# on a random sample of PNGs of images_part1.zip (16-bit reading).
#
# Set FRX_GRAZPEDWRI_DIR to the folder holding dataset.csv,
# folder_structure.zip and images_part1.zip, then
#   Rscript validation/v7-grazpedwri-ao.R
# Only sampled members are extracted, to a temporary folder under /data/tmp
# (or FRX_TMP) that is removed afterwards. Only numbers are written.
devtools::load_all("/data/GitHub/CTTIR/public/fracimagR", quiet = TRUE)
# (library(fracimagR) once the package is installed)

dir <- Sys.getenv("FRX_GRAZPEDWRI_DIR")
if (!nzchar(dir) || !file.exists(file.path(dir, "dataset.csv"))) {
  message("FRX_GRAZPEDWRI_DIR not set or dataset.csv missing: skipping V7.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tmp <- tempfile("v7_", tmpdir = Sys.getenv("FRX_TMP", "/data/tmp"))
dir.create(tmp, recursive = TRUE)
# on.exit() does not run at top level of a script: use an exit finalizer
reg.finalizer(environment(), function(e) unlink(tmp, recursive = TRUE), onexit = TRUE)
t0 <- Sys.time()

res <- list()
add <- function(section, metric, value, note = "") {
  res[[length(res) + 1L]] <<- data.frame(section = section, metric = metric,
                                         value = value, note = note)
}

# AO codes ---------------------------------------------------------------
ds <- utils::read.csv(file.path(dir, "dataset.csv"), check.names = FALSE,
                      fileEncoding = "UTF-8-BOM")
codes <- ds$ao_classification
has <- !is.na(codes) & nzchar(trimws(codes))
add("ao", "images", nrow(ds))
add("ao", "images_with_code", sum(has))
ta <- Sys.time()
p <- ao_parse(codes[has])
add("ao", "parse_time_s", round(as.numeric(difftime(Sys.time(), ta, units = "secs")), 2))
add("ao", "codes_total", nrow(p), "codes after splitting multi-code fields")
add("ao", "codes_valid", sum(p$valid))
add("ao", "codes_valid_pct", round(100 * mean(p$valid), 2))
img_ok <- tapply(p$valid, p$id, all)
add("ao", "images_all_codes_valid_pct", round(100 * mean(img_ok), 2))
add("ao", "codes_pediatric_form", sum(p$valid & !is.na(p$child_pattern)))
add("ao", "codes_adult_form", sum(p$valid & is.na(p$child_pattern)))
add("ao", "codes_invalid", sum(!p$valid))
v <- p[p$valid, ]
key <- paste0(v$bone, ifelse(is.na(v$segment), "", v$segment), " ",
              ifelse(is.na(v$child_pattern), ifelse(is.na(v$type), "", v$type),
                     paste0(v$child_region, "/", v$child_pattern)))
top <- sort(table(key), decreasing = TRUE)[1:15]
for (k in names(top)) add("ao_top15", k, as.integer(top[[k]]), "bone+segment child region/pattern (or type)")

# Annotations ------------------------------------------------------------
fz <- file.path(dir, "folder_structure.zip")
members <- utils::unzip(fz, list = TRUE)$Name
sup <- members[grepl("^supervisely/wrist/ann/.*\\.json$", members)]
set.seed(7)
smp <- sample(sup, 500)
st <- sub("\\.png\\.json$|\\.json$", "", basename(smp))
yl <- paste0("yolov5/labels/", st, ".txt")
yl <- yl[yl %in% members]
utils::unzip(fz, files = c(smp, yl, "supervisely/meta.json", "yolov5/meta.yaml"), exdir = tmp)
s <- read_annotations(file.path(tmp, "supervisely", "wrist", "ann"), format = "grazpedwri")
add("annotations", "supervisely_files_sampled", length(smp))
add("annotations", "supervisely_objects", nrow(s))
add("annotations", "supervisely_images_with_ao_tag",
    length(unique(s$image[grepl("ao_classification", s$image_tags)])))
for (g in c("box", "polygon", "line", "point")) add("annotations", paste0("supervisely_", g), sum(s$geometry == g))
sizes <- unique(data.frame(image = sub("\\.png$", "", sub("\\.json$", "", s$image)),
                           width = s$image_width, height = s$image_height))
y <- read_annotations(file.path(tmp, "yolov5", "labels"), format = "yolo",
                      image_size = sizes)
add("annotations", "yolo_files", length(yl))
add("annotations", "yolo_objects", nrow(y))
stem <- function(x) sub("\\.(png|json|txt)$", "", sub("\\.png\\.json$", "", basename(x)))
sf <- s[s$class == "fracture", ]
yf <- y[y$class == "fracture", ]
add("annotations", "fracture_boxes_supervisely", nrow(sf))
add("annotations", "fracture_boxes_yolo", nrow(yf))
if (nrow(sf) && nrow(yf)) {
  pred <- data.frame(image = stem(yf$image), xmin = yf$xmin, ymin = yf$ymin,
                     xmax = yf$xmax, ymax = yf$ymax, score = 1)
  tr <- data.frame(image = stem(sf$image), xmin = sf$xmin, ymin = sf$ymin,
                   xmax = sf$xmax, ymax = sf$ymax)
  dm <- detection_metrics(pred, tr, iou = 0.5, by_class = FALSE)
  add("annotations", "yolo_vs_supervisely_fracture_recall", round(dm$recall, 4), "iou 0.5")
  add("annotations", "yolo_vs_supervisely_fracture_precision", round(dm$precision, 4), "iou 0.5")
  dm9 <- detection_metrics(pred, tr, iou = 0.9, by_class = FALSE)
  add("annotations", "yolo_vs_supervisely_fracture_recall_iou90", round(dm9$recall, 4), "iou 0.9")
}

# 16-bit PNG reading -----------------------------------------------------
iz <- file.path(dir, "images_part1.zip")
if (file.exists(iz) && requireNamespace("png", quietly = TRUE)) {
  im <- utils::unzip(iz, list = TRUE)$Name
  im <- im[grepl("\\.png$", im)]
  pick <- sample(im, min(200, length(im)))
  utils::unzip(iz, files = pick, exdir = file.path(tmp, "img"))
  r <- lapply(file.path(tmp, "img", pick), function(f)
    tryCatch(read_radiograph(f), error = function(e) NULL))
  ok <- !vapply(r, is.null, logical(1))
  bd <- vapply(r[ok], function(x) as.integer(x$bit_depth), integer(1))
  mx <- vapply(r[ok], function(x) max(x$data), numeric(1))
  add("png", "sampled", length(pick), "random members of images_part1.zip")
  add("png", "read_ok", sum(ok))
  add("png", "bit_depth_16", sum(bd == 16))
  add("png", "max_value_gt_255", sum(mx > 255), "values kept as stored integers")
  w <- vapply(r[ok], function(x) ncol(x$data), numeric(1))
  h <- vapply(r[ok], function(x) nrow(x$data), numeric(1))
  add("png", "width_median", stats::median(w))
  add("png", "height_median", stats::median(h))
  meta <- ds[match(sub("\\.png$", "", basename(pick)), ds$filestem), ]
  add("png", "pixel_spacing_in_csv_median", stats::median(meta$pixel_spacing, na.rm = TRUE), "mm")
}
add("run", "runtime_s", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
out <- do.call(rbind, res)
utils::write.csv(out, file.path(out_dir, "v7-grazpedwri-ao.csv"), row.names = FALSE)
print(out)
