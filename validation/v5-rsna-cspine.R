# V5: DICOM CT reading and cervical vertebra masks on the RSNA 2022
# Cervical Spine Fracture Detection data.
#
# Data: RSNA 2022 Cervical Spine Fracture Detection (Lin et al. 2023,
# Radiology: Artificial Intelligence 5:e230034, doi:10.1148/ryai.230034).
# RSNA MIRA Dataset Research Use Agreement: non-commercial research only,
# no redistribution; download with the Kaggle CLI after accepting the
# competition rules. Needed: train.csv, and for the 87 studies with
# segmentations train_images/<StudyInstanceUID>/*.dcm and
# segmentations/<StudyInstanceUID>.nii (labels 1-7 = C1-C7, 8-19 = T1-T12).
#
# Checks: read_dicom_series() reads every study (slices, spacing, time);
# the NIfTI segmentations are on the CT grid; C1-C7 volumes per study;
# bone_mask_hu(threshold = 200) inside the bounding box of C1-C7 against
# the union of C1-C7 (Dice, HD95, NSD at 2 mm); patient- and vertebra-level
# fracture labels of train.csv are tabulated for the studies read.
#
# Set FRX_RSNA_DIR to the folder holding train.csv, train_images/ and
# segmentations/, then
#   Rscript validation/v5-rsna-cspine.R
# FRX_V5_MAX limits the number of studies (default: all with a
# segmentation). Nothing is extracted; only numbers are written to
# validation/results/v5-rsna-cspine.csv.
devtools::load_all("/data/GitHub/CTTIR/public/fracimagR", quiet = TRUE)
# (library(fracimagR) once the package is installed; morph_bbox() and
# crop_image() are internal: use fracimagR:::)

dir <- Sys.getenv("FRX_RSNA_DIR")
if (!nzchar(dir) || !dir.exists(file.path(dir, "train_images"))) {
  message("FRX_RSNA_DIR not set or train_images/ missing: skipping V5.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
max_n <- as.integer(Sys.getenv("FRX_V5_MAX", "100000"))
t0 <- Sys.time()

seg_files <- list.files(file.path(dir, "segmentations"), pattern = "\\.nii(\\.gz)?$",
                        full.names = TRUE)
uids <- sub("\\.nii(\\.gz)?$", "", basename(seg_files))
has_img <- dir.exists(file.path(dir, "train_images", uids))
seg_files <- seg_files[has_img]
uids <- uids[has_img]
if (!length(uids)) {
  # no segmentations: read the CT series that are present
  uids <- basename(list.dirs(file.path(dir, "train_images"), recursive = FALSE))
  seg_files <- rep(NA_character_, length(uids))
}
uids <- utils::head(uids, max_n)
seg_files <- utils::head(seg_files, max_n)
train <- if (file.exists(file.path(dir, "train.csv"))) {
  utils::read.csv(file.path(dir, "train.csv"))
} else NULL

rows <- list()
vols <- list()
for (k in seq_along(uids)) {
  ta <- Sys.time()
  ct <- tryCatch(read_dicom_series(file.path(dir, "train_images", uids[k])),
                 error = function(e) e)
  t_ct <- as.numeric(difftime(Sys.time(), ta, units = "secs"))
  if (inherits(ct, "error")) {
    rows[[k]] <- data.frame(study = k, ct_ok = FALSE, ct_s = t_ct)
    next
  }
  row <- data.frame(study = k, ct_ok = TRUE, ct_s = round(t_ct, 1),
                    slices = dim(ct$data)[3], dx = ct$pixdim[1], dz = ct$pixdim[3])
  if (!is.na(seg_files[k])) {
    seg <- tryCatch(read_image(seg_files[k]), error = function(e) NULL)
    # RSNA segmentations may be stored with a different orientation:
    # compare in RAS order
    same <- !is.null(seg) && identical(dim(seg$data), dim(ct$data))
    if (same) {
      cs <- reorient_ras(seg)
      cr <- reorient_ras(ct)
      same <- isTRUE(all.equal(cs$affine, cr$affine, tolerance = 1e-3))
    }
    row$seg_grid_equal <- same
    if (same) {
      cs$data <- round(cs$data)
      v <- label_volumes(cs, labels = data.frame(label = 1:7, name = paste0("C", 1:7)),
                         components = FALSE)
      vols[[length(vols) + 1L]] <- data.frame(study = k, level = v$name,
                                              volume_ml = v$volume_ml)
      cm <- cs$data >= 1 & cs$data <= 7
      if (any(cm)) {
        box <- morph_bbox(cm, margin = 10L)
        refc <- crop_image(cs, box)
        refc$data <- array(as.integer(refc$data >= 1 & refc$data <= 7), dim(refc$data))
        bm <- bone_mask_hu(crop_image(cr, box), threshold = 200, fill = "slice")
        ag <- segmentation_agreement(refc, bm, tolerance_mm = 2)
        row$dice <- ag$dice
        row$hd95_mm <- ag$hd95_mm
        row$nsd <- ag$nsd
      }
    }
  }
  if (!is.null(train)) {
    tr <- train[train$StudyInstanceUID == uids[k], ]
    if (nrow(tr)) {
      row$patient_overall <- tr$patient_overall[1]
      row$n_fractured_levels <- sum(unlist(tr[1, paste0("C", 1:7)]))
    }
  }
  rows[[k]] <- row
  rm(ct); gc()
}
pc <- dplyr::bind_rows(rows)
vb <- dplyr::bind_rows(vols)

res <- list()
add <- function(metric, value, note = "") {
  res[[length(res) + 1L]] <<- data.frame(metric = metric, value = value, note = note)
}
qs <- function(v, d = 3) {
  q <- stats::quantile(v, c(.25, .5, .75), na.rm = TRUE)
  sprintf(paste0("%.", d, "f (%.", d, "f-%.", d, "f)"), q[2], q[1], q[3])
}
add("studies", nrow(pc))
add("ct_read_ok", sum(pc$ct_ok))
add("ct_read_s_median", stats::median(pc$ct_s))
add("slices_median", stats::median(pc$slices, na.rm = TRUE))
if ("seg_grid_equal" %in% names(pc)) {
  add("segmentations_on_ct_grid", sum(pc$seg_grid_equal, na.rm = TRUE))
}
if ("dice" %in% names(pc)) {
  add("c1_c7_threshold_dice_median_iqr", qs(pc$dice), "200 HU vs union of C1-C7")
  add("c1_c7_threshold_hd95_mm_median_iqr", qs(pc$hd95_mm, 1))
  add("c1_c7_threshold_nsd_2mm_median_iqr", qs(pc$nsd))
}
if (nrow(vb)) {
  for (l in paste0("C", 1:7)) {
    add(paste0(l, "_volume_ml_median_iqr"), qs(vb$volume_ml[vb$level == l & vb$volume_ml > 0], 1))
  }
}
if ("patient_overall" %in% names(pc)) {
  add("studies_with_fracture", sum(pc$patient_overall == 1, na.rm = TRUE))
  add("fractured_levels_total", sum(pc$n_fractured_levels, na.rm = TRUE))
}
add("runtime_s", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
out <- do.call(rbind, res)
utils::write.csv(out, file.path(out_dir, "v5-rsna-cspine.csv"), row.names = FALSE)
print(out)
