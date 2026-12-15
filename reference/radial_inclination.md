# Distal Radius Measurements from Landmarks

The standard radiographic parameters of the distal radius, measured from
landmark coordinates (see
[`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
for the names):

## Usage

``` r
radial_inclination(landmarks, pixel_spacing = 1)

radial_height(landmarks, pixel_spacing = 1)

ulnar_variance(landmarks, pixel_spacing = 1)

volar_tilt(landmarks, pixel_spacing = 1)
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

## Value

Numeric vector, degrees (`radial_inclination()`, `volar_tilt()`) or mm
(`radial_height()`, `ulnar_variance()`), one value per case.

## Details

- `radial_inclination()` (posteroanterior view): the angle between the
  line from the tip of the radial styloid to the ulnar corner of the
  lunate fossa and a perpendicular to the long axis of the radial shaft.

- `radial_height()` (posteroanterior view): the distance between two
  perpendiculars to the shaft axis, one through the tip of the radial
  styloid and one through the ulnar corner of the lunate fossa
  (sometimes called radial length).

- `ulnar_variance()` (posteroanterior view): the distance along the
  shaft axis between the ulnar corner of the radius and the articular
  surface of the ulnar head; positive when the ulna reaches further
  distally (ulna plus), negative when it is shorter (ulna minus). It
  depends on forearm rotation; measure on a view in neutral rotation.

- `volar_tilt()` (lateral view): the angle between the line joining the
  distal ends of the dorsal and volar rims and a perpendicular to the
  shaft axis. Positive values are volar (palmar) tilt, the normal
  direction, where the dorsal rim lies distal to the volar rim; negative
  values are dorsal tilt (dorsal angulation).

All measures are taken in the frame of the radial shaft axis (from
`shaft_proximal` to `shaft_distal`), so they do not depend on whether
the image shows a left or right wrist, on image flips or on how the
forearm lies in the image. Image coordinates (`x` to the right, `y`
downwards, in pixels) are converted to mm with `pixel_spacing`.

Several cases can be measured at once: give a column `case` in
`landmarks`; the result is then named by case.

## References

Mann FA, Wilson AJ, Gilula LA (1992). Radiographic evaluation of the
wrist: what does the hand surgeon want to know? *Radiology*
184(1):15-24.
[doi:10.1148/radiology.184.1.1609073](https://doi.org/10.1148/radiology.184.1.1609073)

Medoff RJ (2005). Essential radiographic evaluation for distal radius
fractures. *Hand Clinics* 21(3):279-288.
[doi:10.1016/j.hcl.2005.02.008](https://doi.org/10.1016/j.hcl.2005.02.008)

## See also

[`distal_radius_panel()`](https://cttir.github.io/fracimagR/reference/distal_radius_panel.md)
for all parameters with reference ranges,
[`plot_radiograph_landmarks()`](https://cttir.github.io/fracimagR/reference/plot_radiograph_landmarks.md)
for a figure.

## Examples

``` r
pa <- read_landmarks(system.file("extdata", "phantom",
                                 "landmarks_radius_pa.csv",
                                 package = "fracimagR"))
radial_inclination(pa, pixel_spacing = 0.1)
#> [1] 23
radial_height(pa, pixel_spacing = 0.1)
#> [1] 11
ulnar_variance(pa, pixel_spacing = 0.1)
#> [1] 1
lat <- read_landmarks(system.file("extdata", "phantom",
                                  "landmarks_radius_lateral.csv",
                                  package = "fracimagR"))
volar_tilt(lat, pixel_spacing = 0.1)
#> [1] -15
```
