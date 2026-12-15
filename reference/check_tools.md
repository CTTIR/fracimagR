# Check Whether the External Tools Are Installed

Each `check_*()` function looks for one tool and reports whether it is
available, its version and its path. `frx_tools()` checks all of them at
once. None of the tools is needed for the classifications, measurements,
metrics, QC and plotting functions, which all run in R.

## Usage

``` r
check_totalseg(verbose = TRUE)

check_nnunet(verbose = TRUE)

check_yolo(verbose = TRUE)

check_dcm2niix(verbose = TRUE)

check_pydicom(python = Sys.getenv("PYTHON_BIN", "python3"), verbose = TRUE)

frx_tools(verbose = TRUE)
```

## Arguments

- verbose:

  Logical. Print a status message. Default `TRUE`.

- python:

  Character. Python executable. Default: the `PYTHON_BIN` environment
  variable or `"python3"`.

## Value

Named list with `available` (logical), `version` (character or `NA`) and
`path` (character or `NA`). `check_totalseg()` also has `licence_set`
(logical; whether a TotalSegmentator licence number is configured,
needed only for its licensed tasks). `frx_tools()` returns a tibble with
one row per tool.

## Details

|  |  |  |
|----|----|----|
| Function | Tool | Used for |
| `check_totalseg()` | `TotalSegmentator` (Wasserthal et al. 2023) | bone masks, [`totalseg_bones()`](https://cttir.github.io/fracimagR/reference/totalseg_bones.md) |
| `check_nnunet()` | `nnUNetv2_predict` (Isensee et al. 2021) | trained fragment or vertebra models, [`nnunet_predict()`](https://cttir.github.io/fracimagR/reference/nnunet_predict.md) |
| `check_yolo()` | `yolo` (Ultralytics, AGPL-3.0, separate program only) | radiograph fracture detection, [`yolo_detect()`](https://cttir.github.io/fracimagR/reference/yolo_detect.md) |
| `check_dcm2niix()` | `dcm2niix` | [`convert_dcm2niix()`](https://cttir.github.io/fracimagR/reference/convert_dcm2niix.md) |
| `check_pydicom()` | Python 3 with 'pydicom' | optional engine of [`extract_dicom_metadata()`](https://cttir.github.io/fracimagR/reference/extract_dicom_metadata.md), [`anonymize_dicom()`](https://cttir.github.io/fracimagR/reference/anonymize_dicom.md) |

## Examples

``` r
# Reports availability; returns `available = FALSE` when not installed.
check_totalseg(verbose = FALSE)$available
#> [1] FALSE
frx_tools(verbose = FALSE)
#> # A tibble: 5 × 5
#>   tool             available version path  used_for                             
#>   <chr>            <lgl>     <chr>   <chr> <chr>                                
#> 1 TotalSegmentator FALSE     NA      NA    Bone masks: vertebrae, pelvis, femur…
#> 2 nnUNetv2_predict FALSE     NA      NA    Trained nnU-Net models, e.g. fractur…
#> 3 yolo             FALSE     NA      NA    Fracture detection on radiographs (A…
#> 4 dcm2niix         FALSE     NA      NA    DICOM to NIfTI (convert_dcm2niix)    
#> 5 pydicom          FALSE     NA      NA    DICOM metadata and anonymisation (op…
```
