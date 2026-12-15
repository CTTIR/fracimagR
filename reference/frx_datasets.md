# Fracture Imaging Datasets for Research and Teaching

A catalogue of CT and radiograph datasets that are useful for
developing, validating and teaching fracture image analysis: vertebra
masks with Genant grades, pelvic fracture fragments, tibial plateau
fractures, fracture boxes on radiographs with AO/OTA codes, and DICOM
sources. It records for each dataset the modality, size, labels,
clinical variables, how to get access and the licence (summary of
December 2026). No open dataset with traumatic thoracolumbar fractures
graded by AO Spine morphology, with calcaneus, ankle or distal radius CT
fractures, or with longitudinal healing images was found; the synthetic
phantoms of the package
([`frx_example()`](https://cttir.github.io/fracimagR/reference/frx_example.md))
fill these gaps for teaching.

## Usage

``` r
frx_datasets(modality = NULL, open_only = FALSE)
```

## Arguments

- modality:

  Character or `NULL`. Keep datasets whose `modality` contains this text
  (case-insensitive), e.g. `"CT"` or `"spine"`.

- open_only:

  Logical. Keep only datasets that can be downloaded without
  registration. Default `FALSE`.

## Value

Tibble with columns `id`, `name`, `modality`, `n`, `labels`, `clinical`,
`access`, `licence`, `use_academic`, `redistributable`, `url`, `doi`,
`download_url`, `download_size_mb`, `notes` and `download_file` (file
name for downloads whose URL has none).

## Details

Two columns help to decide what a dataset can be used for:
`use_academic` (research and teaching at an academic institution is
allowed, possibly after registration or an agreement) and
`redistributable` (the licence allows sharing copies, e.g. in course
material; `TRUE` only for CC0 and CC BY). Always read the licence on the
dataset's page: the catalogue summarises it as of December 2026.

## See also

[`download_dataset()`](https://cttir.github.io/fracimagR/reference/download_dataset.md)

## Examples

``` r
frx_datasets()
#> # A tibble: 23 × 16
#>    id           name  modality n     labels clinical access licence use_academic
#>    <chr>        <chr> <chr>    <chr> <chr>  <chr>    <chr>  <chr>   <lgl>       
#>  1 verse19      VerS… CT (spi… 160 … verte… none     open   CC BY-… TRUE        
#>  2 verse20      VerS… CT (spi… 300 … verte… none     open   CC BY-… TRUE        
#>  3 rsna-csfd    RSNA… CT (cer… 2019… patie… none     accou… RSNA M… TRUE        
#>  4 pengwin2024… PENG… CT (pel… 100 … fragm… none     open   CC BY … TRUE        
#>  5 pengwin2024… PENG… X-ray (… 5000… 2D fr… none     open   CC BY … TRUE        
#>  6 pengwin2026… PENG… CT (pel… 340 … fragm… none     open   CC BY-… TRUE        
#>  7 pengwin2026… PENG… meshes,… 170 … groun… none     open   CC BY-… TRUE        
#>  8 ctpelvic1k-… CTPe… CT (pel… part… 4 cla… none     open   CC BY … TRUE        
#>  9 ctspine1k    CTSp… CT (spi… 1005… verte… none     open … source… TRUE        
#> 10 platif       PlaT… X-ray (… 186 … Schat… metadat… open   CC BY … TRUE        
#> # ℹ 13 more rows
#> # ℹ 7 more variables: redistributable <lgl>, url <chr>, doi <chr>,
#> #   download_url <chr>, download_size_mb <dbl>, notes <chr>,
#> #   download_file <chr>
frx_datasets(modality = "X-ray")[, c("id", "n", "licence")]
#> # A tibble: 10 × 3
#>    id                        n                                           licence
#>    <chr>                     <chr>                                       <chr>  
#>  1 pengwin2024-xray          50000 images from 100 CTs                   CC BY …
#>  2 platif                    186 patients                                CC BY …
#>  3 fracatlas                 4083 images, 717 with fractures             CC BY …
#>  4 grazpedwri-dx             20327 images / 10643 studies / 6091 childr… CC BY …
#>  5 mura                      40561 images / 14863 studies                Stanfo…
#>  6 bone-fracture-multiregion 10580 images                                PDDL (…
#>  7 vindr-spinexr             10466 images / 5000 studies                 Physio…
#>  8 kauh-hipfx                not verified                                CC BY-…
#>  9 mendeley-fracture-sets    small (131-1539 images)                     CC BY …
#> 10 husja-femoral             not verified                                resear…
frx_datasets(open_only = TRUE)$id
#>  [1] "verse19"                "verse20"                "pengwin2024-ct"        
#>  [4] "pengwin2024-xray"       "pengwin2026-ct"         "pengwin2026-reduction" 
#>  [7] "ctpelvic1k-ds6"         "ctspine1k"              "platif"                
#> [10] "spine-mets-ct-seg"      "totalseg-v2"            "pelvic-reference"      
#> [13] "ctspinopelvic1k"        "ribfrac"                "fracatlas"             
#> [16] "grazpedwri-dx"          "mendeley-fracture-sets"
```
