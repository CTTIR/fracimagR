# fracimagR 0.1.0

First version.

## Classifications

* AO/OTA 2018 code grammar: `ao_parse()`, `ao_validate()` and `ao_describe()`
  read the 2018 form, the older hyphenated form and the paediatric form,
  with qualifiers and universal modifiers; code tables are written for the
  package and reproduce no compendium text.
* Spine: `genant_grade()` and `genant_from_ratio()` (reference height and
  boundary handling as arguments), `aospine_tl()` and `tl_aosis()`,
  `tlics()`, `slic()`.
* Pelvis and acetabulum: `young_burgess()`, `tile_class()`,
  `letournel_class()`, `matta_reduction()`.
* Limbs: `garden()`, `pauwels()`, `neer_parts()`, `schatzker()`,
  `weber()`, `sanders()`, `gustilo_anderson()`.
* Healing: `rust()` and `mrust()`. Agreement: `grade_agreement()`.

## Radiographs

* Landmark geometry: `radial_inclination()`, `radial_height()`,
  `ulnar_variance()`, `volar_tilt()`, `distal_radius_panel()`,
  `bohler_angle()`, `gissane_angle()`, `pauwels_angle()`,
  `garden_alignment_index()`, `tip_apex_distance()`,
  `medial_clear_space()`, `tibiofibular_clear_space()`, with
  `landmarks_template()`, `read_landmarks()` (CSV and 3D Slicer) and
  `plot_radiograph_landmarks()`.
* `read_radiograph()` (PNG including 16-bit, JPEG, DICOM),
  `read_annotations()` (COCO, YOLO, Pascal VOC, VGG, Supervisely),
  `detection_metrics()` and `box_iou()`.

## CT

* Images: `read_mha()` and `write_mha()` (MetaImage), `read_dicom_series()`
  and `read_dicom_seg()` in pure R.
* Fragments: `bone_mask_hu()`, `label_fragments()`, `fragment_table()`,
  `fragment_contacts()`, `fracture_gap()`, `step_off()`, `gap_area_3d()`,
  `articular_map()`, `plot_articular_map()`, `fracture_plane()`,
  `pengwin_labels()`.
* Registration: `mirror_contralateral()`, `register_rigid_icp()`,
  `fragment_displacement()`.
* Spine: `vertebral_heights()`, `genant_from_mask()`, `kyphosis_angle()`,
  `canal_compromise()`, `l1_trabecular_hu()`, `verse_labels()`,
  `plot_vertebral_heights()`, `plot_genant_chart()`.
* Healing: `callus_volume()`, `callus_hu()`, `cortical_bridging()`.
* Agreement: `instance_agreement()` for fragment instance maps.

## Data, phantoms and tools

* Synthetic phantoms with known fractures (`frx_example()`,
  `frx_example_truth()`): four lumbar fractures, a pelvic ring injury, a
  femoral neck fracture, an articular surface, a healing shaft and six
  radiograph landmark sets. Label schemes in `frx_labels()`.
* `frx_datasets()` catalogues open fracture imaging datasets with their
  licences; only CC0 and CC BY data are marked as redistributable.
* Optional wrappers, run as separate programs: `totalseg_bones()`,
  `nnunet_predict()`, `yolo_detect()`.
