# Read a DICOM Segmentation Object

Reads a DICOM Segmentation (SEG) object in pure R: binary (1 bit per
pixel) and fractional (8 bits, a voxel counts as inside when its value
is at least half of MaximumFractionalValue) segmentations, uncompressed
little-endian transfer syntaxes. The geometry comes from the functional
groups: PixelMeasuresSequence (PixelSpacing, SpacingBetweenSlices) and
PlaneOrientationSequence (ImageOrientationPatient) in the shared or the
per-frame groups, PlanePositionSequence (ImagePositionPatient) and
SegmentIdentificationSequence (ReferencedSegmentNumber) per frame.

## Usage

``` r
read_dicom_seg(file, reference = NULL, as = c("list", "labelmap"))
```

## Arguments

- file:

  Character. Path to the SEG file.

- reference:

  Optional `frx_image`, NIfTI path or DICOM series folder giving the
  target grid.

- as:

  Character. `"list"` (default): one 0/1 mask per segment. `"labelmap"`:
  one integer label map with the segment numbers; where segments overlap
  the later segment wins and a warning reports the number of overlapping
  voxels.

## Value

For `"list"`: a list with `segments` (tibble: `number`, `label`,
`description`, `n_frames`, `n_voxels`) and `masks` (named list of
integer `frx_image`s, names = segment labels). For `"labelmap"`: an
integer `frx_image` with attribute `segments`.

## Details

Without `reference`, the masks are placed on the segmentation's own
grid: the frame orientation, the pixel spacing and all distinct frame
positions along the slice normal, spaced by SpacingBetweenSlices (or the
median distance between positions). With `reference` (the CT the
segmentation was drawn on, e.g. from
[`read_dicom_series()`](https://cttir.github.io/fracimagR/reference/read_dicom_series.md)),
every foreground pixel is mapped through world coordinates to the
nearest voxel of the reference grid, so the masks align voxel by voxel
with the CT whatever its storage order. A warning is given when pixels
fall more than a quarter voxel from a reference voxel centre; frames
whose orientation is not parallel to the reference axes are an error
(resample instead).

## References

NEMA PS3.3, section A.51 (Segmentation IOD) and section C.8.20
(Segmentation Image Module); NEMA PS3.3, section C.7.6.16 (Multi-frame
Functional Groups Module).

## See also

[`read_dicom_series()`](https://cttir.github.io/fracimagR/reference/read_dicom_series.md)

## Examples

``` r
if (FALSE) { # \dontrun{
ct <- read_dicom_series("patient/CT")
seg <- read_dicom_seg("patient/SEG/seg.dcm", reference = ct)
seg$segments
} # }
```
