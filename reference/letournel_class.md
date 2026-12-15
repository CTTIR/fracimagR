# Judet-Letournel Classification of Acetabular Fractures

A coding helper for the ten fracture types of Judet, Judet and
Letournel: five elementary types (posterior wall `"PW"`, posterior
column `"PC"`, anterior wall `"AW"`, anterior column `"AC"`, transverse
`"T"`) and five associated types (posterior column and posterior wall
`"PCPW"`, transverse and posterior wall `"TPW"`, T-shaped `"TS"`,
anterior column or wall with posterior hemitransverse `"ACPHT"`,
both-column `"BC"`). The 1964 paper predates the final ten-type scheme,
which was formalised in the book of Letournel and Judet (1981, 2nd
edition 1993).

## Usage

``` r
letournel_class(code)
```

## Arguments

- code:

  Character. One of the abbreviations above (case-insensitive).

## Value

A tibble with `code`, `name` and `group` (`"elementary"` or
`"associated"`).

## References

Judet R, Judet J, Letournel E (1964). Fractures of the acetabulum:
classification and surgical approaches for open reduction. Preliminary
report. *Journal of Bone and Joint Surgery, American Volume*
46:1615-1646.

Letournel E, Judet R (1993). *Fractures of the Acetabulum*. 2nd ed.
Springer, Berlin.

## Examples

``` r
letournel_class(c("PW", "bc", "TPW"))
#> # A tibble: 3 × 3
#>   code  name                          group     
#>   <chr> <chr>                         <chr>     
#> 1 PW    posterior wall                elementary
#> 2 BC    both-column                   associated
#> 3 TPW   transverse and posterior wall associated
```
