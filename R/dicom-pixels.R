# Pure-R DICOM pixel data and CT series reading.

# Transfer syntaxes whose pixel data are stored uncompressed and little
# endian (implicit VR, explicit VR).
dcmpx_native_ts <- c("1.2.840.10008.1.2", "1.2.840.10008.1.2.1")

# Value representations of the tags read here, used when a file in
# implicit VR does not carry them and the built-in dictionary lacks them.
dcmpx_vr <- c(
  "(0002,0010)" = "UI", "(0008,0016)" = "UI", "(0008,0060)" = "CS",
  "(0018,0050)" = "DS", "(0018,0088)" = "DS", "(0018,1164)" = "DS",
  "(0020,000E)" = "UI", "(0020,0013)" = "IS", "(0020,0032)" = "DS",
  "(0020,0037)" = "DS", "(0020,0052)" = "UI", "(0028,0002)" = "US",
  "(0028,0004)" = "CS", "(0028,0008)" = "IS", "(0028,0010)" = "US",
  "(0028,0011)" = "US", "(0028,0030)" = "DS", "(0028,0100)" = "US",
  "(0028,0101)" = "US", "(0028,0102)" = "US", "(0028,0103)" = "US",
  "(0028,1052)" = "DS", "(0028,1053)" = "DS", "(0062,0001)" = "CS",
  "(0062,0004)" = "US", "(0062,0005)" = "LO", "(0062,0006)" = "ST",
  "(0062,000B)" = "US", "(0062,000E)" = "US"
)

# Value of `tag` in the element table `els` (data frame with tag, vr,
# value_start, length), decoded as character; NA if absent.
dcmpx_text <- function(b, els, tag) {
  i <- match(tag, els$tag)
  if (is.na(i)) return(NA_character_)
  vr <- els$vr[i]
  if (is.na(vr) || vr == "UN") {
    vr <- unname(dcmpx_vr[tag])
    if (is.na(vr)) vr <- "UN"
  }
  out <- dicom_decode(b, els$value_start[i], els$length[i], vr)
  if (is.na(out) || !nzchar(out)) NA_character_ else out
}

# Numeric vector (multi-valued text split at backslashes).
dcmpx_num <- function(b, els, tag) {
  x <- dcmpx_text(b, els, tag)
  if (is.na(x)) return(NA_real_)
  suppressWarnings(as.numeric(strsplit(x, "\\", fixed = TRUE)[[1]]))
}

# Header tibble (as read_dicom_header()) from a parsed file.
dcmpx_header_table <- function(parsed) {
  els <- parsed$elements
  els <- els[els$tag != "(7FE0,0010)", , drop = FALSE]
  tibble::tibble(
    tag = els$tag,
    keyword = unname(dicom_dict$keyword[match(els$tag, dicom_dict$tag)]),
    vr = els$vr,
    length = els$length,
    value = vapply(seq_len(nrow(els)), function(i) {
      dicom_decode(parsed$bytes, els$value_start[i], els$length[i], els$vr[i])
    }, character(1))
  )
}

dcmpx_transfer_syntax <- function(parsed) {
  ts <- dcmpx_text(parsed$bytes, parsed$elements, "(0002,0010)")
  if (is.na(ts)) "1.2.840.10008.1.2" else sub("[^0-9.].*$", "", ts)
}

# Decode the pixel data of a parsed file. Returns the stored values as a
# numeric (or integer) vector in file order plus the image attributes.
dcmpx_decode <- function(parsed, file = "file") {
  b <- parsed$bytes
  els <- parsed$elements
  ts <- dcmpx_transfer_syntax(parsed)
  if (!ts %in% dcmpx_native_ts) {
    cli::cli_abort(c(
      "{.path {basename(file)}} uses transfer syntax {.val {ts}}, which stores compressed (encapsulated) pixel data.",
      "i" = "Only uncompressed little-endian files are read in R; decompress first (e.g. with dcmdjpeg, gdcmconv --raw or dcm2niix)."
    ), class = "fracimagR_error_input")
  }
  ip <- match("(7FE0,0010)", els$tag)
  if (is.na(ip)) {
    cli::cli_abort("{.path {basename(file)}} has no pixel data.",
                   class = "fracimagR_error_input")
  }
  rows <- dcmpx_num(b, els, "(0028,0010)")
  cols <- dcmpx_num(b, els, "(0028,0011)")
  bits <- dcmpx_num(b, els, "(0028,0100)")
  stored <- dcmpx_num(b, els, "(0028,0101)")
  repr <- dcmpx_num(b, els, "(0028,0103)")
  spp <- dcmpx_num(b, els, "(0028,0002)")
  frames <- dcmpx_num(b, els, "(0028,0008)")
  if (is.na(spp)) spp <- 1
  if (is.na(frames)) frames <- 1
  if (is.na(repr)) repr <- 0
  if (anyNA(c(rows, cols, bits))) {
    cli::cli_abort("{.path {basename(file)}} lacks Rows, Columns or BitsAllocated.",
                   class = "fracimagR_error_input")
  }
  if (is.na(stored)) stored <- bits
  if (spp != 1) {
    cli::cli_abort("Only single-channel (greyscale) images are supported; {.path {basename(file)}} has {spp} samples per pixel.",
                   class = "fracimagR_error_input")
  }
  n <- rows * cols * frames
  start <- els$value_start[ip]
  len <- els$length[ip]
  need <- if (bits == 1) ceiling(n / 8) else n * bits / 8
  if (len < need) {
    cli::cli_abort("Pixel data of {.path {basename(file)}} are shorter than Rows x Columns x frames.",
                   class = "fracimagR_error_input")
  }
  raw <- b[start:(start + need - 1)]
  v <- if (bits == 1) {
    # DICOM packs the first pixel into the least significant bit.
    as.integer(rawToBits(raw))[seq_len(n)]
  } else if (bits %in% c(8, 16, 32)) {
    size <- bits / 8
    if (size == 4 && repr == 0) {
      x <- readBin(raw, "integer", n = n, size = 4, endian = "little")
      ifelse(x < 0, as.numeric(x) + 2^32, as.numeric(x))
    } else {
      readBin(raw, "integer", n = n, size = size, signed = repr == 1 || size == 4,
              endian = "little")
    }
  } else {
    cli::cli_abort("BitsAllocated = {bits} is not supported.",
                   class = "fracimagR_error_input")
  }
  if (bits > 1 && repr == 0 && stored < bits && bits <= 16) {
    v <- bitwAnd(v, 2L^stored - 1L)
  } else if (bits > 1 && repr == 1 && stored < bits && bits <= 16) {
    # Sign-extend from BitsStored.
    v <- bitwAnd(v, 2L^stored - 1L)
    v <- ifelse(v >= 2L^(stored - 1), v - 2L^stored, v)
  }
  list(values = v, rows = rows, cols = cols, frames = frames, bits = bits,
       stored = stored, signed = repr == 1, ts = ts)
}

# Apply RescaleSlope/Intercept; keep integers when the result is integral.
dcmpx_rescale <- function(v, slope, intercept) {
  if (is.na(slope)) slope <- 1
  if (is.na(intercept)) intercept <- 0
  if (slope == 1 && intercept == 0) return(v)
  out <- v * slope + intercept
  if (slope == round(slope) && intercept == round(intercept) &&
        all(abs(out) < .Machine$integer.max, na.rm = TRUE)) {
    out <- as.integer(round(out))
  }
  out
}

#' Read DICOM Pixel Data (internal)
#'
#' Reads the pixel data of one uncompressed little-endian DICOM file in
#' pure R. `data` has `[row, column]` semantics (DICOM stores pixels row by
#' row): `data[r, c]` is the pixel in row `r` (top to bottom) and column `c`
#' (left to right); multi-frame files add frames as the third dimension.
#' Stored values are rescaled with RescaleSlope and RescaleIntercept unless
#' `raw = TRUE`. 1-bit packed data (BitsAllocated = 1, e.g. segmentation
#' objects) are unpacked to 0/1.
#'
#' @param file Path to a DICOM file.
#' @param raw Logical. Return stored values without rescaling.
#' @return A list with `header` (tibble as from [read_dicom_header()]),
#'   `data`, `pixel_spacing` (row spacing, column spacing in mm from
#'   PixelSpacing or ImagerPixelSpacing; `NA` if absent), `photometric`,
#'   `bits_allocated`, `bits_stored`, `signed`, `rows`, `cols`, `frames`
#'   and `transfer_syntax`.
#' @noRd
dicom_read_pixels <- function(file, raw = FALSE) {
  check_string(file)
  if (!file.exists(file)) {
    cli::cli_abort("File not found: {.path {file}}",
                   class = "fracimagR_error_input")
  }
  parsed <- dicom_parse(file)
  px <- dcmpx_decode(parsed, file)
  b <- parsed$bytes
  els <- parsed$elements
  v <- px$values
  if (!raw && px$bits > 1) {
    v <- dcmpx_rescale(v, dcmpx_num(b, els, "(0028,1053)"),
                       dcmpx_num(b, els, "(0028,1052)"))
  }
  arr <- array(v, c(px$cols, px$rows, px$frames))
  arr <- aperm(arr, c(2L, 1L, 3L))
  if (px$frames == 1) dim(arr) <- c(px$rows, px$cols)
  spacing <- dcmpx_num(b, els, "(0028,0030)")
  if (length(spacing) != 2L || anyNA(spacing)) {
    spacing <- dcmpx_num(b, els, "(0018,1164)")
  }
  if (length(spacing) != 2L || anyNA(spacing)) spacing <- c(NA_real_, NA_real_)
  list(
    header = dcmpx_header_table(parsed),
    data = arr,
    pixel_spacing = spacing,
    photometric = dcmpx_text(b, els, "(0028,0004)"),
    bits_allocated = px$bits,
    bits_stored = px$stored,
    signed = px$signed,
    rows = px$rows,
    cols = px$cols,
    frames = px$frames,
    transfer_syntax = px$ts
  )
}

# LPS -> RAS for the first two world rows.
dcmpx_lps_ras <- diag(c(-1, -1, 1))

#' Read a DICOM CT Series into an Image
#'
#' Reads the slices of one DICOM series in pure R and stacks them into a
#' `frx_image` with the voxel-to-world matrix built from the DICOM geometry.
#' Values are rescaled with RescaleSlope and RescaleIntercept (Hounsfield
#' units for CT) and stored as integers when they are whole numbers.
#'
#' Slices are sorted by their ImagePositionPatient projected on the slice
#' normal (the cross product of the two ImageOrientationPatient direction
#' cosines), whatever the file names or instance numbers. Voxel axis 1
#' runs along the image columns (the first direction cosine, spacing =
#' second value of PixelSpacing), axis 2 along the rows (second direction
#' cosine, spacing = first value of PixelSpacing) and axis 3 from the first
#' to the last slice position, so a gantry tilt is kept as shear. DICOM
#' patient coordinates are LPS; the affine is converted to the RAS
#' convention of the package (see [read_image()]).
#'
#' Unequal slice spacing (missing slices) gives a warning and the mean step
#' is used; duplicated positions or mixed orientations are an error.
#' Several series in one folder: the one with most slices is read (with a
#' message listing the others) unless `series_uid` picks one. Files that
#' are not DICOM, without pixel data or of modality SEG, RTSTRUCT, SR, PR or
#' KO are skipped. Compressed (encapsulated) transfer syntaxes are refused;
#' decompress them first.
#'
#' @param dir Character. Folder searched recursively for DICOM files (or a
#'   character vector of files).
#' @param series_uid Character or `NULL`. SeriesInstanceUID to read.
#' @return A `frx_image` with attribute `dicom` (tibble with series UID,
#'   modality, number of slices, slice spacing statistics).
#' @references NEMA PS3.3, section C.7.6.2 (Image Plane Module).
#' @seealso [read_dicom_seg()], [read_dicom_header()]
#' @export
#' @examples
#' f <- system.file("extdata", "dicom", "FRX001", "ses-01", "IM0001.dcm",
#'                  package = "fracimagR")
#' # a folder with a single synthetic slice
#' img <- read_dicom_series(dirname(f))
#' img
#' img$affine
read_dicom_series <- function(dir, series_uid = NULL) {
  if (!is.character(dir) || !length(dir) || anyNA(dir)) {
    cli::cli_abort("{.arg dir} must be a folder or DICOM file paths.",
                   class = "fracimagR_error_input")
  }
  files <- if (length(dir) == 1L && dir.exists(dir)) {
    list.files(dir, recursive = TRUE, full.names = TRUE, all.files = FALSE)
  } else dir
  files <- files[file.exists(files) & !dir.exists(files)]
  if (!length(files)) {
    cli::cli_abort("No files found in {.path {dir}}.",
                   class = "fracimagR_error_input")
  }
  skip_modality <- c("SEG", "RTSTRUCT", "SR", "PR", "KO", "REG", "RTPLAN")
  info <- lapply(files, function(f) {
    p <- tryCatch(dicom_parse(f), error = function(e) NULL)
    if (is.null(p) || !"(7FE0,0010)" %in% p$elements$tag) return(NULL)
    b <- p$bytes
    els <- p$elements
    mod <- dcmpx_text(b, els, "(0008,0060)")
    if (!is.na(mod) && mod %in% skip_modality) return(NULL)
    list(file = f,
         uid = dcmpx_text(b, els, "(0020,000E)"),
         modality = mod,
         ipp = dcmpx_num(b, els, "(0020,0032)"),
         iop = dcmpx_num(b, els, "(0020,0037)"),
         frames = dcmpx_num(b, els, "(0028,0008)"))
  })
  info <- Filter(Negate(is.null), info)
  if (!length(info)) {
    cli::cli_abort("No DICOM image files found in {.path {dir}}.",
                   class = "fracimagR_error_input")
  }
  uids <- vapply(info, function(x) x$uid %||% NA_character_, "")
  uids[is.na(uids)] <- "(no SeriesInstanceUID)"
  counts <- sort(table(uids), decreasing = TRUE)
  if (!is.null(series_uid)) {
    check_string(series_uid)
    if (!series_uid %in% names(counts)) {
      cli::cli_abort(c("Series {.val {series_uid}} is not in {.path {dir}}.",
                       "i" = "Available: {.val {names(counts)}}."),
                     class = "fracimagR_error_input")
    }
    chosen <- series_uid
  } else {
    chosen <- names(counts)[1]
    if (length(counts) > 1L) {
      cli::cli_inform(c(
        "{length(counts)} series found; reading the largest ({counts[[1]]} slices).",
        "i" = "Others: {.val {names(counts)[-1]}}. Pick one with {.arg series_uid}."
      ))
    }
  }
  info <- info[uids == chosen]
  if (any(vapply(info, function(x) !is.na(x$frames) && x$frames > 1, TRUE))) {
    cli::cli_abort("Multi-frame (enhanced) image objects are not supported by {.fn read_dicom_series}.",
                   class = "fracimagR_error_input")
  }
  iop <- t(vapply(info, function(x) {
    if (length(x$iop) != 6L || anyNA(x$iop)) rep(NA_real_, 6) else x$iop
  }, numeric(6)))
  ipp <- t(vapply(info, function(x) {
    if (length(x$ipp) != 3L || anyNA(x$ipp)) rep(NA_real_, 3) else x$ipp
  }, numeric(3)))
  if (anyNA(iop) || anyNA(ipp)) {
    cli::cli_abort("Every slice needs ImagePositionPatient and ImageOrientationPatient.",
                   class = "fracimagR_error_input")
  }
  if (max(abs(sweep(iop, 2, iop[1, ]))) > 1e-4) {
    cli::cli_abort("The series mixes slice orientations; it cannot be stacked into one volume.",
                   class = "fracimagR_error_input")
  }
  xdir <- iop[1, 1:3]
  ydir <- iop[1, 4:6]
  normal <- dcmpx_cross(xdir, ydir)
  d <- as.vector(ipp %*% normal)
  o <- order(d)
  d <- d[o]
  info <- info[o]
  ipp <- ipp[o, , drop = FALSE]
  steps <- diff(d)
  if (length(steps) && any(steps < 1e-3)) {
    cli::cli_abort(c("Two or more slices share the same position.",
                     "i" = "The folder may hold several acquisitions or echoes of one series."),
                   class = "fracimagR_error_input")
  }
  # Read pixel data slice by slice.
  first <- NULL
  slices <- vector("list", length(info))
  for (k in seq_along(info)) {
    p <- dicom_parse(info[[k]]$file)
    px <- dcmpx_decode(p, info[[k]]$file)
    v <- dcmpx_rescale(px$values, dcmpx_num(p$bytes, p$elements, "(0028,1053)"),
                       dcmpx_num(p$bytes, p$elements, "(0028,1052)"))
    if (is.null(first)) {
      first <- list(rows = px$rows, cols = px$cols,
                    spacing = dcmpx_num(p$bytes, p$elements, "(0028,0030)"),
                    thickness = dcmpx_num(p$bytes, p$elements, "(0018,0050)"))
    } else if (px$rows != first$rows || px$cols != first$cols) {
      cli::cli_abort("Slices of the series differ in size.",
                     class = "fracimagR_error_input")
    }
    slices[[k]] <- v
  }
  spacing <- first$spacing
  if (length(spacing) != 2L || anyNA(spacing)) {
    cli::cli_abort("The series lacks PixelSpacing.",
                   class = "fracimagR_error_input")
  }
  all_int <- all(vapply(slices, is.integer, TRUE))
  data <- if (all_int) unlist(slices, use.names = FALSE) else
    as.numeric(unlist(slices, use.names = FALSE))
  dim(data) <- c(first$cols, first$rows, length(slices))
  nk <- length(slices)
  step <- if (nk > 1) (ipp[nk, ] - ipp[1, ]) / (nk - 1) else
    normal * (first$thickness %|na|% 1)
  if (length(steps) > 1L) {
    rel <- (max(steps) - min(steps)) / mean(steps)
    if (rel > 0.01 && max(steps) - min(steps) > 0.01) {
      cli::cli_warn(c(
        "Unequal slice spacing ({format(min(steps), digits = 4)} to {format(max(steps), digits = 4)} mm): slices may be missing.",
        "i" = "The mean step is used for the affine; positions of single slices may be off."
      ), class = "fracimagR_warning_spacing")
    }
  }
  lps <- cbind(xdir * spacing[2], ydir * spacing[1], step, ipp[1, ])
  affine <- unname(rbind(dcmpx_lps_ras %*% lps, c(0, 0, 0, 1)))
  check_affine(affine)
  out <- new_frx_image(data, affine_pixdim(affine), affine, NA_character_)
  attr(out, "dicom") <- tibble::tibble(
    series_uid = chosen,
    modality = info[[1]]$modality %||% NA_character_,
    n_slices = nk,
    slice_step_mm = if (length(steps)) mean(steps) else NA_real_,
    slice_step_range_mm = if (length(steps)) max(steps) - min(steps) else NA_real_
  )
  out
}

`%|na|%` <- function(x, y) if (length(x) != 1L || is.na(x)) y else x

dcmpx_cross <- function(a, b) {
  c(a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3],
    a[1] * b[2] - a[2] * b[1])
}
