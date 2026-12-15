# Approximate Reference Values of the Distal Radius

The default reference ranges used by
[`distal_radius_panel()`](https://cttir.github.io/fracimagR/reference/distal_radius_panel.md).
They are approximate values as commonly quoted (radial inclination about
21-25 degrees, radial height about 8-18 mm with a mean near 11-12 mm,
volar tilt about 0-22 degrees with a mean near 11 degrees, ulnar
variance about 0 +/- 2 mm) and have not been checked against the
original tables here: take exact means and ranges from Mann et al.
(1992) and Medoff (2005), or from a population that matches your own,
and pass them as `normal_ref`.

## Usage

``` r
distal_radius_normals()
```

## Value

A tibble with `measure`, `unit`, `low`, `high`, `typical` and `source`.

## References

Mann FA, Wilson AJ, Gilula LA (1992). Radiographic evaluation of the
wrist: what does the hand surgeon want to know? *Radiology*
184(1):15-24.
[doi:10.1148/radiology.184.1.1609073](https://doi.org/10.1148/radiology.184.1.1609073)

Medoff RJ (2005). Essential radiographic evaluation for distal radius
fractures. *Hand Clinics* 21(3):279-288.
[doi:10.1016/j.hcl.2005.02.008](https://doi.org/10.1016/j.hcl.2005.02.008)

## Examples

``` r
distal_radius_normals()
#> # A tibble: 4 × 6
#>   measure            unit    low  high typical source                           
#>   <chr>              <chr> <dbl> <dbl>   <dbl> <chr>                            
#> 1 radial_inclination deg      21    25    22.5 approximate; Mann 1992, Medoff 2…
#> 2 radial_height      mm        8    18    11.5 approximate; Mann 1992, Medoff 2…
#> 3 volar_tilt         deg       0    22    11   approximate; Mann 1992, Medoff 2…
#> 4 ulnar_variance     mm       -2     2     0   approximate; Mann 1992, Medoff 2…
```
