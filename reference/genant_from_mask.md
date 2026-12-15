# Genant Grades from a Vertebra Segmentation

Measures vertebral body heights with
[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
and grades them with
[`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md):
the height reduction of the lowest of Ha, Hm and Hp against a reference
height. With `ref = "posterior"` the reference is the vertebra's own
posterior height (wedge and biconcave deformities); with
`ref = "adjacent_mean"` it is the mean posterior height of the
neighbouring vertebrae above and below (VerSe order) that are present in
the mask, which also detects crush deformities where all heights are
reduced. `ref = "both"` grades each vertebra by the larger of the two
reductions (posterior reference where no neighbour is present); on the
VerSe'19 test split this rule agreed best with the readers' grades (see
the open-data validation article). Grading from heights only is an
approximation of the visual semiquantitative method, which also weighs
projected area and shape.

## Usage

``` r
genant_from_mask(
  mask,
  labels = NULL,
  ref = c("posterior", "adjacent_mean", "both"),
  band_mm = 6,
  positions = c(0.1, 0.5, 0.9),
  slab = 0.1,
  body_fraction = 0.5,
  pixdim = NULL,
  ...
)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- labels:

  Integer vector of vertebra labels. Default: all labels in the mask.

- ref:

  Character. `"posterior"`, `"adjacent_mean"` or `"both"` (the larger
  reduction of the two). See
  [`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md).

- band_mm:

  Width of the mid-sagittal band in mm. Default 6.

- positions:

  Numeric vector of length 3: slab centres for Ha, Hm and Hp as
  fractions of the body depth from anterior. Default `c(0.1, 0.5, 0.9)`.

- slab:

  Slab width as a fraction of the body depth. Default 0.1.

- body_fraction:

  Columns lower than this fraction of the tallest column do not belong
  to the body. Default 0.5.

- pixdim:

  Voxel size in mm for a plain array.

- ...:

  Passed to
  [`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md)
  (e.g. `boundary`).

## Value

The tibble of
[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
with the columns of
[`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md)
added (the reductions, grade and morphology) and `reference`
(`"posterior"` or `"adjacent_mean"`, the reference used).

## References

Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral fracture
assessment using a semiquantitative technique. *Journal of Bone and
Mineral Research* 8(9):1137-1148.
[doi:10.1002/jbmr.5650080915](https://doi.org/10.1002/jbmr.5650080915)

## Examples

``` r
genant_from_mask(frx_example("spine_wedge", "mask"))
#> # A tibble: 3 × 21
#>   label name  ha_mm hm_mm hp_mm depth_mm ha_hp hm_hp     x     y     z n_voxels
#>   <int> <chr> <dbl> <dbl> <dbl>    <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>    <int>
#> 1    20 L1     26.0  26.0  26.0     32.0 1     1         0  15.9  81.0    49268
#> 2    21 L2     17.0  21.0  25.0     32.0 0.680 0.840     0  14.8  44.7    42708
#> 3    22 L3     26.1  26.1  26.1     32.0 1     1         0  16.0  13.0    49268
#> # ℹ 9 more variables: note <chr>, reduction_anterior_pct <dbl>,
#> #   reduction_middle_pct <dbl>, reduction_posterior_pct <dbl>,
#> #   reduction_pct <dbl>, limiting_height <chr>, grade <int>, morphology <chr>,
#> #   reference <chr>
# a crush deformity needs the neighbours as reference
genant_from_mask(frx_example("spine_crush", "mask"), ref = "adjacent_mean")
#> # A tibble: 3 × 21
#>   label name  ha_mm hm_mm hp_mm depth_mm ha_hp hm_hp     x     y     z n_voxels
#>   <int> <chr> <dbl> <dbl> <dbl>    <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>    <int>
#> 1    20 L1     26.0  26.0  26.0     32.0     1     1     0  15.9  81.0    49268
#> 2    21 L2     14    14    14       33       1     1     0  16    47      33524
#> 3    22 L3     26.0  26.0  26.0     32.0     1     1     0  15.9  13.0    49268
#> # ℹ 9 more variables: note <chr>, reduction_anterior_pct <dbl>,
#> #   reduction_middle_pct <dbl>, reduction_posterior_pct <dbl>,
#> #   reduction_pct <dbl>, limiting_height <chr>, grade <int>, morphology <chr>,
#> #   reference <chr>
genant_from_mask(frx_example("spine_crush", "mask"), ref = "both")
#> # A tibble: 3 × 21
#>   label name  ha_mm hm_mm hp_mm depth_mm ha_hp hm_hp     x     y     z n_voxels
#>   <int> <chr> <dbl> <dbl> <dbl>    <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>    <int>
#> 1    20 L1     26.0  26.0  26.0     32.0     1     1     0  15.9  81.0    49268
#> 2    21 L2     14    14    14       33       1     1     0  16    47      33524
#> 3    22 L3     26.0  26.0  26.0     32.0     1     1     0  15.9  13.0    49268
#> # ℹ 9 more variables: note <chr>, reduction_anterior_pct <dbl>,
#> #   reduction_middle_pct <dbl>, reduction_posterior_pct <dbl>,
#> #   reduction_pct <dbl>, limiting_height <chr>, grade <int>, morphology <chr>,
#> #   reference <chr>
```
