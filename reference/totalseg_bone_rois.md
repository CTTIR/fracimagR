# TotalSegmentator Bone Structure Names

The structure names of TotalSegmentator's `total` task that
[`totalseg_bones()`](https://cttir.github.io/fracimagR/reference/totalseg_bones.md)
requests for each bone group.

## Usage

``` r
totalseg_bone_rois(
  bones = c("spine", "pelvis", "femur", "upper_limb", "skull")
)
```

## Arguments

- bones:

  Character. Bone groups: any of `"spine"`, `"pelvis"`, `"femur"`,
  `"upper_limb"`, `"skull"`.

## Value

Character vector of structure names (file stems).

## Examples

``` r
totalseg_bone_rois(c("pelvis", "femur"))
#> [1] "sacrum"      "hip_left"    "hip_right"   "femur_left"  "femur_right"
```
