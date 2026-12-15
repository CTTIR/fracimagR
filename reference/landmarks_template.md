# Landmark Templates for Radiograph Measurements

Lists the landmarks that the radiograph geometry functions expect for a
region, with a short description of where each point is placed. Use it
as a checklist when annotating (e.g. in 3D Slicer or any image viewer)
and name the points exactly as given in `name`.

## Usage

``` r
landmarks_template(
  region = c("distal_radius_pa", "distal_radius_lateral", "calcaneus_lateral",
    "proximal_femur_ap", "hip_tad", "ankle_mortise")
)
```

## Arguments

- region:

  Character. One of the regions above.

## Value

A tibble with `region`, `name`, `required` (logical; optional points
refine a measurement) and `description`.

## Details

Regions and the functions that use them:

|  |  |  |
|----|----|----|
| Region | View | Functions |
| `distal_radius_pa` | posteroanterior wrist | [`radial_inclination()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`radial_height()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`ulnar_variance()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md) |
| `distal_radius_lateral` | lateral wrist | [`volar_tilt()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md) |
| `calcaneus_lateral` | lateral calcaneus | [`bohler_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md), [`gissane_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md) |
| `proximal_femur_ap` | anteroposterior hip | [`pauwels_angle()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md), [`garden_alignment_index()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md) |
| `hip_tad` | anteroposterior and lateral hip, one set per view | [`tip_apex_distance()`](https://cttir.github.io/fracimagR/reference/tip_apex_distance.md) |
| `ankle_mortise` | mortise view of the ankle | [`medial_clear_space()`](https://cttir.github.io/fracimagR/reference/medial_clear_space.md), [`tibiofibular_clear_space()`](https://cttir.github.io/fracimagR/reference/medial_clear_space.md) |

The descriptions are written for this package; they summarise the usual
way of placing the points and do not replace the original definitions
cited in the measurement functions.

## See also

[`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md)
to read annotated points.

## Examples

``` r
landmarks_template("distal_radius_pa")
#> # A tibble: 5 × 4
#>   region           name           required description                          
#>   <chr>            <chr>          <lgl>    <chr>                                
#> 1 distal_radius_pa shaft_proximal TRUE     Point on the long axis of the shaft,…
#> 2 distal_radius_pa shaft_distal   TRUE     Point on the long axis of the shaft,…
#> 3 distal_radius_pa radial_styloid TRUE     Tip of the radial styloid process.   
#> 4 distal_radius_pa ulnar_corner   TRUE     Ulnar (medial) corner of the lunate …
#> 5 distal_radius_pa ulnar_head     FALSE    Most distal point of the articular s…
landmarks_template("calcaneus_lateral")
#> # A tibble: 6 × 4
#>   region            name              required description                      
#>   <chr>             <chr>             <lgl>    <chr>                            
#> 1 calcaneus_lateral anterior_process  TRUE     Highest point of the anterior pr…
#> 2 calcaneus_lateral posterior_facet   TRUE     Highest point of the posterior a…
#> 3 calcaneus_lateral tuberosity        TRUE     Highest point of the superior bo…
#> 4 calcaneus_lateral gissane_posterior FALSE    Point on the cortical strut alon…
#> 5 calcaneus_lateral gissane_apex      FALSE    Apex of the critical angle (the …
#> 6 calcaneus_lateral gissane_anterior  FALSE    Point on the cortical strut that…
```
