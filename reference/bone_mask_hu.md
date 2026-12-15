# Bone Mask from CT Attenuation

Segments bone in a CT by thresholding Hounsfield units. Voxels at or
above `threshold` are bone; with `high` set, only connected parts that
contain at least one voxel at or above `high` are kept (hysteresis),
which drops dense soft tissue and contrast-filled vessels that are not
attached to cortex. Holes (marrow, low-density trabecular bone) are
filled slice by slice along the array axis closest to the world superior
direction, or in 3D, and parts smaller than `min_ml` are removed.
Thresholds between about 150 and 250 HU are common for cortical plus
trabecular bone; they are a choice and depend on the scanner, the
reconstruction kernel and bone density (osteoporotic trabecular bone may
lie below them, hence the hole filling).

## Usage

``` r
bone_mask_hu(
  img,
  threshold = 200,
  high = NULL,
  fill = c("slice", "3d", "none"),
  min_ml = 0.1,
  roi = NULL,
  pixdim = NULL
)
```

## Arguments

- img:

  CT image in HU: `frx_image`, NIfTI path or array (with `pixdim`).

- threshold:

  Lower HU limit for bone. Default 200.

- high:

  Optional HU seed level for hysteresis (e.g. 400). Default `NULL` (no
  hysteresis).

- fill:

  Character. `"slice"` (default), `"3d"` or `"none"`.

- min_ml:

  Parts smaller than this (mL) are removed. Default 0.1.

- roi:

  Optional mask on the same grid; bone outside it is removed (e.g. a
  TotalSegmentator bone mask as a prior).

- pixdim:

  Voxel size in mm for a plain array.

## Value

A `frx_image` with 1 for bone and 0 elsewhere.

## See also

[`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md)

## Examples

``` r
ct <- frx_example("pelvis_apc")
bone <- bone_mask_hu(ct, threshold = 200)
sum(bone$data)
#> [1] 100286
```
