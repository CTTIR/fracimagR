# Tile Classification of Pelvic Ring Injuries

Codes the Tile classification (Pennal et al. 1980; Tile 1988) by
stability: A stable, B rotationally unstable but vertically stable, C
rotationally and vertically unstable. Vertical instability implies
rotational instability, so it gives type C. The optional `pattern` adds
the group:

## Usage

``` r
tile_class(rotational, vertical, pattern = NA_character_)
```

## Arguments

- rotational:

  Character. `"stable"` or `"unstable"`.

- vertical:

  Character. `"stable"` or `"unstable"`.

- pattern:

  Character or `NA`. The group pattern (see Details); must belong to the
  type implied by the stability.

## Value

Character: `"A"`, `"B"`, `"C"` or with the group, e.g. `"B1"`.

## Details

- A: `"avulsion"` (A1), `"iliac_wing"` (A2, stable iliac wing or
  minimally displaced ring fracture), `"sacrococcygeal"` (A3, transverse
  sacrococcygeal fracture);

- B: `"open_book"` (B1), `"lc_ipsilateral"` (B2), `"lc_contralateral"`
  (B3, contralateral or bilateral);

- C: `"unilateral"` (C1), `"bilateral"` (C2, one side B and one side C),
  `"acetabular"` (C3, with an acetabular fracture).

AO/OTA 61 (see
[`ao_parse()`](https://cttir.github.io/fracimagR/reference/ao_parse.md))
is the modern derivative. Group definitions as summarised in the package
design notes; the originals could not be rechecked.

## References

Pennal GF, Tile M, Waddell JP, Garside H (1980). Pelvic disruption:
assessment and classification. *Clinical Orthopaedics and Related
Research* (151):12-21.

Tile M (1988). Pelvic ring fractures: should they be fixed? *Journal of
Bone and Joint Surgery, British Volume* 70(1):1-12.
[doi:10.1302/0301-620X.70B1.3276697](https://doi.org/10.1302/0301-620X.70B1.3276697)

## Examples

``` r
tile_class(c("stable", "unstable", "unstable"),
           c("stable", "stable", "unstable"),
           pattern = c(NA, "open_book", "unilateral"))
#> [1] "A"  "B1" "C1"
```
