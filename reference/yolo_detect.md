# Detect Fractures on Radiographs with a YOLO Model

Thin wrapper around the `yolo` command of Ultralytics, run as a separate
program on one radiograph or a folder of radiographs, for example with a
detection model trained on GRAZPEDWRI-DX or FracAtlas. fracimagR does
not ship model weights. **Ultralytics is licensed under the AGPL-3.0**:
it is never loaded into R, only called as a separate program, and using
it (and models trained with it) is subject to its licence; check it
before any commercial or networked use.

## Usage

``` r
yolo_detect(
  source,
  model,
  output_dir = NULL,
  conf = 0.25,
  imgsz = 640L,
  device = "cpu",
  verbose = TRUE
)
```

## Arguments

- source:

  Character. Image file or folder.

- model:

  Character. Path to the model weights (`.pt`).

- output_dir:

  Character. Folder for the run. Default: a temporary folder.

- conf:

  Numeric. Confidence threshold. Default 0.25.

- imgsz:

  Integer. Inference image size. Default 640.

- device:

  Character. `"cpu"` or a GPU number.

- verbose:

  Logical. Print the command. Default `TRUE`.

## Value

Tibble with one row per box: `image` (file stem), `class`, `x_center`,
`y_center`, `width`, `height` (normalised) and `confidence`; `NULL` with
a warning if the tool fails.

## Details

Detections are read from the label files that `yolo predict` writes with
`save_txt=True save_conf=True` (one line per box: class, centre x,
centre y, width, height, all normalised to 0-1, and confidence).

## See also

[`detection_metrics()`](https://cttir.github.io/fracimagR/reference/detection_metrics.md),
[`read_annotations()`](https://cttir.github.io/fracimagR/reference/read_annotations.md),
[`check_tools()`](https://cttir.github.io/fracimagR/reference/check_tools.md)

## Examples

``` r
if (FALSE) { # \dontrun{
boxes <- yolo_detect("wrist_pa.png", model = "fracture_yolo.pt")
} # }
```
