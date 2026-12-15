#' Distal Radius Measurements from Landmarks
#'
#' The standard radiographic parameters of the distal radius, measured
#' from landmark coordinates (see [landmarks_template()] for the names):
#'
#' - `radial_inclination()` (posteroanterior view): the angle between the
#'   line from the tip of the radial styloid to the ulnar corner of the
#'   lunate fossa and a perpendicular to the long axis of the radial shaft.
#' - `radial_height()` (posteroanterior view): the distance between two
#'   perpendiculars to the shaft axis, one through the tip of the radial
#'   styloid and one through the ulnar corner of the lunate fossa
#'   (sometimes called radial length).
#' - `ulnar_variance()` (posteroanterior view): the distance along the
#'   shaft axis between the ulnar corner of the radius and the articular
#'   surface of the ulnar head; positive when the ulna reaches further
#'   distally (ulna plus), negative when it is shorter (ulna minus). It
#'   depends on forearm rotation; measure on a view in neutral rotation.
#' - `volar_tilt()` (lateral view): the angle between the line joining
#'   the distal ends of the dorsal and volar rims and a perpendicular to
#'   the shaft axis. Positive values are volar (palmar) tilt, the normal
#'   direction, where the dorsal rim lies distal to the volar rim;
#'   negative values are dorsal tilt (dorsal angulation).
#'
#' All measures are taken in the frame of the radial shaft axis (from
#' `shaft_proximal` to `shaft_distal`), so they do not depend on whether
#' the image shows a left or right wrist, on image flips or on how the
#' forearm lies in the image. Image coordinates (`x` to the right, `y`
#' downwards, in pixels) are converted to mm with `pixel_spacing`.
#'
#' Several cases can be measured at once: give a column `case` in
#' `landmarks`; the result is then named by case.
#'
#' @param landmarks Data frame with columns `name`, `x`, `y` (and
#'   optionally `case`), e.g. from [read_landmarks()].
#' @param pixel_spacing Numeric, mm per pixel: one value, or two as
#'   (row, column) spacing in the order of DICOM PixelSpacing. Default 1
#'   (coordinates already in mm).
#' @return Numeric vector, degrees (`radial_inclination()`,
#'   `volar_tilt()`) or mm (`radial_height()`, `ulnar_variance()`), one
#'   value per case.
#' @references Mann FA, Wilson AJ, Gilula LA (1992). Radiographic
#'   evaluation of the wrist: what does the hand surgeon want to know?
#'   *Radiology* 184(1):15-24. \doi{10.1148/radiology.184.1.1609073}
#'
#'   Medoff RJ (2005). Essential radiographic evaluation for distal radius
#'   fractures. *Hand Clinics* 21(3):279-288.
#'   \doi{10.1016/j.hcl.2005.02.008}
#' @seealso [distal_radius_panel()] for all parameters with reference
#'   ranges, [plot_radiograph_landmarks()] for a figure.
#' @export
#' @examples
#' pa <- read_landmarks(system.file("extdata", "phantom",
#'                                  "landmarks_radius_pa.csv",
#'                                  package = "fracimagR"))
#' radial_inclination(pa, pixel_spacing = 0.1)
#' radial_height(pa, pixel_spacing = 0.1)
#' ulnar_variance(pa, pixel_spacing = 0.1)
#' lat <- read_landmarks(system.file("extdata", "phantom",
#'                                   "landmarks_radius_lateral.csv",
#'                                   package = "fracimagR"))
#' volar_tilt(lat, pixel_spacing = 0.1)
radial_inclination <- function(landmarks, pixel_spacing = 1) {
  cases <- lm_cases(landmarks, c("shaft_proximal", "shaft_distal",
                                 "radial_styloid", "ulnar_corner"),
                    pixel_spacing)
  lm_apply(cases, function(m) {
    u <- lm_unit(m["shaft_distal", ] - m["shaft_proximal", ])
    v <- m["radial_styloid", ] - m["ulnar_corner", ]
    atan2(lm_along(v, u), lm_across(v, u)) * 180 / pi
  })
}

#' @rdname radial_inclination
#' @export
radial_height <- function(landmarks, pixel_spacing = 1) {
  cases <- lm_cases(landmarks, c("shaft_proximal", "shaft_distal",
                                 "radial_styloid", "ulnar_corner"),
                    pixel_spacing)
  lm_apply(cases, function(m) {
    u <- lm_unit(m["shaft_distal", ] - m["shaft_proximal", ])
    lm_along(m["radial_styloid", ] - m["ulnar_corner", ], u)
  })
}

#' @rdname radial_inclination
#' @export
ulnar_variance <- function(landmarks, pixel_spacing = 1) {
  cases <- lm_cases(landmarks, c("shaft_proximal", "shaft_distal",
                                 "ulnar_corner", "ulnar_head"),
                    pixel_spacing)
  lm_apply(cases, function(m) {
    u <- lm_unit(m["shaft_distal", ] - m["shaft_proximal", ])
    lm_along(m["ulnar_head", ] - m["ulnar_corner", ], u)
  })
}

#' @rdname radial_inclination
#' @export
volar_tilt <- function(landmarks, pixel_spacing = 1) {
  cases <- lm_cases(landmarks, c("shaft_proximal", "shaft_distal",
                                 "dorsal_rim", "volar_rim"),
                    pixel_spacing)
  lm_apply(cases, function(m) {
    u <- lm_unit(m["shaft_distal", ] - m["shaft_proximal", ])
    v <- m["dorsal_rim", ] - m["volar_rim", ]
    atan2(lm_along(v, u), lm_across(v, u)) * 180 / pi
  })
}

#' Approximate Reference Values of the Distal Radius
#'
#' The default reference ranges used by [distal_radius_panel()]. They are
#' approximate values as commonly quoted (radial inclination about
#' 21-25 degrees, radial height about 8-18 mm with a mean near 11-12 mm,
#' volar tilt about 0-22 degrees with a mean near 11 degrees, ulnar
#' variance about 0 +/- 2 mm) and have not been checked against the
#' original tables here: take exact means and ranges from Mann et al.
#' (1992) and Medoff (2005), or from a population that matches your own,
#' and pass them as `normal_ref`.
#'
#' @return A tibble with `measure`, `unit`, `low`, `high`, `typical` and
#'   `source`.
#' @inherit radial_inclination references
#' @export
#' @examples
#' distal_radius_normals()
distal_radius_normals <- function() {
  tibble::tibble(
    measure = c("radial_inclination", "radial_height", "volar_tilt",
                "ulnar_variance"),
    unit = c("deg", "mm", "deg", "mm"),
    low = c(21, 8, 0, -2),
    high = c(25, 18, 22, 2),
    typical = c(22.5, 11.5, 11, 0),
    source = "approximate; Mann 1992, Medoff 2005 (exact values not verified)"
  )
}

#' Distal Radius Panel with Reference Ranges and Instability Factors
#'
#' Measures radial inclination, radial height, ulnar variance (from the
#' posteroanterior landmarks) and volar tilt (from the lateral landmarks),
#' compares each with a reference range and adds two sets of flags:
#'
#' - The radiographic thresholds of the AAOS clinical practice guideline
#'   (Lichtman et al. 2010), which suggest operative fixation for
#'   post-reduction radial shortening > 3 mm, dorsal tilt > 10 degrees or
#'   intra-articular step-off > 2 mm. Radial shortening needs a reference
#'   height (e.g. of the uninjured side, `reference_height`); without it
#'   the flag is `NA`. Step-off is not measured from these landmarks; give
#'   it as `step_off` (mm) when it was measured.
#' - The instability factors of Lafontaine et al. (1989): dorsal
#'   angulation > 20 degrees (from the lateral view), dorsal comminution,
#'   intra-articular radiocarpal involvement, an associated ulnar fracture
#'   and age > 60 years. The function counts the factors that are known;
#'   unknown factors (`NA`) are reported as such. The number of factors
#'   regarded as unstable is not applied here (a threshold of three or
#'   more is often quoted; it is not verified against the paper).
#'
#' @param pa Landmarks of the posteroanterior view (see
#'   [landmarks_template()] `"distal_radius_pa"`); one case.
#' @param lateral Landmarks of the lateral view (`"distal_radius_lateral"`)
#'   or `NULL`.
#' @param pixel_spacing,pixel_spacing_lateral Pixel spacing of each view
#'   (see [radial_inclination()]). The lateral view uses `pixel_spacing`
#'   unless given.
#' @param normal_ref Reference ranges, a tibble like
#'   [distal_radius_normals()] (the default).
#' @param reference_height Numeric. Radial height (mm) of the reference,
#'   usually the uninjured side, for the shortening flag. Default `NA`.
#' @param step_off Numeric. Intra-articular step-off in mm, if measured.
#' @param dorsal_comminution,intra_articular,ulnar_fracture Logical
#'   factors of Lafontaine et al. (1989); `NA` if not assessed.
#' @param age Numeric. Age in years, for the Lafontaine factor; `NA` if
#'   not given.
#' @return A tibble with one row per measure (`measure`, `value`, `unit`,
#'   `low`, `high`, `within_reference`) and attributes `aaos` (tibble of
#'   the guideline flags) and `lafontaine` (tibble of the factors with
#'   `n_present` and `n_unknown`).
#' @references Lichtman DM, Bindra RR, Boyer MI, et al. (2010). Treatment
#'   of distal radius fractures. *Journal of the American Academy of
#'   Orthopaedic Surgeons* 18(3):180-189.
#'   \doi{10.5435/00124635-201003000-00007}
#'
#'   Lafontaine M, Hardy D, Delince P (1989). Stability assessment of
#'   distal radius fractures. *Injury* 20(4):208-210.
#'   \doi{10.1016/0020-1383(89)90113-7}
#'
#'   Mann FA, Wilson AJ, Gilula LA (1992). Radiographic evaluation of the
#'   wrist: what does the hand surgeon want to know? *Radiology*
#'   184(1):15-24. \doi{10.1148/radiology.184.1.1609073}
#'
#'   Medoff RJ (2005). Essential radiographic evaluation for distal radius
#'   fractures. *Hand Clinics* 21(3):279-288.
#'   \doi{10.1016/j.hcl.2005.02.008}
#' @export
#' @examples
#' ph <- function(f) read_landmarks(system.file("extdata", "phantom", f,
#'                                              package = "fracimagR"))
#' panel <- distal_radius_panel(ph("landmarks_radius_pa.csv"),
#'                              ph("landmarks_radius_lateral.csv"),
#'                              pixel_spacing = 0.1, reference_height = 12,
#'                              age = 67)
#' panel
#' attr(panel, "aaos")
#' attr(panel, "lafontaine")
distal_radius_panel <- function(pa, lateral = NULL, pixel_spacing = 1,
                                pixel_spacing_lateral = pixel_spacing,
                                normal_ref = distal_radius_normals(),
                                reference_height = NA_real_,
                                step_off = NA_real_,
                                dorsal_comminution = NA,
                                intra_articular = NA,
                                ulnar_fracture = NA, age = NA_real_) {
  if ("case" %in% names(pa) && length(unique(pa$case)) > 1L) {
    cli::cli_abort("{.fn distal_radius_panel} measures one case; split {.arg pa} by {.field case}.",
                   class = "fracimagR_error_input")
  }
  check_metric_inputs(reference_height = reference_height,
                      step_off = step_off, age = age)
  if (length(reference_height) != 1L || length(step_off) != 1L ||
      length(age) != 1L) {
    cli::cli_abort("{.arg reference_height}, {.arg step_off} and {.arg age} must be single values.",
                   class = "fracimagR_error_input")
  }
  flags <- lapply(list(dorsal_comminution = dorsal_comminution,
                       intra_articular = intra_articular,
                       ulnar_fracture = ulnar_fracture), function(x) {
    x <- as_flag(x)
    if (length(x) != 1L) {
      cli::cli_abort("The Lafontaine factors must be single values.",
                     class = "fracimagR_error_input")
    }
    x
  })
  if (!is.data.frame(normal_ref) ||
      !all(c("measure", "low", "high") %in% names(normal_ref))) {
    cli::cli_abort("{.arg normal_ref} needs columns {.field measure}, {.field low} and {.field high}.",
                   class = "fracimagR_error_input")
  }
  has_ulna <- "ulnar_head" %in% pa$name
  vals <- c(
    radial_inclination = radial_inclination(pa, pixel_spacing),
    radial_height = radial_height(pa, pixel_spacing),
    volar_tilt = if (!is.null(lateral)) volar_tilt(lateral, pixel_spacing_lateral) else NA_real_,
    ulnar_variance = if (has_ulna) ulnar_variance(pa, pixel_spacing) else NA_real_
  )
  ref <- normal_ref[match(names(vals), normal_ref$measure), , drop = FALSE]
  out <- tibble::tibble(
    measure = names(vals),
    value = unname(vals),
    unit = c("deg", "mm", "deg", "mm"),
    low = as.numeric(ref$low),
    high = as.numeric(ref$high),
    within_reference = unname(vals) >= ref$low & unname(vals) <= ref$high
  )
  tilt <- vals[["volar_tilt"]]
  shortening <- reference_height - vals[["radial_height"]]
  attr(out, "aaos") <- tibble::tibble(
    criterion = c("radial_shortening_gt_3mm", "dorsal_tilt_gt_10deg",
                  "step_off_gt_2mm"),
    value = c(shortening, -tilt, step_off),
    flag = c(shortening > 3, -tilt > 10, step_off > 2)
  )
  laf <- tibble::tibble(
    factor = c("dorsal_angulation_gt_20deg", "dorsal_comminution",
               "intra_articular", "ulnar_fracture", "age_gt_60"),
    present = c(-tilt > 20, flags$dorsal_comminution, flags$intra_articular,
                flags$ulnar_fracture, age > 60)
  )
  attr(laf, "n_present") <- sum(laf$present, na.rm = TRUE)
  attr(laf, "n_unknown") <- sum(is.na(laf$present))
  attr(out, "lafontaine") <- laf
  out
}

#' Calcaneal Angles: Boehler and Gissane
#'
#' Angles of the lateral calcaneus radiograph, from landmarks (see
#' [landmarks_template()] `"calcaneus_lateral"`).
#'
#' - `bohler_angle()`: the tuber-joint angle of Boehler (1931), between
#'   the line from the highest point of the anterior process to the
#'   highest point of the posterior facet and the line from the highest
#'   point of the posterior facet to the highest point of the tuberosity.
#'   It is returned as the supplement of the angle at the posterior facet,
#'   positive when the posterior facet lies above the line joining the
#'   anterior process and the tuberosity and negative when it has sunk
#'   below it (e.g. in a depressed joint fracture). A commonly quoted
#'   normal range is about 20-40 degrees.
#' - `gissane_angle()`: the critical angle of Gissane (1947), between the
#'   two strong cortical struts that meet below the lateral process of the
#'   talus: one along the posterior facet, one running forward to the
#'   anterior process. It is returned as the angle at the apex
#'   (`gissane_apex`) between the lines to `gissane_posterior` and
#'   `gissane_anterior`. Commonly quoted normal values are about 95-105
#'   degrees, but other sources give 120-145 degrees depending on the
#'   definition; compare only with references that use the same
#'   landmarks.
#'
#' Angles need `pixel_spacing` only when the pixels are not square.
#'
#' Neither original paper is indexed in PubMed and the exact wording was
#' not checked; the definitions follow common secondary descriptions.
#' "Above" for the sign of the Boehler angle is the direction `up`; for
#' an upright lateral radiograph in image coordinates (`y` downwards) this
#' is `c(0, -1)`, the default.
#'
#' @inheritParams radial_inclination
#' @param up Numeric vector: the superior direction in the landmark
#'   coordinates. Default `c(0, -1)` (image up). Use `c(0, 1)` for
#'   coordinates with `y` upwards.
#' @return Numeric vector of angles in degrees, one per case.
#' @references Boehler L (1931). Diagnosis, pathology, and treatment of
#'   fractures of the os calcis. *Journal of Bone and Joint Surgery*
#'   13:75-89.
#'
#'   Gissane W (1947). Proceedings of the British Orthopaedic
#'   Association. *Journal of Bone and Joint Surgery* 29:254.
#' @export
#' @examples
#' cal <- read_landmarks(system.file("extdata", "phantom",
#'                                   "landmarks_calcaneus_lateral.csv",
#'                                   package = "fracimagR"))
#' bohler_angle(cal)
#' gissane_angle(cal)
bohler_angle <- function(landmarks, pixel_spacing = 1, up = c(0, -1)) {
  cases <- lm_cases(landmarks, c("anterior_process", "posterior_facet",
                                 "tuberosity"), pixel_spacing)
  if (!is.numeric(up) || length(up) < 2L || any(!is.finite(up))) {
    cli::cli_abort("{.arg up} must be a numeric direction vector.",
                   class = "fracimagR_error_input")
  }
  lm_apply(cases, function(m) {
    a <- m["anterior_process", ]
    f <- m["posterior_facet", ]
    t <- m["tuberosity", ]
    upv <- rep_len(up, length(f))
    mag <- 180 - lm_angle(a - f, t - f)
    # height of the facet above the anterior-process-tuberosity line
    foot <- lm_project(f, a, t)
    s <- sign(sum((f - foot) * upv))
    if (s == 0) 0 else s * mag
  })
}

#' @rdname bohler_angle
#' @export
gissane_angle <- function(landmarks, pixel_spacing = 1) {
  cases <- lm_cases(landmarks, c("gissane_posterior", "gissane_apex",
                                 "gissane_anterior"), pixel_spacing)
  lm_apply(cases, function(m) {
    lm_angle(m["gissane_posterior", ] - m["gissane_apex", ],
             m["gissane_anterior", ] - m["gissane_apex", ])
  })
}

#' Pauwels Angle and Garden Alignment Index of the Femoral Neck
#'
#' - `pauwels_angle()`: the angle of a femoral neck fracture line on the
#'   anteroposterior radiograph. Pauwels (1935) measured it against the
#'   horizontal (`ref = "horizontal"`); the modified definition measures
#'   it against a perpendicular to the femoral shaft axis
#'   (`ref = "shaft_perpendicular"`), which does not depend on how the
#'   pelvis lies (see Wang et al. 2015). The horizontal is the line
#'   through the optional landmarks `horizontal_a` and `horizontal_b`
#'   (e.g. the teardrops) or, without them, the image horizontal (`x`
#'   axis). The acute angle (0-90 degrees) is returned. Classify it with
#'   [pauwels()].
#' - `garden_alignment_index()`: the angle between the central axis of the
#'   medial compressive trabeculae of the femoral head and the medial
#'   cortex of the femoral shaft (Garden 1974), measured on the side where
#'   it is obtuse in the normal hip (about 160 degrees on the
#'   anteroposterior and 180 degrees on the lateral view, as described by
#'   Garden). It is the angle between the direction from
#'   `trabecular_neck` to `trabecular_head` and the direction from
#'   `cortex_proximal` to `cortex_distal`.
#'
#' @inheritParams radial_inclination
#' @param ref Character. `"horizontal"` (default) or
#'   `"shaft_perpendicular"`.
#' @return Numeric vector of angles in degrees, one per case.
#' @references Pauwels F (1935). *Der Schenkelhalsbruch: ein mechanisches
#'   Problem.* Beilageheft zur Zeitschrift fuer Orthopaedische Chirurgie
#'   63. Enke, Stuttgart.
#'
#'   Wang SH, Yang JJ, Shen HC, Lin LC, Lee MS, Pan RY (2015). Using a
#'   modified Pauwels method to predict the outcome of femoral neck
#'   fracture in relatively young patients. *Injury* 46(10):1969-1974.
#'   \doi{10.1016/j.injury.2015.06.016}
#'
#'   Garden RS (1974). Reduction and fixation of subcapital fractures of
#'   the femur. *Orthopedic Clinics of North America* 5(4):683-712.
#' @export
#' @examples
#' hip <- read_landmarks(system.file("extdata", "phantom",
#'                                   "landmarks_hip_ap.csv",
#'                                   package = "fracimagR"))
#' pauwels_angle(hip)
#' pauwels_angle(hip, ref = "shaft_perpendicular")
#' garden_alignment_index(hip)
pauwels_angle <- function(landmarks, ref = c("horizontal",
                                             "shaft_perpendicular"),
                          pixel_spacing = 1) {
  ref <- rlang::arg_match(ref)
  req <- c("fracture_superior", "fracture_inferior")
  if (ref == "shaft_perpendicular") req <- c(req, "shaft_proximal", "shaft_distal")
  cases <- lm_cases(landmarks, req, pixel_spacing)
  lm_apply(cases, function(m) {
    f <- m["fracture_superior", ] - m["fracture_inferior", ]
    if (ref == "shaft_perpendicular") {
      s <- m["shaft_proximal", ] - m["shaft_distal", ]
      return(90 - lm_line_angle(f, s))
    }
    h <- if (all(c("horizontal_a", "horizontal_b") %in% rownames(m))) {
      m["horizontal_b", ] - m["horizontal_a", ]
    } else {
      c(1, rep(0, length(f) - 1L))
    }
    lm_line_angle(f, h)
  })
}

#' @rdname pauwels_angle
#' @export
garden_alignment_index <- function(landmarks, pixel_spacing = 1) {
  cases <- lm_cases(landmarks, c("trabecular_head", "trabecular_neck",
                                 "cortex_proximal", "cortex_distal"),
                    pixel_spacing)
  lm_apply(cases, function(m) {
    lm_angle(m["trabecular_head", ] - m["trabecular_neck", ],
             m["cortex_distal", ] - m["cortex_proximal", ])
  })
}

#' Tip-Apex Distance of a Hip Lag Screw
#'
#' The tip-apex distance of Baumgaertner et al. (1995): the sum of the
#' distances from the tip of the lag screw to the apex of the femoral head
#' on the anteroposterior and the lateral radiograph, each corrected for
#' magnification with the known diameter of the screw:
#' TAD = X_ap * (D_true / D_ap) + X_lat * (D_true / D_lat). The measured
#' diameter of each view is the distance between `screw_edge_a` and
#' `screw_edge_b`. Because the correction is a ratio, the landmarks can be
#' in pixels; no pixel spacing is needed. A TAD above 25 mm was
#' associated with cut-out of the screw in the original series.
#'
#' @param ap,lateral Landmarks of the anteroposterior and lateral views
#'   (see [landmarks_template()] `"hip_tad"`), one case each.
#' @param true_diameter Numeric. Known diameter of the screw shaft in mm.
#' @param threshold Numeric. Cut-out risk threshold in mm. Default 25.
#' @return A tibble with `x_ap_mm`, `x_lat_mm` (corrected distances),
#'   `tad_mm` and `above_threshold`.
#' @references Baumgaertner MR, Curtin SL, Lindskog DM, Keggi JM (1995).
#'   The value of the tip-apex distance in predicting failure of fixation
#'   of peritrochanteric fractures of the hip. *Journal of Bone and Joint
#'   Surgery (American)* 77(7):1058-1064.
#'   \doi{10.2106/00004623-199507000-00012}
#' @export
#' @examples
#' ph <- function(f) read_landmarks(system.file("extdata", "phantom", f,
#'                                              package = "fracimagR"))
#' tip_apex_distance(ph("landmarks_hip_ap.csv"),
#'                   ph("landmarks_hip_lateral.csv"), true_diameter = 10.5)
tip_apex_distance <- function(ap, lateral, true_diameter, threshold = 25) {
  check_metric_inputs(true_diameter = true_diameter, threshold = threshold)
  if (length(true_diameter) != 1L || is.na(true_diameter) ||
      true_diameter <= 0 || length(threshold) != 1L) {
    cli::cli_abort("{.arg true_diameter} must be one positive number (mm).",
                   class = "fracimagR_error_input")
  }
  req <- c("screw_tip", "apex", "screw_edge_a", "screw_edge_b")
  one <- function(lm, arg) {
    cases <- lm_cases(lm, req, arg = arg)
    if (length(cases) != 1L) {
      cli::cli_abort("{.arg {arg}} must hold one case.",
                     class = "fracimagR_error_input")
    }
    m <- cases[[1]]
    x <- sqrt(sum((m["screw_tip", ] - m["apex", ])^2))
    d <- sqrt(sum((m["screw_edge_a", ] - m["screw_edge_b", ])^2))
    if (d == 0) {
      cli::cli_abort("The screw edges of {.arg {arg}} coincide.",
                     class = "fracimagR_error_input")
    }
    x * true_diameter / d
  }
  x_ap <- one(ap, "ap")
  x_lat <- one(lateral, "lateral")
  tad <- x_ap + x_lat
  tibble::tibble(x_ap_mm = x_ap, x_lat_mm = x_lat, tad_mm = tad,
                 above_threshold = tad > threshold)
}

#' Clear Spaces of the Ankle Mortise
#'
#' Distances on the mortise view of the ankle, from landmarks (see
#' [landmarks_template()] `"ankle_mortise"`), measured parallel to the
#' tibial plafond (the line from `plafond_medial` to `plafond_lateral`),
#' so that small differences in the height of the two points do not
#' count:
#'
#' - `medial_clear_space()`: between the lateral border of the medial
#'   malleolus and the medial border of the talus.
#' - `tibiofibular_clear_space()`: between the medial border of the
#'   fibula and the border of the tibial incisura.
#'
#' Measurement levels and normal limits vary between sources and with
#' projection and loading; no threshold is applied by default. Give the
#' limit you use as `threshold` to obtain a flag.
#'
#' @inheritParams radial_inclination
#' @param threshold Numeric or `NULL`. Upper limit (mm); values above it
#'   are flagged in the attribute `above_threshold`.
#' @return Numeric vector (mm), one per case, with attribute
#'   `above_threshold` when `threshold` is given.
#' @export
#' @examples
#' ank <- read_landmarks(system.file("extdata", "phantom",
#'                                   "landmarks_ankle_mortise.csv",
#'                                   package = "fracimagR"))
#' medial_clear_space(ank, pixel_spacing = 0.1)
#' tibiofibular_clear_space(ank, pixel_spacing = 0.1)
medial_clear_space <- function(landmarks, pixel_spacing = 1,
                               threshold = NULL) {
  rg_clear_space(landmarks, pixel_spacing, threshold,
                 c("medial_malleolus", "talus_medial"))
}

#' @rdname medial_clear_space
#' @export
tibiofibular_clear_space <- function(landmarks, pixel_spacing = 1,
                                     threshold = NULL) {
  rg_clear_space(landmarks, pixel_spacing, threshold,
                 c("tibia_incisura", "fibula_medial"))
}

rg_clear_space <- function(landmarks, pixel_spacing, threshold, pts,
                           call = rlang::caller_env()) {
  if (!is.null(threshold)) {
    check_metric_inputs(threshold = threshold, call = call)
  }
  cases <- lm_cases(landmarks, c("plafond_medial", "plafond_lateral", pts),
                    pixel_spacing, call = call)
  out <- lm_apply(cases, function(m) {
    u <- lm_unit(m["plafond_lateral", ] - m["plafond_medial", ])
    abs(lm_along(m[pts[2], ] - m[pts[1], ], u))
  })
  if (!is.null(threshold)) attr(out, "above_threshold") <- out > threshold
  out
}
