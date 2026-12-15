# Agreement Between Two Instance Segmentations

Compares fragment (instance) label maps, such as predicted and reference
fracture fragments. Every pair of reference and predicted instances is
scored by intersection over union (IoU). Pairs with IoU above 0.5 are
matches; at that threshold each instance has at most one match, so the
matching is unique (Kirillov et al. 2019). Reported are the numbers of
true positive, false positive and false negative instances, the panoptic
quality `PQ = sum(IoU of matches) / (TP + FP/2 + FN/2)`, the mean Dice
of the matched pairs, the mean over reference instances of the best Dice
with any predicted instance (0 if none overlaps), and whether the
fragment count agrees. Label numbers need not correspond.

## Usage

``` r
instance_agreement(truth, pred, iou_threshold = 0.5, pixdim = NULL)
```

## Arguments

- truth, pred:

  Label maps on the same grid: `frx_image`, NIfTI path or array. 0 is
  background.

- iou_threshold:

  Matching threshold. Default 0.5.

- pixdim:

  Voxel size in mm for plain arrays.

## Value

A one-row tibble: `n_truth`, `n_pred`, `tp`, `fp`, `fn`, `pq`,
`matched_dice`, `mean_best_dice`, `count_equal`. Attribute `pairs`: the
overlap table (`truth`, `pred`, `iou`, `dice`).

## References

Kirillov A, He K, Girshick R, Rother C, Dollar P (2019). Panoptic
segmentation. *Proceedings of the IEEE/CVF Conference on Computer Vision
and Pattern Recognition*, 9404-9413.
[doi:10.1109/CVPR.2019.00963](https://doi.org/10.1109/CVPR.2019.00963)

## See also

[`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md),
[`segmentation_agreement()`](https://cttir.github.io/fracimagR/reference/segmentation_agreement.md)

## Examples

``` r
truth <- frx_example("pelvis_apc", "mask")
pred <- label_fragments(frx_example("pelvis_apc"), opening_mm = 0)
instance_agreement(truth, pred)
#> # A tibble: 1 × 9
#>   n_truth n_pred    tp    fp    fn    pq matched_dice mean_best_dice count_equal
#>     <int>  <int> <int> <int> <int> <dbl>        <dbl>          <dbl> <lgl>      
#> 1       4      4     4     0     0     1            1              1 TRUE       
```
