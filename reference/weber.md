# Danis-Weber Classification of Ankle Fractures

Types by the level of the fibular fracture relative to the syndesmosis:
A below, B at, C above (Danis 1949; Weber 1966). Both originals are
books that could not be checked; the mechanism-based Lauge-Hansen system
is not coded.

## Usage

``` r
weber(level)
```

## Arguments

- level:

  Character. `"below"`, `"at"` or `"above"` the syndesmosis.

## Value

Character `"A"`, `"B"` or `"C"`.

## References

Weber BG (1966). *Die Verletzungen des oberen Sprunggelenkes*. Huber,
Bern.

## See also

[`medial_clear_space()`](https://cttir.github.io/fracimagR/reference/medial_clear_space.md)
for a landmark measure of the ankle mortise.

## Examples

``` r
weber(c("below", "at", "above"))
#> [1] "A" "B" "C"
```
