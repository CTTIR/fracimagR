# Articular Surface Map

Projects the fragments onto a plane perpendicular to `up` and keeps, per
cell of that plane, the highest surface point along `up` and its label:
a height map of the joint surface, as seen from the joint. It is the
basis of
[`step_off()`](https://cttir.github.io/fracimagR/reference/step_off.md),
[`gap_area_3d()`](https://cttir.github.io/fracimagR/reference/gap_area_3d.md)
and
[`plot_articular_map()`](https://cttir.github.io/fracimagR/reference/plot_articular_map.md).
The plane axes `u` and `v` are orthogonal to `up` (in mm, from the world
origin). Cells follow the voxel grid exactly when `up` is along an image
axis; for oblique directions resample the image first or accept a cell
size of the largest voxel dimension.

## Usage

``` r
articular_map(
  mask,
  labels = NULL,
  up = c(0, 0, 1),
  cell_mm = NULL,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- labels:

  Labels to include. Default all.

- up:

  Numeric vector of length 3: the direction from the bone towards the
  joint (world RAS), for `surface = "articular"`. Default superior,
  `c(0, 0, 1)` (tibial plateau, distal radius on an upright view use
  another direction).

- cell_mm:

  Cell size in mm. Default: the voxel size across `up`.

- pixdim:

  Voxel size in mm for a plain array.

## Value

Tibble with one row per covered cell: `i`, `j` (cell indices), `u`, `v`
(cell centre, mm), `height` (mm along `up`), `label` and the world point
`x`, `y`, `z`. Attributes `cell_mm`, `up` and `axes`.

## Examples

``` r
map <- articular_map(frx_example("articular", "mask"))
head(map)
#> # A tibble: 6 × 9
#>       i     j     u     v height label     x     y     z
#>   <int> <int> <dbl> <dbl>  <dbl> <int> <dbl> <dbl> <dbl>
#> 1    -1    -1    -1    -1     27     3  -1.5  -1.5  26.5
#> 2    -1   -10    -1   -10     30     1  -1.5 -10.5  29.5
#> 3    -1   -11    -1   -11     30     1  -1.5 -11.5  29.5
#> 4    -1   -12    -1   -12     30     1  -1.5 -12.5  29.5
#> 5    -1   -13    -1   -13     30     1  -1.5 -13.5  29.5
#> 6    -1   -14    -1   -14     30     1  -1.5 -14.5  29.5
```
