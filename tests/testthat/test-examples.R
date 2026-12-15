test_that("every example image exists and matches its mask grid", {
  for (nm in c("spine_wedge", "spine_biconcave", "spine_crush", "spine_burst",
               "pelvis_apc", "femoral_neck", "articular", "shaft_callus")) {
    img <- read_image(frx_example(nm))
    msk <- read_image(frx_example(nm, "mask"))
    expect_equal(dim(img$data), dim(msk$data), label = nm)
    expect_equal(img$affine, msk$affine, label = nm)
  }
  expect_true(file.exists(frx_example("radius_pa")))
  expect_error(frx_example("nope"), class = "rlang_error")
})

test_that("truth tables are complete", {
  expect_equal(nrow(frx_example_truth("spine")), 12L)
  expect_true(all(c("phantom", "measure", "value", "unit") %in%
                    names(frx_example_truth("measures"))))
  expect_true(all(frx_example_truth("fragments")$volume_ml > 0))
  expect_gt(nrow(frx_example_truth("radiograph")), 5L)
})

test_that("bundled example data stay small", {
  files <- list.files(system.file("extdata", package = "fracimagR"),
                      recursive = TRUE, full.names = TRUE)
  expect_lt(sum(file.size(files)) / 2^20, 5)
})
