# Mirror a Structure Across the Mid-Sagittal Plane

Reflects points (or the surface of labelled structures) across a
sagittal plane, to use the intact contralateral side as the template of
the injured side, as in contralateral-template planning of pelvic and
long-bone fractures. The plane is `x = x0` in world coordinates (or a
general plane through `point` with `normal`); by default `x0` is the
centroid x of the `midline` labels (for the pelvis the sacrum, label 1
in the PENGWIN scheme). Patient asymmetry and an oblique midline limit
the accuracy; register the mirrored template afterwards
([`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md)).

## Usage

``` r
mirror_contralateral(
  x,
  labels = NULL,
  midline = NULL,
  point = NULL,
  normal = c(1, 0, 0),
  surface = TRUE,
  max_points = 20000,
  pixdim = NULL
)
```

## Arguments

- x:

  A label map (`frx_image`, path or array) or a point matrix with 3
  columns.

- labels:

  Labels to mirror when `x` is a label map.

- midline:

  Labels whose centroid defines the plane (label maps only).

- point, normal:

  Optional plane: a point and a normal (world RAS). Default normal
  `c(1, 0, 0)`.

- surface, max_points:

  Passed to
  [`fragment_points()`](https://cttir.github.io/fracimagR/reference/fragment_points.md).

- pixdim:

  Voxel size in mm for a plain array.

## Value

A point matrix (`x`, `y`, `z`) with the mirrored points and the
attributes `point` and `normal` of the plane.

## Examples

``` r
m <- frx_example("pelvis_apc", "mask")
left_mirrored <- mirror_contralateral(m, labels = c(11, 12), midline = 1)
range(left_mirrored[, "x"])
#> [1]   3 123
```
