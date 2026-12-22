# Fracture fragments on CT: labelling, gaps, step-offs and displacement

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

``` r

library(fracimagR)
library(ggplot2)
```

Although displacement of fracture fragments guides treatment decisions,
its assessment is usually confined to a few distances measured on
selected 2D slices. With fragment label maps (drawn by a reader,
predicted by a model such as one trained on PENGWIN, or separated by
[`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md))
the same quantities can be measured in 3D and reproducibly.

## Labelling fragments

[`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md)
thresholds bone
([`bone_mask_hu()`](https://cttir.github.io/fracimagR/reference/bone_mask_hu.md)),
optionally opens the mask to cut thin bridges, and numbers the connected
parts by volume. On the pelvic ring phantom (an anteroposterior
compression injury with an externally rotated right hemipelvis and a
left pubic fragment) it finds the four parts the phantom was built from:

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
truth <- frx_example("pelvis_apc", "mask")
instance_agreement(truth, fr)
#> # A tibble: 1 × 9
#>   n_truth n_pred    tp    fp    fn    pq matched_dice mean_best_dice count_equal
#>     <int>  <int> <int> <int> <int> <dbl>        <dbl>          <dbl> <lgl>      
#> 1       4      4     4     0     0     1            1              1 TRUE
```

[`instance_agreement()`](https://cttir.github.io/fracimagR/reference/instance_agreement.md)
matches fragments by overlap regardless of their label numbers and
reports panoptic quality and Dice, the measures used by the PENGWIN
challenge (Sang et al. 2026).

## 3D views

``` r

lab <- frx_labels("pengwin2024")
mesh <- bone_mesh(truth, labels = lab)
patchwork::wrap_plots(
  plot_mesh_3d(mesh, azimuth = 90, elevation = 15, legend = FALSE,
               title = "Anterior"),
  plot_mesh_3d(mesh, azimuth = 90, elevation = 80, title = "From above"),
  ncol = 1)
```

![](pelvic-fragments_files/figure-html/mesh-1.png)

In R Markdown and on the package website, `view_3d(mesh)` gives the same
scene as an interactive, rotatable widget, and `view_ct(ct, truth)`
links it to the CT slices.

## Displacement against the mirrored side

For a unilateral injury the intact side is the best template.
[`fragment_displacement()`](https://cttir.github.io/fracimagR/reference/fragment_displacement.md)
mirrors the intact hemipelvis across the mid-sagittal plane (fitted to
the sacrum in this example), registers the injured hemipelvis onto it
with a trimmed rigid ICP
([`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md)),
and reports the rotation and translation needed to reduce it:

``` r

d <- fragment_displacement(truth, moving = 21, reference = c(11, 12),
                           midline = 1)
d[, c("rotation_deg", "rot_z_deg", "translation_mm", "rmse_mm", "converged")]
#> # A tibble: 1 × 5
#>   rotation_deg rot_z_deg translation_mm rmse_mm converged
#>          <dbl>     <dbl>          <dbl>   <dbl> <lgl>    
#> 1         11.9     -11.9           15.4   0.895 TRUE
tr <- frx_example_truth("measures")
tr[tr$phantom == "pelvis_apc", c("measure", "value", "unit")]
#> # A tibble: 4 × 3
#>   measure                  value unit  
#>   <chr>                    <dbl> <chr> 
#> 1 right_hip_rotation        12   degree
#> 2 right_hip_centroid_shift  15.1 mm    
#> 3 symphysis_diastasis       35.1 mm    
#> 4 fragment_count             4   count
```

## Gaps and contacts

[`fragment_contacts()`](https://cttir.github.io/fracimagR/reference/fragment_contacts.md)
lists every pair of fragments that touch or lie within a few
millimetres, with the smallest gap and the contact area.

``` r

fragment_contacts(truth, max_gap_mm = 5)
#> # A tibble: 2 × 5
#>   label_a label_b gap_mm contact_mm2 n_close
#>     <int>   <int>  <dbl>       <dbl>   <int>
#> 1       1      11      2           0     195
#> 2      11      12      4           0     149
```

## Articular gap and step-off

Joint surfaces are judged by the gap between fragments and by the
step-off, the height difference across a fracture line (Matta 1996;
[`matta_reduction()`](https://cttir.github.io/fracimagR/reference/matta_reduction.md)).
The articular phantom is a block whose top is the joint surface:
fragment 2 is split off by a 2 mm gap, fragment 3 is depressed by 3 mm.

``` r

art <- frx_example("articular", "mask")
fracture_gap(art, 1, 2, surface = "articular", up = c(0, 0, 1))
#> # A tibble: 1 × 7
#>       a     b n_points gap_min_mm gap_median_mm gap_mean_mm gap_max_mm
#>   <int> <int>    <int>      <dbl>         <dbl>       <dbl>      <dbl>
#> 1     1     2       40          2             2           2          2
step_off(art, 1, 3, up = c(0, 0, 1))
#> # A tibble: 1 × 7
#>       a     b step_mm step_abs_mm   n_a   n_b plane_rms_mm
#>   <int> <int>   <dbl>       <dbl> <int> <int>        <dbl>
#> 1     1     3   -3.00        3.00   360   200     1.10e-14
gap_area_3d(art, up = c(0, 0, 1))
#> # A tibble: 1 × 3
#>   gap_area_mm2 surface_area_mm2 gap_fraction
#>          <dbl>            <dbl>        <dbl>
#> 1           76             2396       0.0317
```

[`gap_area_3d()`](https://cttir.github.io/fracimagR/reference/gap_area_3d.md)
projects the joint surface onto a plane and measures the area of the
gaps between the fragments, the 3D gap area of Meesters et al. (2019)
and Assink et al. (2023). The height map shows both findings at once:

``` r

plot_articular_map(art, up = c(0, 0, 1), reference = 1)
```

![](pelvic-fragments_files/figure-html/map-1.png)

``` r

matta_reduction(c(2, 3))
#> [1] "imperfect" "imperfect"
```

## Fracture plane and Pauwels angle

[`fracture_plane()`](https://cttir.github.io/fracimagR/reference/fracture_plane.md)
fits a plane to the facing surfaces of two fragments. For the femoral
neck phantom, built with a Pauwels angle of 55 degrees and 3 mm of
distraction:

``` r

fn <- frx_example("femoral_neck", "mask")
fp <- fracture_plane(fn, 1, 2, shaft_axis = c(0, 0, 1))
fp[, c("coronal_angle_deg", "rms_mm")]
#> # A tibble: 1 × 2
#>   coronal_angle_deg rms_mm
#>               <dbl>  <dbl>
#> 1              57.4   2.21
pauwels(fp$coronal_angle_deg)
#> [1] "III"
#> attr(,"ref")
#> [1] "horizontal"
fracture_gap(fn, 1, 2)[, c("gap_median_mm", "gap_max_mm")]
#> # A tibble: 1 × 2
#>   gap_median_mm gap_max_mm
#>           <dbl>      <dbl>
#> 1          2.77       9.88
```

## References

- Sang Y, Liu Y, Yibulayimu S, et al. (2026). Benchmark of segmentation
  techniques for pelvic fracture in CT and X-ray: summary of the PENGWIN
  2024 challenge. *IEEE Trans Med Imaging* 45:2212-2228.
  <doi:10.1109/TMI.2025.3650126>
- Meesters AML, Kraeima J, Banierink H, et al. (2019). Introduction of a
  three-dimensional computed tomography measurement method for
  acetabular fractures. *PLoS One* 14:e0218612.
  <doi:10.1371/journal.pone.0218612>
- Assink N, Kraeima J, Meesters AML, et al. (2023). 3D assessment of
  initial fracture displacement of tibial plateau fractures is
  predictive for risk on conversion to total knee arthroplasty at
  long-term follow-up. *Eur J Trauma Emerg Surg* 49:867-874.
  <doi:10.1007/s00068-022-02139-y>
