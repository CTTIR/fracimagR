# Sanders Classification of Calcaneal Fractures

Codes the Sanders et al. (1993) types on the coronal CT slice through
the widest part of the posterior facet. Fracture lines are named A, B
and C from lateral to medial. Type I is non-displaced (below 2 mm)
whatever the number of lines; displaced fractures are type II (two
parts, one line: IIA, IIB, IIC), III (three parts, two lines: IIIAB,
IIIAC, IIIBC) and IV (four parts or comminuted, three or more lines).

## Usage

``` r
sanders(lines, displacement_mm, limit_mm = 2)
```

## Arguments

- lines:

  Character. Fracture lines through the posterior facet, as letters,
  e.g. `""`, `"A"`, `"BC"`, `"ABC"`.

- displacement_mm:

  Numeric. Displacement of the articular fragments in mm.

- limit_mm:

  Numeric. Displacement below this is "non-displaced". Default 2.

## Value

Character, e.g. `"I"`, `"IIB"`, `"IIIAC"`, `"IV"`.

## References

Sanders R, Fortin P, DiPasquale T, Walling A (1993). Operative treatment
in 120 displaced intraarticular calcaneal fractures. Results using a
prognostic computed tomography scan classification. *Clinical
Orthopaedics and Related Research* (290):87-95.

## See also

[`bohler_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md)
and
[`gissane_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md)
for radiograph angles.

## Examples

``` r
sanders(c("A", "A", "AC", "ABC"), displacement_mm = c(1, 3, 4, 6))
#> [1] "I"     "IIA"   "IIIAC" "IV"   
```
