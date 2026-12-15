# Neer Parts of Proximal Humerus Fractures

Counts the parts of a proximal humerus fracture after Neer (1970). Of
the four segments (humeral head, greater tuberosity, lesser tuberosity
and shaft) a segment counts as a separate part when it is displaced by
more than 1 cm or angulated by more than 45 degrees. A fracture without
such displacement is a one-part fracture whatever the number of fracture
lines. The head-shaft relation is taken at the surgical neck.

## Usage

``` r
neer_parts(
  gt_mm = 0,
  lt_mm = 0,
  neck_mm = 0,
  neck_deg = 0,
  limit_mm = 10,
  limit_deg = 45
)
```

## Arguments

- gt_mm, lt_mm:

  Numeric. Displacement of the greater and lesser tuberosity in mm (0
  when not fractured).

- neck_mm:

  Numeric. Displacement at the surgical neck in mm.

- neck_deg:

  Numeric. Angulation at the surgical neck in degrees.

- limit_mm, limit_deg:

  Numeric. Limits for displacement and angulation. Default 10 mm and 45
  degrees (values at the limit do not count as displaced).

## Value

Integer 1-4.

## References

Neer CS 2nd (1970). Displaced proximal humeral fractures. I.
Classification and evaluation. *Journal of Bone and Joint Surgery,
American Volume* 52(6):1077-1089.

## Examples

``` r
neer_parts(gt_mm = c(2, 15, 15, 12), lt_mm = c(0, 0, 0, 11),
           neck_mm = c(3, 4, 12, 20), neck_deg = c(10, 20, 30, 60))
#> [1] 1 2 3 4
```
