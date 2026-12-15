test_that("callus_volume() recovers the callus phantom", {
  ct <- frx_example("shaft_callus")
  cv <- callus_volume(ct)
  tr <- frx_example_truth("measures")
  expect_equal(cv$volume_ml, tr$value[tr$measure == "callus_volume"], tolerance = 0.02)
  expect_equal(cv$mean_hu, 450)
  expect_near(cv$fracture_z, 60, 1)
  m <- attr(cv, "mask")
  expect_equal(callus_hu(ct, m)$volume_ml, cv$volume_ml)
  expect_error(callus_volume(ct, hu_range = c(800, 150)), class = "fracimagR_error_input")
})

test_that("cortical_bridging() finds the open posterior quadrant", {
  b <- cortical_bridging(frx_example("shaft_callus"))
  expect_equal(b$name, c("anterior", "right", "posterior", "left"))
  expect_equal(b$bridged, c(TRUE, TRUE, FALSE, TRUE))
  expect_equal(attr(b, "bridged_fraction"), 0.75)
  expect_error(cortical_bridging(frx_example("shaft_callus"), n_sectors = 1),
               class = "fracimagR_error_input")
})
