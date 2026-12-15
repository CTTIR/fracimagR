# Plot an Articular Surface Map

Draws the joint surface seen along `up`: each cell coloured by its
height relative to a reference plane (fitted to fragment `reference`, or
to all cells), fragment borders outlined, and gap cells (from
[`gap_area_3d()`](https://cttir.github.io/fracimagR/reference/gap_area_3d.md))
in red. Depressed fragments show as cold colours, so the map shows gap
and step-off at a glance.

## Usage

``` r
plot_articular_map(
  mask,
  labels = NULL,
  up = c(0, 0, 1),
  reference = NULL,
  close_mm = 5,
  pixdim = NULL
)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- labels:

  Labels to include. Default all.

- up:

  Numeric vector of length 3: the direction from the bone towards the
  joint (world RAS), for `surface = "articular"`. Default superior,
  `c(0, 0, 1)` (tibial plateau, distal radius on an upright view use
  another direction).

- reference:

  Label of the fragment that defines the reference plane; default all
  cells.

- close_mm:

  Closing radius in mm. Default 5.

- pixdim:

  Voxel size in mm for a plain array.

## Value

A ggplot object.

## Examples

``` r
plot_articular_map(frx_example("articular", "mask"), reference = 1)
```
