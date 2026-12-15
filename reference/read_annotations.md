# Read Object Annotations of Radiographs

Reads bounding boxes, polygons and lines from the common annotation
formats of open fracture radiograph datasets into one table.

## Usage

``` r
read_annotations(
  path,
  format = c("auto", "coco", "yolo", "voc", "vgg", "grazpedwri"),
  image_size = NULL,
  image_dir = NULL,
  classes = NULL,
  recursive = FALSE
)
```

## Arguments

- path:

  Character. A file or a folder.

- format:

  Character. `"auto"` (default), `"coco"`, `"yolo"`, `"voc"`, `"vgg"` or
  `"grazpedwri"`.

- image_size:

  For YOLO: numeric `c(width, height)` for all images, or a data frame
  with columns `image`, `width`, `height`.

- image_dir:

  For YOLO: folder of the images, used to read their size when
  `image_size` is not given.

- classes:

  For YOLO: character vector of class names, in the order of the class
  numbers (0 first).

- recursive:

  Logical. Search sub-folders of a folder. Default `FALSE`.

## Value

A tibble with one row per object: `image` (file name), `image_width`,
`image_height`, `class`, `geometry` (`"box"`, `"polygon"`, `"line"` or
`"point"`), `xmin`, `ymin`, `xmax`, `ymax` (the enclosing box), `points`
(list of two-column matrices `x`, `y` for polygons, lines and points;
`NULL` for plain boxes; for COCO the stored `bbox` gives the box even
when a polygon is present) and `normalised`, and `image_tags`
(Supervisely image tags joined by `;`, else `NA`).

## Details

|  |  |  |
|----|----|----|
| `format` | Files | Used by |
| `"coco"` | one JSON file with `images`, `annotations`, `categories`; boxes `[x, y, width, height]` | FracAtlas |
| `"yolo"` | one text file per image: `class x_centre y_centre width height`, normalised to 0-1 (or a polygon `class x1 y1 x2 y2 ...`) | FracAtlas, GRAZPEDWRI-DX |
| `"voc"` | one Pascal VOC XML file per image (needs 'xml2') | FracAtlas |
| `"vgg"` | one VGG Image Annotator JSON file (`regions` per image) | FracAtlas |
| `"grazpedwri"` | one Supervisely JSON file per image (`size`, `tags`, `objects` with `classTitle` and `points$exterior`); the shape of each class comes from `geometryType` or the project's `meta.json` | GRAZPEDWRI-DX (`supervisely/wrist/ann`) |

`path` is a file or a folder; for a folder every file with the matching
extension is read. `format = "auto"` guesses the format from the file
extension and, for JSON, from its top-level fields.

Coordinates are pixels with the origin at the top-left corner, `x` to
the right and `y` downwards, as stored (Pascal VOC files are
conventionally 1-based; no shift is applied). YOLO coordinates are
converted to pixels with the image size, from `image_size` or by reading
the image of the same name in `image_dir`; without either they stay
normalised (0-1) and `normalised = TRUE` is set. YOLO class numbers are
mapped to names with `classes` (zero-based order), or else with a
`classes.txt` or `labels.txt` (one name per line, as in FracAtlas), or a
`meta.yaml` or `data.yaml` (`names:` list) in the label folder or the
folder above it (as in GRAZPEDWRI-DX `yolov5/`).

In GRAZPEDWRI-DX the Supervisely files hold the image tags, including
the AO/OTA code (e.g. `ao_classification=23r-M/2.1`), returned in
`image_tags`; the lines marking the bone axis are class `"axis"`, and
the Pascal VOC files there have no image size.

## References

Abedeen I, Rahman MA, Prottyasha FZ, et al. (2023). FracAtlas: a dataset
for fracture classification, localization and segmentation of
musculoskeletal radiographs. *Scientific Data* 10:521.
[doi:10.1038/s41597-023-02432-4](https://doi.org/10.1038/s41597-023-02432-4)

Nagy E, Janisch M, Hrzic F, Sorantin E, Tschauner S (2022). A pediatric
wrist trauma X-ray dataset (GRAZPEDWRI-DX) for machine learning.
*Scientific Data* 9:222.
[doi:10.1038/s41597-022-01328-z](https://doi.org/10.1038/s41597-022-01328-z)

## See also

[`detection_metrics()`](https://cttir.github.io/fracimagR/reference/detection_metrics.md)
to compare predicted and annotated boxes.

## Examples

``` r
d <- tempfile()
dir.create(d)
writeLines("0 0.5 0.5 0.2 0.1", file.path(d, "img1.txt"))
read_annotations(d, format = "yolo", image_size = c(400, 300),
                 classes = "fracture")
#> # A tibble: 1 × 12
#>   image image_width image_height class   geometry  xmin  ymin  xmax  ymax points
#>   <chr>       <dbl>        <dbl> <chr>   <chr>    <dbl> <dbl> <dbl> <dbl> <list>
#> 1 img1          400          300 fractu… box        160   135   240   165 <NULL>
#> # ℹ 2 more variables: normalised <lgl>, image_tags <chr>
unlink(d, recursive = TRUE)
```
