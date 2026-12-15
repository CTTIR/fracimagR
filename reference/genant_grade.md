# Genant Semiquantitative Grades of Vertebral Fractures

Grades vertebral body height loss after Genant et al. (1993): grade 0
normal, 1 mild (height reduction of about 20-25 %), 2 moderate (about
25-40 %), 3 severe (more than 40 %). The original method is visual and
its limits are approximate; grade 0.5 (borderline) and the criterion of
projected area are not defined numerically and are not computed here.

## Usage

``` r
genant_grade(
  ha,
  hm,
  hp,
  ref = c("posterior", "adjacent_mean", "expected"),
  ref_height = NULL,
  boundary = c("verse", "upper_inclusive"),
  thresholds = c(20, 25, 40)
)

genant_from_ratio(
  reduction_pct,
  boundary = c("verse", "upper_inclusive"),
  thresholds = c(20, 25, 40)
)
```

## Arguments

- ha, hm, hp:

  Numeric. Anterior, middle and posterior vertebral body height (any
  common unit, e.g. mm).

- ref:

  Character. Reference for the height reduction: `"posterior"`
  (default), `"adjacent_mean"` or `"expected"`.

- ref_height:

  Numeric vector, or matrix/data frame with 3 columns. Reference heights
  for `ref = "adjacent_mean"` or `"expected"`.

- boundary:

  Character. `"verse"` (default) or `"upper_inclusive"`.

- thresholds:

  Numeric, length 3, increasing. Limits in percent between grades 0/1,
  1/2 and 2/3. Default `c(20, 25, 40)`.

- reduction_pct:

  Numeric. Height reduction in percent.

## Value

`genant_grade()`: a tibble with `reduction_anterior_pct`,
`reduction_middle_pct`, `reduction_posterior_pct`, `reduction_pct` (the
largest), `limiting_height` (`"anterior"`, `"middle"` or `"posterior"`),
`grade` (integer 0-3) and `morphology`. `genant_from_ratio()`: integer
grades 0-3. Missing input gives `NA`.

## Details

`genant_grade()` derives the reduction from the anterior (`ha`), middle
(`hm`) and posterior (`hp`) heights of a vertebral body; the largest of
the three reductions is graded. The reference height is chosen with
`ref`, because the method leaves it open:

- `"posterior"`: the vertebra's own posterior height. Reductions of the
  anterior and middle height are `1 - ha / hp` and `1 - hm / hp`; a
  crush (loss of the posterior height too) cannot be detected this way.

- `"adjacent_mean"`: the mean height of the adjacent normal vertebrae,
  supplied in `ref_height`.

- `"expected"`: an expected height for this level (e.g. interpolated
  from neighbouring levels or from a reference population), supplied in
  `ref_height`.

For the last two, `ref_height` is a vector (one reference height per
vertebra, used for all three heights) or a matrix or data frame with
three columns (reference values for the anterior, middle and posterior
height).

The morphology types are those of the VerSe grading (Loeffler et al.
2020): `"crush"` when the posterior height itself is reduced into a
fracture grade (only possible with an external reference), otherwise
`"wedge"` when the anterior reduction is at least the middle one and
`"biconcave"` when the middle reduction is larger; grade 0 is
`"normal"`. This rule is a convention of the package; Genant et al.
describe the types visually.

`boundary` decides on which side of a limit a value falls. `"verse"`
grades 20 to \< 25 % as 1, 25 to \< 40 % as 2 and \>= 40 % as 3, as in
the VerSe data (Loeffler et al. 2020). `"upper_inclusive"` grades \> 20
to \<= 25 % as 1, \> 25 to \<= 40 % as 2 and \> 40 % as 3, which reads
Genant's "more than 40 %" literally. `thresholds` replaces the limits
20, 25 and 40, e.g. by thresholds calibrated on a data set.

## References

Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral fracture
assessment using a semiquantitative technique. *Journal of Bone and
Mineral Research* 8(9):1137-1148.
[doi:10.1002/jbmr.5650080915](https://doi.org/10.1002/jbmr.5650080915)

Loeffler MT, Sekuboyina A, Jacob A, et al. (2020). A vertebral
segmentation dataset with fracture grading. *Radiology: Artificial
Intelligence* 2(4):e190138.
[doi:10.1148/ryai.2020190138](https://doi.org/10.1148/ryai.2020190138)

## See also

[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
and
[`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md)
measure the heights on CT masks.

## Examples

``` r
genant_grade(ha = c(25, 18, 15, 26), hm = c(24, 23, 20, 18),
             hp = c(26, 26, 26, 26))
#> # A tibble: 4 × 7
#>   reduction_anterior_pct reduction_middle_pct reduction_posterior_pct
#>                    <dbl>                <dbl>                   <dbl>
#> 1                   3.85                 7.69                       0
#> 2                  30.8                 11.5                        0
#> 3                  42.3                 23.1                        0
#> 4                   0                   30.8                        0
#> # ℹ 4 more variables: reduction_pct <dbl>, limiting_height <chr>, grade <int>,
#> #   morphology <chr>
# reference from the adjacent levels detects a crush
genant_grade(ha = 15, hm = 15, hp = 15, ref = "adjacent_mean",
             ref_height = 26)
#> # A tibble: 1 × 7
#>   reduction_anterior_pct reduction_middle_pct reduction_posterior_pct
#>                    <dbl>                <dbl>                   <dbl>
#> 1                   42.3                 42.3                    42.3
#> # ℹ 4 more variables: reduction_pct <dbl>, limiting_height <chr>, grade <int>,
#> #   morphology <chr>
genant_from_ratio(c(10, 20, 24.9, 25, 39.9, 40))
#> [1] 0 1 1 2 2 3
genant_from_ratio(c(20, 25, 40), boundary = "upper_inclusive")
#> [1] 0 1 2
```
