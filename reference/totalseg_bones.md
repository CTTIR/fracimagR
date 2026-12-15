# Segment Bones with TotalSegmentator

Thin wrapper around TotalSegmentator (Wasserthal et al. 2023), run on a
CT in NIfTI format as a separate program. It is not needed by the rest
of the package and is found on the `PATH` after
`pip install TotalSegmentator` (see
[`check_tools()`](https://cttir.github.io/fracimagR/reference/check_tools.md)).

## Usage

``` r
totalseg_bones(
  input,
  task = c("total", "vertebrae_body", "appendicular_bones"),
  bones = c("spine", "pelvis", "femur", "upper_limb", "skull"),
  output_dir = NULL,
  output = NULL,
  device = "cpu",
  fast = FALSE,
  overwrite = FALSE,
  verbose = TRUE
)
```

## Arguments

- input:

  Character. Path to the CT (`.nii` or `.nii.gz`).

- task:

  Character. `"total"` (default), `"vertebrae_body"` or
  `"appendicular_bones"`.

- bones:

  Character. Bone groups for `task = "total"`: any of `"spine"`,
  `"pelvis"`, `"femur"`, `"upper_limb"`, `"skull"`. Default all.

- output_dir:

  Character. Output folder (`task = "total"`). Default:
  `<input>_totalseg_bones` next to the input.

- output:

  Character. Output label map for the other tasks. Default:
  `<input>_totalseg_<task>.nii.gz` next to the input.

- device:

  Character. `"cpu"`, `"gpu"` or `"gpu:X"`.

- fast:

  Logical. Use TotalSegmentator's faster 3 mm model (`task = "total"`
  only). Default `FALSE`.

- overwrite:

  Logical. Run again even if the output exists. Default `FALSE`.

- verbose:

  Logical. Print the command and the tool's output. Default `TRUE`.

## Value

`task = "total"`: path of the output folder with attribute `files` (one
mask per structure). Other tasks: path of the label map. `NA` with a
warning if the tool fails.

## Details

- `task = "total"` runs the openly licensed `total` task restricted
  (`--roi_subset`) to the bones chosen in `bones`: cervical, thoracic
  and lumbar vertebrae and S1, sacrum, hip bones, femora, humeri,
  scapulae, clavicles and skull. One mask file per structure is written.
  Ribs and sternum are covered by the sibling package thoraximagR.

- `task = "vertebrae_body"` segments the vertebral bodies (without the
  posterior elements), useful for
  [`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md);
  written as one label map.

- `task = "appendicular_bones"` segments bones of the limbs (patella,
  tibia, fibula, tarsal, metatarsal and hand bones). **This task needs a
  TotalSegmentator licence** (free for non-commercial use on request);
  the wrapper warns when no licence number is configured. Check the
  TotalSegmentator documentation for the current licence of each task.

Outputs are written next to the input unless a folder or file is given.
An existing output made from the same input and arguments is reused,
unless `overwrite = TRUE`; a receipt with checksums records what was
run. Automatic masks are a starting point: TotalSegmentator was trained
mostly on intact bones and labels a fractured bone as one structure, so
fragments are separated afterwards with
[`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md).

## References

Wasserthal J, Breit HC, Meyer MT, et al. (2023). TotalSegmentator:
robust segmentation of 104 anatomic structures in CT images. *Radiology:
Artificial Intelligence* 5(5):e230024.
[doi:10.1148/ryai.230024](https://doi.org/10.1148/ryai.230024)

## See also

[`totalseg_bone_rois()`](https://cttir.github.io/fracimagR/reference/totalseg_bone_rois.md),
[`nnunet_predict()`](https://cttir.github.io/fracimagR/reference/nnunet_predict.md),
[`check_tools()`](https://cttir.github.io/fracimagR/reference/check_tools.md)

## Examples

``` r
totalseg_bone_rois("pelvis")
#> [1] "sacrum"    "hip_left"  "hip_right"
if (FALSE) { # \dontrun{
out <- totalseg_bones("pelvis_ct.nii.gz", bones = c("pelvis", "spine"))
attr(out, "files")
totalseg_bones("spine_ct.nii.gz", task = "vertebrae_body")
} # }
```
