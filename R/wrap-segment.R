#' Segment Bones with TotalSegmentator
#'
#' Thin wrapper around TotalSegmentator (Wasserthal et al. 2023), run on a
#' CT in NIfTI format as a separate program. It is not needed by the rest of
#' the package and is found on the `PATH` after `pip install
#' TotalSegmentator` (see [check_tools()]).
#'
#' - `task = "total"` runs the openly licensed `total` task restricted
#'   (`--roi_subset`) to the bones chosen in `bones`: cervical, thoracic and
#'   lumbar vertebrae and S1, sacrum, hip bones, femora, humeri, scapulae,
#'   clavicles and skull. One mask file per structure is written. Ribs and
#'   sternum are covered by the sibling package thoraximagR.
#' - `task = "vertebrae_body"` segments the vertebral bodies (without the
#'   posterior elements), useful for [vertebral_heights()]; written as one
#'   label map.
#' - `task = "appendicular_bones"` segments bones of the limbs (patella,
#'   tibia, fibula, tarsal, metatarsal and hand bones). **This task needs a
#'   TotalSegmentator licence** (free for non-commercial use on request);
#'   the wrapper warns when no licence number is configured. Check the
#'   TotalSegmentator documentation for the current licence of each task.
#'
#' Outputs are written next to the input unless a folder or file is given.
#' An existing output made from the same input and arguments is reused,
#' unless `overwrite = TRUE`; a receipt with checksums records what was
#' run. Automatic masks are a starting point: TotalSegmentator was trained
#' mostly on intact bones and labels a fractured bone as one structure, so
#' fragments are separated afterwards with [label_fragments()].
#'
#' @param input Character. Path to the CT (`.nii` or `.nii.gz`).
#' @param task Character. `"total"` (default), `"vertebrae_body"` or
#'   `"appendicular_bones"`.
#' @param bones Character. Bone groups for `task = "total"`: any of
#'   `"spine"`, `"pelvis"`, `"femur"`, `"upper_limb"`, `"skull"`. Default
#'   all.
#' @param output_dir Character. Output folder (`task = "total"`). Default:
#'   `<input>_totalseg_bones` next to the input.
#' @param output Character. Output label map for the other tasks. Default:
#'   `<input>_totalseg_<task>.nii.gz` next to the input.
#' @param device Character. `"cpu"`, `"gpu"` or `"gpu:X"`.
#' @param fast Logical. Use TotalSegmentator's faster 3 mm model
#'   (`task = "total"` only). Default `FALSE`.
#' @param overwrite Logical. Run again even if the output exists. Default
#'   `FALSE`.
#' @param verbose Logical. Print the command and the tool's output.
#'   Default `TRUE`.
#' @return `task = "total"`: path of the output folder with attribute
#'   `files` (one mask per structure). Other tasks: path of the label map.
#'   `NA` with a warning if the tool fails.
#' @references Wasserthal J, Breit HC, Meyer MT, et al. (2023).
#'   TotalSegmentator: robust segmentation of 104 anatomic structures in CT
#'   images. *Radiology: Artificial Intelligence* 5(5):e230024.
#'   \doi{10.1148/ryai.230024}
#' @seealso [totalseg_bone_rois()], [nnunet_predict()], [check_tools()]
#' @export
#' @examples
#' totalseg_bone_rois("pelvis")
#' \dontrun{
#' out <- totalseg_bones("pelvis_ct.nii.gz", bones = c("pelvis", "spine"))
#' attr(out, "files")
#' totalseg_bones("spine_ct.nii.gz", task = "vertebrae_body")
#' }
totalseg_bones <- function(input, task = c("total", "vertebrae_body",
                                           "appendicular_bones"),
                           bones = c("spine", "pelvis", "femur", "upper_limb",
                                     "skull"),
                           output_dir = NULL, output = NULL, device = "cpu",
                           fast = FALSE, overwrite = FALSE, verbose = TRUE) {
  check_nifti_input(input)
  task <- rlang::arg_match(task)
  if (task == "total") {
    bones <- rlang::arg_match(bones, multiple = TRUE)
    rois <- totalseg_bone_rois(bones)
    output_dir <- output_dir %||% paste0(nii_stem(input), "_totalseg_bones")
    expected <- file.path(output_dir, paste0(rois, ".nii.gz"))
    args <- c("-i", input, "-o", output_dir, "--roi_subset", rois,
              "--device", device)
    if (isTRUE(fast)) args <- c(args, "--fast")
    return(run_totalseg(input, output_dir, expected, args, overwrite, verbose))
  }
  if (task == "appendicular_bones" && !totalseg_licence_set()) {
    cli::cli_warn(c(
      "The TotalSegmentator task {.val appendicular_bones} needs a licence.",
      "i" = "Request one from the TotalSegmentator authors and set it with {.code totalseg_set_license -l <number>}."
    ), class = "fracimagR_warning_licence")
  }
  output <- output %||% paste0(nii_stem(input), "_totalseg_", task, ".nii.gz")
  dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
  args <- c("-i", input, "-o", output, "-ta", task, "--ml", "--device", device)
  request <- tool_request("TotalSegmentator", args, input, NULL)
  if (reuse_output(output, overwrite, verbose, request)) {
    return(output)
  }
  transaction <- begin_tool_outputs(output, request)
  on.exit(finish_tool_outputs(transaction), add = TRUE)
  res <- run_tool("TotalSegmentator", args, verbose = verbose)
  tool_result(res, output, "TotalSegmentator", request, transaction)
}

#' TotalSegmentator Bone Structure Names
#'
#' The structure names of TotalSegmentator's `total` task that
#' [totalseg_bones()] requests for each bone group.
#'
#' @param bones Character. Bone groups: any of `"spine"`, `"pelvis"`,
#'   `"femur"`, `"upper_limb"`, `"skull"`.
#' @return Character vector of structure names (file stems).
#' @export
#' @examples
#' totalseg_bone_rois(c("pelvis", "femur"))
totalseg_bone_rois <- function(bones = c("spine", "pelvis", "femur",
                                         "upper_limb", "skull")) {
  bones <- rlang::arg_match(bones, multiple = TRUE)
  groups <- list(
    spine = c(paste0("vertebrae_C", 1:7), paste0("vertebrae_T", 1:12),
              paste0("vertebrae_L", 1:5), "vertebrae_S1"),
    pelvis = c("sacrum", "hip_left", "hip_right"),
    femur = c("femur_left", "femur_right"),
    upper_limb = c("humerus_left", "humerus_right", "scapula_left",
                   "scapula_right", "clavicula_left", "clavicula_right"),
    skull = "skull"
  )
  unique(unlist(groups[bones], use.names = FALSE))
}

#' Run a Trained nnU-Net Model
#'
#' Thin wrapper around `nnUNetv2_predict` (Isensee et al. 2021), run as a
#' separate program, for example with a fracture-fragment model trained on
#' PENGWIN or a vertebra model trained on VerSe. fracimagR does not ship
#' model weights: train or download a model yourself and point the
#' `nnUNet_results` environment variable to its folder. The input CT is
#' copied into a temporary folder with nnU-Net's file naming
#' (`<case>_0000.nii.gz`); the prediction is written to
#' `<output_dir>/<case>.nii.gz`. Check the licence of the model weights and
#' of the data they were trained on before using them.
#'
#' @param input Character. Path to the CT (`.nii` or `.nii.gz`).
#' @param dataset Character or integer. nnU-Net dataset name or number
#'   (`-d`).
#' @param output_dir Character. Output folder. Default:
#'   `<input>_nnunet_<dataset>` next to the input.
#' @param configuration Character. nnU-Net configuration (`-c`). Default
#'   `"3d_fullres"`.
#' @param folds Optional integer vector of folds (`-f`).
#' @param trainer,plans Optional trainer (`-tr`) and plans (`-p`) names.
#' @param device Character. `"cpu"`, `"cuda"` or `"mps"`.
#' @inheritParams totalseg_bones
#' @return Path of the predicted label map, or `NA` with a warning if the
#'   tool fails.
#' @references Isensee F, Jaeger PF, Kohl SAA, Petersen J, Maier-Hein KH
#'   (2021). nnU-Net: a self-configuring method for deep learning-based
#'   biomedical image segmentation. *Nature Methods* 18(2):203-211.
#'   \doi{10.1038/s41592-020-01008-z}
#' @seealso [instance_agreement()], [check_tools()]
#' @export
#' @examples
#' \dontrun{
#' Sys.setenv(nnUNet_results = "~/nnunet/results")
#' seg <- nnunet_predict("pelvis_ct.nii.gz", dataset = "Dataset101_Pelvis")
#' instance_agreement("reference.nii.gz", seg)
#' }
nnunet_predict <- function(input, dataset, output_dir = NULL,
                           configuration = "3d_fullres", folds = NULL,
                           trainer = NULL, plans = NULL, device = "cpu",
                           overwrite = FALSE, verbose = TRUE) {
  check_nifti_input(input)
  if (missing(dataset) || length(dataset) != 1L || is.na(dataset)) {
    cli::cli_abort("{.arg dataset} must be one nnU-Net dataset name or number.",
                   class = "fracimagR_error_input")
  }
  check_string(configuration)
  case <- basename(nii_stem(input))
  output_dir <- output_dir %||% paste0(nii_stem(input), "_nnunet_", dataset)
  output <- file.path(output_dir, paste0(case, ".nii.gz"))
  in_dir <- tempfile("fracimagR_nnunet_in_")
  dir.create(in_dir)
  on.exit(unlink(in_dir, recursive = TRUE), add = TRUE)
  ext <- if (grepl("\\.gz$", input)) ".nii.gz" else ".nii"
  file.copy(input, file.path(in_dir, paste0(case, "_0000", ext)))
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  args <- c("-i", in_dir, "-o", output_dir, "-d", as.character(dataset),
            "-c", configuration, "-device", device)
  if (!is.null(folds)) args <- c(args, "-f", as.character(folds))
  if (!is.null(trainer)) args <- c(args, "-tr", trainer)
  if (!is.null(plans)) args <- c(args, "-p", plans)
  # the temporary input folder changes between runs; the receipt records
  # the arguments without it
  request <- tool_request("nnUNetv2_predict", args[-2], input, NULL)
  if (reuse_output(output, overwrite, verbose, request)) {
    return(output)
  }
  transaction <- begin_tool_outputs(output, request)
  on.exit(finish_tool_outputs(transaction), add = TRUE)
  res <- run_tool("nnUNetv2_predict", args, verbose = verbose)
  tool_result(res, output, "nnUNetv2_predict", request, transaction)
}

#' Detect Fractures on Radiographs with a YOLO Model
#'
#' Thin wrapper around the `yolo` command of Ultralytics, run as a separate
#' program on one radiograph or a folder of radiographs, for example with a
#' detection model trained on GRAZPEDWRI-DX or FracAtlas. fracimagR does not
#' ship model weights. **Ultralytics is licensed under the AGPL-3.0**: it is
#' never loaded into R, only called as a separate program, and using it
#' (and models trained with it) is subject to its licence; check it before
#' any commercial or networked use.
#'
#' Detections are read from the label files that `yolo predict` writes with
#' `save_txt=True save_conf=True` (one line per box: class, centre x,
#' centre y, width, height, all normalised to 0-1, and confidence).
#'
#' @param source Character. Image file or folder.
#' @param model Character. Path to the model weights (`.pt`).
#' @param output_dir Character. Folder for the run. Default: a temporary
#'   folder.
#' @param conf Numeric. Confidence threshold. Default 0.25.
#' @param imgsz Integer. Inference image size. Default 640.
#' @param device Character. `"cpu"` or a GPU number.
#' @param verbose Logical. Print the command. Default `TRUE`.
#' @return Tibble with one row per box: `image` (file stem), `class`,
#'   `x_center`, `y_center`, `width`, `height` (normalised) and
#'   `confidence`; `NULL` with a warning if the tool fails.
#' @seealso [detection_metrics()], [read_annotations()], [check_tools()]
#' @export
#' @examples
#' \dontrun{
#' boxes <- yolo_detect("wrist_pa.png", model = "fracture_yolo.pt")
#' }
yolo_detect <- function(source, model, output_dir = NULL, conf = 0.25,
                        imgsz = 640L, device = "cpu", verbose = TRUE) {
  check_string(source)
  check_string(model)
  if (!file.exists(source)) {
    cli::cli_abort("{.arg source} does not exist: {.path {source}}.",
                   class = "fracimagR_error_input")
  }
  if (!is.numeric(conf) || length(conf) != 1L || conf < 0 || conf > 1) {
    cli::cli_abort("{.arg conf} must be a number in [0, 1].",
                   class = "fracimagR_error_input")
  }
  output_dir <- output_dir %||% tempfile("fracimagR_yolo_")
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  args <- c("predict", paste0("model=", model), paste0("source=", source),
            paste0("conf=", conf), paste0("imgsz=", as.integer(imgsz)),
            paste0("device=", device), "save_txt=True", "save_conf=True",
            paste0("project=", output_dir), "name=predict", "exist_ok=True")
  res <- run_tool("yolo", args, verbose = verbose)
  if (!identical(res$exit_code, 0L)) {
    return(NULL)
  }
  read_yolo_labels(file.path(output_dir, "predict", "labels"))
}

# Read YOLO label files (class cx cy w h [conf]) from a folder.
read_yolo_labels <- function(dir) {
  files <- list.files(dir, pattern = "\\.txt$", full.names = TRUE)
  empty <- tibble::tibble(image = character(), class = integer(),
                          x_center = numeric(), y_center = numeric(),
                          width = numeric(), height = numeric(),
                          confidence = numeric())
  if (!length(files)) {
    return(empty)
  }
  rows <- lapply(files, function(f) {
    l <- readLines(f, warn = FALSE)
    l <- l[nzchar(trimws(l))]
    if (!length(l)) return(NULL)
    v <- lapply(strsplit(trimws(l), "\\s+"), as.numeric)
    m <- do.call(rbind, lapply(v, function(x) c(x, rep(NA_real_, 6 - length(x)))[1:6]))
    tibble::tibble(image = sub("\\.txt$", "", basename(f)),
                   class = as.integer(m[, 1]), x_center = m[, 2],
                   y_center = m[, 3], width = m[, 4], height = m[, 5],
                   confidence = m[, 6])
  })
  dplyr::bind_rows(empty, rows)
}

# Internal ----------------------------------------------------------------

run_totalseg <- function(input, output_dir, expected, args, overwrite,
                         verbose) {
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  request <- tool_request("TotalSegmentator", args, input, NULL)
  if (reuse_output(expected, overwrite, verbose, request)) {
    return(structure(output_dir, files = expected))
  }
  transaction <- begin_tool_outputs(expected, request)
  on.exit(finish_tool_outputs(transaction), add = TRUE)
  res <- run_tool("TotalSegmentator", args, verbose = verbose)
  out <- tool_result(res, expected, "TotalSegmentator", request, transaction)
  if (all(is.na(out))) {
    return(NA_character_)
  }
  structure(output_dir, files = expected)
}
