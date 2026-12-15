# Fragment Descriptors

Size, position, shape and density of each labelled fragment: volume,
centroid (world mm), the lengths of the principal axes (equivalent
ellipsoid diameters, `2 * sqrt(5) * sd` along each principal axis), the
direction of the longest axis, the voxel-face surface area (exact for
the voxelised object; it overestimates the area of a smooth surface by
up to about 50 % on oblique faces), and the mean HU when a CT is given.

## Usage

``` r
fragment_table(mask, img = NULL, labels = NULL, names = NULL, pixdim = NULL)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- img:

  Optional CT on the same grid.

- labels:

  Optional label numbers; default all.

- names:

  Optional tibble with `label` and `name` (e.g.
  [`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md))
  to name the fragments.

- pixdim:

  Voxel size in mm for a plain array.

## Value

Tibble with one row per label: `label`, `name`, `n_voxels`, `volume_ml`,
`x`, `y`, `z`, `axis1_mm`, `axis2_mm`, `axis3_mm`, `axis1_x`, `axis1_y`,
`axis1_z`, `surface_mm2` and `mean_hu`.

## Examples

``` r
fragment_table(frx_example("articular", "mask"), frx_example("articular"),
               names = frx_labels())
#> # A tibble: 3 × 15
#>   label name     n_voxels volume_ml     x     y     z axis1_mm axis2_mm axis3_mm
#>   <int> <chr>       <int>     <dbl> <dbl> <dbl> <dbl>    <dbl>    <dbl>    <dbl>
#> 1     1 fragmen…    41280     41.3  -11.1     0  15       55.0     53.5     38.7
#> 2     2 fragmen…    21600     21.6   21       0  15       51.6     38.7     23.2
#> 3     3 fragmen…     6048      6.05  -3       0  13.5     34.8     20.6     18.0
#> # ℹ 5 more variables: axis1_x <dbl>, axis1_y <dbl>, axis1_z <dbl>,
#> #   surface_mm2 <dbl>, mean_hu <dbl>
```
