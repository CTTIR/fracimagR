# Fracture Plane Between Two Fragments

Fits a plane to the facing fracture surfaces of two fragments (surface
voxels of each within `max_mm` of the other) by principal component
analysis, and reports its orientation. For a femoral neck fracture the
coronal trace of the plane gives the Pauwels angle: the angle between
the fracture line and the horizontal (the world right-left axis), or,
with `shaft_axis`, between the fracture line and the perpendicular to
the femoral shaft in the coronal plane (see
[`pauwels()`](https://cttir.github.io/fracimagR/reference/pauwels.md)
for the two conventions).

## Usage

``` r
fracture_plane(mask, a, b, max_mm = 5, shaft_axis = NULL, pixdim = NULL)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- a, b:

  Labels of the two fragments.

- max_mm:

  Largest gap considered (mm). Default 10.

- shaft_axis:

  Optional vector of length 3: direction of the femoral shaft (world
  RAS).

- pixdim:

  Voxel size in mm for a plain array.

## Value

One-row tibble: `a`, `b`, `n_points`, the plane normal `nx`, `ny`, `nz`,
the centre `x`, `y`, `z`, `rms_mm` (out-of-plane spread) and
`coronal_angle_deg` (angle of the coronal trace to the horizontal),
`shaft_angle_deg` (to the shaft perpendicular, `NA` without
`shaft_axis`).

## Examples

``` r
fracture_plane(frx_example("femoral_neck", "mask"), 1, 2)
#> # A tibble: 1 × 12
#>       a     b n_points    nx    ny    nz     x     y     z rms_mm
#>   <int> <int>    <int> <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>  <dbl>
#> 1     1     2     1210 0.843     0 0.539  47.1     0 -1.85   2.21
#> # ℹ 2 more variables: coronal_angle_deg <dbl>, shaft_angle_deg <dbl>
```
