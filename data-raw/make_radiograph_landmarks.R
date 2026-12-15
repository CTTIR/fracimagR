# Synthetic radiograph landmark sets with known measurements.
#
# Every set is built analytically in millimetres (x to the right, y up),
# then written as image pixel coordinates (x = column to the right,
# y = row downwards) at 0.1 mm per pixel. The tip-apex sets include the
# radiographic magnification, which tip_apex_distance() removes with the
# known screw diameter. The truth table holds the values the measurement
# functions must recover. Run from the package root:
#   Rscript data-raw/make_radiograph_landmarks.R

out_dir <- file.path("inst", "extdata", "phantom")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

spacing <- 0.1  # mm per pixel
deg <- pi / 180
dir2 <- function(a) c(cos(a * deg), sin(a * deg))

# mm (y up) -> pixel (y down), origin offset so all values are positive
to_px <- function(p, origin = c(0, 0), height = 800) {
  cbind(x = (p[, 1] - origin[1]) / spacing, y = (height - (p[, 2] - origin[2])) / spacing)
}

# Each set sits 10 mm inside the top-left corner of its own image.
write_set <- function(points, file) {
  m <- do.call(rbind, points)
  xy <- to_px(m, origin = c(min(m[, 1]) - 10, 0), height = max(m[, 2]) + 10)
  df <- data.frame(name = names(points), x = round(xy[, 1], 6), y = round(xy[, 2], 6))
  utils::write.csv(df, file.path(out_dir, file), row.names = FALSE)
  invisible(df)
}

truth <- list()
add <- function(set, measure, value, unit, note = "") {
  truth[[length(truth) + 1L]] <<- data.frame(set = set, measure = measure,
                                             value = value, unit = unit,
                                             note = note)
}

# Distal radius, PA ---------------------------------------------------------
# Shaft axis tilted 5 degrees from the image vertical; u points distally,
# w points to the radial side.
u <- dir2(95)
w <- dir2(5)
incl <- 23
height <- 11
width <- height / tan(incl * deg)
variance <- 1
C <- c(40, 40)
pa <- list(
  shaft_proximal = C - 60 * u + 12 * w,
  shaft_distal = C - 20 * u + 12 * w,
  radial_styloid = C + height * u + width * w,
  ulnar_corner = C,
  ulnar_head = C + variance * u - 4 * w
)
write_set(pa, "landmarks_radius_pa.csv")
add("radius_pa", "radial_inclination", incl, "deg")
add("radius_pa", "radial_height", height, "mm")
add("radius_pa", "ulnar_variance", variance, "mm", "ulna plus")

# Distal radius, lateral ----------------------------------------------------
# Dorsal tilt of 15 degrees (negative volar tilt): the volar rim lies
# distal to the dorsal rim.
u <- dir2(88)
p <- dir2(-2)       # from volar to dorsal
tilt <- -15
ap_width <- 20
V <- c(40, 40)
lat <- list(
  shaft_proximal = V - 70 * u + 10 * p,
  shaft_distal = V - 25 * u + 10 * p,
  dorsal_rim = V + ap_width * tan(tilt * deg) * u + ap_width * p,
  volar_rim = V
)
write_set(lat, "landmarks_radius_lateral.csv")
add("radius_lateral", "volar_tilt", tilt, "deg", "dorsal tilt")

# Calcaneus, lateral --------------------------------------------------------
# Boehler 30 degrees: anterior line 12 degrees, posterior line 18 degrees
# below the horizontal through the posterior facet. Gissane 120 degrees
# between struts at 150 and 30 degrees from the apex.
F <- c(60, 40)
G <- F + c(8, -10)
cal <- list(
  anterior_process = F + 35 * dir2(-12),
  posterior_facet = F,
  tuberosity = F + 45 * dir2(198),
  gissane_posterior = G + 15 * dir2(150),
  gissane_apex = G,
  gissane_anterior = G + 15 * dir2(30)
)
write_set(cal, "landmarks_calcaneus_lateral.csv")
add("calcaneus_lateral", "bohler_angle", 30, "deg")
add("calcaneus_lateral", "gissane_angle", 120, "deg",
    "angle at the apex between the two cortical struts")

# Proximal femur, AP --------------------------------------------------------
# Shaft axis 8 degrees from the image vertical. Fracture line at
# 8 + 55 = 63 degrees to the image horizontal, i.e. 55 degrees to the
# perpendicular of the shaft axis. Garden alignment index 160 degrees.
s <- dir2(98)              # distal -> proximal along the shaft
neck <- dir2(-40)          # from the head centre along the neck, laterally
Hc <- c(30, 80)            # centre of the femoral head (radius 22 mm)
N <- Hc + 30 * neck        # point on the neck where the fracture crosses
fr <- dir2(63)
cortex_dir <- -s           # proximal -> distal
trab <- dir2(98 + 180 - 160)  # neck -> head: 160 degrees from cortex_dir
hip <- list(
  shaft_proximal = c(78, 40),
  shaft_distal = c(78, 40) - 90 * s,
  fracture_superior = N + 12 * fr,
  fracture_inferior = N - 12 * fr,
  trabecular_head = Hc + 25 * dir2(-62) + 25 * trab,
  trabecular_neck = Hc + 25 * dir2(-62),
  cortex_proximal = c(63, 32),
  cortex_distal = c(63, 32) + 70 * cortex_dir
)
add("hip_ap", "pauwels_angle_horizontal", 63, "deg")
add("hip_ap", "pauwels_angle_shaft_perpendicular", 55, "deg")
add("hip_ap", "garden_alignment_index", 160, "deg")

# Tip-apex distance -----------------------------------------------------
# True screw diameter 10.5 mm. AP view magnified 1.10 with a true
# tip-apex distance of 12 mm; lateral magnified 1.15 with 10 mm.
# The screw is added to the AP hip set; the lateral view is a separate set.
tad_view <- function(mag, x_true, axis_angle, origin) {
  a <- dir2(axis_angle)
  n <- dir2(axis_angle + 90)
  apex <- origin
  tip <- apex - mag * x_true * a
  mid <- tip - 25 * a
  list(screw_tip = tip, apex = apex,
       screw_edge_a = mid + mag * 10.5 / 2 * n,
       screw_edge_b = mid - mag * 10.5 / 2 * n)
}
hip_tad <- tad_view(1.10, 12, 140, Hc + 22 * dir2(140))
hip <- c(hip, hip_tad)
write_set(hip, "landmarks_hip_ap.csv")
lat_tad <- tad_view(1.15, 10, 10, c(60, 60))
write_set(lat_tad, "landmarks_hip_lateral.csv")
add("hip_tad", "tip_apex_distance", 22, "mm",
    "true screw diameter 10.5 mm; AP 12 mm, lateral 10 mm")

# Ankle mortise -------------------------------------------------------------
# Plafond inclined 3 degrees; medial clear space 3 mm and tibiofibular
# clear space 4 mm measured parallel to the plafond, with small vertical
# offsets between the paired points that must not count.
d <- dir2(3)
nrm <- dir2(93)
P <- c(30, 50)
ank <- list(
  plafond_medial = P,
  plafond_lateral = P + 30 * d,
  medial_malleolus = P - 2 * d - 8 * nrm,
  talus_medial = P + 1 * d - 7.5 * nrm,
  tibia_incisura = P + 33 * d + 10 * nrm,
  fibula_medial = P + 37 * d + 10.6 * nrm
)
write_set(ank, "landmarks_ankle_mortise.csv")
add("ankle_mortise", "medial_clear_space", 3, "mm")
add("ankle_mortise", "tibiofibular_clear_space", 4, "mm")

truth <- do.call(rbind, truth)
truth$pixel_spacing_mm <- ifelse(truth$set == "hip_tad", NA, spacing)
utils::write.csv(truth, file.path(out_dir, "truth_radiograph.csv"),
                 row.names = FALSE)
