# Garden Classification of Femoral Neck Fractures

Codes the Garden (1961) stages from the reader's findings: I incomplete
or valgus-impacted fracture; II complete, undisplaced; III complete,
partially displaced (trabecular lines malaligned); IV completely
displaced (trabecular lines of head and acetabulum parallel again).
`simplify = TRUE` gives the common two-group form (I-II undisplaced,
III-IV displaced).

## Usage

``` r
garden(complete, displacement = NA_character_, simplify = FALSE)
```

## Arguments

- complete:

  Logical. The fracture line crosses the whole neck.

- displacement:

  Character. `"none"`, `"partial"` or `"full"`. Ignored for incomplete
  (stage I) fractures.

- simplify:

  Logical. Return `"undisplaced"`/`"displaced"`. Default `FALSE`.

## Value

Character: `"I"`-`"IV"` (or the two groups).

## Details

Garden's 1961 paper is not indexed in PubMed and could not be checked;
the stages follow the summary in the package design notes.

## References

Garden RS (1961). Low-angle fixation in fractures of the femoral neck.
*Journal of Bone and Joint Surgery, British Volume* 43-B(4):647-663.

## Examples

``` r
garden(c(FALSE, TRUE, TRUE, TRUE), c(NA, "none", "partial", "full"))
#> [1] "I"   "II"  "III" "IV" 
garden(TRUE, "partial", simplify = TRUE)
#> [1] "displaced"
```
