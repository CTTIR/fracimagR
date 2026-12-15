# Pauwels Angle and Garden Alignment Index of the Femoral Neck

- `pauwels_angle()`: the angle of a femoral neck fracture line on the
  anteroposterior radiograph. Pauwels (1935) measured it against the
  horizontal (`ref = "horizontal"`); the modified definition measures it
  against a perpendicular to the femoral shaft axis
  (`ref = "shaft_perpendicular"`), which does not depend on how the
  pelvis lies (see Wang et al. 2015). The horizontal is the line through
  the optional landmarks `horizontal_a` and `horizontal_b` (e.g. the
  teardrops) or, without them, the image horizontal (`x` axis). The
  acute angle (0-90 degrees) is returned. Classify it with
  [`pauwels()`](https://cttir.github.io/fracimagR/reference/pauwels.md).

- `garden_alignment_index()`: the angle between the central axis of the
  medial compressive trabeculae of the femoral head and the medial
  cortex of the femoral shaft (Garden 1974), measured on the side where
  it is obtuse in the normal hip (about 160 degrees on the
  anteroposterior and 180 degrees on the lateral view, as described by
  Garden). It is the angle between the direction from `trabecular_neck`
  to `trabecular_head` and the direction from `cortex_proximal` to
  `cortex_distal`.

## Usage

``` r
pauwels_angle(
  landmarks,
  ref = c("horizontal", "shaft_perpendicular"),
  pixel_spacing = 1
)

garden_alignment_index(landmarks, pixel_spacing = 1)
```

## Arguments

- landmarks:

  Data frame with columns `name`, `x`, `y` (and optionally `case`), e.g.
  from
  [`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md).

- ref:

  Character. `"horizontal"` (default) or `"shaft_perpendicular"`.

- pixel_spacing:

  Numeric, mm per pixel: one value, or two as (row, column) spacing in
  the order of DICOM PixelSpacing. Default 1 (coordinates already in
  mm).

## Value

Numeric vector of angles in degrees, one per case.

## References

Pauwels F (1935). *Der Schenkelhalsbruch: ein mechanisches Problem.*
Beilageheft zur Zeitschrift fuer Orthopaedische Chirurgie 63. Enke,
Stuttgart.

Wang SH, Yang JJ, Shen HC, Lin LC, Lee MS, Pan RY (2015). Using a
modified Pauwels method to predict the outcome of femoral neck fracture
in relatively young patients. *Injury* 46(10):1969-1974.
[doi:10.1016/j.injury.2015.06.016](https://doi.org/10.1016/j.injury.2015.06.016)

Garden RS (1974). Reduction and fixation of subcapital fractures of the
femur. *Orthopedic Clinics of North America* 5(4):683-712.

## Examples

``` r
hip <- read_landmarks(system.file("extdata", "phantom",
                                  "landmarks_hip_ap.csv",
                                  package = "fracimagR"))
pauwels_angle(hip)
#> [1] 63
pauwels_angle(hip, ref = "shaft_perpendicular")
#> [1] 55
garden_alignment_index(hip)
#> [1] 160
```
