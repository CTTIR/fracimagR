# fracimagR <picture class="cttir-readme-logo"><source class="cttir-logo-dark-source" media="(prefers-color-scheme: dark)" srcset="man/figures/logo-with-name-dark.png" /><img src="man/figures/logo-with-name.png" align="right" alt="fracimagR logo" width="120" height="139" /></picture>

<!-- badges: start -->
[![R-CMD-check](https://github.com/CTTIR/fracimagR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/CTTIR/fracimagR/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/CTTIR/fracimagR/actions/workflows/pkgdown.yaml/badge.svg)](https://cttir.github.io/fracimagR/)
[![Licence: MIT](https://img.shields.io/badge/license-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

The Zenodo DOI `10.5281/zenodo.25522724` is reserved for `fracimagR` and will resolve after publication.

Building blocks for fracture imaging in trauma research and teaching.
`fracimagR` encodes fracture classifications as vectorised functions with
every definition cited, measures radiograph geometry from landmarks, and
turns CT label maps into the quantities fracture studies report: fragment
volumes, gaps, step-offs and 3D gap area, displacement against the
mirrored contralateral side, vertebral body heights with Genant grades,
kyphosis and canal compromise, callus volume and cortical bridging. It
reads NIfTI, MetaImage (`.mha`) and DICOM including DICOM SEG in pure R.
Synthetic phantoms with known fractures let every example run without
external tools or patient data.

Everything runs in R. External segmentation programs (TotalSegmentator,
nnU-Net, Ultralytics YOLO) are optional connections, called as separate
programs, never requirements. Rib fractures and chest injuries are covered
by the sibling package thoraximagR, spinal cord compression by scimagR.

## Installation

```r
# install.packages("pak")
pak::pak("cttir/fracimagR")
```

## Quick start

```r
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

![Sagittal slice of the lumbar phantom with anterior, middle and posterior height lines and the Genant grade of each vertebra](man/figures/readme-spine.png)

![Genant chart: height reduction of the wedge, biconcave, crush and burst phantoms with the grade boundaries](man/figures/readme-genant.png)

![Pelvic ring phantom in 3D, fragments coloured by bone](man/figures/readme-pelvis.png)

![Height map of an articular surface with a depressed fragment and a gap](man/figures/readme-articular.png)

## Modules

| Module | Key functions | Description |
|--------|---------------|-------------|
| **AO/OTA** | `ao_parse()`, `ao_validate()`, `ao_describe()` | 2018 code grammar, legacy and paediatric forms, qualifiers and modifiers |
| **Spine** | `genant_grade()`, `aospine_tl()`, `tl_aosis()`, `tlics()`, `slic()` | Genant grades, AO Spine thoracolumbar classification and score, TLICS, SLIC |
| **Pelvis and limbs** | `young_burgess()`, `tile_class()`, `letournel_class()`, `matta_reduction()`, `garden()`, `pauwels()`, `neer_parts()`, `schatzker()`, `weber()`, `sanders()`, `gustilo_anderson()` | Pelvic ring, acetabulum, femoral neck, proximal humerus, tibial plateau, ankle, calcaneus, open fractures |
| **Healing** | `rust()`, `mrust()`, `callus_volume()`, `callus_hu()`, `cortical_bridging()` | Radiographic union scores and CT callus measures |
| **Radiographs** | `radial_inclination()`, `radial_height()`, `ulnar_variance()`, `volar_tilt()`, `bohler_angle()`, `gissane_angle()`, `pauwels_angle()`, `tip_apex_distance()`, `medial_clear_space()` | Landmark geometry with pixel spacing; `read_landmarks()` also reads 3D Slicer files |
| **Radiograph data** | `read_radiograph()`, `read_annotations()`, `detection_metrics()` | PNG, JPEG and DICOM radiographs; COCO, YOLO, VOC, VGG and Supervisely annotations; detection precision and recall |
| **CT fragments** | `bone_mask_hu()`, `label_fragments()`, `fragment_table()`, `fragment_contacts()`, `fracture_gap()`, `step_off()`, `gap_area_3d()`, `fracture_plane()` | Fragment labelling and descriptors, gaps, step-offs, 3D gap area |
| **Registration** | `mirror_contralateral()`, `register_rigid_icp()`, `fragment_displacement()` | Displacement against the mirrored intact side |
| **Spine CT** | `vertebral_heights()`, `genant_from_mask()`, `kyphosis_angle()`, `canal_compromise()`, `l1_trabecular_hu()` | Body heights in a local vertebral frame, grades, endplate angles, canal narrowing, opportunistic bone density |
| **Images** | `read_image()`, `read_mha()`, `write_mha()`, `read_dicom_series()`, `read_dicom_seg()`, `reorient_ras()` | NIfTI, MetaImage and DICOM in world coordinates |
| **Agreement** | `segmentation_agreement()`, `instance_agreement()`, `grade_agreement()` | Dice and surface distances, fragment matching and panoptic quality, weighted kappa |
| **Plots and 3D** | `plot_slice()`, `plot_vertebral_heights()`, `plot_genant_chart()`, `plot_articular_map()`, `plot_radiograph_landmarks()`, `bone_mesh()`, `plot_mesh_3d()`, `view_3d()`, `view_ct()` | Slices with masks, measurement overlays, surfaces, interactive viewers |
| **Teaching and data** | `frx_example()`, `frx_example_truth()`, `frx_labels()`, `frx_datasets()`, `download_dataset()` | Phantoms with ground truth, label schemes (VerSe, PENGWIN), catalogue of open fracture datasets |
| **Tools** | `totalseg_bones()`, `nnunet_predict()`, `yolo_detect()`, `frx_tools()` | Optional external segmentation and detection, with run receipts |

## Data and licences

The phantoms are drawn from geometric shapes and are covered by the
package licence. `frx_datasets()` lists open fracture CT and radiograph
datasets (VerSe, PENGWIN, CTPelvic1K, PlaTiF, FracAtlas, GRAZPEDWRI-DX and
others) with their licences and access routes. Only CC0 and CC BY data are
marked as redistributable; ShareAlike, non-commercial and restricted data
are used for validation only and never bundled. The validation scripts in
`validation/` report numbers only.

Ultralytics YOLO is licensed under the AGPL-3.0 and some TotalSegmentator
tasks (`appendicular_bones`) need a licence: `fracimagR` only calls them as
separate programs, and their use is subject to their own terms.

## Citation

```r
citation("fracimagR")
```

## Licence

MIT

## Use of LLM tools

Where applicable, LLM tools were used for narrowly defined, non-authorial tasks:
copyediting, prose refinement, Markdown/LaTeX formatting, boilerplate scaffolding
(such as CI configurations and build scripts), and code refactoring. Tools included
[Chat AI](https://kisski.gwdg.de/leistungen/2-02-llm-service/), the KISSKI
(GWDG) service, and self-hosted **Mistral Small (24B, Apache-2.0)** served through
a local **vLLM architecture** on an Ubuntu Linux workstation with Intel
processors and NVIDIA GPUs. Self-hosted use also includes models that were
further trained (fine-tuned) or weight-edited in-house for specific tasks.
All self-hosted models ran locally, with no data sent to third parties.

All scientific claims, methodological choices, analyses, interpretations and
conclusions remain the authors' own. Where applicable, LLM-generated material
must be reviewed and revised before inclusion, and references must be verified
against their DOI, arXiv ID or ISBN.

Local software setup: vLLM with Python/PyTorch, plus R and RStudio.

## Branding

Editable R artwork and regeneration instructions are in [tools/branding](https://github.com/CTTIR/fracimagR/blob/main/tools/branding/README.md).
