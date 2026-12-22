# Rigid Registration by the Iterative Closest Point Method

Aligns a moving point set to a fixed one with a rotation and a
translation (Besl and McKay 1992): each iteration pairs every moving
point with its nearest fixed point, discards the worst pairs (trimmed
ICP, keeping the fraction `trim`), and solves the best rigid transform
of the pairs in closed form (Kabsch 1976, with the reflection
correction). The moving set starts centred on the fixed set unless
`init = "none"`. ICP finds a local optimum: start close (same side after
mirroring, rough pre-alignment) and check the residual.

## Usage

``` r
register_rigid_icp(
  moving,
  fixed,
  max_iter = 100L,
  tol = 1e-04,
  trim = 0.9,
  init = c("centroid", "none")
)
```

## Arguments

- moving, fixed:

  Numeric matrices with 3 columns (world mm), e.g. from
  [`fragment_points()`](https://cttir.github.io/fracimagR/reference/fragment_points.md)
  and
  [`mirror_contralateral()`](https://cttir.github.io/fracimagR/reference/mirror_contralateral.md).

- max_iter:

  Maximum number of iterations. Default 100.

- tol:

  Stop when the mean residual changes by less than this (mm). Default
  1e-4.

- trim:

  Fraction of pairs kept in each iteration. Default 0.9.

- init:

  `"centroid"` (default) or `"none"`.

## Value

A list of class `frx_rigid`: `rotation` (3 x 3), `translation` (mm),
`matrix` (4 x 4, applied to column vectors, moving to fixed), `rmse_mm`
(root mean square distance of the kept pairs), `iterations` and
`converged`.

## References

Besl PJ, McKay ND (1992). A method for registration of 3-D shapes. *IEEE
Transactions on Pattern Analysis and Machine Intelligence*
14(2):239-256.
[doi:10.1109/34.121791](https://doi.org/10.1109/34.121791)

Kabsch W (1976). A solution for the best rotation to relate two sets of
vectors. *Acta Crystallographica A* 32(5):922-923.
[doi:10.1107/S0567739476001873](https://doi.org/10.1107/S0567739476001873)

## Examples

``` r
set.seed(1)
fixed <- matrix(rnorm(300), ncol = 3) %*% diag(c(30, 15, 5))
a <- 10 * pi / 180
rot <- matrix(c(cos(a), sin(a), 0, -sin(a), cos(a), 0, 0, 0, 1), 3)
moving <- t(rot %*% t(fixed)) + matrix(c(4, -2, 1), 100, 3, byrow = TRUE)
fit <- register_rigid_icp(moving, fixed, trim = 1)
fit$rmse_mm
#> [1] 2.435532e-14
```
