# Parse, Validate and Describe AO/OTA Fracture Codes

Splits fracture codes of the AO/OTA Fracture and Dislocation
Classification Compendium 2018 (Meinberg et al. 2018) into their parts
and checks them against the grammar of the code.

## Usage

``` r
ao_parse(x, split = TRUE)

ao_validate(x)

ao_describe(x)
```

## Arguments

- x:

  Character vector of codes. `NA` and empty strings give a row with
  `valid = NA`.

- split:

  Logical. Split fields holding several codes. Default `TRUE`.

## Value

`ao_parse()`: a tibble with one row per code: `id`, `input`, `code`
(normalised), `format`, `valid`, `bone`, `bone_name`, `segment`,
`segment_name`, `type`, `type_meaning`, `group`, `subgroup`, `location`
(diaphyseal location letter), `child_region`, `child_pattern`,
`severity`, `qualifiers`, `modifiers` (both as comma-separated text) and
`message` (why a code is invalid, or what is not tabulated).
`ao_validate()`: logical, one per element of `x`, `TRUE` when every code
in it is valid. `ao_describe()`: character, one per element of `x`.

## Details

Three forms are recognised (column `format`):

- `"2018"`: bone and segment, optional bone letter for the forearm (`2R`
  radius, `2U` ulna), type letter, group, optional diaphyseal location
  letter, optional subgroup after a dot, qualifiers as lower-case
  letters in parentheses and universal modifiers in square brackets,
  e.g. `2R3A2.1`, `42A1b`, `31B2.1(a)[2]`.

- `"legacy"`: the earlier form with a hyphen between location and type,
  e.g. `23-A2.1` (distal radius and ulna together), as used before 2018
  and in many registries.

- `"pediatric"`: codes in the form of the AO Pediatric Comprehensive
  Classification of Long Bone Fractures (Slongo et al. 2006, 2007), e.g.
  `23r-M/2.1`, `22u-D/4.1`, `23-E/2.1`: bone, segment, optional
  lower-case bone letter, the child region (`E` epiphysis, `M`
  metaphysis, `D` diaphysis), the child pattern number after the slash
  and a severity digit after the dot. Only the grammar and the region
  letters are decoded; the meanings of the pattern numbers are not
  tabulated because the original publications could not be checked. Data
  sets of children (e.g. GRAZPEDWRI-DX) describe such codes as "AO/OTA
  2018"; treat the format column, not the label of the data set, as
  authoritative.

The code tables shipped in `inst/extdata/ao/` are written for this
package and hold only names of bones and segments and the generic
meanings of the types A, B and C: for end segments (extra-articular,
partial articular, complete articular), for diaphyses (simple, wedge,
multifragmentary) and for the pelvic ring 61 (posterior arch intact,
incompletely or completely disrupted). Segments whose types have
segment-specific definitions (proximal humerus 11, proximal femur 31,
malleolar segment 44, acetabulum 62) and the special bone codes (14
scapula, 15 clavicle, 34 patella, 7x hand, 8x foot including 81 talus
and 82 calcaneus, 5 spine, 9 craniomaxillofacial) are parsed but their
types are not described; consult the compendium. Hand and foot codes may
carry dotted ray and segment numbers before the type (e.g. `77.1.1A`).
The universal modifiers 1 (non-displaced), 2 (displaced) and 3
(impacted) are described; other modifier numbers are kept but not
described. No text or figure of the compendium is reproduced.

Groups and subgroups must be 1 to 3. Lower-case and upper-case input is
accepted (`2r3a2.1` reads as `2R3A2.1`; pediatric bone letters stay
lower-case). A field that holds several codes (separated by `;`, `|`,
`+`, `&`, commas outside brackets or white space) gives one row per
code; column `id` points back to the element of `x`.

## References

Meinberg EG, Agel J, Roberts CS, Karam MD, Kellam JF (2018). Fracture
and Dislocation Classification Compendium-2018. *Journal of Orthopaedic
Trauma* 32(Suppl 1):S1-S170.
[doi:10.1097/BOT.0000000000001063](https://doi.org/10.1097/BOT.0000000000001063)

Slongo T, Audige L, et al. (2006, 2007). The AO Pediatric Comprehensive
Classification of Long Bone Fractures (cited for the grammar of the
pediatric codes; the originals could not be checked for this package).

## Examples

``` r
ao_parse(c("2R3A2.1", "31B2.1(a)[2]", "42A1b", "23-A2.1", "23r-M/2.1"))
#> # A tibble: 5 × 20
#>      id input      code  format valid bone  bone_name segment segment_name type 
#>   <int> <chr>      <chr> <chr>  <lgl> <chr> <chr>       <int> <chr>        <chr>
#> 1     1 2R3A2.1    2R3A… 2018   TRUE  2R    radius          3 distal radi… A    
#> 2     2 31B2.1(a)… 31B2… 2018   TRUE  3     femur           1 proximal fe… B    
#> 3     3 42A1b      42A1b 2018   TRUE  4     tibia           2 diaphyseal … A    
#> 4     4 23-A2.1    23-A… legacy TRUE  2     radius a…       3 distal radi… A    
#> 5     5 23r-M/2.1  23r-… pedia… TRUE  2r    radius          3 distal radi… NA   
#> # ℹ 10 more variables: type_meaning <chr>, group <int>, subgroup <int>,
#> #   location <chr>, child_region <chr>, child_pattern <int>, severity <int>,
#> #   qualifiers <chr>, modifiers <chr>, message <chr>
ao_validate(c("2R3A2.1", "2R3D2.1", NA))
#> [1]  TRUE FALSE    NA
ao_describe(c("2R3C1.2", "61B1", "23r-E/2.1"))
#> [1] "distal radius, type C (complete articular), group 1, subgroup 2"           
#> [2] "pelvic ring, type B (incomplete disruption of the posterior arch), group 1"
#> [3] "distal radius, child fracture of the epiphysis, pattern 2, severity 1"     
# several codes in one field
ao_parse("23r-M/2.1; 23u-M/2.1")[, c("id", "code", "bone_name")]
#> # A tibble: 2 × 3
#>      id code      bone_name
#>   <int> <chr>     <chr>    
#> 1     1 23r-M/2.1 radius   
#> 2     1 23u-M/2.1 ulna     
```
