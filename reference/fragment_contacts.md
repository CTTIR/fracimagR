# Contacts Between Fragments

For every pair of labels, the smallest gap between their voxelised
surfaces and the area over which they touch. The gap between two voxels
is the distance of their centres minus one voxel size in that direction
(the largest of the direction components times the voxel size), so that
face-neighbouring voxels have a gap of 0 and two fragments separated by
two empty voxels along x have a gap of two voxel widths. The contact
area counts the voxel faces shared by the two labels (gap 0).

## Usage

``` r
fragment_contacts(mask, labels = NULL, max_gap_mm = 5, pixdim = NULL)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- labels:

  Optional label numbers; default all.

- max_gap_mm:

  Pairs whose smallest gap is larger are left out. Default 5.

- pixdim:

  Voxel size in mm for a plain array.

## Value

Tibble with one row per pair: `label_a`, `label_b`, `gap_mm` (smallest
gap), `contact_mm2` (shared face area) and `n_close` (surface voxels of
`a` within `max_gap_mm` of `b`).

## Examples

``` r
fragment_contacts(frx_example("articular", "mask"))
#> # A tibble: 2 × 5
#>   label_a label_b gap_mm contact_mm2 n_close
#>     <int>   <int>  <dbl>       <dbl>   <int>
#> 1       1       2      2           0    1608
#> 2       1       3      0        1620    2896
```
