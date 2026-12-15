# Agreement Between Two Gradings

Compares ordinal grades, e.g. Genant grades from measured heights with
the grades of a radiologist: exact agreement, Cohen's kappa with
quadratic, linear or no weights, and the sensitivity and specificity of
`pred` for "grade at least t" for each threshold t.

## Usage

``` r
grade_agreement(
  truth,
  pred,
  weights = c("quadratic", "linear", "none"),
  threshold = c(1, 2),
  levels = NULL
)
```

## Arguments

- truth, pred:

  Numeric (or integer) grades of the same length.

- weights:

  Character. `"quadratic"` (default), `"linear"` or `"none"`.

- threshold:

  Numeric. Grades for the binary comparison "grade \>= threshold".
  Default `c(1, 2)`; `NULL` for none.

- levels:

  Numeric. All possible grades in order. Default: the sorted union of
  the observed grades. Give e.g. `0:3` so that unobserved grades still
  count for the weights.

## Value

A tibble with one row: `n`, `n_missing`, `agreement` (exact), `kappa`,
`weights` and, per threshold t, `sens_ge<t>` and `spec_ge<t>`. Attribute
`confusion` holds the confusion table (rows truth, columns pred).

## Details

Weights for a pair of categories i and j (positions in the ordered
levels, k levels) are `1 - ((i - j) / (k - 1))^2` (quadratic),
`1 - |i - j| / (k - 1)` (linear) or `1` only for `i == j` (none, the
unweighted kappa). Kappa is `(po - pe) / (1 - pe)` with weighted
observed and chance agreement (Cohen 1968). Pairs with a missing grade
are dropped and counted in `n_missing`.

## References

Cohen J (1968). Weighted kappa: nominal scale agreement with provision
for scaled disagreement or partial credit. *Psychological Bulletin*
70(4):213-220. [doi:10.1037/h0026256](https://doi.org/10.1037/h0026256)

## Examples

``` r
truth <- c(0, 0, 1, 2, 3, 0, 1, 2)
pred <- c(0, 1, 1, 2, 2, 0, 0, 2)
grade_agreement(truth, pred, levels = 0:3)
#> # A tibble: 1 × 9
#>       n n_missing agreement kappa weights   sens_ge1 spec_ge1 sens_ge2 spec_ge2
#>   <int>     <int>     <dbl> <dbl> <chr>        <dbl>    <dbl>    <dbl>    <dbl>
#> 1     8         0     0.625   0.8 quadratic      0.8    0.667        1        1
attr(grade_agreement(truth, pred, levels = 0:3), "confusion")
#>      pred
#> truth 0 1 2 3
#>     0 2 1 0 0
#>     1 1 1 0 0
#>     2 0 0 2 0
#>     3 0 0 1 0
```
