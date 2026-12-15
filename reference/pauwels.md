# Pauwels Classification of Femoral Neck Fractures

Pauwels (1935) types by the angle of the fracture line: I below 30
degrees, II 30 to 50 degrees, III above 50 degrees (30 and 50 count as
type II). The reference line differs between authors: Pauwels' angle to
the horizontal, or (the "modified" Pauwels angle) to the perpendicular
of the femoral shaft axis, see Wang et al. (2015). The same limits are
applied to the angle given; `ref` records which angle it is and is kept
as attribute `ref`. Measure the angle with
[`pauwels_angle()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md).

## Usage

``` r
pauwels(angle, ref = c("horizontal", "shaft_perpendicular"))
```

## Arguments

- angle:

  Numeric. Angle of the fracture line in degrees (0-90).

- ref:

  Character. `"horizontal"` (default) or `"shaft_perpendicular"`.

## Value

Character `"I"`, `"II"` or `"III"` with attribute `ref`.

## Details

The 1935 monograph is not indexed in PubMed and could not be checked;
limits as summarised in the package design notes.

## References

Pauwels F (1935). *Der Schenkelhalsbruch: ein mechanisches Problem*.
Zeitschrift fuer Orthopaedie und ihre Grenzgebiete 63 (Beilageheft).

Wang SH, Yang JJ, Shen HC, Lin LC, Lee MS, Pan RY (2015). Using a
modified Pauwels method to predict the outcome of femoral neck fracture
in relatively young patients. *Injury* 46(10):1969-1974.
[doi:10.1016/j.injury.2015.06.016](https://doi.org/10.1016/j.injury.2015.06.016)

## Examples

``` r
pauwels(c(25, 30, 50, 55))
#> [1] "I"   "II"  "II"  "III"
#> attr(,"ref")
#> [1] "horizontal"
pauwels(60, ref = "shaft_perpendicular")
#> [1] "III"
#> attr(,"ref")
#> [1] "shaft_perpendicular"
```
