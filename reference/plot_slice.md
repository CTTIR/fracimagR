# Plot an Image Slice with an Optional Label Map

Draws one slice of a CT with ggplot2, optionally with a label map
(fragments, vertebrae, callus) on top. CT is shown in a standard window:
`"bone"` (width 2800, level 600 HU), `"soft"` (soft tissue, width 400,
level 40 HU) or `"lung"` (width 1500, level -600 HU). Images are shown
in radiological convention: the patient's right on the left of the
picture, anterior at the top (axial) and superior at the top (coronal,
sagittal).

## Usage

``` r
plot_slice(
  img,
  mask = NULL,
  slice = NULL,
  plane = c("axial", "coronal", "sagittal"),
  window = c("bone", "soft", "lung", "none"),
  labels = frx_labels("fracimagR"),
  alpha = 0.5,
  pixdim = NULL
)
```

## Arguments

- img:

  The image: a `frx_image`, a NIfTI path, or an array (then `pixdim` is
  needed).

- mask:

  Optional label map of the same size (same forms as `img`).

- slice:

  Integer. Slice index along the plane's axis of the image in RAS order
  (see
  [`reorient_ras()`](https://cttir.github.io/fracimagR/reference/reorient_ras.md);
  for RAS files the same as the file's index). Default: the slice with
  the largest labelled area if `mask` is given, else the middle slice.

- plane:

  Character. `"axial"` (default), `"coronal"` or `"sagittal"`. Images in
  any storage orientation are first put in RAS order with
  [`reorient_ras()`](https://cttir.github.io/fracimagR/reference/reorient_ras.md),
  so the patient's right is always on the left of the picture; letters
  at the edges show the orientation.

- window:

  Character. CT window: `"bone"` (default), `"soft"`, `"lung"`, or
  `"none"` for the full intensity range.

- labels:

  Tibble with `label` and `name` for the mask legend. Default
  `frx_labels("fracimagR")`.

- alpha:

  Numeric. Opacity of the mask. Default 0.5.

- pixdim:

  Numeric vector of length 3 (mm), for plain arrays.

## Value

A ggplot object.

## Examples

``` r
ct <- frx_example("pelvis_apc")
mask <- frx_example("pelvis_apc", "mask")
plot_slice(ct)

plot_slice(ct, mask, labels = frx_labels("pengwin2024"))

plot_slice(frx_example("spine_burst"), plane = "sagittal", slice = 35)
```
