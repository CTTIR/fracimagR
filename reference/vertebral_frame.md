# Local Frame of a Vertebra

Builds an orthonormal frame for a vertebra in a label map: the
superior-inferior axis follows the spine through the centroids of the
neighbouring vertebrae (above and below in VerSe order, see
[`verse_labels()`](https://cttir.github.io/fracimagR/reference/verse_labels.md)),
or the world superior direction when there is no neighbour; the anterior
axis is the world anterior direction made orthogonal to it; the right
axis completes the right-handed frame. The frame turns with the
curvature of the spine in the sagittal and coronal planes; axial
rotation of the vertebra is assumed to be small.

## Usage

``` r
vertebral_frame(mask, label, neighbours = NULL, si = NULL, pixdim = NULL)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- label:

  Integer. The vertebra.

- neighbours:

  Integer vector of length 2: the labels of the vertebrae above and
  below (`NA` when absent). Default from the VerSe order.

- si:

  Optional numeric vector of length 3: a superior direction in world
  coordinates, used instead of the neighbours.

- pixdim:

  Voxel size in mm for a plain array.

## Value

A list with `centre` (centroid, world mm), `si`, `ap` and `lr` (unit
vectors in RAS world coordinates) and `neighbours`.

## See also

[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)

## Examples

``` r
m <- frx_example("spine_wedge", "mask")
vertebral_frame(m, 21)
#> $centre
#> [1]  0.000000  4.215744 45.508195
#> 
#> $si
#> [1] 0 0 1
#> 
#> $ap
#> [1] 0 1 0
#> 
#> $lr
#> [1] 1 0 0
#> 
#> $neighbours
#> [1] 20 22
#> 
```
