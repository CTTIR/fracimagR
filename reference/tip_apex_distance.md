# Tip-Apex Distance of a Hip Lag Screw

The tip-apex distance of Baumgaertner et al. (1995): the sum of the
distances from the tip of the lag screw to the apex of the femoral head
on the anteroposterior and the lateral radiograph, each corrected for
magnification with the known diameter of the screw: TAD = X_ap \*
(D_true / D_ap) + X_lat \* (D_true / D_lat). The measured diameter of
each view is the distance between `screw_edge_a` and `screw_edge_b`.
Because the correction is a ratio, the landmarks can be in pixels; no
pixel spacing is needed. A TAD above 25 mm was associated with cut-out
of the screw in the original series.

## Usage

``` r
tip_apex_distance(ap, lateral, true_diameter, threshold = 25)
```

## Arguments

- ap, lateral:

  Landmarks of the anteroposterior and lateral views (see
  [`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
  `"hip_tad"`), one case each.

- true_diameter:

  Numeric. Known diameter of the screw shaft in mm.

- threshold:

  Numeric. Cut-out risk threshold in mm. Default 25.

## Value

A tibble with `x_ap_mm`, `x_lat_mm` (corrected distances), `tad_mm` and
`above_threshold`.

## References

Baumgaertner MR, Curtin SL, Lindskog DM, Keggi JM (1995). The value of
the tip-apex distance in predicting failure of fixation of
peritrochanteric fractures of the hip. *Journal of Bone and Joint
Surgery (American)* 77(7):1058-1064.
[doi:10.2106/00004623-199507000-00012](https://doi.org/10.2106/00004623-199507000-00012)

## Examples

``` r
ph <- function(f) read_landmarks(system.file("extdata", "phantom", f,
                                             package = "fracimagR"))
tip_apex_distance(ph("landmarks_hip_ap.csv"),
                  ph("landmarks_hip_lateral.csv"), true_diameter = 10.5)
#> # A tibble: 1 × 4
#>   x_ap_mm x_lat_mm tad_mm above_threshold
#>     <dbl>    <dbl>  <dbl> <lgl>          
#> 1    12.0     10.0   22.0 FALSE          
```
