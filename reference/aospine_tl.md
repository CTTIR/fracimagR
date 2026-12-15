# AO Spine Thoracolumbar Classification and TL AOSIS

Codes injuries with the AO Spine thoracolumbar classification (Vaccaro
et al. 2013) and scores them with the Thoracolumbar AO Spine Injury
Score (TL AOSIS, Kepler et al. 2016).

## Usage

``` r
aospine_tl(
  morphology,
  neurology = "N0",
  m1 = FALSE,
  m2 = FALSE,
  thresholds = c(3, 5)
)

tl_aosis(morphology, neurology = "N0", m1 = FALSE, m2 = FALSE)
```

## Arguments

- morphology:

  Character. `"A0"`-`"A4"`, `"B1"`-`"B3"` or `"C"`.

- neurology:

  Character. `"N0"`-`"N4"` or `"NX"`. Default `"N0"`.

- m1, m2:

  Logical. Modifiers M1 and M2. Default `FALSE`.

- thresholds:

  Numeric, length 2. Upper limits of the non-operative and the
  either-way range of TL AOSIS. Default `c(3, 5)`.

## Value

`aospine_tl()`: a tibble with `code` (e.g. `"A3 N2 M1"`), `type`,
`morphology`, `morphology_description`, `neurology`,
`neurology_description`, `m1`, `m2`, `tl_aosis` and `suggestion`.
`tl_aosis()`: integer points.

## Details

Morphology: A0 minor or process fracture, A1 wedge (one endplate, no
posterior wall), A2 split or pincer (both endplates, no posterior wall),
A3 incomplete burst (one endplate and the posterior wall), A4 complete
burst (both endplates and the posterior wall), B1 monosegmental osseous
failure of the posterior tension band, B2 posterior tension band
disruption, B3 hyperextension injury (anterior tension band), C
displacement or translation. Neurology: N0 intact, N1 transient deficit,
N2 radiculopathy, N3 incomplete spinal cord or cauda equina injury, N4
complete spinal cord injury, NX not examinable. Modifiers: M1
indeterminate injury of the posterior ligamentous complex, M2
patient-specific comorbidity.

TL AOSIS points, checked against Tables 3 and 4 of Kepler et al. (2016):
A0 0, A1 1, A2 2, A3 3, A4 5, B1 5, B2 6, B3 7, C 8; N0 0, N1 1, N2 2,
N3 4, N4 4, NX 3; M1 1, M2 0. Kepler et al. did not define treatment
thresholds. Column `suggestion` applies `thresholds` (default: up to 3
non-operative, 4-5 either, more than 5 operative), which are quoted in
later literature and could not be checked for this package; they are
given for teaching and are not a treatment recommendation.

With several injuries, score the most severe one, as the authors intend.

## References

Vaccaro AR, Oner C, Kepler CK, et al. (2013). AOSpine thoracolumbar
spine injury classification system: fracture description, neurological
status, and key modifiers. *Spine* 38(23):2028-2037.
[doi:10.1097/BRS.0b013e3182a8a381](https://doi.org/10.1097/BRS.0b013e3182a8a381)

Kepler CK, Vaccaro AR, Schroeder GD, et al. (2016). The Thoracolumbar
AOSpine Injury Score. *Global Spine Journal* 6(4):329-334.
[doi:10.1055/s-0035-1563610](https://doi.org/10.1055/s-0035-1563610)

## Examples

``` r
aospine_tl(c("A1", "A4", "B2"), neurology = c("N0", "N3", "NX"),
           m1 = c(FALSE, FALSE, TRUE))
#> # A tibble: 3 × 10
#>   code   type  morphology morphology_description neurology neurology_description
#>   <chr>  <chr> <chr>      <chr>                  <chr>     <chr>                
#> 1 A1 N0  A     A1         wedge compression, on… N0        neurologically intact
#> 2 A4 N3  A     A4         complete burst         N3        incomplete cord or c…
#> 3 B2 NX… B     B2         posterior tension ban… NX        not examinable       
#> # ℹ 4 more variables: m1 <lgl>, m2 <lgl>, tl_aosis <int>, suggestion <chr>
tl_aosis("A3", "N2", m1 = TRUE)
#> [1] 6
```
