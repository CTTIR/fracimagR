# Callus Volume and Density on CT

Quantifies fracture callus around a long-bone fracture: voxels in the
callus attenuation range (`hu_range`) within `shell_mm` of the original
cortex and within `half_length_mm` of the fracture plane along the bone
axis. The cortex is either given as a mask or taken as voxels at or
above `cortex_hu`. The bone axis is the first principal axis of the
cortex; the fracture level is given (`fracture`, a world point on the
fracture plane) or found as the position along the axis with the fewest
cortex voxels. Endosteal callus inside the medullary canal is included
when it lies in the attenuation range. This is a generic definition used
in CT studies of healing (e.g. Nicholson et al. 2021 for the percentage
of bridged cortex); thresholds are not standardised and must be
reported.

## Usage

``` r
callus_volume(
  img,
  cortex = NULL,
  cortex_hu = 800,
  hu_range = c(150, 800),
  fracture = NULL,
  axis = NULL,
  shell_mm = 10,
  half_length_mm = 25,
  pixdim = NULL
)

callus_hu(img, mask, pixdim = NULL)
```

## Arguments

- img:

  CT image in HU: `frx_image`, NIfTI path or array (with `pixdim`).

- cortex:

  Optional cortex mask on the same grid.

- cortex_hu:

  HU level for the cortex when `cortex` is `NULL`. Default 800.

- hu_range:

  Callus attenuation range (HU). Default `c(150, 800)`.

- fracture:

  Optional world point (length 3) on the fracture plane.

- axis:

  Optional bone axis direction (length 3).

- shell_mm:

  Distance from the cortex (mm). Default 10.

- half_length_mm:

  Half-length of the zone along the axis (mm). Default 25.

- pixdim:

  Voxel size in mm for plain arrays.

- mask:

  For `callus_hu()`: a callus mask on the grid of `img`.

## Value

`callus_volume()`: one-row tibble (`volume_ml`, `mean_hu`, `sd_hu`,
`median_hu`, `hu_ml` (mean HU times mL), `n_voxels`, `fracture_x`,
`fracture_y`, `fracture_z`); attribute `mask` (the callus as a
`frx_image`). `callus_hu()`: the same summary columns.

## Details

`callus_hu()` summarises the attenuation inside any callus mask: mean,
standard deviation, median and the product of mean HU and volume (a
relative, uncalibrated measure of callus mineral).

## References

Nicholson JA, Fox B, Dhir R, Simpson AHRW, Robinson CM (2021). The
accuracy of computed tomography for clavicle non-union evaluation.
*Shoulder & Elbow* 13(2):195-204.
[doi:10.1177/1758573219884067](https://doi.org/10.1177/1758573219884067)

## See also

[`cortical_bridging()`](https://cttir.github.io/fracimagR/reference/cortical_bridging.md),
[`rust()`](https://cttir.github.io/fracimagR/reference/rust.md)

## Examples

``` r
ct <- frx_example("shaft_callus")
callus_volume(ct)
#> # A tibble: 1 × 9
#>   volume_ml mean_hu sd_hu median_hu hu_ml n_voxels fracture_x fracture_y
#>       <dbl>   <dbl> <dbl>     <dbl> <dbl>    <int>      <dbl>      <dbl>
#> 1      10.3     450     0       450  4644    10320          0          0
#> # ℹ 1 more variable: fracture_z <dbl>
frx_example_truth("measures")[16:17, ]
#> # A tibble: 2 × 5
#>   phantom      measure       value unit  note                                   
#>   <chr>        <chr>         <dbl> <chr> <chr>                                  
#> 1 shaft_callus callus_volume  10.3 mL    callus voxels; analytic value pi * (17…
#> 2 shaft_callus callus_hu     450   HU    mean HU of the callus                  
```
