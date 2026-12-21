# Kyphosis Angle from Vertebral Endplates

The sagittal Cobb angle between the superior endplate of the `upper`
vertebra and the inferior endplate of the `lower` vertebra, as
recommended for thoracolumbar fractures by Keynan et al. (2006). With
`upper` equal to `lower` it is the wedge angle of one vertebra. Each
endplate is the set of highest (or lowest) body voxels per column over
the central part of the body; a plane is fitted by least squares and its
sagittal slope is compared in a common frame (superior-inferior axis
from the centroid of `lower` to that of `upper`, or the frame of the
vertebra when both are the same). Positive values are kyphosis
(endplates converging anteriorly).

## Usage

``` r
kyphosis_angle(
  mask,
  upper,
  lower = upper,
  width_fraction = 0.6,
  body_fraction = 0.5,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- upper, lower:

  Integer labels of the upper and lower vertebra.

- width_fraction:

  Fraction of the body width used for the endplate fit (centred).
  Default 0.6.

- body_fraction:

  Columns lower than this fraction of the tallest column do not belong
  to the body. Default 0.5.

- pixdim:

  Voxel size in mm for a plain array.

## Value

A one-row tibble: `upper`, `lower`, `angle_deg`, the sagittal slopes of
both endplates in degrees and the root mean square residuals of the
plane fits (mm).

## References

Keynan O, Fisher CG, Vaccaro A, et al. (2006). Radiographic measurement
parameters in thoracolumbar fractures: a systematic review and consensus
statement of the Spine Trauma Study Group. *Spine* 31(5):E156-E165.
[doi:10.1097/01.brs.0000201261.94907.0d](https://doi.org/10.1097/01.brs.0000201261.94907.0d)

## Examples

``` r
m <- frx_example("spine_wedge", "mask")
kyphosis_angle(m, upper = 21, lower = 21)   # wedge angle of L2
#> # A tibble: 1 × 7
#>   upper lower angle_deg superior_slope_deg inferior_slope_deg superior_rms_mm
#>   <int> <int>     <dbl>              <dbl>              <dbl>           <dbl>
#> 1    21    21      17.7              -17.7           8.13e-16           0.282
#> # ℹ 1 more variable: inferior_rms_mm <dbl>
kyphosis_angle(m, upper = 20, lower = 22)   # L1 to L3
#> # A tibble: 1 × 7
#>   upper lower angle_deg superior_slope_deg inferior_slope_deg superior_rms_mm
#>   <int> <int>     <dbl>              <dbl>              <dbl>           <dbl>
#> 1    20    22  1.55e-15          -7.74e-16           7.74e-16        2.23e-15
#> # ℹ 1 more variable: inferior_rms_mm <dbl>
```
