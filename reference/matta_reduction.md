# Matta Grade of Acetabular Reduction

Grades the residual displacement of an acetabular fracture after
reduction (Matta 1996): anatomical 0-1 mm, imperfect 2-3 mm, poor more
than 3 mm. The published grades are in whole millimetres; measurements
between them are assigned here as up to 1 mm anatomical, more than 1 up
to 3 mm imperfect and more than 3 mm poor.

## Usage

``` r
matta_reduction(displacement_mm)
```

## Arguments

- displacement_mm:

  Numeric. Maximum residual displacement (gap or step-off) in mm.

## Value

Character: `"anatomical"`, `"imperfect"` or `"poor"`.

## References

Matta JM (1996). Fractures of the acetabulum: accuracy of reduction and
clinical results in patients managed operatively within three weeks
after the injury. *Journal of Bone and Joint Surgery, American Volume*
78(11):1632-1645.

## See also

[`fracture_gap()`](https://cttir.github.io/fracimagR/reference/fracture_gap.md)
and
[`step_off()`](https://cttir.github.io/fracimagR/reference/step_off.md)
measure gap and step-off on CT.

## Examples

``` r
matta_reduction(c(0.5, 1, 1.5, 3, 3.2))
#> [1] "anatomical" "anatomical" "imperfect"  "imperfect"  "poor"      
```
