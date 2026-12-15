# Surface Meshes of Bones and Fracture Fragments

Turns a label map into triangle meshes in RAS world millimetres, one
surface per selected label, for 3D figures
([`plot_mesh_3d()`](https://cttir.github.io/fracimagR/reference/plot_mesh_3d.md),
[`view_3d()`](https://cttir.github.io/fracimagR/reference/view_3d.md))
and the offline viewer
[`view_ct()`](https://cttir.github.io/fracimagR/reference/view_ct.md).

## Usage

``` r
bone_mesh(
  mask,
  labels = frx_labels(),
  select = NULL,
  method = c("voxel", "smooth"),
  smooth = 10L,
  step = 1L,
  pixdim = NULL,
  max_triangles = 500000L
)
```

## Arguments

- mask:

  Label map as a `frx_image`, NIfTI path, or array.

- labels:

  Data frame with unique integer `label` and `name` columns, and
  optionally `colour`. Default
  [`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md);
  see
  [`frx_labels()`](https://cttir.github.io/fracimagR/reference/frx_labels.md)
  for the PENGWIN and VerSe schemes.

- select:

  Integer vector of positive labels to include; `NULL` includes all
  nonzero labels present. Unlisted labels receive a numeric name.

- method:

  Character. `"voxel"` (default) or `"smooth"`.

- smooth:

  Integer. Taubin smoothing iterations for `method = "smooth"`. Default
  `10`; `0` keeps the raw marching-cubes surface.

- step:

  Integer. Grid step for `method = "smooth"`: `1` (default) uses every
  voxel; `2` every second one, giving about a quarter of the triangles
  for large structures such as the pelvis (lighter interactive pages).

- pixdim:

  Voxel size in mm for a plain array.

- max_triangles:

  Maximum number of triangles; larger surfaces fail with an actionable
  message, without silently simplifying the data.

## Value

A `frx_mesh` list containing `vertices` (world mm), `triangles`
(one-based indices), per-triangle `label` and `component`, a `summary`
table (`label`, `name`, `colour`, `n_voxels`, `volume_ml` from the
mask), and geometry/provenance metadata. Component identifiers are
numbered within each class using 6-neighbour connectivity (`NA` for
smooth meshes).

## Details

- `method = "voxel"` (default) triangulates the exposed faces of each
  voxel class: an exact, unsmoothed voxel-boundary surface. Adjacent
  voxels of the same class share no interior face; image edges are
  closed; vertices lie half a voxel from voxel centres.

- `method = "smooth"` extracts the 0.5 isosurface of each class by
  marching cubes and smooths it with `smooth` iterations of Taubin's
  volume-preserving filter (lambda 0.5, mu -0.53). This gives
  anatomically shaped surfaces for figures (fragments, vertebrae) and
  needs the 'rmarchingcubes' package.

The full affine maps vertices into world coordinates, including shear
and reflections, and triangles are wound outwards. A mesh is a picture
of the mask: numeric volumes in `summary` always come from the labelled
voxels, never from the surface.

## References

Taubin G (1995). A signal processing approach to fair surface design.
*Proceedings of SIGGRAPH 95*, 351-358.
[doi:10.1145/218380.218473](https://doi.org/10.1145/218380.218473)

## Examples

``` r
mesh <- bone_mesh(frx_example("pelvis_apc", "mask"),
                  labels = frx_labels("pengwin2024"))
mesh$summary
#>   label        name       group  colour n_voxels volume_ml
#> 1     1    sacrum 1    sacrum 1 #E3CF8F    63672   509.376
#> 2    11  left hip 1  left hip 1 #9EC9E2    15452   123.616
#> 3    12  left hip 2  left hip 2 #2C7FB8     2787    22.296
#> 4    21 right hip 1 right hip 1 #A8DDB5    18375   147.000
plot_mesh_3d(mesh, azimuth = 90, elevation = 10)

# \donttest{
if (requireNamespace("rmarchingcubes", quietly = TRUE)) {
  spine <- bone_mesh(frx_example("spine_burst", "mask"),
                     labels = frx_labels("verse"), method = "smooth")
  plot_mesh_3d(spine, azimuth = 0, elevation = 10)
}

# }
```
