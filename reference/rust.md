# Radiographic Union Scores RUST and mRUST

Scores fracture healing on two orthogonal radiographs of a long bone,
cortex by cortex: medial and lateral cortex on the anteroposterior view,
anterior and posterior cortex on the lateral view.

## Usage

``` r
rust(ap_medial, ap_lateral, lat_anterior, lat_posterior)

mrust(ap_medial, ap_lateral, lat_anterior, lat_posterior, union_cutoff = 13)
```

## Arguments

- ap_medial, ap_lateral, lat_anterior, lat_posterior:

  Integer scores of the four cortices.

- union_cutoff:

  Numeric. mRUST total at or above which union is assumed. Default 13.

## Value

A tibble with the four cortex scores, `total` (integer) and, for
`mrust()`, `union` (logical).

## Details

- `rust()` (Whelan et al. 2010): each cortex 1 (no callus, fracture line
  visible), 2 (callus present, fracture line visible) or 3 (bridging
  callus, fracture line not visible); total 4-12.

- `mrust()` (Litrenta et al. 2015): each cortex 1 (no callus), 2 (callus
  present), 3 (bridging callus) or 4 (remodelled, fracture line not
  visible); total 4-16. Column `union` compares the total with
  `union_cutoff`. A cut-off of 13 is often quoted, but its source could
  not be confirmed for this package; report the cut-off used.

A missing cortex gives a missing total.

## References

Whelan DB, Bhandari M, Stephen D, et al. (2010). Development of the
radiographic union score for tibial fractures for the assessment of
tibial fracture healing after intramedullary fixation. *Journal of
Trauma* 68(3):629-632.
[doi:10.1097/TA.0b013e3181a7c16d](https://doi.org/10.1097/TA.0b013e3181a7c16d)

Litrenta J, Tornetta P 3rd, Mehta S, et al. (2015). Determination of
radiographic healing: an assessment of consistency using RUST and
modified RUST in metadiaphyseal fractures. *Journal of Orthopaedic
Trauma* 29(11):516-520.
[doi:10.1097/BOT.0000000000000390](https://doi.org/10.1097/BOT.0000000000000390)

## See also

[`callus_volume()`](https://cttir.github.io/fracimagR/reference/callus_volume.md)
and
[`cortical_bridging()`](https://cttir.github.io/fracimagR/reference/cortical_bridging.md)
for CT measures of healing.

## Examples

``` r
rust(c(1, 3), c(2, 3), c(1, 2), c(2, 3))
#> # A tibble: 2 × 5
#>   ap_medial ap_lateral lat_anterior lat_posterior total
#>       <int>      <int>        <int>         <int> <int>
#> 1         1          2            1             2     6
#> 2         3          3            2             3    11
mrust(c(3, 4), c(3, 4), c(2, 3), c(3, 4))
#> # A tibble: 2 × 6
#>   ap_medial ap_lateral lat_anterior lat_posterior total union
#>       <int>      <int>        <int>         <int> <int> <lgl>
#> 1         3          3            2             3    11 FALSE
#> 2         4          4            3             4    15 TRUE 
```
