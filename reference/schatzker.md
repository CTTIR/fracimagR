# Schatzker Classification of Tibial Plateau Fractures

Codes the Schatzker et al. (1979) types from the reader's findings: I
lateral split, II lateral split-depression, III lateral pure depression,
IV medial plateau, V bicondylar, VI metaphyseal-diaphyseal dissociation.
Later subdivisions (IIIA/IIIB) and other systems (e.g. the three-column
classification) are not coded.

## Usage

``` r
schatzker(condyle, pattern = NA_character_, dissociation = FALSE)
```

## Arguments

- condyle:

  Character. `"lateral"`, `"medial"` or `"bicondylar"`.

- pattern:

  Character. For the lateral plateau: `"split"`, `"split_depression"` or
  `"depression"`; ignored otherwise.

- dissociation:

  Logical. Metaphyseal-diaphyseal dissociation (type VI, takes
  precedence). Default `FALSE`.

## Value

Character `"I"`-`"VI"`.

## References

Schatzker J, McBroom R, Bruce D (1979). The tibial plateau fracture. The
Toronto experience 1968-1975. *Clinical Orthopaedics and Related
Research* (138):94-104.

## Examples

``` r
schatzker(c("lateral", "lateral", "lateral", "medial", "bicondylar"),
          c("split", "split_depression", "depression", NA, NA))
#> [1] "I"   "II"  "III" "IV"  "V"  
schatzker("bicondylar", dissociation = TRUE)
#> [1] "VI"
```
