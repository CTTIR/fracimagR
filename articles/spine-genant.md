# Vertebral fractures: heights, Genant grades and the spinal canal

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

``` r

library(fracimagR)
library(ggplot2)
```

In the semiquantitative method of Genant, vertebral fractures are graded
according to the loss of vertebral body height: grade 1 (mild) for 20-25
%, grade 2 (moderate) for 25-40 % and grade 3 (severe) for more than 40
%, and names its shape (wedge, biconcave, crush) by the height that is
reduced most (Genant et al. 1993). On CT the three heights can be
measured from a vertebra label map such as those of the VerSe datasets
(labels 1-25 and 28, see `frx_labels("verse")`) or of TotalSegmentator
([`totalseg_bones()`](https://cttir.github.io/fracimagR/reference/totalseg_bones.md)).

## Four phantom fractures

The package ships a lumbar segment L1-L3 in which L2 is fractured in
four ways. The phantom was built with known heights.

``` r

truth <- frx_example_truth("spine")
truth[truth$level == "L2", c("phantom", "ha_mm", "hm_mm", "hp_mm", "canal_area_mm2")]
#> # A tibble: 4 × 5
#>   phantom         ha_mm hm_mm hp_mm canal_area_mm2
#>   <chr>           <dbl> <dbl> <dbl>          <dbl>
#> 1 spine_wedge        17    21    25            276
#> 2 spine_biconcave    26    20    26            276
#> 3 spine_crush        14    14    14            276
#> 4 spine_burst        20    20    20            208
```

## Measuring the heights

[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
finds, for each vertebra, a local frame: the cranio-caudal axis through
the centroids of the neighbouring vertebral bodies and the
antero-posterior axis towards the body. In a band around the
mid-sagittal plane it measures the body height at 10 % (anterior, Ha),
50 % (middle, Hm) and 90 % (posterior, Hp) of the body depth. The
posterior elements are recognised and left out.

``` r

phantoms <- c("spine_wedge", "spine_biconcave", "spine_crush", "spine_burst")
h <- do.call(rbind, lapply(phantoms, function(p) {
  x <- vertebral_heights(frx_example(p, "mask"))
  cbind(phantom = p, x[x$name == "L2", c("ha_mm", "hm_mm", "hp_mm")])
}))
h
#>           phantom    ha_mm    hm_mm    hp_mm
#> 1     spine_wedge 17.00017 21.00017 25.00017
#> 2 spine_biconcave 26.00000 20.00000 26.00000
#> 3     spine_crush 14.00000 14.00000 14.00000
#> 4     spine_burst 20.00000 20.00000 20.00000
```

The measured heights agree with the truth to within a voxel (1 mm).

``` r

m <- frx_example("spine_wedge", "mask")
plot_vertebral_heights(frx_example("spine_wedge"), m,
                       heights = genant_from_mask(m))
```

![](spine-genant_files/figure-html/wedge-1.png)

## Genant grades

The reduction can be taken relative to the posterior height of the same
vertebra (`ref = "posterior"`, the usual choice for wedge and biconcave
fractures) or to the mean heights of the adjacent vertebrae
(`ref = "adjacent_mean"`), which also detects a uniform crush;
`ref = "both"` takes the larger of the two reductions. On the reference
masks of the VerSe’19 test split, `ref = "both"` with the default limits
agreed best with the readers’ grades (quadratically weighted kappa 0.81;
see the open-data validation article). The reference is an argument
because studies differ in this choice; report it.

``` r

grades <- do.call(rbind, lapply(phantoms, function(p) {
  x <- genant_from_mask(frx_example(p, "mask"), ref = "both")
  x$name <- paste(sub("spine_", "", p), x$name)
  x$label <- NULL
  x
}))
grades[grepl("L2", grades$name), c("name", "reduction_pct", "grade", "morphology")]
#> # A tibble: 4 × 4
#>   name         reduction_pct grade morphology
#>   <chr>                <dbl> <int> <chr>     
#> 1 wedge L2              34.7     2 wedge     
#> 2 biconcave L2          23.1     1 biconcave 
#> 3 crush L2              46.2     3 crush     
#> 4 burst L2              23.1     1 crush
```

``` r

plot_genant_chart(grades)
```

![](spine-genant_files/figure-html/genant-chart-1.png)

With the posterior reference the uniform crush keeps all three heights
equal and is graded 0; only the comparison with the neighbours shows it:

``` r

genant_from_mask(frx_example("spine_crush", "mask"))[, c("name", "grade")]
#> # A tibble: 3 × 2
#>   name  grade
#>   <chr> <int>
#> 1 L1        0
#> 2 L2        0
#> 3 L3        0
```

The grade boundaries can be changed (`thresholds`) and the handling of
values exactly at a boundary chosen (`boundary`).
[`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md)
takes heights measured elsewhere, for example by a reader on a sagittal
reformat.

## Kyphosis and canal compromise

[`kyphosis_angle()`](https://cttir.github.io/fracimagR/reference/kyphosis_angle.md)
fits planes to the superior and inferior endplates and returns the angle
between them. If `upper` and `lower` refer to different vertebrae, the
result is a segmental angle.
[`canal_compromise()`](https://cttir.github.io/fracimagR/reference/canal_compromise.md)
compares the smallest cross-section of the spinal canal at the injured
level with the canal at the neighbouring levels (Keynan et al. 2006).

``` r

kyphosis_angle(frx_example("spine_wedge", "mask"), 21)[, c("upper", "lower", "angle_deg")]
#> # A tibble: 1 × 3
#>   upper lower angle_deg
#>   <int> <int>     <dbl>
#> 1    21    21      17.7
canal_compromise(frx_example("spine_burst", "mask"), 21)
#> # A tibble: 3 × 5
#>   label role     canal_area_mm2 n_slices compromise_pct
#>   <int> <chr>             <dbl>    <int>          <dbl>
#> 1    21 injured             208       18           24.6
#> 2    20 adjacent            276       18           NA  
#> 3    22 adjacent            276       18           NA
```

``` r

burst <- frx_example("spine_burst")
bm <- frx_example("spine_burst", "mask")
plot_slice(burst, bm, labels = frx_labels("verse"), plane = "axial",
           slice = 57, window = "bone")
```

![](spine-genant_files/figure-html/burst-1.png)

The retropulsed fragment fills a quarter of the canal at L2 (truth 24.6
%).

## Opportunistic bone density

Trabecular attenuation of L1 on CT is used as an opportunistic screen
for low bone density, with 160 HU and 110 HU often quoted as thresholds
(Pickhardt et al. 2013).
[`l1_trabecular_hu()`](https://cttir.github.io/fracimagR/reference/l1_trabecular_hu.md)
reads an eroded core of the vertebral body:

``` r

l1_trabecular_hu(frx_example("spine_wedge"), m)
#> # A tibble: 1 × 8
#>   label mean_hu sd_hu median_hu n_voxels volume_ml le_160 le_110
#>   <int>   <dbl> <dbl>     <dbl>    <int>     <dbl> <lgl>  <lgl> 
#> 1    20     140     0       140     9440      9.44 TRUE   FALSE
```

## References

- Genant HK, Wu CY, van Kuijk C, Nevitt MC (1993). Vertebral fracture
  assessment using a semiquantitative technique. *J Bone Miner Res*
  8:1137-1148. <doi:10.1002/jbmr.5650080915>
- Keynan O, Fisher CG, Vaccaro A, et al. (2006). Radiographic
  measurement parameters in thoracolumbar fractures. *Spine*
  31:E156-E165. <doi:10.1097/01.brs.0000201261.94907.0d>
- Pickhardt PJ, Pooler BD, Lauder T, et al. (2013). Opportunistic
  screening for osteoporosis using abdominal computed tomography scans
  obtained for other indications. *Ann Intern Med* 158:588-595.
  <doi:10.7326/0003-4819-158-8-201304160-00003>
