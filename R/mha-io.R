# MetaImage (.mha / .mhd) reading and writing in pure R.

# Element types: R storage, size in bytes, signedness.
mha_types <- list(
  MET_CHAR = list(what = "integer", size = 1L, signed = TRUE),
  MET_UCHAR = list(what = "integer", size = 1L, signed = FALSE),
  MET_SHORT = list(what = "integer", size = 2L, signed = TRUE),
  MET_USHORT = list(what = "integer", size = 2L, signed = FALSE),
  MET_INT = list(what = "integer", size = 4L, signed = TRUE),
  MET_UINT = list(what = "integer", size = 4L, signed = FALSE),
  MET_LONG = list(what = "integer", size = 4L, signed = TRUE),
  MET_ULONG = list(what = "integer", size = 4L, signed = FALSE),
  MET_FLOAT = list(what = "double", size = 4L, signed = TRUE),
  MET_DOUBLE = list(what = "double", size = 8L, signed = TRUE)
)

#' Read and Write MetaImage Files
#'
#' `read_mha()` reads a MetaImage file in pure R: a single `.mha` file
#' (header followed by the data, `ElementDataFile = LOCAL`) or a `.mhd`
#' header with a separate raw data file, uncompressed or zlib-compressed
#' (`CompressedData = True`), in either byte order. This is the format of
#' the PENGWIN pelvic fracture CT data. `write_mha()` writes a `frx_image`
#' as a `.mha` file.
#'
#' MetaImage stores the voxel size (`ElementSpacing`), the world position
#' of the first voxel (`Offset`, also called `Position` or `Origin`) and the
#' direction cosines (`TransformMatrix`, also `Orientation` or `Rotation`)
#' in the LPS patient coordinates used by ITK. As ITK's MetaImage reader
#' does, the values of `TransformMatrix` are taken in groups of `NDims`:
#' group `i` is the direction of image axis `i`. The affine is converted to
#' the RAS convention of the package (see [read_image()]): the first two
#' world coordinates change sign. `AnatomicalOrientation` is informational
#' and is ignored. Two-dimensional images get a third axis of length 1.
#' Only scalar images (`ElementNumberOfChannels = 1`) are read.
#'
#' `write_mha()` picks the smallest exact element type (unsigned char,
#' short or int for whole numbers, double otherwise) unless `type` is
#' given. A sheared affine cannot be stored in MetaImage; the direction
#' columns are then written normalised with a warning.
#'
#' @param path Character. Path of the `.mha` or `.mhd` file.
#' @param img A `frx_image` (or anything [as_frx_image()] accepts).
#' @param compress Logical. Compress the data with zlib. Default `TRUE`.
#' @param type Character or `NULL`. MetaImage element type, e.g.
#'   `"MET_SHORT"` or `"MET_FLOAT"`.
#' @return `read_mha()`: a `frx_image` with attribute `mha` (the header
#'   fields as a named list). `write_mha()`: `path`, invisibly.
#' @references Kitware. MetaIO file format documentation,
#'   <https://itk.org/Wiki/ITK/MetaIO/Documentation>.
#' @export
#' @examples
#' img <- as_frx_image(array(as.integer(1:24), c(2, 3, 4)),
#'                     pixdim = c(0.8, 0.8, 2))
#' f <- tempfile(fileext = ".mha")
#' write_mha(img, f)
#' back <- read_mha(f)
#' identical(back$data, img$data)
#' back$affine
#' unlink(f)
read_mha <- function(path) {
  check_string(path)
  if (!file.exists(path)) {
    cli::cli_abort("File not found: {.path {path}}",
                   class = "fracimagR_error_input")
  }
  size <- file.size(path)
  con <- file(path, "rb")
  on.exit(close(con), add = TRUE)
  head_bytes <- readBin(con, "raw", n = min(size, 65536))
  key <- grepRaw("ElementDataFile", head_bytes, fixed = TRUE)
  if (!length(key)) {
    cli::cli_abort("{.path {basename(path)}} has no {.field ElementDataFile} line; is it a MetaImage header?",
                   class = "fracimagR_error_input")
  }
  nl <- which(head_bytes == as.raw(10L))
  nl <- nl[nl > key]
  hdr_end <- if (length(nl)) nl[1] else length(head_bytes)
  hdr <- mha_parse_header(rawToChar(head_bytes[seq_len(hdr_end)]))

  ndims <- as.integer(hdr$NDims %||% length(hdr$DimSize))
  dims <- as.numeric(mha_split(hdr$DimSize))
  if (!ndims %in% 2:3 || length(dims) != ndims || anyNA(dims)) {
    cli::cli_abort("Only 2D and 3D MetaImages are supported (NDims = {.val {hdr$NDims}}).",
                   class = "fracimagR_error_input")
  }
  channels <- as.integer(hdr$ElementNumberOfChannels %||% 1L)
  if (channels != 1L) {
    cli::cli_abort("Only single-channel MetaImages are supported.",
                   class = "fracimagR_error_input")
  }
  type <- toupper(hdr$ElementType %||% "")
  tp <- mha_types[[type]]
  if (is.null(tp)) {
    cli::cli_abort("Unsupported ElementType {.val {hdr$ElementType}}.",
                   class = "fracimagR_error_input")
  }
  msb <- mha_true(hdr$BinaryDataByteOrderMSB %||% hdr$ElementByteOrderMSB %||% "False")
  compressed <- mha_true(hdr$CompressedData %||% "False")
  endian <- if (msb) "big" else "little"
  n <- prod(dims)

  datafile <- trimws(hdr$ElementDataFile)
  if (identical(toupper(datafile), "LOCAL")) {
    dcon <- con
    seek(con, hdr_end)
    avail <- size - hdr_end
  } else {
    if (grepl("^LIST", datafile, ignore.case = TRUE) || grepl("%", datafile)) {
      cli::cli_abort("MetaImage file lists or patterns ({.val {datafile}}) are not supported.",
                     class = "fracimagR_error_input")
    }
    raw_path <- file.path(dirname(path), datafile)
    if (!file.exists(raw_path)) {
      cli::cli_abort("Data file {.path {raw_path}} not found.",
                     class = "fracimagR_error_input")
    }
    dcon <- file(raw_path, "rb")
    on.exit(close(dcon), add = TRUE)
    avail <- file.size(raw_path)
    skip <- as.numeric(hdr$HeaderSize %||% 0)
    if (!compressed && skip == -1) skip <- avail - n * tp$size
    if (skip > 0) seek(dcon, skip)
    avail <- avail - max(skip, 0)
  }

  if (compressed) {
    zbytes <- readBin(dcon, "raw", n = avail)
    bytes <- tryCatch(memDecompress(zbytes, type = "gzip"),
                      error = function(e) {
                        cli::cli_abort("Could not decompress the data of {.path {basename(path)}}.",
                                       parent = e, class = "fracimagR_error_input")
                      })
    rm(zbytes)
    if (length(bytes) < n * tp$size) {
      cli::cli_abort("The decompressed data of {.path {basename(path)}} are shorter than DimSize.",
                     class = "fracimagR_error_input")
    }
    data <- mha_read_values(bytes, tp, n, endian)
  } else {
    if (avail < n * tp$size) {
      cli::cli_abort("The data of {.path {basename(path)}} are shorter than DimSize.",
                     class = "fracimagR_error_input")
    }
    data <- mha_read_values(dcon, tp, n, endian)
  }
  if (ndims == 2L) dims <- c(dims, 1)
  dim(data) <- dims

  spacing <- as.numeric(mha_split(hdr$ElementSpacing %||% hdr$ElementSize %||%
                                    paste(rep(1, ndims), collapse = " ")))
  offset <- as.numeric(mha_split(hdr$Offset %||% hdr$Position %||% hdr$Origin %||%
                                   paste(rep(0, ndims), collapse = " ")))
  tm <- hdr$TransformMatrix %||% hdr$Orientation %||% hdr$Rotation
  tm <- if (is.null(tm)) as.vector(diag(ndims)) else as.numeric(mha_split(tm))
  if (length(spacing) != ndims || length(offset) != ndims ||
        length(tm) != ndims^2 || anyNA(c(spacing, offset, tm))) {
    cli::cli_abort("Inconsistent geometry fields in {.path {basename(path)}}.",
                   class = "fracimagR_error_input")
  }
  dirm <- matrix(tm, ndims, ndims)   # column i = direction of axis i
  if (ndims == 2L) {
    d3 <- diag(3)
    d3[1:2, 1:2] <- dirm
    dirm <- d3
    spacing <- c(spacing, 1)
    offset <- c(offset, 0)
  }
  lps <- cbind(dirm %*% diag(spacing), offset)
  affine <- unname(rbind(diag(c(-1, -1, 1)) %*% lps, c(0, 0, 0, 1)))
  check_affine(affine)
  out <- new_frx_image(data, affine_pixdim(affine), affine, path)
  attr(out, "mha") <- hdr
  out
}

#' @rdname read_mha
#' @export
write_mha <- function(img, path, compress = TRUE, type = NULL) {
  img <- as_frx_image(img)
  check_string(path)
  if (!is.logical(compress) || length(compress) != 1L || is.na(compress)) {
    cli::cli_abort("{.arg compress} must be TRUE or FALSE.",
                   class = "fracimagR_error_input")
  }
  x <- img$data
  if (is.logical(x)) x <- x + 0L
  if (anyNA(x)) {
    cli::cli_abort("MetaImage cannot store NA values.",
                   class = "fracimagR_error_input")
  }
  if (is.null(type)) {
    whole <- is.integer(x) || all(x == round(x))
    rng <- range(x)
    type <- if (whole && rng[1] >= 0 && rng[2] <= 255) "MET_UCHAR" else
      if (whole && rng[1] >= -32768 && rng[2] <= 32767) "MET_SHORT" else
        if (whole && rng[1] >= -2^31 + 1 && rng[2] <= 2^31 - 1) "MET_INT" else
          "MET_DOUBLE"
  }
  tp <- mha_types[[type]]
  if (is.null(tp) || (tp$what == "integer" && tp$size == 4L && !tp$signed)) {
    cli::cli_abort("{.arg type} must be one of {.val {setdiff(names(mha_types), c('MET_UINT', 'MET_ULONG'))}}.",
                   class = "fracimagR_error_input")
  }
  lps <- diag(c(-1, -1, 1)) %*% img$affine[1:3, , drop = FALSE]
  m <- lps[, 1:3]
  spacing <- sqrt(colSums(m^2))
  dirm <- sweep(m, 2, spacing, "/")
  if (max(abs(crossprod(dirm) - diag(3))) > 1e-4) {
    cli::cli_warn("The affine is sheared; MetaImage stores orthogonal axes only, so the geometry is approximate.",
                  class = "fracimagR_warning_geometry")
  }
  vals <- if (tp$what == "integer") as.integer(round(x)) else as.numeric(x)
  con <- rawConnection(raw(0), "wb")
  writeBin(vals, con, size = tp$size, endian = "little")
  bytes <- rawConnectionValue(con)
  close(con)
  if (compress) bytes <- memCompress(bytes, type = "gzip")
  fmt <- function(v) paste(format(v, digits = 15, trim = TRUE), collapse = " ")
  header <- c(
    "ObjectType = Image",
    "NDims = 3",
    "BinaryData = True",
    "BinaryDataByteOrderMSB = False",
    paste0("CompressedData = ", if (compress) "True" else "False"),
    if (compress) paste0("CompressedDataSize = ", length(bytes)),
    paste0("TransformMatrix = ", fmt(as.vector(dirm))),
    paste0("Offset = ", fmt(lps[, 4])),
    "CenterOfRotation = 0 0 0",
    paste0("ElementSpacing = ", fmt(spacing)),
    paste0("DimSize = ", fmt(dim(x))),
    paste0("ElementType = ", type),
    "ElementDataFile = LOCAL"
  )
  out <- file(path, "wb")
  on.exit(close(out), add = TRUE)
  writeBin(charToRaw(paste0(paste(header, collapse = "\n"), "\n")), out)
  writeBin(bytes, out)
  invisible(path)
}

# Internal ----------------------------------------------------------------

mha_parse_header <- function(text) {
  lines <- strsplit(text, "\r?\n")[[1]]
  lines <- lines[grepl("=", lines, fixed = TRUE)]
  keys <- trimws(sub("=.*$", "", lines))
  vals <- trimws(sub("^[^=]*=", "", lines))
  out <- as.list(vals)
  names(out) <- keys
  out
}

mha_split <- function(x) {
  if (is.null(x)) return(character())
  strsplit(trimws(x), "[[:space:]]+")[[1]]
}

mha_true <- function(x) {
  toupper(trimws(x)) %in% c("TRUE", "1", "YES")
}

# Read n values of type `tp` from a raw vector or connection.
mha_read_values <- function(src, tp, n, endian) {
  if (tp$what == "double") {
    return(readBin(src, "double", n = n, size = tp$size, endian = endian))
  }
  if (tp$size == 4L) {
    v <- readBin(src, "integer", n = n, size = 4L, endian = endian)
    if (!tp$signed && any(v < 0L, na.rm = TRUE)) {
      v <- as.numeric(v)
      v[v < 0] <- v[v < 0] + 2^32
    }
    return(v)
  }
  readBin(src, "integer", n = n, size = tp$size, signed = tp$signed,
          endian = endian)
}
