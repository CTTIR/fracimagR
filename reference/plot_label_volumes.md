# Plot Label Volumes

Bar chart of volumes per label (fragments, callus), from
[`label_volumes()`](https://cttir.github.io/fracimagR/reference/label_volumes.md),
with one panel per patient and session when the table has those columns.

## Usage

``` r
plot_label_volumes(volumes, drop_empty = TRUE)
```

## Arguments

- volumes:

  Data frame with columns `name` and `volume_ml`, and optionally
  `pat_id` and `session`.

- drop_empty:

  Logical. Leave out classes with volume 0. Default `TRUE`.

## Value

A ggplot object.

## Examples

``` r
vols <- label_volumes(frx_example("articular", "mask"))
plot_label_volumes(vols)
```
