# Subaxial Injury Classification (SLIC)

The Subaxial Cervical Spine Injury Classification of Vaccaro et al.
(2007) adds points for morphology, the disco-ligamentous complex (DLC)
and neurology:

## Usage

``` r
slic(
  morphology,
  dlc = "intact",
  neurology = "intact",
  cord_compression = FALSE
)
```

## Arguments

- morphology:

  Character. `"none"`, `"compression"`, `"burst"`, `"distraction"` or
  `"translation"` (rotation or translation).

- dlc:

  Character. `"intact"`, `"indeterminate"` or `"disrupted"`.

- neurology:

  Character. `"intact"`, `"root"`, `"complete"` or `"incomplete"`.

- cord_compression:

  Logical. Continuous cord compression with a neurological deficit (adds
  1 point; only counted when `neurology` is not `"intact"`).

## Value

A tibble with `morphology_points`, `dlc_points`, `neurology_points`,
`total` (integer) and `suggestion`.

## Details

- morphology: no abnormality 0, compression 1, burst 2, distraction 3,
  rotation or translation 4;

- DLC: intact 0, indeterminate 1, disrupted 2;

- neurology: intact 0, root injury 1, complete cord injury 2, incomplete
  cord injury 3, plus 1 for continuous cord compression in the setting
  of a neurological deficit.

Total below 4 suggests non-operative treatment, 4 either and 5 or more
operative treatment. Points and limits as summarised in the package
design notes from Vaccaro et al. (2007); the original could not be
rechecked for this release. Not a treatment recommendation.

## References

Vaccaro AR, Hulbert RJ, Patel AA, et al. (2007). The subaxial cervical
spine injury classification system: a novel approach to recognize the
importance of morphology, neurology, and integrity of the
disco-ligamentous complex. *Spine* 32(21):2365-2374.
[doi:10.1097/BRS.0b013e3181557b92](https://doi.org/10.1097/BRS.0b013e3181557b92)

## See also

Cord compression is quantified in the sibling package 'scimagR'.

## Examples

``` r
slic(c("compression", "translation"), dlc = c("intact", "disrupted"),
     neurology = c("intact", "incomplete"), cord_compression = c(FALSE, TRUE))
#> # A tibble: 2 × 5
#>   morphology_points dlc_points neurology_points total suggestion   
#>               <int>      <int>            <int> <int> <chr>        
#> 1                 1          0                0     1 non-operative
#> 2                 4          2                4    10 operative    
```
