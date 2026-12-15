# Trabecular Attenuation of a Vertebral Body

Mean CT attenuation (HU) of the trabecular bone of a vertebral body, for
opportunistic screening of low bone mineral density at L1 after
Pickhardt et al. (2013): in their cohort a threshold of 160 HU or less
gave about 90 % sensitivity and 110 HU or less more than 90 %
specificity for osteoporosis (by DXA). The region is the vertebral body
found as in
[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
(full width), eroded by `margin_mm` to avoid the cortex, within a slab
of `slab_mm` around the mid-height of the body. Pickhardt et al. placed
a single axial oval region in the anterior body; this volumetric version
averages more voxels. Contrast phase and scanner calibration change HU
values; thresholds were derived on non-calibrated clinical CT.

## Usage

``` r
l1_trabecular_hu(
  img,
  mask,
  label = 20L,
  margin_mm = 3,
  slab_mm = 10,
  thresholds = c(160, 110),
  pixdim = NULL
)
```

## Arguments

- img:

  CT image in HU: `frx_image`, NIfTI path or array (with `pixdim`).

- mask:

  Vertebra label map on the same grid.

- label:

  Integer. Default 20 (L1 in VerSe labels).

- margin_mm:

  Erosion depth in mm. Default 3.

- slab_mm:

  Thickness of the slab in mm. Default 10.

- thresholds:

  Numeric vector of HU thresholds to flag (value at or below). Default
  `c(160, 110)`.

- pixdim:

  Voxel size in mm for plain arrays.

## Value

One-row tibble: `label`, `mean_hu`, `sd_hu`, `median_hu`, `n_voxels`,
`volume_ml` and one logical column per threshold (`le_160`, `le_110`).

## References

Pickhardt PJ, Pooler BD, Lauder T, del Rio AM, Bruce RJ, Binkley N
(2013). Opportunistic screening for osteoporosis using abdominal
computed tomography scans obtained for other indications. *Annals of
Internal Medicine* 158(8):588-595.
[doi:10.7326/0003-4819-158-8-201304160-00003](https://doi.org/10.7326/0003-4819-158-8-201304160-00003)

## Examples

``` r
l1_trabecular_hu(frx_example("spine_wedge"), frx_example("spine_wedge", "mask"))
#> # A tibble: 1 × 8
#>   label mean_hu sd_hu median_hu n_voxels volume_ml le_160 le_110
#>   <int>   <dbl> <dbl>     <dbl>    <int>     <dbl> <lgl>  <lgl> 
#> 1    20     140     0       140     9440      9.44 TRUE   FALSE 
```
