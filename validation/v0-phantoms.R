# V0: every CT and radiograph measurement of fracimagR against the values
# the synthetic phantoms were built with (data-raw/make_fracture_phantom.R
# and data-raw/make_radiograph_landmarks.R). No external data are needed.
#
#   Rscript validation/v0-phantoms.R
#
# FRX_VALIDATION_OUTPUT selects the output directory (default
# validation/results).
if (requireNamespace("devtools", quietly = TRUE) && file.exists("DESCRIPTION")) {
  devtools::load_all(".", quiet = TRUE)
} else {
  library(fracimagR)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

ts <- frx_example_truth("spine")
tm <- frx_example_truth("measures")
tr <- frx_example_truth("radiograph")
tv <- function(ph, m) tm$value[tm$phantom == ph & tm$measure == m]
rv <- function(s, m) tr$value[tr$set == s & tr$measure == m]
rows <- list()
add <- function(phantom, measure, truth, measured, unit) {
  rows[[length(rows) + 1L]] <<- data.frame(phantom = phantom, measure = measure,
                                           truth = truth, measured = measured,
                                           error = measured - truth, unit = unit)
}

# Spine
for (ph in c("spine_wedge", "spine_biconcave", "spine_crush", "spine_burst")) {
  m <- frx_example(ph, "mask")
  h <- vertebral_heights(m)
  for (lv in c("L1", "L2", "L3")) {
    t <- ts[ts$phantom == ph & ts$level == lv, ]
    x <- h[h$name == lv, ]
    add(ph, paste(lv, "Ha"), t$ha_mm, x$ha_mm, "mm")
    add(ph, paste(lv, "Hm"), t$hm_mm, x$hm_mm, "mm")
    add(ph, paste(lv, "Hp"), t$hp_mm, x$hp_mm, "mm")
  }
  cc <- canal_compromise(m, 21)
  add(ph, "canal compromise L2", tv(ph, "canal_compromise_pct"),
      cc$compromise_pct[cc$role == "injured"], "%")
}
add("spine_wedge", "L2 wedge angle", ts$wedge_angle_deg[ts$phantom == "spine_wedge" & ts$level == "L2"],
    kyphosis_angle(frx_example("spine_wedge", "mask"), 21)$angle_deg, "degree")
add("spine_wedge", "L1 trabecular HU", 140,
    l1_trabecular_hu(frx_example("spine_wedge"), frx_example("spine_wedge", "mask"))$mean_hu, "HU")

# Pelvis
pm <- frx_example("pelvis_apc", "mask")
fr <- label_fragments(frx_example("pelvis_apc"), opening_mm = 0)
add("pelvis_apc", "fragment count", tv("pelvis_apc", "fragment_count"),
    nrow(attr(fr, "fragments")), "count")
ia <- instance_agreement(pm, fr)
add("pelvis_apc", "fragment mean best Dice", 1, ia$mean_best_dice, "fraction")
d <- fragment_displacement(pm, moving = 21, reference = c(11, 12), midline = 1)
add("pelvis_apc", "right hip rotation", tv("pelvis_apc", "right_hip_rotation"), d$rotation_deg, "degree")
add("pelvis_apc", "right hip centroid shift", tv("pelvis_apc", "right_hip_centroid_shift"),
    d$translation_mm, "mm")

# Femoral neck
fn <- frx_example("femoral_neck", "mask")
fp <- fracture_plane(fn, 1, 2, shaft_axis = c(0, 0, 1))
add("femoral_neck", "Pauwels angle (CT plane)", tv("femoral_neck", "pauwels_angle"),
    fp$coronal_angle_deg, "degree")
add("femoral_neck", "fracture gap", tv("femoral_neck", "fracture_gap"),
    fracture_gap(fn, 1, 2)$gap_median_mm, "mm")

# Articular surface
am <- frx_example("articular", "mask")
add("articular", "gap 1-2", tv("articular", "gap_1_2"),
    fracture_gap(am, 1, 2, surface = "articular", up = c(0, 0, 1))$gap_median_mm, "mm")
add("articular", "step-off 1-3", tv("articular", "step_off_1_3"),
    abs(step_off(am, 1, 3, up = c(0, 0, 1))$step_mm), "mm")
add("articular", "3D gap area", tv("articular", "gap_area"),
    gap_area_3d(am, up = c(0, 0, 1))$gap_area_mm2, "mm2")

# Healing
sc <- frx_example("shaft_callus")
cv <- callus_volume(sc)
add("shaft_callus", "callus volume", tv("shaft_callus", "callus_volume"), cv$volume_ml, "mL")
add("shaft_callus", "callus HU", tv("shaft_callus", "callus_hu"), cv$mean_hu, "HU")
add("shaft_callus", "fracture level", tv("shaft_callus", "fracture_level"), cv$fracture_z, "mm")
b <- cortical_bridging(sc)
add("shaft_callus", "bridged quadrants", tv("shaft_callus", "bridged_quadrants"),
    attr(b, "n_bridged"), "count")

# Radiographs
lm <- function(n) read_landmarks(frx_example(n))
pa <- lm("radius_pa"); lat <- lm("radius_lateral"); cal <- lm("calcaneus_lateral")
hip <- lm("hip_ap"); ank <- lm("ankle_mortise")
add("radius_pa", "radial inclination", rv("radius_pa", "radial_inclination"),
    radial_inclination(pa, pixel_spacing = 0.1), "degree")
add("radius_pa", "radial height", rv("radius_pa", "radial_height"),
    radial_height(pa, pixel_spacing = 0.1), "mm")
add("radius_pa", "ulnar variance", rv("radius_pa", "ulnar_variance"),
    ulnar_variance(pa, pixel_spacing = 0.1), "mm")
add("radius_lateral", "volar tilt", rv("radius_lateral", "volar_tilt"),
    volar_tilt(lat, pixel_spacing = 0.1), "degree")
add("calcaneus_lateral", "Boehler angle", rv("calcaneus_lateral", "bohler_angle"),
    bohler_angle(cal, pixel_spacing = 0.1), "degree")
add("calcaneus_lateral", "Gissane angle", rv("calcaneus_lateral", "gissane_angle"),
    gissane_angle(cal, pixel_spacing = 0.1), "degree")
add("hip_ap", "Pauwels angle (radiograph)", rv("hip_ap", "pauwels_angle_horizontal"),
    pauwels_angle(hip), "degree")
add("hip_ap", "Garden alignment index", rv("hip_ap", "garden_alignment_index"),
    garden_alignment_index(hip), "degree")
tad <- tip_apex_distance(lm("hip_ap"), lm("hip_lateral"), true_diameter = 10.5)
add("hip_tad", "tip-apex distance", rv("hip_tad", "tip_apex_distance"),
    if (is.data.frame(tad)) tad$tad_mm else as.numeric(tad), "mm")
add("ankle_mortise", "medial clear space", rv("ankle_mortise", "medial_clear_space"),
    medial_clear_space(ank, pixel_spacing = 0.1), "mm")
add("ankle_mortise", "tibiofibular clear space", rv("ankle_mortise", "tibiofibular_clear_space"),
    tibiofibular_clear_space(ank, pixel_spacing = 0.1), "mm")

res <- do.call(rbind, rows)
res$measured <- signif(res$measured, 5)
res$error <- signif(res$error, 3)
utils::write.csv(res, file.path(out_dir, "v0-phantoms.csv"), row.names = FALSE)
print(res, row.names = FALSE)
cat("\nLargest absolute error by unit:\n")
print(tapply(abs(res$error), res$unit, max))
