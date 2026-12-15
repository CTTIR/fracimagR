# Articular Gap Area

The area of the joint surface not covered by any fragment, inside the
outline of the joint surface: a planar version of the 3D gap area of
Meesters et al. (2019) (acetabulum), Assink et al. (2023) (tibial
plateau) and Roelofs et al. (2022) (distal radius). The fragments are
projected along `up`
([`articular_map()`](https://cttir.github.io/fracimagR/reference/articular_map.md));
the outline is the covered area closed morphologically with a disc of
`close_mm`; the gap area is the outline minus the covered cells. The
closing radius must exceed half the widest gap and should be reported.
Strongly curved surfaces (the acetabular dome) are flattened by the
projection, which underestimates their area.

## Usage

``` r
gap_area_3d(
  mask,
  labels = NULL,
  up = c(0, 0, 1),
  cell_mm = NULL,
  close_mm = 5,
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

- close_mm:

  Closing radius in mm. Default 5.

- pixdim:

  Voxel size in mm for a plain array.

## Value

One-row tibble: `gap_area_mm2`, `surface_area_mm2` (outline) and
`gap_fraction`. Attribute `cells`: the gap cells (`u`, `v`).

## References

Meesters AML, Kraeima J, Banierink H, et al. (2019). Introduction of a
three-dimensional computed tomography measurement method for acetabular
fractures. *PLoS One* 14(6):e0218612.
[doi:10.1371/journal.pone.0218612](https://doi.org/10.1371/journal.pone.0218612)

Assink N, Kraeima J, Meesters AML, et al. (2023). 3D assessment of
initial fracture displacement of tibial plateau fractures is predictive
for risk on conversion to total knee arthroplasty at long-term
follow-up. *European Journal of Trauma and Emergency Surgery*
49(2):867-874.
[doi:10.1007/s00068-022-02139-y](https://doi.org/10.1007/s00068-022-02139-y)

Roelofs LJM, Meesters AML, Assink N, et al. (2022). A new quantitative
3D gap area measurement of fracture displacement of intra-articular
distal radius fractures: reliability and clinical applicability. *PLoS
One* 17(9):e0275206.
[doi:10.1371/journal.pone.0275206](https://doi.org/10.1371/journal.pone.0275206)

## Examples

``` r
gap_area_3d(frx_example("articular", "mask"))
#> # A tibble: 1 × 3
#>   gap_area_mm2 surface_area_mm2 gap_fraction
#>          <dbl>            <dbl>        <dbl>
#> 1           76             2396       0.0317
```
