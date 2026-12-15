#' Agreement Between Two Segmentations
#'
#' Compares two masks (bone, fragment, vertebra) on the same grid, e.g. a tool's segmentation
#' against a reader's, or two readers. Following Metrics Reloaded
#' (Maier-Hein et al. 2024), an overlap measure is paired with boundary
#' measures and with the volume difference, because Dice alone hides both
#' boundary errors and small missed fragments:
#'
#' - `dice` and `jaccard`: overlap of the two masks.
#' - `volume_a_ml`, `volume_b_ml`, `volume_diff_ml` (`b - a`) and
#'   `volume_diff_pct` (relative to `a`).
#' - `hd95_mm`: type-7 95th percentile of the pooled directed surface
#'   distances, and
#'   `hd_mm`, the maximum (Hausdorff distance).
#' - `assd_mm`: average symmetric surface distance.
#' - `nsd`: normalised surface Dice, the share of surface points of either
#'   mask that lie within `tolerance_mm` of the other mask's surface.
#'
#' Distances are measured in mm between the centres of surface voxels
#' (voxels of the mask with a 6-neighbour outside it), in world space, so
#' anisotropic, oblique and sheared voxels are handled. Every surface voxel
#' has equal weight: these are voxel-centre metrics, not area-weighted
#' surfel metrics. Distances use exact Euclidean nearest neighbours. With
#' more than `max_points` surface voxels, an evenly spaced subset is used
#' for each surface. The result then sets `surface_approximate = TRUE`;
#' no accuracy bound is implied. Use `max_points = Inf` for all points.
#' When one mask is empty, the boundary measures are `NA` and Dice is 0 (1
#' when both are empty).
#'
#' @param a,b Masks (label maps) on the same grid: `frx_image`, NIfTI path
#'   or array. `a` is the reference.
#' @param label Integer or `NULL`. Compare this label only; `NULL`
#'   (default) compares all non-zero voxels.
#' @param tolerance_mm Numeric. Tolerance for `nsd`, in mm. Default 2.
#' @param max_points Integer. Largest number of surface points per mask
#'   used for the distances. Default 20000; `Inf` disables subsampling.
#' @param pixdim Numeric vector of length 3 (mm), for plain arrays.
#' @return A one-row tibble with the columns described above, plus
#'   `surface_method`, `surface_approximate`, `surface_points_a/b` (used)
#'   and `surface_total_a/b` (available before subsampling). Empty-mask
#'   conventions apply to boundary metrics even when both masks are empty.
#' @references Maier-Hein L, Reinke A, Godau P, et al. (2024). Metrics
#'   Reloaded: recommendations for image analysis validation. *Nature
#'   Methods* 21(2):195--212. \doi{10.1038/s41592-023-02151-z}
#' @export
#' @examples
#' a <- array(0L, c(30, 30, 10))
#' a[10:20, 10:20, 3:7] <- 1L
#' b <- a
#' b[21:22, 10:20, 3:7] <- 1L        # the second reader drew 2 mm wider
#' segmentation_agreement(a, b, pixdim = c(1, 1, 1))
segmentation_agreement <- function(a, b, label = NULL, tolerance_mm = 2,
                                   max_points = 20000L, pixdim = NULL) {
  ia <- resolve_image(a, pixdim)
  ib <- resolve_paired_image(b, ia, arg = "b")
  check_label_map(ia$data, "a")
  check_label_map(ib$data, "b")
  if (!is.numeric(tolerance_mm) || length(tolerance_mm) != 1L ||
        !is.finite(tolerance_mm) || tolerance_mm < 0) {
    cli::cli_abort("{.arg tolerance_mm} must be one finite number >= 0.",
                   class = "fracimagR_error_input")
  }
  if (!is.numeric(max_points) || length(max_points) != 1L || is.na(max_points) ||
        max_points < 1 || (is.finite(max_points) && max_points != floor(max_points))) {
    cli::cli_abort("{.arg max_points} must be a positive whole number or Inf.",
                   class = "fracimagR_error_input")
  }
  if (!is.null(label) && (!is.numeric(label) || length(label) != 1L ||
                         !is.finite(label) || label < 1 || label != floor(label))) {
    cli::cli_abort("{.arg label} must be one positive whole number or NULL.",
                   class = "fracimagR_error_input")
  }
  sel <- function(x) {
    x[is.na(x)] <- 0
    if (is.null(label)) x != 0 else x == label
  }
  ma <- sel(ia$data)
  mb <- sel(ib$data)
  vox_ml <- abs(det(ia$affine[1:3, 1:3])) / 1000
  na <- sum(ma)
  nb <- sum(mb)
  inter <- sum(ma & mb)
  dice <- if (na + nb == 0) 1 else 2 * inter / (na + nb)
  jac <- if (na + nb == 0) 1 else inter / (na + nb - inter)

  sa <- surface_points(ma, ia, max_points)
  sb <- surface_points(mb, ia, max_points)
  dist <- if (na > 0 && nb > 0) {
    dab <- surface_distance(sa, sb)
    dba <- surface_distance(sb, sa)
    all_d <- c(dab, dba)
    list(hd95 = unname(stats::quantile(all_d, 0.95)), hd = max(all_d),
         assd = mean(all_d),
         nsd = (sum(dab <= tolerance_mm) + sum(dba <= tolerance_mm)) /
           length(all_d))
  } else {
    list(hd95 = NA_real_, hd = NA_real_, assd = NA_real_, nsd = NA_real_)
  }
  tibble::tibble(
    dice = dice, jaccard = jac,
    volume_a_ml = na * vox_ml, volume_b_ml = nb * vox_ml,
    volume_diff_ml = (nb - na) * vox_ml,
    volume_diff_pct = if (na > 0) 100 * (nb - na) / na else NA_real_,
    hd95_mm = dist$hd95, hd_mm = dist$hd, assd_mm = dist$assd,
    nsd = dist$nsd, tolerance_mm = tolerance_mm,
    surface_method = "unweighted_voxel_centres",
    surface_approximate = nrow(sa) < attr(sa, "surface_total") ||
      nrow(sb) < attr(sb, "surface_total"),
    surface_points_a = nrow(sa), surface_points_b = nrow(sb),
    surface_total_a = attr(sa, "surface_total"),
    surface_total_b = attr(sb, "surface_total")
  )
}

# World coordinates (mm) of the surface voxels of a logical mask: voxels
# in the mask with at least one 6-neighbour outside it (or at the edge).
surface_points <- function(m, img, max_points) {
  d <- dim(m)
  inner <- m
  shift_and <- function(axis, by) {
    idx <- lapply(d, seq_len)
    src <- idx
    if (by > 0) {
      idx[[axis]] <- seq_len(d[axis] - 1L)
      src[[axis]] <- seq.int(2L, d[axis])
    } else {
      idx[[axis]] <- seq.int(2L, d[axis])
      src[[axis]] <- seq_len(d[axis] - 1L)
    }
    nb <- array(FALSE, d)
    if (d[axis] > 1L) {
      nb[idx[[1]], idx[[2]], idx[[3]]] <- m[src[[1]], src[[2]], src[[3]]]
    }
    nb
  }
  for (ax in 1:3) {
    inner <- inner & shift_and(ax, 1L) & shift_and(ax, -1L)
  }
  ijk <- which(m & !inner, arr.ind = TRUE)
  total <- nrow(ijk)
  if (total > max_points) {
    ijk <- ijk[unique(round(seq(1, nrow(ijk), length.out = max_points))), ,
               drop = FALSE]
  }
  points <- t(img$affine[1:3, 1:3] %*% t(ijk - 1) + img$affine[1:3, 4])
  attr(points, "surface_total") <- total
  points
}

# Exact Euclidean nearest neighbours avoid allocating pairwise distance
# matrices. Coordinates may come from any nonsingular affine.
surface_distance <- function(p, q) {
  if (!nrow(p)) return(numeric())
  if (!nrow(q)) return(rep(NA_real_, nrow(p)))
  unname(RANN::nn2(data = q, query = p, k = 1L, eps = 0)$nn.dists[, 1L])
}

#' Agreement Between Two Instance Segmentations
#'
#' Compares fragment (instance) label maps, such as predicted and reference
#' fracture fragments. Every pair of reference and predicted instances is
#' scored by intersection over union (IoU). Pairs with IoU above 0.5 are
#' matches; at that threshold each instance has at most one match, so the
#' matching is unique (Kirillov et al. 2019). Reported are the numbers of
#' true positive, false positive and false negative instances, the
#' panoptic quality `PQ = sum(IoU of matches) / (TP + FP/2 + FN/2)`, the
#' mean Dice of the matched pairs, the mean over reference instances of the
#' best Dice with any predicted instance (0 if none overlaps), and whether
#' the fragment count agrees. Label numbers need not correspond.
#'
#' @param truth,pred Label maps on the same grid: `frx_image`, NIfTI path
#'   or array. 0 is background.
#' @param iou_threshold Matching threshold. Default 0.5.
#' @param pixdim Voxel size in mm for plain arrays.
#' @return A one-row tibble: `n_truth`, `n_pred`, `tp`, `fp`, `fn`,
#'   `pq`, `matched_dice`, `mean_best_dice`, `count_equal`. Attribute
#'   `pairs`: the overlap table (`truth`, `pred`, `iou`, `dice`).
#' @references Kirillov A, He K, Girshick R, Rother C, Dollar P (2019).
#'   Panoptic segmentation. *Proceedings of the IEEE/CVF Conference on
#'   Computer Vision and Pattern Recognition*, 9404-9413.
#'   \doi{10.1109/CVPR.2019.00963}
#' @seealso [label_fragments()], [segmentation_agreement()]
#' @export
#' @examples
#' truth <- frx_example("pelvis_apc", "mask")
#' pred <- label_fragments(frx_example("pelvis_apc"), opening_mm = 0)
#' instance_agreement(truth, pred)
instance_agreement <- function(truth, pred, iou_threshold = 0.5,
                               pixdim = NULL) {
  t_img <- resolve_label_image(truth, pixdim)
  p_img <- resolve_label_image(resolve_paired_image(pred, t_img, arg = "pred"))
  if (!is.numeric(iou_threshold) || length(iou_threshold) != 1L ||
      iou_threshold < 0.5 || iou_threshold >= 1) {
    cli::cli_abort("{.arg iou_threshold} must be in [0.5, 1).",
                   class = "fracimagR_error_input")
  }
  tv <- as.vector(t_img$data)
  pv <- as.vector(p_img$data)
  tl <- sort(unique(tv[tv != 0]))
  pl <- sort(unique(pv[pv != 0]))
  nt <- tabulate(match(tv, tl), nbins = length(tl))
  np <- tabulate(match(pv, pl), nbins = length(pl))
  both <- tv != 0 & pv != 0
  key <- paste(tv[both], pv[both])
  inter <- table(key)
  pairs <- if (length(inter)) {
    k <- do.call(rbind, strsplit(names(inter), " "))
    tibble::tibble(truth = as.numeric(k[, 1]), pred = as.numeric(k[, 2]),
                   intersection = as.numeric(inter))
  } else {
    tibble::tibble(truth = numeric(), pred = numeric(), intersection = numeric())
  }
  st <- nt[match(pairs$truth, tl)]
  sp <- np[match(pairs$pred, pl)]
  pairs$iou <- pairs$intersection / (st + sp - pairs$intersection)
  pairs$dice <- 2 * pairs$intersection / (st + sp)
  m <- pairs[pairs$iou > iou_threshold, ]
  tp <- nrow(m)
  fp <- length(pl) - tp
  fn <- length(tl) - tp
  best <- vapply(tl, function(l) {
    d <- pairs$dice[pairs$truth == l]
    if (length(d)) max(d) else 0
  }, numeric(1))
  denom <- tp + fp / 2 + fn / 2
  out <- tibble::tibble(n_truth = length(tl), n_pred = length(pl), tp = tp,
                        fp = fp, fn = fn,
                        pq = if (denom > 0) sum(m$iou) / denom else NA_real_,
                        matched_dice = if (tp) mean(m$dice) else NA_real_,
                        mean_best_dice = if (length(best)) mean(best) else NA_real_,
                        count_equal = length(tl) == length(pl))
  attr(out, "pairs") <- pairs
  out
}
