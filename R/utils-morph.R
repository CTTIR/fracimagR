# Binary morphology and point helpers shared by the CT fracture functions.
# Everything works on logical 3D arrays; structuring elements are balls in
# millimetres, so anisotropic voxels are handled.

# Integer voxel offsets of a ball of `radius_mm` on a grid with `pixdim`.
morph_offsets <- function(radius_mm, pixdim) {
  r <- floor(radius_mm / pixdim + 1e-9)
  pixdim[!is.finite(pixdim)] <- 0     # Inf: no neighbours along that axis
  g <- as.matrix(expand.grid(i = -r[1]:r[1], j = -r[2]:r[2], k = -r[3]:r[3]))
  d2 <- (g[, 1] * pixdim[1])^2 + (g[, 2] * pixdim[2])^2 + (g[, 3] * pixdim[3])^2
  g[d2 <= radius_mm^2 + 1e-9, , drop = FALSE]
}

# Shift a 3D array by (di, dj, dk) voxels, filling with `fill`.
morph_shift <- function(x, di, dj, dk, fill = FALSE) {
  d <- dim(x)
  out <- array(fill, d)
  if (abs(di) >= d[1] || abs(dj) >= d[2] || abs(dk) >= d[3]) return(out)
  si <- function(n, s) if (s >= 0) seq_len(max(0, n - s)) else seq.int(1 - s, n)
  ti <- function(n, s) if (s >= 0) seq.int(1 + s, length.out = max(0, n - s)) else seq_len(n + s)
  src <- list(si(d[1], di), si(d[2], dj), si(d[3], dk))
  dst <- list(ti(d[1], di), ti(d[2], dj), ti(d[3], dk))
  if (any(lengths(src) == 0L)) return(out)
  out[dst[[1]], dst[[2]], dst[[3]]] <- x[src[[1]], src[[2]], src[[3]], drop = FALSE]
  out
}

morph_as3d <- function(x) {
  if (length(dim(x)) == 2L) dim(x) <- c(dim(x), 1L)
  x
}

morph_dilate <- function(x, radius_mm, pixdim) {
  x <- morph_as3d(x != 0 & !is.na(x))
  if (radius_mm <= 0) return(x)
  off <- morph_offsets(radius_mm, pixdim)
  out <- x
  for (r in seq_len(nrow(off))) {
    if (all(off[r, ] == 0)) next
    out <- out | morph_shift(x, off[r, 1], off[r, 2], off[r, 3], FALSE)
  }
  out
}

morph_erode <- function(x, radius_mm, pixdim) {
  x <- morph_as3d(x != 0 & !is.na(x))
  if (radius_mm <= 0) return(x)
  off <- morph_offsets(radius_mm, pixdim)
  out <- x
  for (r in seq_len(nrow(off))) {
    if (all(off[r, ] == 0)) next
    out <- out & morph_shift(x, off[r, 1], off[r, 2], off[r, 3], FALSE)
  }
  out
}

morph_open <- function(x, radius_mm, pixdim) {
  morph_dilate(morph_erode(x, radius_mm, pixdim), radius_mm, pixdim)
}

morph_close <- function(x, radius_mm, pixdim) {
  morph_erode(morph_dilate(x, radius_mm, pixdim), radius_mm, pixdim)
}

# Fill enclosed holes: background not 6-connected to the array border.
# `planes = 3` fills slice by slice along the third axis (2D holes, e.g.
# the spinal canal in axial slices); `NULL` fills in 3D.
morph_fill_holes <- function(x, planes = NULL) {
  x <- morph_as3d(x != 0 & !is.na(x))
  if (!is.null(planes)) {
    d <- dim(x)
    for (k in seq_len(d[3])) {
      s <- x[, , k]
      if (!any(s)) next
      x[, , k] <- morph_fill_holes(array(s, c(d[1], d[2], 1L)))[, , 1]
    }
    return(x)
  }
  bg <- label_components(!x, connectivity = 6L)
  d <- dim(x)
  # border faces of axes longer than one voxel (a single slice is 2D)
  edge <- unique(c(if (d[1] > 1) bg[c(1, d[1]), , ],
                   if (d[2] > 1) bg[, c(1, d[2]), ],
                   if (d[3] > 1) bg[, , c(1, d[3])]))
  x | (bg > 0 & !bg %in% edge)
}

# Boundary voxels: foreground with a 6-neighbour in the background.
morph_boundary <- function(x) {
  x <- morph_as3d(x != 0 & !is.na(x))
  inner <- x
  for (s in list(c(1, 0, 0), c(-1, 0, 0), c(0, 1, 0), c(0, -1, 0),
                 c(0, 0, 1), c(0, 0, -1))) {
    inner <- inner & morph_shift(x, s[1], s[2], s[3], FALSE)
  }
  x & !inner
}

# World (RAS mm) coordinates of the TRUE voxels of a logical array on the
# grid of `img`.
mask_points <- function(img, sel) {
  idx <- which(sel)
  if (!length(idx)) return(matrix(numeric(0), 0, 3, dimnames = list(NULL, c("x", "y", "z"))))
  ijk <- arrayInd(idx, dim(sel))
  voxel_to_world(img, ijk)
}

# Crop box (with margin, in voxels) around TRUE voxels.
morph_bbox <- function(sel, margin = 0L) {
  d <- dim(sel)
  idx <- arrayInd(which(sel), d)
  lo <- pmax(1L, apply(idx, 2, min) - margin)
  hi <- pmin(d, apply(idx, 2, max) + margin)
  list(lo = lo, hi = hi)
}

# Sub-image of a frx_image inside a box, with the affine shifted.
crop_image <- function(img, box) {
  i <- box$lo[1]:box$hi[1]
  j <- box$lo[2]:box$hi[2]
  k <- box$lo[3]:box$hi[3]
  aff <- img$affine
  aff[1:3, 4] <- aff[1:3, 4] + aff[1:3, 1:3] %*% (box$lo - 1)
  new_frx_image(img$data[i, j, k, drop = FALSE], img$pixdim, aff, img$path)
}

# Principal axes of a point cloud: list(centre, axes (columns, by
# decreasing variance), sd).
pca_axes <- function(p) {
  centre <- colMeans(p)
  if (nrow(p) < 3L) {
    return(list(centre = centre, axes = diag(3), sd = c(0, 0, 0)))
  }
  e <- eigen(stats::cov(p), symmetric = TRUE)
  list(centre = centre, axes = e$vectors, sd = sqrt(pmax(e$values, 0)))
}

unit <- function(v) v / sqrt(sum(v^2))

cross3 <- function(a, b) {
  c(a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3],
    a[1] * b[2] - a[2] * b[1])
}

# Extent of one voxel along a world direction `u` (mm), from the affine.
voxel_extent <- function(img, u) {
  sum(abs(crossprod(img$affine[1:3, 1:3], u)))
}

# Resolve a label image plus checks for fragment-style functions.
resolve_label_image <- function(mask, pixdim = NULL, arg = rlang::caller_arg(mask),
                                call = rlang::caller_env()) {
  img <- resolve_image(mask, pixdim, arg = arg, call = call)
  v <- img$data
  if (!(is.numeric(v) || is.logical(v))) {
    cli::cli_abort("{.arg {arg}} must hold numeric labels.",
                   class = "fracimagR_error_input", call = call)
  }
  img$data[is.na(img$data)] <- 0
  if (is.logical(img$data)) img$data <- img$data * 1L
  if (any(img$data != round(img$data))) {
    cli::cli_abort("{.arg {arg}} must hold whole-number labels.",
                   class = "fracimagR_error_input", call = call)
  }
  img
}

check_labels_present <- function(img, labels, arg = "labels",
                                 call = rlang::caller_env()) {
  if (!is.numeric(labels) || !length(labels) || anyNA(labels)) {
    cli::cli_abort("{.arg {arg}} must be label numbers.",
                   class = "fracimagR_error_input", call = call)
  }
  missing <- labels[!labels %in% img$data]
  if (length(missing)) {
    cli::cli_abort("Label{?s} {.val {missing}} not found in the mask.",
                   class = "fracimagR_error_input", call = call)
  }
  invisible(labels)
}

check_positive_number <- function(x, arg = rlang::caller_arg(x),
                                  call = rlang::caller_env(), zero = FALSE) {
  ok <- is.numeric(x) && length(x) == 1L && is.finite(x) &&
    (if (zero) x >= 0 else x > 0)
  if (!ok) {
    cli::cli_abort("{.arg {arg}} must be a single {if (zero) 'non-negative' else 'positive'} number.",
                   class = "fracimagR_error_input", call = call)
  }
  invisible(x)
}
