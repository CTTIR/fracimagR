# Optional Python Packages

fracimagR runs completely in R. Some steps can optionally use Python
software instead, which is never required and is only called as a
separate process (no embedded Python). This table lists the Python
packages fracimagR connects to, and further packages that are relevant
for fracture image analysis in Python, with what they are for. Licences
differ: Ultralytics is AGPL-3.0 and some TotalSegmentator tasks
(`appendicular_bones`) need a licence; fracimagR only calls them as
separate programs.

## Usage

``` r
frx_python(check = FALSE, python = Sys.getenv("PYTHON_BIN", "python3"))
```

## Arguments

- check:

  Logical. Test which packages can be imported (starts Python once per
  package). Default `FALSE`.

- python:

  Character. Python executable.

## Value

Tibble with `package` (pip name), `module` (import name), `purpose`,
`fracimagR` (the fracimagR functions that use it, or
`"reference only"`), `r_alternative` (what does the job in R), `url`
and, with `check = TRUE`, `installed`.

## Details

Python is found through the `PYTHON_BIN` environment variable (default
`python3`), e.g. a virtual environment:
`Sys.setenv(PYTHON_BIN = "~/venvs/imaging/bin/python")`. Command-line
tools installed with pip (`TotalSegmentator`, `nnUNetv2_predict`,
`yolo`) are found on the `PATH`.

## See also

[`frx_tools()`](https://cttir.github.io/fracimagR/reference/check_tools.md)

## Examples

``` r
frx_python()[, c("package", "fracimagR", "r_alternative")]
#> # A tibble: 8 × 3
#>   package          fracimagR                                       r_alternative
#>   <chr>            <chr>                                           <chr>        
#> 1 pydicom          "extract_dicom_metadata(engine = \"pydicom\"),… read_dicom_h…
#> 2 TotalSegmentator "totalseg_bones(), check_totalseg()"            bone_mask_hu…
#> 3 nnunetv2         "nnunet_predict(), check_nnunet()"              label_fragme…
#> 4 ultralytics      "yolo_detect(), check_yolo()"                   detection_me…
#> 5 nibabel          "reference only"                                read_image()…
#> 6 SimpleITK        "reference only"                                read_mha(), …
#> 7 dicom2nifti      "reference only"                                convert_dcm2…
#> 8 monai            "reference only"                                none         
```
