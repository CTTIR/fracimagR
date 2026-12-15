# Validation

Scripts V0-V10 check fracimagR on its synthetic phantoms and on open data
sets. The data are not part of the package; each script reads its data from
a folder given in an environment variable (see the script header) and
writes numbers only to `results/`. The open-data validation article shows
these tables.

| Script | Data (licence) | Result |
|---|---|---|
| v0-phantoms.R | package phantoms | 66 checks; largest absolute errors: 0.49 mm, 2.4 degrees (CT Pauwels plane 57.4 vs 55), 4 mm^2 (gap area 76 vs 80), 0 mL, 0 HU, 0 counts |
| v1-verse19-genant.R | VerSe'19, 160 series (CC BY-SA 4.0) | Genant grades from the reference masks against the readers' grades; see below |
| v2-verse19-totalseg.R | VerSe'19 | not run: TotalSegmentator not installed |
| v3-pengwin-fragments.R | PENGWIN 2024 Task 1, 100 CTs (CC BY 4.0) | 5-fold cross-validated `label_fragments()` parameters: panoptic quality 0.54, matched Dice 0.87; package default (200 HU / 1 mm / 0.5 mL) PQ 0.48; fragments found per case 3.2 against 5.75 labelled |
| v4-pengwin-mirror.R | PENGWIN 2024 (CC BY 4.0) | mirror registration of the injured hip: rotation median 11.5 degrees (unilateral, n = 62) and 11.8 degrees (controls, n = 4); RMSE 1.16 mm; 89 % converged. No ground truth |
| v5-rsna-cspine.R | RSNA 2022 cervical spine (non-commercial) | not run: needs Kaggle access |
| v6-fracatlas-annotations.R | FracAtlas, 4,085 images (CC BY 4.0) | 924 boxes in 719 images; COCO, VGG, VOC and YOLO readers agree (median IoU 0.97-1.00, YOLO AP 1.0) |
| v7-grazpedwri-ao.R | GRAZPEDWRI-DX, 20,327 images (CC BY 4.0) | `ao_parse()`: 19,965 of 19,998 codes valid (99.83 %); YOLO and Supervisely fracture boxes agree (recall and precision 1.0 at IoU 0.5) |
| v8-platif.R | PlaTiF, 186 patients (CC BY 4.0) | Schatzker type of all 128 fractured patients recoded identically by `schatzker()`; 183 of 186 MAT files read with matching mask; label stored in the MAT file differs from the workbook in 66 |
| v9-spinemets-dicom-seg.R | Spine-Mets-CT-SEG, 10 patients (CC BY 4.0) | pure-R DICOM CT and DICOM SEG reading 10/10, label-map grid equal to CT 10/10; heights on 129/129 vertebrae |
| v10-ctpelvic1k-bone-mask.R | CTPelvic1K dataset 6, 30 of 103 CTs (CC BY 4.0) | `bone_mask_hu(200)` vs reference bone: Dice median 0.80 (IQR 0.76-0.82), HD95 27 mm, NSD 2 mm 0.55, volume ratio 1.21 |

## V1: Genant grades on VerSe'19

Heights from `vertebral_heights()` on the reference vertebra masks;
reader grades from appendix E1 of Loeffler et al. (2020). Test split:
294 graded vertebrae, 64 fractures. Kappa is quadratically weighted.

| Rule (test split) | Agreement | Kappa | Sens. >= 1 | Spec. >= 1 | AUC >= 2 |
|---|---|---|---|---|---|
| 20/25/40, posterior reference | 0.84 | 0.71 | 0.50 | 0.98 | 0.87 |
| 20/25/40, adjacent reference | 0.82 | 0.72 | 0.43 | 0.98 | 0.93 |
| 20/25/40, larger of both (`ref = "both"`) | 0.85 | 0.81 | 0.58 | 0.97 | 0.95 |
| thresholds 18/24/31 fitted on training + validation, larger of both | 0.83 | 0.81 | 0.61 | 0.95 | - |
| ordinal model of five height ratios | 0.81 | 0.67 | 0.36 | 0.99 | - |

The fitted thresholds and the ordinal model did not improve on the
default limits, so the package ships no coefficients from VerSe; the
fitted values are kept in `results/v1-verse19-thresholds.csv` and
`results/v1-verse19-ordinal.csv` for reference. Morphology (wedge,
biconcave, crush) agreed in 48 % of the 106 vertebrae graded as fractured
by both. VerSe holds osteoporotic and insufficiency fractures only.
