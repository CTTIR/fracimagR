#' Young-Burgess Classification of Pelvic Ring Injuries
#'
#' Codes pelvic ring injuries by mechanism after Young et al. (1986) and
#' Burgess et al. (1990):
#'
#' - lateral compression: LC I sacral compression with ipsilateral rami
#'   fractures; LC II with an iliac wing (crescent) fracture; LC III with a
#'   contralateral open-book injury ("windswept pelvis");
#' - anteroposterior compression: APC I symphysis widening up to the limit
#'   (default 25 mm); APC II widening beyond the limit or disruption of the
#'   anterior sacroiliac (SI) ligaments; APC III complete SI disruption;
#' - VS vertical shear; CM combined mechanism.
#'
#' The mechanism is the reader's call; the function applies the grading
#' rules within it. The 2.5 cm limit between APC I and II is quoted
#' variably in the literature (and some authors use the SI findings alone);
#' it is the argument `symphysis_limit_mm`, and widening exactly at the
#' limit counts as APC I. Definitions as summarised in the package design
#' notes; the original wording could not be rechecked.
#'
#' @param mechanism Character. `"LC"`, `"APC"`, `"VS"` or `"CM"`.
#' @param iliac_wing Logical. Iliac wing (crescent) fracture (LC).
#' @param contralateral_open_book Logical. Contralateral external rotation
#'   injury (LC).
#' @param symphysis_mm Numeric. Symphysis widening in mm (APC).
#' @param anterior_si Logical. Anterior SI ligaments disrupted (APC).
#' @param complete_si Logical. Complete SI disruption (APC).
#' @param symphysis_limit_mm Numeric. Limit between APC I and II. Default
#'   25.
#' @return Character: `"LC I"`, `"LC II"`, `"LC III"`, `"APC I"`, `"APC II"`,
#'   `"APC III"`, `"VS"` or `"CM"`. `NA` when a finding needed for the
#'   grade is missing.
#' @references Young JW, Burgess AR, Brumback RJ, Poka A (1986). Pelvic
#'   fractures: value of plain radiography in early assessment and
#'   management. *Radiology* 160(2):445-451.
#'   \doi{10.1148/radiology.160.2.3726125}
#'
#'   Burgess AR, Eastridge BJ, Young JW, et al. (1990). Pelvic ring
#'   disruptions: effective classification system and treatment protocols.
#'   *Journal of Trauma* 30(7):848-856.
#' @seealso [tile_class()]; pelvic haemorrhage grading (WSES) is in the
#'   sibling package 'vascimagR'.
#' @export
#' @examples
#' young_burgess(c("LC", "LC", "APC", "APC", "APC", "VS"),
#'               iliac_wing = c(FALSE, TRUE, NA, NA, NA, NA),
#'               contralateral_open_book = c(FALSE, FALSE, NA, NA, NA, NA),
#'               symphysis_mm = c(NA, NA, 18, 32, 40, NA),
#'               anterior_si = c(NA, NA, FALSE, TRUE, TRUE, NA),
#'               complete_si = c(NA, NA, FALSE, FALSE, TRUE, NA))
young_burgess <- function(mechanism, iliac_wing = FALSE,
                          contralateral_open_book = FALSE,
                          symphysis_mm = NA_real_, anterior_si = FALSE,
                          complete_si = FALSE, symphysis_limit_mm = 25) {
  mech <- cls_level(mechanism, c("LC", "APC", "VS", "CM"))
  iw <- as_flag(iliac_wing)
  ob <- as_flag(contralateral_open_book)
  asi <- as_flag(anterior_si)
  csi <- as_flag(complete_si)
  check_metric_inputs(symphysis_mm = symphysis_mm,
                      symphysis_limit_mm = symphysis_limit_mm)
  check_nonnegative(symphysis_mm = symphysis_mm)
  args <- list(mechanism = mech, iliac_wing = iw, contralateral_open_book = ob,
               symphysis_mm = symphysis_mm, anterior_si = asi,
               complete_si = csi)
  check_lengths(args)
  n <- common_length(args)
  mech <- rep_len(mech, n)
  iw <- rep_len(iw, n)
  ob <- rep_len(ob, n)
  sm <- rep_len(symphysis_mm, n)
  asi <- rep_len(asi, n)
  csi <- rep_len(csi, n)
  lc <- ifelse(ob %in% TRUE, "LC III",
               ifelse(iw %in% TRUE, "LC II",
                      ifelse(is.na(ob) | is.na(iw), NA_character_, "LC I")))
  wide <- sm > symphysis_limit_mm
  apc <- ifelse(csi %in% TRUE, "APC III",
                ifelse(asi %in% TRUE | wide %in% TRUE, "APC II",
                       ifelse(is.na(csi) | is.na(asi) | is.na(wide),
                              NA_character_, "APC I")))
  out <- rep(NA_character_, n)
  out[mech %in% "LC"] <- lc[mech %in% "LC"]
  out[mech %in% "APC"] <- apc[mech %in% "APC"]
  out[mech %in% "VS"] <- "VS"
  out[mech %in% "CM"] <- "CM"
  out
}

#' Tile Classification of Pelvic Ring Injuries
#'
#' Codes the Tile classification (Pennal et al. 1980; Tile 1988) by
#' stability: A stable, B rotationally unstable but vertically stable, C
#' rotationally and vertically unstable. Vertical instability implies
#' rotational instability, so it gives type C. The optional `pattern` adds
#' the group:
#'
#' - A: `"avulsion"` (A1), `"iliac_wing"` (A2, stable iliac wing or
#'   minimally displaced ring fracture), `"sacrococcygeal"` (A3, transverse
#'   sacrococcygeal fracture);
#' - B: `"open_book"` (B1), `"lc_ipsilateral"` (B2), `"lc_contralateral"`
#'   (B3, contralateral or bilateral);
#' - C: `"unilateral"` (C1), `"bilateral"` (C2, one side B and one side C),
#'   `"acetabular"` (C3, with an acetabular fracture).
#'
#' AO/OTA 61 (see [ao_parse()]) is the modern derivative. Group definitions
#' as summarised in the package design notes; the originals could not be
#' rechecked.
#'
#' @param rotational Character. `"stable"` or `"unstable"`.
#' @param vertical Character. `"stable"` or `"unstable"`.
#' @param pattern Character or `NA`. The group pattern (see Details); must
#'   belong to the type implied by the stability.
#' @return Character: `"A"`, `"B"`, `"C"` or with the group, e.g. `"B1"`.
#' @references Pennal GF, Tile M, Waddell JP, Garside H (1980). Pelvic
#'   disruption: assessment and classification. *Clinical Orthopaedics and
#'   Related Research* (151):12-21.
#'
#'   Tile M (1988). Pelvic ring fractures: should they be fixed? *Journal of
#'   Bone and Joint Surgery, British Volume* 70(1):1-12.
#'   \doi{10.1302/0301-620X.70B1.3276697}
#' @export
#' @examples
#' tile_class(c("stable", "unstable", "unstable"),
#'            c("stable", "stable", "unstable"),
#'            pattern = c(NA, "open_book", "unilateral"))
tile_class <- function(rotational, vertical, pattern = NA_character_) {
  ro <- cls_level(rotational, c("stable", "unstable"))
  ve <- cls_level(vertical, c("stable", "unstable"))
  groups <- c(avulsion = "A1", iliac_wing = "A2", sacrococcygeal = "A3",
              open_book = "B1", lc_ipsilateral = "B2", lc_contralateral = "B3",
              unilateral = "C1", bilateral = "C2", acetabular = "C3")
  pa <- cls_level(pattern, names(groups))
  check_lengths(list(rotational = ro, vertical = ve, pattern = pa))
  n <- common_length(list(ro, ve, pa))
  ro <- rep_len(ro, n)
  ve <- rep_len(ve, n)
  pa <- rep_len(pa, n)
  type <- ifelse(ve %in% "unstable", "C",
                 ifelse(is.na(ve) | is.na(ro), NA_character_,
                        ifelse(ro == "unstable", "B", "A")))
  grp <- unname(groups[pa])
  bad <- !is.na(grp) & !is.na(type) & substr(grp, 1, 1) != type
  if (any(bad)) {
    cli::cli_abort(c("{.arg pattern} does not fit the stability.",
                     "x" = "Pattern {.val {pa[bad][1]}} belongs to type {substr(grp[bad][1], 1, 1)}, the stability gives type {type[bad][1]}."),
                   class = "fracimagR_error_input")
  }
  ifelse(is.na(grp), type, grp)
}

#' Judet-Letournel Classification of Acetabular Fractures
#'
#' A coding helper for the ten fracture types of Judet, Judet and Letournel:
#' five elementary types (posterior wall `"PW"`, posterior column `"PC"`,
#' anterior wall `"AW"`, anterior column `"AC"`, transverse `"T"`) and five
#' associated types (posterior column and posterior wall `"PCPW"`,
#' transverse and posterior wall `"TPW"`, T-shaped `"TS"`, anterior column
#' or wall with posterior hemitransverse `"ACPHT"`, both-column `"BC"`). The
#' 1964 paper predates the final ten-type scheme, which was formalised in
#' the book of Letournel and Judet (1981, 2nd edition 1993).
#'
#' @param code Character. One of the abbreviations above (case-insensitive).
#' @return A tibble with `code`, `name` and `group` (`"elementary"` or
#'   `"associated"`).
#' @references Judet R, Judet J, Letournel E (1964). Fractures of the
#'   acetabulum: classification and surgical approaches for open reduction.
#'   Preliminary report.
#'   *Journal of Bone and Joint Surgery, American Volume* 46:1615-1646.
#'
#'   Letournel E, Judet R (1993). *Fractures of the Acetabulum*. 2nd ed.
#'   Springer, Berlin.
#' @export
#' @examples
#' letournel_class(c("PW", "bc", "TPW"))
letournel_class <- function(code) {
  tab <- data.frame(
    code = c("PW", "PC", "AW", "AC", "T", "PCPW", "TPW", "TS", "ACPHT", "BC"),
    name = c("posterior wall", "posterior column", "anterior wall",
             "anterior column", "transverse",
             "posterior column and posterior wall",
             "transverse and posterior wall", "T-shaped",
             "anterior column or wall and posterior hemitransverse",
             "both-column"),
    group = rep(c("elementary", "associated"), each = 5),
    stringsAsFactors = FALSE
  )
  cd <- cls_level(code, tab$code)
  i <- match(cd, tab$code)
  tibble::tibble(code = cd, name = tab$name[i], group = tab$group[i])
}

#' Matta Grade of Acetabular Reduction
#'
#' Grades the residual displacement of an acetabular fracture after
#' reduction (Matta 1996): anatomical 0-1 mm, imperfect 2-3 mm, poor more
#' than 3 mm. The published grades are in whole millimetres; measurements
#' between them are assigned here as up to 1 mm anatomical, more than 1 up
#' to 3 mm imperfect and more than 3 mm poor.
#'
#' @param displacement_mm Numeric. Maximum residual displacement (gap or
#'   step-off) in mm.
#' @return Character: `"anatomical"`, `"imperfect"` or `"poor"`.
#' @references Matta JM (1996). Fractures of the acetabulum: accuracy of
#'   reduction and clinical results in patients managed operatively within
#'   three weeks after the injury. *Journal of Bone and Joint Surgery,
#'   American Volume* 78(11):1632-1645.
#' @seealso [fracture_gap()] and [step_off()] measure gap and step-off on CT.
#' @export
#' @examples
#' matta_reduction(c(0.5, 1, 1.5, 3, 3.2))
matta_reduction <- function(displacement_mm) {
  check_metric_inputs(displacement_mm = displacement_mm)
  check_nonnegative(displacement_mm = displacement_mm)
  out <- c("anatomical", "imperfect", "poor")[
    findInterval(displacement_mm, c(1, 3), left.open = TRUE) + 1L]
  out[is.na(displacement_mm)] <- NA_character_
  out
}
