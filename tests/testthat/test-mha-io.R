test_that("write_mha() and read_mha() round-trip data and geometry", {
  aff <- rbind(cbind(diag(c(-0.8, 0.8, 2)), c(10, -20, 30)), c(0, 0, 0, 1))
  vals <- array(as.integer(seq(-500, by = 37, length.out = 60)), c(3, 4, 5))
  img <- as_frx_image(vals, affine = aff)
  for (cp in c(TRUE, FALSE)) {
    f <- withr::local_tempfile(fileext = ".mha")
    write_mha(img, f, compress = cp)
    back <- read_mha(f)
    expect_identical(back$data, img$data)
    expect_equal(back$affine, aff)
    expect_equal(attr(back, "mha")$ElementType, "MET_SHORT")
    expect_equal(attr(back, "mha")$CompressedData, if (cp) "True" else "False")
  }
  d <- as_frx_image(array(c(0.25, -1.5, 3.125, 7), c(2, 2, 1)))
  f <- withr::local_tempfile(fileext = ".mha")
  write_mha(d, f)
  expect_identical(read_mha(f)$data, d$data)
  write_mha(d, f, type = "MET_FLOAT")
  expect_equal(read_mha(f)$data, d$data)
})

test_that("read_mha() converts the LPS header to the RAS affine", {
  f <- withr::local_tempfile(fileext = ".mha")
  # axis 1 along LPS (0, 1, 0), axis 2 along LPS (-1, 0, 0), axis 3 along z
  hdr <- c("ObjectType = Image", "NDims = 3", "BinaryData = True",
           "BinaryDataByteOrderMSB = False", "CompressedData = False",
           "TransformMatrix = 0 1 0 -1 0 0 0 0 1", "Offset = 5 6 7",
           "AnatomicalOrientation = RAI", "ElementSpacing = 0.5 0.25 3",
           "DimSize = 2 2 2", "ElementType = MET_UCHAR",
           "ElementDataFile = LOCAL")
  con <- file(f, "wb")
  writeBin(charToRaw(paste0(paste(hdr, collapse = "\n"), "\n")), con)
  writeBin(as.raw(1:8), con)
  close(con)
  img <- read_mha(f)
  expected <- rbind(c(0, 0.25, 0, -5), c(-0.5, 0, 0, -6), c(0, 0, 3, 7),
                    c(0, 0, 0, 1))
  expect_equal(img$affine, expected)
  expect_equal(img$data[, , 1], matrix(1:4, 2))
  # world position of voxel (2, 1, 2): LPS offset + 0.5 * axis1 + 3 * axis3
  expect_equal(as.vector(voxel_to_world(img, c(2, 1, 2))),
               c(-5, -6 - 0.5, 10))
})

test_that("read_mha() reads .mhd with a raw file, big endian and 2D", {
  dir <- withr::local_tempdir()
  vals <- c(1000L, -2L, 300L, 4L, 5L, -6L)
  con <- file(file.path(dir, "img.raw"), "wb")
  writeBin(c(as.raw(c(9, 9, 9, 9)), {
    rc <- rawConnection(raw(0), "wb")
    writeBin(vals, rc, size = 2, endian = "big")
    v <- rawConnectionValue(rc); close(rc); v
  }), con)
  close(con)
  writeLines(c("ObjectType = Image", "NDims = 2", "BinaryData = True",
               "BinaryDataByteOrderMSB = True", "ElementSpacing = 0.2 0.3",
               "Offset = 1 2", "DimSize = 3 2", "HeaderSize = 4",
               "ElementType = MET_SHORT", "ElementDataFile = img.raw"),
             file.path(dir, "img.mhd"))
  img <- read_mha(file.path(dir, "img.mhd"))
  expect_equal(dim(img$data), c(3L, 2L, 1L))
  expect_equal(as.vector(img$data), vals)
  expect_equal(img$pixdim, c(0.2, 0.3, 1))
  expect_equal(img$affine[1:2, 4], c(-1, -2))
})

test_that("read_mha() handles a rotated TransformMatrix", {
  a <- pi / 5
  rot <- rbind(c(cos(a), -sin(a), 0), c(sin(a), cos(a), 0), c(0, 0, 1))
  aff <- rbind(cbind(rot %*% diag(c(1.5, 1.5, 2)), c(3, 4, 5)), c(0, 0, 0, 1))
  img <- as_frx_image(array(1:8, c(2, 2, 2)), affine = aff)
  f <- withr::local_tempfile(fileext = ".mha")
  write_mha(img, f)
  expect_equal(read_mha(f)$affine, aff, tolerance = 1e-10)
})

test_that("read_mha() and write_mha() give clear errors", {
  f <- withr::local_tempfile(fileext = ".mha")
  writeLines("hello", f)
  expect_error(read_mha(f), "ElementDataFile", class = "fracimagR_error_input")
  expect_error(read_mha(tempfile()), "not found", class = "fracimagR_error_input")
  writeLines(c("NDims = 3", "DimSize = 2 2 2", "ElementType = MET_RGB",
               "ElementDataFile = LOCAL"), f)
  expect_error(read_mha(f), "ElementType", class = "fracimagR_error_input")
  expect_error(write_mha(as_frx_image(array(NA_real_, c(2, 2, 2))), f),
               class = "fracimagR_error_input")
  expect_error(write_mha(as_frx_image(array(1, c(2, 2, 2))), f, type = "MET_X"),
               class = "fracimagR_error_input")
})
