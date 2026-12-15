# Vertebral Body Heights

Measures the anterior, middle and posterior heights (Ha, Hm, Hp) of
vertebral bodies from a segmentation, for semiquantitative grading after
Genant et al. (1993) and quantitative morphometry. The mask may hold
whole vertebrae (as VerSe or TotalSegmentator `vertebrae_*`) or
vertebral bodies only.

## Usage

``` r
vertebral_heights(
  mask,
  labels = NULL,
  band_mm = 6,
  positions = c(0.1, 0.5, 0.9),
  slab = 0.1,
  body_fraction = 0.5,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- labels:

  Integer vector of vertebra labels. Default: all labels in the mask.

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

## Value

Tibble with one row per vertebra: `label`, `name` (VerSe name if the
label is a VerSe label), `ha_mm`, `hm_mm`, `hp_mm`, `depth_mm` (body
depth in the band), `ha_hp`, `hm_hp` (ratios), the centroid `x`, `y`,
`z` and `n_voxels`. Rows with `NA` heights carry a message in `note`.

## Details

For each vertebra a local frame is built
([`vertebral_frame()`](https://cttir.github.io/fracimagR/reference/vertebral_frame.md)).
Within a mid-sagittal band (`band_mm` wide, centred on the vertebra) the
voxels are grouped into columns along the anterior-posterior and
right-left axes, and the height of each column is its extent along the
superior-inferior axis (from the first to the last voxel, plus one
voxel). The vertebral body is the anterior run of columns whose height
is at least `body_fraction` of the tallest column in front of the spinal
canal (so tall posterior elements do not cut off a wedged body); the
canal ends it, so posterior elements and a retropulsed fragment lower
than that are left out. Ha, Hm and Hp are the median column heights in
slabs centred at `positions` (fractions of the body depth from the
anterior surface; the slab width is `slab` times the depth). This
follows the height-loss approach of automated CT morphometry (Burns et
al. 2017); the slab positions are a choice and should be reported.

## References

Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral fracture
assessment using a semiquantitative technique. *Journal of Bone and
Mineral Research* 8(9):1137-1148.
[doi:10.1002/jbmr.5650080915](https://doi.org/10.1002/jbmr.5650080915)

Burns JE, Yao J, Summers RM (2017). Vertebral body compression fractures
and bone density: automated detection and classification on CT images.
*Radiology* 284(3):788-797.
[doi:10.1148/radiol.2017162100](https://doi.org/10.1148/radiol.2017162100)

## See also

[`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md),
[`plot_vertebral_heights()`](https://cttir.github.io/fracimagR/reference/plot_vertebral_heights.md)

## Examples

``` r
m <- frx_example("spine_wedge", "mask")
vertebral_heights(m)
#> # A tibble: 3 × 13
#>   label name  ha_mm hm_mm hp_mm depth_mm ha_hp hm_hp     x     y     z n_voxels
#>   <int> <chr> <dbl> <dbl> <dbl>    <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>    <int>
#> 1    20 L1     26.0  26.0  26.0     32.0 1     1         0  15.9  81.0    49268
#> 2    21 L2     17.0  21.0  25.0     32.0 0.680 0.840     0  14.8  44.7    42708
#> 3    22 L3     26.1  26.1  26.1     32.0 1     1         0  16.0  13.0    49268
#> # ℹ 1 more variable: note <chr>
frx_example_truth("spine")[1:3, ]
#> # A tibble: 3 × 9
#>   phantom     level label ha_mm hm_mm hp_mm canal_area_mm2 trabecular_hu
#>   <chr>       <chr> <dbl> <dbl> <dbl> <dbl>          <dbl>         <dbl>
#> 1 spine_wedge L3       22    26    26    26            276           140
#> 2 spine_wedge L2       21    17    21    25            276           140
#> 3 spine_wedge L1       20    26    26    26            276           140
#> # ℹ 1 more variable: wedge_angle_deg <dbl>
```
