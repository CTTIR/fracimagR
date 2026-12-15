# Volumes per Label

Counts the voxels of each label (bone, fragment, vertebra) and converts
them to millilitres with the voxel volume of the image (the determinant
of its voxel-to-world matrix, so anisotropic and oblique voxels are
handled). For each class it also reports the number of separate parts
(connected components) and the volume of the largest one.

## Usage

``` r
label_volumes(
  mask,
  labels = frx_labels("fracimagR"),
  pixdim = NULL,
  min_voxels = 1L,
  connectivity = 26L,
  components = TRUE
)
```

## Arguments

- mask:

  A label map: a `frx_image`, a NIfTI path, or an integer array (then
  `pixdim` is needed). 0 is background.

- labels:

  Tibble with columns `label` and `name`, e.g. from
  [`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md).
  Default `frx_labels("fracimagR")`.

- pixdim:

  Numeric vector of length 3 (mm). Only for a plain array.

- min_voxels:

  Integer. Components smaller than this are not counted as parts (their
  voxels still count towards the volume). Default 1.

- connectivity:

  Integer. 26 (default), 18 or 6; see
  [`label_components()`](https://cttir.github.io/fracimagR/reference/label_components.md).

- components:

  Logical. Count connected components (default `TRUE`). Set `FALSE` for
  fast volume-only cohort analysis; component columns are then `NA`,
  while voxel counts and volumes remain exact.

## Value

Tibble with one row per class: `label`, `name`, `n_voxels`, `volume_ml`,
`n_components` and `largest_ml`.

## Details

Every class of `labels` appears in the result, with volume 0 if it is
absent. Values in the mask that are not in `labels` are reported with a
message and `name = NA`.

## Examples

``` r
mask <- array(0L, c(40, 40, 10))
mask[5:14, 5:14, 2:6] <- 1L   # one fragment
mask[25:30, 25:30, 2:3] <- 3L # a third label in two parts
mask[25:30, 25:30, 8:9] <- 3L
label_volumes(mask, pixdim = c(0.5, 0.5, 5))
#> # A tibble: 4 × 6
#>   label name       n_voxels volume_ml n_components largest_ml
#>   <int> <chr>         <int>     <dbl>        <int>      <dbl>
#> 1     1 fragment 1      500     0.625            1      0.625
#> 2     2 fragment 2        0     0                0      0    
#> 3     3 fragment 3      144     0.18             2      0.09 
#> 4     4 callus            0     0                0      0    
```
