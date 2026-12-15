# Read Landmark Coordinates

Reads annotated points from a CSV file, a 3D Slicer markups fiducial
file (`.fcsv`) or a 3D Slicer markups JSON file (`.mrk.json`) into a
tidy table for the radiograph geometry functions.

## Usage

``` r
read_landmarks(file)
```

## Arguments

- file:

  Character. Path to a `.csv`, `.fcsv` or `.mrk.json` file.

## Value

A tibble with `case` (if present in a CSV, or the markup name in
`.mrk.json`), `name`, `x`, `y`, `z` (`NA` for 2D CSV) and attribute
`coordinate_system` (`"image"` for CSV files, `"RAS"` for Slicer files).

## Details

- CSV: needs a column `name` (or `label`) and `x`, `y`, optionally `z`
  and `case` (to hold several cases in one file). Coordinates are taken
  as stored: pixel coordinates of an image (`x` = column to the right,
  `y` = row downwards) or millimetres.

- `.fcsv`: the comment lines starting with `#` are read for the
  coordinate system (`# CoordinateSystem = RAS`, `LPS`, `0` or `1`; 0 is
  RAS and 1 is LPS in older Slicer versions); the point name is the
  `label` column.

- `.mrk.json`: control points of every markup in the file (needs the
  'jsonlite' package).

Slicer coordinates are millimetres in patient space. They are always
returned in RAS (as NIfTI and the rest of `fracimagR`): LPS coordinates
are converted by negating `x` and `y`. Note that a 2D radiograph shown
in Slicer has its own patient-space frame; for the radiograph functions,
landmarks in image pixel coordinates (CSV) are usually simpler.

## References

Fedorov A, Beichel R, Kalpathy-Cramer J, et al. (2012). 3D Slicer as an
image computing platform for the Quantitative Imaging Network. *Magnetic
Resonance Imaging* 30(9):1323-1341.
[doi:10.1016/j.mri.2012.05.001](https://doi.org/10.1016/j.mri.2012.05.001)

## See also

[`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md)
for the expected names.

## Examples

``` r
f <- tempfile(fileext = ".fcsv")
writeLines(c(
  "# Markups fiducial file version = 4.11",
  "# CoordinateSystem = LPS",
  "# columns = id,x,y,z,ow,ox,oy,oz,vis,sel,lock,label,desc,associatedNodeID",
  "vtkMRMLMarkupsFiducialNode_0,10,20,30,0,0,0,1,1,1,0,apex,,",
  "vtkMRMLMarkupsFiducialNode_1,12,22,31,0,0,0,1,1,1,0,screw_tip,,"
), f)
read_landmarks(f)
#> # A tibble: 2 × 4
#>   name          x     y     z
#>   <chr>     <dbl> <dbl> <dbl>
#> 1 apex        -10   -20    30
#> 2 screw_tip   -12   -22    31
unlink(f)
```
