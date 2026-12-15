# Changelog

## fracimagR 0.1.0

First version.

### Classifications

- AO/OTA 2018 code grammar:
  [`ao_parse()`](https://cttir.github.io/fracimagR/reference/ao_parse.md),
  [`ao_validate()`](https://cttir.github.io/fracimagR/reference/ao_parse.md)
  and
  [`ao_describe()`](https://cttir.github.io/fracimagR/reference/ao_parse.md)
  read the 2018 form, the older hyphenated form and the paediatric form,
  with qualifiers and universal modifiers; code tables are written for
  the package and reproduce no compendium text.
- Spine:
  [`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md)
  and
  [`genant_from_ratio()`](https://cttir.github.io/fracimagR/reference/genant_grade.md)
  (reference height and boundary handling as arguments),
  [`aospine_tl()`](https://cttir.github.io/fracimagR/reference/aospine_tl.md)
  and
  [`tl_aosis()`](https://cttir.github.io/fracimagR/reference/aospine_tl.md),
  [`tlics()`](https://cttir.github.io/fracimagR/reference/tlics.md),
  [`slic()`](https://cttir.github.io/fracimagR/reference/slic.md).
- Pelvis and acetabulum:
  [`young_burgess()`](https://cttir.github.io/fracimagR/reference/young_burgess.md),
  [`tile_class()`](https://cttir.github.io/fracimagR/reference/tile_class.md),
  [`letournel_class()`](https://cttir.github.io/fracimagR/reference/letournel_class.md),
  [`matta_reduction()`](https://cttir.github.io/fracimagR/reference/matta_reduction.md).
- Limbs:
  [`garden()`](https://cttir.github.io/fracimagR/reference/garden.md),
  [`pauwels()`](https://cttir.github.io/fracimagR/reference/pauwels.md),
  [`neer_parts()`](https://cttir.github.io/fracimagR/reference/neer_parts.md),
  [`schatzker()`](https://cttir.github.io/fracimagR/reference/schatzker.md),
  [`weber()`](https://cttir.github.io/fracimagR/reference/weber.md),
  [`sanders()`](https://cttir.github.io/fracimagR/reference/sanders.md),
  [`gustilo_anderson()`](https://cttir.github.io/fracimagR/reference/gustilo_anderson.md).
- Healing:
  [`rust()`](https://cttir.github.io/fracimagR/reference/rust.md) and
  [`mrust()`](https://cttir.github.io/fracimagR/reference/rust.md).
  Agreement:
  [`grade_agreement()`](https://cttir.github.io/fracimagR/reference/grade_agreement.md).

### Radiographs

- Landmark geometry:
  [`radial_inclination()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md),
  [`radial_height()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md),
  [`ulnar_variance()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md),
  [`volar_tilt()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md),
  [`distal_radius_panel()`](https://cttir.github.io/fracimagR/reference/distal_radius_panel.md),
  [`bohler_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md),
  [`gissane_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md),
  [`pauwels_angle()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md),
  [`garden_alignment_index()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md),
  [`tip_apex_distance()`](https://cttir.github.io/fracimagR/reference/tip_apex_distance.md),
  [`medial_clear_space()`](https://cttir.github.io/fracimagR/reference/medial_clear_space.md),
  [`tibiofibular_clear_space()`](https://cttir.github.io/fracimagR/reference/medial_clear_space.md),
  with
  [`landmarks_template()`](https://cttir.github.io/fracimagR/reference/landmarks_template.md),
  [`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md)
  (CSV and 3D Slicer) and
  [`plot_radiograph_landmarks()`](https://cttir.github.io/fracimagR/reference/plot_radiograph_landmarks.md).
- [`read_radiograph()`](https://cttir.github.io/fracimagR/reference/read_radiograph.md)
  (PNG including 16-bit, JPEG, DICOM),
  [`read_annotations()`](https://cttir.github.io/fracimagR/reference/read_annotations.md)
  (COCO, YOLO, Pascal VOC, VGG, Supervisely),
  [`detection_metrics()`](https://cttir.github.io/fracimagR/reference/detection_metrics.md)
  and
  [`box_iou()`](https://cttir.github.io/fracimagR/reference/detection_metrics.md).

### CT

- Images:
  [`read_mha()`](https://cttir.github.io/fracimagR/reference/read_mha.md)
  and
  [`write_mha()`](https://cttir.github.io/fracimagR/reference/read_mha.md)
  (MetaImage),
  [`read_dicom_series()`](https://cttir.github.io/fracimagR/reference/read_dicom_series.md)
  and
  [`read_dicom_seg()`](https://cttir.github.io/fracimagR/reference/read_dicom_seg.md)
  in pure R.
- Fragments:
  [`bone_mask_hu()`](https://cttir.github.io/fracimagR/reference/bone_mask_hu.md),
  [`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md),
  [`fragment_table()`](https://cttir.github.io/fracimagR/reference/fragment_table.md),
  [`fragment_contacts()`](https://cttir.github.io/fracimagR/reference/fragment_contacts.md),
  [`fracture_gap()`](https://cttir.github.io/fracimagR/reference/fracture_gap.md),
  [`step_off()`](https://cttir.github.io/fracimagR/reference/step_off.md),
  [`gap_area_3d()`](https://cttir.github.io/fracimagR/reference/gap_area_3d.md),
  [`articular_map()`](https://cttir.github.io/fracimagR/reference/articular_map.md),
  [`plot_articular_map()`](https://cttir.github.io/fracimagR/reference/plot_articular_map.md),
  [`fracture_plane()`](https://cttir.github.io/fracimagR/reference/fracture_plane.md),
  [`pengwin_labels()`](https://cttir.github.io/fracimagR/reference/pengwin_labels.md).
- Registration:
  [`mirror_contralateral()`](https://cttir.github.io/fracimagR/reference/mirror_contralateral.md),
  [`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md),
  [`fragment_displacement()`](https://cttir.github.io/fracimagR/reference/fragment_displacement.md).
- Spine:
  [`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md),
  [`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md),
  [`kyphosis_angle()`](https://cttir.github.io/fracimagR/reference/kyphosis_angle.md),
  [`canal_compromise()`](https://cttir.github.io/fracimagR/reference/canal_compromise.md),
  [`l1_trabecular_hu()`](https://cttir.github.io/fracimagR/reference/l1_trabecular_hu.md),
  [`verse_labels()`](https://cttir.github.io/fracimagR/reference/verse_labels.md),
  [`plot_vertebral_heights()`](https://cttir.github.io/fracimagR/reference/plot_vertebral_heights.md),
  [`plot_genant_chart()`](https://cttir.github.io/fracimagR/reference/plot_genant_chart.md).
- Healing:
  [`callus_volume()`](https://cttir.github.io/fracimagR/reference/callus_volume.md),
  [`callus_hu()`](https://cttir.github.io/fracimagR/reference/callus_volume.md),
  [`cortical_bridging()`](https://cttir.github.io/fracimagR/reference/cortical_bridging.md).
- Agreement:
  [`instance_agreement()`](https://cttir.github.io/fracimagR/reference/instance_agreement.md)
  for fragment instance maps.

### Data, phantoms and tools

- Synthetic phantoms with known fractures
  ([`frx_example()`](https://cttir.github.io/fracimagR/reference/frx_example.md),
  [`frx_example_truth()`](https://cttir.github.io/fracimagR/reference/frx_example.md)):
  four lumbar fractures, a pelvic ring injury, a femoral neck fracture,
  an articular surface, a healing shaft and six radiograph landmark
  sets. Label schemes in
  [`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md).
- [`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md)
  catalogues open fracture imaging datasets with their licences; only
  CC0 and CC BY data are marked as redistributable.
- Optional wrappers, run as separate programs:
  [`totalseg_bones()`](https://cttir.github.io/fracimagR/reference/totalseg_bones.md),
  [`nnunet_predict()`](https://cttir.github.io/fracimagR/reference/nnunet_predict.md),
  [`yolo_detect()`](https://cttir.github.io/fracimagR/reference/yolo_detect.md).
