## Submission

This is a new submission of `fracimagR` (version 0.1.0). Draft: not yet
submitted.

## Test environments

* Local: Linux (x86_64-pc-linux-gnu), 14 December 2026: `R CMD check --as-cran`.

## R CMD check results

0 errors | 0 warnings | 0 notes (locally, with
`_R_CHECK_CRAN_INCOMING_REMOTE_=false`; CRAN will add the "New submission"
NOTE).

## Notes for CRAN

* The tool checks refer to external software that is declared in
  SystemRequirements and is optional: 'TotalSegmentator', 'nnU-Net',
  'Ultralytics YOLO', 'dcm2niix' and Python 3 with 'pydicom'. None of these
  is called during examples, tests or vignettes on CRAN; tests replace the
  tool runner or are skipped when a tool is missing.
* All other functions have runnable examples on small synthetic phantoms
  (`inst/extdata/phantom/`, built from geometric shapes by
  `data-raw/make_fracture_phantom.R` and
  `data-raw/make_radiograph_landmarks.R`, no third-party data) or inline
  data, and write only to `tempdir()`.
* `download_dataset()` downloads only when called by the user; its
  download example is in `\dontrun{}`, and tests mock the download.
