# V2: the V1 pipeline end-to-end on automatic masks: TotalSegmentator
# vertebra masks (totalseg_bones(bones = "spine")) of the VerSe'19 test CTs,
# compared with the reference masks (Dice per vertebra), and the number of
# vertebrae for which heights can be measured on the automatic masks.
#
# Data: VerSe'19 (CC BY-SA 4.0; see v1-verse19-genant.R). Needs
# TotalSegmentator on the PATH (check_totalseg()); skips cleanly otherwise.
#
#   FRX_VERSE19_DIR=/path Rscript validation/v2-verse19-totalseg.R
if (requireNamespace("devtools", quietly = TRUE) && file.exists("DESCRIPTION")) {
  devtools::load_all(".", quiet = TRUE)
} else {
  library(fracimagR)
}
root <- Sys.getenv("FRX_VERSE19_DIR")
if (!nzchar(root) || !dir.exists(root)) {
  message("FRX_VERSE19_DIR is not set: V2 skipped.")
  quit(save = "no", status = 0)
}
if (!check_totalseg(verbose = FALSE)$available) {
  message("TotalSegmentator is not installed: V2 skipped.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
tmp_root <- Sys.getenv("FRX_TMP", "/data/tmp")
dir.create(tmp_root, recursive = TRUE, showWarnings = FALSE)
zip <- list.files(root, "^dataset-verse19test\\.zip$", recursive = TRUE, full.names = TRUE)[1]
members <- utils::unzip(zip, list = TRUE)$Name
cts <- members[grepl("_ct\\.nii\\.gz$", members)]
ts_to_verse <- c(stats::setNames(1:7, paste0("vertebrae_C", 1:7)),
                 stats::setNames(8:19, paste0("vertebrae_T", 1:12)),
                 stats::setNames(20:24, paste0("vertebrae_L", 1:5)))
rows <- lapply(cts, function(ct) {
  tmp <- tempfile("verse19-ts-", tmpdir = tmp_root)
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  subj <- sub("_ct\\.nii\\.gz$", "", basename(ct))
  msk <- members[grepl(paste0(subj, "_seg-vert_msk\\.nii\\.gz$"), members)][1]
  utils::unzip(zip, files = c(ct, msk), exdir = tmp, junkpaths = TRUE)
  out <- totalseg_bones(file.path(tmp, basename(ct)), bones = "spine",
                        output_dir = file.path(tmp, "ts"), verbose = FALSE)
  if (all(is.na(out))) return(NULL)
  ref <- read_image(file.path(tmp, basename(msk)))
  lab <- array(0L, dim(ref$data))
  for (f in attr(out, "files")) {
    s <- sub("\\.nii\\.gz$", "", basename(f))
    if (!s %in% names(ts_to_verse)) next
    m <- read_image(f)
    lab[m$data != 0] <- ts_to_verse[[s]]
  }
  auto <- as_frx_image(lab, affine = ref$affine)
  present <- intersect(unique(as.vector(ref$data)), ts_to_verse)
  dice <- vapply(present, function(l) {
    segmentation_agreement(ref, auto, label = l)$dice
  }, numeric(1))
  h <- vertebral_heights(auto)
  data.frame(subject = subj, n_vertebrae = length(present),
             median_dice = stats::median(dice), min_dice = min(dice),
             n_heights = sum(!is.na(h$hp_mm)))
})
res <- do.call(rbind, rows)
utils::write.csv(res, file.path(out_dir, "v2-verse19-totalseg.csv"), row.names = FALSE)
print(summary(res))
