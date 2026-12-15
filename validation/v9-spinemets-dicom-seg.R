# V9: DICOM CT and DICOM SEG reading on Spine-Mets-CT-SEG, with vertebral
# heights on the expert vertebra segmentations.
#
# Data: Spine-Mets-CT-SEG (Imaging Data Commons collection spine_mets_ct_seg),
# CC BY 4.0: spine CTs with metastatic (pathological, not traumatic)
# lesions, DICOM CT and DICOM SEG with vertebra segmentations. A subset of
# 10 patients is enough (idc download with idc-index).
#
# Checks: read_dicom_series() and read_dicom_seg(as = "labelmap") in pure R
# (slices, spacing, segments, read times, grid of the label map identical to
# the CT); vertebra volumes; vertebral_heights() on the label map after
# mapping segment names ("L1 vertebra") to VerSe numbers (verse_labels()).
#
# Set FRX_SPINEMETS_DIR to the download folder (<patient>/<study>/CT_*/ and
# SEG_*/), then
#   Rscript validation/v9-spinemets-dicom-seg.R
# Nothing is extracted or written except the numbers.
devtools::load_all("/data/GitHub/CTTIR/public/fracimagR", quiet = TRUE)
# (library(fracimagR) once the package is installed)

dir <- Sys.getenv("FRX_SPINEMETS_DIR")
if (!nzchar(dir) || !dir.exists(dir)) {
  message("FRX_SPINEMETS_DIR not set: skipping V9.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
t0 <- Sys.time()
vl <- verse_labels()

pts <- list.dirs(dir, recursive = FALSE)
per_pt <- list()
per_vb <- list()
for (p in pts) {
  ct_dir <- list.dirs(p, recursive = TRUE)
  seg_dir <- ct_dir[grepl("/SEG_", ct_dir)]
  ct_dir <- ct_dir[grepl("/CT_", ct_dir)]
  if (length(ct_dir) != 1L || length(seg_dir) != 1L) next
  ta <- Sys.time()
  ct <- tryCatch(read_dicom_series(ct_dir), error = function(e) e)
  t_ct <- as.numeric(difftime(Sys.time(), ta, units = "secs"))
  if (inherits(ct, "error")) {
    per_pt[[length(per_pt) + 1L]] <- data.frame(patient = basename(p), ct_ok = FALSE,
      seg_ok = NA, slices = NA, dx = NA, dy = NA, dz = NA, n_segments = NA,
      grid_equal = NA, ct_read_s = t_ct, seg_read_s = NA, error = conditionMessage(ct))
    next
  }
  tb <- Sys.time()
  seg_file <- list.files(seg_dir, full.names = TRUE)[1]
  lm <- tryCatch(read_dicom_seg(seg_file, reference = ct, as = "labelmap"),
                 error = function(e) e)
  t_seg <- as.numeric(difftime(Sys.time(), tb, units = "secs"))
  seg_ok <- !inherits(lm, "error")
  segs <- if (seg_ok) attr(lm, "segments") else NULL
  per_pt[[length(per_pt) + 1L]] <- data.frame(patient = basename(p), ct_ok = TRUE,
    seg_ok = seg_ok, slices = dim(ct$data)[3], dx = ct$pixdim[1], dy = ct$pixdim[2],
    dz = ct$pixdim[3], n_segments = if (seg_ok) nrow(segs) else NA,
    grid_equal = if (seg_ok) identical(dim(lm$data), dim(ct$data)) &&
      isTRUE(all.equal(lm$affine, ct$affine)) else NA,
    ct_read_s = round(t_ct, 1), seg_read_s = round(t_seg, 1),
    error = if (seg_ok) "" else conditionMessage(lm))
  if (!seg_ok) next
  # segment label "L1 vertebra" -> VerSe label 20
  lev <- sub(" vertebra$", "", segs$label)
  verse <- vl$label[match(lev, vl$name)]
  remap <- integer(max(segs$number, 0L) + 1L)
  remap[segs$number + 1L] <- ifelse(is.na(verse), 0L, verse)
  vm <- lm
  vm$data <- array(remap[lm$data + 1L], dim(lm$data))
  vols <- label_volumes(vm, labels = vl[, c("label", "name")], components = FALSE)
  vols <- vols[vols$n_voxels > 0, ]
  h <- tryCatch(vertebral_heights(vm), error = function(e) NULL)
  if (!is.null(h)) {
    h <- merge(h, vols[, c("label", "volume_ml")], by = "label", all.x = TRUE)
    per_vb[[length(per_vb) + 1L]] <- data.frame(patient = basename(p), level = h$name,
      volume_ml = h$volume_ml, ha_mm = h$ha_mm, hm_mm = h$hm_mm, hp_mm = h$hp_mm,
      note = ifelse(is.na(h$note), "", h$note))
  }
  rm(ct, lm, vm); gc()
}
pp <- do.call(rbind, per_pt)
vb <- do.call(rbind, per_vb)

res <- list()
add <- function(section, metric, value, note = "") {
  res[[length(res) + 1L]] <<- data.frame(section = section, metric = metric,
                                         value = value, note = note)
}
add("readers", "patients", nrow(pp))
add("readers", "ct_series_read", sum(pp$ct_ok))
add("readers", "seg_read", sum(pp$seg_ok, na.rm = TRUE))
add("readers", "labelmap_grid_equal_to_ct", sum(pp$grid_equal, na.rm = TRUE))
add("readers", "slices_median", stats::median(pp$slices, na.rm = TRUE))
add("readers", "slices_range", paste(range(pp$slices, na.rm = TRUE), collapse = "-"))
add("readers", "inplane_spacing_range_mm", paste(round(range(pp$dx, na.rm = TRUE), 3), collapse = "-"))
add("readers", "slice_spacing_range_mm", paste(round(range(pp$dz, na.rm = TRUE), 3), collapse = "-"))
add("readers", "segments_median", stats::median(pp$n_segments, na.rm = TRUE))
add("readers", "ct_read_s_median", stats::median(pp$ct_read_s))
add("readers", "seg_read_s_median", stats::median(pp$seg_read_s, na.rm = TRUE))
for (i in seq_len(nrow(pp))) {
  add("per_patient", paste0(pp$patient[i], "_slices_segments_ct_s_seg_s"),
      paste(pp$slices[i], pp$n_segments[i], pp$ct_read_s[i], pp$seg_read_s[i], sep = "/"))
}
if (!is.null(vb)) {
  ok <- !is.na(vb$hp_mm)
  add("heights", "vertebrae", nrow(vb))
  add("heights", "vertebrae_measured", sum(ok))
  add("heights", "vertebrae_with_note", sum(nzchar(vb$note)))
  for (v in c("ha_mm", "hm_mm", "hp_mm", "volume_ml")) {
    q <- stats::quantile(vb[[v]][ok], c(.25, .5, .75), na.rm = TRUE)
    add("heights", paste0(v, "_median_iqr"), sprintf("%.1f (%.1f-%.1f)", q[2], q[1], q[3]))
  }
  r <- pmin(vb$ha_mm, vb$hm_mm) / vb$hp_mm
  add("heights", "min_ratio_lt_0.80", sum(r < 0.8, na.rm = TRUE),
      "ha or hm below 80% of hp (Genant grade 1 or more with posterior reference)")
  g <- genant_grade(vb$ha_mm[ok], vb$hm_mm[ok], vb$hp_mm[ok])
  for (k in 0:3) add("heights", paste0("genant_grade_", k), sum(g$grade == k, na.rm = TRUE),
                     "pathological lesions; not traumatic fractures")
  for (l in c("thoracic", "lumbar")) {
    s <- vb$level %in% vl$name[vl$region == l] & ok
    add("heights", paste0(l, "_hp_median_mm"), round(stats::median(vb$hp_mm[s]), 1))
  }
}
add("run", "runtime_s", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
out <- do.call(rbind, res)
utils::write.csv(out, file.path(out_dir, "v9-spinemets-dicom-seg.csv"), row.names = FALSE)
print(out)
