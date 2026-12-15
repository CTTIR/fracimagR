# Spinal Canal Compromise

The percentage narrowing of the spinal canal at an injured level
compared with the mean of the adjacent levels, as defined in the
consensus of Keynan et al. (2006):
`100 * (1 - A_injured / mean(A_adjacent))`. Canal areas are measured per
axial slice (array slices along the axis closest to the world superior
direction): either from a canal mask (`canal`, for example a manual
segmentation or TotalSegmentator's `spinal_cord` as a proxy) within the
slice range of each vertebra, or, without one, as the area enclosed by
the vertebra in each slice (holes of the vertebra label, where the
posterior arch closes the canal). At the adjacent levels the largest
hole of a slice is the canal; at the injured level the hole whose centre
lies nearest (within 10 mm) to the canal centre of the adjacent levels,
so that other enclosed regions, such as a depressed endplate seen as a
ring, are not counted. The injured level takes the smallest slice area
(the level of maximal compromise), adjacent levels the median.

## Usage

``` r
canal_compromise(mask, level, adjacent = NULL, canal = NULL, pixdim = NULL)
```

## Arguments

- mask:

  Label map: `frx_image`, NIfTI path or array (with `pixdim`).

- level:

  Integer. Label of the injured vertebra.

- adjacent:

  Integer labels of the reference vertebrae. Default: the VerSe
  neighbours present in the mask.

- canal:

  Optional canal mask on the same grid.

- pixdim:

  Voxel size in mm for a plain array.

## Value

A tibble with one row per vertebra (`label`, `role`, `canal_area_mm2`,
`n_slices`) and the attribute `compromise_pct`; the injured row also
carries `compromise_pct`.

## References

Keynan O, Fisher CG, Vaccaro A, et al. (2006). Radiographic measurement
parameters in thoracolumbar fractures: a systematic review and consensus
statement of the Spine Trauma Study Group. *Spine* 31(5):E156-E165.
[doi:10.1097/01.brs.0000201261.94907.0d](https://doi.org/10.1097/01.brs.0000201261.94907.0d)

## Examples

``` r
canal_compromise(frx_example("spine_burst", "mask"), level = 21)
#> # A tibble: 3 × 5
#>   label role     canal_area_mm2 n_slices compromise_pct
#>   <int> <chr>             <dbl>    <int>          <dbl>
#> 1    21 injured             208       18           24.6
#> 2    20 adjacent            276       18           NA  
#> 3    22 adjacent            276       18           NA  
```
