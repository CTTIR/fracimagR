#' Genant Semiquantitative Grades of Vertebral Fractures
#'
#' Grades vertebral body height loss after Genant et al. (1993): grade 0
#' normal, 1 mild (height reduction of about 20-25 %), 2 moderate (about
#' 25-40 %), 3 severe (more than 40 %). The original method is visual and
#' its limits are approximate; grade 0.5 (borderline) and the criterion of
#' projected area are not defined numerically and are not computed here.
#'
#' `genant_grade()` derives the reduction from the anterior (`ha`), middle
#' (`hm`) and posterior (`hp`) heights of a vertebral body; the largest of
#' the three reductions is graded. The reference height is chosen with
#' `ref`, because the method leaves it open:
#'
#' - `"posterior"`: the vertebra's own posterior height. Reductions of the
#'   anterior and middle height are `1 - ha / hp` and `1 - hm / hp`; a crush
#'   (loss of the posterior height too) cannot be detected this way.
#' - `"adjacent_mean"`: the mean height of the adjacent normal vertebrae,
#'   supplied in `ref_height`.
#' - `"expected"`: an expected height for this level (e.g. interpolated from
#'   neighbouring levels or from a reference population), supplied in
#'   `ref_height`.
#'
#' For the last two, `ref_height` is a vector (one reference height per
#' vertebra, used for all three heights) or a matrix or data frame with three
#' columns (reference values for the anterior, middle and posterior height).
#'
#' The morphology types are those of the VerSe grading (Loeffler et al.
#' 2020): `"crush"` when the posterior height itself is reduced into a
#' fracture grade (only possible with an external reference), otherwise
#' `"wedge"` when the anterior reduction is at least the middle one and
#' `"biconcave"` when the middle reduction is larger; grade 0 is
#' `"normal"`. This rule is a convention of the package; Genant et al.
#' describe the types visually.
#'
#' `boundary` decides on which side of a limit a value falls. `"verse"`
#' grades 20 to < 25 % as 1, 25 to < 40 % as 2 and >= 40 % as 3, as in the
#' VerSe data (Loeffler et al. 2020). `"upper_inclusive"` grades > 20 to
#' <= 25 % as 1, > 25 to <= 40 % as 2 and > 40 % as 3, which reads Genant's
#' "more than 40 %" literally. `thresholds` replaces the limits 20, 25 and
#' 40, e.g. by thresholds calibrated on a data set.
#'
#' @param ha,hm,hp Numeric. Anterior, middle and posterior vertebral body
#'   height (any common unit, e.g. mm).
#' @param ref Character. Reference for the height reduction: `"posterior"`
#'   (default), `"adjacent_mean"` or `"expected"`.
#' @param ref_height Numeric vector, or matrix/data frame with 3 columns.
#'   Reference heights for `ref = "adjacent_mean"` or `"expected"`.
#' @param boundary Character. `"verse"` (default) or `"upper_inclusive"`.
#' @param thresholds Numeric, length 3, increasing. Limits in percent
#'   between grades 0/1, 1/2 and 2/3. Default `c(20, 25, 40)`.
#' @param reduction_pct Numeric. Height reduction in percent.
#' @return `genant_grade()`: a tibble with `reduction_anterior_pct`,
#'   `reduction_middle_pct`, `reduction_posterior_pct`, `reduction_pct` (the
#'   largest), `limiting_height` (`"anterior"`, `"middle"` or
#'   `"posterior"`), `grade` (integer 0-3) and `morphology`.
#'   `genant_from_ratio()`: integer grades 0-3. Missing input gives `NA`.
#' @references Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral
#'   fracture assessment using a semiquantitative technique. *Journal of
#'   Bone and Mineral Research* 8(9):1137-1148.
#'   \doi{10.1002/jbmr.5650080915}
#'
#'   Loeffler MT, Sekuboyina A, Jacob A, et al. (2020). A vertebral
#'   segmentation dataset with fracture grading. *Radiology: Artificial
#'   Intelligence* 2(4):e190138. \doi{10.1148/ryai.2020190138}
#' @seealso [vertebral_heights()] and [genant_from_mask()] measure the
#'   heights on CT masks.
#' @export
#' @examples
#' genant_grade(ha = c(25, 18, 15, 26), hm = c(24, 23, 20, 18),
#'              hp = c(26, 26, 26, 26))
#' # reference from the adjacent levels detects a crush
#' genant_grade(ha = 15, hm = 15, hp = 15, ref = "adjacent_mean",
#'              ref_height = 26)
#' genant_from_ratio(c(10, 20, 24.9, 25, 39.9, 40))
#' genant_from_ratio(c(20, 25, 40), boundary = "upper_inclusive")
genant_grade <- function(ha, hm, hp,
                         ref = c("posterior", "adjacent_mean", "expected"),
                         ref_height = NULL,
                         boundary = c("verse", "upper_inclusive"),
                         thresholds = c(20, 25, 40)) {
  ref <- rlang::arg_match(ref)
  boundary <- rlang::arg_match(boundary)
  check_metric_inputs(ha = ha, hm = hm, hp = hp)
  check_nonnegative(ha = ha, hm = hm, hp = hp)
  n <- common_length(list(ha, hm, hp))
  ha <- rep_len(ha, n)
  hm <- rep_len(hm, n)
  hp <- rep_len(hp, n)
  if (ref == "posterior") {
    if (!is.null(ref_height)) {
      cli::cli_abort("{.arg ref_height} is used only with {.code ref = \"adjacent_mean\"} or {.code \"expected\"}.",
                     class = "fracimagR_error_input")
    }
    r <- cbind(hp, hp, hp)
  } else {
    r <- cls_ref_matrix(ref_height, n)
  }
  red <- 100 * (1 - cbind(ha, hm, hp) / r)
  red[!is.finite(red)] <- NA_real_
  # ratios such as 20/25 are not exact in floating point
  red <- round(red, 10)
  if (ref == "posterior") red[, 3] <- ifelse(is.na(red[, 1]), NA_real_, 0)
  worst <- apply(red, 1, function(v) if (anyNA(v)) NA_real_ else max(v))
  where <- apply(red, 1, function(v) if (anyNA(v)) NA_integer_ else which.max(v))
  grade <- genant_from_ratio(worst, boundary = boundary, thresholds = thresholds)
  post_graded <- genant_from_ratio(red[, 3], boundary = boundary,
                                   thresholds = thresholds) >= 1L
  morph <- ifelse(post_graded, "crush",
                  ifelse(red[, 1] >= red[, 2], "wedge", "biconcave"))
  morph[!is.na(grade) & grade == 0L] <- "normal"
  tibble::tibble(
    reduction_anterior_pct = red[, 1],
    reduction_middle_pct = red[, 2],
    reduction_posterior_pct = red[, 3],
    reduction_pct = worst,
    limiting_height = c("anterior", "middle", "posterior")[where],
    grade = grade,
    morphology = morph
  )
}

#' @rdname genant_grade
#' @export
genant_from_ratio <- function(reduction_pct,
                              boundary = c("verse", "upper_inclusive"),
                              thresholds = c(20, 25, 40)) {
  boundary <- rlang::arg_match(boundary)
  check_metric_inputs(reduction_pct = reduction_pct)
  if (!is.numeric(thresholds) || length(thresholds) != 3L ||
      anyNA(thresholds) || any(diff(thresholds) <= 0)) {
    cli::cli_abort("{.arg thresholds} must be 3 increasing numbers (percent).",
                   class = "fracimagR_error_input")
  }
  g <- findInterval(reduction_pct, thresholds,
                    left.open = boundary == "upper_inclusive")
  g <- as.integer(g)
  g[is.na(reduction_pct)] <- NA_integer_
  g
}

cls_ref_matrix <- function(ref_height, n, call = rlang::caller_env()) {
  if (is.null(ref_height)) {
    cli::cli_abort("{.arg ref_height} is needed for this {.arg ref}.",
                   class = "fracimagR_error_input", call = call)
  }
  if (is.data.frame(ref_height)) ref_height <- as.matrix(ref_height)
  if (is.matrix(ref_height)) {
    if (ncol(ref_height) != 3L || !is.numeric(ref_height) ||
        !nrow(ref_height) %in% c(1L, n)) {
      cli::cli_abort("{.arg ref_height} as a matrix needs 3 numeric columns and 1 or {n} rows.",
                     class = "fracimagR_error_input", call = call)
    }
    m <- ref_height[rep_len(seq_len(nrow(ref_height)), n), , drop = FALSE]
  } else {
    if (!is.numeric(ref_height) || !length(ref_height) %in% c(1L, n)) {
      cli::cli_abort("{.arg ref_height} must be numeric with length 1 or {n}.",
                     class = "fracimagR_error_input", call = call)
    }
    m <- matrix(rep_len(ref_height, n), n, 3)
  }
  if (any(m <= 0, na.rm = TRUE)) {
    cli::cli_abort("{.arg ref_height} must be positive.",
                   class = "fracimagR_error_input", call = call)
  }
  m
}

#' AO Spine Thoracolumbar Classification and TL AOSIS
#'
#' Codes injuries with the AO Spine thoracolumbar classification (Vaccaro et
#' al. 2013) and scores them with the Thoracolumbar AO Spine Injury Score
#' (TL AOSIS, Kepler et al. 2016).
#'
#' Morphology: A0 minor or process fracture, A1 wedge (one endplate, no
#' posterior wall), A2 split or pincer (both endplates, no posterior wall),
#' A3 incomplete burst (one endplate and the posterior wall), A4 complete
#' burst (both endplates and the posterior wall), B1 monosegmental osseous
#' failure of the posterior tension band, B2 posterior tension band
#' disruption, B3 hyperextension injury (anterior tension band), C
#' displacement or translation. Neurology: N0 intact, N1 transient
#' deficit, N2 radiculopathy, N3 incomplete spinal cord or cauda equina
#' injury, N4 complete spinal cord injury, NX not examinable. Modifiers: M1
#' indeterminate injury of the posterior ligamentous complex, M2
#' patient-specific comorbidity.
#'
#' TL AOSIS points, checked against Tables 3 and 4 of Kepler et al. (2016):
#' A0 0, A1 1, A2 2, A3 3, A4 5, B1 5, B2 6, B3 7, C 8; N0 0, N1 1, N2 2, N3
#' 4, N4 4, NX 3; M1 1, M2 0. Kepler et al. did not define treatment
#' thresholds. Column `suggestion` applies `thresholds` (default: up to 3
#' non-operative, 4-5 either, more than 5 operative), which are quoted in
#' later literature and could not be checked for this package; they are
#' given for teaching and are not a treatment recommendation.
#'
#' With several injuries, score the most severe one, as the authors intend.
#'
#' @param morphology Character. `"A0"`-`"A4"`, `"B1"`-`"B3"` or `"C"`.
#' @param neurology Character. `"N0"`-`"N4"` or `"NX"`. Default `"N0"`.
#' @param m1,m2 Logical. Modifiers M1 and M2. Default `FALSE`.
#' @param thresholds Numeric, length 2. Upper limits of the non-operative
#'   and the either-way range of TL AOSIS. Default `c(3, 5)`.
#' @return `aospine_tl()`: a tibble with `code` (e.g. `"A3 N2 M1"`),
#'   `type`, `morphology`, `morphology_description`, `neurology`,
#'   `neurology_description`, `m1`, `m2`, `tl_aosis` and `suggestion`.
#'   `tl_aosis()`: integer points.
#' @references Vaccaro AR, Oner C, Kepler CK, et al. (2013). AOSpine
#'   thoracolumbar spine injury classification system: fracture description,
#'   neurological status, and key modifiers. *Spine* 38(23):2028-2037.
#'   \doi{10.1097/BRS.0b013e3182a8a381}
#'
#'   Kepler CK, Vaccaro AR, Schroeder GD, et al. (2016). The Thoracolumbar
#'   AOSpine Injury Score. *Global Spine Journal* 6(4):329-334.
#'   \doi{10.1055/s-0035-1563610}
#' @export
#' @examples
#' aospine_tl(c("A1", "A4", "B2"), neurology = c("N0", "N3", "NX"),
#'            m1 = c(FALSE, FALSE, TRUE))
#' tl_aosis("A3", "N2", m1 = TRUE)
aospine_tl <- function(morphology, neurology = "N0", m1 = FALSE, m2 = FALSE,
                       thresholds = c(3, 5)) {
  pts <- tl_aosis(morphology, neurology, m1 = m1, m2 = m2)
  mo <- toupper(cls_level(morphology, cls_tl_morph$code))
  ne <- toupper(cls_level(neurology, cls_tl_neuro$code))
  m1 <- as_flag(m1)
  m2 <- as_flag(m2)
  n <- length(pts)
  mo <- rep_len(mo, n)
  ne <- rep_len(ne, n)
  m1 <- rep_len(m1, n)
  m2 <- rep_len(m2, n)
  cls_check_thresholds(thresholds)
  code <- ifelse(is.na(mo), NA_character_,
                 paste0(mo, ifelse(is.na(ne), "", paste0(" ", ne)),
                        ifelse(m1 %in% TRUE, " M1", ""),
                        ifelse(m2 %in% TRUE, " M2", "")))
  tibble::tibble(
    code = code,
    type = substr(mo, 1, 1),
    morphology = mo,
    morphology_description = cls_tl_morph$description[match(mo, cls_tl_morph$code)],
    neurology = ne,
    neurology_description = cls_tl_neuro$description[match(ne, cls_tl_neuro$code)],
    m1 = m1, m2 = m2,
    tl_aosis = pts,
    suggestion = cls_suggest(pts, thresholds, c("non-operative", "either", "operative"))
  )
}

#' @rdname aospine_tl
#' @export
tl_aosis <- function(morphology, neurology = "N0", m1 = FALSE, m2 = FALSE) {
  mo <- toupper(cls_level(morphology, cls_tl_morph$code))
  ne <- toupper(cls_level(neurology, cls_tl_neuro$code))
  m1 <- as_flag(m1)
  m2 <- as_flag(m2)
  check_lengths(list(morphology = mo, neurology = ne, m1 = m1, m2 = m2))
  n <- common_length(list(mo, ne, m1, m2))
  p <- cls_tl_morph$points[match(rep_len(mo, n), cls_tl_morph$code)] +
    cls_tl_neuro$points[match(rep_len(ne, n), cls_tl_neuro$code)] +
    rep_len(as.integer(m1), n)
  as.integer(p)
}

cls_tl_morph <- data.frame(
  code = c("A0", "A1", "A2", "A3", "A4", "B1", "B2", "B3", "C"),
  points = c(0L, 1L, 2L, 3L, 5L, 5L, 6L, 7L, 8L),
  description = c(
    "minor or process fracture", "wedge compression, one endplate",
    "split or pincer, both endplates", "incomplete burst",
    "complete burst", "osseous posterior tension band failure",
    "posterior tension band disruption", "hyperextension injury",
    "displacement or translation"
  ),
  stringsAsFactors = FALSE
)

cls_tl_neuro <- data.frame(
  code = c("N0", "N1", "N2", "N3", "N4", "NX"),
  points = c(0L, 1L, 2L, 4L, 4L, 3L),
  description = c("neurologically intact", "transient deficit",
                  "radiculopathy", "incomplete cord or cauda equina injury",
                  "complete spinal cord injury", "not examinable"),
  stringsAsFactors = FALSE
)

#' Thoracolumbar Injury Classification and Severity Score (TLICS)
#'
#' The TLICS of Vaccaro et al. (2005) adds points for injury morphology,
#' the integrity of the posterior ligamentous complex (PLC) and neurology:
#'
#' - morphology (score the most severe): compression 1, burst 2,
#'   translation or rotation 3, distraction 4;
#' - PLC: intact 0, suspected or indeterminate 2, injured 3;
#' - neurology: intact 0, nerve root 2, complete cord or conus 2,
#'   incomplete cord or conus 3, cauda equina 3.
#'
#' Total up to 3 suggests non-operative treatment, 4 is indeterminate and
#' 5 or more suggests operative treatment. Point values and limits as
#' summarised in the package design notes from Vaccaro et al. (2005); the
#' original table could not be rechecked for this release. The suggestion is
#' for teaching and research, not a treatment recommendation.
#'
#' @param morphology Character. `"compression"`, `"burst"`,
#'   `"translation"` (translation or rotation) or `"distraction"`.
#' @param plc Character. `"intact"`, `"indeterminate"` or `"injured"`.
#' @param neurology Character. `"intact"`, `"root"`, `"complete"`,
#'   `"incomplete"` or `"cauda_equina"`.
#' @return A tibble with `morphology_points`, `plc_points`,
#'   `neurology_points`, `total` (integer) and `suggestion`.
#' @references Vaccaro AR, Lehman RA, Hurlbert RJ, et al. (2005). A new
#'   classification of thoracolumbar injuries: the importance of injury
#'   morphology, the integrity of the posterior ligamentous complex, and
#'   neurologic status. *Spine* 30(20):2325-2333.
#'   \doi{10.1097/01.brs.0000182986.43345.cb}
#' @export
#' @examples
#' tlics(c("compression", "burst", "distraction"),
#'       plc = c("intact", "indeterminate", "injured"),
#'       neurology = c("intact", "root", "incomplete"))
tlics <- function(morphology, plc = "intact", neurology = "intact") {
  mo <- cls_level(morphology, c("compression", "burst", "translation", "distraction"))
  pl <- cls_level(plc, c("intact", "indeterminate", "injured"))
  ne <- cls_level(neurology, c("intact", "root", "complete", "incomplete", "cauda_equina"))
  check_lengths(list(morphology = mo, plc = pl, neurology = ne))
  n <- common_length(list(mo, pl, ne))
  pm <- c(compression = 1L, burst = 2L, translation = 3L, distraction = 4L)[rep_len(mo, n)]
  pp <- c(intact = 0L, indeterminate = 2L, injured = 3L)[rep_len(pl, n)]
  pn <- c(intact = 0L, root = 2L, complete = 2L, incomplete = 3L,
          cauda_equina = 3L)[rep_len(ne, n)]
  total <- unname(pm + pp + pn)
  tibble::tibble(morphology_points = unname(pm), plc_points = unname(pp),
                 neurology_points = unname(pn), total = as.integer(total),
                 suggestion = cls_suggest(total, c(3, 4),
                                          c("non-operative", "indeterminate", "operative")))
}

#' Subaxial Injury Classification (SLIC)
#'
#' The Subaxial Cervical Spine Injury Classification of Vaccaro et al.
#' (2007) adds points for morphology, the disco-ligamentous complex (DLC)
#' and neurology:
#'
#' - morphology: no abnormality 0, compression 1, burst 2, distraction 3,
#'   rotation or translation 4;
#' - DLC: intact 0, indeterminate 1, disrupted 2;
#' - neurology: intact 0, root injury 1, complete cord injury 2,
#'   incomplete cord injury 3, plus 1 for continuous cord compression in
#'   the setting of a neurological deficit.
#'
#' Total below 4 suggests non-operative treatment, 4 either and 5 or more
#' operative treatment. Points and limits as summarised in the package
#' design notes from Vaccaro et al. (2007); the original could not be
#' rechecked for this release. Not a treatment recommendation.
#'
#' @param morphology Character. `"none"`, `"compression"`, `"burst"`,
#'   `"distraction"` or `"translation"` (rotation or translation).
#' @param dlc Character. `"intact"`, `"indeterminate"` or `"disrupted"`.
#' @param neurology Character. `"intact"`, `"root"`, `"complete"` or
#'   `"incomplete"`.
#' @param cord_compression Logical. Continuous cord compression with a
#'   neurological deficit (adds 1 point; only counted when `neurology` is
#'   not `"intact"`).
#' @return A tibble with `morphology_points`, `dlc_points`,
#'   `neurology_points`, `total` (integer) and `suggestion`.
#' @references Vaccaro AR, Hulbert RJ, Patel AA, et al. (2007). The subaxial
#'   cervical spine injury classification system: a novel approach to
#'   recognize the importance of morphology, neurology, and integrity of the
#'   disco-ligamentous complex. *Spine* 32(21):2365-2374.
#'   \doi{10.1097/BRS.0b013e3181557b92}
#' @seealso Cord compression is quantified in the sibling package
#'   'scimagR'.
#' @export
#' @examples
#' slic(c("compression", "translation"), dlc = c("intact", "disrupted"),
#'      neurology = c("intact", "incomplete"), cord_compression = c(FALSE, TRUE))
slic <- function(morphology, dlc = "intact", neurology = "intact",
                 cord_compression = FALSE) {
  mo <- cls_level(morphology, c("none", "compression", "burst", "distraction", "translation"))
  dl <- cls_level(dlc, c("intact", "indeterminate", "disrupted"))
  ne <- cls_level(neurology, c("intact", "root", "complete", "incomplete"))
  cc <- as_flag(cord_compression)
  check_lengths(list(morphology = mo, dlc = dl, neurology = ne, cord_compression = cc))
  n <- common_length(list(mo, dl, ne, cc))
  pm <- c(none = 0L, compression = 1L, burst = 2L, distraction = 3L,
          translation = 4L)[rep_len(mo, n)]
  pd <- c(intact = 0L, indeterminate = 1L, disrupted = 2L)[rep_len(dl, n)]
  ne <- rep_len(ne, n)
  pn <- c(intact = 0L, root = 1L, complete = 2L, incomplete = 3L)[ne]
  cc <- rep_len(cc, n)
  pn <- unname(pn) + as.integer(cc & !is.na(ne) & ne != "intact")
  total <- unname(pm + pd) + pn
  tibble::tibble(morphology_points = unname(pm), dlc_points = unname(pd),
                 neurology_points = as.integer(pn), total = as.integer(total),
                 suggestion = cls_suggest(total, c(3, 4),
                                          c("non-operative", "either", "operative")))
}

# Shared helpers -----------------------------------------------------------

# as_level() that keeps NA and accepts the levels in any case.
cls_level <- function(x, levels, arg = rlang::caller_arg(x),
                      call = rlang::caller_env()) {
  out <- as_level(x, tolower(levels), arg = arg, call = call)
  levels[match(out, tolower(levels))]
}

cls_check_thresholds <- function(thresholds, call = rlang::caller_env()) {
  if (!is.numeric(thresholds) || length(thresholds) != 2L ||
      anyNA(thresholds) || thresholds[2] < thresholds[1]) {
    cli::cli_abort("{.arg thresholds} must be 2 non-decreasing numbers.",
                   class = "fracimagR_error_input", call = call)
  }
  invisible(thresholds)
}

# Three bands: <= t[1], (t[1], t[2]], > t[2].
cls_suggest <- function(total, thresholds, labels) {
  out <- labels[findInterval(total, thresholds, left.open = TRUE) + 1L]
  out[is.na(total)] <- NA_character_
  out
}
