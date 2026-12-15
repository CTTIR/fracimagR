#' Bone Mask from CT Attenuation
#'
#' Segments bone in a CT by thresholding Hounsfield units. Voxels at or
#' above `threshold` are bone; with `high` set, only connected parts that
#' contain at least one voxel at or above `high` are kept (hysteresis), which
#' drops dense soft tissue and contrast-filled vessels that are not
#' attached to cortex. Holes (marrow, low-density trabecular bone) are filled
#' slice by slice along the array axis closest to the world superior
#' direction, or in 3D, and parts smaller than `min_ml` are removed.
#' Thresholds between about 150 and 250 HU are common for cortical plus
#' trabecular bone; they are a choice and depend on the scanner, the
#' reconstruction kernel and bone density (osteoporotic trabecular bone may
#' lie below them, hence the hole filling).
#'
#' @param img CT image in HU: `frx_image`, NIfTI path or array (with
#'   `pixdim`).
#' @param threshold Lower HU limit for bone. Default 200.
#' @param high Optional HU seed level for hysteresis (e.g. 400). Default
#'   `NULL` (no hysteresis).
#' @param fill Character. `"slice"` (default), `"3d"` or `"none"`.
#' @param min_ml Parts smaller than this (mL) are removed. Default 0.1.
#' @param roi Optional mask on the same grid; bone outside it is removed
#'   (e.g. a TotalSegmentator bone mask as a prior).
#' @param pixdim Voxel size in mm for a plain array.
#' @return A `frx_image` with 1 for bone and 0 elsewhere.
#' @seealso [label_fragments()]
#' @export
#' @examples
#' ct <- frx_example("pelvis_apc")
#' bone <- bone_mask_hu(ct, threshold = 200)
#' sum(bone$data)
bone_mask_hu <- function(img, threshold = 200, high = NULL,
                         fill = c("slice", "3d", "none"), min_ml = 0.1,
                         roi = NULL, pixdim = NULL) {
  ct <- resolve_image(img, pixdim)
  fill <- rlang::arg_match(fill)
  check_metric_inputs(threshold = threshold)
  if (length(threshold) != 1L || is.na(threshold)) {
    cli::cli_abort("{.arg threshold} must be one number.", class = "fracimagR_error_input")
  }
  if (!is.null(high)) {
    check_metric_inputs(high = high)
    if (length(high) != 1L || is.na(high) || high < threshold) {
      cli::cli_abort("{.arg high} must be one number at least {.arg threshold}.",
                     class = "fracimagR_error_input")
    }
  }
  check_positive_number(min_ml, zero = TRUE)
  v <- ct$data
  bone <- !is.na(v) & v >= threshold
  if (!is.null(roi)) {
    r <- resolve_paired_image(roi, ct, arg = "roi")
    bone <- bone & !is.na(r$data) & r$data != 0
  }
  if (!is.null(high) && any(bone)) {
    comp <- label_components(bone, connectivity = 26L)
    seeds <- unique(comp[bone & v >= high])
    bone <- comp %in% seeds[seeds > 0]
    dim(bone) <- dim(v)
  }
  if (fill != "none" && any(bone)) {
    if (fill == "3d") {
      bone <- morph_fill_holes(bone)
    } else {
      ax <- which.max(abs(ct$affine[3, 1:3]))
      perm <- c(setdiff(1:3, ax), ax)
      bone <- aperm(morph_fill_holes(aperm(bone, perm), planes = 3L), order(perm))
    }
  }
  if (min_ml > 0 && any(bone)) {
    comp <- label_components(bone, connectivity = 26L)
    size <- tabulate(comp[comp > 0]) * voxel_volume_mm3(ct) / 1000
    bone <- comp %in% which(size >= min_ml)
    dim(bone) <- dim(v)
  }
  new_frx_image(array(as.integer(bone), dim(v)), ct$pixdim, ct$affine, NA_character_)
}

#' Label Bone Fragments
#'
#' Splits a bone mask into fragments: a morphological opening with a ball of
#' `opening_mm` breaks thin bridges across fracture lines (and partial-volume
#' contact), 3D connected components are labelled, components smaller than
#' `min_ml` are dropped, and the voxels removed by the opening are given back
#' to the nearest fragment within twice the opening radius, so that
#' volumes are preserved. Fragments are numbered by decreasing volume.
#'
#' With `region` (a label map of whole bones, e.g. sacrum, left and right
#' hip bone from TotalSegmentator or from a reference segmentation),
#' fragments are labelled within each bone separately and numbered
#' `offset * (k - 1) + rank`, where `k` is the position of the bone among the
#' sorted region labels. With three regions (sacrum, left hip, right hip)
#' and `offset = 10` this reproduces the PENGWIN 2024 convention (1-10,
#' 11-20, 21-30; see [pengwin_labels()]).
#'
#' The opening radius, the HU threshold (when `x` is a CT) and the minimum
#' volume are tuning choices; `validation/v3-pengwin-fragments.R` in the
#' package source tunes them on the PENGWIN 2024 training data.
#'
#' @param x A CT image in HU or a binary bone mask: `frx_image`, NIfTI path
#'   or array (with `pixdim`).
#' @param type Character. `"auto"` (default: a CT if any value is above 1),
#'   `"ct"` or `"mask"`.
#' @param threshold,high,fill Passed to [bone_mask_hu()] when `x` is a CT.
#' @param opening_mm Radius of the opening ball in mm. Default 1; 0 skips
#'   the opening.
#' @param min_ml Minimum fragment volume in mL. Default 0.5.
#' @param connectivity 6, 18 or 26 (default 6, which separates fragments
#'   touching only by an edge or a corner).
#' @param region Optional label map of whole bones on the same grid.
#' @param offset Label offset between regions. Default 10.
#' @param pixdim Voxel size in mm for a plain array.
#' @return A `frx_image` with fragment labels (0 background). The attribute
#'   `fragments` is a tibble with `label`, `region` and `volume_ml`.
#' @references Sang Y, Liu Y, Yibulayimu S, et al. (2026). Benchmark of
#'   segmentation techniques for pelvic fracture in CT and X-ray: summary of
#'   the PENGWIN 2024 challenge. *IEEE Transactions on Medical Imaging*
#'   45(5):2212-2228. \doi{10.1109/TMI.2025.3650126}
#' @seealso [fragment_table()], [instance_agreement()]
#' @export
#' @examples
#' ct <- frx_example("pelvis_apc")
#' frag <- label_fragments(ct, threshold = 200, opening_mm = 0)
#' attr(frag, "fragments")
label_fragments <- function(x, type = c("auto", "ct", "mask"), threshold = 200,
                            high = NULL, fill = "slice", opening_mm = 1,
                            min_ml = 0.5, connectivity = 6L, region = NULL,
                            offset = 10L, pixdim = NULL) {
  type <- rlang::arg_match(type)
  img <- resolve_image(x, pixdim)
  check_positive_number(opening_mm, zero = TRUE)
  check_positive_number(min_ml, zero = TRUE)
  if (type == "auto") {
    type <- if (max(img$data, na.rm = TRUE) > 1) "ct" else "mask"
  }
  bone <- if (type == "ct") {
    bone_mask_hu(img, threshold = threshold, high = high, fill = fill,
                 min_ml = 0)$data != 0
  } else {
    !is.na(img$data) & img$data != 0
  }
  regions <- if (is.null(region)) NULL else {
    resolve_label_image(resolve_paired_image(region, img, arg = "region"))$data
  }
  out <- array(0L, dim(bone))
  info <- list()
  reg_labels <- if (is.null(regions)) 0 else sort(unique(as.vector(regions[regions != 0])))
  for (k in seq_along(reg_labels)) {
    sel <- if (is.null(regions)) bone else bone & regions == reg_labels[k]
    if (!any(sel)) next
    box <- morph_bbox(sel, ceiling(2 * opening_mm / min(img$pixdim)) + 1L)
    sub <- crop_image(img, box)
    s <- sel[box$lo[1]:box$hi[1], box$lo[2]:box$hi[2], box$lo[3]:box$hi[3], drop = FALSE]
    lab <- fragments_in(sub, s, opening_mm, min_ml, connectivity)
    base <- if (is.null(regions)) 0L else as.integer(offset) * (k - 1L)
    nz <- lab > 0
    lab[nz] <- lab[nz] + base
    tmp <- out[box$lo[1]:box$hi[1], box$lo[2]:box$hi[2], box$lo[3]:box$hi[3], drop = FALSE]
    tmp[nz] <- lab[nz]
    out[box$lo[1]:box$hi[1], box$lo[2]:box$hi[2], box$lo[3]:box$hi[3]] <- tmp
    vols <- tabulate(lab[nz] - base) * voxel_volume_mm3(img) / 1000
    if (length(vols)) {
      info[[length(info) + 1L]] <- tibble::tibble(
        label = as.integer(base + seq_along(vols)),
        region = if (is.null(regions)) NA_integer_ else as.integer(reg_labels[k]),
        volume_ml = vols)
    }
  }
  res <- new_frx_image(out, img$pixdim, img$affine, NA_character_)
  attr(res, "fragments") <- if (length(info)) dplyr::bind_rows(info) else
    tibble::tibble(label = integer(), region = integer(), volume_ml = numeric())
  res
}

# Fragments of one binary mask on a (cropped) grid: opening, components,
# size filter, give back the opened-away voxels, rank by volume.
fragments_in <- function(img, sel, opening_mm, min_ml, connectivity) {
  opened <- if (opening_mm > 0) morph_open(sel, opening_mm, img$pixdim) else sel
  comp <- label_components(opened, connectivity = connectivity)
  vox_ml <- voxel_volume_mm3(img) / 1000
  sizes <- tabulate(comp[comp > 0])
  keep <- which(sizes * vox_ml >= min_ml)
  comp[!comp %in% keep] <- 0L
  if (!length(keep)) return(array(0L, dim(sel)))
  # voxels removed by the opening go to the nearest kept fragment
  rest <- which(sel & comp == 0L)
  if (length(rest) && opening_mm > 0) {
    have <- which(comp > 0L)
    pr <- voxel_to_world(img, arrayInd(rest, dim(sel)))
    ph <- voxel_to_world(img, arrayInd(have, dim(sel)))
    nn <- RANN::nn2(ph, pr, k = 1)
    near <- nn$nn.dists[, 1] <= 2 * opening_mm + max(img$pixdim)
    comp[rest[near]] <- comp[have[nn$nn.idx[near, 1]]]
  }
  sizes <- tabulate(comp[comp > 0], nbins = max(comp))
  rank <- integer(length(sizes))
  ord <- order(-sizes)
  ord <- ord[sizes[ord] > 0]
  rank[ord] <- seq_along(ord)
  out <- array(0L, dim(sel))
  out[comp > 0] <- rank[comp[comp > 0]]
  out
}

#' Fragment Descriptors
#'
#' Size, position, shape and density of each labelled fragment: volume,
#' centroid (world mm), the lengths of the principal axes (equivalent
#' ellipsoid diameters, `2 * sqrt(5) * sd` along each principal axis), the
#' direction of the longest axis, the voxel-face surface area (exact for the
#' voxelised object; it overestimates the area of a smooth surface by up to
#' about 50 % on oblique faces), and the mean HU when a CT is given.
#'
#' @param mask Label map of fragments: `frx_image`, NIfTI path or array.
#' @param img Optional CT on the same grid.
#' @param labels Optional label numbers; default all.
#' @param names Optional tibble with `label` and `name` (e.g.
#'   [frx_labels()]) to name the fragments.
#' @param pixdim Voxel size in mm for a plain array.
#' @return Tibble with one row per label: `label`, `name`, `n_voxels`,
#'   `volume_ml`, `x`, `y`, `z`, `axis1_mm`, `axis2_mm`, `axis3_mm`,
#'   `axis1_x`, `axis1_y`, `axis1_z`, `surface_mm2` and `mean_hu`.
#' @export
#' @examples
#' fragment_table(frx_example("articular", "mask"), frx_example("articular"),
#'                names = frx_labels())
fragment_table <- function(mask, img = NULL, labels = NULL, names = NULL,
                           pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  ct <- if (!is.null(img)) resolve_paired_image(img, lab, arg = "img")
  present <- sort(unique(as.vector(lab$data[lab$data != 0])))
  labels <- labels %||% present
  check_labels_present(lab, labels)
  if (!is.null(names)) check_labels(names)
  face <- c(lab$pixdim[2] * lab$pixdim[3], lab$pixdim[1] * lab$pixdim[3],
            lab$pixdim[1] * lab$pixdim[2])
  rows <- lapply(labels, function(l) {
    sel <- lab$data == l
    box <- morph_bbox(sel, 1L)
    sub <- crop_image(lab, box)
    s <- sub$data == l
    p <- mask_points(sub, s)
    pc <- pca_axes(p)
    surf <- 0
    for (ax in 1:3) {
      for (dir in c(-1, 1)) {
        sh <- c(0, 0, 0)
        sh[ax] <- dir
        surf <- surf + sum(s & !morph_shift(s, sh[1], sh[2], sh[3], FALSE)) * face[ax]
      }
    }
    hu <- if (!is.null(ct)) mean(crop_image(ct, box)$data[s], na.rm = TRUE) else NA_real_
    tibble::tibble(label = as.integer(l),
                   name = if (!is.null(names)) as.character(names$name[match(l, names$label)]) else NA_character_,
                   n_voxels = nrow(p), volume_ml = nrow(p) * voxel_volume_mm3(lab) / 1000,
                   x = pc$centre[1], y = pc$centre[2], z = pc$centre[3],
                   axis1_mm = 2 * sqrt(5) * pc$sd[1], axis2_mm = 2 * sqrt(5) * pc$sd[2],
                   axis3_mm = 2 * sqrt(5) * pc$sd[3],
                   axis1_x = pc$axes[1, 1], axis1_y = pc$axes[2, 1], axis1_z = pc$axes[3, 1],
                   surface_mm2 = surf, mean_hu = hu)
  })
  dplyr::bind_rows(rows)
}

#' Contacts Between Fragments
#'
#' For every pair of labels, the smallest gap between their voxelised
#' surfaces and the area over which they touch. The gap between two voxels
#' is the distance of their centres minus one voxel size in that direction
#' (the largest of the direction components times the voxel size), so that face-neighbouring voxels have a gap of 0 and two
#' fragments separated by two empty voxels along x have a gap of two voxel
#' widths. The contact area counts the voxel faces shared by the two labels
#' (gap 0).
#'
#' @inheritParams fragment_table
#' @param max_gap_mm Pairs whose smallest gap is larger are left out.
#'   Default 5.
#' @return Tibble with one row per pair: `label_a`, `label_b`, `gap_mm`
#'   (smallest gap), `contact_mm2` (shared face area) and
#'   `n_close` (surface voxels of `a` within `max_gap_mm` of `b`).
#' @export
#' @examples
#' fragment_contacts(frx_example("articular", "mask"))
fragment_contacts <- function(mask, labels = NULL, max_gap_mm = 5,
                              pixdim = NULL) {
  lab <- resolve_label_image(mask, pixdim)
  check_positive_number(max_gap_mm, zero = TRUE)
  present <- sort(unique(as.vector(lab$data[lab$data != 0])))
  labels <- labels %||% present
  check_labels_present(lab, labels)
  surf <- lapply(labels, function(l) surface_voxels(lab, l))
  face <- c(lab$pixdim[2] * lab$pixdim[3], lab$pixdim[1] * lab$pixdim[3],
            lab$pixdim[1] * lab$pixdim[2])
  out <- list()
  for (i in seq_along(labels)) {
    for (j in seq_along(labels)) {
      if (j <= i) next
      a <- surf[[i]]
      b <- surf[[j]]
      if (!nrow(a$xyz) || !nrow(b$xyz)) next
      nn <- RANN::nn2(b$xyz, a$xyz, k = 1)
      d <- nn$nn.dists[, 1]
      u <- (b$xyz[nn$nn.idx[, 1], , drop = FALSE] - a$xyz) / pmax(d, 1e-9)
      ext <- apply(sweep(abs(u), 2, lab$pixdim, `*`), 1, max)
      gap <- pmax(0, d - drop(ext))
      if (min(gap) > max_gap_mm) next
      sa <- lab$data == labels[i]
      sb <- lab$data == labels[j]
      contact <- 0
      for (ax in 1:3) {
        for (dir in c(-1, 1)) {
          sh <- c(0, 0, 0)
          sh[ax] <- dir
          contact <- contact + sum(sa & morph_shift(sb, sh[1], sh[2], sh[3], FALSE)) * face[ax]
        }
      }
      out[[length(out) + 1L]] <- tibble::tibble(
        label_a = as.integer(labels[i]), label_b = as.integer(labels[j]),
        gap_mm = min(gap), contact_mm2 = contact,
        n_close = sum(gap <= max_gap_mm))
    }
  }
  if (!length(out)) {
    return(tibble::tibble(label_a = integer(), label_b = integer(),
                          gap_mm = numeric(), contact_mm2 = numeric(),
                          n_close = integer()))
  }
  dplyr::bind_rows(out)
}

# Surface (6-neighbour boundary) voxels of one label: world coordinates and
# outward normals estimated from the background face neighbours.
surface_voxels <- function(lab, l) {
  sel <- lab$data == l
  if (!any(sel)) return(list(xyz = matrix(numeric(0), 0, 3), normal = matrix(numeric(0), 0, 3)))
  box <- morph_bbox(sel, 1L)
  sub <- crop_image(lab, box)
  s <- sub$data == l
  bnd <- morph_boundary(s)
  idx <- which(bnd)
  nrm <- matrix(0, length(idx), 3)
  dirs <- list(c(1, 0, 0), c(-1, 0, 0), c(0, 1, 0), c(0, -1, 0), c(0, 0, 1), c(0, 0, -1))
  for (dv in dirs) {
    # background at +dv: shift the mask by -dv
    nb <- morph_shift(s, -dv[1], -dv[2], -dv[3], FALSE)
    open <- !nb[idx]
    nrm[open, ] <- nrm[open, , drop = FALSE] + matrix(dv, sum(open), 3, byrow = TRUE)
  }
  # voxel to world directions
  m <- lab$affine[1:3, 1:3]
  wn <- t(m %*% t(nrm))
  len <- sqrt(rowSums(wn^2))
  wn <- wn / pmax(len, 1e-12)
  list(xyz = voxel_to_world(sub, arrayInd(idx, dim(s))), normal = wn)
}

#' PENGWIN Fragment Labels
#'
#' Decodes the label values of the PENGWIN pelvic fracture segmentation
#' challenges into bone and fragment number. PENGWIN 2024 (Task 1, CC BY
#' 4.0): 0 background, 1-10 sacrum, 11-20 left hip bone, 21-30 right hip
#' bone. PENGWIN 2026 (Tasks 1 and 2, CC BY-NC-SA 4.0): 1-50 sacrum, 51-100
#' left hip bone, 101-150 right hip bone, 151-200 femur (the challenge data
#' include proximal femoral fractures; the side of the femur is not part of
#' the label range). The fragment number is the position within the range
#' (1 = lowest label of that bone).
#'
#' @param x Integer label values, or a label map (`frx_image`, path or
#'   array), whose distinct non-zero values are decoded.
#' @param scheme Character. `"2024"` (default) or `"2026"`.
#' @return Tibble with `label`, `bone` and `fragment`.
#' @references Sang Y, Liu Y, Yibulayimu S, et al. (2026). Benchmark of
#'   segmentation techniques for pelvic fracture in CT and X-ray: summary of
#'   the PENGWIN 2024 challenge. *IEEE Transactions on Medical Imaging*
#'   45(5):2212-2228. \doi{10.1109/TMI.2025.3650126}. Data:
#'   \doi{10.5281/zenodo.10927452}.
#' @export
#' @examples
#' pengwin_labels(c(1, 2, 11, 21, 22))
#' pengwin_labels(c(1, 60, 151), scheme = "2026")
#' pengwin_labels(frx_example("pelvis_apc", "mask"))
pengwin_labels <- function(x, scheme = c("2024", "2026")) {
  scheme <- rlang::arg_match(scheme)
  if (inherits(x, "frx_image") || is.array(x) || (is.character(x) && length(x) == 1L)) {
    img <- if (is.array(x) && !inherits(x, "frx_image")) list(data = x) else resolve_label_image(x)
    x <- sort(unique(as.vector(img$data[img$data != 0])))
  }
  if (!is.numeric(x) || any(x != round(x), na.rm = TRUE) || any(x < 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg x} must hold non-negative whole labels.",
                   class = "fracimagR_error_input")
  }
  ranges <- if (scheme == "2024") {
    list(bone = c("sacrum", "left hip", "right hip"), lo = c(1, 11, 21), hi = c(10, 20, 30))
  } else {
    list(bone = c("sacrum", "left hip", "right hip", "femur"),
         lo = c(1, 51, 101, 151), hi = c(50, 100, 150, 200))
  }
  k <- vapply(x, function(v) {
    if (is.na(v)) return(NA_integer_)
    w <- which(v >= ranges$lo & v <= ranges$hi)
    if (length(w)) w else NA_integer_
  }, integer(1))
  tibble::tibble(label = as.integer(x),
                 bone = ifelse(x == 0, "background", ranges$bone[k]),
                 fragment = as.integer(ifelse(is.na(k), NA, x - ranges$lo[k] + 1)))
}

pengwin_scheme <- function(scheme) {
  hi <- if (scheme == "2024") 30L else 200L
  d <- pengwin_labels(seq_len(hi), scheme)
  tibble::tibble(label = d$label, name = paste(d$bone, d$fragment),
                 description = paste0(tools::toTitleCase(d$bone), ", fragment ",
                                      d$fragment))
}
