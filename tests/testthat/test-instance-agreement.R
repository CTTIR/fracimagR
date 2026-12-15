test_that("instance_agreement() matches fragments regardless of label numbers", {
  a <- array(0L, c(20, 10, 10))
  a[2:8, , ] <- 1L
  a[12:19, , ] <- 2L
  b <- array(0L, dim(a))
  b[2:8, , ] <- 7L
  b[12:19, , ] <- 3L
  r <- instance_agreement(a, b, pixdim = c(1, 1, 1))
  expect_equal(r$tp, 2L)
  expect_equal(r$pq, 1)
  expect_true(r$count_equal)
  # one missed fragment and one merged prediction
  b2 <- array(0L, dim(a))
  b2[2:19, , ] <- 1L
  r2 <- instance_agreement(a, b2, pixdim = c(1, 1, 1))
  expect_equal(r2$n_pred, 1L)
  expect_lte(r2$tp, 1L)
  expect_false(r2$count_equal)
  expect_lt(r2$pq, 0.5)
  z <- instance_agreement(a, array(0L, dim(a)), pixdim = c(1, 1, 1))
  expect_equal(z$fn, 2L)
  expect_equal(z$mean_best_dice, 0)
  expect_error(instance_agreement(a, b, iou_threshold = 0.2, pixdim = c(1, 1, 1)),
               class = "fracimagR_error_input")
})
