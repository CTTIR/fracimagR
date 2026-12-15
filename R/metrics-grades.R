#' Agreement Between Two Gradings
#'
#' Compares ordinal grades, e.g. Genant grades from measured heights with
#' the grades of a radiologist: exact agreement, Cohen's kappa with
#' quadratic, linear or no weights, and the sensitivity and specificity of
#' `pred` for "grade at least t" for each threshold t.
#'
#' Weights for a pair of categories i and j (positions in the ordered
#' levels, k levels) are `1 - ((i - j) / (k - 1))^2` (quadratic),
#' `1 - |i - j| / (k - 1)` (linear) or `1` only for `i == j` (none, the
#' unweighted kappa). Kappa is `(po - pe) / (1 - pe)` with weighted observed
#' and chance agreement (Cohen 1968). Pairs with a missing grade are
#' dropped and counted in `n_missing`.
#'
#' @param truth,pred Numeric (or integer) grades of the same length.
#' @param weights Character. `"quadratic"` (default), `"linear"` or
#'   `"none"`.
#' @param threshold Numeric. Grades for the binary comparison "grade >=
#'   threshold". Default `c(1, 2)`; `NULL` for none.
#' @param levels Numeric. All possible grades in order. Default: the sorted
#'   union of the observed grades. Give e.g. `0:3` so that unobserved
#'   grades still count for the weights.
#' @return A tibble with one row: `n`, `n_missing`, `agreement` (exact),
#'   `kappa`, `weights` and, per threshold t, `sens_ge<t>` and `spec_ge<t>`.
#'   Attribute `confusion` holds the confusion table (rows truth, columns
#'   pred).
#' @references Cohen J (1968). Weighted kappa: nominal scale agreement with
#'   provision for scaled disagreement or partial credit. *Psychological
#'   Bulletin* 70(4):213-220. \doi{10.1037/h0026256}
#' @export
#' @examples
#' truth <- c(0, 0, 1, 2, 3, 0, 1, 2)
#' pred <- c(0, 1, 1, 2, 2, 0, 0, 2)
#' grade_agreement(truth, pred, levels = 0:3)
#' attr(grade_agreement(truth, pred, levels = 0:3), "confusion")
grade_agreement <- function(truth, pred,
                            weights = c("quadratic", "linear", "none"),
                            threshold = c(1, 2), levels = NULL) {
  weights <- rlang::arg_match(weights)
  check_metric_inputs(truth = truth, pred = pred)
  if (length(truth) != length(pred)) {
    cli::cli_abort("{.arg truth} and {.arg pred} must have the same length.",
                   class = "fracimagR_error_input")
  }
  if (!is.null(threshold) && (!is.numeric(threshold) || anyNA(threshold))) {
    cli::cli_abort("{.arg threshold} must be numeric or NULL.",
                   class = "fracimagR_error_input")
  }
  ok <- !is.na(truth) & !is.na(pred)
  t <- truth[ok]
  p <- pred[ok]
  lev <- if (is.null(levels)) sort(unique(c(t, p))) else sort(unique(levels))
  if (!is.numeric(lev) || any(!c(t, p) %in% lev)) {
    cli::cli_abort("{.arg levels} must contain every observed grade.",
                   class = "fracimagR_error_input")
  }
  k <- length(lev)
  tab <- table(truth = factor(t, levels = lev), pred = factor(p, levels = lev))
  n <- sum(tab)
  kappa <- NA_real_
  if (n > 0 && k > 1) {
    d <- abs(outer(seq_len(k), seq_len(k), "-")) / (k - 1)
    w <- switch(weights, quadratic = 1 - d^2, linear = 1 - d,
                none = diag(k))
    pr <- tab / n
    po <- sum(w * pr)
    pe <- sum(w * outer(rowSums(pr), colSums(pr)))
    kappa <- if (pe < 1) (po - pe) / (1 - pe) else NA_real_
  } else if (n > 0) {
    kappa <- NA_real_
  }
  out <- tibble::tibble(n = as.integer(n), n_missing = sum(!ok),
                        agreement = if (n) mean(t == p) else NA_real_,
                        kappa = kappa, weights = weights)
  for (th in threshold) {
    pos <- t >= th
    sens <- if (sum(pos)) mean(p[pos] >= th) else NA_real_
    spec <- if (sum(!pos)) mean(p[!pos] < th) else NA_real_
    out[[paste0("sens_ge", format(th))]] <- sens
    out[[paste0("spec_ge", format(th))]] <- spec
  }
  attr(out, "confusion") <- tab
  out
}
