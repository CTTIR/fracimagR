test_that("totalseg_bones() asks only for the chosen bones", {
  dir <- withr::local_tempdir()
  ct <- touch(file.path(dir, "ct.nii.gz"))
  rec <- local_fake_tools()
  out <- totalseg_bones(ct, bones = c("pelvis", "femur"), verbose = FALSE)
  args <- rec$calls[[1]]$args
  expect_equal(rec$calls[[1]]$cmd, "TotalSegmentator")
  expect_true(all(c("sacrum", "hip_left", "femur_right") %in% args))
  expect_false(any(grepl("^vertebrae_", args)))
  expect_false(any(grepl("^rib_", args)))
  expect_false("--fast" %in% args)
  expect_length(attr(out, "files"), 5L)
  expect_true(all(file.exists(attr(out, "files"))))
  # a second call reuses the verified output
  out2 <- totalseg_bones(ct, bones = c("pelvis", "femur"), verbose = FALSE)
  expect_length(rec$calls, 1L)
  expect_equal(out2, out)
  expect_error(totalseg_bones(ct, bones = "brain"), class = "rlang_error")
})

test_that("bone groups list the TotalSegmentator structure names", {
  expect_length(totalseg_bone_rois("spine"), 25L)
  expect_equal(totalseg_bone_rois("pelvis"), c("sacrum", "hip_left", "hip_right"))
  expect_length(totalseg_bone_rois(), 25L + 3L + 2L + 6L + 1L)
})

test_that("the vertebral body and licensed tasks write one label map", {
  dir <- withr::local_tempdir()
  ct <- touch(file.path(dir, "ct.nii.gz"))
  rec <- local_fake_tools()
  out <- totalseg_bones(ct, task = "vertebrae_body", verbose = FALSE)
  expect_equal(arg_value(rec$calls[[1]]$args, "-ta"), "vertebrae_body")
  expect_true("--ml" %in% rec$calls[[1]]$args)
  expect_equal(basename(out), "ct_totalseg_vertebrae_body.nii.gz")
  withr::local_envvar(TOTALSEG_HOME_DIR = dir)
  expect_warning(totalseg_bones(ct, task = "appendicular_bones", verbose = FALSE),
                 class = "fracimagR_warning_licence")
})

test_that("nnunet_predict() names the input as nnU-Net expects", {
  dir <- withr::local_tempdir()
  ct <- touch(file.path(dir, "case7.nii.gz"))
  rec <- local_fake_tools()
  out <- nnunet_predict(ct, dataset = "Dataset101_Pelvis", folds = 0:1,
                        verbose = FALSE)
  args <- rec$calls[[1]]$args
  expect_equal(rec$calls[[1]]$cmd, "nnUNetv2_predict")
  expect_equal(arg_value(args, "-d"), "Dataset101_Pelvis")
  expect_equal(arg_value(args, "-c"), "3d_fullres")
  expect_true(all(c("0", "1") %in% args))
  expect_equal(basename(out), "case7.nii.gz")
  expect_true(file.exists(out))
  expect_error(nnunet_predict(ct), class = "fracimagR_error_input")
})

test_that("yolo_detect() reads the detections", {
  dir <- withr::local_tempdir()
  img <- touch(file.path(dir, "wrist.png"))
  rec <- local_fake_tools()
  boxes <- yolo_detect(img, model = "m.pt", output_dir = dir, conf = 0.3,
                       verbose = FALSE)
  expect_equal(rec$calls[[1]]$cmd, "yolo")
  expect_true("conf=0.3" %in% rec$calls[[1]]$args)
  expect_equal(nrow(boxes), 2L)
  expect_equal(boxes$class, c(0L, 3L))
  expect_equal(boxes$confidence, c(0.91, 0.40))
  expect_error(yolo_detect(file.path(dir, "none.png"), "m.pt"),
               class = "fracimagR_error_input")
  local_fake_tools(exit_code = 1L)
  expect_null(yolo_detect(img, model = "m.pt", output_dir = dir, verbose = FALSE))
})

test_that("failed or incomplete tool runs give NA", {
  dir <- withr::local_tempdir()
  ct <- touch(file.path(dir, "ct.nii.gz"))
  local_fake_tools(exit_code = 1L)
  expect_true(is.na(totalseg_bones(ct, task = "vertebrae_body", verbose = FALSE)))
  local_fake_tools(write = FALSE)
  expect_warning(out <- totalseg_bones(ct, bones = "skull", verbose = FALSE),
                 class = "fracimagR_warning_tool")
  expect_true(is.na(out))
  expect_error(totalseg_bones(file.path(dir, "missing.nii.gz")),
               class = "fracimagR_error_input")
})
