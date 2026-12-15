# Absolute tolerance check (testthat 3e tolerances are relative).
expect_near <- function(object, expected, tol, label = NULL) {
  testthat::expect_true(all(abs(object - expected) <= tol),
                        label = label %||% paste(deparse(substitute(object)), "within", tol, "of", deparse(substitute(expected))))
}
`%||%` <- function(a, b) if (is.null(a)) b else a
