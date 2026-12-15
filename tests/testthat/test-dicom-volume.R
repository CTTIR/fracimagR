# A small oblique CT: 4 columns, 3 rows, 5 slices, written in reverse order.
make_ct <- function(dir, n = 5, drop = NULL, ts = "1.2.840.10008.1.2.1",
                    uid = "1.2.3.4", start = 0) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  a <- pi / 6
  xdir <- c(cos(a), sin(a), 0)
  ydir <- c(-sin(a), cos(a), 0)
  normal <- c(0, 0, 1)
  for (k in setdiff(seq_len(n) - 1, drop)) {
    vals <- outer(0:2, 0:3, function(r, c) 1000 * k + 10 * r + c)
    ipp <- c(5, -3, 10) + normal * 2.5 * k
    dv_ct_slice(file.path(dir, sprintf("z%02d_%s.dcm", n - k, uid)), vals,
                ipp, c(xdir, ydir), spacing = c(0.5, 0.7), uid = uid, ts = ts)
  }
  list(xdir = xdir, ydir = ydir, normal = normal, origin = c(5, -3, 10))
}

lps_to_ras <- function(p) p * c(-1, -1, 1)

test_that("read_dicom_series() sorts slices and builds the RAS affine", {
  dir <- withr::local_tempdir()
  g <- make_ct(dir)
  ct <- read_dicom_series(dir)
  expect_s3_class(ct, "frx_image")
  expect_equal(dim(ct$data), c(4L, 3L, 5L))
  expect_true(is.integer(ct$data))
  # stored 1000 k + 10 r + c, intercept -1024; axis 1 = column, 2 = row
  expect_equal(ct$data[3, 2, 4], 1000 * 3 + 10 * 1 + 2 - 1024)
  expect_equal(ct$data[1, 1, 1], -1024)
  # voxel (column 2, row 1, slice 3), 0-based -> world
  w <- voxel_to_world(ct, c(3, 2, 4))
  expect_equal(as.vector(w), lps_to_ras(g$origin + 2 * 0.7 * g$xdir +
                                          1 * 0.5 * g$ydir + 3 * 2.5 * g$normal),
               tolerance = 1e-8)
  expect_equal(ct$pixdim, c(0.7, 0.5, 2.5), tolerance = 1e-8)
  expect_equal(attr(ct, "dicom")$n_slices, 5L)
})

test_that("read_dicom_series() warns on gaps and refuses compressed data", {
  dir <- withr::local_tempdir()
  make_ct(dir, n = 6, drop = 2)
  expect_warning(ct <- read_dicom_series(dir), class = "fracimagR_warning_spacing")
  expect_equal(dim(ct$data)[3], 5L)

  dir2 <- withr::local_tempdir()
  make_ct(dir2, n = 2, ts = "1.2.840.10008.1.2.4.70")
  expect_error(read_dicom_series(dir2), "compressed", class = "fracimagR_error_input")
})

test_that("read_dicom_series() picks the largest series and honours series_uid", {
  dir <- withr::local_tempdir()
  make_ct(dir, n = 4, uid = "1.1")
  make_ct(dir, n = 2, uid = "2.2")
  writeLines("not dicom", file.path(dir, "README.txt"))
  expect_message(ct <- read_dicom_series(dir), "2 series")
  expect_equal(dim(ct$data)[3], 4L)
  ct2 <- read_dicom_series(dir, series_uid = "2.2")
  expect_equal(dim(ct2$data)[3], 2L)
  expect_error(read_dicom_series(dir, series_uid = "3.3"), class = "fracimagR_error_input")
})

test_that("read_dicom_series() refuses mixed orientations and duplicates", {
  dir <- withr::local_tempdir()
  vals <- matrix(0L, 2, 2)
  dv_ct_slice(file.path(dir, "a.dcm"), vals, c(0, 0, 0), c(1, 0, 0, 0, 1, 0))
  dv_ct_slice(file.path(dir, "b.dcm"), vals, c(0, 0, 1), c(1, 0, 0, 0, 0, -1))
  expect_error(read_dicom_series(dir), "orientation", class = "fracimagR_error_input")
  dir2 <- withr::local_tempdir()
  dv_ct_slice(file.path(dir2, "a.dcm"), vals, c(0, 0, 0), c(1, 0, 0, 0, 1, 0))
  dv_ct_slice(file.path(dir2, "b.dcm"), vals, c(0, 0, 0), c(1, 0, 0, 0, 1, 0))
  expect_error(read_dicom_series(dir2), "same position", class = "fracimagR_error_input")
})

test_that("dicom_read_pixels() returns [row, column] data and attributes", {
  dir <- withr::local_tempdir()
  vals <- matrix(c(1L, 2L, 3L, 4L, 5L, 6L), 2, 3, byrow = TRUE)
  f <- dv_ct_slice(file.path(dir, "a.dcm"), vals, c(0, 0, 0),
                   c(1, 0, 0, 0, 1, 0), spacing = c(0.4, 0.6))
  p <- dicom_read_pixels(f)
  expect_equal(p$data, vals - 1024L)
  expect_equal(dicom_read_pixels(f, raw = TRUE)$data, vals)
  expect_equal(p$pixel_spacing, c(0.4, 0.6))
  expect_equal(p$photometric, "MONOCHROME2")
  expect_true(p$signed)
  expect_s3_class(p$header, "tbl_df")
})

seg_fixture <- function(dir) {
  g <- make_ct(file.path(dir, "ct"))
  m1 <- matrix(0L, 3, 4); m1[2, 3] <- 1L; m1[1, 1] <- 1L
  m2 <- matrix(0L, 3, 4); m2[3, 4] <- 1L
  m3 <- matrix(0L, 3, 4); m3[2, 2:3] <- 1L
  pos <- function(k) g$origin + g$normal * 2.5 * k
  frames <- list(list(seg = 1, ipp = pos(1), mask = m1),
                 list(seg = 1, ipp = pos(2), mask = m2),
                 list(seg = 2, ipp = pos(2), mask = m3),
                 list(seg = 2, ipp = pos(3), mask = matrix(0L, 3, 4)))
  f <- dv_seg(file.path(dir, "seg.dcm"), frames, c(g$xdir, g$ydir),
              spacing = c(0.5, 0.7), between = 2.5,
              labels = c("vertebra", "lesion"))
  list(file = f, ct = file.path(dir, "ct"))
}

test_that("read_dicom_seg() places 1-bit frames on the reference grid", {
  dir <- withr::local_tempdir()
  fx <- seg_fixture(dir)
  ct <- read_dicom_series(fx$ct)
  seg <- read_dicom_seg(fx$file, reference = ct)
  expect_equal(seg$segments$label, c("vertebra", "lesion"))
  expect_equal(seg$segments$n_frames, c(2L, 2L))
  expect_equal(seg$segments$n_voxels, c(3, 2))
  v <- seg$masks$vertebra$data
  expect_equal(dim(v), dim(ct$data))
  # row 2 (1-based), column 3 of slice index 1 -> array [3, 2, 2]
  expect_equal(which(v == 1L, arr.ind = TRUE)[, 1:3, drop = FALSE] |>
                 (\(m) m[order(m[, 3], m[, 1]), , drop = FALSE])() |> unname(),
               rbind(c(1, 1, 2), c(3, 2, 2), c(4, 3, 3)))
  expect_equal(seg$masks$lesion$data[2:3, 2, 3], c(1L, 1L))
  # a folder works as reference too
  seg2 <- read_dicom_seg(fx$file, reference = fx$ct)
  expect_identical(seg2$masks$lesion$data, seg$masks$lesion$data)
})

test_that("read_dicom_seg() builds its own grid and a label map", {
  dir <- withr::local_tempdir()
  fx <- seg_fixture(dir)
  ct <- read_dicom_series(fx$ct)
  lab <- read_dicom_seg(fx$file, as = "labelmap")
  expect_equal(dim(lab$data), c(4L, 3L, 3L))
  ref <- read_dicom_seg(fx$file, reference = ct, as = "labelmap")
  # same world positions of every labelled voxel
  w_own <- voxel_to_world(lab, which(lab$data > 0, arr.ind = TRUE))
  w_ref <- voxel_to_world(ref, which(ref$data > 0, arr.ind = TRUE))
  key <- function(w) sort(apply(round(w, 6), 1, paste, collapse = ","))
  expect_equal(key(w_own), key(w_ref))
  expect_equal(sort(lab$data[lab$data > 0]), c(1L, 1L, 1L, 2L, 2L))
  expect_equal(attr(lab, "segments")$number, 1:2)
})

test_that("read_dicom_seg() rejects other objects and misaligned references", {
  dir <- withr::local_tempdir()
  fx <- seg_fixture(dir)
  ct_file <- list.files(fx$ct, full.names = TRUE)[1]
  expect_error(read_dicom_seg(ct_file), "Segmentation", class = "fracimagR_error_input")
  rot <- as_frx_image(array(0L, c(4, 4, 4)),
                      affine = rbind(cbind(matrix(c(0.6, 0.8, 0, -0.8, 0.6, 0, 0, 0, 1), 3), 0), c(0, 0, 0, 1)))
  expect_error(read_dicom_seg(fx$file, reference = rot), "parallel",
               class = "fracimagR_error_input")
})
