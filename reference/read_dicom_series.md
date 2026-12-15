# Read a DICOM CT Series into an Image

Reads the slices of one DICOM series in pure R and stacks them into a
`frx_image` with the voxel-to-world matrix built from the DICOM
geometry. Values are rescaled with RescaleSlope and RescaleIntercept
(Hounsfield units for CT) and stored as integers when they are whole
numbers.

## Usage

``` r
read_dicom_series(dir, series_uid = NULL)
```

## Arguments

- dir:

  Character. Folder searched recursively for DICOM files (or a character
  vector of files).

- series_uid:

  Character or `NULL`. SeriesInstanceUID to read.

## Value

A `frx_image` with attribute `dicom` (tibble with series UID, modality,
number of slices, slice spacing statistics).

## Details

Slices are sorted by their ImagePositionPatient projected on the slice
normal (the cross product of the two ImageOrientationPatient direction
cosines), whatever the file names or instance numbers. Voxel axis 1 runs
along the image columns (the first direction cosine, spacing = second
value of PixelSpacing), axis 2 along the rows (second direction cosine,
spacing = first value of PixelSpacing) and axis 3 from the first to the
last slice position, so a gantry tilt is kept as shear. DICOM patient
coordinates are LPS; the affine is converted to the RAS convention of
the package (see
[`read_image()`](https://cttir.github.io/fracimagR/reference/frx_image.md)).

Unequal slice spacing (missing slices) gives a warning and the mean step
is used; duplicated positions or mixed orientations are an error.
Several series in one folder: the one with most slices is read (with a
message listing the others) unless `series_uid` picks one. Files that
are not DICOM, without pixel data or of modality SEG, RTSTRUCT, SR, PR
or KO are skipped. Compressed (encapsulated) transfer syntaxes are
refused; decompress them first.

## References

NEMA PS3.3, section C.7.6.2 (Image Plane Module).

## See also

[`read_dicom_seg()`](https://cttir.github.io/fracimagR/reference/read_dicom_seg.md),
[`read_dicom_header()`](https://cttir.github.io/fracimagR/reference/read_dicom_header.md)

## Examples

``` r
f <- system.file("extdata", "dicom", "FRX001", "ses-01", "IM0001.dcm",
                 package = "fracimagR")
# a folder with a single synthetic slice
img <- read_dicom_series(dirname(f))
img
#> <frx_image> 8 x 8 x 1 voxels of 1 x 1 x 3 mm; values 100 to 970
img$affine
#>      [,1] [,2] [,3] [,4]
#> [1,]   -1    0    0    0
#> [2,]    0   -1    0    0
#> [3,]    0    0    3    0
#> [4,]    0    0    0    1
```
