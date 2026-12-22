# Fracture healing: callus volume and cortical bridging

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

``` r

library(fracimagR)
library(ggplot2)
```

Radiographic assessment of long-bone fracture union is based on bridging
callus across the cortices, as summarised by the RUST and modified RUST
scores ([`rust()`](https://cttir.github.io/fracimagR/reference/rust.md),
[`mrust()`](https://cttir.github.io/fracimagR/reference/rust.md)). CT
shows the callus in 3D and allows it to be measured. No open dataset of
serial healing CTs exists, so this vignette uses the shaft phantom: a
tubular diaphysis with a 3 mm transverse gap and callus around three of
its four quadrants (the posterior quadrant is open).

``` r

ct <- frx_example("shaft_callus")
tr <- frx_example_truth("measures")
tr[tr$phantom == "shaft_callus", c("measure", "value", "unit")]
#> # A tibble: 5 × 3
#>   measure            value unit    
#>   <chr>              <dbl> <chr>   
#> 1 callus_volume      10.3  mL      
#> 2 callus_hu         450    HU      
#> 3 bridged_quadrants   3    count   
#> 4 bridged_fraction    0.75 fraction
#> 5 fracture_level     60    mm
```

## Callus volume and density

[`callus_volume()`](https://cttir.github.io/fracimagR/reference/callus_volume.md)
finds the bone axis from the dense cortex, places the fracture where the
cortex is thinnest along that axis (or uses a specified point), and
counts voxels in the callus attenuation range (default 150-800 HU)
within 10 mm of the cortex and within 25 mm of the fracture plane. The
thresholds are not standardised; report them with the results.

``` r

cv <- callus_volume(ct)
cv
#> # A tibble: 1 × 9
#>   volume_ml mean_hu sd_hu median_hu hu_ml n_voxels fracture_x fracture_y
#>       <dbl>   <dbl> <dbl>     <dbl> <dbl>    <int>      <dbl>      <dbl>
#> 1      10.3     450     0       450  4644    10320          0          0
#> # ℹ 1 more variable: fracture_z <dbl>
```

``` r

callus <- attr(cv, "mask")
patchwork::wrap_plots(
  plot_slice(ct, callus, plane = "coronal", window = "bone",
             labels = data.frame(label = 1, name = "callus", colour = "#009E73")),
  plot_slice(ct, callus, plane = "axial", slice = 66, window = "bone",
             labels = data.frame(label = 1, name = "callus", colour = "#009E73")),
  ncol = 2)
```

![](healing_files/figure-html/callus-1.png)

## Cortical bridging

[`cortical_bridging()`](https://cttir.github.io/fracimagR/reference/cortical_bridging.md)
divides the bone into sectors around its axis (four by default:
anterior, right, posterior, left) and calls a sector bridged when every
slice within `zone_mm` of the fracture contains bone in it. The four
sectors correspond to the four cortices scored by RUST.

``` r

b <- cortical_bridging(ct)
b
#> # A tibble: 4 × 5
#>   sector centre_deg name      bridged min_voxels
#>    <int>      <dbl> <chr>     <lgl>        <int>
#> 1      1          0 anterior  TRUE           116
#> 2      2         90 right     TRUE           116
#> 3      3        180 posterior FALSE            0
#> 4      4        270 left      TRUE           112
attr(b, "bridged_fraction")
#> [1] 0.75
```

``` r

ggplot(b, aes(x = factor(name, levels = name), y = min_voxels,
              fill = bridged)) +
  geom_col(width = 0.6) +
  scale_fill_manual(values = c(`TRUE` = "#009E73", `FALSE` = "#D55E00")) +
  labs(x = NULL, y = "Fewest bone voxels in a slice",
       title = "Bridging by quadrant") +
  theme_frx()
```

![](healing_files/figure-html/sectors-1.png)

A reader scoring radiographs of this phantom would see bridging callus
at the medial and lateral cortices (anteroposterior view) and at the
anterior cortex (lateral view), and no callus at the posterior cortex.
In RUST a cortex scores 1 (no callus), 2 (callus, fracture line visible)
or 3 (bridging callus, no fracture line):

``` r

rust(ap_medial = 3, ap_lateral = 3, lat_anterior = 3, lat_posterior = 1)
#> # A tibble: 1 × 5
#>   ap_medial ap_lateral lat_anterior lat_posterior total
#>       <int>      <int>        <int>         <int> <int>
#> 1         3          3            3             1    10
mrust(ap_medial = 3, ap_lateral = 3, lat_anterior = 3, lat_posterior = 1)
#> # A tibble: 1 × 6
#>   ap_medial ap_lateral lat_anterior lat_posterior total union
#>       <int>      <int>        <int>         <int> <int> <lgl>
#> 1         3          3            3             1    10 FALSE
```

## References

- Nicholson JA, Fox B, Dhir R, Simpson AHRW, Robinson CM (2021). The
  accuracy of computed tomography for clavicle non-union evaluation.
  *Shoulder Elbow* 13:195-204. <doi:10.1177/1758573219884067>
- Whelan DB, Bhandari M, Stephen D, et al. (2010). Development of the
  radiographic union score for tibial fractures for the assessment of
  tibial fracture healing after intramedullary fixation. *J Trauma*
  68:629-632. <doi:10.1097/TA.0b013e3181a7c16d>
- Litrenta J, Tornetta P, Mehta S, et al. (2015). Determination of
  radiographic healing: an assessment of consistency using RUST and
  modified RUST in metadiaphyseal fractures. *J Orthop Trauma*
  29:516-520. <doi:10.1097/BOT.0000000000000390>
