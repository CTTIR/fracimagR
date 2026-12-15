# V4: plausibility of mirror-and-register displacement (fragment_displacement())
# on the PENGWIN 2024 Task 1 fragment labels.
#
# Data: PENGWIN 2024 Task 1 (Sang et al. 2026, IEEE Trans Med Imaging
# 45:2212-2228, doi:10.1109/TMI.2025.3650126), Zenodo record 10927452,
# CC BY 4.0. Only the label archive is needed. Set FRX_PENGWIN_DIR to the
# folder holding PENGWIN_CT_train_labels.zip:
#
#   FRX_PENGWIN_DIR=/path/to/zenodo-10927452 Rscript validation/v4-pengwin-mirror.R
#
# Labels 1-10 sacrum, 11-20 left hip, 21-30 right hip (fragment 1 = main
# fragment). Two groups of cases:
# - unilateral: one hip bone in a single piece (intact side), the other in
#   two or more pieces. The main fragment of the injured hip is registered
#   (trimmed rigid ICP) onto the intact hip mirrored across the sagittal
#   plane through the sacrum centroid. There is no ground-truth reduction;
#   the numbers describe how far the method moves a main fragment.
# - control: both hips in a single piece. The right hip is registered onto
#   the mirrored left hip: the result is the baseline asymmetry and
#   positioning error of the method.
# Two mirror planes are compared: the package default of
# fragment_displacement() (world sagittal plane x = const through the sacrum
# centroid), and a symmetry plane fitted to the sacrum (the sacrum mirrored
# across the default plane is registered onto itself; the resulting
# reflection gives the plane). A patient lying rotated in the scanner
# shifts the default plane; the fitted plane follows the anatomy.
# Only numbers are written. FRX_TMP selects the temporary folder (default
# /data/tmp); each label file is deleted after reading.

if (!nzchar(Sys.getenv("FRX_PENGWIN_DIR"))) {
  message("FRX_PENGWIN_DIR is not set: V4 skipped.")
  quit(save = "no", status = 0)
}
if (requireNamespace("devtools", quietly = TRUE) && file.exists("DESCRIPTION")) {
  suppressMessages(devtools::load_all(".", quiet = TRUE))
} else {
  suppressPackageStartupMessages(library(fracimagR))
}
dir <- Sys.getenv("FRX_PENGWIN_DIR")
zl <- file.path(dir, "PENGWIN_CT_train_labels.zip")
stopifnot(file.exists(zl))
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tmp_root <- Sys.getenv("FRX_TMP", if (dir.exists("/data/tmp")) "/data/tmp" else tempdir())
work <- tempfile("frx-v4-", tmpdir = tmp_root)
dir.create(work)
on.exit(unlink(work, recursive = TRUE), add = TRUE)

cases <- sort(utils::unzip(zl, list = TRUE)$Name)
cases <- cases[grepl("\\.mha$", cases)]

# Symmetry plane of a structure: mirror it across x = const, register the
# mirror onto the original, and read the plane off the resulting reflection.
fit_symmetry_plane <- function(lb, labels) {
  p <- fragment_points(lb, labels)
  c0 <- colMeans(fragment_points(lb, labels, surface = FALSE, max_points = 2e5))
  m <- mirror_contralateral(p, point = c0, normal = c(1, 0, 0))
  fit <- register_rigid_icp(m, p)
  M <- diag(3) - 2 * outer(c(1, 0, 0), c(1, 0, 0))
  A <- fit$rotation %*% M
  e <- eigen((A + t(A)) / 2, symmetric = TRUE)
  n <- e$vectors[, which.min(e$values)]
  if (n[1] < 0) n <- -n
  img_c0 <- drop(A %*% c0) + drop(fit$rotation %*% (2 * sum(c0 * c(1, 0, 0)) * c(1, 0, 0))) + fit$translation
  # A maps x to R (M x + 2 (c0 . e1) e1) + t; the midpoint of x and its
  # image lies on the plane
  list(normal = n, point = (c0 + img_c0) / 2)
}

displacement_plane <- function(lb, moving, reference, plane) {
  mov <- fragment_points(lb, moving)
  ref <- mirror_contralateral(lb, labels = reference, point = plane$point,
                              normal = plane$normal)
  fit <- register_rigid_icp(mov, ref)
  c_now <- colMeans(fragment_points(lb, moving, surface = FALSE, max_points = 1e6))
  c_tmp <- drop(fit$rotation %*% c_now) + fit$translation
  R <- fit$rotation
  data.frame(rotation_deg = acos(max(-1, min(1, (sum(diag(R)) - 1) / 2))) * 180 / pi,
             translation_mm = sqrt(sum((c_now - c_tmp)^2)),
             rmse_mm = fit$rmse_mm, converged = fit$converged)
}

run_case <- function(f) {
  id <- sub("\\.mha$", "", f)
  cw <- file.path(work, id)
  utils::unzip(zl, files = f, exdir = cw)
  on.exit(unlink(cw, recursive = TRUE), add = TRUE)
  lb <- read_mha(file.path(cw, f))
  v <- as.integer(lb$data)
  labs <- sort(unique(v[v > 0]))
  sac <- labs[labs <= 10]
  left <- labs[labs >= 11 & labs <= 20]
  right <- labs[labs >= 21 & labs <= 30]
  if (!length(sac) || !length(left) || !length(right)) return(NULL)
  if (length(left) == 1 && length(right) == 1) {
    group <- "control"; moving <- 21L; reference <- 11L
  } else if (length(left) == 1 && length(right) > 1) {
    group <- "unilateral"; moving <- 21L; reference <- 11L
  } else if (length(right) == 1 && length(left) > 1) {
    group <- "unilateral"; moving <- 11L; reference <- 21L
  } else {
    return(data.frame(case = id, group = "bilateral (not analysed)"))
  }
  t0 <- proc.time()[["elapsed"]]
  d <- fragment_displacement(lb, moving = moving, reference = reference,
                             midline = sac)
  sec <- proc.time()[["elapsed"]] - t0
  pl <- fit_symmetry_plane(lb, sac)
  d2 <- displacement_plane(lb, moving, reference, pl)
  rbind(
    cbind(case = id, group = group, plane = "default (world x through sacrum centroid)",
          moving = moving, reference = reference,
          as.data.frame(d[, c("rotation_deg", "translation_mm", "rmse_mm", "converged")]),
          seconds = sec),
    cbind(case = id, group = group, plane = "symmetry plane fitted to the sacrum",
          moving = moving, reference = reference, d2,
          plane_tilt_deg = acos(min(1, abs(pl$normal[1]))) * 180 / pi,
          seconds = NA_real_))
}

res <- parallel::mclapply(cases, function(f) tryCatch(run_case(f), error = function(e) {
  message(f, ": ", conditionMessage(e)); NULL
}), mc.cores = as.integer(Sys.getenv("FRX_V4_CORES", "12")))
res <- dplyr::bind_rows(res)
utils::write.csv(res, file.path(out_dir, "v4-pengwin-mirror-cases.csv"), row.names = FALSE)
q <- function(x) sprintf("%.2f (%.2f-%.2f)", stats::median(x),
                         stats::quantile(x, 0.25), stats::quantile(x, 0.75))
an <- res[res$group %in% c("unilateral", "control"), ]
combos <- unique(an[, c("group", "plane")])
out <- do.call(rbind, lapply(seq_len(nrow(combos)), function(k) {
  g <- combos$group[k]
  d <- an[an$group == g & an$plane == combos$plane[k], ]
  data.frame(group = g, plane = combos$plane[k], n_cases = nrow(d),
             rotation_deg_median_iqr = q(d$rotation_deg),
             translation_mm_median_iqr = q(d$translation_mm),
             rmse_mm_median_iqr = q(d$rmse_mm),
             converged_share = mean(d$converged),
             plane_tilt_deg_median_iqr = if (all(is.na(d$plane_tilt_deg))) NA else q(d$plane_tilt_deg),
             median_seconds = stats::median(d$seconds))
}))
out <- rbind(out, data.frame(group = "bilateral (not analysed)", plane = NA,
                             n_cases = sum(res$group == "bilateral (not analysed)"),
                             plane_tilt_deg_median_iqr = NA,
                             rotation_deg_median_iqr = NA, translation_mm_median_iqr = NA,
                             rmse_mm_median_iqr = NA, converged_share = NA,
                             median_seconds = NA))
out$notes <- paste("main fragment of the injured hip (unilateral) or right hip (control)",
                   "registered onto the contralateral hip mirrored across the given plane;",
                   "plane_tilt_deg = angle of the fitted plane normal to the world x axis;",
                   "trimmed ICP (trim 0.9); no ground truth;",
                   "PENGWIN 2024 labels, CC BY 4.0")
utils::write.csv(out, file.path(out_dir, "v4-pengwin-mirror.csv"), row.names = FALSE)
print(out)
