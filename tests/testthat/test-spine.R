truth <- function(phantom, level) {
  t <- frx_example_truth("spine")
  t[t$phantom == phantom & t$level == level, ]
}

test_that("vertebral heights recover the phantom truth", {
  for (ph in c("spine_wedge", "spine_biconcave", "spine_crush", "spine_burst")) {
    h <- vertebral_heights(frx_example(ph, "mask"))
    expect_equal(h$label, c(20L, 21L, 22L))
    l2 <- h[h$label == 21, ]
    tr <- truth(ph, "L2")
    expect_near(c(l2$ha_mm, l2$hm_mm, l2$hp_mm), c(tr$ha_mm, tr$hm_mm, tr$hp_mm), 0.5, label = ph)
    expect_near(h$hp_mm[h$label != 21], c(26, 26), 0.5)
  }
})

test_that("genant_from_mask() grades the phantom fractures", {
  g <- genant_from_mask(frx_example("spine_wedge", "mask"))
  expect_equal(g$grade[g$label == 21], 2L)
  expect_equal(g$morphology[g$label == 21], "wedge")
  expect_equal(g$grade[g$label != 21], c(0L, 0L))
  b <- genant_from_mask(frx_example("spine_biconcave", "mask"))
  expect_equal(b$grade[b$label == 21], 1L)
  expect_equal(b$morphology[b$label == 21], "biconcave")
  # a uniform crush is invisible to the posterior reference ...
  cp <- genant_from_mask(frx_example("spine_crush", "mask"))
  expect_equal(cp$grade[cp$label == 21], 0L)
  # ... but not to the mean of the adjacent vertebrae
  ca <- genant_from_mask(frx_example("spine_crush", "mask"), ref = "adjacent_mean")
  expect_equal(ca$grade[ca$label == 21], 3L)
  expect_equal(ca$morphology[ca$label == 21], "crush")
  # "both" takes the larger reduction of the two references
  cb <- genant_from_mask(frx_example("spine_crush", "mask"), ref = "both")
  expect_equal(cb$grade[cb$label == 21], 3L)
  expect_equal(cb$reference[cb$label == 21], "adjacent_mean")
  wb <- genant_from_mask(frx_example("spine_wedge", "mask"), ref = "both")
  expect_equal(wb$grade[wb$label == 21], 2L)
  expect_true(all(wb$reduction_pct >= g$reduction_pct - 1e-9))
})

test_that("kyphosis_angle() measures the wedge between the endplates", {
  k <- kyphosis_angle(frx_example("spine_wedge", "mask"), 21)
  tr <- truth("spine_wedge", "L2")$wedge_angle_deg
  expect_near(k$angle_deg, tr, 1)
  k2 <- kyphosis_angle(frx_example("spine_wedge", "mask"), 20, 22)
  expect_near(k2$angle_deg, 0, 1)
})

test_that("canal_compromise() finds the retropulsed fragment", {
  cc <- canal_compromise(frx_example("spine_burst", "mask"), 21)
  tr <- frx_example_truth("measures")
  expect_near(cc$compromise_pct[cc$role == "injured"],
               tr$value[tr$measure == "canal_compromise_pct" & tr$phantom == "spine_burst"], 1)
  # the ring of a depressed endplate is not taken for the canal
  cb <- canal_compromise(frx_example("spine_biconcave", "mask"), 21)
  expect_near(cb$compromise_pct[cb$role == "injured"], 0, 0.5)
  cw <- canal_compromise(frx_example("spine_wedge", "mask"), 21)
  expect_near(cw$compromise_pct[cw$role == "injured"], 0, 0.5)
  expect_error(canal_compromise(frx_example("spine_wedge", "mask"), 5),
               class = "fracimagR_error_input")
})

test_that("l1_trabecular_hu() reads the trabecular core", {
  r <- l1_trabecular_hu(frx_example("spine_wedge"), frx_example("spine_wedge", "mask"))
  expect_equal(r$mean_hu, 140)
  expect_true(r$le_160)
  expect_false(r$le_110)
})

test_that("verse_labels() follows the VerSe numbering", {
  v <- verse_labels()
  expect_equal(nrow(v), 26L)
  expect_equal(v$name[v$label == 28], "T13")
  expect_equal(v$name[v$label == 20], "L1")
  expect_lt(v$order[v$label == 19], v$order[v$label == 28])
  expect_lt(v$order[v$label == 28], v$order[v$label == 20])
})

test_that("plot_vertebral_heights() draws the measurement", {
  m <- frx_example("spine_wedge", "mask")
  p <- plot_vertebral_heights(frx_example("spine_wedge"), m)
  expect_s3_class(p, "ggplot")
  expect_silent(ggplot2::ggplot_build(p))
})
