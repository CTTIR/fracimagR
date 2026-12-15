# V10: HU-threshold bone masks on fractured pelves of CTPelvic1K dataset 6.
#
# Data: CTPelvic1K dataset 6 "CLINIC" (Liu et al. 2021, International
# Journal of Computer Assisted Radiology and Surgery 16:749-756,
# doi:10.1007/s11548-021-02363-8; Zenodo 4588403), CC BY 4.0 for the Zenodo
# files: pre-operative pelvic fracture CTs (NIfTI) with four-class bone
# masks (1 lumbar spine, 2 sacrum, 3 left hip, 4 right hip).
#
# Checks: read_image() on the CTs and masks (grids must agree);
# bone_mask_hu(threshold = 200, fill = "slice") inside the bounding box of
# the reference mask (10 voxel margin) against the union of the four bone
# classes with segmentation_agreement() (Dice, HD95, NSD at 2 mm), as a
# measure of how far a plain threshold gets on fractured bone. Fragments
# are not labelled in this dataset.
#
# Set FRX_CTPELVIC_DIR to the folder with CTPelvic1K_dataset6_data.tar.gz
# and CTPelvic1K_dataset6_Anonymized_mask.tar.gz, then
#   Rscript validation/v10-ctpelvic1k-bone-mask.R
# FRX_V10_MAX limits the number of cases (default 30). The archives are
# extracted to a temporary folder under /data/tmp (or FRX_TMP, about 9 GB)
# that is removed afterwards. Only numbers are written.
devtools::load_all("/data/GitHub/CTTIR/public/fracimagR", quiet = TRUE)
# (library(fracimagR) once the package is installed; the cropping helpers
# morph_bbox() and crop_image() are internal: use fracimagR:::)

dir <- Sys.getenv("FRX_CTPELVIC_DIR")
dz <- file.path(dir, "CTPelvic1K_dataset6_data.tar.gz")
mz <- file.path(dir, "CTPelvic1K_dataset6_Anonymized_mask.tar.gz")
if (!nzchar(dir) || !file.exists(dz) || !file.exists(mz)) {
  message("FRX_CTPELVIC_DIR not set or archives missing: skipping V10.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
max_cases <- as.integer(Sys.getenv("FRX_V10_MAX", "30"))
tmp <- tempfile("v10_", tmpdir = Sys.getenv("FRX_TMP", "/data/tmp"))
dir.create(tmp, recursive = TRUE)
# on.exit() does not run at top level of a script: use an exit finalizer
reg.finalizer(environment(), function(e) unlink(tmp, recursive = TRUE), onexit = TRUE)
t0 <- Sys.time()

utils::untar(mz, exdir = tmp)
masks <- sort(list.files(tmp, pattern = "_mask_4label\\.nii\\.gz$", recursive = TRUE,
                         full.names = TRUE))
ids <- sub("_mask_4label\\.nii\\.gz$", "", basename(masks))
set.seed(10)
pick <- sort(sample(seq_along(ids), min(max_cases, length(ids))))
members <- paste0("CTPelvic1K_dataset6_data/", ids[pick], "_data.nii.gz")
utils::untar(dz, files = members, exdir = tmp)

rows <- list()
for (k in seq_along(pick)) {
  i <- pick[k]
  f <- file.path(tmp, members[k])
  ct <- tryCatch(read_image(f), error = function(e) NULL)
  ref <- tryCatch(read_image(masks[i]), error = function(e) NULL)
  if (is.null(ct) || is.null(ref)) {
    rows[[k]] <- data.frame(case = ids[i], read_ok = FALSE, grid_equal = NA)
    next
  }
  same <- identical(dim(ct$data), dim(ref$data)) &&
    isTRUE(all.equal(ct$affine, ref$affine, tolerance = 1e-4))
  if (!same) {
    rows[[k]] <- data.frame(case = ids[i], read_ok = TRUE, grid_equal = FALSE)
    next
  }
  labs <- sort(unique(as.vector(ref$data)))
  box <- morph_bbox(ref$data > 0, margin = 10L)
  ctc <- crop_image(ct, box)
  refc <- crop_image(ref, box)
  refc$data <- array(as.integer(refc$data > 0), dim(refc$data))
  ta <- Sys.time()
  bm <- bone_mask_hu(ctc, threshold = 200, fill = "slice")
  t_bm <- as.numeric(difftime(Sys.time(), ta, units = "secs"))
  ag <- segmentation_agreement(refc, bm, tolerance_mm = 2)
  rows[[k]] <- data.frame(case = ids[i], read_ok = TRUE, grid_equal = TRUE,
    labels = paste(labs, collapse = ";"), slices = dim(ct$data)[3],
    dz = ct$pixdim[3], ref_ml = ag$volume_a_ml, thr_ml = ag$volume_b_ml,
    dice = ag$dice, hd95_mm = ag$hd95_mm, assd_mm = ag$assd_mm, nsd = ag$nsd,
    bone_mask_s = round(t_bm, 1))
  rm(ct, ref, ctc, refc, bm); gc()
}
pc <- dplyr::bind_rows(rows)

res <- list()
add <- function(section, metric, value, note = "") {
  res[[length(res) + 1L]] <<- data.frame(section = section, metric = metric,
                                         value = value, note = note)
}
add("readers", "cases_in_archive", length(ids))
add("readers", "cases_evaluated", nrow(pc), "random subset")
add("readers", "read_ok", sum(pc$read_ok))
add("readers", "grid_equal", sum(pc$grid_equal, na.rm = TRUE))
ok <- !is.na(pc$dice)
add("readers", "label_sets", paste(names(table(pc$labels)), table(pc$labels), sep = ":", collapse = " "))
qs <- function(v, d = 3) {
  q <- stats::quantile(v, c(.25, .5, .75), na.rm = TRUE)
  sprintf(paste0("%.", d, "f (%.", d, "f-%.", d, "f)"), q[2], q[1], q[3])
}
add("agreement", "dice_median_iqr", qs(pc$dice[ok]), "threshold 200 HU, slice fill, vs union of 4 bone classes")
add("agreement", "hd95_mm_median_iqr", qs(pc$hd95_mm[ok], 1))
add("agreement", "assd_mm_median_iqr", qs(pc$assd_mm[ok], 2))
add("agreement", "nsd_2mm_median_iqr", qs(pc$nsd[ok]))
add("agreement", "volume_ratio_median_iqr", qs(pc$thr_ml[ok] / pc$ref_ml[ok]), "threshold / reference")
add("agreement", "dice_min", round(min(pc$dice[ok]), 3))
add("run", "bone_mask_s_median", stats::median(pc$bone_mask_s, na.rm = TRUE))
add("run", "slices_median", stats::median(pc$slices, na.rm = TRUE))
add("run", "runtime_s", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
out <- do.call(rbind, res)
utils::write.csv(out, file.path(out_dir, "v10-ctpelvic1k-bone-mask.csv"), row.names = FALSE)
print(out)
print(pc[, setdiff(names(pc), "case")], digits = 3)
