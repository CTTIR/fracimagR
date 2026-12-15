#' Fracture Gap Between Two Fragments
#'
#' Measures the gap between the facing fracture surfaces of two fragments.
#' For every surface voxel of fragment `a` the nearest surface voxel of
#' fragment `b` is found; the gap is their distance minus one voxel size in
#' that direction (the largest direction component times the voxel size; 0
#' for touching voxels). On oblique surfaces the voxel staircase makes this
#' accurate to about half a voxel. Only voxels that face
#' `b` count: their outward surface normal lies within `max_angle` degrees
#' of the direction to `b` and the gap is at most `max_mm`. The median gap
#' describes a distraction, the maximum the widest point (the maximal gap
#' used to judge articular reduction, Verbeek et al. 2017).
#'
#' With `surface = "articular"`, the gap is measured on the articular
#' surface only: both fragments are projected along `up` (see
#' [articular_map()]) and, for every edge cell of `a` on the surface, the
#' distance to the nearest surface cell of `b` minus one cell is taken. This
#' is the 2D gap seen on the joint surface.
#'
#' @param mask Label map of fragments: `frx_image`, NIfTI path or array.
#' @param a,b Labels of the two fragments.
#' @param surface Character. `"3d"` (default) or `"articular"`.
#' @param up Numeric vector of length 3: the direction from the bone towards
#'   the joint (world RAS), for `surface = "articular"`. Default superior,
#'   `c(0, 0, 1)` (tibial plateau, distal radius on an upright view use
#'   another direction).
#' @param max_mm Largest gap considered (mm). Default 10.
#' @param max_angle Largest angle (degrees) between the surface normal and
#'   the direction to the other fragment. Default 60.
#' @param pixdim Voxel size in mm for a plain array.
#' @return One-row tibble: `a`, `b`, `n_points`, `gap_min_mm`,
#'   `gap_median_mm`, `gap_mean_mm`, `gap_max_mm`. The attribute `points`
#'   holds the facing points (`x`, `y`, `z`, `gap_mm`) for maps.
#' @references Verbeek DO, van der List JP, Villa JC, Wellman DS, Helfet DL
#'   (2017). Postoperative CT is superior for acetabular fracture reduction
#'   assessment and reliably predicts hip survivorship. *Journal of Bone and
#'   Joint Surgery (American)* 99(20):1745-1752.
#'   \doi{10.2106/JBJS.16.01446}
#' @seealso [step_off()], [gap_area_3d()], [fragment_contacts()]
#' @export
#' @examples
#' m <- frx_example("articular", "mask")
#' fracture_gap(m, 1, 2)
#' fracture_gap(m, 1, 2, surface = "articular")
#' fracture_gap(frx_example("femoral_neck", "mask"), 1, 2)
fracture_gap <- function(mask, a, b, surface = c("3d", "articular"),
                         up = c(0, 0, 1), max_mm = 10, max_angle = 60,
                         pixdim = NULL) {
  surface <- rlang::arg_match(surface)
  lab <- resolve_label_image(mask, pixdim)
  check_labels_present(lab, c(a, b), arg = "a")
  check_positive_number(max_mm)
  check_positive_number(max_angle)
  if (surface == "articular") {
    return(articular_gap(lab, a, b, up, max_mm))
  }
  sa <- surface_voxels(lab, a)
  sb <- surface_voxels(lab, b)
  nn <- RANN::nn2(sb$xyz, sa$xyz, k = 1)
  d <- nn$nn.dists[, 1]
  v <- sb$xyz[nn$nn.idx[, 1], , drop = FALSE] - sa$xyz
  u <- v / pmax(d, 1e-9)
  gap <- pmax(0, d - apply(sweep(abs(u), 2, lab$pixdim, `*`), 1, max))
  cosang <- rowSums(u * sa$normal)
  facing <- gap <= max_mm & cosang >= cos(max_angle * pi / 180)
  gap_summary(a, b, sa$xyz[facing, , drop = FALSE], gap[facing])
}

gap_summary <- function(a, b, xyz, gap) {
  out <- tibble::tibble(a = as.integer(a), b = as.integer(b),
                        n_points = length(gap),
                        gap_min_mm = if (length(gap)) min(gap) else NA_real_,
                        gap_median_mm = if (length(gap)) stats::median(gap) else NA_real_,
                        gap_mean_mm = if (length(gap)) mean(gap) else NA_real_,
                        gap_max_mm = if (length(gap)) max(gap) else NA_real_)
  attr(out, "points") <- tibble::tibble(x = xyz[, 1], y = xyz[, 2], z = xyz[, 3],
                                        gap_mm = gap)
  out
}

articular_gap <- function(lab, a, b, up, max_mm) {
  map <- articular_map(lab, labels = c(a, b), up = up)
  cell <- attr(map, "cell_mm")
  ma <- map[map$label == a, ]
  mb <- map[map$label == b, ]
  # edge cells of a: a 4-neighbour cell that is not a
  key <- paste(ma$i, ma$j)
  nb <- function(di, dj) paste(ma$i + di, ma$j + dj) %in% key
  edge <- !(nb(1, 0) & nb(-1, 0) & nb(0, 1) & nb(0, -1))
  ea <- ma[edge, ]
  nn <- RANN::nn2(cbind(mb$u, mb$v), cbind(ea$u, ea$v), k = 1)
  d <- nn$nn.dists[, 1]
  gap <- pmax(0, d - cell)
  # the edge must face b: the next cell towards b is not part of a
  du <- mb$u[nn$nn.idx[, 1]] - ea$u
  dv <- mb$v[nn$nn.idx[, 1]] - ea$v
  step_i <- ifelse(abs(du) >= abs(dv), sign(du), 0)
  step_j <- ifelse(abs(du) >= abs(dv), 0, sign(dv))
  facing <- !paste(ea$i + step_i, ea$j + step_j) %in% key
  keep <- gap <= max_mm & facing
  xyz <- cbind(ea$x, ea$y, ea$z)[keep, , drop = FALSE]
  gap_summary(a, b, xyz, gap[keep])
}

#' Articular Surface Map
#'
#' Projects the fragments onto a plane perpendicular to `up` and keeps, per
#' cell of that plane, the highest surface point along `up` and its label:
#' a height map of the joint surface, as seen from the joint. It is the basis
#' of [step_off()], [gap_area_3d()] and [plot_articular_map()]. The plane
#' axes `u` and `v` are orthogonal to `up` (in mm, from the world origin).
#' Cells follow the voxel grid exactly when `up` is along an image axis;
#' for oblique directions resample the image first or accept a cell size
#' of the largest voxel dimension.
#'
#' @inheritParams fracture_gap
#' @param labels Labels to include. Default all.
#' @param cell_mm Cell size in mm. Default: the voxel size across `up`.
#' @return Tibble with one row per covered cell: `i`, `j` (cell indices),
#'   `u`, `v` (cell centre, mm), `height` (mm along `up`), `label` and the
#'   world point `x`, `y`, `z`. Attributes `cell_mm`, `up` and `axes`.
#' @export
#' @examples
#' map <- articular_map(frx_example("articular", "mask"))
#' head(map)
articular_map <- function(mask, labels = NULL, up = c(0, 0, 1), cell_mm = NULL,
                          pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  if (!is.numeric(up) || length(up) != 3L || any(!is.finite(up)) || sum(up^2) == 0) {
    cli::cli_abort("{.arg up} must be a non-zero vector of length 3.",
                   class = "fracimagR_error_input")
  }
  up <- unit(up)
  present <- sort(unique(as.vector(lab$data[lab$data != 0])))
  labels <- labels %||% present
  check_labels_present(lab, labels)
  ref <- if (abs(up[3]) < 0.9) c(0, 0, 1) else c(0, 1, 0)
  e1 <- unit(cross3(ref, up))
  e2 <- unit(cross3(up, e1))
  if (is.null(cell_mm)) {
    cell_mm <- max(voxel_extent(lab, e1), voxel_extent(lab, e2))
  }
  check_positive_number(cell_mm)
  sel <- lab$data %in% labels
  dim(sel) <- dim(lab$data)
  idx <- which(sel)
  p <- voxel_to_world(lab, arrayInd(idx, dim(sel)))
  h <- drop(p %*% up)
  uu <- drop(p %*% e1)
  vv <- drop(p %*% e2)
  i <- floor(uu / cell_mm + 0.5)
  j <- floor(vv / cell_mm + 0.5)
  key <- paste(i, j)
  o <- order(key, -h)
  first <- !duplicated(key[o])
  w <- o[first]
  iw <- i[w]
  jw <- j[w]
  out <- tibble::tibble(i = as.integer(iw), j = as.integer(jw),
                        u = iw * cell_mm, v = jw * cell_mm,
                        height = h[w] + voxel_extent(lab, up) / 2,
                        label = as.integer(lab$data[idx[w]]),
                        x = p[w, 1], y = p[w, 2], z = p[w, 3])
  attr(out, "cell_mm") <- cell_mm
  attr(out, "up") <- up
  attr(out, "axes") <- rbind(e1 = e1, e2 = e2)
  out
}

#' Articular Step-Off Between Two Fragments
#'
#' The offset of fragment `b` relative to fragment `a` along the joint
#' normal `up`, near their common border: a plane is fitted by least squares
#' to the articular surface of `a` within `band_mm` of `b` (in the surface
#' projection), and the step-off is the median signed distance of the
#' surface of `b` within `band_mm` of `a` from that plane. Negative values
#' mean `b` lies below `a` (a depression). Step-off and gap on CT are the
#' standard measures of articular reduction (Verbeek et al. 2017; 3D
#' measures in Meesters et al. 2019).
#'
#' @inheritParams fracture_gap
#' @param band_mm Width of the border zone in mm. Default 5.
#' @return One-row tibble: `a`, `b`, `step_mm` (signed), `step_abs_mm`,
#'   `n_a`, `n_b` (cells used) and `plane_rms_mm`.
#' @references Meesters AML, Kraeima J, Banierink H, et al. (2019).
#'   Introduction of a three-dimensional computed tomography measurement
#'   method for acetabular fractures. *PLoS One* 14(6):e0218612.
#'   \doi{10.1371/journal.pone.0218612}
#'
#'   Verbeek DO, van der List JP, Villa JC, Wellman DS, Helfet DL (2017).
#'   Postoperative CT is superior for acetabular fracture reduction
#'   assessment and reliably predicts hip survivorship. *Journal of Bone and
#'   Joint Surgery (American)* 99(20):1745-1752.
#'   \doi{10.2106/JBJS.16.01446}
#' @export
#' @examples
#' step_off(frx_example("articular", "mask"), a = 1, b = 3)
step_off <- function(mask, a, b, up = c(0, 0, 1), band_mm = 5, pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  check_labels_present(lab, c(a, b), arg = "a")
  check_positive_number(band_mm)
  map <- articular_map(lab, labels = c(a, b), up = up)
  ma <- map[map$label == a, ]
  mb <- map[map$label == b, ]
  if (!nrow(ma) || !nrow(mb)) {
    cli::cli_abort("Fragment {.val {a}} or {.val {b}} is hidden from the surface along {.arg up}.",
                   class = "fracimagR_error_input")
  }
  da <- RANN::nn2(cbind(mb$u, mb$v), cbind(ma$u, ma$v), k = 1)$nn.dists[, 1]
  db <- RANN::nn2(cbind(ma$u, ma$v), cbind(mb$u, mb$v), k = 1)$nn.dists[, 1]
  na <- ma[da <= band_mm, ]
  nb <- mb[db <= band_mm, ]
  if (nrow(na) < 3L || !nrow(nb)) {
    cli::cli_abort("The fragments do not border each other within {.arg band_mm}.",
                   class = "fracimagR_error_input")
  }
  fit <- stats::lm(height ~ u + v, data = na)
  pred <- stats::predict(fit, newdata = nb)
  step <- stats::median(nb$height - pred)
  tibble::tibble(a = as.integer(a), b = as.integer(b), step_mm = step,
                 step_abs_mm = abs(step), n_a = nrow(na), n_b = nrow(nb),
                 plane_rms_mm = sqrt(mean(stats::residuals(fit)^2)))
}

#' Articular Gap Area
#'
#' The area of the joint surface not covered by any fragment, inside the
#' outline of the joint surface: a planar version of the 3D gap area of
#' Meesters et al. (2019) (acetabulum), Assink et al. (2023) (tibial
#' plateau) and Roelofs et al. (2022) (distal radius). The fragments are
#' projected along `up` ([articular_map()]); the outline is the covered
#' area closed morphologically with a disc of `close_mm`; the gap area is
#' the outline minus the covered cells. The closing radius must exceed half
#' the widest gap and should be reported. Strongly curved surfaces (the
#' acetabular dome) are flattened by the projection, which underestimates
#' their area.
#'
#' @inheritParams articular_map
#' @param close_mm Closing radius in mm. Default 5.
#' @return One-row tibble: `gap_area_mm2`, `surface_area_mm2` (outline) and
#'   `gap_fraction`. Attribute `cells`: the gap cells (`u`, `v`).
#' @references Meesters AML, Kraeima J, Banierink H, et al. (2019).
#'   Introduction of a three-dimensional computed tomography measurement
#'   method for acetabular fractures. *PLoS One* 14(6):e0218612.
#'   \doi{10.1371/journal.pone.0218612}
#'
#'   Assink N, Kraeima J, Meesters AML, et al. (2023). 3D assessment of
#'   initial fracture displacement of tibial plateau fractures is predictive
#'   for risk on conversion to total knee arthroplasty at long-term
#'   follow-up. *European Journal of Trauma and Emergency Surgery*
#'   49(2):867-874. \doi{10.1007/s00068-022-02139-y}
#'
#'   Roelofs LJM, Meesters AML, Assink N, et al. (2022). A new quantitative
#'   3D gap area measurement of fracture displacement of intra-articular
#'   distal radius fractures: reliability and clinical applicability. *PLoS
#'   One* 17(9):e0275206. \doi{10.1371/journal.pone.0275206}
#' @export
#' @examples
#' gap_area_3d(frx_example("articular", "mask"))
gap_area_3d <- function(mask, labels = NULL, up = c(0, 0, 1), cell_mm = NULL,
                        close_mm = 5, pixdim = NULL) {
  check_positive_number(close_mm)
  map <- articular_map(mask, labels = labels, up = up, cell_mm = cell_mm,
                       pixdim = pixdim)
  cell <- attr(map, "cell_mm")
  i0 <- min(map$i) - 1L
  j0 <- min(map$j) - 1L
  r <- ceiling(close_mm / cell)
  ni <- max(map$i) - i0 + 1L + 2L * r
  nj <- max(map$j) - j0 + 1L + 2L * r
  cov <- array(FALSE, c(ni, nj, 1L))
  cov[cbind(map$i - i0 + r, map$j - j0 + r, 1L)] <- TRUE
  closed <- morph_close(cov, close_mm, c(cell, cell, Inf))
  gap <- closed & !cov
  g <- which(gap[, , 1], arr.ind = TRUE)
  out <- tibble::tibble(gap_area_mm2 = sum(gap) * cell^2,
                        surface_area_mm2 = sum(closed) * cell^2,
                        gap_fraction = sum(gap) / sum(closed))
  attr(out, "cells") <- tibble::tibble(u = (g[, 1] - r + i0) * cell,
                                       v = (g[, 2] - r + j0) * cell)
  out
}

#' Plot an Articular Surface Map
#'
#' Draws the joint surface seen along `up`: each cell coloured by its height
#' relative to a reference plane (fitted to fragment `reference`, or to all
#' cells), fragment borders outlined, and gap cells (from [gap_area_3d()])
#' in red. Depressed fragments show as cold colours, so the map shows gap
#' and step-off at a glance.
#'
#' @inheritParams gap_area_3d
#' @param reference Label of the fragment that defines the reference plane;
#'   default all cells.
#' @return A ggplot object.
#' @export
#' @examples
#' plot_articular_map(frx_example("articular", "mask"), reference = 1)
plot_articular_map <- function(mask, labels = NULL, up = c(0, 0, 1),
                               reference = NULL, close_mm = 5, pixdim = NULL) {
  map <- articular_map(mask, labels = labels, up = up, pixdim = pixdim)
  cell <- attr(map, "cell_mm")
  ref <- if (is.null(reference)) map else map[map$label %in% reference, ]
  fit <- stats::lm(height ~ u + v, data = ref)
  map$relative <- map$height - stats::predict(fit, newdata = map)
  gaps <- attr(gap_area_3d(mask, labels = labels, up = up, close_mm = close_mm,
                           pixdim = pixdim), "cells")
  lim <- max(abs(map$relative), 1)
  ggplot2::ggplot(map, ggplot2::aes(.data$u, .data$v)) +
    ggplot2::geom_tile(ggplot2::aes(fill = .data$relative), width = cell, height = cell) +
    ggplot2::geom_tile(data = gaps, fill = "#D55E00", width = cell, height = cell) +
    ggplot2::geom_contour(ggplot2::aes(z = .data$label), colour = "grey20",
                          breaks = sort(unique(map$label))[-1] - 0.5, linewidth = 0.3) +
    ggplot2::scale_fill_gradient2(low = "#0072B2", mid = "#F2F2F2", high = "#E69F00",
                                  limits = c(-lim, lim), name = "Height (mm)") +
    ggplot2::coord_fixed() +
    ggplot2::labs(x = "u (mm)", y = "v (mm)",
                  caption = "Dark orange: gap cells. Height relative to the reference plane.") +
    theme_frx()
}

#' Fracture Plane Between Two Fragments
#'
#' Fits a plane to the facing fracture surfaces of two fragments (surface
#' voxels of each within `max_mm` of the other) by principal component
#' analysis, and reports its orientation. For a femoral neck fracture the
#' coronal trace of the plane gives the Pauwels angle: the angle between the
#' fracture line and the horizontal (the world right-left axis), or, with
#' `shaft_axis`, between the fracture line and the perpendicular to the
#' femoral shaft in the coronal plane (see [pauwels()] for the two
#' conventions).
#'
#' @inheritParams fracture_gap
#' @param shaft_axis Optional vector of length 3: direction of the femoral
#'   shaft (world RAS).
#' @return One-row tibble: `a`, `b`, `n_points`, the plane normal `nx`,
#'   `ny`, `nz`, the centre `x`, `y`, `z`, `rms_mm` (out-of-plane spread) and
#'   `coronal_angle_deg` (angle of the coronal trace to the horizontal),
#'   `shaft_angle_deg` (to the shaft perpendicular, `NA` without
#'   `shaft_axis`).
#' @export
#' @examples
#' fracture_plane(frx_example("femoral_neck", "mask"), 1, 2)
fracture_plane <- function(mask, a, b, max_mm = 5, shaft_axis = NULL,
                           pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  check_labels_present(lab, c(a, b), arg = "a")
  check_positive_number(max_mm)
  sa <- surface_voxels(lab, a)$xyz
  sb <- surface_voxels(lab, b)$xyz
  da <- RANN::nn2(sb, sa, k = 1)$nn.dists[, 1]
  db <- RANN::nn2(sa, sb, k = 1)$nn.dists[, 1]
  p <- rbind(sa[da <= max_mm + max(lab$pixdim), , drop = FALSE],
             sb[db <= max_mm + max(lab$pixdim), , drop = FALSE])
  if (nrow(p) < 3L) {
    cli::cli_abort("The fragments are further apart than {.arg max_mm}.",
                   class = "fracimagR_error_input")
  }
  pc <- pca_axes(p)
  n <- pc$axes[, 3]
  if (n[3] < 0) n <- -n
  # coronal trace: intersection with the coronal plane (normal = y)
  line <- cross3(n, c(0, 1, 0))
  cor_ang <- atan2(abs(line[3]), abs(line[1])) * 180 / pi
  shaft_ang <- NA_real_
  if (!is.null(shaft_axis)) {
    sa_ <- unit(as.numeric(shaft_axis))
    sa_c <- unit(c(sa_[1], 0, sa_[3]))
    perp <- c(sa_c[3], 0, -sa_c[1])
    lc <- unit(c(line[1], 0, line[3]))
    shaft_ang <- acos(min(1, abs(sum(lc * perp)))) * 180 / pi
  }
  tibble::tibble(a = as.integer(a), b = as.integer(b), n_points = nrow(p),
                 nx = n[1], ny = n[2], nz = n[3],
                 x = pc$centre[1], y = pc$centre[2], z = pc$centre[3],
                 rms_mm = pc$sd[3], coronal_angle_deg = cor_ang,
                 shaft_angle_deg = shaft_ang)
}
