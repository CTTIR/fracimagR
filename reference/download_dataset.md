# Download an Open Dataset

Downloads a dataset of
[`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md)
that can be fetched without registration, into a cache folder. For
datasets that need registration, an agreement or an application, it
prints how to get access and returns `NA`: `fracimagR` never downloads
data on the user's behalf that requires accepting terms.

## Usage

``` r
download_dataset(id, dest = frx_cache_dir(), overwrite = FALSE)
```

## Arguments

- id:

  Character. Dataset `id` from
  [`frx_datasets()`](https://cttir.github.io/fracimagR/reference/frx_datasets.md).

- dest:

  Character. Folder to download into. Default
  [`frx_cache_dir()`](https://cttir.github.io/fracimagR/reference/frx_cache_dir.md).

- overwrite:

  Logical. Download again if the file exists. Default `FALSE`.

## Value

The path of the downloaded file, or `NA` (invisibly) when the dataset
cannot be downloaded directly.

## Details

Imaging Data Commons collections are many DICOM series;
`download_dataset()` prints the command to fetch a selection with the
`idc-index` Python package instead of downloading them itself.

Downloads can be large (see `download_size_mb`); for patient data, store
them where your institution's data protection rules allow.

## Examples

``` r
# Datasets with an application process only print how to get access:
download_dataset("rsna-csfd")
#> ℹ RSNA 2022 Cervical Spine Fracture Detection cannot be downloaded directly.
#>   Access: account and acceptance of competition rules (Kaggle) or RSNA MIRA.
#>   Licence: RSNA MIRA Dataset Research Use Agreement (non-commercial).
#>   See
#>   <https://www.kaggle.com/competitions/rsna-2022-cervical-spine-fracture-detection>.

if (FALSE) { # \dontrun{
# 33 MB: PENGWIN 2024 pelvic fragment labels (CC BY 4.0)
download_dataset("pengwin2024-ct")
} # }
```
