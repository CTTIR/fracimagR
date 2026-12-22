# Validation on phantoms and open data

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

The performance of the measurements obtained with `fracimagR` is
assessed using the synthetic phantoms supplied with the package and open
fracture datasets. The scripts are in the `validation/` folder of the
source repository; each reads its data from an environment variable (for
example `FRX_PENGWIN_DIR`) and skips when the variable is unset. Only
numbers are reported: no images or derived data of the datasets are
shared here, and datasets with non-commercial or ShareAlike licences are
used for validation only (see
[`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md)
for the licences).

## V0: phantoms

Every CT and radiograph measurement against the values the phantoms were
built with.

| phantom           | measure                    |   truth | measured |  error | unit     |
|:------------------|:---------------------------|--------:|---------:|-------:|:---------|
| spine_wedge       | L1 Ha                      |  26.000 |   26.049 |  0.049 | mm       |
| spine_wedge       | L1 Hm                      |  26.000 |   26.049 |  0.049 | mm       |
| spine_wedge       | L1 Hp                      |  26.000 |   26.049 |  0.049 | mm       |
| spine_wedge       | L2 Ha                      |  17.000 |   17.000 |  0.000 | mm       |
| spine_wedge       | L2 Hm                      |  21.000 |   21.000 |  0.000 | mm       |
| spine_wedge       | L2 Hp                      |  25.000 |   25.000 |  0.000 | mm       |
| spine_wedge       | L3 Ha                      |  26.000 |   26.054 |  0.054 | mm       |
| spine_wedge       | L3 Hm                      |  26.000 |   26.054 |  0.054 | mm       |
| spine_wedge       | L3 Hp                      |  26.000 |   26.054 |  0.054 | mm       |
| spine_wedge       | canal compromise L2        |   0.000 |    0.000 |  0.000 | %        |
| spine_biconcave   | L1 Ha                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L1 Hm                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L1 Hp                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L2 Ha                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L2 Hm                      |  20.000 |   20.000 |  0.000 | mm       |
| spine_biconcave   | L2 Hp                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L3 Ha                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L3 Hm                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | L3 Hp                      |  26.000 |   26.000 |  0.000 | mm       |
| spine_biconcave   | canal compromise L2        |   0.000 |    0.000 |  0.000 | %        |
| spine_crush       | L1 Ha                      |  26.000 |   26.003 |  0.003 | mm       |
| spine_crush       | L1 Hm                      |  26.000 |   26.003 |  0.003 | mm       |
| spine_crush       | L1 Hp                      |  26.000 |   26.003 |  0.003 | mm       |
| spine_crush       | L2 Ha                      |  14.000 |   14.000 |  0.000 | mm       |
| spine_crush       | L2 Hm                      |  14.000 |   14.000 |  0.000 | mm       |
| spine_crush       | L2 Hp                      |  14.000 |   14.000 |  0.000 | mm       |
| spine_crush       | L3 Ha                      |  26.000 |   26.003 |  0.003 | mm       |
| spine_crush       | L3 Hm                      |  26.000 |   26.003 |  0.003 | mm       |
| spine_crush       | L3 Hp                      |  26.000 |   26.003 |  0.003 | mm       |
| spine_crush       | canal compromise L2        |   0.000 |    0.000 |  0.000 | %        |
| spine_burst       | L1 Ha                      |  26.000 |   26.001 |  0.001 | mm       |
| spine_burst       | L1 Hm                      |  26.000 |   26.001 |  0.001 | mm       |
| spine_burst       | L1 Hp                      |  26.000 |   26.001 |  0.001 | mm       |
| spine_burst       | L2 Ha                      |  20.000 |   20.000 |  0.000 | mm       |
| spine_burst       | L2 Hm                      |  20.000 |   20.000 |  0.000 | mm       |
| spine_burst       | L2 Hp                      |  20.000 |   20.000 |  0.000 | mm       |
| spine_burst       | L3 Ha                      |  26.000 |   26.001 |  0.001 | mm       |
| spine_burst       | L3 Hm                      |  26.000 |   26.001 |  0.001 | mm       |
| spine_burst       | L3 Hp                      |  26.000 |   26.001 |  0.001 | mm       |
| spine_burst       | canal compromise L2        |  24.638 |   24.638 |  0.000 | %        |
| spine_wedge       | L2 wedge angle             |  17.354 |   17.688 |  0.334 | degree   |
| spine_wedge       | L1 trabecular HU           | 140.000 |  140.000 |  0.000 | HU       |
| pelvis_apc        | fragment count             |   4.000 |    4.000 |  0.000 | count    |
| pelvis_apc        | fragment mean best Dice    |   1.000 |    1.000 |  0.000 | fraction |
| pelvis_apc        | right hip rotation         |  12.000 |   11.908 | -0.092 | degree   |
| pelvis_apc        | right hip centroid shift   |  15.070 |   15.392 |  0.322 | mm       |
| femoral_neck      | Pauwels angle (CT plane)   |  55.000 |   57.406 |  2.410 | degree   |
| femoral_neck      | fracture gap               |   3.000 |    2.773 | -0.226 | mm       |
| articular         | gap 1-2                    |   2.000 |    2.000 |  0.000 | mm       |
| articular         | step-off 1-3               |   3.000 |    3.000 |  0.000 | mm       |
| articular         | 3D gap area                |  80.000 |   76.000 | -4.000 | mm2      |
| shaft_callus      | callus volume              |  10.320 |   10.320 |  0.000 | mL       |
| shaft_callus      | callus HU                  | 450.000 |  450.000 |  0.000 | HU       |
| shaft_callus      | fracture level             |  60.000 |   59.514 | -0.486 | mm       |
| shaft_callus      | bridged quadrants          |   3.000 |    3.000 |  0.000 | count    |
| radius_pa         | radial inclination         |  23.000 |   23.000 |  0.000 | degree   |
| radius_pa         | radial height              |  11.000 |   11.000 |  0.000 | mm       |
| radius_pa         | ulnar variance             |   1.000 |    1.000 |  0.000 | mm       |
| radius_lateral    | volar tilt                 | -15.000 |  -15.000 |  0.000 | degree   |
| calcaneus_lateral | Boehler angle              |  30.000 |   30.000 |  0.000 | degree   |
| calcaneus_lateral | Gissane angle              | 120.000 |  120.000 |  0.000 | degree   |
| hip_ap            | Pauwels angle (radiograph) |  63.000 |   63.000 |  0.000 | degree   |
| hip_ap            | Garden alignment index     | 160.000 |  160.000 |  0.000 | degree   |
| hip_tad           | tip-apex distance          |  22.000 |   22.000 |  0.000 | mm       |
| ankle_mortise     | medial clear space         |   3.000 |    3.000 |  0.000 | mm       |
| ankle_mortise     | tibiofibular clear space   |   4.000 |    4.000 |  0.000 | mm       |

## V1: Genant grades on VerSe’19

Vertebral heights measured from the VerSe’19 reference masks, graded
with the Genant thresholds and compared with the grades of the dataset’s
readers (Loeffler et al. 2020). Thresholds and an ordinal model were
fitted on the training and validation cases and tested on the test
cases.

| split | rule | n_vertebrae | n_fractures | agreement | kappa | sens_ge1 | spec_ge1 | sens_ge2 | spec_ge2 | auc_ge1 | auc_ge2 |
|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| test | Genant 20/25/40, posterior reference | 294 | 64 | 0.840 | 0.707 | 0.500 | 0.983 | 0.625 | 0.992 | 0.834 | 0.866 |
| test | Genant 20/25/40, adjacent reference | 294 | 64 | 0.816 | 0.719 | 0.426 | 0.982 | 0.581 | 0.996 | 0.706 | 0.926 |
| test | Genant 20/25/40, larger of both | 294 | 64 | 0.850 | 0.812 | 0.578 | 0.970 | 0.781 | 0.989 | 0.863 | 0.951 |
| training+validation | Genant 20/25/40, posterior reference | 779 | 181 | 0.802 | 0.554 | 0.409 | 0.978 | 0.426 | 0.994 | 0.767 | 0.785 |
| training+validation | Genant 20/25/40, adjacent reference | 779 | 181 | 0.780 | 0.566 | 0.277 | 0.984 | 0.402 | 0.999 | 0.688 | 0.816 |
| training+validation | Genant 20/25/40, larger of both | 779 | 181 | 0.806 | 0.713 | 0.481 | 0.967 | 0.575 | 0.994 | 0.816 | 0.889 |
| test | calibrated 18/20/24, posterior reference | 294 | 64 | 0.799 | 0.721 | 0.516 | 0.965 | 0.812 | 0.962 | NA | NA |
| test | calibrated 16/19/25, adjacent_mean reference | 294 | 64 | 0.812 | 0.762 | 0.475 | 0.963 | 0.806 | 0.976 | NA | NA |
| test | calibrated 18/24/31, larger of both reference | 294 | 64 | 0.827 | 0.815 | 0.609 | 0.948 | 0.812 | 0.989 | NA | NA |
| test | ordinal model (polr) of five height ratios | 277 | 61 | 0.812 | 0.669 | 0.361 | 0.991 | 0.677 | 0.988 | NA | NA |

## V3 and V4: pelvic fragments on PENGWIN 2024

Fragment labelling by threshold and connected components, tuned by
cross-validation, against the PENGWIN fragment labels; and plausibility
of the mirror-and-register displacement.

| row | parameters | n_cases | pq | mean_best_dice | matched_dice | count_accuracy | n_truth_mean | n_pred_mean | median_seconds | notes |
|:---|:---|---:|---:|---:|---:|---:|---:|---:|---:|:---|
| fold 1 | 150/0/2 | 20 | 0.545 | 0.556 | 0.877 | 0.00 | 5.70 | 3.10 | 29.334 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| fold 2 | 150/1/2 | 20 | 0.510 | 0.533 | 0.878 | 0.00 | 6.40 | 3.45 | 30.225 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| fold 3 | 150/0/2 | 20 | 0.493 | 0.535 | 0.852 | 0.00 | 5.85 | 3.05 | 33.772 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| fold 4 | 150/0/2 | 20 | 0.598 | 0.617 | 0.888 | 0.00 | 5.15 | 3.20 | 32.934 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| fold 5 | 150/0/2 | 20 | 0.559 | 0.579 | 0.878 | 0.05 | 5.65 | 3.15 | 29.890 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| cross-validated (pooled held-out folds) | per fold | 100 | 0.541 | 0.564 | 0.875 | 0.01 | 5.75 | 3.19 | 30.579 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| package default | 200/1/0.5 | 100 | 0.482 | 0.566 | 0.864 | 0.07 | 5.75 | 4.00 | 30.630 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |
| best on all cases (optimistic) | 150/0/2 | 100 | 0.543 | 0.565 | 0.874 | 0.01 | 5.75 | 3.19 | 29.575 | parameters = threshold HU / opening mm / min mL; prediction restricted to reference bones grown by 3 mm; crop to labels + 10 mm, native resolution; PENGWIN 2024 CC BY 4.0 |

| group | n_cases | rotation_deg_median_iqr | translation_mm_median_iqr | rmse_mm_median_iqr | converged_share | median_seconds | notes |
|:---|---:|:---|:---|:---|---:|---:|:---|
| unilateral | 62 | 11.51 (7.82-18.40) | 15.82 (9.69-22.36) | 1.16 (1.08-1.26) | 0.887 | 25.164 | main fragment of the injured hip (unilateral) or right hip (control) registered onto the contralateral hip mirrored across the sagittal plane through the sacrum centroid; trimmed ICP (trim 0.9); no ground truth; PENGWIN 2024 labels, CC BY 4.0 |
| control | 4 | 11.80 (10.05-12.99) | 16.39 (10.66-21.05) | 1.28 (1.20-1.34) | 1.000 | 30.690 | main fragment of the injured hip (unilateral) or right hip (control) registered onto the contralateral hip mirrored across the sagittal plane through the sacrum centroid; trimmed ICP (trim 0.9); no ground truth; PENGWIN 2024 labels, CC BY 4.0 |
| bilateral (not analysed) | 34 | NA | NA | NA | NA | NA | main fragment of the injured hip (unilateral) or right hip (control) registered onto the contralateral hip mirrored across the sagittal plane through the sacrum centroid; trimmed ICP (trim 0.9); no ground truth; PENGWIN 2024 labels, CC BY 4.0 |

## V6 and V7: radiograph annotations

Reading FracAtlas annotations in all four formats, and parsing the
AO/OTA codes of GRAZPEDWRI-DX.

| metric | value | note |
|:---|---:|:---|
| coco_objects | 924.000 |  |
| coco_images_with_objects | 719.000 |  |
| vgg_objects | 924.000 |  |
| vgg_images_with_objects | 719.000 |  |
| voc_objects | 924.000 |  |
| voc_images_with_objects | 719.000 |  |
| yolo_objects | 924.000 |  |
| yolo_images_with_objects | 719.000 |  |
| images_total | 4085.000 |  |
| images_fractured_folder | 719.000 |  |
| coco_vs_vgg_unmatched | 0.000 |  |
| coco_vs_vgg_max_abs_coord_diff_px | 0.000 |  |
| coco_vs_vgg_median_abs_coord_diff_px | 0.000 |  |
| coco_vs_vgg_min_iou | 1.000 |  |
| coco_vs_vgg_median_iou | 1.000 |  |
| coco_vs_voc_unmatched | 0.000 |  |
| coco_vs_voc_max_abs_coord_diff_px | 0.500 |  |
| coco_vs_voc_median_abs_coord_diff_px | 0.416 |  |
| coco_vs_voc_min_iou | 0.869 |  |
| coco_vs_voc_median_iou | 0.966 |  |
| coco_vs_yolo_unmatched | 0.000 |  |
| coco_vs_yolo_max_abs_coord_diff_px | 0.002 |  |
| coco_vs_yolo_median_abs_coord_diff_px | 0.000 |  |
| coco_vs_yolo_min_iou | 1.000 |  |
| coco_vs_yolo_median_iou | 1.000 |  |
| yolo_vs_coco_precision | 1.000 | iou 0.5 |
| yolo_vs_coco_recall | 1.000 | iou 0.5 |
| yolo_vs_coco_ap | 1.000 | iou 0.5 |
| yolo_vs_coco_ap_iou90 | 1.000 | iou 0.9 |
| jpg_sample_read | 200.000 | of 200 random images |
| jpg_sample_dims_match_coco | 30.000 | of sampled images listed in COCO (fractured only) |
| jpg_sample_in_coco | 30.000 |  |
| runtime_s | 190.000 |  |

| section | metric | value | note |
|:---|:---|---:|:---|
| ao | images | 20327.000 |  |
| ao | images_with_code | 14158.000 |  |
| ao | parse_time_s | 2.180 |  |
| ao | codes_total | 19998.000 | codes after splitting multi-code fields |
| ao | codes_valid | 19965.000 |  |
| ao | codes_valid_pct | 99.830 |  |
| ao | images_all_codes_valid_pct | 99.770 |  |
| ao | codes_pediatric_form | 19862.000 |  |
| ao | codes_adult_form | 103.000 |  |
| ao | codes_invalid | 33.000 |  |
| ao_top15 | 2r3 M/3 | 5174.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2r3 M/2 | 3637.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2u3 E/7 | 3212.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2u3 M/2 | 2333.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 23 M/3 | 1669.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2r3 E/2 | 1439.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 23 M/2 | 1412.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2r2 D/2 | 162.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2r3 E/1 | 106.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 72 B | 90.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 22 D/2 | 88.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2r2 D/4 | 83.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2u3 E/2 | 78.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2u3 M/3 | 78.000 | bone+segment child region/pattern (or type) |
| ao_top15 | 2u3 E/1 | 76.000 | bone+segment child region/pattern (or type) |
| annotations | supervisely_files_sampled | 500.000 |  |
| annotations | supervisely_objects | 1674.000 |  |
| annotations | supervisely_images_with_ao_tag | 339.000 |  |
| annotations | supervisely_box | 1093.000 |  |
| annotations | supervisely_polygon | 81.000 |  |
| annotations | supervisely_line | 500.000 |  |
| annotations | supervisely_point | 0.000 |  |
| annotations | yolo_files | 500.000 |  |
| annotations | yolo_objects | 1174.000 |  |
| annotations | fracture_boxes_supervisely | 442.000 |  |
| annotations | fracture_boxes_yolo | 442.000 |  |
| annotations | yolo_vs_supervisely_fracture_recall | 1.000 | iou 0.5 |
| annotations | yolo_vs_supervisely_fracture_precision | 1.000 | iou 0.5 |
| annotations | yolo_vs_supervisely_fracture_recall_iou90 | 1.000 | iou 0.9 |
| png | sampled | 200.000 | random members of images_part1.zip |
| png | read_ok | 200.000 |  |
| png | bit_depth_16 | 200.000 |  |
| png | max_value_gt_255 | 200.000 | values kept as stored integers |
| png | width_median | 551.000 |  |
| png | height_median | 1028.000 |  |
| png | pixel_spacing_in_csv_median | 0.144 | mm |
| run | runtime_s | 159.000 |  |

## V8, V9 and CTPelvic1K

| section | metric | value | note |
|:---|:---|---:|:---|
| metadata | patients | 186.000 |  |
| metadata_type | Normal | 58.000 |  |
| metadata_type | Type 1 | 27.000 |  |
| metadata_type | Type 2 | 34.000 |  |
| metadata_type | Type 3 | 12.000 |  |
| metadata_type | Type 4 | 11.000 |  |
| metadata_type | Type 5 | 12.000 |  |
| metadata_type | Type 6 | 32.000 |  |
| schatzker | fractured_patients | 128.000 |  |
| schatzker | coded_equal_to_workbook | 128.000 | findings of the type coded with schatzker() |
| schatzker | normal_patients | 58.000 |  |
| files | mat_files | 186.000 |  |
| files | read_ok_mask_matches_image | 183.000 |  |
| files | radiographs_total | 420.000 |  |
| files | coronal_ct_entries_total | 149.000 |  |
| files | patients_in_workbook_and_files | 186.000 |  |
| labels | mat_label_equals_workbook | 119.000 | Normal = 0, Type k = k |
| labels | mat_label_differs | 66.000 |  |
| masks | mask_fraction_median | 0.084 | share of image pixels in the tibia mask |
| masks | mask_fraction_q25 | 0.069 |  |
| masks | mask_fraction_q75 | 0.100 |  |
| masks | empty_masks | 0.000 |  |
| run | runtime_s | 865.000 |  |

| section | metric | value | note |
|:---|:---|:---|:---|
| readers | patients | 10 |  |
| readers | ct_series_read | 10 |  |
| readers | seg_read | 10 |  |
| readers | labelmap_grid_equal_to_ct | 10 |  |
| readers | slices_median | 797 |  |
| readers | slices_range | 390-1134 |  |
| readers | inplane_spacing_range_mm | 0.312-1.27 |  |
| readers | slice_spacing_range_mm | 0.5-1.5 |  |
| readers | segments_median | 14 |  |
| readers | ct_read_s_median | 24.3 |  |
| readers | seg_read_s_median | 42.3 |  |
| per_patient | 10250_slices_segments_ct_s_seg_s | 797/14/97.5/43.1 |  |
| per_patient | 10352_slices_segments_ct_s_seg_s | 1134/10/15.4/41.5 |  |
| per_patient | 10355_slices_segments_ct_s_seg_s | 451/17/3.9/31.1 |  |
| per_patient | 10456_slices_segments_ct_s_seg_s | 797/10/12.2/34.4 |  |
| per_patient | 10458_slices_segments_ct_s_seg_s | 390/17/22/26.9 |  |
| per_patient | 10543_slices_segments_ct_s_seg_s | 797/15/41.7/53.8 |  |
| per_patient | 11084_slices_segments_ct_s_seg_s | 969/11/51.6/44.8 |  |
| per_patient | 11471_slices_segments_ct_s_seg_s | 797/14/31.7/46.9 |  |
| per_patient | 12196_slices_segments_ct_s_seg_s | 399/7/17.9/13.6 |  |
| per_patient | 12459_slices_segments_ct_s_seg_s | 797/14/26.6/52.2 |  |
| heights | vertebrae | 129 |  |
| heights | vertebrae_measured | 129 |  |
| heights | vertebrae_with_note | 0 |  |
| heights | ha_mm_median_iqr | 24.1 (20.4-28.9) |  |
| heights | hm_mm_median_iqr | 22.5 (19.4-26.6) |  |
| heights | hp_mm_median_iqr | 25.1 (22.6-29.5) |  |
| heights | volume_ml_median_iqr | 39.5 (28.5-54.6) |  |
| heights | min_ratio_lt_0.80 | 19 | ha or hm below 80% of hp (Genant grade 1 or more with posterior reference) |
| heights | genant_grade_0 | 109 | pathological lesions; not traumatic fractures |
| heights | genant_grade_1 | 10 | pathological lesions; not traumatic fractures |
| heights | genant_grade_2 | 7 | pathological lesions; not traumatic fractures |
| heights | genant_grade_3 | 2 | pathological lesions; not traumatic fractures |
| heights | thoracic_hp_median_mm | 24.1 |  |
| heights | lumbar_hp_median_mm | 30.9 |  |
| run | runtime_s | 1181 |  |

| section | metric | value | note |
|:---|:---|:---|:---|
| readers | cases_in_archive | 103 |  |
| readers | cases_evaluated | 30 | random subset |
| readers | read_ok | 30 |  |
| readers | grid_equal | 30 |  |
| readers | label_sets | 0;1;2;3;4:30 |  |
| agreement | dice_median_iqr | 0.799 (0.755-0.817) | threshold 200 HU, slice fill, vs union of 4 bone classes |
| agreement | hd95_mm_median_iqr | 27.0 (24.8-32.1) |  |
| agreement | assd_mm_median_iqr | 4.56 (4.35-5.14) |  |
| agreement | nsd_2mm_median_iqr | 0.554 (0.510-0.619) |  |
| agreement | volume_ratio_median_iqr | 1.206 (1.107-1.268) | threshold / reference |
| agreement | dice_min | 0.666 |  |
| run | bone_mask_s_median | 36.6 |  |
| run | slices_median | 350 |  |
| run | runtime_s | 1435 |  |
