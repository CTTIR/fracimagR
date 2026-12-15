# Colour Palette for Fracture Labels

A colour for each label of
[`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md)
(`"fragment 1"` to `"fragment 3"`, `"callus"`) and for common bone
structures, chosen to be told apart on a grey CT and by readers with
colour-vision deficiency (based on the Okabe-Ito palette).

## Usage

``` r
pal_fracture()

scale_colour_fracture(...)

scale_fill_fracture(...)
```

## Arguments

- ...:

  Passed to
  [`ggplot2::scale_colour_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
  or
  [`ggplot2::scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html).

## Value

`pal_fracture()`: named character vector of colours. The scales return
ggplot2 scales.

## Examples

``` r
pal_fracture()
#> fragment 1 fragment 2 fragment 3     callus fragment 4 fragment 5 fragment 6 
#>  "#E69F00"  "#56B4E9"  "#CC79A7"  "#009E73"  "#F0E442"  "#0072B2"  "#D55E00" 
#>     sacrum   left hip  right hip   vertebra 
#>  "#D8C9A8"  "#E6DAC0"  "#CDBD9C"  "#EFE6D2" 
library(ggplot2)
vols <- data.frame(name = c("fragment 1", "fragment 2", "callus"),
                   volume_ml = c(41, 22, 6))
ggplot(vols, aes(name, volume_ml, fill = name)) +
  geom_col() +
  scale_fill_fracture()
```
