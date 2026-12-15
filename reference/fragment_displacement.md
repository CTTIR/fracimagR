# Displacement of a Fragment Against a Template

The rigid displacement of a fragment (or a hemipelvis) relative to a
template of its intact position: by default the mirrored contralateral
side
([`mirror_contralateral()`](https://cttir.github.io/fracimagR/reference/mirror_contralateral.md)).
The fragment surface is registered to the template
([`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md));
the inverse of the fitted transform is the displacement from the intact
to the current position. Reported are the rotation angle and axis, the
rotations about the world axes (x right-left, y anterior-posterior, z
superior-inferior; rotation matrix factorised as Rz Ry Rx) and the
translation of the fragment centroid.

## Usage

``` r
fragment_displacement(
  mask,
  moving,
  reference,
  mirror = TRUE,
  midline = NULL,
  max_points = 20000,
  ...,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- moving:

  Labels of the displaced fragment.

- reference:

  Labels of the template (the intact contralateral side when
  `mirror = TRUE`).

- mirror:

  Logical. Mirror the reference across the mid-sagittal plane. Default
  `TRUE`.

- midline:

  Labels defining the mirror plane (see
  [`mirror_contralateral()`](https://cttir.github.io/fracimagR/reference/mirror_contralateral.md)).

- max_points:

  Points per surface. Default 20000.

- ...:

  Passed to
  [`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md).

- pixdim:

  Voxel size in mm for a plain array.

## Value

One-row tibble: `rotation_deg`, `axis_x`, `axis_y`, `axis_z`,
`rot_x_deg`, `rot_y_deg`, `rot_z_deg`, `translation_mm`, `dx`, `dy`,
`dz` (centroid shift from template to current position), `rmse_mm`,
`converged`. Attribute `registration`: the
[`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md)
fit.

## References

Besl PJ, McKay ND (1992). A method for registration of 3-D shapes. *IEEE
Transactions on Pattern Analysis and Machine Intelligence*
14(2):239-256.
[doi:10.1109/34.121791](https://doi.org/10.1109/34.121791)

## Examples

``` r
m <- frx_example("pelvis_apc", "mask")
fragment_displacement(m, moving = 21, reference = c(11, 12), midline = 1)
#> # A tibble: 1 × 13
#>   rotation_deg   axis_x axis_y axis_z rot_x_deg rot_y_deg rot_z_deg
#>          <dbl>    <dbl>  <dbl>  <dbl>     <dbl>     <dbl>     <dbl>
#> 1         11.9 -0.00868 0.0113 -1.000    -0.117     0.122     -11.9
#> # ℹ 6 more variables: translation_mm <dbl>, dx <dbl>, dy <dbl>, dz <dbl>,
#> #   rmse_mm <dbl>, converged <lgl>
frx_example_truth("measures")[5:6, ]
#> # A tibble: 2 × 5
#>   phantom    measure                  value unit   note                         
#>   <chr>      <chr>                    <dbl> <chr>  <chr>                        
#> 1 pelvis_apc right_hip_rotation        12   degree external rotation about a ve…
#> 2 pelvis_apc right_hip_centroid_shift  15.1 mm     centroid of the intact right…
```
