#' Example Fracture Phantoms and Landmark Sets
#'
#' `fracimagR` ships small synthetic CT phantoms with known fractures, drawn
#' from geometric shapes (no patient data, no third-party images), and
#' landmark sets of radiographs with known angles and distances. Every
#' measurement function can be tried on them, and the truth tables give the
#' values it should recover.
#'
#' CT phantoms (`what = "image"` for the CT in HU, `"mask"` for the label
#' map):
#'
#' | Name | Grid | Findings | Labels |
#' |---|---|---|---|
#' | `spine_wedge` | 1 mm | L1-L3; L2 wedge fracture (anterior height 17 of 25 mm posteriorly) | VerSe: 20 L1, 21 L2, 22 L3 |
#' | `spine_biconcave` | 1 mm | L2 biconcave (middle height 20 mm, anterior and posterior 26 mm) | VerSe |
#' | `spine_crush` | 1 mm | L2 crush (all heights 14 mm; neighbours 26 mm) | VerSe |
#' | `spine_burst` | 1 mm | L2 burst (heights 20 mm) with a retropulsed posterior wall fragment narrowing the canal | VerSe |
#' | `pelvis_apc` | 2 mm | pelvic ring: right hemipelvis rotated externally by 12 degrees (open book), left pubic fragment after fractures of both rami | PENGWIN 2024: 1 sacrum, 11 left hip, 12 left pubic fragment, 21 right hip |
#' | `femoral_neck` | 1 mm | femoral neck fracture at a Pauwels angle of 55 degrees, head fragment distracted 3 mm and sheared 4 mm | 1 head-neck, 2 shaft fragment |
#' | `articular` | 1 mm | articular block with a split fragment (gap 2 mm) and a depressed fragment (step-off 3 mm) | 1 main, 2 split, 3 depressed fragment |
#' | `shaft_callus` | 1 mm | long-bone shaft, transverse fracture (gap 3 mm), periosteal callus bridging three of four quadrants | 1 proximal, 2 distal fragment, 4 callus |
#'
#' The vertebrae have a one-voxel cortex of 900 HU around trabecular bone
#' of 140 HU; the other bones a cortex of 1000-1200 HU. Landmark sets
#' (`what` is ignored; the result is a CSV file for [read_landmarks()]):
#' `radius_pa`, `radius_lateral`, `calcaneus_lateral`, `hip_ap`,
#' `hip_lateral` and `ankle_mortise`, in pixels of 0.1 mm.
#'
#' `frx_example_truth()` returns the ground truth: `"spine"` (heights,
#' canal areas and trabecular HU per level), `"fragments"` (voxel counts and
#' volumes per label), `"measures"` (gaps, step-off, gap area, angles,
#' rigid displacement, callus volume and bridging) and `"radiograph"`
#' (angles and distances of the landmark sets). The scripts that build them
#' are in the package source (`data-raw/make_fracture_phantom.R` and
#' `data-raw/make_radiograph_landmarks.R`).
#'
#' @param name Character. A phantom or landmark set (see the tables).
#' @param what Character. `"image"` or `"mask"` (CT phantoms only).
#' @param table Character. `"spine"`, `"fragments"`, `"measures"` or
#'   `"radiograph"`.
#' @return `frx_example()`: path to a NIfTI or CSV file.
#'   `frx_example_truth()`: a tibble.
#' @seealso [frx_labels()] for the label schemes.
#' @export
#' @examples
#' ct <- frx_example("spine_wedge")
#' read_image(ct)
#' frx_example_truth("spine")
#' frx_example_truth("measures")
#' read_landmarks(frx_example("radius_pa"))
frx_example <- function(name = c("spine_wedge", "spine_biconcave",
                                 "spine_crush", "spine_burst", "pelvis_apc",
                                 "femoral_neck", "articular", "shaft_callus",
                                 "radius_pa", "radius_lateral",
                                 "calcaneus_lateral", "hip_ap", "hip_lateral",
                                 "ankle_mortise"),
                        what = c("image", "mask")) {
  name <- rlang::arg_match(name)
  what <- rlang::arg_match(what)
  landmark_sets <- c("radius_pa", "radius_lateral", "calcaneus_lateral",
                     "hip_ap", "hip_lateral", "ankle_mortise")
  file <- if (name %in% landmark_sets) {
    paste0("landmarks_", name, ".csv")
  } else {
    paste0(name, if (what == "mask") "_mask", ".nii.gz")
  }
  system.file("extdata", "phantom", file, package = "fracimagR",
              mustWork = TRUE)
}

#' @rdname frx_example
#' @export
frx_example_truth <- function(table = c("spine", "fragments", "measures",
                                        "radiograph")) {
  table <- rlang::arg_match(table)
  file <- system.file("extdata", "phantom", paste0("truth_", table, ".csv"),
                      package = "fracimagR", mustWork = TRUE)
  readr::read_csv(file, show_col_types = FALSE)
}
