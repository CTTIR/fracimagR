#' Radiographic Union Scores RUST and mRUST
#'
#' Scores fracture healing on two orthogonal radiographs of a long bone,
#' cortex by cortex: medial and lateral cortex on the anteroposterior view,
#' anterior and posterior cortex on the lateral view.
#'
#' - `rust()` (Whelan et al. 2010): each cortex 1 (no callus, fracture line
#'   visible), 2 (callus present, fracture line visible) or 3 (bridging
#'   callus, fracture line not visible); total 4-12.
#' - `mrust()` (Litrenta et al. 2015): each cortex 1 (no callus), 2 (callus
#'   present), 3 (bridging callus) or 4 (remodelled, fracture line not
#'   visible); total 4-16. Column `union` compares the total with
#'   `union_cutoff`. A cut-off of 13 is often quoted, but its source could
#'   not be confirmed for this package; report the cut-off used.
#'
#' A missing cortex gives a missing total.
#'
#' @param ap_medial,ap_lateral,lat_anterior,lat_posterior Integer scores of
#'   the four cortices.
#' @param union_cutoff Numeric. mRUST total at or above which union is
#'   assumed. Default 13.
#' @return A tibble with the four cortex scores, `total` (integer) and, for
#'   `mrust()`, `union` (logical).
#' @references Whelan DB, Bhandari M, Stephen D, et al. (2010). Development
#'   of the radiographic union score for tibial fractures for the assessment
#'   of tibial fracture healing after intramedullary fixation. *Journal of
#'   Trauma* 68(3):629-632. \doi{10.1097/TA.0b013e3181a7c16d}
#'
#'   Litrenta J, Tornetta P 3rd, Mehta S, et al. (2015). Determination of
#'   radiographic healing: an assessment of consistency using RUST and
#'   modified RUST in metadiaphyseal fractures. *Journal of Orthopaedic
#'   Trauma* 29(11):516-520. \doi{10.1097/BOT.0000000000000390}
#' @seealso [callus_volume()] and [cortical_bridging()] for CT measures of
#'   healing.
#' @export
#' @examples
#' rust(c(1, 3), c(2, 3), c(1, 2), c(2, 3))
#' mrust(c(3, 4), c(3, 4), c(2, 3), c(3, 4))
rust <- function(ap_medial, ap_lateral, lat_anterior, lat_posterior) {
  cls_union_score(list(ap_medial = ap_medial, ap_lateral = ap_lateral,
                       lat_anterior = lat_anterior,
                       lat_posterior = lat_posterior), max_score = 3L)
}

#' @rdname rust
#' @export
mrust <- function(ap_medial, ap_lateral, lat_anterior, lat_posterior,
                  union_cutoff = 13) {
  if (!is.numeric(union_cutoff) || length(union_cutoff) != 1L ||
      !is.finite(union_cutoff)) {
    cli::cli_abort("{.arg union_cutoff} must be a single number.",
                   class = "fracimagR_error_input")
  }
  out <- cls_union_score(list(ap_medial = ap_medial, ap_lateral = ap_lateral,
                              lat_anterior = lat_anterior,
                              lat_posterior = lat_posterior), max_score = 4L)
  out$union <- out$total >= union_cutoff
  out
}

cls_union_score <- function(args, max_score, call = rlang::caller_env()) {
  do.call(check_metric_inputs, c(args, list(call = call)))
  bad <- vapply(args, function(x) any(!x %in% c(seq_len(max_score), NA)), logical(1))
  if (any(bad)) {
    cli::cli_abort("{.arg {names(args)[bad]}} must be whole scores from 1 to {max_score}.",
                   class = "fracimagR_error_input", call = call)
  }
  n <- common_length(args)
  m <- vapply(args, function(x) as.integer(rep_len(x, n)), integer(n))
  if (n == 1L) m <- matrix(m, nrow = 1, dimnames = list(NULL, names(args)))
  out <- tibble::as_tibble(as.data.frame(m))
  out$total <- as.integer(rowSums(m))
  out
}
