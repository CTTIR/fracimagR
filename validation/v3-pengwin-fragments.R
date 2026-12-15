# V3: tuning label_fragments() on the PENGWIN 2024 Task 1 training CTs.
#
# Data: PENGWIN 2024 Task 1 (Sang et al. 2026, IEEE Trans Med Imaging
# 45:2212-2228, doi:10.1109/TMI.2025.3650126), Zenodo record 10927452,
# CC BY 4.0: 100 pelvic CTs (MetaImage) with fragment labels 1-10 sacrum,
# 11-20 left hip, 21-30 right hip. The data are not part of the package.
# Set FRX_PENGWIN_DIR to the folder holding PENGWIN_CT_train_labels.zip and
# PENGWIN_CT_train_images_part1.zip / part2.zip:
#
#   FRX_PENGWIN_DIR=/path/to/zenodo-10927452 Rscript validation/v3-pengwin-fragments.R
#
# FRX_V3_CORES (default 12) sets the number of parallel workers, FRX_V3_MAX
# limits the number of cases. Each case is extracted to a temporary folder
# under FRX_TMP (default /data/tmp, else tempdir()) and deleted right away.
# Only numbers are written (validation/results/), keyed by PENGWIN case id.
#
# Set-up. label_fragments() finds all bone above a HU threshold; PENGWIN
# labels only the pelvic bones. Prediction is therefore restricted to a
# region per bone (sacrum, left hip, right hip): the reference bone of each
# label group, grown by 3 mm into thresholded bone (nearest reference bone
# wins). The task measured is thus "split a known bone into fragments", not
# bone detection. CT and labels are cropped to the bounding box of the
# labels plus 10 mm; resolution is unchanged. Parameters are chosen by mean
# panoptic quality (instance_agreement(), IoU > 0.5) on four folds and
# reported on the fifth (5-fold cross-validation, folds fixed by seed).

if (!nzchar(Sys.getenv("FRX_PENGWIN_DIR"))) {
  message("FRX_PENGWIN_DIR is not set: V3 skipped.")
  quit(save = "no", status = 0)
}
if (requireNamespace("devtools", quietly = TRUE) && file.exists("DESCRIPTION")) {
  suppressMessages(devtools::load_all(".", quiet = TRUE))
} else {
  suppressPackageStartupMessages(library(fracimagR))
}
ns <- asNamespace("fracimagR")
morph_bbox <- get("morph_bbox", ns)
crop_image <- get("crop_image", ns)
morph_boundary <- get("morph_boundary", ns)

dir <- Sys.getenv("FRX_PENGWIN_DIR")
zl <- file.path(dir, "PENGWIN_CT_train_labels.zip")
zi <- file.path(dir, c("PENGWIN_CT_train_images_part1.zip",
                       "PENGWIN_CT_train_images_part2.zip"))
stopifnot(file.exists(zl), all(file.exists(zi)))
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tmp_root <- Sys.getenv("FRX_TMP", if (dir.exists("/data/tmp")) "/data/tmp" else tempdir())
work <- tempfile("frx-v3-", tmpdir = tmp_root)
dir.create(work)
on.exit(unlink(work, recursive = TRUE), add = TRUE)

cases <- sort(utils::unzip(zl, list = TRUE)$Name)
cases <- cases[grepl("\\.mha$", cases)]
img_zip <- unlist(lapply(zi, function(z) {
  n <- utils::unzip(z, list = TRUE)$Name
  stats::setNames(rep(z, length(n)), n)
}))
cases <- cases[cases %in% names(img_zip)]
max_n <- as.integer(Sys.getenv("FRX_V3_MAX", "1000"))
cases <- utils::head(cases, max_n)
message(length(cases), " cases")

grid <- expand.grid(threshold = c(150, 200, 300), opening_mm = c(0, 1, 2),
                    min_ml = c(0.5, 2))
default <- list(threshold = 200, opening_mm = 1, min_ml = 0.5)

bone_group <- function(x) ifelse(x == 0, 0L, ((x - 1L) %/% 10L) + 1L)

region_map <- function(ct, lb, threshold, grow_mm = 3) {
  reg <- array(bone_group(as.integer(lb$data)), dim(lb$data))
  cand <- which(ct$data >= threshold & reg == 0L)
  have <- which(reg > 0L)
  surf <- have[morph_boundary(reg > 0L)[have]]
  if (length(cand) && length(surf)) {
    nn <- RANN::nn2(voxel_to_world(lb, arrayInd(surf, dim(reg))),
                    voxel_to_world(lb, arrayInd(cand, dim(reg))), k = 1)
    ok <- nn$nn.dists[, 1] <= grow_mm
    reg[cand[ok]] <- reg[surf[nn$nn.idx[ok, 1]]]
  }
  reg
}

run_case <- function(f) {
  id <- sub("\\.mha$", "", f)
  cw <- file.path(work, id)
  dir.create(cw)
  on.exit(unlink(cw, recursive = TRUE), add = TRUE)
  utils::unzip(zl, files = f, exdir = file.path(cw, "lab"))
  utils::unzip(img_zip[[f]], files = f, exdir = file.path(cw, "img"))
  ct <- read_mha(file.path(cw, "img", f))
  lb <- read_mha(file.path(cw, "lab", f))
  unlink(file.path(cw, c("img", "lab")), recursive = TRUE)
  box <- morph_bbox(lb$data > 0, ceiling(10 / min(lb$pixdim)))
  ct <- crop_image(ct, box)
  lb <- crop_image(lb, box)
  rows <- list()
  for (th in unique(grid$threshold)) {
    t0 <- proc.time()[["elapsed"]]
    bm <- bone_mask_hu(ct, threshold = th, fill = "slice", min_ml = 0)
    reg <- region_map(ct, lb, th)
    t_bone <- proc.time()[["elapsed"]] - t0
    for (k in which(grid$threshold == th)) {
      t1 <- proc.time()[["elapsed"]]
      fr <- label_fragments(bm, type = "mask", opening_mm = grid$opening_mm[k],
                            min_ml = grid$min_ml[k], region = reg)
      t_frag <- proc.time()[["elapsed"]] - t1
      ia <- instance_agreement(lb, fr)
      rows[[length(rows) + 1L]] <- cbind(
        case = id, grid[k, ], ia[, c("n_truth", "n_pred", "tp", "fp", "fn", "pq",
                                     "matched_dice", "mean_best_dice", "count_equal")],
        seconds = t_bone + t_frag)
    }
  }
  do.call(rbind, rows)
}

cores <- as.integer(Sys.getenv("FRX_V3_CORES", "12"))
t_start <- Sys.time()
res <- parallel::mclapply(cases, function(f) {
  r <- tryCatch(run_case(f), error = function(e) {
    message(f, ": ", conditionMessage(e)); NULL
  })
  message(f, " done ", format(Sys.time()))
  r
}, mc.cores = cores, mc.preschedule = FALSE)
res <- do.call(rbind, res)
res$combo <- paste(res$threshold, res$opening_mm, res$min_ml, sep = "/")
utils::write.csv(res, file.path(out_dir, "v3-pengwin-fragments-cases.csv"),
                 row.names = FALSE)

# 5-fold cross-validation over cases
ids <- sort(unique(res$case))
set.seed(20241)
fold <- stats::setNames(sample(rep(1:5, length.out = length(ids))), ids)
res$fold <- fold[res$case]
summ <- function(d) data.frame(
  n_cases = nrow(d), pq = mean(d$pq), mean_best_dice = mean(d$mean_best_dice),
  matched_dice = mean(d$matched_dice, na.rm = TRUE),
  count_accuracy = mean(d$count_equal),
  n_truth_mean = mean(d$n_truth), n_pred_mean = mean(d$n_pred),
  median_seconds = stats::median(d$seconds))
cv <- lapply(1:5, function(k) {
  train <- res[res$fold != k, ]
  m <- tapply(train$pq, train$combo, mean)
  best <- names(m)[which.max(m)]
  test <- res[res$fold == k & res$combo == best, ]
  cbind(row = paste0("fold ", k), parameters = best, summ(test))
})
cv <- do.call(rbind, cv)
pooled_test <- do.call(rbind, lapply(1:5, function(k)
  res[res$fold == k & res$combo == cv$parameters[k], ]))
def_combo <- paste(default$threshold, default$opening_mm, default$min_ml, sep = "/")
all_best <- names(which.max(tapply(res$pq, res$combo, mean)))
out <- rbind(
  cv,
  cbind(row = "cross-validated (pooled held-out folds)", parameters = "per fold", summ(pooled_test)),
  cbind(row = "package default", parameters = def_combo, summ(res[res$combo == def_combo, ])),
  cbind(row = "best on all cases (optimistic)", parameters = all_best, summ(res[res$combo == all_best, ])))
out$notes <- paste("parameters = threshold HU / opening mm / min mL;",
                   "prediction restricted to reference bones grown by 3 mm;",
                   "crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0")
utils::write.csv(out, file.path(out_dir, "v3-pengwin-fragments.csv"), row.names = FALSE)
print(out)
message("V3 finished in ", format(Sys.time() - t_start))
