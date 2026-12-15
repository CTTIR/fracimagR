# Young-Burgess Classification of Pelvic Ring Injuries

Codes pelvic ring injuries by mechanism after Young et al. (1986) and
Burgess et al. (1990):

## Usage

``` r
young_burgess(
  mechanism,
  iliac_wing = FALSE,
  contralateral_open_book = FALSE,
  symphysis_mm = NA_real_,
  anterior_si = FALSE,
  complete_si = FALSE,
  symphysis_limit_mm = 25
)
```

## Arguments

- mechanism:

  Character. `"LC"`, `"APC"`, `"VS"` or `"CM"`.

- iliac_wing:

  Logical. Iliac wing (crescent) fracture (LC).

- contralateral_open_book:

  Logical. Contralateral external rotation injury (LC).

- symphysis_mm:

  Numeric. Symphysis widening in mm (APC).

- anterior_si:

  Logical. Anterior SI ligaments disrupted (APC).

- complete_si:

  Logical. Complete SI disruption (APC).

- symphysis_limit_mm:

  Numeric. Limit between APC I and II. Default 25.

## Value

Character: `"LC I"`, `"LC II"`, `"LC III"`, `"APC I"`, `"APC II"`,
`"APC III"`, `"VS"` or `"CM"`. `NA` when a finding needed for the grade
is missing.

## Details

- lateral compression: LC I sacral compression with ipsilateral rami
  fractures; LC II with an iliac wing (crescent) fracture; LC III with a
  contralateral open-book injury ("windswept pelvis");

- anteroposterior compression: APC I symphysis widening up to the limit
  (default 25 mm); APC II widening beyond the limit or disruption of the
  anterior sacroiliac (SI) ligaments; APC III complete SI disruption;

- VS vertical shear; CM combined mechanism.

The mechanism is the reader's call; the function applies the grading
rules within it. The 2.5 cm limit between APC I and II is quoted
variably in the literature (and some authors use the SI findings alone);
it is the argument `symphysis_limit_mm`, and widening exactly at the
limit counts as APC I. Definitions as summarised in the package design
notes; the original wording could not be rechecked.

## References

Young JW, Burgess AR, Brumback RJ, Poka A (1986). Pelvic fractures:
value of plain radiography in early assessment and management.
*Radiology* 160(2):445-451.
[doi:10.1148/radiology.160.2.3726125](https://doi.org/10.1148/radiology.160.2.3726125)

Burgess AR, Eastridge BJ, Young JW, et al. (1990). Pelvic ring
disruptions: effective classification system and treatment protocols.
*Journal of Trauma* 30(7):848-856.

## See also

[`tile_class()`](https://cttir.github.io/fracimagR/reference/tile_class.md);
pelvic haemorrhage grading (WSES) is in the sibling package 'vascimagR'.

## Examples

``` r
young_burgess(c("LC", "LC", "APC", "APC", "APC", "VS"),
              iliac_wing = c(FALSE, TRUE, NA, NA, NA, NA),
              contralateral_open_book = c(FALSE, FALSE, NA, NA, NA, NA),
              symphysis_mm = c(NA, NA, 18, 32, 40, NA),
              anterior_si = c(NA, NA, FALSE, TRUE, TRUE, NA),
              complete_si = c(NA, NA, FALSE, FALSE, TRUE, NA))
#> [1] "LC I"    "LC II"   "APC I"   "APC II"  "APC III" "VS"     
```
