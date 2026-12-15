# Example Fracture Phantoms and Landmark Sets

`fracimagR` ships small synthetic CT phantoms with known fractures,
drawn from geometric shapes (no patient data, no third-party images),
and landmark sets of radiographs with known angles and distances. Every
measurement function can be tried on them, and the truth tables give the
values it should recover.

## Usage

``` r
frx_example(
  name = c("spine_wedge", "spine_biconcave", "spine_crush", "spine_burst", "pelvis_apc",
    "femoral_neck", "articular", "shaft_callus", "radius_pa", "radius_lateral",
    "calcaneus_lateral", "hip_ap", "hip_lateral", "ankle_mortise"),
  what = c("image", "mask")
)

frx_example_truth(table = c("spine", "fragments", "measures", "radiograph"))
```

## Arguments

- name:

  Character. A phantom or landmark set (see the tables).

- what:

  Character. `"image"` or `"mask"` (CT phantoms only).

- table:

  Character. `"spine"`, `"fragments"`, `"measures"` or `"radiograph"`.

## Value

`frx_example()`: path to a NIfTI or CSV file. `frx_example_truth()`: a
tibble.

## Details

CT phantoms (`what = "image"` for the CT in HU, `"mask"` for the label
map):

|  |  |  |  |
|----|----|----|----|
| Name | Grid | Findings | Labels |
| `spine_wedge` | 1 mm | L1-L3; L2 wedge fracture (anterior height 17 of 25 mm posteriorly) | VerSe: 20 L1, 21 L2, 22 L3 |
| `spine_biconcave` | 1 mm | L2 biconcave (middle height 20 mm, anterior and posterior 26 mm) | VerSe |
| `spine_crush` | 1 mm | L2 crush (all heights 14 mm; neighbours 26 mm) | VerSe |
| `spine_burst` | 1 mm | L2 burst (heights 20 mm) with a retropulsed posterior wall fragment narrowing the canal | VerSe |
| `pelvis_apc` | 2 mm | pelvic ring: right hemipelvis rotated externally by 12 degrees (open book), left pubic fragment after fractures of both rami | PENGWIN 2024: 1 sacrum, 11 left hip, 12 left pubic fragment, 21 right hip |
| `femoral_neck` | 1 mm | femoral neck fracture at a Pauwels angle of 55 degrees, head fragment distracted 3 mm and sheared 4 mm | 1 head-neck, 2 shaft fragment |
| `articular` | 1 mm | articular block with a split fragment (gap 2 mm) and a depressed fragment (step-off 3 mm) | 1 main, 2 split, 3 depressed fragment |
| `shaft_callus` | 1 mm | long-bone shaft, transverse fracture (gap 3 mm), periosteal callus bridging three of four quadrants | 1 proximal, 2 distal fragment, 4 callus |

The vertebrae have a one-voxel cortex of 900 HU around trabecular bone
of 140 HU; the other bones a cortex of 1000-1200 HU. Landmark sets
(`what` is ignored; the result is a CSV file for
[`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md)):
`radius_pa`, `radius_lateral`, `calcaneus_lateral`, `hip_ap`,
`hip_lateral` and `ankle_mortise`, in pixels of 0.1 mm.

`frx_example_truth()` returns the ground truth: `"spine"` (heights,
canal areas and trabecular HU per level), `"fragments"` (voxel counts
and volumes per label), `"measures"` (gaps, step-off, gap area, angles,
rigid displacement, callus volume and bridging) and `"radiograph"`
(angles and distances of the landmark sets). The scripts that build them
are in the package source (`data-raw/make_fracture_phantom.R` and
`data-raw/make_radiograph_landmarks.R`).

## See also

[`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md)
for the label schemes.

## Examples

``` r
ct <- frx_example("spine_wedge")
read_image(ct)
#> <frx_image> 70 x 84 x 106 voxels of 1 x 1 x 1 mm; values 20 to 900
#> File:
#> /home/runner/work/_temp/Library/fracimagR/extdata/phantom/spine_wedge.nii.gz
frx_example_truth("spine")
#> # A tibble: 12 × 9
#>    phantom         level label ha_mm hm_mm hp_mm canal_area_mm2 trabecular_hu
#>    <chr>           <chr> <dbl> <dbl> <dbl> <dbl>          <dbl>         <dbl>
#>  1 spine_wedge     L3       22    26    26    26            276           140
#>  2 spine_wedge     L2       21    17    21    25            276           140
#>  3 spine_wedge     L1       20    26    26    26            276           140
#>  4 spine_biconcave L3       22    26    26    26            276           140
#>  5 spine_biconcave L2       21    26    20    26            276           140
#>  6 spine_biconcave L1       20    26    26    26            276           140
#>  7 spine_crush     L3       22    26    26    26            276           140
#>  8 spine_crush     L2       21    14    14    14            276           140
#>  9 spine_crush     L1       20    26    26    26            276           140
#> 10 spine_burst     L3       22    26    26    26            276           140
#> 11 spine_burst     L2       21    20    20    20            208           140
#> 12 spine_burst     L1       20    26    26    26            276           140
#> # ℹ 1 more variable: wedge_angle_deg <dbl>
frx_example_truth("measures")
#> # A tibble: 20 × 5
#>    phantom         measure                   value unit     note                
#>    <chr>           <chr>                     <dbl> <chr>    <chr>               
#>  1 spine_wedge     canal_compromise_pct       0    %        L2 minimum canal ar…
#>  2 spine_biconcave canal_compromise_pct       0    %        L2 minimum canal ar…
#>  3 spine_crush     canal_compromise_pct       0    %        L2 minimum canal ar…
#>  4 spine_burst     canal_compromise_pct      24.6  %        L2 minimum canal ar…
#>  5 pelvis_apc      right_hip_rotation        12    degree   external rotation a…
#>  6 pelvis_apc      right_hip_centroid_shift  15.1  mm       centroid of the int…
#>  7 pelvis_apc      symphysis_diastasis       35.1  mm       distance between th…
#>  8 pelvis_apc      fragment_count             4    count    sacrum, left hip, l…
#>  9 femoral_neck    pauwels_angle             55    degree   coronal trace of th…
#> 10 femoral_neck    fracture_gap               3    mm       distraction perpend…
#> 11 femoral_neck    shear_displacement         4    mm       displacement along …
#> 12 femoral_neck    head_translation           5    mm       length of the displ…
#> 13 articular       gap_1_2                    2    mm       gap between fragmen…
#> 14 articular       step_off_1_3               3    mm       depression of fragm…
#> 15 articular       gap_area                  80    mm2      articular gap 2 mm …
#> 16 shaft_callus    callus_volume             10.3  mL       callus voxels; anal…
#> 17 shaft_callus    callus_hu                450    HU       mean HU of the call…
#> 18 shaft_callus    bridged_quadrants          3    count    of 4; posterior qua…
#> 19 shaft_callus    bridged_fraction           0.75 fraction 4 sectors           
#> 20 shaft_callus    fracture_level            60    mm       world z of the frac…
read_landmarks(frx_example("radius_pa"))
#> # A tibble: 5 × 4
#>   name               x     y     z
#>   <chr>          <dbl> <dbl> <dbl>
#> 1 shaft_proximal  313.  819.    NA
#> 2 shaft_distal    278.  421.    NA
#> 3 radial_styloid  389.  100     NA
#> 4 ulnar_corner    141.  232.    NA
#> 5 ulnar_head      100   226.    NA
```
