# DICOM Segmentation objects in pure R.

# Items of a sequence element: a list with one element table per item.
# `el` is the result of dicom_element() for the sequence.
dcmseg_items <- function(b, el) {
  explicit <- isTRUE(el$value_explicit)
  pos <- el$value_start
  end <- el$value_start + el$length - 1
  items <- list()
  while (pos + 7 <= end) {
    group <- dicom_u16(b, pos)
    elem <- dicom_u16(b, pos + 2)
    len <- dicom_u32(b, pos + 4)
    if (group == 0xFFFE && elem == 0xE0DD) break
    if (group != 0xFFFE || elem != 0xE000) {
      cli::cli_abort("Unexpected tag inside a DICOM sequence.",
                     class = "fracimagR_error_input")
    }
    pos <- pos + 8
    rows <- list()
    if (len == dicom_undefined) {
      repeat {
        if (pos + 7 > length(b)) break
        if (dicom_u16(b, pos) == 0xFFFE && dicom_u16(b, pos + 2) == 0xE00D) {
          pos <- pos + 8
          break
        }
        e <- dicom_element(b, pos, explicit)
        rows[[length(rows) + 1L]] <- e
        pos <- e$end + 1
      }
    } else {
      stop_at <- pos + len - 1
      while (pos <= stop_at) {
        e <- dicom_element(b, pos, explicit)
        rows[[length(rows) + 1L]] <- e
        pos <- e$end + 1
      }
    }
    items[[length(items) + 1L]] <- dcmseg_table(rows)
  }
  items
}

dcmseg_table <- function(rows) {
  if (!length(rows)) {
    return(list(tag = character(), vr = character(), value_start = numeric(),
                length = numeric(), els = list()))
  }
  list(tag = vapply(rows, `[[`, "", "tag"),
       vr = vapply(rows, `[[`, "", "vr"),
       value_start = vapply(rows, `[[`, 0, "value_start"),
       length = vapply(rows, `[[`, 0, "length"),
       els = rows)
}

# Items of sequence `tag` within an item table (or NULL).
dcmseg_sub <- function(b, tab, tag) {
  i <- match(tag, tab$tag)
  if (is.na(i)) return(NULL)
  dcmseg_items(b, tab$els[[i]])
}

# First item of a nested path of sequences, e.g. c(group, measures).
dcmseg_path <- function(b, tab, tags) {
  for (tg in tags) {
    if (is.null(tab)) return(NULL)
    it <- dcmseg_sub(b, tab, tg)
    if (!length(it)) return(NULL)
    tab <- it[[1]]
  }
  tab
}

#' Read a DICOM Segmentation Object
#'
#' Reads a DICOM Segmentation (SEG) object in pure R: binary (1 bit per
#' pixel) and fractional (8 bits, a voxel counts as inside when its value
#' is at least half of MaximumFractionalValue) segmentations, uncompressed
#' little-endian transfer syntaxes. The geometry comes from the functional
#' groups: PixelMeasuresSequence (PixelSpacing, SpacingBetweenSlices) and
#' PlaneOrientationSequence (ImageOrientationPatient) in the shared or the
#' per-frame groups, PlanePositionSequence (ImagePositionPatient) and
#' SegmentIdentificationSequence (ReferencedSegmentNumber) per frame.
#'
#' Without `reference`, the masks are placed on the segmentation's own grid:
#' the frame orientation, the pixel spacing and all distinct frame
#' positions along the slice normal, spaced by SpacingBetweenSlices (or the
#' median distance between positions). With `reference` (the CT the
#' segmentation was drawn on, e.g. from [read_dicom_series()]), every
#' foreground pixel is mapped through world coordinates to the nearest
#' voxel of the reference grid, so the masks align voxel by voxel with the
#' CT whatever its storage order. A warning is given when pixels fall more
#' than a quarter voxel from a reference voxel centre; frames whose
#' orientation is not parallel to the reference axes are an error
#' (resample instead).
#'
#' @param file Character. Path to the SEG file.
#' @param reference Optional `frx_image`, NIfTI path or DICOM series folder
#'   giving the target grid.
#' @param as Character. `"list"` (default): one 0/1 mask per segment.
#'   `"labelmap"`: one integer label map with the segment numbers; where
#'   segments overlap the later segment wins and a warning reports the
#'   number of overlapping voxels.
#' @return For `"list"`: a list with `segments` (tibble: `number`, `label`,
#'   `description`, `n_frames`, `n_voxels`) and `masks` (named list of
#'   integer `frx_image`s, names = segment labels). For `"labelmap"`: an
#'   integer `frx_image` with attribute `segments`.
#' @references NEMA PS3.3, section A.51 (Segmentation IOD) and section
#'   C.8.20 (Segmentation Image Module); NEMA PS3.3, section C.7.6.16
#'   (Multi-frame Functional Groups Module).
#' @seealso [read_dicom_series()]
#' @export
#' @examples
#' \dontrun{
#' ct <- read_dicom_series("patient/CT")
#' seg <- read_dicom_seg("patient/SEG/seg.dcm", reference = ct)
#' seg$segments
#' }
read_dicom_seg <- function(file, reference = NULL, as = c("list", "labelmap")) {
  as <- rlang::arg_match(as)
  check_string(file)
  if (!file.exists(file)) {
    cli::cli_abort("File not found: {.path {file}}",
                   class = "fracimagR_error_input")
  }
  parsed <- dicom_parse(file)
  b <- parsed$bytes
  els <- parsed$elements
  sop <- dcmpx_text(b, els, "(0008,0016)")
  mod <- dcmpx_text(b, els, "(0008,0060)")
  if (!identical(mod, "SEG") && !identical(sop, "1.2.840.10008.5.1.4.1.1.66.4")) {
    cli::cli_abort("{.path {basename(file)}} is not a DICOM Segmentation object (modality {.val {mod}}).",
                   class = "fracimagR_error_input")
  }
  top <- function(tag) {
    i <- match(tag, els$tag)
    if (is.na(i)) return(NULL)
    dicom_element(b, els$start[i], parsed$explicit)
  }
  seg_type <- dcmpx_text(b, els, "(0062,0001)")
  px <- dcmpx_decode(parsed, file)
  vals <- px$values
  if (identical(seg_type, "FRACTIONAL")) {
    maxv <- dcmpx_num(b, els, "(0062,000E)") %|na|% 255
    vals <- as.integer(vals >= maxv / 2)
  } else {
    vals <- as.integer(vals != 0)
  }
  rows <- px$rows
  cols <- px$cols
  nf <- px$frames
  dim(vals) <- c(cols, rows, nf)        # [column, row, frame]

  # Segments
  seq_el <- top("(0062,0002)")
  seg_items <- if (is.null(seq_el)) list() else dcmseg_items(b, seq_el)
  num_of <- function(tab, tag) dcmpx_num(b, tab, tag)
  text_of <- function(tab, tag) dcmpx_text(b, tab, tag)
  segments <- tibble::tibble(
    number = vapply(seg_items, function(t) num_of(t, "(0062,0004)"), 0),
    label = vapply(seg_items, function(t) text_of(t, "(0062,0005)"), ""),
    description = vapply(seg_items, function(t) text_of(t, "(0062,0006)"), "")
  )

  # Functional groups
  shared_el <- top("(5200,9229)")
  shared <- if (!is.null(shared_el)) dcmseg_items(b, shared_el)[[1]]
  per_el <- top("(5200,9230)")
  per <- if (!is.null(per_el)) dcmseg_items(b, per_el) else list()
  if (length(per) != nf) {
    cli::cli_abort("PerFrameFunctionalGroupsSequence has {length(per)} item{?s} for {nf} frame{?s}.",
                   class = "fracimagR_error_input")
  }
  from_groups <- function(f, path, tag) {
    t <- dcmseg_path(b, per[[f]], path)
    v <- if (!is.null(t)) num_of(t, tag) else NA_real_
    if (all(is.na(v)) && !is.null(shared)) {
      t <- dcmseg_path(b, shared, path)
      if (!is.null(t)) v <- num_of(t, tag)
    }
    v
  }
  shared_value <- function(path, tag) {
    v <- NA_real_
    if (!is.null(shared)) {
      t <- dcmseg_path(b, shared, path)
      if (!is.null(t)) v <- num_of(t, tag)
    }
    if (all(is.na(v))) v <- from_groups(1, path, tag)
    v
  }
  iop <- shared_value("(0020,9116)", "(0020,0037)")
  spacing <- shared_value("(0028,9110)", "(0028,0030)")
  between <- shared_value("(0028,9110)", "(0018,0088)")
  thick <- shared_value("(0028,9110)", "(0018,0050)")
  if (length(iop) != 6L || anyNA(iop) || length(spacing) != 2L || anyNA(spacing)) {
    cli::cli_abort("The segmentation lacks ImageOrientationPatient or PixelSpacing in its functional groups.",
                   class = "fracimagR_error_input")
  }
  ipp <- matrix(NA_real_, nf, 3)
  seg_no <- numeric(nf)
  for (f in seq_len(nf)) {
    pos <- dcmseg_path(b, per[[f]], "(0020,9113)")
    p <- if (!is.null(pos)) num_of(pos, "(0020,0032)") else NA_real_
    if (length(p) == 3L) ipp[f, ] <- p
    sid <- dcmseg_path(b, per[[f]], "(0062,000A)")
    if (is.null(sid) && !is.null(shared)) sid <- dcmseg_path(b, shared, "(0062,000A)")
    seg_no[f] <- if (!is.null(sid)) num_of(sid, "(0062,000B)") else NA_real_
  }
  if (anyNA(ipp)) {
    cli::cli_abort("Some frames lack ImagePositionPatient.",
                   class = "fracimagR_error_input")
  }
  if (anyNA(seg_no)) {
    if (nrow(segments) == 1L) seg_no[] <- segments$number[1] else
      cli::cli_abort("Some frames lack ReferencedSegmentNumber.",
                     class = "fracimagR_error_input")
  }
  if (!nrow(segments)) {
    u <- sort(unique(seg_no))
    segments <- tibble::tibble(number = u, label = paste("segment", u),
                               description = NA_character_)
  }

  xdir <- iop[1:3]
  ydir <- iop[4:6]
  normal <- dcmpx_cross(xdir, ydir)
  if (is.null(reference)) {
    d <- as.vector(ipp %*% normal)
    ud <- sort(unique(round(d, 3)))
    step <- if (!is.na(between) && between > 0) between else if (length(ud) > 1)
      stats::median(diff(ud)) else (thick %|na|% 1)
    f0 <- which.min(d)
    nk <- if (length(ud) > 1) round((max(d) - min(d)) / step) + 1 else 1
    lps <- cbind(xdir * spacing[2], ydir * spacing[1], normal * step, ipp[f0, ])
    affine <- unname(rbind(dcmpx_lps_ras %*% lps, c(0, 0, 0, 1)))
    ref <- new_frx_image(array(0L, c(cols, rows, nk)), affine_pixdim(affine),
                         affine, NA_character_)
  } else {
    ref <- if (is.character(reference) && length(reference) == 1L &&
                 dir.exists(reference)) {
      read_dicom_series(reference)
    } else {
      resolve_image(reference, arg = "reference")
    }
    ra <- ref$affine[1:3, 1:3]
    rn <- sweep(ra, 2, sqrt(colSums(ra^2)), "/")
    fx <- as.vector(dcmpx_lps_ras %*% xdir)
    fy <- as.vector(dcmpx_lps_ras %*% ydir)
    par_ok <- function(v) max(abs(crossprod(rn, v))) > 0.999
    if (!par_ok(fx) || !par_ok(fy)) {
      cli::cli_abort(c("The segmentation frames are not parallel to the axes of {.arg reference}.",
                       "i" = "Resample one of them first."),
                     class = "fracimagR_error_input")
    }
  }
  inv <- solve(ref$affine)
  dims <- dim(ref$data)
  out_lab <- array(0L, dims)
  masks <- lapply(segments$number, function(i) array(0L, dims))
  names(masks) <- segments$number
  overlap <- 0
  max_res <- 0
  n_frames <- integer(nrow(segments))
  for (f in seq_len(nf)) {
    s <- match(seg_no[f], segments$number)
    if (is.na(s)) next
    n_frames[s] <- n_frames[s] + 1L
    fg <- which(vals[, , f] != 0L)
    if (!length(fg)) next
    cr <- arrayInd(fg, c(cols, rows)) - 1           # 0-based column, row
    world <- outer(rep(1, nrow(cr)), ipp[f, ]) +
      outer(cr[, 1] * spacing[2], xdir) + outer(cr[, 2] * spacing[1], ydir)
    ras <- world %*% t(dcmpx_lps_ras)
    vox <- t(inv[1:3, 1:3] %*% t(ras) + inv[1:3, 4]) + 1
    rv <- round(vox)
    max_res <- max(max_res, abs(vox - rv))
    ok <- rv[, 1] >= 1 & rv[, 1] <= dims[1] & rv[, 2] >= 1 & rv[, 2] <= dims[2] &
      rv[, 3] >= 1 & rv[, 3] <= dims[3]
    rv <- rv[ok, , drop = FALSE]
    masks[[s]][rv] <- 1L
  }
  if (max_res > 0.25) {
    cli::cli_warn("Segmentation pixels lie up to {format(max_res, digits = 3)} voxel from the target grid; they were placed at the nearest voxel.",
                  class = "fracimagR_warning_grid")
  }
  segments$n_frames <- n_frames
  segments$n_voxels <- unname(vapply(masks, function(m) sum(m), 0))
  segments$number <- as.integer(segments$number)
  mk <- function(a) new_frx_image(a, ref$pixdim, ref$affine, NA_character_)
  if (as == "labelmap") {
    for (s in seq_along(masks)) {
      hit <- masks[[s]] != 0L
      overlap <- overlap + sum(hit & out_lab != 0L)
      out_lab[hit] <- segments$number[s]
    }
    if (overlap > 0) {
      cli::cli_warn("{overlap} voxel{?s} belong to more than one segment; the later segment was kept.",
                    class = "fracimagR_warning_overlap")
    }
    out <- mk(out_lab)
    attr(out, "segments") <- segments
    return(out)
  }
  masks <- lapply(masks, mk)
  nm <- ifelse(is.na(segments$label) | !nzchar(segments$label),
               paste("segment", segments$number), segments$label)
  names(masks) <- make.unique(nm)
  list(segments = segments, masks = masks)
}
