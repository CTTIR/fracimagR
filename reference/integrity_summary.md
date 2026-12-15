# Print Data Integrity Summary

Reports dimensions, missing values per column, and duplicate count for a
data frame. Returns the data frame invisibly for piping.

## Usage

``` r
integrity_summary(df, id_cols = NULL)
```

## Arguments

- df:

  Data frame to summarise.

- id_cols:

  Character vector. Columns to check for duplicates. Default `NULL`
  (skip duplicate check).

## Value

Invisibly returns `df`.

## Examples

``` r
fx <- frx_example_truth("spine")
integrity_summary(fx, id_cols = c("phantom", "level"))
#> 
#> ── Data Integrity Summary ──
#> 
#> Dimensions: 12 rows x 9 columns
#> ✔ No missing values.
#> ✔ No duplicates on phantom x level.
```
