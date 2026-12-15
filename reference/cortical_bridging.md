# Cortical Bridging Across a Fracture

Tests, in angular sectors around the bone axis, whether bone (cortex or
callus) continues across the fracture: a sector is bridged when every
slab of one voxel thickness along the axis within `zone_mm` of the
fracture plane contains bone in that sector. With four sectors centred
on the anterior, right, posterior and left directions the count of
bridged sectors corresponds to the cortices of the radiographic union
scores
([`rust()`](https://cttir.github.io/fracimagR/reference/rust.md)); there
is no standard CT definition, and the percentage of bridged cortex (e.g.
Nicholson et al. 2021) depends on these choices.

## Usage

``` r
cortical_bridging(
  img,
  bone = NULL,
  bone_hu = 150,
  cortex = NULL,
  cortex_hu = 800,
  fracture = NULL,
  axis = NULL,
  n_sectors = 4L,
  zone_mm = 5,
  r_max = NULL,
  pixdim = NULL
)
```

## Arguments

- img:

  CT image in HU: `frx_image`, NIfTI path or array (with `pixdim`).

- bone:

  Optional bone mask (cortex plus callus) on the grid of `img`.

- bone_hu:

  HU level for bone when `bone` is `NULL`. Default 150.

- cortex:

  Optional cortex mask on the same grid.

- cortex_hu:

  HU level for the cortex when `cortex` is `NULL`. Default 800.

- fracture:

  Optional world point (length 3) on the fracture plane.

- axis:

  Optional bone axis direction (length 3).

- n_sectors:

  Number of sectors. Default 4.

- zone_mm:

  Half-width of the zone around the fracture plane (mm). Default 5.

- r_max:

  Optional largest distance from the axis (mm), to exclude neighbouring
  bones.

- pixdim:

  Voxel size in mm for plain arrays.

## Value

Tibble with one row per sector: `sector`, `centre_deg` (0 anterior, 90
right), `name` (for 4 sectors), `bridged`, `min_voxels` (fewest bone
voxels in a slab). Attributes `bridged_fraction` and `n_bridged`.

## References

Nicholson JA, Fox B, Dhir R, Simpson AHRW, Robinson CM (2021). The
accuracy of computed tomography for clavicle non-union evaluation.
*Shoulder & Elbow* 13(2):195-204.
[doi:10.1177/1758573219884067](https://doi.org/10.1177/1758573219884067)

## Examples

``` r
b <- cortical_bridging(frx_example("shaft_callus"))
b
#> # A tibble: 4 × 5
#>   sector centre_deg name      bridged min_voxels
#>    <int>      <dbl> <chr>     <lgl>        <int>
#> 1      1          0 anterior  TRUE           116
#> 2      2         90 right     TRUE           116
#> 3      3        180 posterior FALSE            0
#> 4      4        270 left      TRUE           112
attr(b, "bridged_fraction")
#> [1] 0.75
```
