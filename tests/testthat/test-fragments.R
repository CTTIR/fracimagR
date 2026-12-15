test_that("label_fragments() separates the pelvic phantom", {
  ct <- frx_example("pelvis_apc")
  fr <- label_fragments(ct, opening_mm = 0)
  tab <- attr(fr, "fragments")
  expect_equal(nrow(tab), 4L)
  tr <- frx_example_truth("fragments")
  tr <- tr[tr$phantom == "pelvis_apc", ]
  expect_equal(sort(tab$volume_ml), sort(tr$volume_ml), tolerance = 0.03)
  ia <- instance_agreement(frx_example("pelvis_apc", "mask"), fr)
  expect_equal(ia$tp, 4L)
  expect_gt(ia$mean_best_dice, 0.97)
})

test_that("bone_mask_hu() thresholds and fills", {
  ct <- frx_example("shaft_callus")
  b <- bone_mask_hu(ct, threshold = 1000, fill = "none")
  expect_s3_class(b, "frx_image")
  expect_true(all(read_image(ct)$data[b$data == 1] >= 1000))
  bf <- bone_mask_hu(ct, threshold = 1000, fill = "slice")
  expect_gt(sum(bf$data), sum(b$data))
  expect_error(bone_mask_hu(ct, threshold = "a"), class = "fracimagR_error_input")
})

test_that("fragment_table() and fragment_contacts() describe the fragments", {
  m <- frx_example("articular", "mask")
  ft <- fragment_table(m)
  tr <- frx_example_truth("fragments")
  tr <- tr[tr$phantom == "articular", ]
  expect_equal(ft$volume_ml, tr$volume_ml)
  fc <- fragment_contacts(m)
  g12 <- fc[fc$label_a == 1 & fc$label_b == 2, ]
  expect_near(g12$gap_mm, 2, 0.1)
  g13 <- fc[fc$label_a == 1 & fc$label_b == 3, ]
  expect_equal(g13$gap_mm, 0)
  expect_gt(g13$contact_mm2, 1000)
})

test_that("pengwin_labels() maps both schemes", {
  p <- pengwin_labels(c(0, 1, 2, 11, 21, 23))
  expect_equal(p$bone, c("background", "sacrum", "sacrum", "left hip", "right hip", "right hip"))
  expect_equal(p$fragment, c(NA, 1L, 2L, 1L, 1L, 3L))
  q <- pengwin_labels(c(51, 151), scheme = "2026")
  expect_equal(q$bone, c("left hip", "femur"))
})

test_that("frx_labels() offers the label schemes", {
  expect_equal(frx_labels()$name[4], "callus")
  expect_equal(nrow(frx_labels("pengwin2024")), 30L)
  expect_equal(nrow(frx_labels("pengwin2026")), 200L)
  expect_equal(nrow(frx_labels("verse")), 26L)
})
