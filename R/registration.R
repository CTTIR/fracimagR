#' Surface Points of Fragments
#'
#' World coordinates (RAS mm) of the surface voxels (or all voxels) of one or
#' more labels, for registration and plotting. Large sets are thinned to
#' `max_points` by a reproducible regular subsample.
#'
#' @param mask Label map: `frx_image`, NIfTI path or array (with `pixdim`).
#' @param labels Labels to include (their union).
#' @param surface Logical. Surface voxels only (default) or all voxels.
#' @param max_points Maximum number of points. Default 20000.
#' @param pixdim Voxel size in mm for a plain array.
#' @return A numeric matrix with columns `x`, `y`, `z`.
#' @export
#' @examples
#' p <- fragment_points(frx_example("pelvis_apc", "mask"), labels = 21)
#' dim(p)
fragment_points <- function(mask, labels, surface = TRUE, max_points = 20000,
                            pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  check_labels_present(lab, labels)
  check_positive_number(max_points)
  sel <- lab$data %in% labels
  dim(sel) <- dim(lab$data)
  box <- morph_bbox(sel, 1L)
  sub <- crop_image(lab, box)
  s <- sel[box$lo[1]:box$hi[1], box$lo[2]:box$hi[2], box$lo[3]:box$hi[3], drop = FALSE]
  if (surface) s <- morph_boundary(s)
  p <- mask_points(sub, s)
  thin_points(p, max_points)
}

thin_points <- function(p, max_points) {
  if (nrow(p) > max_points) {
    p <- p[unique(round(seq(1, nrow(p), length.out = max_points))), , drop = FALSE]
  }
  p
}

#' Mirror a Structure Across the Mid-Sagittal Plane
#'
#' Reflects points (or the surface of labelled structures) across a
#' sagittal plane, to use the intact contralateral side as the template of
#' the injured side, as in contralateral-template planning of pelvic and
#' long-bone fractures. The plane is `x = x0` in world coordinates (or a
#' general plane through `point` with `normal`); by default `x0` is the
#' centroid x of the `midline` labels (for the pelvis the sacrum, label 1 in
#' the PENGWIN scheme). Patient asymmetry and an oblique midline limit the
#' accuracy; register the mirrored template afterwards
#' ([register_rigid_icp()]).
#'
#' @param x A label map (`frx_image`, path or array) or a point matrix with
#'   3 columns.
#' @param labels Labels to mirror when `x` is a label map.
#' @param midline Labels whose centroid defines the plane (label maps only).
#' @param point,normal Optional plane: a point and a normal (world RAS).
#'   Default normal `c(1, 0, 0)`.
#' @param surface,max_points Passed to [fragment_points()].
#' @param pixdim Voxel size in mm for a plain array.
#' @return A point matrix (`x`, `y`, `z`) with the mirrored points and the
#'   attributes `point` and `normal` of the plane.
#' @export
#' @examples
#' m <- frx_example("pelvis_apc", "mask")
#' left_mirrored <- mirror_contralateral(m, labels = c(11, 12), midline = 1)
#' range(left_mirrored[, "x"])
mirror_contralateral <- function(x, labels = NULL, midline = NULL, point = NULL,
                                 normal = c(1, 0, 0), surface = TRUE,
                                 max_points = 20000, pixdim = NULL) {
  if (is.matrix(x) && ncol(x) == 3L && is.null(labels)) {
    p <- as_points(x)
    if (is.null(point)) point <- c(0, 0, 0)
  } else {
    lab <- resolve_label_image(x, pixdim)
    if (is.null(labels)) {
      cli::cli_abort("Give {.arg labels} to mirror.", class = "fracimagR_error_input")
    }
    p <- fragment_points(lab, labels, surface = surface, max_points = max_points)
    if (is.null(point)) {
      point <- if (!is.null(midline)) {
        colMeans(fragment_points(lab, midline, surface = FALSE, max_points = 1e6))
      } else {
        voxel_to_world(lab, (dim(lab$data) + 1) / 2)[1, ]
      }
    }
  }
  if (!is.numeric(normal) || length(normal) != 3L || sum(normal^2) == 0) {
    cli::cli_abort("{.arg normal} must be a non-zero vector of length 3.",
                   class = "fracimagR_error_input")
  }
  n <- unit(normal)
  d <- drop(sweep(p, 2, point) %*% n)
  out <- p - 2 * outer(d, n)
  colnames(out) <- c("x", "y", "z")
  attr(out, "point") <- as.numeric(point)
  attr(out, "normal") <- n
  out
}

#' Rigid Registration by the Iterative Closest Point Method
#'
#' Aligns a moving point set to a fixed one with a rotation and a
#' translation (Besl and McKay 1992): each iteration pairs every moving
#' point with its nearest fixed point, discards the worst pairs (trimmed ICP,
#' keeping the fraction `trim`), and solves the best rigid transform of the
#' pairs in closed form (Kabsch 1976, with the reflection correction). The
#' moving set starts centred on the fixed set unless `init = "none"`.
#' ICP finds a local optimum: start close (same side after mirroring,
#' rough pre-alignment) and check the residual.
#'
#' @param moving,fixed Numeric matrices with 3 columns (world mm), e.g. from
#'   [fragment_points()] and [mirror_contralateral()].
#' @param max_iter Maximum number of iterations. Default 100.
#' @param tol Stop when the mean residual changes by less than this (mm).
#'   Default 1e-4.
#' @param trim Fraction of pairs kept in each iteration. Default 0.9.
#' @param init `"centroid"` (default) or `"none"`.
#' @return A list of class `frx_rigid`: `rotation` (3 x 3), `translation`
#'   (mm), `matrix` (4 x 4, applied to column vectors, moving to fixed),
#'   `rmse_mm` (root mean square distance of the kept pairs), `iterations`
#'   and `converged`.
#' @references Besl PJ, McKay ND (1992). A method for registration of 3-D
#'   shapes. *IEEE Transactions on Pattern Analysis and Machine
#'   Intelligence* 14(2):239-256. \doi{10.1109/34.121791}
#'
#'   Kabsch W (1976). A solution for the best rotation to relate two sets of
#'   vectors. *Acta Crystallographica A* 32(5):922-923.
#'   \doi{10.1107/S0567739476001873}
#' @export
#' @examples
#' set.seed(1)
#' fixed <- matrix(rnorm(300), ncol = 3) %*% diag(c(30, 15, 5))
#' a <- 10 * pi / 180
#' rot <- matrix(c(cos(a), sin(a), 0, -sin(a), cos(a), 0, 0, 0, 1), 3)
#' moving <- t(rot %*% t(fixed)) + matrix(c(4, -2, 1), 100, 3, byrow = TRUE)
#' fit <- register_rigid_icp(moving, fixed, trim = 1)
#' fit$rmse_mm
register_rigid_icp <- function(moving, fixed, max_iter = 100L, tol = 1e-4,
                               trim = 0.9, init = c("centroid", "none")) {
  init <- rlang::arg_match(init)
  moving <- as_points(moving)
  fixed <- as_points(fixed)
  if (nrow(moving) < 3L || nrow(fixed) < 3L) {
    cli::cli_abort("Both point sets need at least 3 points.",
                   class = "fracimagR_error_input")
  }
  check_positive_number(max_iter)
  check_positive_number(tol)
  if (!is.numeric(trim) || length(trim) != 1L || trim <= 0 || trim > 1) {
    cli::cli_abort("{.arg trim} must be in (0, 1].", class = "fracimagR_error_input")
  }
  R <- diag(3)
  t0 <- if (init == "centroid") colMeans(fixed) - colMeans(moving) else c(0, 0, 0)
  cur <- sweep(moving, 2, -t0)
  t_tot <- t0
  prev <- Inf
  converged <- FALSE
  it <- 0L
  rmse <- NA_real_
  for (it in seq_len(max_iter)) {
    nn <- RANN::nn2(fixed, cur, k = 1)
    d <- nn$nn.dists[, 1]
    keep <- d <= stats::quantile(d, trim, names = FALSE)
    k <- kabsch(cur[keep, , drop = FALSE], fixed[nn$nn.idx[keep, 1], , drop = FALSE])
    cur <- t(k$rotation %*% t(cur)) + matrix(k$translation, nrow(cur), 3, byrow = TRUE)
    R <- k$rotation %*% R
    t_tot <- drop(k$rotation %*% t_tot) + k$translation
    rmse <- sqrt(mean(d[keep]^2))
    if (abs(prev - rmse) < tol) {
      converged <- TRUE
      break
    }
    prev <- rmse
  }
  m <- diag(4)
  m[1:3, 1:3] <- R
  m[1:3, 4] <- t_tot
  structure(list(rotation = R, translation = t_tot, matrix = m, rmse_mm = rmse,
                 iterations = it, converged = converged), class = "frx_rigid")
}

#' @export
print.frx_rigid <- function(x, ...) {
  ang <- rotation_angle(x$rotation)
  cat(sprintf("<frx_rigid> rotation %s deg, translation %s mm, RMSE %s mm after %d iteration%s%s\n",
              format(ang, digits = 3), format(sqrt(sum(x$translation^2)), digits = 3),
              format(x$rmse_mm, digits = 3), x$iterations,
              if (x$iterations == 1) "" else "s",
              if (!x$converged) " (not converged)" else ""))
  invisible(x)
}

# Best rotation and translation mapping p onto q (paired rows).
kabsch <- function(p, q) {
  cp <- colMeans(p)
  cq <- colMeans(q)
  h <- crossprod(sweep(p, 2, cp), sweep(q, 2, cq))
  s <- svd(h)
  dd <- sign(det(s$v %*% t(s$u)))
  R <- s$v %*% diag(c(1, 1, dd)) %*% t(s$u)
  list(rotation = R, translation = cq - drop(R %*% cp))
}

rotation_angle <- function(R) {
  acos(max(-1, min(1, (sum(diag(R)) - 1) / 2))) * 180 / pi
}

#' Displacement of a Fragment Against a Template
#'
#' The rigid displacement of a fragment (or a hemipelvis) relative to a
#' template of its intact position: by default the mirrored contralateral
#' side ([mirror_contralateral()]). The fragment surface is registered to
#' the template ([register_rigid_icp()]); the inverse of the fitted
#' transform is the displacement from the intact to the current position.
#' Reported are the rotation angle and axis, the rotations about the world
#' axes (x right-left, y anterior-posterior, z superior-inferior; rotation
#' matrix factorised as Rz Ry Rx) and the translation of the fragment
#' centroid.
#'
#' @param mask Label map: `frx_image`, NIfTI path or array (with `pixdim`).
#' @param moving Labels of the displaced fragment.
#' @param reference Labels of the template (the intact contralateral side
#'   when `mirror = TRUE`).
#' @param mirror Logical. Mirror the reference across the mid-sagittal
#'   plane. Default `TRUE`.
#' @param midline Labels defining the mirror plane (see
#'   [mirror_contralateral()]).
#' @param max_points Points per surface. Default 20000.
#' @param ... Passed to [register_rigid_icp()].
#' @param pixdim Voxel size in mm for a plain array.
#' @return One-row tibble: `rotation_deg`, `axis_x`, `axis_y`, `axis_z`,
#'   `rot_x_deg`, `rot_y_deg`, `rot_z_deg`, `translation_mm`, `dx`, `dy`,
#'   `dz` (centroid shift from template to current position), `rmse_mm`,
#'   `converged`. Attribute `registration`: the [register_rigid_icp()] fit.
#' @references Besl PJ, McKay ND (1992). A method for registration of 3-D
#'   shapes. *IEEE Transactions on Pattern Analysis and Machine
#'   Intelligence* 14(2):239-256. \doi{10.1109/34.121791}
#' @export
#' @examples
#' m <- frx_example("pelvis_apc", "mask")
#' fragment_displacement(m, moving = 21, reference = c(11, 12), midline = 1)
#' frx_example_truth("measures")[5:6, ]
fragment_displacement <- function(mask, moving, reference, mirror = TRUE,
                                  midline = NULL, max_points = 20000, ...,
                                  pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  check_labels_present(lab, c(moving, reference), arg = "moving")
  mov <- fragment_points(lab, moving, max_points = max_points)
  ref <- if (mirror) {
    mirror_contralateral(lab, labels = reference, midline = midline,
                         max_points = max_points)
  } else {
    fragment_points(lab, reference, max_points = max_points)
  }
  fit <- register_rigid_icp(mov, ref, ...)
  # displacement: template -> current = inverse of (current -> template)
  Rd <- t(fit$rotation)
  c_now <- colMeans(fragment_points(lab, moving, surface = FALSE, max_points = 1e6))
  c_tmp <- drop(fit$rotation %*% c_now) + fit$translation
  ang <- rotation_angle(Rd)
  ax <- c(Rd[3, 2] - Rd[2, 3], Rd[1, 3] - Rd[3, 1], Rd[2, 1] - Rd[1, 2])
  ax <- if (sum(ax^2) > 1e-12) unit(ax) else c(NA_real_, NA_real_, NA_real_)
  # Rd = Rz Ry Rx
  ry <- asin(-max(-1, min(1, Rd[3, 1])))
  rx <- atan2(Rd[3, 2], Rd[3, 3])
  rz <- atan2(Rd[2, 1], Rd[1, 1])
  sh <- c_now - c_tmp
  out <- tibble::tibble(rotation_deg = ang, axis_x = ax[1], axis_y = ax[2],
                        axis_z = ax[3], rot_x_deg = rx * 180 / pi,
                        rot_y_deg = ry * 180 / pi, rot_z_deg = rz * 180 / pi,
                        translation_mm = sqrt(sum(sh^2)), dx = sh[1], dy = sh[2],
                        dz = sh[3], rmse_mm = fit$rmse_mm,
                        converged = fit$converged)
  attr(out, "registration") <- fit
  out
}
