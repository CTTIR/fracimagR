# fracimagR ![fracimagR logo](reference/figures/logo-with-name.png)

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and
will resolve after publication.

Building blocks for fracture imaging in trauma research and teaching.
`fracimagR` encodes fracture classifications as vectorised functions
with every definition cited, measures radiograph geometry from
landmarks, and turns CT label maps into the quantities fracture studies
report: fragment volumes, gaps, step-offs and 3D gap area, displacement
against the mirrored contralateral side, vertebral body heights with
Genant grades, kyphosis and canal compromise, callus volume and cortical
bridging. It reads NIfTI, MetaImage (`.mha`) and DICOM including DICOM
SEG in pure R. Synthetic phantoms with known fractures let every example
run without external tools or patient data.

Everything runs in R. External segmentation programs (TotalSegmentator,
nnU-Net, Ultralytics YOLO) are optional connections, called as separate
programs, never requirements. Rib fractures and chest injuries are
covered by the sibling package thoraximagR, spinal cord compression by
scimagR.

## Installation

``` r

# install.packages("pak")
pak::pak("cttir/fracimagR")
```

## Quick start

``` r

library(fracimagR)

# Classifications
ao_parse(c("31B2.1", "2R3A2.1", "23r-M/2.1"))
genant_grade(ha = 17, hm = 21, hp = 25)
tl_aosis("A3", neurology = "N1")
young_burgess("APC", symphysis_mm = 35, anterior_si = TRUE)

# A vertebral fracture on CT
mask <- frx_example("spine_wedge", "mask")
g <- genant_from_mask(mask)
plot_vertebral_heights(frx_example("spine_wedge"), mask, heights = g)
canal_compromise(frx_example("spine_burst", "mask"), level = 21)

# Pelvic fragments, gaps and displacement
fr <- label_fragments(frx_example("pelvis_apc"), opening_mm = 0)
fragment_displacement(frx_example("pelvis_apc", "mask"), moving = 21,
                      reference = c(11, 12), midline = 1)
step_off(frx_example("articular", "mask"), 1, 3, up = c(0, 0, 1))

# Radiograph geometry
pa <- read_landmarks(frx_example("radius_pa"))
radial_inclination(pa, pixel_spacing = 0.1)
```

![Sagittal slice of the lumbar phantom with anterior, middle and
posterior height lines and the Genant grade of each
vertebra](reference/figures/readme-spine.png)

Sagittal slice of the lumbar phantom with anterior, middle and posterior
height lines and the Genant grade of each vertebra

![Genant chart: height reduction of the wedge, biconcave, crush and
burst phantoms with the grade
boundaries](reference/figures/readme-genant.png)

Genant chart: height reduction of the wedge, biconcave, crush and burst
phantoms with the grade boundaries

![Pelvic ring phantom in 3D, fragments coloured by
bone](reference/figures/readme-pelvis.png)

Pelvic ring phantom in 3D, fragments coloured by bone

![Height map of an articular surface with a depressed fragment and a
gap](reference/figures/readme-articular.png)

Height map of an articular surface with a depressed fragment and a gap

## Modules

| Module | Key functions | Description |
|----|----|----|
| **AO/OTA** | [`ao_parse()`](https://cttir.github.io/fracimagR/reference/ao_parse.md), [`ao_validate()`](https://cttir.github.io/fracimagR/reference/ao_parse.md), [`ao_describe()`](https://cttir.github.io/fracimagR/reference/ao_parse.md) | 2018 code grammar, legacy and paediatric forms, qualifiers and modifiers |
| **Spine** | [`genant_grade()`](https://cttir.github.io/fracimagR/reference/genant_grade.md), [`aospine_tl()`](https://cttir.github.io/fracimagR/reference/aospine_tl.md), [`tl_aosis()`](https://cttir.github.io/fracimagR/reference/aospine_tl.md), [`tlics()`](https://cttir.github.io/fracimagR/reference/tlics.md), [`slic()`](https://cttir.github.io/fracimagR/reference/slic.md) | Genant grades, AO Spine thoracolumbar classification and score, TLICS, SLIC |
| **Pelvis and limbs** | [`young_burgess()`](https://cttir.github.io/fracimagR/reference/young_burgess.md), [`tile_class()`](https://cttir.github.io/fracimagR/reference/tile_class.md), [`letournel_class()`](https://cttir.github.io/fracimagR/reference/letournel_class.md), [`matta_reduction()`](https://cttir.github.io/fracimagR/reference/matta_reduction.md), [`garden()`](https://cttir.github.io/fracimagR/reference/garden.md), [`pauwels()`](https://cttir.github.io/fracimagR/reference/pauwels.md), [`neer_parts()`](https://cttir.github.io/fracimagR/reference/neer_parts.md), [`schatzker()`](https://cttir.github.io/fracimagR/reference/schatzker.md), [`weber()`](https://cttir.github.io/fracimagR/reference/weber.md), [`sanders()`](https://cttir.github.io/fracimagR/reference/sanders.md), [`gustilo_anderson()`](https://cttir.github.io/fracimagR/reference/gustilo_anderson.md) | Pelvic ring, acetabulum, femoral neck, proximal humerus, tibial plateau, ankle, calcaneus, open fractures |
| **Healing** | [`rust()`](https://cttir.github.io/fracimagR/reference/rust.md), [`mrust()`](https://cttir.github.io/fracimagR/reference/rust.md), [`callus_volume()`](https://cttir.github.io/fracimagR/reference/callus_volume.md), [`callus_hu()`](https://cttir.github.io/fracimagR/reference/callus_volume.md), [`cortical_bridging()`](https://cttir.github.io/fracimagR/reference/cortical_bridging.md) | Radiographic union scores and CT callus measures |
| **Radiographs** | [`radial_inclination()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`radial_height()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`ulnar_variance()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`volar_tilt()`](https://cttir.github.io/fracimagR/reference/radial_inclination.md), [`bohler_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md), [`gissane_angle()`](https://cttir.github.io/fracimagR/reference/bohler_angle.md), [`pauwels_angle()`](https://cttir.github.io/fracimagR/reference/pauwels_angle.md), [`tip_apex_distance()`](https://cttir.github.io/fracimagR/reference/tip_apex_distance.md), [`medial_clear_space()`](https://cttir.github.io/fracimagR/reference/medial_clear_space.md) | Landmark geometry with pixel spacing; [`read_landmarks()`](https://cttir.github.io/fracimagR/reference/read_landmarks.md) also reads 3D Slicer files |
| **Radiograph data** | [`read_radiograph()`](https://cttir.github.io/fracimagR/reference/read_radiograph.md), [`read_annotations()`](https://cttir.github.io/fracimagR/reference/read_annotations.md), [`detection_metrics()`](https://cttir.github.io/fracimagR/reference/detection_metrics.md) | PNG, JPEG and DICOM radiographs; COCO, YOLO, VOC, VGG and Supervisely annotations; detection precision and recall |
| **CT fragments** | [`bone_mask_hu()`](https://cttir.github.io/fracimagR/reference/bone_mask_hu.md), [`label_fragments()`](https://cttir.github.io/fracimagR/reference/label_fragments.md), [`fragment_table()`](https://cttir.github.io/fracimagR/reference/fragment_table.md), [`fragment_contacts()`](https://cttir.github.io/fracimagR/reference/fragment_contacts.md), [`fracture_gap()`](https://cttir.github.io/fracimagR/reference/fracture_gap.md), [`step_off()`](https://cttir.github.io/fracimagR/reference/step_off.md), [`gap_area_3d()`](https://cttir.github.io/fracimagR/reference/gap_area_3d.md), [`fracture_plane()`](https://cttir.github.io/fracimagR/reference/fracture_plane.md) | Fragment labelling and descriptors, gaps, step-offs, 3D gap area |
| **Registration** | [`mirror_contralateral()`](https://cttir.github.io/fracimagR/reference/mirror_contralateral.md), [`register_rigid_icp()`](https://cttir.github.io/fracimagR/reference/register_rigid_icp.md), [`fragment_displacement()`](https://cttir.github.io/fracimagR/reference/fragment_displacement.md) | Displacement against the mirrored intact side |
| **Spine CT** | [`vertebral_heights()`](https://cttir.github.io/fracimagR/reference/vertebral_heights.md), [`genant_from_mask()`](https://cttir.github.io/fracimagR/reference/genant_from_mask.md), [`kyphosis_angle()`](https://cttir.github.io/fracimagR/reference/kyphosis_angle.md), [`canal_compromise()`](https://cttir.github.io/fracimagR/reference/canal_compromise.md), [`l1_trabecular_hu()`](https://cttir.github.io/fracimagR/reference/l1_trabecular_hu.md) | Body heights in a local vertebral frame, grades, endplate angles, canal narrowing, opportunistic bone density |
| **Images** | [`read_image()`](https://cttir.github.io/fracimagR/reference/frx_image.md), [`read_mha()`](https://cttir.github.io/fracimagR/reference/read_mha.md), [`write_mha()`](https://cttir.github.io/fracimagR/reference/read_mha.md), [`read_dicom_series()`](https://cttir.github.io/fracimagR/reference/read_dicom_series.md), [`read_dicom_seg()`](https://cttir.github.io/fracimagR/reference/read_dicom_seg.md), [`reorient_ras()`](https://cttir.github.io/fracimagR/reference/reorient_ras.md) | NIfTI, MetaImage and DICOM in world coordinates |
| **Agreement** | [`segmentation_agreement()`](https://cttir.github.io/fracimagR/reference/segmentation_agreement.md), [`instance_agreement()`](https://cttir.github.io/fracimagR/reference/instance_agreement.md), [`grade_agreement()`](https://cttir.github.io/fracimagR/reference/grade_agreement.md) | Dice and surface distances, fragment matching and panoptic quality, weighted kappa |
| **Plots and 3D** | [`plot_slice()`](https://cttir.github.io/fracimagR/reference/plot_slice.md), [`plot_vertebral_heights()`](https://cttir.github.io/fracimagR/reference/plot_vertebral_heights.md), [`plot_genant_chart()`](https://cttir.github.io/fracimagR/reference/plot_genant_chart.md), [`plot_articular_map()`](https://cttir.github.io/fracimagR/reference/plot_articular_map.md), [`plot_radiograph_landmarks()`](https://cttir.github.io/fracimagR/reference/plot_radiograph_landmarks.md), [`bone_mesh()`](https://cttir.github.io/fracimagR/reference/bone_mesh.md), [`plot_mesh_3d()`](https://cttir.github.io/fracimagR/reference/plot_mesh_3d.md), [`view_3d()`](https://cttir.github.io/fracimagR/reference/view_3d.md), [`view_ct()`](https://cttir.github.io/fracimagR/reference/view_ct.md) | Slices with masks, measurement overlays, surfaces, interactive viewers |
| **Teaching and data** | [`frx_example()`](https://cttir.github.io/fracimagR/reference/frx_example.md), [`frx_example_truth()`](https://cttir.github.io/fracimagR/reference/frx_example.md), [`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md), [`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md), [`download_dataset()`](https://cttir.github.io/fracimagR/reference/download_dataset.md) | Phantoms with ground truth, label schemes (VerSe, PENGWIN), catalogue of open fracture datasets |
| **Tools** | [`totalseg_bones()`](https://cttir.github.io/fracimagR/reference/totalseg_bones.md), [`nnunet_predict()`](https://cttir.github.io/fracimagR/reference/nnunet_predict.md), [`yolo_detect()`](https://cttir.github.io/fracimagR/reference/yolo_detect.md), [`frx_tools()`](https://cttir.github.io/fracimagR/reference/check_tools.md) | Optional external segmentation and detection, with run receipts |

## Data and licences

The phantoms are drawn from geometric shapes and are covered by the
package licence.
[`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md)
lists open fracture CT and radiograph datasets (VerSe, PENGWIN,
CTPelvic1K, PlaTiF, FracAtlas, GRAZPEDWRI-DX and others) with their
licences and access routes. Only CC0 and CC BY data are marked as
redistributable; ShareAlike, non-commercial and restricted data are used
for validation only and never bundled. The validation scripts in
`validation/` report numbers only.

Ultralytics YOLO is licensed under the AGPL-3.0 and some
TotalSegmentator tasks (`appendicular_bones`) need a licence:
`fracimagR` only calls them as separate programs, and their use is
subject to their own terms.

## Citation

``` r

citation("fracimagR")
```

## Licence

MIT

## Use of LLM tools

Where applicable, LLM tools were used for narrowly defined,
non-authorial tasks: copyediting, prose refinement, Markdown/LaTeX
formatting, boilerplate scaffolding (such as CI configurations and build
scripts), and code refactoring. Tools included [Chat
AI](https://kisski.gwdg.de/leistungen/2-02-llm-service/), the KISSKI
(GWDG) service, and self-hosted **Mistral Small (24B, Apache-2.0)**
served through a local **vLLM architecture** on an Ubuntu Linux
workstation with Intel processors and NVIDIA GPUs. Self-hosted use also
includes models that were further trained (fine-tuned) or weight-edited
in-house for specific tasks. All self-hosted models ran locally, with no
data sent to third parties.

All scientific claims, methodological choices, analyses, interpretations
and conclusions remain the authors’ own. Where applicable, LLM-generated
material must be reviewed and revised before inclusion, and references
must be verified against their DOI, arXiv ID or ISBN.

Local software setup: vLLM with Python/PyTorch, plus R and RStudio.

## Branding

Editable R artwork and regeneration instructions are in
[tools/branding](https://github.com/CTTIR/fracimagR/blob/main/tools/branding/README.md).
