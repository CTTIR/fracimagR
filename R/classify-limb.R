#' Garden Classification of Femoral Neck Fractures
#'
#' Codes the Garden (1961) stages from the reader's findings: I incomplete
#' or valgus-impacted fracture; II complete, undisplaced; III complete,
#' partially displaced (trabecular lines malaligned); IV completely
#' displaced (trabecular lines of head and acetabulum parallel again).
#' `simplify = TRUE` gives the common two-group form (I-II undisplaced,
#' III-IV displaced).
#'
#' Garden's 1961 paper is not indexed in PubMed and could not be checked;
#' the stages follow the summary in the package design notes.
#'
#' @param complete Logical. The fracture line crosses the whole neck.
#' @param displacement Character. `"none"`, `"partial"` or `"full"`.
#'   Ignored for incomplete (stage I) fractures.
#' @param simplify Logical. Return `"undisplaced"`/`"displaced"`. Default
#'   `FALSE`.
#' @return Character: `"I"`-`"IV"` (or the two groups).
#' @references Garden RS (1961). Low-angle fixation in fractures of the
#'   femoral neck. *Journal of Bone and Joint Surgery, British Volume*
#'   43-B(4):647-663.
#' @export
#' @examples
#' garden(c(FALSE, TRUE, TRUE, TRUE), c(NA, "none", "partial", "full"))
#' garden(TRUE, "partial", simplify = TRUE)
garden <- function(complete, displacement = NA_character_, simplify = FALSE) {
  co <- as_flag(complete)
  di <- cls_level(displacement, c("none", "partial", "full"))
  check_lengths(list(complete = co, displacement = di))
  n <- common_length(list(co, di))
  co <- rep_len(co, n)
  di <- rep_len(di, n)
  out <- ifelse(co %in% FALSE, "I",
                c(none = "II", partial = "III", full = "IV")[di])
  out[is.na(co)] <- NA_character_
  out <- unname(out)
  if (isTRUE(simplify)) {
    out <- ifelse(out %in% c("I", "II"), "undisplaced",
                  ifelse(is.na(out), NA_character_, "displaced"))
  }
  out
}

#' Pauwels Classification of Femoral Neck Fractures
#'
#' Pauwels (1935) types by the angle of the fracture line: I below 30
#' degrees, II 30 to 50 degrees, III above 50 degrees (30 and 50 count as
#' type II). The reference line differs between authors: Pauwels' angle to
#' the horizontal, or (the "modified" Pauwels angle) to the perpendicular
#' of the femoral shaft axis, see Wang et al. (2015). The same limits are
#' applied to the angle given; `ref` records which angle it is and is kept
#' as attribute `ref`. Measure the angle with [pauwels_angle()].
#'
#' The 1935 monograph is not indexed in PubMed and could not be checked;
#' limits as summarised in the package design notes.
#'
#' @param angle Numeric. Angle of the fracture line in degrees (0-90).
#' @param ref Character. `"horizontal"` (default) or
#'   `"shaft_perpendicular"`.
#' @return Character `"I"`, `"II"` or `"III"` with attribute `ref`.
#' @references Pauwels F (1935). *Der Schenkelhalsbruch: ein mechanisches
#'   Problem*. Zeitschrift fuer Orthopaedie und ihre Grenzgebiete 63
#'   (Beilageheft).
#'
#'   Wang SH, Yang JJ, Shen HC, Lin LC, Lee MS, Pan RY (2015). Using a
#'   modified Pauwels method to predict the outcome of femoral neck fracture
#'   in relatively young patients. *Injury* 46(10):1969-1974.
#'   \doi{10.1016/j.injury.2015.06.016}
#' @export
#' @examples
#' pauwels(c(25, 30, 50, 55))
#' pauwels(60, ref = "shaft_perpendicular")
pauwels <- function(angle, ref = c("horizontal", "shaft_perpendicular")) {
  ref <- rlang::arg_match(ref)
  check_metric_inputs(angle = angle)
  if (any(angle < 0 | angle > 90, na.rm = TRUE)) {
    cli::cli_abort("{.arg angle} must lie between 0 and 90 degrees.",
                   class = "fracimagR_error_input")
  }
  out <- c("I", "II", "III")[ifelse(angle < 30, 1L, ifelse(angle <= 50, 2L, 3L))]
  out[is.na(angle)] <- NA_character_
  attr(out, "ref") <- ref
  out
}

#' Neer Parts of Proximal Humerus Fractures
#'
#' Counts the parts of a proximal humerus fracture after Neer (1970). Of the
#' four segments (humeral head, greater tuberosity, lesser tuberosity and
#' shaft) a segment counts as a separate part when it is displaced by more
#' than 1 cm or angulated by more than 45 degrees. A fracture without such
#' displacement is a one-part fracture whatever the number of fracture
#' lines. The head-shaft relation is taken at the surgical neck.
#'
#' @param gt_mm,lt_mm Numeric. Displacement of the greater and lesser
#'   tuberosity in mm (0 when not fractured).
#' @param neck_mm Numeric. Displacement at the surgical neck in mm.
#' @param neck_deg Numeric. Angulation at the surgical neck in degrees.
#' @param limit_mm,limit_deg Numeric. Limits for displacement and
#'   angulation. Default 10 mm and 45 degrees (values at the limit do not
#'   count as displaced).
#' @return Integer 1-4.
#' @references Neer CS 2nd (1970). Displaced proximal humeral fractures.
#'   I. Classification and evaluation. *Journal of Bone and Joint Surgery,
#'   American Volume* 52(6):1077-1089.
#' @export
#' @examples
#' neer_parts(gt_mm = c(2, 15, 15, 12), lt_mm = c(0, 0, 0, 11),
#'            neck_mm = c(3, 4, 12, 20), neck_deg = c(10, 20, 30, 60))
neer_parts <- function(gt_mm = 0, lt_mm = 0, neck_mm = 0, neck_deg = 0,
                       limit_mm = 10, limit_deg = 45) {
  check_metric_inputs(gt_mm = gt_mm, lt_mm = lt_mm, neck_mm = neck_mm,
                      neck_deg = neck_deg)
  check_nonnegative(gt_mm = gt_mm, lt_mm = lt_mm, neck_mm = neck_mm,
                    neck_deg = neck_deg)
  n <- common_length(list(gt_mm, lt_mm, neck_mm, neck_deg))
  gt <- rep_len(gt_mm, n) > limit_mm
  lt <- rep_len(lt_mm, n) > limit_mm
  nk <- rep_len(neck_mm, n) > limit_mm | rep_len(neck_deg, n) > limit_deg
  as.integer(1L + gt + lt + nk)
}

#' Schatzker Classification of Tibial Plateau Fractures
#'
#' Codes the Schatzker et al. (1979) types from the reader's findings: I
#' lateral split, II lateral split-depression, III lateral pure depression,
#' IV medial plateau, V bicondylar, VI metaphyseal-diaphyseal dissociation.
#' Later subdivisions (IIIA/IIIB) and other systems (e.g. the three-column
#' classification) are not coded.
#'
#' @param condyle Character. `"lateral"`, `"medial"` or `"bicondylar"`.
#' @param pattern Character. For the lateral plateau: `"split"`,
#'   `"split_depression"` or `"depression"`; ignored otherwise.
#' @param dissociation Logical. Metaphyseal-diaphyseal dissociation (type
#'   VI, takes precedence). Default `FALSE`.
#' @return Character `"I"`-`"VI"`.
#' @references Schatzker J, McBroom R, Bruce D (1979). The tibial plateau
#'   fracture. The Toronto experience 1968-1975. *Clinical Orthopaedics and
#'   Related Research* (138):94-104.
#' @export
#' @examples
#' schatzker(c("lateral", "lateral", "lateral", "medial", "bicondylar"),
#'           c("split", "split_depression", "depression", NA, NA))
#' schatzker("bicondylar", dissociation = TRUE)
schatzker <- function(condyle, pattern = NA_character_, dissociation = FALSE) {
  co <- cls_level(condyle, c("lateral", "medial", "bicondylar"))
  pa <- cls_level(pattern, c("split", "split_depression", "depression"))
  di <- as_flag(dissociation)
  check_lengths(list(condyle = co, pattern = pa, dissociation = di))
  n <- common_length(list(co, pa, di))
  co <- rep_len(co, n)
  pa <- rep_len(pa, n)
  di <- rep_len(di, n)
  lat <- unname(c(split = "I", split_depression = "II", depression = "III")[pa])
  out <- ifelse(co %in% "medial", "IV",
                ifelse(co %in% "bicondylar", "V",
                       ifelse(co %in% "lateral", lat, NA_character_)))
  out[di %in% TRUE] <- "VI"
  out[is.na(di)] <- NA_character_
  out
}

#' Danis-Weber Classification of Ankle Fractures
#'
#' Types by the level of the fibular fracture relative to the syndesmosis:
#' A below, B at, C above (Danis 1949; Weber 1966). Both originals are
#' books that could not be checked; the mechanism-based Lauge-Hansen system
#' is not coded.
#'
#' @param level Character. `"below"`, `"at"` or `"above"` the syndesmosis.
#' @return Character `"A"`, `"B"` or `"C"`.
#' @references Weber BG (1966). *Die Verletzungen des oberen
#'   Sprunggelenkes*. Huber, Bern.
#' @seealso [medial_clear_space()] for a landmark measure of the ankle
#'   mortise.
#' @export
#' @examples
#' weber(c("below", "at", "above"))
weber <- function(level) {
  lv <- cls_level(level, c("below", "at", "above"))
  unname(c(below = "A", at = "B", above = "C")[lv])
}

#' Sanders Classification of Calcaneal Fractures
#'
#' Codes the Sanders et al. (1993) types on the coronal CT slice through the
#' widest part of the posterior facet. Fracture lines are named A, B and C
#' from lateral to medial. Type I is non-displaced (below 2 mm) whatever
#' the number of lines; displaced fractures are type II (two parts, one
#' line: IIA, IIB, IIC), III (three parts, two lines: IIIAB, IIIAC, IIIBC)
#' and IV (four parts or comminuted, three or more lines).
#'
#' @param lines Character. Fracture lines through the posterior facet, as
#'   letters, e.g. `""`, `"A"`, `"BC"`, `"ABC"`.
#' @param displacement_mm Numeric. Displacement of the articular fragments
#'   in mm.
#' @param limit_mm Numeric. Displacement below this is "non-displaced".
#'   Default 2.
#' @return Character, e.g. `"I"`, `"IIB"`, `"IIIAC"`, `"IV"`.
#' @references Sanders R, Fortin P, DiPasquale T, Walling A (1993).
#'   Operative treatment in 120 displaced intraarticular calcaneal fractures.
#'   Results using a prognostic computed tomography scan classification.
#'   *Clinical Orthopaedics and Related Research* (290):87-95.
#' @seealso [bohler_angle()] and [gissane_angle()] for radiograph angles.
#' @export
#' @examples
#' sanders(c("A", "A", "AC", "ABC"), displacement_mm = c(1, 3, 4, 6))
sanders <- function(lines, displacement_mm, limit_mm = 2) {
  if (is.factor(lines)) lines <- as.character(lines)
  if (is.logical(lines) && all(is.na(lines))) lines <- as.character(lines)
  if (!is.character(lines)) {
    cli::cli_abort("{.arg lines} must be character, e.g. {.val AB}.",
                   class = "fracimagR_error_input")
  }
  check_metric_inputs(displacement_mm = displacement_mm, limit_mm = limit_mm)
  check_nonnegative(displacement_mm = displacement_mm)
  check_lengths(list(lines = lines, displacement_mm = displacement_mm))
  ln <- toupper(gsub("[^A-Za-z]", "", lines))
  ln[is.na(lines)] <- NA_character_
  bad <- !is.na(ln) & !grepl("^A?B?C?$", ln)
  if (any(bad)) {
    cli::cli_abort(c("{.arg lines} must use the letters A, B and C once each, in order.",
                     "x" = "Not allowed: {.val {lines[bad]}}."),
                   class = "fracimagR_error_input")
  }
  n <- common_length(list(ln, displacement_mm))
  ln <- rep_len(ln, n)
  dm <- rep_len(displacement_mm, n)
  k <- nchar(ln)
  out <- ifelse(dm < limit_mm | k == 0L, "I",
                ifelse(k == 1L, paste0("II", ln),
                       ifelse(k == 2L, paste0("III", ln), "IV")))
  out[is.na(ln) | is.na(dm)] <- NA_character_
  out
}

#' Gustilo-Anderson Classification of Open Fractures
#'
#' Grades open fractures after Gustilo and Anderson (1976) and Gustilo et
#' al. (1984): I wound up to 1 cm and clean; II wound longer than 1 cm
#' without extensive soft-tissue damage; IIIA adequate soft-tissue coverage
#' despite extensive laceration or high-energy trauma; IIIB periosteal
#' stripping with the need for flap coverage; IIIC arterial injury requiring
#' repair. The grade is clinical and intra-operative, not an imaging
#' measure, and its agreement between observers is known to be poor. A
#' wound of exactly 1 cm is graded I here (the papers write "less than" and
#' "more than" 1 cm).
#'
#' @param wound_cm Numeric. Wound length in cm.
#' @param extensive_soft_tissue Logical. Extensive soft-tissue damage or
#'   high-energy injury.
#' @param flap_needed Logical. Periosteal stripping, flap coverage needed.
#' @param arterial_repair Logical. Arterial injury requiring repair.
#' @return Character `"I"`, `"II"`, `"IIIA"`, `"IIIB"` or `"IIIC"`.
#' @references Gustilo RB, Anderson JT (1976). Prevention of infection in
#'   the treatment of one thousand and twenty-five open fractures of long
#'   bones: retrospective and prospective analyses. *Journal of Bone and
#'   Joint Surgery, American Volume* 58(4):453-458.
#'
#'   Gustilo RB, Mendoza RM, Williams DN (1984). Problems in the management
#'   of type III (severe) open fractures: a new classification of type III
#'   open fractures. *Journal of Trauma* 24(8):742-746.
#'   \doi{10.1097/00005373-198408000-00009}
#' @export
#' @examples
#' gustilo_anderson(wound_cm = c(0.5, 3, 8, 12, 6),
#'                  extensive_soft_tissue = c(FALSE, FALSE, TRUE, TRUE, TRUE),
#'                  flap_needed = c(FALSE, FALSE, FALSE, TRUE, FALSE),
#'                  arterial_repair = c(FALSE, FALSE, FALSE, FALSE, TRUE))
gustilo_anderson <- function(wound_cm, extensive_soft_tissue = FALSE,
                             flap_needed = FALSE, arterial_repair = FALSE) {
  check_metric_inputs(wound_cm = wound_cm)
  check_nonnegative(wound_cm = wound_cm)
  es <- as_flag(extensive_soft_tissue)
  fl <- as_flag(flap_needed)
  ar <- as_flag(arterial_repair)
  args <- list(wound_cm = wound_cm, extensive_soft_tissue = es,
               flap_needed = fl, arterial_repair = ar)
  check_lengths(args)
  n <- common_length(args)
  w <- rep_len(wound_cm, n)
  es <- rep_len(es, n)
  fl <- rep_len(fl, n)
  ar <- rep_len(ar, n)
  out <- ifelse(ar %in% TRUE, "IIIC",
                ifelse(fl %in% TRUE, "IIIB",
                       ifelse(es %in% TRUE, "IIIA",
                              ifelse(is.na(es) | is.na(fl) | is.na(ar) | is.na(w),
                                     NA_character_,
                                     ifelse(w > 1, "II", "I")))))
  out
}
