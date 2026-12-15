# Fracture Gap Between Two Fragments

Measures the gap between the facing fracture surfaces of two fragments.
For every surface voxel of fragment `a` the nearest surface voxel of
fragment `b` is found; the gap is their distance minus one voxel size in
that direction (the largest direction component times the voxel size; 0
for touching voxels). On oblique surfaces the voxel staircase makes this
accurate to about half a voxel. Only voxels that face `b` count: their
outward surface normal lies within `max_angle` degrees of the direction
to `b` and the gap is at most `max_mm`. The median gap describes a
distraction, the maximum the widest point (the maximal gap used to judge
articular reduction, Verbeek et al. 2017).

## Usage

``` r
fracture_gap(
  mask,
  a,
  b,
  surface = c("3d", "articular"),
  up = c(0, 0, 1),
  max_mm = 10,
  max_angle = 60,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- a, b:

  Labels of the two fragments.

- surface:

  Character. `"3d"` (default) or `"articular"`.

- up:

  Numeric vector of length 3: the direction from the bone towards the
  joint (world RAS), for `surface = "articular"`. Default superior,
  `c(0, 0, 1)` (tibial plateau, distal radius on an upright view use
  another direction).

- max_mm:

  Largest gap considered (mm). Default 10.

- max_angle:

  Largest angle (degrees) between the surface normal and the direction
  to the other fragment. Default 60.

- pixdim:

  Voxel size in mm for a plain array.

## Value

One-row tibble: `a`, `b`, `n_points`, `gap_min_mm`, `gap_median_mm`,
`gap_mean_mm`, `gap_max_mm`. The attribute `points` holds the facing
points (`x`, `y`, `z`, `gap_mm`) for maps.

## Details

With `surface = "articular"`, the gap is measured on the articular
surface only: both fragments are projected along `up` (see
[`articular_map()`](https://cttir.github.io/fracimagR/reference/articular_map.md))
and, for every edge cell of `a` on the surface, the distance to the
nearest surface cell of `b` minus one cell is taken. This is the 2D gap
seen on the joint surface.

## References

Verbeek DO, van der List JP, Villa JC, Wellman DS, Helfet DL (2017).
Postoperative CT is superior for acetabular fracture reduction
assessment and reliably predicts hip survivorship. *Journal of Bone and
Joint Surgery (American)* 99(20):1745-1752.
[doi:10.2106/JBJS.16.01446](https://doi.org/10.2106/JBJS.16.01446)

## See also

[`step_off()`](https://cttir.github.io/fracimagR/reference/step_off.md),
[`gap_area_3d()`](https://cttir.github.io/fracimagR/reference/gap_area_3d.md),
[`fragment_contacts()`](https://cttir.github.io/fracimagR/reference/fragment_contacts.md)

## Examples

``` r
m <- frx_example("articular", "mask")
fracture_gap(m, 1, 2)
#> # A tibble: 1 × 7
#>       a     b n_points gap_min_mm gap_median_mm gap_mean_mm gap_max_mm
#>   <int> <int>    <int>      <dbl>         <dbl>       <dbl>      <dbl>
#> 1     1     2     1200          2             2           2          2
fracture_gap(m, 1, 2, surface = "articular")
#> # A tibble: 1 × 7
#>       a     b n_points gap_min_mm gap_median_mm gap_mean_mm gap_max_mm
#>   <int> <int>    <int>      <dbl>         <dbl>       <dbl>      <dbl>
#> 1     1     2       40          2             2           2          2
fracture_gap(frx_example("femoral_neck", "mask"), 1, 2)
#> # A tibble: 1 × 7
#>       a     b n_points gap_min_mm gap_median_mm gap_mean_mm gap_max_mm
#>   <int> <int>    <int>      <dbl>         <dbl>       <dbl>      <dbl>
#> 1     1     2      467       2.77          2.77        3.02       9.88
```
