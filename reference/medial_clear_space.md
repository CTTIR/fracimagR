# Clear Spaces of the Ankle Mortise

Distances on the mortise view of the ankle, from landmarks (see
[`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
`"ankle_mortise"`), measured parallel to the tibial plafond (the line
from `plafond_medial` to `plafond_lateral`), so that small differences
in the height of the two points do not count:

## Usage

``` r
medial_clear_space(landmarks, pixel_spacing = 1, threshold = NULL)

tibiofibular_clear_space(landmarks, pixel_spacing = 1, threshold = NULL)
```

## Arguments

- landmarks:

  Data frame with columns `name`, `x`, `y` (and optionally `case`), e.g.
  from
  [`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md).

- pixel_spacing:

  Numeric, mm per pixel: one value, or two as (row, column) spacing in
  the order of DICOM PixelSpacing. Default 1 (coordinates already in
  mm).

- threshold:

  Numeric or `NULL`. Upper limit (mm); values above it are flagged in
  the attribute `above_threshold`.

## Value

Numeric vector (mm), one per case, with attribute `above_threshold` when
`threshold` is given.

## Details

- `medial_clear_space()`: between the lateral border of the medial
  malleolus and the medial border of the talus.

- `tibiofibular_clear_space()`: between the medial border of the fibula
  and the border of the tibial incisura.

Measurement levels and normal limits vary between sources and with
projection and loading; no threshold is applied by default. Give the
limit you use as `threshold` to obtain a flag.

## Examples

``` r
ank <- read_landmarks(system.file("extdata", "phantom",
                                  "landmarks_ankle_mortise.csv",
                                  package = "fracimagR"))
medial_clear_space(ank, pixel_spacing = 0.1)
#> [1] 3
tibiofibular_clear_space(ank, pixel_spacing = 0.1)
#> [1] 4
```
