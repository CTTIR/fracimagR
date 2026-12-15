# PENGWIN Fragment Labels

Decodes the label values of the PENGWIN pelvic fracture segmentation
challenges into bone and fragment number. PENGWIN 2024 (Task 1, CC BY
4.0): 0 background, 1-10 sacrum, 11-20 left hip bone, 21-30 right hip
bone. PENGWIN 2026 (Tasks 1 and 2, CC BY-NC-SA 4.0): 1-50 sacrum, 51-100
left hip bone, 101-150 right hip bone, 151-200 femur (the challenge data
include proximal femoral fractures; the side of the femur is not part of
the label range). The fragment number is the position within the range
(1 = lowest label of that bone).

## Usage

``` r
pengwin_labels(x, scheme = c("2024", "2026"))
```

## Arguments

- x:

  Integer label values, or a label map (`frx_image`, path or array),
  whose distinct non-zero values are decoded.

- scheme:

  Character. `"2024"` (default) or `"2026"`.

## Value

Tibble with `label`, `bone` and `fragment`.

## References

Sang Y, Liu Y, Yibulayimu S, et al. (2026). Benchmark of segmentation
techniques for pelvic fracture in CT and X-ray: summary of the PENGWIN
2024 challenge. *IEEE Transactions on Medical Imaging* 45(5):2212-2228.
[doi:10.1109/TMI.2025.3650126](https://doi.org/10.1109/TMI.2025.3650126)
. Data:
[doi:10.5281/zenodo.10927452](https://doi.org/10.5281/zenodo.10927452) .

## Examples

``` r
pengwin_labels(c(1, 2, 11, 21, 22))
#> # A tibble: 5 × 3
#>   label bone      fragment
#>   <int> <chr>        <int>
#> 1     1 sacrum           1
#> 2     2 sacrum           2
#> 3    11 left hip         1
#> 4    21 right hip        1
#> 5    22 right hip        2
pengwin_labels(c(1, 60, 151), scheme = "2026")
#> # A tibble: 3 × 3
#>   label bone     fragment
#>   <int> <chr>       <int>
#> 1     1 sacrum          1
#> 2    60 left hip       10
#> 3   151 femur           1
pengwin_labels(frx_example("pelvis_apc", "mask"))
#> # A tibble: 4 × 3
#>   label bone      fragment
#>   <int> <chr>        <int>
#> 1     1 sacrum           1
#> 2    11 left hip         1
#> 3    12 left hip         2
#> 4    21 right hip        1
```
