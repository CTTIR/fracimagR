#' Callus Volume and Density on CT
#'
#' Quantifies fracture callus around a long-bone fracture: voxels in the
#' callus attenuation range (`hu_range`) within `shell_mm` of the original
#' cortex and within `half_length_mm` of the fracture plane along the bone
#' axis. The cortex is either given as a mask or taken as voxels at or above
#' `cortex_hu`. The bone axis is the first principal axis of the cortex; the
#' fracture level is given (`fracture`, a world point on the fracture plane)
#' or found as the position along the axis with the fewest cortex voxels.
#' Endosteal callus inside the medullary canal is included when it lies in
#' the attenuation range. This is a generic definition used in CT studies of
#' healing (e.g. Nicholson et al. 2021 for the percentage of bridged
#' cortex); thresholds are not standardised and must be reported.
#'
#' `callus_hu()` summarises the attenuation inside any callus mask: mean,
#' standard deviation, median and the product of mean HU and volume (a
#' relative, uncalibrated measure of callus mineral).
#'
#' @param img CT image in HU: `frx_image`, NIfTI path or array (with
#'   `pixdim`).
#' @param cortex Optional cortex mask on the same grid.
#' @param cortex_hu HU level for the cortex when `cortex` is `NULL`.
#'   Default 800.
#' @param hu_range Callus attenuation range (HU). Default `c(150, 800)`.
#' @param fracture Optional world point (length 3) on the fracture plane.
#' @param axis Optional bone axis direction (length 3).
#' @param shell_mm Distance from the cortex (mm). Default 10.
#' @param half_length_mm Half-length of the zone along the axis (mm).
#'   Default 25.
#' @param pixdim Voxel size in mm for plain arrays.
#' @param mask For `callus_hu()`: a callus mask on the grid of `img`.
#' @return `callus_volume()`: one-row tibble (`volume_ml`, `mean_hu`,
#'   `sd_hu`, `median_hu`, `hu_ml` (mean HU times mL), `n_voxels`,
#'   `fracture_x`, `fracture_y`, `fracture_z`); attribute `mask` (the callus
#'   as a `frx_image`). `callus_hu()`: the same summary columns.
#' @references Nicholson JA, Fox B, Dhir R, Simpson AHRW, Robinson CM
#'   (2021). The accuracy of computed tomography for clavicle non-union
#'   evaluation. *Shoulder & Elbow* 13(2):195-204.
#'   \doi{10.1177/1758573219884067}
#' @seealso [cortical_bridging()], [rust()]
#' @export
#' @examples
#' ct <- frx_example("shaft_callus")
#' callus_volume(ct)
#' frx_example_truth("measures")[16:17, ]
callus_volume <- function(img, cortex = NULL, cortex_hu = 800,
                          hu_range = c(150, 800), fracture = NULL, axis = NULL,
                          shell_mm = 10, half_length_mm = 25, pixdim = NULL) {
  ct <- resolve_image(img, pixdim)
  check_positive_number(shell_mm)
  check_positive_number(half_length_mm)
  if (!is.numeric(hu_range) || length(hu_range) != 2L || anyNA(hu_range) ||
      hu_range[1] >= hu_range[2]) {
    cli::cli_abort("{.arg hu_range} must be two increasing numbers.",
                   class = "fracimagR_error_input")
  }
  geo <- healing_geometry(ct, cortex, cortex_hu, fracture, axis)
  v <- ct$data
  cand <- which(!is.na(v) & v >= hu_range[1] & v <= hu_range[2] & !geo$cortex)
  pc <- voxel_to_world(ct, arrayInd(cand, dim(v)))
  t <- drop(sweep(pc, 2, geo$point) %*% geo$axis)
  keep <- abs(t) <= half_length_mm
  cand <- cand[keep]
  pc <- pc[keep, , drop = FALSE]
  if (length(cand)) {
    cort <- thin_points(mask_points(ct, morph_boundary(geo$cortex)), 200000)
    d <- RANN::nn2(cort, pc, k = 1)$nn.dists[, 1]
    cand <- cand[d <= shell_mm]
  }
  sel <- array(FALSE, dim(v))
  sel[cand] <- TRUE
  out <- callus_summary(ct, sel)
  out$fracture_x <- geo$point[1]
  out$fracture_y <- geo$point[2]
  out$fracture_z <- geo$point[3]
  attr(out, "mask") <- new_frx_image(array(as.integer(sel), dim(v)), ct$pixdim,
                                     ct$affine, NA_character_)
  out
}

#' @rdname callus_volume
#' @export
callus_hu <- function(img, mask, pixdim = NULL) {
  ct <- resolve_image(img, pixdim)
  m <- resolve_paired_image(mask, ct, arg = "mask")
  callus_summary(ct, !is.na(m$data) & m$data != 0)
}

callus_summary <- function(ct, sel) {
  hu <- ct$data[sel]
  vol <- length(hu) * voxel_volume_mm3(ct) / 1000
  tibble::tibble(volume_ml = vol,
                 mean_hu = if (length(hu)) mean(hu) else NA_real_,
                 sd_hu = if (length(hu) > 1) stats::sd(hu) else NA_real_,
                 median_hu = if (length(hu)) stats::median(hu) else NA_real_,
                 hu_ml = if (length(hu)) mean(hu) * vol else NA_real_,
                 n_voxels = length(hu))
}

# Cortex mask, bone axis and a point on the fracture plane.
healing_geometry <- function(ct, cortex, cortex_hu, fracture, axis) {
  cm <- if (!is.null(cortex)) {
    r <- resolve_paired_image(cortex, ct, arg = "cortex")
    !is.na(r$data) & r$data != 0
  } else {
    !is.na(ct$data) & ct$data >= cortex_hu
  }
  if (!any(cm)) {
    cli::cli_abort("No cortex found; lower {.arg cortex_hu} or give {.arg cortex}.",
                   class = "fracimagR_error_input")
  }
  p <- thin_points(mask_points(ct, cm), 200000)
  pc <- pca_axes(p)
  ax <- if (is.null(axis)) pc$axes[, 1] else unit(as.numeric(axis))
  if (ax[which.max(abs(ax))] < 0) ax <- -ax
  if (is.null(fracture)) {
    t <- drop(sweep(p, 2, pc$centre) %*% ax)
    step <- voxel_extent(ct, ax)
    bins <- floor(t / step)
    counts <- table(factor(bins, levels = seq(min(bins), max(bins))))
    lv <- as.integer(names(counts))
    inner <- lv > stats::quantile(lv, 0.1) & lv < stats::quantile(lv, 0.9)
    cnt <- as.numeric(counts)
    cnt[!inner] <- Inf
    low <- which(cnt == min(cnt))
    tf <- (mean(lv[low]) + 0.5) * step
    fracture <- pc$centre + tf * ax
  }
  if (!is.numeric(fracture) || length(fracture) != 3L || anyNA(fracture)) {
    cli::cli_abort("{.arg fracture} must be a point (length 3).",
                   class = "fracimagR_error_input")
  }
  list(cortex = cm, axis = ax, point = as.numeric(fracture), centre = pc$centre)
}

#' Cortical Bridging Across a Fracture
#'
#' Tests, in angular sectors around the bone axis, whether bone (cortex or
#' callus) continues across the fracture: a sector is bridged when every
#' slab of one voxel thickness along the axis within `zone_mm` of the
#' fracture plane contains bone in that sector. With four sectors centred on
#' the anterior, right, posterior and left directions the count of bridged
#' sectors corresponds to the cortices of the radiographic union scores
#' ([rust()]); there is no standard CT definition, and the percentage of
#' bridged cortex (e.g. Nicholson et al. 2021) depends on these choices.
#'
#' @inheritParams callus_volume
#' @param bone Optional bone mask (cortex plus callus) on the grid of `img`.
#' @param bone_hu HU level for bone when `bone` is `NULL`. Default 150.
#' @param n_sectors Number of sectors. Default 4.
#' @param zone_mm Half-width of the zone around the fracture plane (mm).
#'   Default 5.
#' @param r_max Optional largest distance from the axis (mm), to exclude
#'   neighbouring bones.
#' @return Tibble with one row per sector: `sector`, `centre_deg` (0
#'   anterior, 90 right), `name` (for 4 sectors), `bridged`, `min_voxels`
#'   (fewest bone voxels in a slab). Attributes `bridged_fraction` and
#'   `n_bridged`.
#' @references Nicholson JA, Fox B, Dhir R, Simpson AHRW, Robinson CM
#'   (2021). The accuracy of computed tomography for clavicle non-union
#'   evaluation. *Shoulder & Elbow* 13(2):195-204.
#'   \doi{10.1177/1758573219884067}
#' @export
#' @examples
#' b <- cortical_bridging(frx_example("shaft_callus"))
#' b
#' attr(b, "bridged_fraction")
cortical_bridging <- function(img, bone = NULL, bone_hu = 150, cortex = NULL,
                              cortex_hu = 800, fracture = NULL, axis = NULL,
                              n_sectors = 4L, zone_mm = 5, r_max = NULL,
                              pixdim = NULL) {
  ct <- resolve_image(img, pixdim)
  check_positive_number(zone_mm)
  if (!is.numeric(n_sectors) || length(n_sectors) != 1L || n_sectors < 2 ||
      n_sectors != round(n_sectors)) {
    cli::cli_abort("{.arg n_sectors} must be a whole number of at least 2.",
                   class = "fracimagR_error_input")
  }
  geo <- healing_geometry(ct, cortex, cortex_hu, fracture, axis)
  bm <- if (!is.null(bone)) {
    r <- resolve_paired_image(bone, ct, arg = "bone")
    !is.na(r$data) & r$data != 0
  } else {
    !is.na(ct$data) & ct$data >= bone_hu
  }
  p <- mask_points(ct, bm)
  rel <- sweep(p, 2, geo$point)
  t <- drop(rel %*% geo$axis)
  ant <- c(0, 1, 0) - sum(c(0, 1, 0) * geo$axis) * geo$axis
  if (sum(ant^2) < 1e-8) ant <- c(0, 0, 1) - geo$axis[3] * geo$axis
  ant <- unit(ant)
  right <- unit(cross3(ant, geo$axis))
  a <- drop(rel %*% ant)
  r_ <- drop(rel %*% right)
  ang <- (atan2(r_, a) * 180 / pi) %% 360
  rad <- sqrt(a^2 + r_^2)
  step <- voxel_extent(ct, geo$axis)
  keep <- abs(t) <= zone_mm & (is.null(r_max) || TRUE)
  if (!is.null(r_max)) keep <- keep & rad <= r_max
  width <- 360 / n_sectors
  sec <- floor(((ang + width / 2) %% 360) / width) + 1L
  slab <- floor(t / step + 0.5)
  # all slabs the grid has in the zone (also those without any bone):
  # project the voxel centres of the bone's bounding box near the plane
  near <- which(abs(t) <= zone_mm + step)
  box <- list(lo = apply(world_to_voxel(ct, p[near, , drop = FALSE]), 2, min),
              hi = apply(world_to_voxel(ct, p[near, , drop = FALSE]), 2, max))
  gi <- as.matrix(expand.grid(lapply(1:3, function(k) unique(round(seq(box$lo[k], box$hi[k], length.out = min(40, box$hi[k] - box$lo[k] + 1)))))))
  tg <- drop(sweep(voxel_to_world(ct, gi), 2, geo$point) %*% geo$axis)
  slabs <- sort(unique(floor(tg[abs(tg) <= zone_mm] / step + 0.5)))
  rows <- lapply(seq_len(n_sectors), function(s) {
    sel <- keep & sec == s
    cnt <- tabulate(match(slab[sel], slabs), nbins = length(slabs))
    tibble::tibble(sector = s, centre_deg = (s - 1) * width,
                   name = if (n_sectors == 4L) c("anterior", "right", "posterior", "left")[s] else NA_character_,
                   bridged = all(cnt > 0), min_voxels = min(cnt))
  })
  out <- dplyr::bind_rows(rows)
  attr(out, "bridged_fraction") <- mean(out$bridged)
  attr(out, "n_bridged") <- sum(out$bridged)
  out
}
