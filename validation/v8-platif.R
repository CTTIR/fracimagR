# V8: Schatzker types and tibia masks in PlaTiF.
#
# Data: PlaTiF (Kazemi et al. 2026, Scientific Data 13:240,
# doi:10.1038/s41597-026-06560-5; Zenodo 18007397), CC BY 4.0. 186 patients
# with tibial plateau fractures or normal knees: anteroposterior knee
# radiographs with tibia masks and a Schatzker label, and coronal CT
# slices, stored as MATLAB v5 .mat files (5 zip parts), plus a metadata
# workbook with the Schatzker type per patient.
#
# Checks: the metadata types map onto schatzker() (types I-VI from the
# reader's findings, coded back and compared); the label stored in each
# .mat file agrees with the workbook; every image and mask reads (with a
# small pure-R MAT v5 reader below) and mask areas are summarised.
#
# Set FRX_PLATIF_DIR to the folder with the five "Patient Data_Part N.zip"
# files and "Tibial Plateau Fracture Metadata.xlsx" (needs 'readxl'), then
#   Rscript validation/v8-platif.R
# Each part is extracted to a temporary folder under /data/tmp (or FRX_TMP)
# and removed before the next. Only numbers are written.
devtools::load_all("/data/GitHub/CTTIR/public/fracimagR", quiet = TRUE)
# (library(fracimagR) once the package is installed)

dir <- Sys.getenv("FRX_PLATIF_DIR")
meta_file <- file.path(dir, "Tibial Plateau Fracture Metadata.xlsx")
if (!nzchar(dir) || !file.exists(meta_file)) {
  message("FRX_PLATIF_DIR not set or metadata workbook missing: skipping V8.")
  quit(save = "no", status = 0)
}
if (!requireNamespace("readxl", quietly = TRUE)) stop("V8 needs the 'readxl' package.")
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tmp <- tempfile("v8_", tmpdir = Sys.getenv("FRX_TMP", "/data/tmp"))
dir.create(tmp, recursive = TRUE)
# on.exit() does not run at top level of a script: use an exit finalizer
reg.finalizer(environment(), function(e) unlink(tmp, recursive = TRUE), onexit = TRUE)
t0 <- Sys.time()

# Minimal reader for MATLAB v5 files (compressed numeric, char, struct and
# cell arrays), enough for PlaTiF.
read_mat5 <- function(path) {
  con <- file(path, "rb"); on.exit(close(con))
  raw_all <- readBin(con, "raw", file.info(path)$size)
  pos <- 129L
  out <- list()
  types <- c("int8","uint8","int16","uint16","int32","uint32","single",NA,"double",NA,NA,"int64","uint64","matrix","compressed","utf8","utf16","utf32")
  rd_int <- function(r, at) readBin(r[at:(at+3)], "integer", size = 4, endian = "little")
  parse_el <- function(r, at) {
    tp <- rd_int(r, at); nb <- rd_int(r, at + 4)
    small <- bitwShiftR(tp, 16) != 0
    if (small) { nb <- bitwShiftR(tp, 16); tp <- bitwAnd(tp, 65535L); data <- r[(at+4):(at+3+nb)]; nxt <- at + 8 }
    else { data <- if (nb > 0) r[(at+8):(at+7+nb)] else raw(); nxt <- at + 8 + nb + ((8 - nb %% 8) %% 8) }
    list(type = tp, data = data, next_at = nxt)
  }
  num <- function(el) {
    t <- el$type; d <- el$data
    switch(as.character(t),
      "1" = readBin(d, "integer", length(d), size = 1, signed = TRUE),
      "2" = as.integer(d),
      "3" = readBin(d, "integer", length(d)/2, size = 2, endian = "little"),
      "4" = readBin(d, "integer", length(d)/2, size = 2, signed = FALSE, endian = "little"),
      "5" = readBin(d, "integer", length(d)/4, size = 4, endian = "little"),
      "6" = readBin(d, "integer", length(d)/4, size = 4, endian = "little"),
      "7" = readBin(d, "double", length(d)/4, size = 4, endian = "little"),
      "9" = readBin(d, "double", length(d)/8, size = 8, endian = "little"),
      "16" = rawToChar(d[d != as.raw(0)]),
      d)
  }
  parse_matrix <- function(r) {
    at <- 1L
    fl <- parse_el(r, at); at <- fl$next_at
    cls <- bitwAnd(readBin(fl$data[1:4], "integer", size = 4, endian = "little"), 255L)
    dm <- parse_el(r, at); at <- dm$next_at
    nm <- parse_el(r, at); at <- nm$next_at
    dims <- num(dm); name <- rawToChar(nm$data[nm$data != as.raw(0)])
    if (cls == 2L) { # struct
      fl_len <- parse_el(r, at); at <- fl_len$next_at
      L <- num(fl_len)
      fn <- parse_el(r, at); at <- fn$next_at
      nf <- length(fn$data) / L
      fields <- vapply(seq_len(nf), function(k) { b <- fn$data[((k-1)*L+1):(k*L)]; rawToChar(b[b != as.raw(0)]) }, "")
      vals <- list()
      n_el <- prod(dims)
      for (e in seq_len(n_el)) for (f in fields) {
        el <- parse_el(r, at); at <- el$next_at
        v <- if (length(el$data)) parse_matrix(el$data)$value else NULL
        vals[[if (n_el > 1) paste0(f, "_", e) else f]] <- v
      }
      return(list(name = name, value = vals))
    }
    if (cls == 1L) { # cell
      vals <- list()
      for (e in seq_len(prod(dims))) { el <- parse_el(r, at); at <- el$next_at
        vals[[e]] <- if (length(el$data)) parse_matrix(el$data)$value else NULL }
      return(list(name = name, value = vals))
    }
    re <- parse_el(r, at)
    v <- num(re)
    if (cls == 4L && is.character(v)) return(list(name = name, value = v))
    if (cls == 4L) v <- intToUtf8(v)
    else if (length(v) == prod(dims)) dim(v) <- dims
    list(name = name, value = v, class = cls)
  }
  while (pos < length(raw_all)) {
    el <- parse_el(raw_all, pos); pos <- el$next_at
    r <- if (el$type == 15L) memDecompress(el$data, "gzip") else el$data
    if (el$type == 15L) { inner <- parse_el(r, 1L); r <- inner$data }
    m <- parse_matrix(r)
    out[[m$name]] <- m$value
  }
  out
}

res <- list()
add <- function(section, metric, value, note = "") {
  res[[length(res) + 1L]] <<- data.frame(section = section, metric = metric,
                                         value = value, note = note)
}

meta <- as.data.frame(readxl::read_excel(meta_file))
names(meta) <- c("no", "id", "age", "sex", "nationality", "admission", "release",
                 "diagnosis", "schatzker", "side")
add("metadata", "patients", nrow(meta))
tab <- table(meta$schatzker)
for (k in names(tab)) add("metadata_type", k, as.integer(tab[[k]]))

# Findings that define each type in Schatzker et al. (1979), coded back.
num <- suppressWarnings(as.integer(sub("Type ", "", meta$schatzker)))
roman <- c("I", "II", "III", "IV", "V", "VI")
cond <- c("lateral", "lateral", "lateral", "medial", "bicondylar", "bicondylar")[num]
patt <- c("split", "split_depression", "depression", NA, NA, NA)[num]
diss <- num %in% 6L
coded <- schatzker(cond, patt, diss)
fr <- !is.na(num)
add("schatzker", "fractured_patients", sum(fr))
add("schatzker", "coded_equal_to_workbook", sum(coded[fr] == roman[num[fr]]),
    "findings of the type coded with schatzker()")
add("schatzker", "normal_patients", sum(meta$schatzker == "Normal"))

# Images and masks --------------------------------------------------------
zips <- list.files(dir, pattern = "^Patient Data_Part [0-9]+\\.zip$", full.names = TRUE)
rows <- list()
for (z in zips) {
  utils::unzip(z, exdir = tmp)
  files <- list.files(tmp, pattern = "\\.mat$", recursive = TRUE, full.names = TRUE)
  for (f in files) {
    id <- as.integer(sub(".*Patient_ID_([0-9]+)\\.mat$", "\\1", f))
    x <- tryCatch(read_mat5(f), error = function(e) NULL)
    if (is.null(x)) {
      rows[[length(rows) + 1L]] <- data.frame(id = id, ok = FALSE, n_xray = NA,
        label = NA, mask_frac = NA, mask_px = NA, n_ct = NA)
      next
    }
    p <- x[[1]]
    xr <- p[grepl("^im[0-9]+$", names(p))]
    ct <- p[grepl("CT", names(p))]
    lab <- unique(unlist(lapply(xr, function(e) e$label)))
    mf <- vapply(xr, function(e) mean(e$BW != 0), numeric(1))
    mp <- vapply(xr, function(e) sum(e$BW != 0), numeric(1))
    same <- all(vapply(xr, function(e) identical(dim(e$BW), dim(e$OriginalImage)), logical(1)))
    rows[[length(rows) + 1L]] <- data.frame(id = id, ok = same, n_xray = length(xr),
      label = paste(sort(lab), collapse = ";"), mask_frac = stats::median(mf),
      mask_px = stats::median(mp), n_ct = length(ct))
  }
  unlink(list.files(tmp, full.names = TRUE), recursive = TRUE)
}
pt <- do.call(rbind, rows)
add("files", "mat_files", nrow(pt))
add("files", "read_ok_mask_matches_image", sum(pt$ok, na.rm = TRUE))
add("files", "radiographs_total", sum(pt$n_xray, na.rm = TRUE))
add("files", "coronal_ct_entries_total", sum(pt$n_ct, na.rm = TRUE))
add("files", "patients_in_workbook_and_files", sum(pt$id %in% meta$id))
m <- merge(pt, meta[, c("id", "schatzker")], by = "id")
wb <- ifelse(m$schatzker == "Normal", "0", sub("Type ", "", m$schatzker))
add("labels", "mat_label_equals_workbook", sum(m$label == wb, na.rm = TRUE),
    "Normal = 0, Type k = k")
add("labels", "mat_label_differs", sum(m$label != wb, na.rm = TRUE))
add("masks", "mask_fraction_median", round(stats::median(pt$mask_frac, na.rm = TRUE), 4),
    "share of image pixels in the tibia mask")
q <- stats::quantile(pt$mask_frac, c(.25, .75), na.rm = TRUE)
add("masks", "mask_fraction_q25", round(q[[1]], 4))
add("masks", "mask_fraction_q75", round(q[[2]], 4))
add("masks", "empty_masks", sum(pt$mask_px == 0, na.rm = TRUE))
add("run", "runtime_s", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))))
out <- do.call(rbind, res)
utils::write.csv(out, file.path(out_dir, "v8-platif.csv"), row.names = FALSE)
print(out)
