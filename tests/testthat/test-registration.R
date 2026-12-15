test_that("register_rigid_icp() recovers a known rigid transform", {
  set.seed(1)
  p <- matrix(stats::rnorm(900, sd = 20), ncol = 3)
  a <- 10 * pi / 180
  R <- matrix(c(cos(a), sin(a), 0, -sin(a), cos(a), 0, 0, 0, 1), 3)
  q <- p %*% t(R) + matrix(c(5, -3, 2), nrow(p), 3, byrow = TRUE)
  fit <- register_rigid_icp(p, q, trim = 1)
  expect_s3_class(fit, "frx_rigid")
  expect_near(fracimagR:::rotation_angle(fit$rotation), 10, 0.1)
  expect_lt(fit$rmse_mm, 0.1)
  expect_output(print(fit), "rotation")
})

test_that("fragment_displacement() recovers the pelvic phantom", {
  m <- frx_example("pelvis_apc", "mask")
  d <- fragment_displacement(m, moving = 21, reference = c(11, 12), midline = 1)
  tr <- frx_example_truth("measures")
  rot <- tr$value[tr$measure == "right_hip_rotation"]
  sh <- tr$value[tr$measure == "right_hip_centroid_shift"]
  expect_near(d$rotation_deg, rot, 1)
  expect_near(d$translation_mm, sh, 1.5)
})

test_that("mirror_contralateral() reflects points across a plane", {
  p <- matrix(c(10, 0, 0, -4, 2, 1), ncol = 3, byrow = TRUE)
  mp <- mirror_contralateral(p, point = c(1, 0, 0), normal = c(1, 0, 0))
  expect_equal(unname(mp[, 1]), c(-8, 6))
  expect_equal(unname(mp[, 2:3]), p[, 2:3])
})
