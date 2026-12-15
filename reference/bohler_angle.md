# Calcaneal Angles: Boehler and Gissane

Angles of the lateral calcaneus radiograph, from landmarks (see
[`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
`"calcaneus_lateral"`).

## Usage

``` r
bohler_angle(landmarks, pixel_spacing = 1, up = c(0, -1))

gissane_angle(landmarks, pixel_spacing = 1)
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

- up:

  Numeric vector: the superior direction in the landmark coordinates.
  Default `c(0, -1)` (image up). Use `c(0, 1)` for coordinates with `y`
  upwards.

## Value

Numeric vector of angles in degrees, one per case.

## Details

- `bohler_angle()`: the tuber-joint angle of Boehler (1931), between the
  line from the highest point of the anterior process to the highest
  point of the posterior facet and the line from the highest point of
  the posterior facet to the highest point of the tuberosity. It is
  returned as the supplement of the angle at the posterior facet,
  positive when the posterior facet lies above the line joining the
  anterior process and the tuberosity and negative when it has sunk
  below it (e.g. in a depressed joint fracture). A commonly quoted
  normal range is about 20-40 degrees.

- `gissane_angle()`: the critical angle of Gissane (1947), between the
  two strong cortical struts that meet below the lateral process of the
  talus: one along the posterior facet, one running forward to the
  anterior process. It is returned as the angle at the apex
  (`gissane_apex`) between the lines to `gissane_posterior` and
  `gissane_anterior`. Commonly quoted normal values are about 95-105
  degrees, but other sources give 120-145 degrees depending on the
  definition; compare only with references that use the same landmarks.

Angles need `pixel_spacing` only when the pixels are not square.

Neither original paper is indexed in PubMed and the exact wording was
not checked; the definitions follow common secondary descriptions.
"Above" for the sign of the Boehler angle is the direction `up`; for an
upright lateral radiograph in image coordinates (`y` downwards) this is
`c(0, -1)`, the default.

## References

Boehler L (1931). Diagnosis, pathology, and treatment of fractures of
the os calcis. *Journal of Bone and Joint Surgery* 13:75-89.

Gissane W (1947). Proceedings of the British Orthopaedic Association.
*Journal of Bone and Joint Surgery* 29:254.

## Examples

``` r
cal <- read_landmarks(system.file("extdata", "phantom",
                                  "landmarks_calcaneus_lateral.csv",
                                  package = "fracimagR"))
bohler_angle(cal)
#> [1] 30
gissane_angle(cal)
#> [1] 120
```
