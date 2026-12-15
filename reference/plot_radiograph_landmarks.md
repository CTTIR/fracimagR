# Draw Radiograph Landmarks with Their Measurements

Draws landmarks in image orientation (row 1 at the top), optionally on
the radiograph itself, with the construction lines of each measurement
(shaft axis, perpendiculars, angle arms) and the measured values. Meant
for teaching figures and for checking annotations.

## Usage

``` r
plot_radiograph_landmarks(
  landmarks,
  image = NULL,
  measures = "auto",
  pixel_spacing = NULL,
  pauwels_ref = c("shaft_perpendicular", "horizontal"),
  labels = TRUE,
  max_pixels = 600L
)
```

## Arguments

- landmarks:

  Data frame with `name`, `x`, `y` in image pixel coordinates (one
  case), e.g. from
  [`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md).

- image:

  Optional radiograph: a `frx_radiograph` from
  [`read_radiograph()`](https://cttir.github.io/fracimagR/reference/read_radiograph.md)
  or a numeric matrix (`[row, column]`). Large images are subsampled for
  display to at most `max_pixels` along each side.

- measures:

  Character. `"auto"` (default) or names of measures.

- pixel_spacing:

  Pixel spacing as in
  [`radial_inclination()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md),
  used for the values shown in mm. Default: the spacing of `image` if
  known, else 1.

- pauwels_ref:

  Reference of the Pauwels angle, see
  [`pauwels_angle()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md).
  Default `"shaft_perpendicular"`.

- labels:

  Logical. Write the landmark names. Default `TRUE`.

- max_pixels:

  Integer. Display size limit for `image`. Default 600.

## Value

A ggplot object.

## Details

The measures drawn are those whose landmarks are present
(`measures = "auto"`), or the ones named: `"radial_inclination"`,
`"radial_height"`, `"ulnar_variance"`, `"volar_tilt"`, `"bohler"`,
`"gissane"`, `"pauwels"`, `"garden_alignment"`, `"tip_apex"`,
`"medial_clear_space"`, `"tibiofibular_clear_space"`.

## See also

[`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md),
[`distal_radius_panel()`](https://cttir.github.io/fracimagR/reference/distal_radius_panel.md).

## Examples

``` r
pa <- read_landmarks(system.file("extdata", "phantom",
                                 "landmarks_radius_pa.csv",
                                 package = "fracimagR"))
plot_radiograph_landmarks(pa, pixel_spacing = 0.1)

cal <- read_landmarks(system.file("extdata", "phantom",
                                  "landmarks_calcaneus_lateral.csv",
                                  package = "fracimagR"))
plot_radiograph_landmarks(cal, pixel_spacing = 0.1)
```
