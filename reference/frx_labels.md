# Label Schemes

Label values and names used by `fracimagR` and by the open datasets it
reads.

## Usage

``` r
frx_labels(scheme = c("fracimagR", "verse", "pengwin2024", "pengwin2026"))
```

## Arguments

- scheme:

  Character. `"fracimagR"` (default), `"verse"`, `"pengwin2024"` or
  `"pengwin2026"`.

## Value

Tibble with `label` (integer), `name` (short name), `description` and a
display `colour` (VerSe also `region` and `order`).

## Details

- `"fracimagR"`: generic fragment labels of the example phantoms
  ([`frx_example()`](https://cttir.github.io/fracimagR/reference/frx_example.md)):
  1-3 fragments (1 the main or proximal one), 4 callus.

- `"verse"`: vertebra labels of the VerSe datasets (Sekuboyina et al.
  2021): 1-7 C1-C7, 8-19 T1-T12, 20-24 L1-L5, 25 L6 and 28 T13 (the
  transitional levels). The spine phantoms use this scheme.

- `"pengwin2024"`, `"pengwin2026"`: the fragment labels of the PENGWIN
  pelvic fracture challenges, see
  [`pengwin_labels()`](https://cttir.github.io/fracimagR/reference/pengwin_labels.md).

Segmentations from other tools use their own values: pass a matching
tibble with columns `label` and `name` instead.

## References

Sekuboyina A, Husseini ME, Bayat A, et al. (2021). VerSe: a vertebrae
labelling and segmentation benchmark for multi-detector CT images.
*Medical Image Analysis* 73:102166.
[doi:10.1016/j.media.2021.102166](https://doi.org/10.1016/j.media.2021.102166)

## See also

[`verse_labels()`](https://cttir.github.io/fracimagR/reference/verse_labels.md),
[`pengwin_labels()`](https://cttir.github.io/fracimagR/reference/pengwin_labels.md)

## Examples

``` r
frx_labels()
#> # A tibble: 4 × 4
#>   label name       description               colour 
#>   <int> <chr>      <chr>                     <chr>  
#> 1     1 fragment 1 Main or proximal fragment #E69F00
#> 2     2 fragment 2 Second fragment           #56B4E9
#> 3     3 fragment 3 Third fragment            #CC79A7
#> 4     4 callus     Fracture callus           #009E73
frx_labels("verse")
#> # A tibble: 26 × 6
#>    label name  description          region   order colour 
#>    <int> <chr> <chr>                <chr>    <int> <chr>  
#>  1     1 C1    Cervical vertebra C1 cervical     1 #E0AE45
#>  2     2 C2    Cervical vertebra C2 cervical     2 #F2D49B
#>  3     3 C3    Cervical vertebra C3 cervical     3 #E0AE45
#>  4     4 C4    Cervical vertebra C4 cervical     4 #F2D49B
#>  5     5 C5    Cervical vertebra C5 cervical     5 #E0AE45
#>  6     6 C6    Cervical vertebra C6 cervical     6 #F2D49B
#>  7     7 C7    Cervical vertebra C7 cervical     7 #E0AE45
#>  8     8 T1    Thoracic vertebra T1 thoracic     8 #BFD7EA
#>  9     9 T2    Thoracic vertebra T2 thoracic     9 #6F9CC8
#> 10    10 T3    Thoracic vertebra T3 thoracic    10 #BFD7EA
#> # ℹ 16 more rows
head(frx_labels("pengwin2024"))
#> # A tibble: 6 × 4
#>   label name     description        colour 
#>   <int> <chr>    <chr>              <chr>  
#> 1     1 sacrum 1 Sacrum, fragment 1 #E3CF8F
#> 2     2 sacrum 2 Sacrum, fragment 2 #B8860B
#> 3     3 sacrum 3 Sacrum, fragment 3 #7A5C12
#> 4     4 sacrum 4 Sacrum, fragment 4 #E3CF8F
#> 5     5 sacrum 5 Sacrum, fragment 5 #B8860B
#> 6     6 sacrum 6 Sacrum, fragment 6 #7A5C12
```
