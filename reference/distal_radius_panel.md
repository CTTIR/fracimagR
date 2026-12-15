# Distal Radius Panel with Reference Ranges and Instability Factors

Measures radial inclination, radial height, ulnar variance (from the
posteroanterior landmarks) and volar tilt (from the lateral landmarks),
compares each with a reference range and adds two sets of flags:

## Usage

``` r
distal_radius_panel(
  pa,
  lateral = NULL,
  pixel_spacing = 1,
  pixel_spacing_lateral = pixel_spacing,
  normal_ref = distal_radius_normals(),
  reference_height = NA_real_,
  step_off = NA_real_,
  dorsal_comminution = NA,
  intra_articular = NA,
  ulnar_fracture = NA,
  age = NA_real_
)
```

## Arguments

- pa:

  Landmarks of the posteroanterior view (see
  [`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
  `"distal_radius_pa"`); one case.

- lateral:

  Landmarks of the lateral view (`"distal_radius_lateral"`) or `NULL`.

- pixel_spacing, pixel_spacing_lateral:

  Pixel spacing of each view (see
  [`radial_inclination()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md)).
  The lateral view uses `pixel_spacing` unless given.

- normal_ref:

  Reference ranges, a tibble like
  [`distal_radius_normals()`](https://cttir.github.io/fracimagR/reference/distal_radius_normals.md)
  (the default).

- reference_height:

  Numeric. Radial height (mm) of the reference, usually the uninjured
  side, for the shortening flag. Default `NA`.

- step_off:

  Numeric. Intra-articular step-off in mm, if measured.

- dorsal_comminution, intra_articular, ulnar_fracture:

  Logical factors of Lafontaine et al. (1989); `NA` if not assessed.

- age:

  Numeric. Age in years, for the Lafontaine factor; `NA` if not given.

## Value

A tibble with one row per measure (`measure`, `value`, `unit`, `low`,
`high`, `within_reference`) and attributes `aaos` (tibble of the
guideline flags) and `lafontaine` (tibble of the factors with
`n_present` and `n_unknown`).

## Details

- The radiographic thresholds of the AAOS clinical practice guideline
  (Lichtman et al. 2010), which suggest operative fixation for
  post-reduction radial shortening \> 3 mm, dorsal tilt \> 10 degrees or
  intra-articular step-off \> 2 mm. Radial shortening needs a reference
  height (e.g. of the uninjured side, `reference_height`); without it
  the flag is `NA`. Step-off is not measured from these landmarks; give
  it as `step_off` (mm) when it was measured.

- The instability factors of Lafontaine et al. (1989): dorsal angulation
  \> 20 degrees (from the lateral view), dorsal comminution,
  intra-articular radiocarpal involvement, an associated ulnar fracture
  and age \> 60 years. The function counts the factors that are known;
  unknown factors (`NA`) are reported as such. The number of factors
  regarded as unstable is not applied here (a threshold of three or more
  is often quoted; it is not verified against the paper).

## References

Lichtman DM, Bindra RR, Boyer MI, et al. (2010). Treatment of distal
radius fractures. *Journal of the American Academy of Orthopaedic
Surgeons* 18(3):180-189.
[doi:10.5435/00124635-201003000-00007](https://doi.org/10.5435/00124635-201003000-00007)

Lafontaine M, Hardy D, Delince P (1989). Stability assessment of distal
radius fractures. *Injury* 20(4):208-210.
[doi:10.1016/0020-1383(89)90113-7](https://doi.org/10.1016/0020-1383%2889%2990113-7)

Mann FA, Wilson AJ, Gilula LA (1992). Radiographic evaluation of the
wrist: what does the hand surgeon want to know? *Radiology*
184(1):15-24.
[doi:10.1148/radiology.184.1.1609073](https://doi.org/10.1148/radiology.184.1.1609073)

Medoff RJ (2005). Essential radiographic evaluation for distal radius
fractures. *Hand Clinics* 21(3):279-288.
[doi:10.1016/j.hcl.2005.02.008](https://doi.org/10.1016/j.hcl.2005.02.008)

## Examples

``` r
ph <- function(f) read_landmarks(system.file("extdata", "phantom", f,
                                             package = "fracimagR"))
panel <- distal_radius_panel(ph("landmarks_radius_pa.csv"),
                             ph("landmarks_radius_lateral.csv"),
                             pixel_spacing = 0.1, reference_height = 12,
                             age = 67)
panel
#> # A tibble: 4 × 6
#>   measure             value unit    low  high within_reference
#>   <chr>               <dbl> <chr> <dbl> <dbl> <lgl>           
#> 1 radial_inclination  23.0  deg      21    25 TRUE            
#> 2 radial_height       11.0  mm        8    18 TRUE            
#> 3 volar_tilt         -15.0  deg       0    22 FALSE           
#> 4 ulnar_variance       1.00 mm       -2     2 TRUE            
attr(panel, "aaos")
#> # A tibble: 3 × 3
#>   criterion                 value flag 
#>   <chr>                     <dbl> <lgl>
#> 1 radial_shortening_gt_3mm  1.000 FALSE
#> 2 dorsal_tilt_gt_10deg     15.0   TRUE 
#> 3 step_off_gt_2mm          NA     NA   
attr(panel, "lafontaine")
#> # A tibble: 5 × 2
#>   factor                     present
#>   <chr>                      <lgl>  
#> 1 dorsal_angulation_gt_20deg FALSE  
#> 2 dorsal_comminution         NA     
#> 3 intra_articular            NA     
#> 4 ulnar_fracture             NA     
#> 5 age_gt_60                  TRUE   
```
