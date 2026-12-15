# VerSe Vertebra Labels

The label values of the VerSe vertebra segmentation datasets (Loeffler
et al. 2020, Sekuboyina et al. 2021): 1-7 C1-C7, 8-19 T1-T12, 20-24
L1-L5, 25 L6 and 28 T13 (transitional vertebrae). Column `order` gives
the cranio-caudal position (T13 between T12 and L1), which
[`vertebral_frame()`](https://cttir.github.io/fracimagR/reference/vertebral_frame.md)
and
[`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md)
use to find neighbouring vertebrae.

## Usage

``` r
verse_labels()
```

## Value

Tibble with `label`, `name`, `description`, `region` and `order`.

## References

Loeffler MT, Sekuboyina A, Jacob A, et al. (2020). A vertebral
segmentation dataset with fracture grading. *Radiology: Artificial
Intelligence* 2(4):e190138.
[doi:10.1148/ryai.2020190138](https://doi.org/10.1148/ryai.2020190138)

Sekuboyina A, Husseini ME, Bayat A, et al. (2021). VerSe: a vertebrae
labelling and segmentation benchmark for multi-detector CT images.
*Medical Image Analysis* 73:102166.
[doi:10.1016/j.media.2021.102166](https://doi.org/10.1016/j.media.2021.102166)

## Examples

``` r
verse_labels()
#> # A tibble: 26 × 5
#>    label name  description          region   order
#>    <int> <chr> <chr>                <chr>    <int>
#>  1     1 C1    Cervical vertebra C1 cervical     1
#>  2     2 C2    Cervical vertebra C2 cervical     2
#>  3     3 C3    Cervical vertebra C3 cervical     3
#>  4     4 C4    Cervical vertebra C4 cervical     4
#>  5     5 C5    Cervical vertebra C5 cervical     5
#>  6     6 C6    Cervical vertebra C6 cervical     6
#>  7     7 C7    Cervical vertebra C7 cervical     7
#>  8     8 T1    Thoracic vertebra T1 thoracic     8
#>  9     9 T2    Thoracic vertebra T2 thoracic     9
#> 10    10 T3    Thoracic vertebra T3 thoracic    10
#> # ℹ 16 more rows
```
