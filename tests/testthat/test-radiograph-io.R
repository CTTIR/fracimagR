test_that("read_radiograph reads 16-bit PNG as stored integers", {
  skip_if_not_installed("png")
  f <- withr::local_tempfile(fileext = ".png")
  v <- matrix(c(0, 1000, 30000, 65535, 12, 4095), 2, 3)
  write_png16(v, f)
  rx <- read_radiograph(f)
  expect_s3_class(rx, "frx_radiograph")
  expect_equal(rx$data, v)
  expect_equal(rx$bit_depth, 16L)
  expect_true(all(is.na(rx$pixel_spacing)))
  expect_message(print(rx), "unknown spacing")
  rx2 <- read_radiograph(f, pixel_spacing = 0.14)
  expect_equal(rx2$pixel_spacing, c(0.14, 0.14))
  expect_equal(rx2$spacing_source, "user")
})

test_that("read_radiograph reads 8-bit and colour PNG and JPEG", {
  skip_if_not_installed("png")
  f <- withr::local_tempfile(fileext = ".png")
  rgb <- array(0, c(2, 2, 3))
  rgb[, , 1] <- 1
  png::writePNG(rgb, f)
  rx <- read_radiograph(f)
  expect_equal(rx$bit_depth, 8L)
  expect_equal(rx$data, matrix(85, 2, 2))
  skip_if_not_installed("jpeg")
  j <- withr::local_tempfile(fileext = ".jpg")
  jpeg::writeJPEG(matrix(0.5, 8, 8), j, quality = 1)
  rj <- read_radiograph(j)
  expect_equal(dim(rj$data), c(8L, 8L))
  expect_equal(mean(rj$data), 128, tolerance = 0.02)
  expect_error(read_radiograph("missing.png"), class = "fracimagR_error_input")
})

test_that("read_radiograph reads a DICOM DX and inverts MONOCHROME1", {
  skip_if_not(exists("dicom_read_pixels", envir = asNamespace("fracimagR")))
  le <- function(x, n) fracimagR:::dicom_le(x, n)
  tag <- function(g, e) c(le(g, 2), le(e, 2))
  txt <- function(g, e, vr, v) {
    b <- charToRaw(v)
    if (length(b) %% 2) b <- c(b, if (vr == "UI") as.raw(0) else charToRaw(" "))
    c(tag(g, e), charToRaw(vr), le(length(b), 2), b)
  }
  us <- function(g, e, v) c(tag(g, e), charToRaw("US"), le(2, 2), le(v, 2))
  px <- matrix(c(0, 100, 200, 300, 400, 500), 2, 3, byrow = TRUE)
  pix <- unlist(lapply(as.vector(t(px)), le, 2))
  bytes <- c(as.raw(rep(0, 128)), charToRaw("DICM"),
             txt(0x0002, 0x0010, "UI", "1.2.840.10008.1.2.1"),
             txt(0x0008, 0x0060, "CS", "DX"),
             txt(0x0018, 0x1164, "DS", "0.15\\0.15"),
             us(0x0028, 0x0002, 1),
             txt(0x0028, 0x0004, "CS", "MONOCHROME1"),
             us(0x0028, 0x0010, 2), us(0x0028, 0x0011, 3),
             us(0x0028, 0x0100, 16), us(0x0028, 0x0101, 12),
             us(0x0028, 0x0103, 0),
             c(tag(0x7FE0, 0x0010), charToRaw("OW"), as.raw(c(0, 0)), le(length(pix), 4), pix))
  f <- withr::local_tempfile(fileext = ".dcm")
  writeBin(bytes, f)
  rx <- read_radiograph(f)
  expect_equal(rx$format, "DICOM")
  expect_equal(rx$data, 500 - px)
  expect_equal(rx$pixel_spacing, c(0.15, 0.15))
  expect_equal(rx$spacing_source, "ImagerPixelSpacing")
})

coco_json <- '{
 "images": [{"id": 1, "file_name": "a.jpg", "width": 100, "height": 80},
            {"id": 2, "file_name": "b.jpg", "width": 100, "height": 80}],
 "annotations": [
   {"id": 1, "image_id": 1, "category_id": 3, "bbox": [10, 20, 30, 40]},
   {"id": 2, "image_id": 1, "category_id": 3, "bbox": [5, 5, 5, 5],
    "segmentation": [[5, 5, 10, 5, 10, 10, 5, 10]]}],
 "categories": [{"id": 3, "name": "fractured"}]
}'

test_that("COCO annotations become a tidy table", {
  skip_if_not_installed("jsonlite")
  f <- withr::local_tempfile(fileext = ".json")
  writeLines(coco_json, f)
  a <- read_annotations(f)
  expect_equal(nrow(a), 2)
  expect_equal(a$class, c("fractured", "fractured"))
  expect_equal(unlist(a[1, c("xmin", "ymin", "xmax", "ymax")]),
               c(xmin = 10, ymin = 20, xmax = 40, ymax = 60))
  expect_equal(a$geometry, c("box", "polygon"))
  expect_null(a$points[[1]])
  expect_equal(dim(a$points[[2]]), c(4L, 2L))
  expect_equal(a$image_width, c(100, 100))
})

test_that("YOLO annotations are scaled to pixels", {
  d <- withr::local_tempdir()
  writeLines(c("0 0.5 0.5 0.2 0.1", "1 0.1 0.1 0.2 0.1 0.2 0.2"), file.path(d, "img1.txt"))
  writeLines(c("fracture", "text"), file.path(d, "classes.txt"))
  a <- read_annotations(d, image_size = c(400, 300))
  expect_equal(a$class, c("fracture", "text"))
  expect_equal(unlist(a[1, c("xmin", "ymin", "xmax", "ymax")]),
               c(xmin = 160, ymin = 135, xmax = 240, ymax = 165))
  expect_equal(a$geometry, c("box", "polygon"))
  expect_false(any(a$normalised))
  n <- read_annotations(d, format = "yolo")
  expect_true(all(n$normalised))
  expect_equal(n$xmax[1], 0.6)
  sizes <- data.frame(image = "img1.png", width = 200, height = 100)
  s <- read_annotations(d, format = "yolo", image_size = sizes)
  expect_equal(s$image[1], "img1.png")
  expect_equal(s$xmin[1], 80)
  skip_if_not_installed("png")
  png::writePNG(matrix(0, 50, 60), file.path(d, "img1.png"))
  r <- read_annotations(d, format = "yolo", image_dir = d)
  expect_equal(r$image_width[1], 60)
  expect_equal(r$image_height[1], 50)
})

test_that("Pascal VOC annotations", {
  skip_if_not_installed("xml2")
  f <- withr::local_tempfile(fileext = ".xml")
  writeLines('<annotation><filename>a.jpg</filename>
    <size><width>100</width><height>80</height><depth>1</depth></size>
    <object><name>fractured</name><bndbox><xmin>10</xmin><ymin>20</ymin>
    <xmax>40</xmax><ymax>60</ymax></bndbox></object></annotation>', f)
  a <- read_annotations(f)
  expect_equal(a$image, "a.jpg")
  expect_equal(a$class, "fractured")
  expect_equal(a$xmax, 40)
  expect_equal(a$image_height, 80)
})

test_that("VGG annotator JSON", {
  skip_if_not_installed("jsonlite")
  f <- withr::local_tempfile(fileext = ".json")
  writeLines('{"a.jpg123": {"filename": "a.jpg", "size": 123, "regions": [
     {"shape_attributes": {"name": "polygon", "all_points_x": [1, 5, 5],
      "all_points_y": [2, 2, 9]}, "region_attributes": {"label": "fracture"}},
     {"shape_attributes": {"name": "rect", "x": 1, "y": 1, "width": 3, "height": 4},
      "region_attributes": {}}]}}', f)
  a <- read_annotations(f, format = "vgg")
  expect_equal(a$geometry, c("polygon", "box"))
  expect_equal(a$class, c("fracture", NA))
  expect_equal(a$ymax, c(9, 5))
  expect_equal(read_annotations(f)$geometry, c("polygon", "box"))
})

test_that("GRAZPEDWRI-DX (Supervisely) annotations", {
  skip_if_not_installed("jsonlite")
  d <- withr::local_tempdir()
  writeLines('{"description": "", "tags": [], "size": {"height": 300, "width": 200},
    "objects": [
      {"classTitle": "fracture", "geometryType": "rectangle",
       "points": {"exterior": [[10, 20], [50, 60]], "interior": []}},
      {"classTitle": "axis", "geometryType": "line",
       "points": {"exterior": [[1, 1], [5, 100], [6, 150]], "interior": []}}]}',
    file.path(d, "0001_1_RT.png.json"))
  a <- read_annotations(d)
  expect_equal(a$image, c("0001_1_RT.png", "0001_1_RT.png"))
  expect_equal(a$geometry, c("box", "line"))
  expect_equal(a$ymax, c(60, 150))
  expect_equal(nrow(a$points[[2]]), 3L)
  expect_equal(a$image_width, c(200, 200))
})

test_that("read_annotations errors clearly", {
  d <- withr::local_tempdir()
  expect_error(read_annotations(d), class = "fracimagR_error_input")
  expect_error(read_annotations(file.path(d, "x")), class = "fracimagR_error_input")
  writeLines("0 0.5 0.5 0.1 0.1", file.path(d, "a.txt"))
  expect_error(read_annotations(d, format = "voc"), class = "fracimagR_error_input")
})

test_that("class names come from labels.txt, meta.yaml and Supervisely meta.json", {
  d <- withr::local_tempdir()
  lab <- file.path(d, "labels")
  dir.create(lab)
  writeLines("1 0.5 0.5 0.1 0.1", file.path(lab, "a.txt"))
  writeLines(c("names:", "- boneanomaly", "- fracture", "nc: 2"), file.path(d, "meta.yaml"))
  expect_equal(read_annotations(lab)$class, "fracture")
  writeLines("names: ['x', 'y']", file.path(d, "meta.yaml"))
  expect_equal(read_annotations(lab)$class, "y")
  writeLines("fractured", file.path(lab, "labels.txt"))
  writeLines("0 0.5 0.5 0.1 0.1", file.path(lab, "a.txt"))
  expect_equal(read_annotations(lab)$class, "fractured")
  skip_if_not_installed("jsonlite")
  s <- file.path(d, "sv")
  dir.create(file.path(s, "wrist", "ann"), recursive = TRUE)
  writeLines('{"classes": [{"title": "axis", "shape": "line"},
    {"title": "fracture", "shape": "rectangle"}]}', file.path(s, "meta.json"))
  writeLines('{"tags": [{"name": "ao_classification", "value": "23r-M/2.1"}, "initial_exam"],
    "objects": [{"classTitle": "axis", "points": {"exterior": [[1, 2], [3, 40]]}},
                {"classTitle": "fracture", "points": {"exterior": [[1, 2], [3, 40]]}}],
    "size": {"height": 50, "width": 20}}', file.path(s, "wrist", "ann", "img1.json"))
  a <- read_annotations(file.path(s, "wrist", "ann"))
  expect_equal(a$geometry, c("line", "box"))
  expect_equal(a$image_tags[1], "ao_classification=23r-M/2.1;initial_exam")
})
