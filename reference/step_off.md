# Articular Step-Off Between Two Fragments

The offset of fragment `b` relative to fragment `a` along the joint
normal `up`, near their common border: a plane is fitted by least
squares to the articular surface of `a` within `band_mm` of `b` (in the
surface projection), and the step-off is the median signed distance of
the surface of `b` within `band_mm` of `a` from that plane. Negative
values mean `b` lies below `a` (a depression). Step-off and gap on CT
are the standard measures of articular reduction (Verbeek et al. 2017;
3D measures in Meesters et al. 2019).

## Usage

``` r
step_off(mask, a, b, up = c(0, 0, 1), band_mm = 5, pixdim = NULL)
```

## Arguments

- mask:

  Label map of fragments: `frx_image`, NIfTI path or array.

- a, b:

  Labels of the two fragments.

- up:

  Numeric vector of length 3: the direction from the bone towards the
  joint (world RAS), for `surface = "articular"`. Default superior,
  `c(0, 0, 1)` (tibial plateau, distal radius on an upright view use
  another direction).

- band_mm:

  Width of the border zone in mm. Default 5.

- pixdim:

  Voxel size in mm for a plain array.

## Value

One-row tibble: `a`, `b`, `step_mm` (signed), `step_abs_mm`, `n_a`,
`n_b` (cells used) and `plane_rms_mm`.

## References

Meesters AML, Kraeima J, Banierink H, et al. (2019). Introduction of a
three-dimensional computed tomography measurement method for acetabular
fractures. *PLoS One* 14(6):e0218612.
[doi:10.1371/journal.pone.0218612](https://doi.org/10.1371/journal.pone.0218612)

Verbeek DO, van der List JP, Villa JC, Wellman DS, Helfet DL (2017).
Postoperative CT is superior for acetabular fracture reduction
assessment and reliably predicts hip survivorship. *Journal of Bone and
Joint Surgery (American)* 99(20):1745-1752.
[doi:10.2106/JBJS.16.01446](https://doi.org/10.2106/JBJS.16.01446)

## Examples

``` r
step_off(frx_example("articular", "mask"), a = 1, b = 3)
#> # A tibble: 1 × 7
#>       a     b step_mm step_abs_mm   n_a   n_b plane_rms_mm
#>   <int> <int>   <dbl>       <dbl> <int> <int>        <dbl>
#> 1     1     3   -3.00        3.00   360   200     1.10e-14
```
