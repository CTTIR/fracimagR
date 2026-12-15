# Thoracolumbar Injury Classification and Severity Score (TLICS)

The TLICS of Vaccaro et al. (2005) adds points for injury morphology,
the integrity of the posterior ligamentous complex (PLC) and neurology:

## Usage

``` r
tlics(morphology, plc = "intact", neurology = "intact")
```

## Arguments

- morphology:

  Character. `"compression"`, `"burst"`, `"translation"` (translation or
  rotation) or `"distraction"`.

- plc:

  Character. `"intact"`, `"indeterminate"` or `"injured"`.

- neurology:

  Character. `"intact"`, `"root"`, `"complete"`, `"incomplete"` or
  `"cauda_equina"`.

## Value

A tibble with `morphology_points`, `plc_points`, `neurology_points`,
`total` (integer) and `suggestion`.

## Details

- morphology (score the most severe): compression 1, burst 2,
  translation or rotation 3, distraction 4;

- PLC: intact 0, suspected or indeterminate 2, injured 3;

- neurology: intact 0, nerve root 2, complete cord or conus 2,
  incomplete cord or conus 3, cauda equina 3.

Total up to 3 suggests non-operative treatment, 4 is indeterminate and 5
or more suggests operative treatment. Point values and limits as
summarised in the package design notes from Vaccaro et al. (2005); the
original table could not be rechecked for this release. The suggestion
is for teaching and research, not a treatment recommendation.

## References

Vaccaro AR, Lehman RA, Hurlbert RJ, et al. (2005). A new classification
of thoracolumbar injuries: the importance of injury morphology, the
integrity of the posterior ligamentous complex, and neurologic status.
*Spine* 30(20):2325-2333.
[doi:10.1097/01.brs.0000182986.43345.cb](https://doi.org/10.1097/01.brs.0000182986.43345.cb)

## Examples

``` r
tlics(c("compression", "burst", "distraction"),
      plc = c("intact", "indeterminate", "injured"),
      neurology = c("intact", "root", "incomplete"))
#> # A tibble: 3 × 5
#>   morphology_points plc_points neurology_points total suggestion   
#>               <int>      <int>            <int> <int> <chr>        
#> 1                 1          0                0     1 non-operative
#> 2                 2          2                2     6 operative    
#> 3                 4          3                3    10 operative    
```
