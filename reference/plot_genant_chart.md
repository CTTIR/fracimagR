# Genant Chart of Vertebral Height Loss

Draws one bar per vertebra with the height reduction used for the Genant
semiquantitative grade (Genant et al. 1993), coloured by grade, with the
grade boundaries as dashed lines and the morphology (wedge, biconcave,
crush) as a label. Vertebrae are ordered from cranial (top) to caudal.

## Usage

``` r
plot_genant_chart(
  grades,
  thresholds = c(20, 25, 40),
  title = "Genant semiquantitative grades"
)
```

## Arguments

- grades:

  Tibble from
  [`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md),
  or any data frame with `name` (or `label`), `reduction_pct`, `grade`
  and `morphology`.

- thresholds:

  Grade boundaries in percent, as used for the grades. Default
  `c(20, 25, 40)`.

- title:

  Plot title.

## Value

A ggplot object.

## References

Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral fracture
assessment using a semiquantitative technique. *Journal of Bone and
Mineral Research* 8(9):1137-1148.
[doi:10.1002/jbmr.5650080915](https://doi.org/10.1002/jbmr.5650080915)

## See also

[`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md),
[`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md),
[`plot_vertebral_heights()`](https://cttir.github.io/fracimagR/reference/plot_vertebral_heights.md)

## Examples

``` r
g <- genant_from_mask(frx_example("spine_wedge", "mask"), ref = "adjacent_mean")
plot_genant_chart(g)
```
