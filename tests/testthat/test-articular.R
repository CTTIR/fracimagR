test_that("fracture_gap() and step_off() recover the articular phantom", {
  m <- frx_example("articular", "mask")
  g <- fracture_gap(m, 1, 2)
  expect_near(g$gap_median_mm, 2, 0.2)
  ga <- fracture_gap(m, 1, 2, surface = "articular", up = c(0, 0, 1))
  expect_near(ga$gap_median_mm, 2, 0.2)
  s13 <- step_off(m, 1, 3, up = c(0, 0, 1))
  expect_near(abs(s13$step_mm), 3, 0.2)
  s12 <- step_off(m, 1, 2, up = c(0, 0, 1))
  expect_near(s12$step_mm, 0, 0.2)
  expect_error(fracture_gap(m, 1, 9), class = "fracimagR_error_input")
})

test_that("gap_area_3d() approximates the gap area", {
  m <- frx_example("articular", "mask")
  a <- gap_area_3d(m, up = c(0, 0, 1))
  expect_equal(a$gap_area_mm2, 80, tolerance = 0.1)
})

test_that("articular maps and plots work", {
  m <- frx_example("articular", "mask")
  am <- articular_map(m, up = c(0, 0, 1))
  expect_true(all(c("u", "v", "height", "label") %in% names(am)))
  expect_false(anyNA(am$u))
  p <- plot_articular_map(m, up = c(0, 0, 1), reference = 1)
  expect_s3_class(p, "ggplot")
  expect_silent(ggplot2::ggplot_build(p))
})

test_that("fracture_plane() measures the Pauwels-type angle", {
  m <- frx_example("femoral_neck", "mask")
  fp <- fracture_plane(m, 1, 2, shaft_axis = c(0, 0, 1))
  expect_near(fp$coronal_angle_deg, 55, 3)
  g <- fracture_gap(m, 1, 2)
  expect_near(g$gap_median_mm, 3, 0.5)
})
