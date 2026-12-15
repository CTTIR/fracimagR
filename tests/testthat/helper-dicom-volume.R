# Synthetic DICOM CT slices and segmentation objects (explicit VR little
# endian), written byte by byte for the volume reader tests.

dv_le <- function(x, size) as.raw((x %/% 256^(seq_len(size) - 1)) %% 256)

dv_tag <- function(tag) {
  ge <- strtoi(substring(tag, c(2, 7), c(5, 10)), 16L)
  c(dv_le(ge[1], 2), dv_le(ge[2], 2))
}

dv_el <- function(tag, vr, value) {
  if (is.character(value)) {
    val <- charToRaw(value)
    if (length(val) %% 2L == 1L) val <- c(val, if (vr == "UI") as.raw(0) else charToRaw(" "))
  } else {
    val <- value
  }
  long <- vr %in% c("OB", "OW", "SQ", "UN", "UT")
  c(dv_tag(tag), charToRaw(vr),
    if (long) c(as.raw(c(0, 0)), dv_le(length(val), 4)) else dv_le(length(val), 2),
    val)
}

dv_us <- function(tag, x) dv_el(tag, "US", dv_le(x, 2))

dv_ds <- function(tag, x) {
  dv_el(tag, "DS", paste(format(x, digits = 10, trim = TRUE), collapse = "\\"))
}

# Sequence of undefined length; each item is a raw vector of elements.
dv_sq <- function(tag, items) {
  body <- unlist(lapply(items, function(x) {
    c(as.raw(c(0xFE, 0xFF, 0x00, 0xE0, 0xFF, 0xFF, 0xFF, 0xFF)), x,
      as.raw(c(0xFE, 0xFF, 0x0D, 0xE0, 0, 0, 0, 0)))
  }))
  c(dv_tag(tag), charToRaw("SQ"), as.raw(c(0, 0)),
    as.raw(c(0xFF, 0xFF, 0xFF, 0xFF)), body,
    as.raw(c(0xFE, 0xFF, 0xDD, 0xE0, 0, 0, 0, 0)))
}

dv_file <- function(path, body, ts = "1.2.840.10008.1.2.1") {
  meta <- dv_el("(0002,0010)", "UI", ts)
  writeBin(c(raw(128), charToRaw("DICM"), meta, body), path)
  path
}

# One CT slice: `values` is a rows x cols matrix of stored values.
dv_ct_slice <- function(path, values, ipp, iop, spacing = c(0.5, 0.7),
                        uid = "1.2.3.4", intercept = -1024,
                        ts = "1.2.840.10008.1.2.1") {
  rows <- nrow(values)
  cols <- ncol(values)
  px <- dv_le_signed16(as.vector(t(values)))   # row by row
  body <- c(
    dv_el("(0008,0016)", "UI", "1.2.840.10008.5.1.4.1.1.2"),
    dv_el("(0008,0060)", "CS", "CT"),
    dv_el("(0020,000E)", "UI", uid),
    dv_ds("(0020,0032)", ipp),
    dv_ds("(0020,0037)", iop),
    dv_us("(0028,0002)", 1),
    dv_el("(0028,0004)", "CS", "MONOCHROME2"),
    dv_us("(0028,0010)", rows),
    dv_us("(0028,0011)", cols),
    dv_ds("(0028,0030)", spacing),
    dv_us("(0028,0100)", 16),
    dv_us("(0028,0101)", 16),
    dv_us("(0028,0102)", 15),
    dv_us("(0028,0103)", 1),
    dv_ds("(0028,1052)", intercept),
    dv_ds("(0028,1053)", 1),
    dv_el("(7FE0,0010)", "OW", px)
  )
  dv_file(path, body, ts)
}

dv_le_signed16 <- function(x) {
  con <- rawConnection(raw(0), "wb")
  writeBin(as.integer(x), con, size = 2, endian = "little")
  out <- rawConnectionValue(con)
  close(con)
  out
}

# A binary segmentation: `frames` is a list of list(seg, ipp, mask) with
# mask a rows x cols 0/1 matrix.
dv_seg <- function(path, frames, iop, spacing, between, labels) {
  rows <- nrow(frames[[1]]$mask)
  cols <- ncol(frames[[1]]$mask)
  bits <- unlist(lapply(frames, function(f) as.vector(t(f$mask))))
  pad <- (-length(bits)) %% 8
  packed <- packBits(as.integer(c(bits, rep(0L, pad))), type = "raw")
  if (length(packed) %% 2L) packed <- c(packed, as.raw(0))
  segs <- lapply(seq_along(labels), function(i) {
    c(dv_us("(0062,0004)", i), dv_el("(0062,0005)", "LO", labels[i]))
  })
  shared <- list(c(
    dv_sq("(0020,9116)", list(dv_ds("(0020,0037)", iop))),
    dv_sq("(0028,9110)", list(c(dv_ds("(0018,0088)", between),
                                dv_ds("(0028,0030)", spacing))))
  ))
  per <- lapply(frames, function(f) {
    c(dv_sq("(0020,9113)", list(dv_ds("(0020,0032)", f$ipp))),
      dv_sq("(0062,000A)", list(dv_us("(0062,000B)", f$seg))))
  })
  body <- c(
    dv_el("(0008,0016)", "UI", "1.2.840.10008.5.1.4.1.1.66.4"),
    dv_el("(0008,0060)", "CS", "SEG"),
    dv_el("(0020,000E)", "UI", "9.9.9"),
    dv_us("(0028,0002)", 1),
    dv_el("(0028,0004)", "CS", "MONOCHROME2"),
    dv_el("(0028,0008)", "IS", as.character(length(frames))),
    dv_us("(0028,0010)", rows),
    dv_us("(0028,0011)", cols),
    dv_us("(0028,0100)", 1),
    dv_us("(0028,0101)", 1),
    dv_us("(0028,0102)", 0),
    dv_us("(0028,0103)", 0),
    dv_el("(0062,0001)", "CS", "BINARY"),
    dv_sq("(0062,0002)", segs),
    dv_sq("(5200,9229)", shared),
    dv_sq("(5200,9230)", per),
    dv_el("(7FE0,0010)", "OB", packed)
  )
  dv_file(path, body)
}
