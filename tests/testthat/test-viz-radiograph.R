ph <- function(f) {
  read_landmarks(system.file("extdata", "phantom", f, package = "fracimagR"))
}

test_that("plot_radiograph_landmarks draws every phantom set", {
  sets <- c("landmarks_radius_pa.csv", "landmarks_radius_lateral.csv",
            "landmarks_calcaneus_lateral.csv", "landmarks_hip_ap.csv",
            "landmarks_hip_lateral.csv", "landmarks_ankle_mortise.csv")
  for (s in sets) {
    p <- plot_radiograph_landmarks(ph(s), pixel_spacing = 0.1)
    expect_s3_class(p, "ggplot")
    expect_silent(ggplot2::ggplot_build(p))
  }
})

test_that("measure labels carry the measured values", {
  p <- plot_radiograph_landmarks(ph("landmarks_radius_pa.csv"), pixel_spacing = 0.1)
  labs <- unlist(lapply(p$layers, function(l) l$data$text))
  expect_true(any(grepl("radial inclination 23.0", labs, fixed = TRUE)))
  expect_true(any(grepl("radial height 11.0 mm", labs, fixed = TRUE)))
  q <- plot_radiograph_landmarks(ph("landmarks_hip_ap.csv"), pixel_spacing = 0.1,
                                 measures = "pauwels", pauwels_ref = "horizontal")
  labs <- unlist(lapply(q$layers, function(l) l$data$text))
  expect_true(any(grepl("Pauwels 63.0", labs, fixed = TRUE)))
  expect_error(plot_radiograph_landmarks(ph("landmarks_radius_pa.csv"), measures = "bohler"),
               class = "fracimagR_error_input")
})

test_that("an image is drawn underneath", {
  lm <- ph("landmarks_calcaneus_lateral.csv")
  img <- matrix(stats::runif(400 * 900), 400, 900)
  p <- plot_radiograph_landmarks(lm, image = img, labels = FALSE, max_pixels = 100)
  expect_s3_class(p$layers[[1]]$geom, "GeomRaster")
  expect_lte(nrow(p$layers[[1]]$data), 100 * 100)
  expect_error(plot_radiograph_landmarks(lm, image = "x"), class = "fracimagR_error_input")
})
