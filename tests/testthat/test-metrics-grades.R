test_that("perfect agreement gives kappa 1", {
  g <- grade_agreement(c(0, 1, 2, 3), c(0, 1, 2, 3))
  expect_equal(g$kappa, 1)
  expect_equal(g$agreement, 1)
  expect_equal(g$sens_ge1, 1)
  expect_equal(g$spec_ge2, 1)
})

test_that("weighted kappa matches a hand calculation", {
  truth <- c(0, 0, 1, 2, 3, 0, 1, 2)
  pred <- c(0, 1, 1, 2, 2, 0, 0, 2)
  tab <- table(factor(truth, 0:3), factor(pred, 0:3))
  pr <- tab / sum(tab)
  d <- abs(outer(1:4, 1:4, "-")) / 3
  for (w in c("quadratic", "linear", "none")) {
    W <- switch(w, quadratic = 1 - d^2, linear = 1 - d, none = diag(4))
    po <- sum(W * pr)
    pe <- sum(W * outer(rowSums(pr), colSums(pr)))
    g <- grade_agreement(truth, pred, weights = w, levels = 0:3)
    expect_equal(g$kappa, (po - pe) / (1 - pe))
  }
  g <- grade_agreement(truth, pred, levels = 0:3)
  expect_equal(g$agreement, 5 / 8)
  # grade >= 1: truth positives 5, pred >= 1 among them 4
  expect_equal(g$sens_ge1, 4 / 5)
  expect_equal(g$spec_ge1, 2 / 3)
  expect_equal(g$sens_ge2, 3 / 3)
  expect_equal(g$spec_ge2, 5 / 5)
  expect_equal(dim(attr(g, "confusion")), c(4L, 4L))
})

test_that("unweighted kappa equals the classic formula", {
  truth <- c(1, 1, 2, 2, 2, 3)
  pred <- c(1, 2, 2, 2, 3, 3)
  g <- grade_agreement(truth, pred, weights = "none")
  po <- 4 / 6
  pe <- sum(c(2, 3, 1) / 6 * c(1, 3, 2) / 6)
  expect_equal(g$kappa, (po - pe) / (1 - pe))
})

test_that("missing pairs are dropped and inputs checked", {
  g <- grade_agreement(c(0, 1, NA, 2), c(0, NA, 1, 2), threshold = NULL)
  expect_equal(g$n, 2L)
  expect_equal(g$n_missing, 2L)
  expect_false("sens_ge1" %in% names(g))
  expect_error(grade_agreement(1:3, 1:2), class = "fracimagR_error_input")
  expect_error(grade_agreement(c(0, 4), c(0, 1), levels = 0:3), class = "fracimagR_error_input")
  expect_error(grade_agreement("a", "b"), class = "fracimagR_error_input")
})
