# Run a Trained nnU-Net Model

Thin wrapper around `nnUNetv2_predict` (Isensee et al. 2021), run as a
separate program, for example with a fracture-fragment model trained on
PENGWIN or a vertebra model trained on VerSe. fracimagR does not ship
model weights: train or download a model yourself and point the
`nnUNet_results` environment variable to its folder. The input CT is
copied into a temporary folder with nnU-Net's file naming
(`<case>_0000.nii.gz`); the prediction is written to
`<output_dir>/<case>.nii.gz`. Check the licence of the model weights and
of the data they were trained on before using them.

## Usage

``` r
nnunet_predict(
  input,
  dataset,
  output_dir = NULL,
  configuration = "3d_fullres",
  folds = NULL,
  trainer = NULL,
  plans = NULL,
  device = "cpu",
  overwrite = FALSE,
  verbose = TRUE
)
```

## Arguments

- input:

  Character. Path to the CT (`.nii` or `.nii.gz`).

- dataset:

  Character or integer. nnU-Net dataset name or number (`-d`).

- output_dir:

  Character. Output folder. Default: `<input>_nnunet_<dataset>` next to
  the input.

- configuration:

  Character. nnU-Net configuration (`-c`). Default `"3d_fullres"`.

- folds:

  Optional integer vector of folds (`-f`).

- trainer, plans:

  Optional trainer (`-tr`) and plans (`-p`) names.

- device:

  Character. `"cpu"`, `"cuda"` or `"mps"`.

- overwrite:

  Logical. Run again even if the output exists. Default `FALSE`.

- verbose:

  Logical. Print the command and the tool's output. Default `TRUE`.

## Value

Path of the predicted label map, or `NA` with a warning if the tool
fails.

## References

Isensee F, Jaeger PF, Kohl SAA, Petersen J, Maier-Hein KH (2021).
nnU-Net: a self-configuring method for deep learning-based biomedical
image segmentation. *Nature Methods* 18(2):203-211.
[doi:10.1038/s41592-020-01008-z](https://doi.org/10.1038/s41592-020-01008-z)

## See also

[`instance_agreement()`](https://cttir.github.io/fracimagR/reference/instance_agreement.md),
[`check_tools()`](https://cttir.github.io/fracimagR/reference/check_tools.md)

## Examples

``` r
if (FALSE) { # \dontrun{
Sys.setenv(nnUNet_results = "~/nnunet/results")
seg <- nnunet_predict("pelvis_ct.nii.gz", dataset = "Dataset101_Pelvis")
instance_agreement("reference.nii.gz", seg)
} # }
```
