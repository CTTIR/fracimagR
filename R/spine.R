#' VerSe Vertebra Labels
#'
#' The label values of the VerSe vertebra segmentation datasets (Loeffler
#' et al. 2020, Sekuboyina et al. 2021): 1-7 C1-C7, 8-19 T1-T12, 20-24
#' L1-L5, 25 L6 and 28 T13 (transitional vertebrae). Column `order` gives
#' the cranio-caudal position (T13 between T12 and L1), which
#' [vertebral_frame()] and [genant_from_mask()] use to find neighbouring
#' vertebrae.
#'
#' @return Tibble with `label`, `name`, `description`, `region` and
#'   `order`.
#' @references Loeffler MT, Sekuboyina A, Jacob A, et al. (2020). A vertebral
#'   segmentation dataset with fracture grading. *Radiology: Artificial
#'   Intelligence* 2(4):e190138. \doi{10.1148/ryai.2020190138}
#'
#'   Sekuboyina A, Husseini ME, Bayat A, et al. (2021). VerSe: a vertebrae
#'   labelling and segmentation benchmark for multi-detector CT images.
#'   *Medical Image Analysis* 73:102166.
#'   \doi{10.1016/j.media.2021.102166}
#' @export
#' @examples
#' verse_labels()
verse_labels <- function() {
  name <- c(paste0("C", 1:7), paste0("T", 1:12), paste0("L", 1:6), "T13")
  label <- c(1:25, 28L)
  region <- c(rep("cervical", 7), rep("thoracic", 12), rep("lumbar", 6), "thoracic")
  ord <- c(1:19, 21:26, 20)
  out <- tibble::tibble(label = as.integer(label), name = name,
                        description = paste(c(rep("Cervical vertebra", 7),
                                              rep("Thoracic vertebra", 12),
                                              rep("Lumbar vertebra", 6),
                                              "Thoracic vertebra"), name),
                        region = region, order = as.integer(ord))
  out[order(out$label), ]
}

#' Local Frame of a Vertebra
#'
#' Builds an orthonormal frame for a vertebra in a label map: the
#' superior-inferior axis follows the spine through the centroids of the
#' neighbouring vertebrae (above and below in VerSe order, see
#' [verse_labels()]), or the world superior direction when there is no
#' neighbour; the anterior axis is the world anterior direction made
#' orthogonal to it; the right axis completes the right-handed frame. The
#' frame turns with the curvature of the spine in the sagittal and coronal
#' planes; axial rotation of the vertebra is assumed to be small.
#'
#' @param mask Label map: `frx_image`, NIfTI path or array (with `pixdim`).
#' @param label Integer. The vertebra.
#' @param neighbours Integer vector of length 2: the labels of the vertebrae
#'   above and below (`NA` when absent). Default from the VerSe order.
#' @param si Optional numeric vector of length 3: a superior direction in
#'   world coordinates, used instead of the neighbours.
#' @param pixdim Voxel size in mm for a plain array.
#' @return A list with `centre` (centroid, world mm), `si`, `ap` and `lr`
#'   (unit vectors in RAS world coordinates) and `neighbours`.
#' @seealso [vertebral_heights()]
#' @export
#' @examples
#' m <- frx_example("spine_wedge", "mask")
#' vertebral_frame(m, 21)
vertebral_frame <- function(mask, label, neighbours = NULL, si = NULL,
                            pixdim = NULL) {
  img <- resolve_label_image(mask, pixdim)
  vertebral_frame_img(img, label, neighbours, si)
}

vertebral_frame_img <- function(img, label, neighbours = NULL, si = NULL,
                                centroids = NULL) {
  if (!is.numeric(label) || length(label) != 1L || is.na(label)) {
    cli::cli_abort("{.arg label} must be one label number.",
                   class = "fracimagR_error_input")
  }
  centroids <- centroids %||% label_centroids(img)
  if (!as.character(label) %in% rownames(centroids)) {
    cli::cli_abort("Label {.val {label}} not found in the mask.",
                   class = "fracimagR_error_input")
  }
  centre <- centroids[as.character(label), ]
  if (is.null(neighbours)) neighbours <- verse_neighbours(label)
  if (is.null(si)) {
    have <- !is.na(neighbours) & as.character(neighbours) %in% rownames(centroids)
    if (have[1] && have[2]) {
      si <- centroids[as.character(neighbours[1]), ] - centroids[as.character(neighbours[2]), ]
    } else if (have[1]) {
      si <- centroids[as.character(neighbours[1]), ] - centre
    } else if (have[2]) {
      si <- centre - centroids[as.character(neighbours[2]), ]
    } else {
      si <- c(0, 0, 1)
    }
  }
  if (!is.numeric(si) || length(si) != 3L || any(!is.finite(si)) || sum(si^2) == 0) {
    cli::cli_abort("{.arg si} must be a non-zero vector of length 3.",
                   class = "fracimagR_error_input")
  }
  si <- unit(as.numeric(si))
  if (si[3] < 0) si <- -si
  ap <- c(0, 1, 0) - sum(c(0, 1, 0) * si) * si
  if (sum(ap^2) < 1e-8) ap <- c(0, 0, 1) - sum(c(0, 0, 1) * si) * si
  ap <- unit(ap)
  lr <- unit(cross3(ap, si))
  list(centre = unname(centre), si = si, ap = ap, lr = lr,
       neighbours = neighbours)
}

# Labels above and below in VerSe order (NA if none).
verse_neighbours <- function(label) {
  v <- verse_labels()
  o <- v$order[match(label, v$label)]
  if (is.na(o)) return(c(NA_integer_, NA_integer_))
  c(v$label[match(o - 1L, v$order)], v$label[match(o + 1L, v$order)])
}

# Centroids (world mm) of all non-zero labels, rows named by label.
label_centroids <- function(img) {
  v <- as.vector(img$data)
  idx <- which(v != 0)
  if (!length(idx)) {
    return(matrix(numeric(0), 0, 3))
  }
  lab <- v[idx]
  ijk <- arrayInd(idx, dim(img$data))
  out <- rowsum(ijk, lab) / as.vector(table(lab)[as.character(sort(unique(lab)))])
  w <- voxel_to_world(img, out)
  rownames(w) <- rownames(out)
  w
}

#' Vertebral Body Heights
#'
#' Measures the anterior, middle and posterior heights (Ha, Hm, Hp) of
#' vertebral bodies from a segmentation, for semiquantitative grading after
#' Genant et al. (1993) and quantitative morphometry. The mask may hold whole
#' vertebrae (as VerSe or TotalSegmentator `vertebrae_*`) or vertebral bodies
#' only.
#'
#' For each vertebra a local frame is built ([vertebral_frame()]). Within a
#' mid-sagittal band (`band_mm` wide, centred on the vertebra) the voxels are
#' grouped into columns along the anterior-posterior and right-left axes,
#' and the height of each column is its extent along the superior-inferior
#' axis (from the first to the last voxel, plus one voxel). The vertebral
#' body is the anterior run of columns whose height is at least
#' `body_fraction` of the tallest column in front of the spinal canal (so
#' tall posterior elements do not cut off a wedged body); the canal ends it, so
#' posterior elements and a retropulsed fragment lower than that are left
#' out. Ha, Hm and Hp are the median column heights in slabs centred at
#' `positions` (fractions of the body depth from the anterior surface; the
#' slab width is `slab` times the depth). This follows the height-loss
#' approach of automated CT morphometry (Burns et al. 2017); the slab
#' positions are a choice and should be reported.
#'
#' @param mask Label map: `frx_image`, NIfTI path or array (with `pixdim`).
#' @param labels Integer vector of vertebra labels. Default: all labels in
#'   the mask.
#' @param band_mm Width of the mid-sagittal band in mm. Default 6.
#' @param positions Numeric vector of length 3: slab centres for Ha, Hm and
#'   Hp as fractions of the body depth from anterior. Default
#'   `c(0.1, 0.5, 0.9)`.
#' @param slab Slab width as a fraction of the body depth. Default 0.1.
#' @param body_fraction Columns lower than this fraction of the tallest
#'   column do not belong to the body. Default 0.5.
#' @param pixdim Voxel size in mm for a plain array.
#' @return Tibble with one row per vertebra: `label`, `name` (VerSe name if
#'   the label is a VerSe label), `ha_mm`, `hm_mm`, `hp_mm`, `depth_mm`
#'   (body depth in the band), `ha_hp`, `hm_hp` (ratios), the centroid
#'   `x`, `y`, `z` and `n_voxels`. Rows with `NA` heights carry a message in
#'   `note`.
#' @references Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral
#'   fracture assessment using a semiquantitative technique. *Journal of
#'   Bone and Mineral Research* 8(9):1137-1148.
#'   \doi{10.1002/jbmr.5650080915}
#'
#'   Burns JE, Yao J, Summers RM (2017). Vertebral body compression
#'   fractures and bone density: automated detection and classification on
#'   CT images. *Radiology* 284(3):788-797. \doi{10.1148/radiol.2017162100}
#' @seealso [genant_from_mask()], [plot_vertebral_heights()]
#' @export
#' @examples
#' m <- frx_example("spine_wedge", "mask")
#' vertebral_heights(m)
#' frx_example_truth("spine")[1:3, ]
vertebral_heights <- function(mask, labels = NULL, band_mm = 6,
                              positions = c(0.1, 0.5, 0.9), slab = 0.1,
                              body_fraction = 0.5, pixdim = NULL) {
  img <- resolve_label_image(mask, pixdim)
  check_positive_number(band_mm)
  check_positive_number(slab)
  check_positive_number(body_fraction)
  if (!is.numeric(positions) || length(positions) != 3L ||
      any(!is.finite(positions)) || any(positions < 0 | positions > 1)) {
    cli::cli_abort("{.arg positions} must be 3 fractions between 0 and 1.",
                   class = "fracimagR_error_input")
  }
  present <- sort(unique(as.vector(img$data[img$data != 0])))
  labels <- labels %||% present
  check_labels_present(img, labels)
  cents <- body_centroids(img, present, band_mm, body_fraction)
  rows <- lapply(labels, function(l) {
    fr <- vertebral_frame_img(img, l, centroids = cents)
    body <- vertebral_body_columns(img, l, fr, band_mm, body_fraction)
    h <- if (is.null(body$cols)) rep(NA_real_, 3) else
      vapply(positions, function(p) slab_height(body, p, slab), numeric(1))
    tibble::tibble(label = as.integer(l),
                   name = verse_labels()$name[match(l, verse_labels()$label)],
                   ha_mm = h[1], hm_mm = h[2], hp_mm = h[3],
                   depth_mm = body$depth %||% NA_real_,
                   ha_hp = h[1] / h[3], hm_hp = h[2] / h[3],
                   x = fr$centre[1], y = fr$centre[2], z = fr$centre[3],
                   n_voxels = sum(img$data == l),
                   note = body$note %||% NA_character_)
  })
  dplyr::bind_rows(rows)
}

# Columns of a vertebra in its local frame. Returns list(cols = tibble of
# columns (a, l, smin, smax, height) inside the body, a_front (anterior
# surface), depth, ext (voxel extents along ap and si), pts = local
# coordinates of the body voxels).
vertebral_body_columns <- function(img, label, fr, band_mm, body_fraction,
                                   full_width = FALSE) {
  sel <- img$data == label
  box <- morph_bbox(sel, 1L)
  sub <- crop_image(img, box)
  p <- mask_points(sub, sub$data == label)
  rel <- sweep(p, 2, fr$centre)
  s <- drop(rel %*% fr$si)
  a <- drop(rel %*% fr$ap)
  l <- drop(rel %*% fr$lr)
  ext_si <- voxel_extent(img, fr$si)
  ext_ap <- voxel_extent(img, fr$ap)
  ext_lr <- voxel_extent(img, fr$lr)
  # Columns are binned at the coarsest voxel size: with anisotropic voxels
  # and a tilted frame, finer bins catch only part of a column's height.
  bin_a <- max(img$pixdim)
  l_mid <- stats::median(l)
  in_band <- abs(l - l_mid) <= band_mm / 2
  if (sum(in_band) < 10L) {
    return(list(note = "too few voxels in the mid-sagittal band"))
  }
  bin_l <- bin_a
  col_id <- function(keep) {
    paste(round(a[keep] / bin_a), round((l[keep] - l_mid) / bin_l))
  }
  cols_of <- function(keep) {
    id <- col_id(keep)
    smin <- tapply(s[keep], id, min)
    smax <- tapply(s[keep], id, max)
    ac <- tapply(a[keep], id, mean)
    lc <- tapply(l[keep], id, mean)
    tibble::tibble(a = as.numeric(ac), l = as.numeric(lc),
                   smin = as.numeric(smin), smax = as.numeric(smax),
                   height = as.numeric(smax - smin) + ext_si)
  }
  # the mid-sagittal band is pooled into one column per AP bin
  bin_l <- band_mm + bin_a
  band_cols <- cols_of(in_band)
  bin_l <- bin_a
  # height profile along AP (median over the band per AP bin)
  abin <- round(band_cols$a / bin_a)
  prof <- tapply(band_cols$height, abin, stats::median)
  bins <- as.integer(names(prof))
  o <- order(bins, decreasing = TRUE)
  bins <- bins[o]
  prof <- prof[o]
  # anterior component: contiguous bins from the anterior surface back to
  # the first gap (the spinal canal). The height threshold is relative to
  # the tallest column of this component, so that tall posterior elements
  # do not cut off a wedged or compressed body.
  comp <- c(TRUE, cumsum(-diff(bins) > 2L) == 0L)
  ok <- comp & prof >= body_fraction * max(prof[comp])
  # anterior run: from the most anterior qualifying bin backwards, allowing
  # single missing bins
  start <- which(ok)[1]
  run <- bins[start]
  for (i in seq.int(start + 1L, length.out = max(0L, length(bins) - start))) {
    if (!ok[i] || bins[i - 1L] - bins[i] > 2L) break
    run <- c(run, bins[i])
  }
  a_front <- max(run) * bin_a + ext_ap / 2
  a_back <- min(run) * bin_a - ext_ap / 2
  depth <- a_front - a_back
  keep_cols <- round(band_cols$a / bin_a) %in% run
  in_body <- a >= a_back & a <= a_front
  out <- list(cols = band_cols[keep_cols, , drop = FALSE], a_front = a_front,
              a_back = a_back, depth = depth, ext_si = ext_si, ext_ap = ext_ap,
              s = s[in_body], a = a[in_body], l = l[in_body], l_mid = l_mid,
              in_body_index = in_body, points = p, box = box)
  if (full_width) {
    out$cols_full <- cols_of(in_body)
  }
  out
}

# Centroids of the vertebral bodies (second pass: the frames of the first
# pass use whole-vertebra centroids, which posterior elements of different
# size tilt). Labels without a body keep the vertebra centroid.
body_centroids <- function(img, labels, band_mm = 6, body_fraction = 0.5) {
  cents <- label_centroids(img)
  out <- cents
  for (l in labels) {
    fr <- vertebral_frame_img(img, l, centroids = cents)
    b <- vertebral_body_columns(img, l, fr, band_mm, body_fraction)
    if (!is.null(b$points)) {
      out[as.character(l), ] <- colMeans(b$points[b$in_body_index, , drop = FALSE])
    }
  }
  out
}

slab_height <- function(body, p, slab) {
  centre <- body$a_front - p * body$depth
  half <- max(slab * body$depth / 2, body$ext_ap / 2)
  h <- body$cols$height[abs(body$cols$a - centre) <= half + 1e-9]
  if (!length(h)) return(NA_real_)
  stats::median(h)
}

#' Genant Grades from a Vertebra Segmentation
#'
#' Measures vertebral body heights with [vertebral_heights()] and grades
#' them with [genant_grade()]: the height reduction of the lowest of Ha,
#' Hm and Hp against a reference height. With `ref = "posterior"` the
#' reference is the vertebra's own posterior height (wedge and biconcave
#' deformities); with `ref = "adjacent_mean"` it is the mean posterior
#' height of the neighbouring vertebrae above and below (VerSe order) that
#' are present in the mask, which also detects crush deformities where all
#' heights are reduced. `ref = "both"` grades each vertebra by the larger
#' of the two reductions (posterior reference where no neighbour is
#' present); on the VerSe'19 test split this rule agreed best with the
#' readers' grades (see the open-data validation article). Grading from
#' heights only is an approximation of
#' the visual semiquantitative method, which also weighs projected area and
#' shape.
#'
#' @inheritParams vertebral_heights
#' @param ref Character. `"posterior"`, `"adjacent_mean"` or `"both"` (the
#'   larger reduction of the two). See [genant_grade()].
#' @param ... Passed to [genant_grade()] (e.g. `boundary`).
#' @return The tibble of [vertebral_heights()] with the columns of
#'   [genant_grade()] added (the reductions, grade and morphology) and
#'   `reference` (`"posterior"` or `"adjacent_mean"`, the reference used).
#' @references Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral
#'   fracture assessment using a semiquantitative technique. *Journal of
#'   Bone and Mineral Research* 8(9):1137-1148.
#'   \doi{10.1002/jbmr.5650080915}
#' @export
#' @examples
#' genant_from_mask(frx_example("spine_wedge", "mask"))
#' # a crush deformity needs the neighbours as reference
#' genant_from_mask(frx_example("spine_crush", "mask"), ref = "adjacent_mean")
#' genant_from_mask(frx_example("spine_crush", "mask"), ref = "both")
genant_from_mask <- function(mask, labels = NULL,
                             ref = c("posterior", "adjacent_mean", "both"),
                             band_mm = 6, positions = c(0.1, 0.5, 0.9),
                             slab = 0.1, body_fraction = 0.5, pixdim = NULL,
                             ...) {
  ref <- rlang::arg_match(ref)
  img <- resolve_label_image(mask, pixdim)
  present <- sort(unique(as.vector(img$data[img$data != 0])))
  labels <- labels %||% present
  h_all <- vertebral_heights(img, labels = present, band_mm = band_mm,
                             positions = positions, slab = slab,
                             body_fraction = body_fraction)
  h <- h_all[match(labels, h_all$label), ]
  adj <- vapply(h$label, function(l) {
    nb <- verse_neighbours(l)
    hp <- h_all$hp_mm[match(nb, h_all$label)]
    if (all(is.na(hp))) NA_real_ else mean(hp, na.rm = TRUE)
  }, numeric(1))
  g_post <- if (ref != "adjacent_mean") {
    genant_grade(h$ha_mm, h$hm_mm, h$hp_mm, ref = "posterior", ...)
  }
  g_adj <- if (ref != "posterior") {
    genant_grade(h$ha_mm, h$hm_mm, h$hp_mm, ref = "adjacent_mean",
                 ref_height = adj, ...)
  }
  if (ref == "posterior") {
    g <- g_post
    g$reference <- rep("posterior", nrow(g))
  } else if (ref == "adjacent_mean") {
    g <- g_adj
    g$reference <- rep("adjacent_mean", nrow(g))
  } else {
    use_adj <- !is.na(g_adj$reduction_pct) &
      (is.na(g_post$reduction_pct) | g_adj$reduction_pct > g_post$reduction_pct)
    g <- g_post
    g[use_adj, ] <- g_adj[use_adj, ]
    g$reference <- ifelse(use_adj, "adjacent_mean", "posterior")
  }
  dplyr::bind_cols(h, g[, setdiff(names(g), names(h)), drop = FALSE])
}

#' Kyphosis Angle from Vertebral Endplates
#'
#' The sagittal Cobb angle between the superior endplate of the `upper`
#' vertebra and the inferior endplate of the `lower` vertebra, as recommended
#' for thoracolumbar fractures by Keynan et al. (2006). With `upper` equal to
#' `lower` it is the wedge angle of one vertebra. Each endplate is the set
#' of highest (or lowest) body voxels per column over the central part of
#' the body; a plane is fitted by least squares and its sagittal slope is
#' compared in a common frame (superior-inferior axis from the centroid of
#' `lower` to that of `upper`, or the frame of the vertebra when both are
#' the same). Positive values are kyphosis (endplates converging
#' anteriorly).
#'
#' @inheritParams vertebral_heights
#' @param upper,lower Integer labels of the upper and lower vertebra.
#' @param width_fraction Fraction of the body width used for the endplate
#'   fit (centred). Default 0.6.
#' @return A one-row tibble: `upper`, `lower`, `angle_deg`, the sagittal
#'   slopes of both endplates in degrees and the root mean square residuals
#'   of the plane fits (mm).
#' @references Keynan O, Fisher CG, Vaccaro A, et al. (2006). Radiographic
#'   measurement parameters in thoracolumbar fractures: a systematic review
#'   and consensus statement of the Spine Trauma Study Group. *Spine*
#'   31(5):E156-E165. \doi{10.1097/01.brs.0000201261.94907.0d}
#' @export
#' @examples
#' m <- frx_example("spine_wedge", "mask")
#' kyphosis_angle(m, upper = 21, lower = 21)   # wedge angle of L2
#' kyphosis_angle(m, upper = 20, lower = 22)   # L1 to L3
kyphosis_angle <- function(mask, upper, lower = upper, width_fraction = 0.6,
                           body_fraction = 0.5, pixdim = NULL) {
  img <- resolve_label_image(mask, pixdim)
  check_labels_present(img, c(upper, lower))
  cents <- label_centroids(img)
  if (upper == lower) {
    fr <- vertebral_frame_img(img, upper, centroids = cents)
  } else {
    fr <- vertebral_frame_img(img, upper, centroids = cents,
                              si = cents[as.character(upper), ] - cents[as.character(lower), ])
  }
  plate <- function(label, top) {
    f <- fr
    f$centre <- cents[as.character(label), ]
    body <- vertebral_body_columns(img, label, f, band_mm = 6,
                                   body_fraction = body_fraction)
    if (is.null(body$s)) return(NULL)
    w <- diff(range(body$l))
    keep <- abs(body$l - body$l_mid) <= width_fraction * w / 2
    bin <- min(img$pixdim)
    id <- paste(round(body$a[keep] / bin), round(body$l[keep] / bin))
    s <- if (top) tapply(body$s[keep], id, max) else tapply(body$s[keep], id, min)
    a <- tapply(body$a[keep], id, mean)
    l <- tapply(body$l[keep], id, mean)
    fit <- stats::lm(as.numeric(s) ~ as.numeric(a) + as.numeric(l))
    list(slope = stats::coef(fit)[2], rms = sqrt(mean(stats::residuals(fit)^2)))
  }
  sup <- plate(upper, TRUE)
  inf <- plate(lower, FALSE)
  if (is.null(sup) || is.null(inf)) {
    cli::cli_abort("Endplates could not be found.", class = "fracimagR_error_input")
  }
  ang_sup <- atan(sup$slope) * 180 / pi
  ang_inf <- atan(inf$slope) * 180 / pi
  tibble::tibble(upper = as.integer(upper), lower = as.integer(lower),
                 angle_deg = unname(ang_inf - ang_sup),
                 superior_slope_deg = unname(ang_sup),
                 inferior_slope_deg = unname(ang_inf),
                 superior_rms_mm = sup$rms, inferior_rms_mm = inf$rms)
}

#' Spinal Canal Compromise
#'
#' The percentage narrowing of the spinal canal at an injured level compared
#' with the mean of the adjacent levels, as defined in the consensus of
#' Keynan et al. (2006): `100 * (1 - A_injured / mean(A_adjacent))`. Canal
#' areas are measured per axial slice (array slices along the axis closest
#' to the world superior direction): either from a canal mask (`canal`, for
#' example a manual segmentation or TotalSegmentator's `spinal_cord` as a
#' proxy) within the slice range of each vertebra, or, without one, as the
#' area enclosed by the vertebra in each slice (holes of the vertebra label,
#' where the posterior arch closes the canal). At the adjacent levels the
#' largest hole of a slice is the canal; at the injured level the hole whose
#' centre lies nearest (within 10 mm) to the canal centre of the adjacent
#' levels, so that other enclosed regions, such as a depressed endplate seen
#' as a ring, are not counted. The injured level takes the smallest slice
#' area (the level of maximal compromise), adjacent levels the median.
#'
#' @inheritParams vertebral_heights
#' @param level Integer. Label of the injured vertebra.
#' @param adjacent Integer labels of the reference vertebrae. Default: the
#'   VerSe neighbours present in the mask.
#' @param canal Optional canal mask on the same grid.
#' @return A tibble with one row per vertebra (`label`, `role`,
#'   `canal_area_mm2`, `n_slices`) and the attribute `compromise_pct`; the
#'   injured row also carries `compromise_pct`.
#' @references Keynan O, Fisher CG, Vaccaro A, et al. (2006). Radiographic
#'   measurement parameters in thoracolumbar fractures: a systematic review
#'   and consensus statement of the Spine Trauma Study Group. *Spine*
#'   31(5):E156-E165. \doi{10.1097/01.brs.0000201261.94907.0d}
#' @export
#' @examples
#' canal_compromise(frx_example("spine_burst", "mask"), level = 21)
canal_compromise <- function(mask, level, adjacent = NULL, canal = NULL,
                             pixdim = NULL) {
  img <- resolve_label_image(mask, pixdim)
  check_labels_present(img, level, arg = "level")
  if (is.null(adjacent)) {
    adjacent <- verse_neighbours(level)
    adjacent <- adjacent[!is.na(adjacent) & adjacent %in% img$data]
  }
  if (!length(adjacent)) {
    cli::cli_abort("No adjacent vertebra found; give {.arg adjacent}.",
                   class = "fracimagR_error_input")
  }
  check_labels_present(img, adjacent, arg = "adjacent")
  cmask <- if (!is.null(canal)) resolve_paired_image(canal, img, arg = "canal")$data != 0
  # slice axis: the array axis closest to world superior
  ax <- which.max(abs(img$affine[3, 1:3]))
  perm <- c(setdiff(1:3, ax), ax)
  lab <- aperm(img$data, perm)
  if (!is.null(cmask)) cmask <- aperm(cmask, perm)
  px <- img$pixdim[setdiff(1:3, ax)]
  area_px <- prod(px)
  # Holes of each slice of a vertebra, as connected components with their
  # in-plane centroid (mm). The canal is the largest hole at the adjacent
  # levels; at the injured level it is the hole nearest to their canal
  # centre, so that other holes (e.g. a depressed endplate seen as a ring)
  # are not mistaken for the canal.
  holes <- function(l) {
    sel <- lab == l
    ks <- which(apply(sel, 3, any))
    out <- lapply(ks, function(k) {
      if (!is.null(cmask)) {
        w <- which(cmask[, , k], arr.ind = TRUE)
        if (!nrow(w)) return(NULL)
        return(data.frame(k = k, area = nrow(w) * area_px,
                          ci = mean(w[, 1]) * px[1], cj = mean(w[, 2]) * px[2]))
      }
      s <- sel[, , k]
      d2 <- dim(s)
      hole <- morph_fill_holes(array(s, c(d2, 1L)))[, , 1] & !s
      if (!any(hole)) return(NULL)
      cc <- label_components(array(hole, c(d2, 1L)), connectivity = 6L)[, , 1]
      ids <- sort(unique(cc[cc > 0]))
      w <- which(cc > 0, arr.ind = TRUE)
      g <- cc[cc > 0]
      data.frame(k = k, area = as.numeric(tabulate(match(g, ids))) * area_px,
                 ci = as.numeric(tapply(w[, 1], g, mean)) * px[1],
                 cj = as.numeric(tapply(w[, 2], g, mean)) * px[2])
    })
    do.call(rbind, out)
  }
  adj_holes <- lapply(adjacent, function(l) {
    h <- holes(l)
    if (is.null(h)) return(NULL)
    h[stats::ave(h$area, h$k, FUN = max) == h$area, , drop = FALSE]
  })
  all_adj <- do.call(rbind, adj_holes)
  centre <- if (!is.null(all_adj) && nrow(all_adj)) {
    c(stats::median(all_adj$ci), stats::median(all_adj$cj))
  } else NULL
  rows <- lapply(c(level, adjacent), function(l) {
    inj <- l == level
    h <- if (inj) holes(l) else adj_holes[[match(l, adjacent)]]
    a <- numeric()
    if (!is.null(h) && nrow(h)) {
      if (inj && !is.null(centre)) {
        h$d <- sqrt((h$ci - centre[1])^2 + (h$cj - centre[2])^2)
        h <- h[h$d <= 10, , drop = FALSE]
        h <- h[stats::ave(h$d, h$k, FUN = min) == h$d, , drop = FALSE]
      }
      a <- h$area
    }
    tibble::tibble(label = as.integer(l),
                   role = if (inj) "injured" else "adjacent",
                   canal_area_mm2 = if (!length(a)) NA_real_ else if (inj) min(a) else stats::median(a),
                   n_slices = length(a))
  })
  out <- dplyr::bind_rows(rows)
  ref <- mean(out$canal_area_mm2[out$role == "adjacent"], na.rm = TRUE)
  pct <- 100 * (1 - out$canal_area_mm2[1] / ref)
  out$compromise_pct <- c(pct, rep(NA_real_, nrow(out) - 1L))
  attr(out, "compromise_pct") <- pct
  out
}

#' Trabecular Attenuation of a Vertebral Body
#'
#' Mean CT attenuation (HU) of the trabecular bone of a vertebral body, for
#' opportunistic screening of low bone mineral density at L1 after
#' Pickhardt et al. (2013): in their cohort a threshold of 160 HU or less
#' gave about 90 % sensitivity and 110 HU or less more than 90 %
#' specificity for osteoporosis (by DXA). The region is the vertebral body
#' found as in [vertebral_heights()] (full width), eroded by `margin_mm` to
#' avoid the cortex, within a slab of `slab_mm` around the mid-height of the
#' body. Pickhardt et al. placed a single axial oval region in the anterior
#' body; this volumetric version averages more voxels. Contrast phase and
#' scanner calibration change HU values; thresholds were derived on
#' non-calibrated clinical CT.
#'
#' @param img CT image in HU: `frx_image`, NIfTI path or array (with
#'   `pixdim`).
#' @param mask Vertebra label map on the same grid.
#' @param label Integer. Default 20 (L1 in VerSe labels).
#' @param margin_mm Erosion depth in mm. Default 3.
#' @param slab_mm Thickness of the slab in mm. Default 10.
#' @param thresholds Numeric vector of HU thresholds to flag (value at or
#'   below). Default `c(160, 110)`.
#' @param pixdim Voxel size in mm for plain arrays.
#' @return One-row tibble: `label`, `mean_hu`, `sd_hu`, `median_hu`,
#'   `n_voxels`, `volume_ml` and one logical column per threshold
#'   (`le_160`, `le_110`).
#' @references Pickhardt PJ, Pooler BD, Lauder T, del Rio AM, Bruce RJ,
#'   Binkley N (2013). Opportunistic screening for osteoporosis using
#'   abdominal computed tomography scans obtained for other indications.
#'   *Annals of Internal Medicine* 158(8):588-595.
#'   \doi{10.7326/0003-4819-158-8-201304160-00003}
#' @export
#' @examples
#' l1_trabecular_hu(frx_example("spine_wedge"), frx_example("spine_wedge", "mask"))
l1_trabecular_hu <- function(img, mask, label = 20L, margin_mm = 3,
                             slab_mm = 10, thresholds = c(160, 110),
                             pixdim = NULL) {
  ct <- resolve_image(img, pixdim)
  lab <- resolve_label_image(resolve_paired_image(mask, ct, arg = "mask"))
  check_labels_present(lab, label, arg = "label")
  check_positive_number(margin_mm, zero = TRUE)
  check_positive_number(slab_mm)
  if (!is.numeric(thresholds) || anyNA(thresholds)) {
    cli::cli_abort("{.arg thresholds} must be numbers.", class = "fracimagR_error_input")
  }
  fr <- vertebral_frame_img(lab, label)
  body <- vertebral_body_columns(lab, label, fr, band_mm = 6, body_fraction = 0.5)
  box <- body$box
  sub <- crop_image(lab, box)
  sel <- sub$data == label
  idx <- which(sel)
  body_sel <- array(FALSE, dim(sel))
  body_sel[idx[body$in_body_index]] <- TRUE
  core <- morph_erode(body_sel, margin_mm, lab$pixdim)
  p <- mask_points(sub, core)
  s <- drop(sweep(p, 2, fr$centre) %*% fr$si)
  s_mid <- (min(body$s) + max(body$s)) / 2
  keep <- abs(s - s_mid) <= slab_mm / 2
  ct_sub <- crop_image(ct, box)
  hu <- ct_sub$data[which(core)[keep]]
  out <- tibble::tibble(label = as.integer(label), mean_hu = mean(hu),
                        sd_hu = stats::sd(hu), median_hu = stats::median(hu),
                        n_voxels = length(hu),
                        volume_ml = length(hu) * voxel_volume_mm3(ct) / 1000)
  for (t in thresholds) out[[paste0("le_", t)]] <- out$mean_hu <= t
  out
}

#' Plot Vertebral Heights on a Sagittal Slice
#'
#' Draws the mid-sagittal slice of a spine CT (or the label map) with the
#' measured anterior, middle and posterior heights of each vertebra as
#' vertical segments, labelled with the height and, if graded, the Genant
#' grade. A teaching and quality-control figure for [vertebral_heights()]
#' and [genant_from_mask()].
#'
#' @param img CT image (or `NULL` to draw the label map).
#' @param mask Vertebra label map.
#' @param heights Optional result of [vertebral_heights()] or
#'   [genant_from_mask()]; computed if `NULL`.
#' @param window CT window, see [plot_slice()]. Default `"bone"`.
#' @param pixdim Voxel size in mm for plain arrays.
#' @return A ggplot object.
#' @export
#' @examples
#' ct <- frx_example("spine_wedge")
#' m <- frx_example("spine_wedge", "mask")
#' plot_vertebral_heights(ct, m, genant_from_mask(m))
plot_vertebral_heights <- function(img = NULL, mask, heights = NULL,
                                   window = "bone", pixdim = NULL) {
  lab <- reorient_ras(resolve_label_image(mask, pixdim))
  heights <- heights %||% vertebral_heights(lab)
  base_img <- if (is.null(img)) lab else reorient_ras(resolve_paired_image(img, resolve_label_image(mask, pixdim), arg = "img"))
  cents <- label_centroids(lab)
  xs <- mean(cents[, 1])
  i <- round(world_to_voxel(lab, c(xs, 0, 0))[1, 1])
  i <- min(max(1L, i), dim(lab$data)[1])
  p <- plot_slice(base_img, slice = i, plane = "sagittal",
                  window = if (is.null(img)) "none" else window)
  segs <- lapply(seq_len(nrow(heights)), function(r) {
    l <- heights$label[r]
    fr <- vertebral_frame_img(lab, l, centroids = cents)
    body <- vertebral_body_columns(lab, l, fr, 6, 0.5)
    if (is.null(body$cols)) return(NULL)
    pos <- c(0.1, 0.5, 0.9)
    do.call(rbind, lapply(seq_along(pos), function(k) {
      centre <- body$a_front - pos[k] * body$depth
      cl <- body$cols[abs(body$cols$a - centre) <= max(0.05 * body$depth, body$ext_ap / 2) + 1e-9, ]
      if (!nrow(cl)) return(NULL)
      s0 <- stats::median(cl$smin) - body$ext_si / 2
      s1 <- stats::median(cl$smax) + body$ext_si / 2
      w0 <- fr$centre + centre * fr$ap + s0 * fr$si
      w1 <- fr$centre + centre * fr$ap + s1 * fr$si
      data.frame(label = l, which = c("Ha", "Hm", "Hp")[k],
                 y0 = w0[2], z0 = w0[3], y1 = w1[2], z1 = w1[3])
    }))
  })
  segs <- do.call(rbind, segs)
  if (is.null(segs)) return(p)
  # plot_slice draws sagittal slices in mm with anterior to the left?
  info <- slice_axes_world(lab, "sagittal")
  segs$u0 <- info$u(segs$y0)
  segs$u1 <- info$u(segs$y1)
  segs$v0 <- info$v(segs$z0)
  segs$v1 <- info$v(segs$z1)
  lab_txt <- heights
  lab_txt$text <- sprintf("%s\nHa %.0f  Hm %.0f  Hp %.0f mm%s",
                          ifelse(is.na(lab_txt$name), lab_txt$label, lab_txt$name),
                          lab_txt$ha_mm, lab_txt$hm_mm, lab_txt$hp_mm,
                          if ("grade" %in% names(lab_txt)) paste0("\ngrade ", lab_txt$grade) else "")
  lab_txt$v <- info$v(lab_txt$z)
  # labels beside the posterior end of the mask (anterior is drawn left)
  ext <- range(mask_points(lab, lab$data != 0)[, 2])
  lab_txt$u <- info$u(ext[1]) - 4
  p$coordinates$clip <- "off"
  p +
    ggplot2::geom_segment(data = segs, ggplot2::aes(x = .data$u0, y = .data$v0,
                                                    xend = .data$u1, yend = .data$v1,
                                                    colour = .data$which),
                          linewidth = 0.9, inherit.aes = FALSE) +
    ggplot2::geom_label(data = lab_txt, ggplot2::aes(x = .data$u, y = .data$v,
                                                     label = .data$text),
                        hjust = 0, size = 2.9, linewidth = 0, fill = "white",
                        colour = "grey10", alpha = 0.9, lineheight = 0.95,
                        inherit.aes = FALSE) +
    ggplot2::theme(plot.margin = ggplot2::margin(5.5, 120, 5.5, 5.5)) +
    ggplot2::scale_colour_manual(values = c(Ha = "#E69F00", Hm = "#56B4E9", Hp = "#009E73"),
                                 name = NULL)
}

# Functions mapping world coordinates to the u/v axes of plot_slice() for a
# RAS-ordered image (u, v in mm from the first voxel of the plane).
slice_axes_world <- function(img, plane) {
  ax <- switch(plane, axial = c(1L, 2L), coronal = c(1L, 3L), sagittal = c(2L, 3L))
  mk <- function(a) {
    force(a)
    function(w) (w - img$affine[a, 4]) / img$affine[a, a] * img$pixdim[a]
  }
  list(u = mk(ax[1]), v = mk(ax[2]))
}

#' Genant Chart of Vertebral Height Loss
#'
#' Draws one bar per vertebra with the height reduction used for the Genant
#' semiquantitative grade (Genant et al. 1993), coloured by grade, with the
#' grade boundaries as dashed lines and the morphology (wedge, biconcave,
#' crush) as a label. Vertebrae are ordered from cranial (top) to caudal.
#'
#' @param grades Tibble from [genant_from_mask()], or any data frame with
#'   `name` (or `label`), `reduction_pct`, `grade` and `morphology`.
#' @param thresholds Grade boundaries in percent, as used for the grades.
#'   Default `c(20, 25, 40)`.
#' @param title Plot title.
#' @return A ggplot object.
#' @references Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral
#'   fracture assessment using a semiquantitative technique. *Journal of
#'   Bone and Mineral Research* 8(9):1137-1148.
#'   \doi{10.1002/jbmr.5650080915}
#' @seealso [genant_from_mask()], [genant_grade()], [plot_vertebral_heights()]
#' @export
#' @examples
#' g <- genant_from_mask(frx_example("spine_wedge", "mask"), ref = "adjacent_mean")
#' plot_genant_chart(g)
plot_genant_chart <- function(grades, thresholds = c(20, 25, 40),
                              title = "Genant semiquantitative grades") {
  need <- c("reduction_pct", "grade")
  if (!is.data.frame(grades) || !all(need %in% names(grades))) {
    cli::cli_abort("{.arg grades} needs columns {.field reduction_pct} and {.field grade}.",
                   class = "fracimagR_error_input")
  }
  d <- tibble::as_tibble(grades)
  d$level <- if ("name" %in% names(d)) ifelse(is.na(d$name), as.character(d$label), d$name) else as.character(d$label)
  ord <- if ("label" %in% names(d)) {
    vl <- verse_labels()
    o <- vl$order[match(d$label, vl$label)]
    ifelse(is.na(o), seq_len(nrow(d)) + 100, o)
  } else seq_len(nrow(d))
  d$level <- factor(d$level, levels = rev(unique(d$level[order(ord)])))
  d$reduction_pct <- pmax(0, d$reduction_pct)
  d$grade_f <- factor(d$grade, levels = 0:3,
                      labels = c("0 normal", "1 mild", "2 moderate", "3 severe"))
  d$morph <- if ("morphology" %in% names(d)) ifelse(d$grade > 0, d$morphology, "") else ""
  pal <- c("0 normal" = "#9AA5B1", "1 mild" = "#F2C14E", "2 moderate" = "#E07A1F",
           "3 severe" = "#B3261E")
  xmax <- max(60, max(d$reduction_pct, na.rm = TRUE) + 15)
  ggplot2::ggplot(d, ggplot2::aes(x = .data$reduction_pct, y = .data$level,
                                  fill = .data$grade_f)) +
    ggplot2::geom_vline(xintercept = thresholds, linetype = "dashed",
                        colour = "grey45", linewidth = 0.4) +
    ggplot2::geom_col(width = 0.7) +
    ggplot2::geom_text(ggplot2::aes(label = .data$morph), hjust = -0.15,
                       size = 3.2, colour = "grey20") +
    ggplot2::annotate("text", x = thresholds, y = Inf,
                      label = paste0(thresholds, "%"), vjust = -0.4,
                      size = 3, colour = "grey35") +
    ggplot2::scale_fill_manual(values = pal, drop = FALSE, name = "Grade") +
    ggplot2::scale_x_continuous(limits = c(0, xmax), expand = c(0, 0)) +
    ggplot2::coord_cartesian(clip = "off") +
    ggplot2::labs(x = "Height reduction (%)", y = NULL, title = title) +
    theme_frx()
}
