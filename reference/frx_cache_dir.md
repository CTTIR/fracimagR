# Cache Folder of fracimagR

The folder where
[`download_dataset()`](https://cttir.github.io/fracimagR/reference/download_dataset.md)
puts downloads by default: `tools::R_user_dir("fracimagR", "cache")`.

## Usage

``` r
frx_cache_dir()
```

## Value

Character. Path of the folder (it may not exist yet).

## Examples

``` r
frx_cache_dir()
#> [1] "/home/runner/.cache/R/fracimagR"
```
