# Radiograph geometry: distal radius, calcaneus, hip and ankle

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

``` r

library(fracimagR)
library(ggplot2)
```

Many fracture measurements on plain radiographs are based on simple
geometric relationships between a few points placed by the reader, a
shaft axis, a perpendicular and an angle. `fracimagR` measures them from
landmark tables, so the same code serves teaching, reader studies and
the checking of automatic landmark detectors. This vignette uses
synthetic landmark sets with known answers that ship with the package
(0.1 mm per pixel).

``` r

ph <- function(f) {
  read_landmarks(system.file("extdata", "phantom", f, package = "fracimagR"))
}
truth <- read.csv(system.file("extdata", "phantom", "truth_radiograph.csv",
                              package = "fracimagR"))
truth[, c("set", "measure", "value", "unit")]
#>                  set                           measure value unit
#> 1          radius_pa                radial_inclination    23  deg
#> 2          radius_pa                     radial_height    11   mm
#> 3          radius_pa                    ulnar_variance     1   mm
#> 4     radius_lateral                        volar_tilt   -15  deg
#> 5  calcaneus_lateral                      bohler_angle    30  deg
#> 6  calcaneus_lateral                     gissane_angle   120  deg
#> 7             hip_ap          pauwels_angle_horizontal    63  deg
#> 8             hip_ap pauwels_angle_shaft_perpendicular    55  deg
#> 9             hip_ap            garden_alignment_index   160  deg
#> 10           hip_tad                 tip_apex_distance    22   mm
#> 11     ankle_mortise                medial_clear_space     3   mm
#> 12     ankle_mortise          tibiofibular_clear_space     4   mm
```

## Landmarks

[`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
lists the points each measurement needs, with a short description of
where to place them. Landmarks can be collected in any viewer and saved
as a CSV (`name`, `x`, `y` in pixels, `y` downwards) or as a 3D Slicer
markups file (`.fcsv`, `.mrk.json`), which
[`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md)
reads.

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
pa <- ph("landmarks_radius_pa.csv")
pa
#> # A tibble: 5 × 4
#>   name               x     y     z
#>   <chr>          <dbl> <dbl> <dbl>
#> 1 shaft_proximal  313.  819.    NA
#> 2 shaft_distal    278.  421.    NA
#> 3 radial_styloid  389.  100     NA
#> 4 ulnar_corner    141.  232.    NA
#> 5 ulnar_head      100   226.    NA
```

## Distal radius

Radial inclination, radial height and ulnar variance come from the
posteroanterior view, volar tilt from the lateral view. Every measure is
taken in the frame of the radial shaft axis, so a left or a right wrist,
a flipped image or a rotated forearm give the same numbers.

``` r

c(inclination = radial_inclination(pa, pixel_spacing = 0.1),
  height = radial_height(pa, pixel_spacing = 0.1),
  ulnar_variance = ulnar_variance(pa, pixel_spacing = 0.1))
#>    inclination         height ulnar_variance 
#>             23             11              1
lat <- ph("landmarks_radius_lateral.csv")
volar_tilt(lat, pixel_spacing = 0.1)
#> [1] -15
```

The figures draw the shaft axis (blue), the perpendiculars that define
each measure (green) and the measured lines (orange). The landmarks are
placed on a simple synthetic radiograph constructed from the same
geometry.

``` r

plot_radiograph_landmarks(pa, image = img_pa, pixel_spacing = 0.1) +
  ggtitle("Distal radius, posteroanterior view")
```

![](radiograph-geometry_files/figure-html/radius-pa-1.png)

``` r

plot_radiograph_landmarks(lat, image = img_lat, pixel_spacing = 0.1) +
  ggtitle("Distal radius, lateral view", "15 degrees of dorsal tilt")
```

![](radiograph-geometry_files/figure-html/radius-lateral-1.png)

[`distal_radius_panel()`](https://cttir.github.io/fracimagR/reference/distal_radius_panel.md)
puts the four parameters next to approximate reference ranges
([`distal_radius_normals()`](https://cttir.github.io/fracimagR/reference/distal_radius_normals.md);
replace them with the values of your own reference population) and adds
the radiographic thresholds of the AAOS guideline and the instability
factors of Lafontaine et al.

``` r

panel <- distal_radius_panel(pa, lat, pixel_spacing = 0.1,
                             reference_height = 12, age = 67,
                             dorsal_comminution = TRUE)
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
#> 2 dorsal_comminution         TRUE   
#> 3 intra_articular            NA     
#> 4 ulnar_fracture             NA     
#> 5 age_gt_60                  TRUE
```

The chart identifies parameters outside the reference range before and
after a simulated reduction restoring 8 degrees of volar tilt.

``` r

reduced <- lat
i <- reduced$name == "dorsal_rim"
v <- reduced[reduced$name == "volar_rim", c("x", "y")]
# rotate the dorsal rim about the volar rim until the tilt is +8 degrees
rot <- function(p, c0, a) {
  a <- a * pi / 180
  d <- p - c0
  c0 + c(cos(a) * d[1] - sin(a) * d[2], sin(a) * d[1] + cos(a) * d[2])
}
for (a in seq(0, 40, by = 0.01)) {
  cand <- reduced
  cand[i, c("x", "y")] <- as.list(rot(unlist(lat[i, c("x", "y")]), unlist(v), -a))
  if (volar_tilt(cand, 0.1) >= 8) break
}
after <- distal_radius_panel(pa, cand, pixel_spacing = 0.1)
both <- rbind(cbind(panel, stage = "injury"), cbind(after, stage = "after reduction"))
both$stage <- factor(both$stage, c("injury", "after reduction"))
ggplot(both, aes(y = stage)) +
  geom_rect(aes(xmin = low, xmax = high, ymin = -Inf, ymax = Inf),
            data = panel, inherit.aes = FALSE, fill = "#009E73", alpha = 0.15) +
  geom_point(aes(x = value, colour = within_reference), size = 3) +
  scale_colour_manual(values = c(`TRUE` = "#0072B2", `FALSE` = "#D55E00"),
                      name = "within reference") +
  facet_wrap(~ measure, scales = "free_x", nrow = 1) +
  labs(x = NULL, y = NULL) +
  theme_frx()
```

![](radiograph-geometry_files/figure-html/reference-chart-1.png)

## Calcaneus

The Boehler angle is signed: it turns negative when the posterior facet
sinks below the line from the anterior process to the tuberosity, as in
a depressed joint fracture. The definition of the Gissane angle varies
between sources; compare it only with references that use the same
landmarks.

``` r

cal <- ph("landmarks_calcaneus_lateral.csv")
c(boehler = bohler_angle(cal), gissane = gissane_angle(cal))
#> boehler gissane 
#>      30     120
depressed <- cal
j <- depressed$name == "posterior_facet"
depressed$y[j] <- depressed$y[j] + 70   # 7 mm lower
bohler_angle(depressed)
#> [1] 9.6296
```

``` r

plot_radiograph_landmarks(cal, pixel_spacing = 0.1) +
  ggtitle("Calcaneus: intact posterior facet")
```

![](radiograph-geometry_files/figure-html/calcaneus-1.png)

``` r

plot_radiograph_landmarks(depressed, pixel_spacing = 0.1,
                          measures = "bohler") +
  ggtitle("Calcaneus: posterior facet depressed by 7 mm")
```

![](radiograph-geometry_files/figure-html/calcaneus-2.png)

## Femoral neck and hip fixation

The Pauwels angle of the fracture line depends on its reference: the
original horizontal or a perpendicular to the femoral shaft axis. In the
phantom the shaft is tilted by 8 degrees, so the two definitions differ
by 8 degrees;
[`pauwels()`](https://cttir.github.io/fracimagR/reference/pauwels.md)
turns either angle into the Pauwels type.

``` r

hip <- ph("landmarks_hip_ap.csv")
c(horizontal = pauwels_angle(hip, "horizontal"),
  shaft_perpendicular = pauwels_angle(hip, "shaft_perpendicular"),
  garden_index = garden_alignment_index(hip))
#>          horizontal shaft_perpendicular        garden_index 
#>                  63                  55                 160
```

``` r

plot_radiograph_landmarks(hip, pixel_spacing = 0.1,
                          measures = c("pauwels", "garden_alignment", "tip_apex")) +
  ggtitle("Proximal femur", "Pauwels angle, Garden alignment index and lag screw")
```

![](radiograph-geometry_files/figure-html/hip-1.png)

The tip-apex distance adds the distances from the tip of the lag screw
to the apex of the femoral head on the anteroposterior and lateral
views, each corrected for magnification with the known screw diameter.

``` r

tip_apex_distance(hip, ph("landmarks_hip_lateral.csv"), true_diameter = 10.5)
#> # A tibble: 1 × 4
#>   x_ap_mm x_lat_mm tad_mm above_threshold
#>     <dbl>    <dbl>  <dbl> <lgl>          
#> 1    12.0     10.0   22.0 FALSE
```

## Ankle mortise

Clear spaces are measured parallel to the tibial plafond. No threshold
is applied unless one is given, because limits vary with the source,
projection and loading.

``` r

ank <- ph("landmarks_ankle_mortise.csv")
medial_clear_space(ank, pixel_spacing = 0.1, threshold = 4)
#> [1] 3
#> attr(,"above_threshold")
#> [1] FALSE
plot_radiograph_landmarks(ank, pixel_spacing = 0.1) +
  ggtitle("Ankle mortise")
```

![](radiograph-geometry_files/figure-html/ankle-1.png)

## Radiographs and annotations

[`read_radiograph()`](https://cttir.github.io/fracimagR/reference/read_radiograph.md)
reads PNG (including the 16-bit images of GRAZPEDWRI-DX), JPEG and DICOM
radiographs; for DICOM the pixel spacing is taken from the file.
[`read_annotations()`](https://cttir.github.io/fracimagR/reference/read_annotations.md)
turns COCO, YOLO, Pascal VOC, VGG and Supervisely (GRAZPEDWRI-DX)
annotations into one table, and
[`detection_metrics()`](https://cttir.github.io/fracimagR/reference/detection_metrics.md)
compares detector output with them.

``` r

truth_boxes <- data.frame(image = c("a", "a", "b"),
                          xmin = c(10, 50, 5), ymin = c(10, 50, 5),
                          xmax = c(30, 80, 25), ymax = c(30, 80, 25))
pred <- data.frame(image = c("a", "a", "b", "b"),
                   xmin = c(11, 100, 6, 40), ymin = c(9, 100, 5, 40),
                   xmax = c(31, 120, 24, 60), ymax = c(31, 120, 26, 60),
                   score = c(0.9, 0.8, 0.7, 0.2))
detection_metrics(pred, truth_boxes, iou = 0.5)
#> # A tibble: 1 × 9
#>   class n_truth n_pred    tp    fp    fn precision recall    ap
#>   <chr>   <int>  <int> <int> <int> <int>     <dbl>  <dbl> <dbl>
#> 1 all         3      4     2     2     1       0.5  0.667 0.556
```

The measurement functions are research and teaching tools; they do not
replace the reading of the radiograph.
