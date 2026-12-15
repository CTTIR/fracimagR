#' Optional Python Packages
#'
#' fracimagR runs completely in R. Some steps can optionally use Python
#' software instead, which is never required and is only called as a
#' separate process (no embedded Python). This table lists the Python
#' packages fracimagR connects to, and further packages that are relevant for
#' fracture image analysis in Python, with what they are for. Licences
#' differ: Ultralytics is AGPL-3.0 and some TotalSegmentator tasks
#' (`appendicular_bones`) need a licence; fracimagR only calls them as
#' separate programs.
#'
#' Python is found through the `PYTHON_BIN` environment variable (default
#' `python3`), e.g. a virtual environment:
#' `Sys.setenv(PYTHON_BIN = "~/venvs/imaging/bin/python")`. Command-line
#' tools installed with pip (`TotalSegmentator`, `nnUNetv2_predict`, `yolo`)
#' are found on the `PATH`.
#'
#' @param check Logical. Test which packages can be imported (starts
#'   Python once per package). Default `FALSE`.
#' @param python Character. Python executable.
#' @return Tibble with `package` (pip name), `module` (import name),
#'   `purpose`, `fracimagR` (the fracimagR functions that use it, or
#'   `"reference only"`), `r_alternative` (what does the job in R), `url`
#'   and, with `check = TRUE`, `installed`.
#' @seealso [frx_tools()]
#' @export
#' @examples
#' frx_python()[, c("package", "fracimagR", "r_alternative")]
frx_python <- function(check = FALSE,
                       python = Sys.getenv("PYTHON_BIN", "python3")) {
  out <- tibble::tribble(
    ~package, ~module, ~purpose, ~fracimagR, ~r_alternative, ~url,
    "pydicom", "pydicom", "DICOM metadata and anonymisation",
    "extract_dicom_metadata(engine = \"pydicom\"), anonymize_dicom(engine = \"pydicom\")",
    "read_dicom_header(); extract_dicom_metadata(), anonymize_dicom() (default engine)",
    "https://pydicom.github.io",
    "TotalSegmentator", "totalsegmentator",
    "CT segmentation: vertebrae, pelvis, femur, upper limb (total task); appendicular_bones needs a licence",
    "totalseg_bones(), check_totalseg()",
    "bone_mask_hu(), label_fragments()",
    "https://github.com/wasserth/TotalSegmentator",
    "nnunetv2", "nnunetv2", "Training and running own segmentation models (fragments, vertebrae)",
    "nnunet_predict(), check_nnunet()", "label_fragments() (classical, no training)",
    "https://github.com/MIC-DKFZ/nnUNet",
    "ultralytics", "ultralytics", "YOLO detection of fractures on radiographs (AGPL-3.0)",
    "yolo_detect(), check_yolo()", "detection_metrics() for evaluating boxes from any detector",
    "https://github.com/ultralytics/ultralytics",
    "nibabel", "nibabel", "NIfTI and other medical image formats",
    "reference only", "read_image(), write_image() (RNifti)", "https://nipy.org/nibabel/",
    "SimpleITK", "SimpleITK", "Image processing and registration (ITK)",
    "reference only", "read_mha(), register_rigid_icp(), morphology in R", "https://simpleitk.org",
    "dicom2nifti", "dicom2nifti", "DICOM to NIfTI conversion",
    "reference only", "convert_dcm2niix()", "https://github.com/icometrix/dicom2nifti",
    "monai", "monai", "Deep learning for medical imaging (PyTorch)",
    "reference only", "none", "https://monai.io"
  )
  if (isTRUE(check)) {
    out$installed <- vapply(out$module, function(m) python_has_module(python, m),
                            logical(1))
  }
  out
}
