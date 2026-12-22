# Fracture classifications as code

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

``` r

library(fracimagR)
library(ggplot2)
```

In fracture research, the same injury may be classified according to
several systems: AO/OTA codes in registries, Genant grades for vertebral
fractures, scores such as TLICS for treatment studies. In `fracimagR`
each classification is a vectorised function that checks its input,
refuses impossible values and cites its source in the help page. Where a
definition leaves room (a reference height, a boundary, a threshold
quoted differently by different authors) the choice is an argument with
a documented default, so it can be reported with the results.

The functions are for research and teaching. They encode definitions;
they do not make treatment decisions.

## AO/OTA codes

[`ao_parse()`](https://cttir.github.io/fracimagR/reference/ao_parse.md)
reads the 2018 grammar, the older hyphenated form and the pediatric
form, and returns one row per code.

``` r

codes <- c("2R3A2.1", "2R3C1.2", "31B2.1(a)[2]", "42A1b", "23-A2.1",
           "23r-M/2.1", "22u-D/4.1", "61B1", "44B1[3]", "2R3D2.1")
p <- ao_parse(codes)
p[, c("code", "format", "valid", "bone_name", "segment_name", "type",
      "group", "subgroup")]
#> # A tibble: 10 × 8
#>    code         format    valid bone_name      segment_name type  group subgroup
#>    <chr>        <chr>     <lgl> <chr>          <chr>        <chr> <int>    <int>
#>  1 2R3A2.1      2018      TRUE  radius         distal radi… A         2        1
#>  2 2R3C1.2      2018      TRUE  radius         distal radi… C         1        2
#>  3 31B2.1(a)[2] 2018      TRUE  femur          proximal fe… B         2        1
#>  4 42A1b        2018      TRUE  tibia          diaphyseal … A         1       NA
#>  5 23-A2.1      legacy    TRUE  radius and ul… distal radi… A         2        1
#>  6 23r-M/2.1    pediatric TRUE  radius         distal radi… NA       NA       NA
#>  7 22u-D/4.1    pediatric TRUE  ulna           diaphyseal … NA       NA       NA
#>  8 61B1         2018      TRUE  pelvis         pelvic ring  B         1       NA
#>  9 44B1[3]      2018      TRUE  tibia          malleolar s… B         1       NA
#> 10 NA           NA        FALSE NA             NA           NA       NA       NA
ao_describe(codes[1:4])
#> [1] "distal radius, type A (extra-articular), group 2, subgroup 1"   
#> [2] "distal radius, type C (complete articular), group 1, subgroup 2"
#> [3] "proximal femur, type B, group 2, subgroup 1, displaced"         
#> [4] "diaphyseal tibia, type A (simple), group 1, location b"
```

Invalid codes are kept with the reason, so they can be counted and
corrected rather than silently dropped:

``` r

p[!p$valid, c("input", "message")]
#> # A tibble: 1 × 2
#>   input   message                                            
#>   <chr>   <chr>                                              
#> 1 2R3D2.1 not an AO/OTA code (2018, legacy or pediatric form)
```

A registry export often holds several codes in one field; they are
split, and `id` points back to the record:

``` r

ao_parse(c("23r-M/2.1; 23u-M/2.1", "2R3A2.1"))[, c("id", "code")]
#> # A tibble: 3 × 2
#>      id code     
#>   <int> <chr>    
#> 1     1 23r-M/2.1
#> 2     1 23u-M/2.1
#> 3     2 2R3A2.1
```

A small demonstration set shows the kind of overview a parsed code
column gives at once:

``` r

demo <- c(rep("2R3A2.1", 9), rep("2R3C1.1", 4), rep("2U3A1.1", 3),
          rep("31B2.1", 5), rep("31A1.2", 6), rep("42A1b", 3),
          rep("42B2c", 2), rep("44B1.1", 5), rep("61B1.1", 3),
          rep("23r-M/2.1", 7), rep("23r-E/2.1", 2))
pd <- ao_parse(demo)
pd$type_label <- ifelse(pd$format == "pediatric",
                        paste("child", pd$child_region),
                        paste("type", pd$type))
pd$site <- ifelse(is.na(pd$segment_name), pd$bone_name, pd$segment_name)
ggplot(pd, aes(y = reorder(site, site, length), fill = type_label)) +
  geom_bar() +
  scale_fill_viridis_d(end = 0.9) +
  labs(x = "Fractures", y = NULL, fill = NULL,
       title = "Parsed AO/OTA codes by segment and type") +
  theme_frx()
```

![](classifications_files/figure-html/ao-chart-1.png)

The package ships code tables written for it (bone and segment names,
the generic meaning of the types A, B and C); it does not reproduce the
compendium. Segments with their own type definitions are parsed, and the
`message` column says that their meaning is not tabulated.

## Vertebral fractures: Genant grades

[`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md)
determines the reduction in height, grade and morphology type from the
anterior, middle and posterior heights of a vertebral body. The chart
shows the grade for every combination of the ratios Ha/Hp and Hm/Hp with
the posterior height as reference (the VerSe limits 20, 25 and 40 %).

``` r

grid <- expand.grid(ra = seq(0.4, 1.05, by = 0.005),
                    rm = seq(0.4, 1.05, by = 0.005))
g <- genant_grade(ha = grid$ra * 25, hm = grid$rm * 25, hp = 25)
grid$grade <- factor(g$grade, levels = 0:3,
                     labels = c("0 normal", "1 mild", "2 moderate", "3 severe"))
examples <- data.frame(ra = c(0.95, 0.72, 0.98, 0.55),
                       rm = c(0.93, 0.85, 0.70, 0.62),
                       what = c("normal", "wedge", "biconcave", "severe wedge"))
ggplot(grid, aes(ra, rm, fill = grade)) +
  geom_raster() +
  geom_point(data = examples, aes(ra, rm), inherit.aes = FALSE,
             shape = 21, fill = "white", size = 2.5) +
  geom_text(data = examples, aes(ra, rm, label = what), inherit.aes = FALSE,
            nudge_y = 0.03, size = 3.2) +
  scale_fill_manual(values = c("#E8EEF2", "#F2C14E", "#E07A2E", "#A63D40")) +
  coord_equal(expand = FALSE) +
  labs(x = "Anterior / posterior height (Ha/Hp)",
       y = "Middle / posterior height (Hm/Hp)", fill = "Genant grade",
       title = "Genant grades from height ratios") +
  theme_frx()
```

![](classifications_files/figure-html/genant-chart-1.png)

``` r

genant_grade(ha = c(25, 18, 24.5, 14), hm = c(24.5, 23, 18.5, 15),
             hp = c(25, 25, 25, 25))
#> # A tibble: 4 × 7
#>   reduction_anterior_pct reduction_middle_pct reduction_posterior_pct
#>                    <dbl>                <dbl>                   <dbl>
#> 1                      0                    2                       0
#> 2                     28                    8                       0
#> 3                      2                   26                       0
#> 4                     44                   40                       0
#> # ℹ 4 more variables: reduction_pct <dbl>, limiting_height <chr>, grade <int>,
#> #   morphology <chr>
```

With the posterior height as reference a crush, in which the whole body
loses height, cannot be seen. A reference from the adjacent normal
levels reveals it:

``` r

genant_grade(ha = 15, hm = 15, hp = 15, ref = "posterior")$grade
#> [1] 0
genant_grade(ha = 15, hm = 15, hp = 15, ref = "adjacent_mean",
             ref_height = 25)[, c("reduction_pct", "grade", "morphology")]
#> # A tibble: 1 × 3
#>   reduction_pct grade morphology
#>           <dbl> <int> <chr>     
#> 1            40     3 crush
```

The limits themselves are approximate in the original method. The
boundary rule and the thresholds are arguments:

``` r

r <- c(20, 25, 40)
data.frame(reduction_pct = r,
           verse = genant_from_ratio(r),
           upper_inclusive = genant_from_ratio(r, boundary = "upper_inclusive"))
#>   reduction_pct verse upper_inclusive
#> 1            20     1               0
#> 2            25     2               1
#> 3            40     3               2
```

[`grade_agreement()`](https://cttir.github.io/fracimagR/reference/grade_agreement.md)
compares grades, for example measured grades with a reader’s: exact
agreement, weighted kappa, and sensitivity and specificity for “grade 1
or more” and “grade 2 or more”.

``` r

reader <- c(0, 0, 1, 2, 3, 0, 1, 2, 0, 3)
measured <- c(0, 1, 1, 2, 2, 0, 0, 2, 0, 3)
grade_agreement(reader, measured, levels = 0:3)
#> # A tibble: 1 × 9
#>       n n_missing agreement kappa weights   sens_ge1 spec_ge1 sens_ge2 spec_ge2
#>   <int>     <int>     <dbl> <dbl> <chr>        <dbl>    <dbl>    <dbl>    <dbl>
#> 1    10         0       0.7 0.878 quadratic    0.833     0.75        1        1
```

## Thoracolumbar and subaxial spine injuries

[`aospine_tl()`](https://cttir.github.io/fracimagR/reference/aospine_tl.md)
codes morphology, neurology and modifiers of the AO Spine thoracolumbar
classification and adds the TL AOSIS points (Kepler et al. 2016). The
map shows the score of every morphology and neurology combination
without modifiers:

``` r

m <- c("A0", "A1", "A2", "A3", "A4", "B1", "B2", "B3", "C")
n <- c("N0", "N1", "N2", "N3", "N4", "NX")
tab <- expand.grid(morphology = m, neurology = n, stringsAsFactors = FALSE)
tab$points <- tl_aosis(tab$morphology, tab$neurology)
ggplot(tab, aes(morphology, neurology, fill = points)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = points), size = 3.4) +
  scale_fill_viridis_c(option = "magma", begin = 0.3, direction = -1) +
  scale_y_discrete(limits = rev) +
  labs(x = "Morphology", y = "Neurology", fill = "TL AOSIS",
       title = "Thoracolumbar AO Spine Injury Score") +
  theme_frx()
```

![](classifications_files/figure-html/aosis-1.png)

``` r

aospine_tl(c("A1", "A4", "B2"), neurology = c("N0", "N3", "NX"),
           m1 = c(FALSE, FALSE, TRUE))
#> # A tibble: 3 × 10
#>   code   type  morphology morphology_description neurology neurology_description
#>   <chr>  <chr> <chr>      <chr>                  <chr>     <chr>                
#> 1 A1 N0  A     A1         wedge compression, on… N0        neurologically intact
#> 2 A4 N3  A     A4         complete burst         N3        incomplete cord or c…
#> 3 B2 NX… B     B2         posterior tension ban… NX        not examinable       
#> # ℹ 4 more variables: m1 <lgl>, m2 <lgl>, tl_aosis <int>, suggestion <chr>
```

For both TLICS and SLIC, the individual component scores, the total and
the suggestion bands of the original papers are reported.

``` r

tlics(c("compression", "burst", "distraction"),
      plc = c("intact", "indeterminate", "injured"),
      neurology = c("intact", "root", "incomplete"))
#> # A tibble: 3 × 5
#>   morphology_points plc_points neurology_points total suggestion   
#>               <int>      <int>            <int> <int> <chr>        
#> 1                 1          0                0     1 non-operative
#> 2                 2          2                2     6 operative    
#> 3                 4          3                3    10 operative
slic(c("compression", "translation"), dlc = c("intact", "disrupted"),
     neurology = c("intact", "incomplete"), cord_compression = c(FALSE, TRUE))
#> # A tibble: 2 × 5
#>   morphology_points dlc_points neurology_points total suggestion   
#>               <int>      <int>            <int> <int> <chr>        
#> 1                 1          0                0     1 non-operative
#> 2                 4          2                4    10 operative
```

## Pelvis and acetabulum

``` r

young_burgess(c("LC", "LC", "APC", "APC", "APC", "VS"),
              iliac_wing = c(FALSE, TRUE, NA, NA, NA, NA),
              symphysis_mm = c(NA, NA, 18, 32, 40, NA),
              anterior_si = c(NA, NA, FALSE, TRUE, TRUE, NA),
              complete_si = c(NA, NA, FALSE, FALSE, TRUE, NA))
#> [1] "LC I"    "LC II"   "APC I"   "APC II"  "APC III" "VS"
tile_class(c("stable", "unstable", "unstable"),
           c("stable", "stable", "unstable"),
           pattern = c(NA, "open_book", "unilateral"))
#> [1] "A"  "B1" "C1"
letournel_class(c("PW", "TPW", "BC"))
#> # A tibble: 3 × 3
#>   code  name                          group     
#>   <chr> <chr>                         <chr>     
#> 1 PW    posterior wall                elementary
#> 2 TPW   transverse and posterior wall associated
#> 3 BC    both-column                   associated
matta_reduction(c(0.8, 2.4, 4.1))
#> [1] "anatomical" "imperfect"  "poor"
```

## Limbs

``` r

garden(c(FALSE, TRUE, TRUE, TRUE), c(NA, "none", "partial", "full"))
#> [1] "I"   "II"  "III" "IV"
pauwels(c(25, 42, 63))
#> [1] "I"   "II"  "III"
#> attr(,"ref")
#> [1] "horizontal"
neer_parts(gt_mm = c(2, 15, 15), lt_mm = c(0, 0, 12), neck_mm = c(3, 4, 20))
#> [1] 1 2 4
schatzker(c("lateral", "lateral", "medial", "bicondylar"),
          c("split", "split_depression", NA, NA))
#> [1] "I"  "II" "IV" "V"
weber(c("below", "at", "above"))
#> [1] "A" "B" "C"
sanders(c("A", "BC", "ABC"), displacement_mm = c(3, 4, 6))
#> [1] "IIA"   "IIIBC" "IV"
gustilo_anderson(wound_cm = c(0.5, 3, 12),
                 extensive_soft_tissue = c(FALSE, FALSE, TRUE),
                 flap_needed = c(FALSE, FALSE, TRUE))
#> [1] "I"    "II"   "IIIB"
```

The Pauwels type depends on how the angle was measured; the reference
line travels with the result:

``` r

attr(pauwels(55, ref = "shaft_perpendicular"), "ref")
#> [1] "shaft_perpendicular"
```

## Fracture healing on radiographs

RUST and mRUST score the four cortices seen on two views. A healing
course over four visits:

``` r

visits <- mrust(ap_medial = c(1, 2, 3, 4), ap_lateral = c(1, 2, 3, 4),
                lat_anterior = c(1, 2, 2, 3), lat_posterior = c(1, 1, 3, 4))
visits$week <- c(2, 6, 12, 20)
visits
#> # A tibble: 4 × 7
#>   ap_medial ap_lateral lat_anterior lat_posterior total union  week
#>       <int>      <int>        <int>         <int> <int> <lgl> <dbl>
#> 1         1          1            1             1     4 FALSE     2
#> 2         2          2            2             1     7 FALSE     6
#> 3         3          3            2             3    11 FALSE    12
#> 4         4          4            3             4    15 TRUE     20
ggplot(visits, aes(week, total)) +
  geom_hline(yintercept = 13, linetype = 2, colour = "grey50") +
  geom_line(colour = "#2C5F8A") +
  geom_point(aes(shape = union), size = 3, colour = "#2C5F8A") +
  scale_y_continuous(limits = c(4, 16), breaks = seq(4, 16, 2)) +
  labs(x = "Weeks after injury", y = "mRUST total", shape = "Union",
       title = "mRUST over time", subtitle = "Dashed: cut-off 13 (an argument)") +
  theme_frx()
```

![](classifications_files/figure-html/rust-1.png)
