test_that("genant_from_ratio uses the VerSe limits by default", {
  x <- c(-5, 0, 19.99, 20, 24.99, 25, 39.99, 40, 80, NA)
  expect_identical(genant_from_ratio(x), c(0L, 0L, 0L, 1L, 1L, 2L, 2L, 3L, 3L, NA))
  expect_identical(genant_from_ratio(c(20, 20.01, 25, 25.01, 40, 40.01),
                                     boundary = "upper_inclusive"),
                   c(0L, 1L, 1L, 2L, 2L, 3L))
  expect_identical(genant_from_ratio(c(14, 16), thresholds = c(15, 25, 40)), c(0L, 1L))
  expect_error(genant_from_ratio(10, thresholds = c(25, 20, 40)),
               class = "fracimagR_error_input")
  expect_error(genant_from_ratio("a"), class = "fracimagR_error_input")
})

test_that("genant_grade grades wedge and biconcave against the posterior height", {
  g <- genant_grade(ha = c(25, 18, 26, 15), hm = c(24, 25, 19, 20), hp = 25)
  expect_s3_class(g, "tbl_df")
  expect_equal(g$reduction_pct, c(4, 28, 24, 40))
  expect_identical(g$grade, c(0L, 2L, 1L, 3L))
  expect_equal(g$morphology, c("normal", "wedge", "biconcave", "wedge"))
  expect_equal(g$limiting_height[2:3], c("anterior", "middle"))
  expect_equal(g$reduction_posterior_pct, rep(0, 4))
})

test_that("a crush needs an external reference", {
  g <- genant_grade(15, 15, 15, ref = "adjacent_mean", ref_height = 25)
  expect_equal(g$reduction_pct, 40)
  expect_identical(g$grade, 3L)
  expect_equal(g$morphology, "crush")
  m <- genant_grade(c(20, 25), c(25, 25), c(25, 25), ref = "expected",
                    ref_height = rbind(c(25, 25, 25), c(30, 28, 26)))
  expect_equal(m$reduction_anterior_pct, c(20, 100 * (1 - 25 / 30)))
  expect_identical(m$grade, c(1L, 0L))
  expect_error(genant_grade(1, 1, 1, ref = "expected"), class = "fracimagR_error_input")
  expect_error(genant_grade(1, 1, 1, ref_height = 2), class = "fracimagR_error_input")
  expect_error(genant_grade(1, 1, 1, ref = "expected", ref_height = c(1, 2)),
               class = "fracimagR_error_input")
  expect_error(genant_grade(1, 1, 1, ref = "expected", ref_height = -1),
               class = "fracimagR_error_input")
})

test_that("genant_grade handles NA and bad input", {
  g <- genant_grade(c(NA, 20), 25, 25)
  expect_identical(g$grade, c(NA, 1L))
  expect_true(is.na(g$morphology[1]))
  expect_error(genant_grade(-1, 1, 1), class = "fracimagR_error_input")
  expect_error(genant_grade(1:2, 1:3, 1), class = "fracimagR_error_input")
  expect_identical(genant_grade(20, 25, 25, boundary = "upper_inclusive")$grade, 0L)
})

test_that("TL AOSIS follows Kepler et al. 2016", {
  m <- c("A0", "A1", "A2", "A3", "A4", "B1", "B2", "B3", "C")
  expect_identical(tl_aosis(m), c(0L, 1L, 2L, 3L, 5L, 5L, 6L, 7L, 8L))
  n <- c("N0", "N1", "N2", "N3", "N4", "NX")
  expect_identical(tl_aosis("A0", n), c(0L, 1L, 2L, 4L, 4L, 3L))
  expect_identical(tl_aosis("A3", "N2", m1 = TRUE, m2 = TRUE), 6L)
  expect_identical(tl_aosis("a3", "nx"), 6L)
  expect_identical(tl_aosis(NA, "N0"), NA_integer_)
  expect_error(tl_aosis("A5"), class = "fracimagR_error_input")
  expect_error(tl_aosis(c("A1", "A2"), c("N0", "N1", "N2")), class = "fracimagR_error_input")
})

test_that("aospine_tl codes and suggests", {
  a <- aospine_tl(c("A1", "A4", "B2"), neurology = c("N0", "N0", "NX"),
                  m1 = c(FALSE, FALSE, TRUE))
  expect_equal(a$code, c("A1 N0", "A4 N0", "B2 NX M1"))
  expect_equal(a$type, c("A", "A", "B"))
  expect_equal(a$tl_aosis, c(1L, 5L, 10L))
  expect_equal(a$suggestion, c("non-operative", "either", "operative"))
  expect_equal(aospine_tl("A3", thresholds = c(2, 3))$suggestion, "either")
  expect_error(aospine_tl("A1", thresholds = c(5, 3)), class = "fracimagR_error_input")
})

test_that("TLICS points and suggestion", {
  t <- tlics(c("compression", "burst", "translation", "distraction"),
             plc = c("intact", "intact", "indeterminate", "injured"),
             neurology = c("intact", "root", "complete", "cauda_equina"))
  expect_identical(t$total, c(1L, 4L, 7L, 10L))
  expect_equal(t$suggestion, c("non-operative", "indeterminate", "operative", "operative"))
  expect_identical(tlics("burst", "indeterminate")$total, 4L)
  expect_identical(tlics("compression", neurology = "incomplete")$total, 4L)
  expect_true(is.na(tlics(NA)$total))
  expect_error(tlics("wedge"), class = "fracimagR_error_input")
})

test_that("SLIC points including cord compression", {
  s <- slic(c("none", "compression", "burst", "distraction", "translation"),
            dlc = c("intact", "intact", "indeterminate", "disrupted", "disrupted"),
            neurology = c("intact", "root", "intact", "complete", "incomplete"),
            cord_compression = c(TRUE, FALSE, FALSE, FALSE, TRUE))
  expect_identical(s$neurology_points, c(0L, 1L, 0L, 2L, 4L))
  expect_identical(s$total, c(0L, 2L, 3L, 7L, 10L))
  expect_equal(s$suggestion[1:3], rep("non-operative", 3))
  expect_equal(slic("burst", "disrupted")$suggestion, "either")
  expect_error(slic("burst", cord_compression = "maybe"), class = "fracimagR_error_input")
})
