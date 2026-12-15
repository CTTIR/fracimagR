# README figures, all drawn from the bundled synthetic phantoms.
#   Rscript data-raw/make_readme_figures.R
devtools::load_all(".", quiet = TRUE)
library(ggplot2)
out <- "man/figures"
dir.create(out, showWarnings = FALSE)
save <- function(p, f, w, h) ggsave(file.path(out, f), p, width = w, height = h, dpi = 110, bg = "white")

m <- frx_example("spine_wedge", "mask")
save(plot_vertebral_heights(frx_example("spine_wedge"), m, heights = genant_from_mask(m)) +
       ggtitle("Vertebral body heights, wedge fracture of L2"),
     "readme-spine.png", 7, 6)

phantoms <- c("spine_wedge", "spine_biconcave", "spine_crush", "spine_burst")
g <- do.call(rbind, lapply(phantoms, function(p) {
  x <- genant_from_mask(frx_example(p, "mask"), ref = "adjacent_mean")
  x$name <- paste(sub("spine_", "", p), x$name)
  x$label <- NULL
  x
}))
save(plot_genant_chart(g), "readme-genant.png", 7, 4.8)

mesh <- bone_mesh(frx_example("pelvis_apc", "mask"), labels = frx_labels("pengwin2024"))
save(plot_mesh_3d(mesh, azimuth = 90, elevation = 20,
                  title = "Pelvic ring injury: fragments in 3D"),
     "readme-pelvis.png", 7, 5)

save(plot_articular_map(frx_example("articular", "mask"), up = c(0, 0, 1), reference = 1) +
       ggtitle("Articular surface: 3 mm step-off and 2 mm gap"),
     "readme-articular.png", 6.5, 5)

pa <- read_landmarks(frx_example("radius_pa"))
save(plot_radiograph_landmarks(pa, pixel_spacing = 0.1) +
       ggtitle("Distal radius landmarks"), "readme-radius.png", 5.5, 5.5)
