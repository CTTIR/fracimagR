# Gustilo-Anderson Classification of Open Fractures

Grades open fractures after Gustilo and Anderson (1976) and Gustilo et
al. (1984): I wound up to 1 cm and clean; II wound longer than 1 cm
without extensive soft-tissue damage; IIIA adequate soft-tissue coverage
despite extensive laceration or high-energy trauma; IIIB periosteal
stripping with the need for flap coverage; IIIC arterial injury
requiring repair. The grade is clinical and intra-operative, not an
imaging measure, and its agreement between observers is known to be
poor. A wound of exactly 1 cm is graded I here (the papers write "less
than" and "more than" 1 cm).

## Usage

``` r
gustilo_anderson(
  wound_cm,
  extensive_soft_tissue = FALSE,
  flap_needed = FALSE,
  arterial_repair = FALSE
)
```

## Arguments

- wound_cm:

  Numeric. Wound length in cm.

- extensive_soft_tissue:

  Logical. Extensive soft-tissue damage or high-energy injury.

- flap_needed:

  Logical. Periosteal stripping, flap coverage needed.

- arterial_repair:

  Logical. Arterial injury requiring repair.

## Value

Character `"I"`, `"II"`, `"IIIA"`, `"IIIB"` or `"IIIC"`.

## References

Gustilo RB, Anderson JT (1976). Prevention of infection in the treatment
of one thousand and twenty-five open fractures of long bones:
retrospective and prospective analyses. *Journal of Bone and Joint
Surgery, American Volume* 58(4):453-458.

Gustilo RB, Mendoza RM, Williams DN (1984). Problems in the management
of type III (severe) open fractures: a new classification of type III
open fractures. *Journal of Trauma* 24(8):742-746.
[doi:10.1097/00005373-198408000-00009](https://doi.org/10.1097/00005373-198408000-00009)

## Examples

``` r
gustilo_anderson(wound_cm = c(0.5, 3, 8, 12, 6),
                 extensive_soft_tissue = c(FALSE, FALSE, TRUE, TRUE, TRUE),
                 flap_needed = c(FALSE, FALSE, FALSE, TRUE, FALSE),
                 arterial_repair = c(FALSE, FALSE, FALSE, FALSE, TRUE))
#> [1] "I"    "II"   "IIIA" "IIIB" "IIIC"
```
