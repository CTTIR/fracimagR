test_that("landmarks_template lists names for every region", {
  for (r in c("distal_radius_pa", "distal_radius_lateral", "calcaneus_lateral",
              "proximal_femur_ap", "hip_tad", "ankle_mortise")) {
    t <- landmarks_template(r)
    expect_s3_class(t, "tbl_df")
    expect_true(all(t$region == r))
    expect_false(anyDuplicated(t$name) > 0)
    expect_true(all(nzchar(t$description)))
  }
  expect_error(landmarks_template("skull"))
})

test_that("read_landmarks reads CSV with label column and cases", {
  f <- withr::local_tempfile(fileext = ".csv")
  writeLines(c("case,label,x,y", "a,apex,1,2", "b,apex,3,4"), f)
  lm <- read_landmarks(f)
  expect_equal(lm$name, c("apex", "apex"))
  expect_equal(lm$case, c("a", "b"))
  expect_true(all(is.na(lm$z)))
  expect_equal(attr(lm, "coordinate_system"), "image")
  bad <- withr::local_tempfile(fileext = ".csv")
  writeLines(c("a,b", "1,2"), bad)
  expect_error(read_landmarks(bad), class = "fracimagR_error_input")
  expect_error(read_landmarks("nope.csv"), class = "fracimagR_error_input")
})

test_that("read_landmarks converts LPS fcsv to RAS", {
  f <- withr::local_tempfile(fileext = ".fcsv")
  writeLines(c(
    "# Markups fiducial file version = 4.11",
    "# CoordinateSystem = LPS",
    "# columns = id,x,y,z,ow,ox,oy,oz,vis,sel,lock,label,desc,associatedNodeID",
    "n0,10,20,30,0,0,0,1,1,1,0,apex,,",
    "n1,-1.5,2,3,0,0,0,1,1,1,0,screw_tip,,"
  ), f)
  lm <- read_landmarks(f)
  expect_equal(lm$name, c("apex", "screw_tip"))
  expect_equal(lm$x, c(-10, 1.5))
  expect_equal(lm$y, c(-20, -2))
  expect_equal(lm$z, c(30, 3))
  expect_equal(attr(lm, "coordinate_system"), "RAS")
  f0 <- withr::local_tempfile(fileext = ".fcsv")
  writeLines(c("# CoordinateSystem = 0",
               "n0,10,20,30,0,0,0,1,1,1,0,apex,,"), f0)
  expect_equal(read_landmarks(f0)$x, 10)
})

test_that("read_landmarks reads Slicer markups JSON", {
  skip_if_not_installed("jsonlite")
  f <- withr::local_tempfile(fileext = ".mrk.json")
  writeLines('{"markups":[{"type":"Fiducial","coordinateSystem":"LPS",
    "controlPoints":[{"label":"apex","position":[1,2,3]},
                     {"label":"screw_tip","position":[4,5,6]}]}]}', f)
  lm <- read_landmarks(f)
  expect_equal(lm$x, c(-1, -4))
  expect_equal(lm$y, c(-2, -5))
  expect_equal(lm$z, c(3, 6))
})

test_that("landmark checks give clear errors", {
  lm <- data.frame(name = c("shaft_proximal", "shaft_distal"), x = 0, y = c(0, 1))
  expect_error(radial_inclination(lm), "radial_styloid", class = "fracimagR_error_input")
  dup <- data.frame(name = c("apex", "apex"), x = 1, y = 1)
  expect_error(fracimagR:::lm_cases(dup, "apex"), class = "fracimagR_error_input")
  expect_error(radial_height(lm, pixel_spacing = -1), class = "fracimagR_error_input")
  expect_error(radial_height(list(1)), class = "fracimagR_error_input")
})

test_that("internal geometry helpers", {
  expect_equal(fracimagR:::lm_angle(c(1, 0), c(0, 1)), 90)
  expect_lt(fracimagR:::lm_line_angle(c(1, 0), c(-1, 0.0001)), 0.01)
  expect_equal(fracimagR:::lm_point_line(c(0, 2), c(-1, 0), c(1, 0)), 2)
  expect_equal(fracimagR:::lm_project(c(0.5, 3), c(0, 0), c(2, 0)), c(0.5, 0))
  expect_equal(fracimagR:::lm_angle(c(1, 0, 0), c(0, 0, 1)), 90)
  expect_error(fracimagR:::lm_unit(c(0, 0)), class = "fracimagR_error_input")
})
