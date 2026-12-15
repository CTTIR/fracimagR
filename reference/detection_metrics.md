# Detection Metrics for Boxes

Compares predicted boxes (e.g. from a fracture detector, see
[`yolo_detect()`](https://cttir.github.io/fracimagR/reference/yolo_detect.md))
with annotated boxes. Within each image (and class), predictions are
taken in order of decreasing score and each is matched to the unmatched
annotated box with which it has the highest intersection over union
(IoU), if that IoU is at least `iou`; a match is a true positive,
anything else a false positive, and unmatched annotations are false
negatives (the matching of the PASCAL VOC challenge). Average precision
(AP) is the area under the precision-recall curve with all-point
interpolation: precision is made monotonically decreasing and summed
over every change in recall.

## Usage

``` r
detection_metrics(pred, truth, iou = 0.5, by_class = TRUE)

box_iou(a, b)
```

## Arguments

- pred:

  Data frame with `image`, `xmin`, `ymin`, `xmax`, `ymax`, `score` and
  optionally `class`.

- truth:

  Data frame with `image`, `xmin`, `ymin`, `xmax`, `ymax` and optionally
  `class`, e.g. from
  [`read_annotations()`](https://cttir.github.io/fracimagR/reference/read_annotations.md).

- iou:

  Numeric. IoU threshold for a match. Default 0.5.

- by_class:

  Logical. Match and summarise per class (when both tables have
  `class`). Default `TRUE`.

- a, b:

  Data frames or matrices with `xmin`, `ymin`, `xmax`, `ymax`.

## Value

`detection_metrics()`: a tibble with one row per class (or `"all"`):
`class`, `n_truth`, `n_pred`, `tp`, `fp`, `fn`, `precision`, `recall`
(at all predictions) and `ap`; attribute `per_image` holds `tp`, `fp`
and `fn` per image and class. `box_iou()`: a numeric matrix, rows `a`,
columns `b`.

## Details

`box_iou()` gives the IoU matrix of two sets of boxes.

## References

Everingham M, Van Gool L, Williams CKI, Winn J, Zisserman A (2010). The
PASCAL Visual Object Classes (VOC) challenge. *International Journal of
Computer Vision* 88(2):303-338.
[doi:10.1007/s11263-009-0275-4](https://doi.org/10.1007/s11263-009-0275-4)

## Examples

``` r
truth <- data.frame(image = c("a", "a", "b"), xmin = c(10, 50, 5),
                    ymin = c(10, 50, 5), xmax = c(30, 80, 25),
                    ymax = c(30, 80, 25))
pred <- data.frame(image = c("a", "a", "b", "b"),
                   xmin = c(11, 100, 6, 40), ymin = c(9, 100, 5, 40),
                   xmax = c(31, 120, 24, 60), ymax = c(31, 120, 26, 60),
                   score = c(0.9, 0.8, 0.7, 0.2))
detection_metrics(pred, truth)
#> # A tibble: 1 × 9
#>   class n_truth n_pred    tp    fp    fn precision recall    ap
#>   <chr>   <int>  <int> <int> <int> <int>     <dbl>  <dbl> <dbl>
#> 1 all         3      4     2     2     1       0.5  0.667 0.556
box_iou(truth, pred)
#>           [,1] [,2]      [,3]       [,4]
#> [1,] 0.8260870    0 0.4043321 0.00000000
#> [2,] 0.0000000    0 0.0000000 0.08333333
#> [3,] 0.3636364    0 0.8612440 0.00000000
```
