# Label Bone Fragments

Splits a bone mask into fragments: a morphological opening with a ball
of `opening_mm` breaks thin bridges across fracture lines (and
partial-volume contact), 3D connected components are labelled,
components smaller than `min_ml` are dropped, and the voxels removed by
the opening are given back to the nearest fragment within twice the
opening radius, so that volumes are preserved. Fragments are numbered by
decreasing volume.

## Usage

``` r
label_fragments(
  x,
  type = c("auto", "ct", "mask"),
  threshold = 200,
  high = NULL,
  fill = "slice",
  opening_mm = 1,
  min_ml = 0.5,
  connectivity = 6L,
  region = NULL,
  offset = 10L,
  pixdim = NULL
)
```

## Arguments

- x:

  A CT image in HU or a binary bone mask: `frx_image`, NIfTI path or
  array (with `pixdim`).

- type:

  Character. `"auto"` (default: a CT if any value is above 1), `"ct"` or
  `"mask"`.

- threshold, high, fill:

  Passed to
  [`bone_mask_hu()`](https://cttir.github.io/fracimagR/reference/bone_mask_hu.md)
  when `x` is a CT.

- opening_mm:

  Radius of the opening ball in mm. Default 1; 0 skips the opening.

- min_ml:

  Minimum fragment volume in mL. Default 0.5.

- connectivity:

  6, 18 or 26 (default 6, which separates fragments touching only by an
  edge or a corner).

- region:

  Optional label map of whole bones on the same grid.

- offset:

  Label offset between regions. Default 10.

- pixdim:

  Voxel size in mm for a plain array.

## Value

A `frx_image` with fragment labels (0 background). The attribute
`fragments` is a tibble with `label`, `region` and `volume_ml`.

## Details

With `region` (a label map of whole bones, e.g. sacrum, left and right
hip bone from TotalSegmentator or from a reference segmentation),
fragments are labelled within each bone separately and numbered
`offset * (k - 1) + rank`, where `k` is the position of the bone among
the sorted region labels. With three regions (sacrum, left hip, right
hip) and `offset = 10` this reproduces the PENGWIN 2024 convention
(1-10, 11-20, 21-30; see
[`pengwin_labels()`](https://cttir.github.io/fracimagR/reference/pengwin_labels.md)).

The opening radius, the HU threshold (when `x` is a CT) and the minimum
volume are tuning choices; `validation/v3-pengwin-fragments.R` in the
package source tunes them on the PENGWIN 2024 training data.

## References

Sang Y, Liu Y, Yibulayimu S, et al. (2026). Benchmark of segmentation
techniques for pelvic fracture in CT and X-ray: summary of the PENGWIN
2024 challenge. *IEEE Transactions on Medical Imaging* 45(5):2212-2228.
[doi:10.1109/TMI.2025.3650126](https://doi.org/10.1109/TMI.2025.3650126)

## See also

[`fragment_table()`](https://cttir.github.io/fracimagR/reference/fragment_table.md),
[`instance_agreement()`](https://cttir.github.io/fracimagR/reference/instance_agreement.md)

## Examples

``` r
ct <- frx_example("pelvis_apc")
frag <- label_fragments(ct, threshold = 200, opening_mm = 0)
attr(frag, "fragments")
#> # A tibble: 4 × 3
#>   label region volume_ml
#>   <int>  <int>     <dbl>
#> 1     1     NA     509. 
#> 2     2     NA     147  
#> 3     3     NA     124. 
#> 4     4     NA      22.3
```
