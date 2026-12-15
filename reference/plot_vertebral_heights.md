# Plot Vertebral Heights on a Sagittal Slice

Draws the mid-sagittal slice of a spine CT (or the label map) with the
measured anterior, middle and posterior heights of each vertebra as
vertical segments, labelled with the height and, if graded, the Genant
grade. A teaching and quality-control figure for
[`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
and
[`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md).

## Usage

``` r
plot_vertebral_heights(
  img = NULL,
  mask,
  heights = NULL,
  window = "bone",
  pixdim = NULL
)
```

## Arguments

- img:

  CT image (or `NULL` to draw the label map).

- mask:

  Vertebra label map.

- heights:

  Optional result of
  [`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md)
  or
  [`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md);
  computed if `NULL`.

- window:

  CT window, see
  [`plot_slice()`](https://cttir.github.io/fracimagR/reference/plot_slice.md).
  Default `"bone"`.

- pixdim:

  Voxel size in mm for plain arrays.

## Value

A ggplot object.

## Examples

``` r
ct <- frx_example("spine_wedge")
m <- frx_example("spine_wedge", "mask")
plot_vertebral_heights(ct, m, genant_from_mask(m))
```
