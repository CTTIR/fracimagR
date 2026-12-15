# Read a Radiograph

Reads a plain radiograph into a matrix of pixel values, with the pixel
spacing when the file records it.

## Usage

``` r
read_radiograph(path, pixel_spacing = NULL)
```

## Arguments

- path:

  Character. Path to a `.png`, `.jpg`/`.jpeg` or DICOM file.

- pixel_spacing:

  Numeric. Pixel spacing (row, column) in mm to record for PNG or JPEG
  files, or to override the DICOM value. Default `NULL`.

## Value

A `frx_radiograph`: a list with `data` (numeric matrix,
`data[row, column]`, row 1 at the top of the image), `pixel_spacing`
(numeric length 2, row and column spacing in mm, `NA` if unknown),
`spacing_source`, `bit_depth`, `format` and `path`.

## Details

- PNG (8 or 16 bit, needs the 'png' package): 'png' scales values to
  0-1; they are returned as the stored integers (0-255 or 0-65535), as
  in the 16-bit images of GRAZPEDWRI-DX. Colour images are converted to
  grey by averaging the channels; an alpha channel is dropped.

- JPEG (needs the 'jpeg' package): integers 0-255, grey as above.

- DICOM (single-frame, uncompressed, e.g. DX, CR or one CT slice): read
  in pure R. Values are rescaled with RescaleSlope and RescaleIntercept
  and MONOCHROME1 images (where high values are dark) are inverted so
  that bone is always bright. The pixel spacing comes from PixelSpacing,
  or else from ImagerPixelSpacing; the latter is measured at the
  detector and includes the geometric magnification of the projection,
  so distances in the patient are slightly smaller (see the
  magnification correction of
  [`tip_apex_distance()`](https://cttir.github.io/fracimagR/reference/tip_apex_distance.md)).

PNG and JPEG files carry no reliable pixel spacing; give it to the
measurement functions yourself (e.g. from a calibration marker).

## See also

[`plot_radiograph_landmarks()`](https://cttir.github.io/fracimagR/reference/plot_radiograph_landmarks.md)
to draw it with landmarks.

## Examples

``` r
if (requireNamespace("png", quietly = TRUE)) {
  f <- tempfile(fileext = ".png")
  png::writePNG(matrix(seq(0, 1, length.out = 200), 10, 20), f)
  rx <- read_radiograph(f, pixel_spacing = 0.14)
  rx
  unlink(f)
}
```
