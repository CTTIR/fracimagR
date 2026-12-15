# Read and Write MetaImage Files

`read_mha()` reads a MetaImage file in pure R: a single `.mha` file
(header followed by the data, `ElementDataFile = LOCAL`) or a `.mhd`
header with a separate raw data file, uncompressed or zlib-compressed
(`CompressedData = True`), in either byte order. This is the format of
the PENGWIN pelvic fracture CT data. `write_mha()` writes a `frx_image`
as a `.mha` file.

## Usage

``` r
read_mha(path)

write_mha(img, path, compress = TRUE, type = NULL)
```

## Arguments

- path:

  Character. Path of the `.mha` or `.mhd` file.

- img:

  A `frx_image` (or anything
  [`as_frx_image()`](https://cttir.github.io/fracimagR/reference/frx_image.md)
  accepts).

- compress:

  Logical. Compress the data with zlib. Default `TRUE`.

- type:

  Character or `NULL`. MetaImage element type, e.g. `"MET_SHORT"` or
  `"MET_FLOAT"`.

## Value

`read_mha()`: a `frx_image` with attribute `mha` (the header fields as a
named list). `write_mha()`: `path`, invisibly.

## Details

MetaImage stores the voxel size (`ElementSpacing`), the world position
of the first voxel (`Offset`, also called `Position` or `Origin`) and
the direction cosines (`TransformMatrix`, also `Orientation` or
`Rotation`) in the LPS patient coordinates used by ITK. As ITK's
MetaImage reader does, the values of `TransformMatrix` are taken in
groups of `NDims`: group `i` is the direction of image axis `i`. The
affine is converted to the RAS convention of the package (see
[`read_image()`](https://cttir.github.io/fracimagR/reference/frx_image.md)):
the first two world coordinates change sign. `AnatomicalOrientation` is
informational and is ignored. Two-dimensional images get a third axis of
length 1. Only scalar images (`ElementNumberOfChannels = 1`) are read.

`write_mha()` picks the smallest exact element type (unsigned char,
short or int for whole numbers, double otherwise) unless `type` is
given. A sheared affine cannot be stored in MetaImage; the direction
columns are then written normalised with a warning.

## References

Kitware. MetaIO file format documentation,
<https://itk.org/Wiki/ITK/MetaIO/Documentation>.

## Examples

``` r
img <- as_frx_image(array(as.integer(1:24), c(2, 3, 4)),
                    pixdim = c(0.8, 0.8, 2))
f <- tempfile(fileext = ".mha")
write_mha(img, f)
back <- read_mha(f)
identical(back$data, img$data)
#> [1] TRUE
back$affine
#>      [,1] [,2] [,3] [,4]
#> [1,]  0.8  0.0    0    0
#> [2,]  0.0  0.8    0    0
#> [3,]  0.0  0.0    2    0
#> [4,]  0.0  0.0    0    1
unlink(f)
```
