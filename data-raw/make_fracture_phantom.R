# Build the synthetic fracture CT phantoms in inst/extdata/phantom/.
#
# The phantoms are drawn from simple geometric shapes (boxes, superellipses,
# tubes along polylines, spheres): no patient data and no third-party image
# is used, so they are covered by the package's MIT licence. Every grid is
# stored in RAS order (world x > 0 is the patient's right, y > 0 anterior,
# z > 0 superior); voxel centres lie at half-millimetre positions so that
# boundaries at whole millimetres are sampled without rounding ambiguity.
#
# Phantoms (CT in HU as int16 plus a label map):
#   spine_wedge, spine_biconcave, spine_crush, spine_burst
#       L1-L3 (VerSe labels 20-22) on a 1 mm grid; L2 is fractured.
#   pelvis_apc
#       pelvic ring (PENGWIN 2024 labels) on a 2 mm grid: right hemipelvis
#       rotated externally (open book) about a posterior hinge, left pubic
#       fragment after fractures of both left rami.
#   femoral_neck
#       proximal femur on a 1 mm grid with a neck fracture at a Pauwels
#       angle of 55 degrees, the head fragment sheared and distracted.
#   articular
#       articular block (tibial plateau analogue) on a 1 mm grid with a split
#       fragment (gap 2 mm) and a depressed fragment (step-off 3 mm).
#   shaft_callus
#       long-bone shaft on a 1 mm grid with a transverse fracture (gap 3 mm)
#       and periosteal callus bridging three of four quadrants.
#
# Truth tables: truth_spine.csv, truth_fragments.csv, truth_measures.csv.
#
# Run from the package root:
#   Rscript data-raw/make_fracture_phantom.R

devtools::load_all(quiet = TRUE)

out_dir <- file.path("inst", "extdata", "phantom")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# A grid with voxel centres at lo + (i - 0.5) * vox along each axis.
make_grid <- function(lo, hi, vox) {
  d <- as.integer(round((hi - lo) / vox))
  aff <- diag(c(vox, 1))
  aff[1:3, 4] <- lo + vox / 2
  ii <- array(rep(seq_len(d[1]), times = d[2] * d[3]), d)
  jj <- array(rep(rep(seq_len(d[2]), each = d[1]), times = d[3]), d)
  kk <- array(rep(seq_len(d[3]), each = d[1] * d[2]), d)
  list(d = d, vox = vox, aff = aff,
       x = aff[1, 4] + (ii - 1) * vox[1],
       y = aff[2, 4] + (jj - 1) * vox[2],
       z = aff[3, 4] + (kk - 1) * vox[3])
}

write_int <- function(a, g, file) {
  img <- RNifti::asNifti(array(as.integer(round(a)), g$d))
  # pixdim first: setting it later rescales the xform matrices
  RNifti::pixdim(img) <- g$vox
  RNifti::sform(img) <- structure(g$aff, code = 1L)
  RNifti::qform(img) <- structure(g$aff, code = 1L)
  RNifti::pixunits(img) <- "mm"
  RNifti::writeNifti(img, file, datatype = "int16")
}

# CT values: a one-voxel cortical shell (6-neighbour boundary) of `cortex`
# HU around an interior of `interior` HU.
paint_bone <- function(hu, sel, cortex, interior) {
  shell <- fracimagR:::morph_boundary(sel)
  hu[sel] <- interior
  hu[shell] <- cortex
  hu
}

# Distance of points to a polyline (matrix with 3 columns).
dist_polyline <- function(g, pts) {
  out <- array(Inf, g$d)
  for (s in seq_len(nrow(pts) - 1L)) {
    a <- pts[s, ]
    b <- pts[s + 1L, ]
    ab <- b - a
    t <- ((g$x - a[1]) * ab[1] + (g$y - a[2]) * ab[2] + (g$z - a[3]) * ab[3]) / sum(ab^2)
    t <- pmin(1, pmax(0, t))
    dd <- sqrt((g$x - a[1] - t * ab[1])^2 + (g$y - a[2] - t * ab[2])^2 +
                 (g$z - a[3] - t * ab[3])^2)
    out <- pmin(out, dd)
  }
  out
}

truth_spine <- list()
truth_frag <- list()
truth_meas <- list()
add_measure <- function(phantom, measure, value, unit, note = NA_character_) {
  truth_meas[[length(truth_meas) + 1L]] <<- tibble::tibble(
    phantom = phantom, measure = measure, value = value, unit = unit,
    note = note)
}
add_fragments <- function(phantom, mask, g, names) {
  labs <- sort(unique(as.vector(mask[mask > 0])))
  truth_frag[[length(truth_frag) + 1L]] <<- tibble::tibble(
    phantom = phantom, label = as.integer(labs), name = names[as.character(labs)],
    n_voxels = vapply(labs, function(l) sum(mask == l), numeric(1)),
    volume_ml = vapply(labs, function(l) sum(mask == l), numeric(1)) * prod(g$vox) / 1000)
}

# 1. Lumbar spine L1-L3 ------------------------------------------------------
#
# Vertebral body: superellipse (power 4) footprint 44 mm wide (x) and 32 mm
# deep (y from 0 at the posterior wall to 32 anteriorly), 26 mm high, with a
# one-voxel cortex of 900 HU around trabecular bone of 140 HU (osteoporotic
# range). Discs 8 mm (80 HU). Posterior elements (pedicles, laminae,
# spinous and transverse processes) span the middle 18 mm of each level and
# enclose the spinal canal: an ellipse 22 mm wide and 16 mm deep directly
# behind the body. L3 occupies z 0-26, L2 34-60, L1 68-94.

spine_variant <- function(variant) {
  g <- make_grid(c(-35, -48, -6), c(35, 36, 100), c(1, 1, 1))
  x <- g$x
  y <- g$y
  z <- g$z
  foot <- (abs(x) / 22)^4 + (abs(y - 16) / 16)^4 <= 1
  canal <- (x / 11)^2 + ((y + 8) / 8)^2 <= 1
  # pedicles and laminae as one block around the canal
  arch_xy <- ((abs(x) <= 17 & y >= -23 & y < 0) |
                (abs(x) <= 3 & y >= -45 & y < -23) |
                (abs(x) >= 17 & abs(x) <= 34 & y >= -10 & y < -4)) & !canal
  levels <- tibble::tibble(level = c("L3", "L2", "L1"), label = c(22L, 21L, 20L),
                           z0 = c(0, 34, 68), z1 = c(26, 60, 94))
  mask <- array(0L, g$d)
  hu <- array(40, g$d)
  r_c <- sqrt(x^2 + (y - 16)^2)
  ha <- hm <- hp <- rep(26, 3)
  for (i in seq_len(nrow(levels))) {
    z0 <- levels$z0[i]
    z1 <- levels$z1[i]
    top <- z1
    bot <- z0
    if (levels$level[i] == "L2") {
      if (variant == "wedge") {
        # superior endplate planar, 10 mm lower anteriorly than posteriorly
        top <- z1 - 10 * y / 32
        ha[i] <- 26 - 10 * 28.8 / 32
        hm[i] <- 26 - 10 * 16 / 32
        hp[i] <- 26 - 10 * 3.2 / 32
      } else if (variant == "biconcave") {
        # both endplates depressed by 3 mm centrally (flat within 7 mm of
        # the body centre, tapering to 0 at 12 mm)
        dip <- 3 * pmin(1, pmax(0, (12 - r_c) / 5))
        top <- z1 - dip
        bot <- z0 + dip
        hm[i] <- 20
      } else if (variant == "crush") {
        top <- 54
        bot <- 40
        ha[i] <- hm[i] <- hp[i] <- 14
      } else if (variant == "burst") {
        top <- 57
        bot <- 37
        ha[i] <- hm[i] <- hp[i] <- 20
      }
    }
    body <- foot & z >= bot & z < top
    mid <- (z0 + z1) / 2
    arch <- arch_xy & abs(z - mid) < 9
    sel <- body | arch
    mask[sel] <- levels$label[i]
    hu <- paint_bone(hu, body, 900, 140)
    hu <- paint_bone(hu, arch & !body, 900, 300)
    disc <- foot & z >= z1 & z < z1 + 8 & i < nrow(levels)
    hu[disc & !sel] <- 80
  }
  frag <- array(FALSE, g$d)
  if (variant == "burst") {
    # retropulsed posterosuperior wall fragment: 12 mm wide, 6 mm into the
    # canal, 8 mm high, part of L2
    frag <- abs(x) <= 6 & y >= -6 & y < 0 & z >= 47 & z < 55 & canal
    mask[frag] <- 21L
    hu <- paint_bone(hu, frag, 900, 300)
  }
  hu[canal & mask == 0] <- 20
  # canal area per level from the voxel grid (slices where the arch closes
  # the canal); the burst fragment occupies part of it at L2
  canal_area <- vapply(seq_len(nrow(levels)), function(i) {
    mid <- (levels$z0[i] + levels$z1[i]) / 2
    ks <- which(abs(g$z[1, 1, ] - mid) < 9)
    a <- vapply(ks, function(k) sum(canal[, , k] & mask[, , k] == 0), numeric(1))
    if (levels$level[i] == "L2") min(a) else stats::median(a)
  }, numeric(1))
  wedge <- if (variant == "wedge") atan(10 / 32) * 180 / pi else 0
  truth_spine[[length(truth_spine) + 1L]] <<- tibble::tibble(
    phantom = paste0("spine_", variant), level = levels$level,
    label = levels$label, ha_mm = ha, hm_mm = hm, hp_mm = hp,
    canal_area_mm2 = canal_area,
    trabecular_hu = 140,
    wedge_angle_deg = ifelse(levels$level == "L2", wedge, 0))
  canal_ref <- mean(canal_area[c(1, 3)])
  add_measure(paste0("spine_", variant), "canal_compromise_pct",
              100 * (1 - canal_area[2] / canal_ref), "%",
              "L2 minimum canal area vs mean of L1 and L3 (voxel counts)")
  list(g = g, hu = hu, mask = mask)
}

for (v in c("wedge", "biconcave", "crush", "burst")) {
  ph <- spine_variant(v)
  write_int(ph$hu, ph$g, file.path(out_dir, paste0("spine_", v, ".nii.gz")))
  write_int(ph$mask, ph$g, file.path(out_dir, paste0("spine_", v, "_mask.nii.gz")))
}

# 2. Pelvic ring --------------------------------------------------------------
#
# Sacrum: a box tapering inferiorly. Each hemipelvis: an iliac plate and the
# pelvic ring as tubes (radius 9 mm) along polylines through the sacroiliac
# joint, acetabulum, pubic body (ending 3 mm from the midline) and the
# ischial ramus. Normal sacroiliac gap 4 mm between the shapes (one empty 2 mm voxel), symphysis gap 6 mm. The right
# hemipelvis (label 21) is rotated externally by 12 degrees about a vertical
# axis through the posterior sacroiliac hinge; the left pubic body with its
# rami (label 12) is separated from the left hemipelvis (label 11) by two
# fracture gaps of 4 mm but not displaced.

g <- make_grid(c(-150, -110, -50), c(150, 90, 130), c(2, 2, 2))
x <- g$x
y <- g$y
z <- g$z
hemi <- function(side, xx, yy, zz) {
  s <- side
  gg <- list(d = g$d, x = xx, y = yy, z = zz)
  ring <- dist_polyline(gg, rbind(c(s * 50, -66, 40), c(s * 95, -12, 22),
                                  c(s * 40, 30, 12), c(s * 3, 44, 10))) <= 9
  ischial <- dist_polyline(gg, rbind(c(s * 95, -12, 22), c(s * 78, -22, -28),
                                     c(s * 22, 30, -18), c(s * 3, 42, 6))) <= 9
  # iliac plate: within 5 mm of a plane patch from the SI joint to the crest
  u <- c(s * 70, 45, 0) / sqrt(70^2 + 45^2)       # lateral-anterior in-plane
  n <- c(45, -s * 70, 0) / sqrt(70^2 + 45^2)      # plate normal
  px <- xx - s * 50
  py <- yy + 66
  pz <- zz - 40
  along <- px * u[1] + py * u[2]
  off <- px * n[1] + py * n[2]
  plate <- abs(off) <= 5 & along >= 0 & along <= 85 & pz >= 0 & pz <= 75
  # medial of the sacroiliac joint only the anterior ring (pubic bodies)
  (ring | ischial | plate) & s * xx >= 3 & (s * xx >= 49 | yy > -40)
}
sacrum <- abs(x) <= 45 - pmax(0, (60 - z)) * 0.25 & y >= -95 & y <= -40 &
  z >= 0 & z <= 110
left <- hemi(-1, x, y, z)
# right side, rotated: sample the intact shape at the inverse-transformed
# position of every voxel
theta <- -12 * pi / 180                    # external rotation of the right side
hinge <- c(49, -88, 50)
rot <- matrix(c(cos(theta), sin(theta), 0, -sin(theta), cos(theta), 0, 0, 0, 1), 3)
inv <- t(rot)
dx <- x - hinge[1]
dy <- y - hinge[2]
xr <- hinge[1] + inv[1, 1] * dx + inv[1, 2] * dy
yr <- hinge[2] + inv[2, 1] * dx + inv[2, 2] * dy
right <- hemi(1, xr, yr, z)
# left pubic fragment: the part of the left ring medial to two cuts
cut <- abs(x + 40) <= 2 & y > 0             # 4 mm slab through both rami
pubic <- left & x > -40 & y > -5 & !cut
left_main <- left & !pubic & !cut
mask <- array(0L, g$d)
mask[sacrum] <- 1L
mask[left_main] <- 11L
mask[pubic] <- 12L
mask[right & !sacrum] <- 21L
body <- (x / 148)^2 + ((y + 10) / 98)^2 <= 1
hu <- array(-1000, g$d)
hu[body] <- 40
for (l in c(1L, 11L, 12L, 21L)) hu <- paint_bone(hu, mask == l, 1000, 250)
write_int(hu, g, file.path(out_dir, "pelvis_apc.nii.gz"))
write_int(mask, g, file.path(out_dir, "pelvis_apc_mask.nii.gz"))
add_fragments("pelvis_apc", mask, g,
              c("1" = "sacrum", "11" = "left hip", "12" = "left pubic fragment",
                "21" = "right hip"))
# truth: rigid transform of the right hemipelvis (intact -> displaced)
c_int <- colMeans(cbind(x[hemi(1, x, y, z)], y[hemi(1, x, y, z)], z[hemi(1, x, y, z)]))
c_dis <- hinge + rot %*% (c_int - hinge)
add_measure("pelvis_apc", "right_hip_rotation", 12, "degree",
            "external rotation about a vertical axis through the posterior hinge")
add_measure("pelvis_apc", "right_hip_centroid_shift", sqrt(sum((c_dis - c_int)^2)), "mm",
            "centroid of the intact right hemipelvis moved by the transform")
pub_end <- c(3, 44, 10)
pub_end_dis <- hinge + rot %*% (pub_end - hinge)
add_measure("pelvis_apc", "symphysis_diastasis", sqrt(sum((pub_end_dis - c(-3, 44, 10))^2)),
            "mm", "distance between the medial ends of the pubic tube axes (6 mm normal)")
add_measure("pelvis_apc", "fragment_count", 4, "count",
            "sacrum, left hip, left pubic fragment, right hip")

# 3. Femoral neck ---------------------------------------------------------------
#
# Left proximal femur (head towards +x, the patient's right = medial): head sphere (radius 22 mm), neck cylinder (radius
# 14 mm) at a neck-shaft angle of 130 degrees, shaft cylinder (radius 15
# mm). Fracture plane through the mid-neck containing the AP axis, its
# coronal trace at 55 degrees to the horizontal (Pauwels type III). The head
# fragment (label 1) is moved 3 mm away from the plane and 4 mm along the
# fracture line (shear, distal-medial), without rotation.

g <- make_grid(c(-20, -30, -100), c(100, 30, 40), c(1, 1, 1))
x <- g$x
y <- g$y
z <- g$z
head_c <- c(70, 0, 15)
alpha <- (130 - 90) * pi / 180                 # neck axis above horizontal
neck_dir <- c(cos(alpha), 0, sin(alpha))
neck_base <- head_c - 55 * neck_dir
femur <- function(xx, yy, zz) {
  gg <- list(d = g$d, x = xx, y = yy, z = zz)
  head <- (xx - head_c[1])^2 + (yy - head_c[2])^2 + (zz - head_c[3])^2 <= 22^2
  neck <- dist_polyline(gg, rbind(neck_base, head_c)) <= 14
  shaft <- dist_polyline(gg, rbind(c(neck_base[1], 0, neck_base[3] + 10),
                                   c(neck_base[1], 0, -100))) <= 15
  head | neck | shaft
}
pauwels <- 55 * pi / 180
f_pt <- head_c - 30 * neck_dir                 # point on the fracture plane
# coronal trace descending towards the head (superolateral to inferomedial)
line_dir <- c(cos(pauwels), 0, -sin(pauwels))
f_n <- c(sin(pauwels), 0, cos(pauwels))        # plane normal
side <- function(xx, yy, zz) (xx - f_pt[1]) * f_n[1] + (zz - f_pt[3]) * f_n[3]
# the head side is where the head centre lies
head_sign <- sign(side(head_c[1], head_c[2], head_c[3]))
shift <- 3 * head_sign * f_n - 4 * line_dir
fem <- femur(x, y, z)
distal <- fem & head_sign * side(x, y, z) < 0
xs <- x - shift[1]
zs <- z - shift[3]
prox <- femur(xs, y, zs) & head_sign * side(xs, y, zs) >= 0
mask <- array(0L, g$d)
mask[distal] <- 2L
mask[prox & !distal] <- 1L
hu <- array(40, g$d)
hu <- paint_bone(hu, mask == 2L, 1000, 300)
hu <- paint_bone(hu, mask == 1L, 1000, 300)
write_int(hu, g, file.path(out_dir, "femoral_neck.nii.gz"))
write_int(mask, g, file.path(out_dir, "femoral_neck_mask.nii.gz"))
add_fragments("femoral_neck", mask, g, c("1" = "head-neck fragment", "2" = "shaft fragment"))
add_measure("femoral_neck", "pauwels_angle", 55, "degree",
            "coronal trace of the fracture plane vs the horizontal (shaft vertical)")
add_measure("femoral_neck", "fracture_gap", 3, "mm", "distraction perpendicular to the plane")
add_measure("femoral_neck", "shear_displacement", 4, "mm", "displacement along the fracture line")
add_measure("femoral_neck", "head_translation", 5, "mm", "length of the displacement vector")

# 4. Articular surface ------------------------------------------------------------
#
# Block 60 x 40 mm, 30 mm high, articular surface at z = 30. Fragment 2
# (x >= 12) is split off by a 2 mm gap (x 10-12) along the whole depth;
# fragment 3 (x -10 to 4, y -8 to 8) is depressed by 3 mm. Fragment 1 is
# the rest.

g <- make_grid(c(-35, -25, -5), c(35, 25, 40), c(1, 1, 1))
x <- g$x
y <- g$y
z <- g$z
block <- abs(x) <= 30 & abs(y) <= 20 & z >= 0 & z < 30
f2 <- block & x >= 12
f3 <- x >= -10 & x < 4 & abs(y) <= 8 & z >= 0 & z < 27
f1 <- block & x < 10 & !(x >= -10 & x < 4 & abs(y) <= 8)
mask <- array(0L, g$d)
mask[f1] <- 1L
mask[f2] <- 2L
mask[f3] <- 3L
hu <- array(40, g$d)
for (l in 1:3) hu <- paint_bone(hu, mask == l, 1000, 250)
write_int(hu, g, file.path(out_dir, "articular.nii.gz"))
write_int(mask, g, file.path(out_dir, "articular_mask.nii.gz"))
add_fragments("articular", mask, g, c("1" = "main fragment", "2" = "split fragment",
                                      "3" = "depressed fragment"))
add_measure("articular", "gap_1_2", 2, "mm", "gap between fragments 1 and 2")
add_measure("articular", "step_off_1_3", 3, "mm", "depression of fragment 3 below fragment 1")
add_measure("articular", "gap_area", 2 * 40, "mm2",
            "articular gap 2 mm wide over 40 mm (planar projection)")

# 5. Long-bone shaft with callus ------------------------------------------------
#
# Shaft along z: cortex tube (outer radius 12, inner 8 mm, 1200 HU), marrow
# 0 HU, transverse fracture gap from z 58.5 to 61.5 (3 mm). Periosteal
# callus (450 HU) from radius 12 to 17 mm over z 45-75, present in the
# anterior, right and left quadrants but not posteriorly. Labels: 1
# proximal fragment, 2 distal fragment, 4 callus.

g <- make_grid(c(-25, -25, 0), c(25, 25, 120), c(1, 1, 1))
x <- g$x
y <- g$y
z <- g$z
r <- sqrt(x^2 + y^2)
ang <- (atan2(x, y) * 180 / pi) %% 360         # 0 anterior, 90 right, 180 posterior
tube <- r >= 8 & r <= 12 & z >= 5 & z < 115
gap <- z >= 58.5 & z < 61.5
callus <- r > 12 & r <= 17 & z >= 45 & z < 75 & !(ang >= 135 & ang <= 225)
mask <- array(0L, g$d)
mask[tube & !gap & z >= 60] <- 1L
mask[tube & !gap & z < 60] <- 2L
mask[callus] <- 4L
hu <- array(40, g$d)
hu[r < 8 & z >= 5 & z < 115] <- 0
hu[mask %in% 1:2] <- 1200
hu[mask == 4L] <- 450
write_int(hu, g, file.path(out_dir, "shaft_callus.nii.gz"))
write_int(mask, g, file.path(out_dir, "shaft_callus_mask.nii.gz"))
add_fragments("shaft_callus", mask, g, c("1" = "proximal fragment", "2" = "distal fragment",
                                         "4" = "callus"))
add_measure("shaft_callus", "callus_volume", sum(callus) / 1000, "mL",
            "callus voxels; analytic value pi * (17^2 - 12^2) * 30 * 3/4 mm^3")
add_measure("shaft_callus", "callus_hu", 450, "HU", "mean HU of the callus")
add_measure("shaft_callus", "bridged_quadrants", 3, "count", "of 4; posterior quadrant open")
add_measure("shaft_callus", "bridged_fraction", 0.75, "fraction", "4 sectors")
add_measure("shaft_callus", "fracture_level", 60, "mm", "world z of the fracture plane")

# Truth tables --------------------------------------------------------------------

readr::write_csv(dplyr::bind_rows(truth_spine), file.path(out_dir, "truth_spine.csv"))
readr::write_csv(dplyr::bind_rows(truth_frag), file.path(out_dir, "truth_fragments.csv"))
readr::write_csv(dplyr::bind_rows(truth_meas), file.path(out_dir, "truth_measures.csv"))
