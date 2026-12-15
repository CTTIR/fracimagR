test_that("box_iou computes overlaps", {
  a <- data.frame(xmin = 0, ymin = 0, xmax = 10, ymax = 10)
  b <- data.frame(xmin = c(0, 5, 20), ymin = c(0, 0, 20), xmax = c(10, 15, 30), ymax = c(10, 10, 30))
  expect_equal(box_iou(a, b), matrix(c(1, 50 / 150, 0), 1))
  expect_equal(box_iou(matrix(c(0, 0, 2, 2), 1), matrix(c(1, 1, 3, 3), 1)), matrix(1 / 7))
  expect_error(box_iou(data.frame(x = 1), b), class = "fracimagR_error_input")
})

test_that("detection_metrics matches greedily by score and computes AP", {
  truth <- data.frame(image = c("a", "a", "b"), xmin = c(10, 50, 5),
                      ymin = c(10, 50, 5), xmax = c(30, 80, 25), ymax = c(30, 80, 25))
  pred <- data.frame(image = c("a", "a", "b", "b"),
                     xmin = c(11, 100, 6, 40), ymin = c(9, 100, 5, 40),
                     xmax = c(31, 120, 24, 60), ymax = c(31, 120, 26, 60),
                     score = c(0.9, 0.8, 0.7, 0.2))
  m <- detection_metrics(pred, truth)
  expect_equal(m$class, "all")
  expect_equal(c(m$tp, m$fp, m$fn), c(2, 2, 1))
  expect_equal(m$recall, 2 / 3)
  expect_equal(m$precision, 0.5)
  # ranked: TP, FP, TP, FP -> precision envelope 1, 2/3 at recall 1/3, 2/3
  expect_equal(m$ap, 1 / 3 * 1 + 1 / 3 * 2 / 3)
  pi <- attr(m, "per_image")
  expect_equal(pi$tp[pi$image == "a"], 1)
  expect_equal(pi$fn[pi$image == "a"], 1)
  perfect <- truth
  perfect$score <- 1
  expect_equal(detection_metrics(perfect, truth)$ap, 1)
  expect_equal(detection_metrics(pred[0, ], truth)$ap, 0)
})

test_that("detection_metrics duplicates and classes", {
  truth <- data.frame(image = "a", class = c("x", "y"), xmin = 0, ymin = 0, xmax = 10, ymax = 10)
  pred <- data.frame(image = "a", class = c("x", "x", "y"), xmin = 0, ymin = 0,
                     xmax = 10, ymax = 10, score = c(0.9, 0.8, 0.5))
  m <- detection_metrics(pred, truth)
  expect_equal(m$class, c("x", "y"))
  expect_equal(m$tp, c(1, 1))
  expect_equal(m$fp, c(1, 0))
  pooled <- detection_metrics(pred, truth, by_class = FALSE)
  expect_equal(c(pooled$tp, pooled$fp), c(2, 1))
  expect_error(detection_metrics(pred, truth, iou = 2), class = "fracimagR_error_input")
  expect_error(detection_metrics(pred[, -7], truth), class = "fracimagR_error_input")
})
