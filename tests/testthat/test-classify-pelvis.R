test_that("Young-Burgess grades within each mechanism", {
  yb <- young_burgess(c("LC", "LC", "LC", "APC", "APC", "APC", "APC", "VS", "CM"),
                      iliac_wing = c(FALSE, TRUE, TRUE, NA, NA, NA, NA, NA, NA),
                      contralateral_open_book = c(FALSE, FALSE, TRUE, NA, NA, NA, NA, NA, NA),
                      symphysis_mm = c(NA, NA, NA, 18, 25, 32, 20, NA, NA),
                      anterior_si = c(NA, NA, NA, FALSE, FALSE, FALSE, TRUE, NA, NA),
                      complete_si = c(NA, NA, NA, FALSE, FALSE, FALSE, FALSE, NA, NA))
  expect_equal(yb, c("LC I", "LC II", "LC III", "APC I", "APC I", "APC II",
                     "APC II", "VS", "CM"))
  expect_equal(young_burgess("APC", symphysis_mm = 10, complete_si = TRUE), "APC III")
  expect_equal(young_burgess("apc", symphysis_mm = 22, symphysis_limit_mm = 20), "APC II")
  expect_true(is.na(young_burgess("APC", symphysis_mm = NA)))
  expect_true(is.na(young_burgess("LC", iliac_wing = NA)))
  expect_error(young_burgess("XX"), class = "fracimagR_error_input")
  expect_error(young_burgess("APC", symphysis_mm = -1), class = "fracimagR_error_input")
})

test_that("Tile types and groups", {
  expect_equal(tile_class(c("stable", "unstable", "unstable", "stable"),
                          c("stable", "stable", "unstable", "unstable")),
               c("A", "B", "C", "C"))
  expect_equal(tile_class("unstable", "stable", "lc_contralateral"), "B3")
  expect_equal(tile_class("stable", "stable", "avulsion"), "A1")
  expect_equal(tile_class("unstable", "unstable", "acetabular"), "C3")
  expect_true(is.na(tile_class(NA, "stable")))
  expect_error(tile_class("stable", "stable", "open_book"), class = "fracimagR_error_input")
})

test_that("Letournel coding helper", {
  l <- letournel_class(c("PW", "bc", "TPW", NA))
  expect_equal(l$code, c("PW", "BC", "TPW", NA))
  expect_equal(l$group, c("elementary", "associated", "associated", NA))
  expect_error(letournel_class("XY"), class = "fracimagR_error_input")
})

test_that("Matta grades", {
  expect_equal(matta_reduction(c(0, 1, 1.01, 2, 3, 3.01, NA)),
               c("anatomical", "anatomical", "imperfect", "imperfect",
                 "imperfect", "poor", NA))
  expect_error(matta_reduction(-1), class = "fracimagR_error_input")
})
