test_that("RUST totals", {
  r <- rust(c(1, 3), c(2, 3), c(1, 2), c(2, 3))
  expect_s3_class(r, "tbl_df")
  expect_identical(r$total, c(6L, 11L))
  expect_identical(rust(1, 1, 1, 1)$total, 4L)
  expect_identical(rust(3, 3, 3, NA)$total, NA_integer_)
  expect_error(rust(4, 1, 1, 1), class = "fracimagR_error_input")
  expect_error(rust(1.5, 1, 1, 1), class = "fracimagR_error_input")
  expect_error(rust(1:2, 1:3, 1, 1), class = "fracimagR_error_input")
})

test_that("mRUST totals and union cut-off", {
  m <- mrust(c(3, 4, 1), c(3, 4, 1), c(3, 3, 1), c(3, 4, 1))
  expect_identical(m$total, c(12L, 15L, 4L))
  expect_equal(m$union, c(FALSE, TRUE, FALSE))
  expect_equal(mrust(3, 3, 3, 3, union_cutoff = 12)$union, TRUE)
  expect_error(mrust(5, 1, 1, 1), class = "fracimagR_error_input")
  expect_error(mrust(1, 1, 1, 1, union_cutoff = NA), class = "fracimagR_error_input")
})
