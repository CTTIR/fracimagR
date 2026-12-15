test_that("Garden stages", {
  expect_equal(garden(c(FALSE, TRUE, TRUE, TRUE), c(NA, "none", "partial", "full")),
               c("I", "II", "III", "IV"))
  expect_equal(garden(c(FALSE, TRUE, TRUE), c(NA, "none", "full"), simplify = TRUE),
               c("undisplaced", "undisplaced", "displaced"))
  expect_true(is.na(garden(TRUE, NA)))
  expect_true(is.na(garden(NA, "full")))
  expect_error(garden(TRUE, "some"), class = "fracimagR_error_input")
})

test_that("Pauwels types with inclusive 30-50", {
  p <- pauwels(c(0, 29.9, 30, 50, 50.1, 90, NA))
  expect_equal(as.vector(p), c("I", "I", "II", "II", "III", "III", NA))
  expect_equal(attr(p, "ref"), "horizontal")
  expect_equal(attr(pauwels(40, ref = "shaft_perpendicular"), "ref"), "shaft_perpendicular")
  expect_error(pauwels(95), class = "fracimagR_error_input")
  expect_error(pauwels("30"), class = "fracimagR_error_input")
})

test_that("Neer parts", {
  expect_identical(neer_parts(gt_mm = c(2, 15, 15, 12, 10), lt_mm = c(0, 0, 0, 11, 0),
                              neck_mm = c(3, 4, 12, 20, 0), neck_deg = c(10, 20, 30, 60, 45)),
                   c(1L, 2L, 3L, 4L, 1L))
  expect_identical(neer_parts(neck_deg = 50), 2L)
  expect_error(neer_parts(gt_mm = -1), class = "fracimagR_error_input")
})

test_that("Schatzker types", {
  expect_equal(schatzker(c("lateral", "lateral", "lateral", "medial", "bicondylar"),
                         c("split", "split_depression", "depression", NA, NA)),
               c("I", "II", "III", "IV", "V"))
  expect_equal(schatzker(c("bicondylar", "lateral"), dissociation = TRUE), c("VI", "VI"))
  expect_true(is.na(schatzker("lateral")))
  expect_error(schatzker("posterior"), class = "fracimagR_error_input")
})

test_that("Weber types", {
  expect_equal(weber(c("below", "at", "Above", NA)), c("A", "B", "C", NA))
  expect_error(weber("level"), class = "fracimagR_error_input")
})

test_that("Sanders types", {
  expect_equal(sanders(c("A", "A", "b", "AC", "ABC", "", "BC"),
                       displacement_mm = c(1, 3, 2, 4, 6, 5, 1.99)),
               c("I", "IIA", "IIB", "IIIAC", "IV", "I", "I"))
  expect_true(is.na(sanders(NA, 3)))
  expect_true(is.na(sanders("A", NA)))
  expect_error(sanders("CA", 3), class = "fracimagR_error_input")
  expect_error(sanders("AD", 3), class = "fracimagR_error_input")
  expect_error(sanders(1, 3), class = "fracimagR_error_input")
})

test_that("Gustilo-Anderson grades", {
  expect_equal(gustilo_anderson(c(0.5, 1, 3, 8, 12, 6),
                                extensive_soft_tissue = c(FALSE, FALSE, FALSE, TRUE, TRUE, TRUE),
                                flap_needed = c(FALSE, FALSE, FALSE, FALSE, TRUE, FALSE),
                                arterial_repair = c(FALSE, FALSE, FALSE, FALSE, FALSE, TRUE)),
               c("I", "I", "II", "IIIA", "IIIB", "IIIC"))
  expect_equal(gustilo_anderson(NA, arterial_repair = TRUE), "IIIC")
  expect_true(is.na(gustilo_anderson(NA)))
  expect_error(gustilo_anderson(-2), class = "fracimagR_error_input")
})
