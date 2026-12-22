# Getting started with fracimagR

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

``` r

library(fracimagR)
library(ggplot2)
```

`fracimagR` measures fractures on CT and radiographs for research and
teaching. All measurements are performed in R. Classifications are
implemented as vectorised functions. Radiographic measurements are based
on landmark tables and CT measurements on label maps (masks) in NIfTI,
MetaImage or DICOM. External segmentation programs (TotalSegmentator,
nnU-Net, YOLO) can be called as separate programs but are never needed.

The package has four layers:

| Layer | Examples |
|----|----|
| Classifications | [`ao_parse()`](https://cttir.github.io/fracimagR/reference/ao_parse.md), [`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md), [`tl_aosis()`](https://cttir.github.io/fracimagR/reference/aospine_tl.md), [`young_burgess()`](https://cttir.github.io/fracimagR/reference/young_burgess.md), [`garden()`](https://cttir.github.io/fracimagR/reference/garden.md), [`schatzker()`](https://cttir.github.io/fracimagR/reference/schatzker.md), [`rust()`](https://cttir.github.io/fracimagR/reference/rust.md) |
| Radiograph geometry | [`radial_inclination()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`volar_tilt()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`bohler_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md), [`tip_apex_distance()`](https://cttir.github.io/fracimagR/reference/tip_apex_distance.md) |
| CT measures | [`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md), [`canal_compromise()`](https://cttir.github.io/fracimagR/reference/canal_compromise.md), [`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md), [`fracture_gap()`](https://cttir.github.io/fracimagR/reference/fracture_gap.md), [`step_off()`](https://cttir.github.io/fracimagR/reference/step_off.md), [`fragment_displacement()`](https://cttir.github.io/fracimagR/reference/fragment_displacement.md), [`callus_volume()`](https://cttir.github.io/fracimagR/reference/callus_volume.md) |
| Images and data | [`read_image()`](https://cttir.github.io/fracimagR/reference/frx_image.md), [`read_mha()`](https://cttir.github.io/fracimagR/reference/read_mha.md), [`read_dicom_series()`](https://cttir.github.io/fracimagR/reference/read_dicom_series.md), [`read_dicom_seg()`](https://cttir.github.io/fracimagR/reference/read_dicom_seg.md), [`read_radiograph()`](https://cttir.github.io/fracimagR/reference/read_radiograph.md), [`read_annotations()`](https://cttir.github.io/fracimagR/reference/read_annotations.md), [`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md) |

Rib fractures and chest injuries are covered by the sibling package
thoraximagR, spinal cord compression by scimagR.

## Synthetic phantoms with known answers

Every CT measure can be checked on a small synthetic phantom shipped
with the package.
[`frx_example()`](https://cttir.github.io/fracimagR/reference/frx_example.md)
returns the path of an image or its mask,
[`frx_example_truth()`](https://cttir.github.io/fracimagR/reference/frx_example.md)
the values the phantom was built with.

``` r

frx_example_truth("spine")[1:3, ]
#> # A tibble: 3 × 9
#>   phantom     level label ha_mm hm_mm hp_mm canal_area_mm2 trabecular_hu
#>   <chr>       <chr> <dbl> <dbl> <dbl> <dbl>          <dbl>         <dbl>
#> 1 spine_wedge L3       22    26    26    26            276           140
#> 2 spine_wedge L2       21    17    21    25            276           140
#> 3 spine_wedge L1       20    26    26    26            276           140
#> # ℹ 1 more variable: wedge_angle_deg <dbl>
```

## Classifications

Classifications check their input and return one value per case.

``` r

ao_parse(c("31B2.1", "2R3A2.1", "23r-M/2.1"))[, c("code", "bone_name", "segment_name", "type", "group")]
#> # A tibble: 3 × 5
#>   code      bone_name segment_name   type  group
#>   <chr>     <chr>     <chr>          <chr> <int>
#> 1 31B2.1    femur     proximal femur B         2
#> 2 2R3A2.1   radius    distal radius  A         2
#> 3 23r-M/2.1 radius    distal radius  NA       NA
genant_grade(ha = c(26, 17, 14), hm = c(26, 21, 14), hp = c(26, 25, 14))[
  , c("reduction_pct", "grade", "morphology")]
#> # A tibble: 3 × 3
#>   reduction_pct grade morphology
#>           <dbl> <int> <chr>     
#> 1             0     0 normal    
#> 2            32     2 wedge     
#> 3             0     0 normal
pauwels(c(25, 45, 60))
#> [1] "I"   "II"  "III"
#> attr(,"ref")
#> [1] "horizontal"
garden(complete = c(FALSE, TRUE, TRUE), displacement = c(NA, "none", "full"))
#> [1] "I"  "II" "IV"
```

## A vertebral fracture measured on CT

[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
builds a local frame for each vertebra of a label map and measures the
anterior, middle and posterior body heights;
[`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md)
adds the Genant grade.

``` r

mask <- frx_example("spine_wedge", "mask")
g <- genant_from_mask(mask)
g[, c("name", "ha_mm", "hm_mm", "hp_mm", "grade", "morphology")]
#> # A tibble: 3 × 6
#>   name  ha_mm hm_mm hp_mm grade morphology
#>   <chr> <dbl> <dbl> <dbl> <int> <chr>     
#> 1 L1     26.0  26.0  26.0     0 normal    
#> 2 L2     17.0  21.0  25.0     2 wedge     
#> 3 L3     26.1  26.1  26.1     0 normal
plot_vertebral_heights(frx_example("spine_wedge"), mask, heights = g)
```

![](getting-started_files/figure-html/spine-1.png)

## Pelvic fracture fragments

[`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md)
separates bone fragments of a CT by threshold and connected components;
[`fragment_displacement()`](https://cttir.github.io/fracimagR/reference/fragment_displacement.md)
registers a fragment to its mirrored counterpart.

``` r

ct <- frx_example("pelvis_apc")
fr <- label_fragments(ct, opening_mm = 0)
attr(fr, "fragments")
#> # A tibble: 4 × 3
#>   label region volume_ml
#>   <int>  <int>     <dbl>
#> 1     1     NA     509. 
#> 2     2     NA     147  
#> 3     3     NA     124. 
#> 4     4     NA      22.3
mesh <- bone_mesh(frx_example("pelvis_apc", "mask"),
                  labels = frx_labels("pengwin2024"))
plot_mesh_3d(mesh, azimuth = 90, elevation = 15, legend = FALSE,
             title = "Pelvic ring phantom, anterior view")
```

![](getting-started_files/figure-html/pelvis-1.png)

## Radiograph geometry

For radiographic measurements, landmarks are supplied as tables of pixel
coordinates, for example after export from an annotation tool or 3D
Slicer.

``` r

pa <- read_landmarks(frx_example("radius_pa"))
radial_inclination(pa, pixel_spacing = 0.1)
#> [1] 23
plot_radiograph_landmarks(pa, pixel_spacing = 0.1) +
  ggtitle("Distal radius landmarks")
```

![](getting-started_files/figure-html/radius-1.png)

## Where to go next

- [`vignette("classifications")`](https://cttir.github.io/fracimagR/articles/classifications.md):
  all classification encoders.
- [`vignette("spine-genant")`](https://cttir.github.io/fracimagR/articles/spine-genant.md):
  vertebral heights, Genant grades, kyphosis and canal compromise.
- [`vignette("pelvic-fragments")`](https://cttir.github.io/fracimagR/articles/pelvic-fragments.md):
  fragments, gaps, step-offs and displacement.
- [`vignette("radiograph-geometry")`](https://cttir.github.io/fracimagR/articles/radiograph-geometry.md):
  distal radius, calcaneus, hip and ankle.
- [`vignette("healing")`](https://cttir.github.io/fracimagR/articles/healing.md):
  callus volume and cortical bridging.
- [`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md):
  open datasets with their licences.
