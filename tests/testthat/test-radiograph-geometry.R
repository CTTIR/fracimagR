ph <- function(f) {
  read_landmarks(system.file("extdata", "phantom", f, package = "fracimagR"))
}
truth <- utils::read.csv(system.file("extdata", "phantom", "truth_radiograph.csv",
                                     package = "fracimagR"))
tv <- function(set, measure) truth$value[truth$set == set & truth$measure == measure]

test_that("distal radius measures recover the phantom", {
  pa <- ph("landmarks_radius_pa.csv")
  lat <- ph("landmarks_radius_lateral.csv")
  expect_equal(radial_inclination(pa, 0.1), tv("radius_pa", "radial_inclination"), tolerance = 1e-6)
  expect_equal(radial_height(pa, 0.1), tv("radius_pa", "radial_height"), tolerance = 1e-6)
  expect_equal(ulnar_variance(pa, 0.1), tv("radius_pa", "ulnar_variance"), tolerance = 1e-6)
  expect_equal(volar_tilt(lat, 0.1), tv("radius_lateral", "volar_tilt"), tolerance = 1e-6)
})

test_that("distal radius measures do not depend on flips or side", {
  pa <- ph("landmarks_radius_pa.csv")
  mirrored <- pa
  mirrored$x <- -mirrored$x
  flipped <- pa
  flipped$y <- -flipped$y
  for (m in list(mirrored, flipped)) {
    expect_equal(radial_inclination(m, 0.1), 23, tolerance = 1e-6)
    expect_equal(ulnar_variance(m, 0.1), 1, tolerance = 1e-6)
  }
  lat <- ph("landmarks_radius_lateral.csv")
  lat$x <- -lat$x
  expect_equal(volar_tilt(lat, 0.1), -15, tolerance = 1e-6)
})

test_that("pixel spacing scales distances, and cases are vectorised", {
  pa <- ph("landmarks_radius_pa.csv")
  expect_equal(radial_height(pa, 0.2), 22, tolerance = 1e-6)
  two <- rbind(cbind(case = "a", pa), cbind(case = "b", pa))
  out <- radial_inclination(two, 0.1)
  expect_named(out, c("a", "b"))
  expect_equal(unname(out), c(23, 23), tolerance = 1e-6)
  # anisotropic pixels: stretching rows changes the angle unless declared
  st <- pa
  st$y <- st$y * 2
  expect_equal(radial_inclination(st, c(0.05, 0.1)), 23, tolerance = 1e-6)
})

test_that("calcaneal angles recover the phantom, with sign", {
  cal <- ph("landmarks_calcaneus_lateral.csv")
  expect_equal(bohler_angle(cal), tv("calcaneus_lateral", "bohler_angle"), tolerance = 1e-6)
  expect_equal(gissane_angle(cal), tv("calcaneus_lateral", "gissane_angle"), tolerance = 1e-6)
  # sink the posterior facet below the anterior process-tuberosity line
  sunk <- cal
  i <- sunk$name == "posterior_facet"
  sunk$y[i] <- sunk$y[i] + 200
  expect_lt(bohler_angle(sunk), 0)
  # coordinates with y upwards need up = c(0, 1)
  up <- cal
  up$y <- -up$y
  expect_equal(bohler_angle(up, up = c(0, 1)), 30, tolerance = 1e-6)
  expect_error(bohler_angle(cal, up = "a"), class = "fracimagR_error_input")
})

test_that("Pauwels angle and Garden alignment index recover the phantom", {
  hip <- ph("landmarks_hip_ap.csv")
  expect_equal(pauwels_angle(hip), tv("hip_ap", "pauwels_angle_horizontal"), tolerance = 1e-6)
  expect_equal(pauwels_angle(hip, "shaft_perpendicular"),
               tv("hip_ap", "pauwels_angle_shaft_perpendicular"), tolerance = 1e-6)
  expect_equal(garden_alignment_index(hip), tv("hip_ap", "garden_alignment_index"), tolerance = 1e-6)
  # a horizontal reference from landmarks
  ref <- rbind(hip, data.frame(name = c("horizontal_a", "horizontal_b"),
                               x = c(0, 100), y = c(0, 0), z = NA))
  expect_equal(pauwels_angle(ref), 63, tolerance = 1e-6)
  tilt <- rbind(hip, data.frame(name = c("horizontal_a", "horizontal_b"),
                                x = c(0, 100), y = c(0, -100 * tan(8 * pi / 180)), z = NA))
  expect_equal(pauwels_angle(tilt), 55, tolerance = 1e-6)
})

test_that("tip-apex distance corrects magnification", {
  out <- tip_apex_distance(ph("landmarks_hip_ap.csv"), ph("landmarks_hip_lateral.csv"),
                           true_diameter = 10.5)
  expect_equal(out$x_ap_mm, 12, tolerance = 1e-6)
  expect_equal(out$x_lat_mm, 10, tolerance = 1e-6)
  expect_equal(out$tad_mm, tv("hip_tad", "tip_apex_distance"), tolerance = 1e-6)
  expect_false(out$above_threshold)
  expect_true(tip_apex_distance(ph("landmarks_hip_ap.csv"),
                                ph("landmarks_hip_lateral.csv"), 10.5,
                                threshold = 20)$above_threshold)
  expect_error(tip_apex_distance(ph("landmarks_hip_ap.csv"),
                                 ph("landmarks_hip_lateral.csv"), -1),
               class = "fracimagR_error_input")
})

test_that("clear spaces recover the phantom and flag thresholds", {
  ank <- ph("landmarks_ankle_mortise.csv")
  expect_equal(medial_clear_space(ank, 0.1), tv("ankle_mortise", "medial_clear_space"), tolerance = 1e-6)
  expect_equal(tibiofibular_clear_space(ank, 0.1), tv("ankle_mortise", "tibiofibular_clear_space"),
               tolerance = 1e-6)
  x <- medial_clear_space(ank, 0.1, threshold = 2.5)
  expect_true(attr(x, "above_threshold"))
  expect_null(attr(medial_clear_space(ank, 0.1), "above_threshold"))
})

test_that("distal_radius_panel combines measures, references and flags", {
  pa <- ph("landmarks_radius_pa.csv")
  lat <- ph("landmarks_radius_lateral.csv")
  p <- distal_radius_panel(pa, lat, pixel_spacing = 0.1, reference_height = 15,
                           step_off = 2.5, dorsal_comminution = "yes", age = 67)
  expect_equal(p$measure, c("radial_inclination", "radial_height", "volar_tilt", "ulnar_variance"))
  expect_equal(p$value, c(23, 11, -15, 1), tolerance = 1e-6)
  expect_equal(p$within_reference, c(TRUE, TRUE, FALSE, TRUE))
  aaos <- attr(p, "aaos")
  expect_equal(aaos$flag, c(TRUE, TRUE, TRUE))
  expect_equal(aaos$value[1], 4, tolerance = 1e-6)
  laf <- attr(p, "lafontaine")
  expect_equal(laf$present, c(FALSE, TRUE, NA, NA, TRUE))
  expect_equal(attr(laf, "n_present"), 2)
  expect_equal(attr(laf, "n_unknown"), 2)
  q <- distal_radius_panel(pa, pixel_spacing = 0.1)
  expect_true(is.na(q$value[q$measure == "volar_tilt"]))
  expect_true(is.na(attr(q, "aaos")$flag[1]))
  expect_equal(distal_radius_normals()$measure, p$measure)
  two <- rbind(cbind(case = "a", pa), cbind(case = "b", pa))
  expect_error(distal_radius_panel(two), class = "fracimagR_error_input")
  expect_error(distal_radius_panel(pa, normal_ref = data.frame(a = 1)),
               class = "fracimagR_error_input")
  expect_error(distal_radius_panel(pa, dorsal_comminution = "maybe"),
               class = "fracimagR_error_input")
})

test_that("3D landmarks work in mm and refuse pixel spacing", {
  lm <- data.frame(name = c("shaft_proximal", "shaft_distal", "radial_styloid", "ulnar_corner"),
                   x = c(0, 0, 10, 0), y = 0, z = c(-50, -10, 10, 0))
  expect_equal(radial_height(lm), 10)
  expect_equal(radial_inclination(lm), 45)
  expect_error(radial_height(lm, 0.5), class = "fracimagR_error_input")
})
