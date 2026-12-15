# Surface Points of Fragments

World coordinates (RAS mm) of the surface voxels (or all voxels) of one
or more labels, for registration and plotting. Large sets are thinned to
`max_points` by a reproducible regular subsample.

## Usage

``` r
fragment_points(
  mask,
  labels,
  surface = TRUE,
  max_points = 20000,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- labels:

  Labels to include (their union).

- surface:

  Logical. Surface voxels only (default) or all voxels.

- max_points:

  Maximum number of points. Default 20000.

- pixdim:

  Voxel size in mm for a plain array.

## Value

A numeric matrix with columns `x`, `y`, `z`.

## Examples

``` r
p <- fragment_points(frx_example("pelvis_apc", "mask"), labels = 21)
dim(p)
#> [1] 6901    3
```
