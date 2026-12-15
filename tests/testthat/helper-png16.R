# Write a 16-bit greyscale PNG without extra packages ('png' writes 8 bit
# only): stored (uncompressed) deflate blocks and a table-free CRC-32.
png16_crc <- function(bytes) {
  hi <- 0xFFFF
  lo <- 0xFFFF
  for (b in as.integer(bytes)) {
    lo <- bitwXor(lo, b)
    for (k in 1:8) {
      lsb <- bitwAnd(lo, 1L)
      lo <- bitwOr(bitwShiftR(lo, 1L), bitwShiftL(bitwAnd(hi, 1L), 15L))
      hi <- bitwShiftR(hi, 1L)
      if (lsb == 1L) {
        hi <- bitwXor(hi, 0xEDB8)
        lo <- bitwXor(lo, 0x8320)
      }
    }
  }
  hi <- bitwXor(hi, 0xFFFF)
  lo <- bitwXor(lo, 0xFFFF)
  as.raw(c(bitwShiftR(hi, 8L), bitwAnd(hi, 255L), bitwShiftR(lo, 8L), bitwAnd(lo, 255L)))
}

png16_be32 <- function(x) as.raw((x %/% 256^(3:0)) %% 256)

write_png16 <- function(mat, path) {
  chunk <- function(type, data) {
    td <- c(charToRaw(type), data)
    c(png16_be32(length(data)), td, png16_crc(td))
  }
  h <- nrow(mat)
  w <- ncol(mat)
  ihdr <- c(png16_be32(w), png16_be32(h), as.raw(c(16, 0, 0, 0, 0)))
  rows <- lapply(seq_len(h), function(i) {
    v <- as.integer(mat[i, ])
    c(as.raw(0), as.raw(rbind(v %/% 256L, v %% 256L)))
  })
  raw_data <- unlist(rows)
  n <- length(raw_data)
  stopifnot(n < 65535)
  a <- (1 + sum(as.integer(raw_data))) %% 65521
  b <- sum((n:1) * as.numeric(as.integer(raw_data)) + 1) %% 65521
  adler <- png16_be32(b * 65536 + a)
  z <- c(as.raw(c(0x78, 0x01, 0x01)), as.raw(c(n %% 256, n %/% 256)),
         as.raw(c((65535 - n) %% 256, (65535 - n) %/% 256)), raw_data, adler)
  bytes <- c(as.raw(c(0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)),
             chunk("IHDR", ihdr), chunk("IDAT", z), chunk("IEND", raw()))
  writeBin(bytes, path)
  invisible(path)
}
