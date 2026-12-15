#' Draw Radiograph Landmarks with Their Measurements
#'
#' Draws landmarks in image orientation (row 1 at the top), optionally on
#' the radiograph itself, with the construction lines of each measurement
#' (shaft axis, perpendiculars, angle arms) and the measured values. Meant
#' for teaching figures and for checking annotations.
#'
#' The measures drawn are those whose landmarks are present (`measures =
#' "auto"`), or the ones named: `"radial_inclination"`, `"radial_height"`,
#' `"ulnar_variance"`, `"volar_tilt"`, `"bohler"`, `"gissane"`,
#' `"pauwels"`, `"garden_alignment"`, `"tip_apex"`,
#' `"medial_clear_space"`, `"tibiofibular_clear_space"`.
#'
#' @param landmarks Data frame with `name`, `x`, `y` in image pixel
#'   coordinates (one case), e.g. from [read_landmarks()].
#' @param image Optional radiograph: a `frx_radiograph` from
#'   [read_radiograph()] or a numeric matrix (`[row, column]`). Large
#'   images are subsampled for display to at most `max_pixels` along each
#'   side.
#' @param measures Character. `"auto"` (default) or names of measures.
#' @param pixel_spacing Pixel spacing as in [radial_inclination()], used
#'   for the values shown in mm. Default: the spacing of `image` if known,
#'   else 1.
#' @param pauwels_ref Reference of the Pauwels angle, see
#'   [pauwels_angle()]. Default `"shaft_perpendicular"`.
#' @param labels Logical. Write the landmark names. Default `TRUE`.
#' @param max_pixels Integer. Display size limit for `image`. Default 600.
#' @return A ggplot object.
#' @seealso [landmarks_template()], [distal_radius_panel()].
#' @export
#' @examples
#' pa <- read_landmarks(system.file("extdata", "phantom",
#'                                  "landmarks_radius_pa.csv",
#'                                  package = "fracimagR"))
#' plot_radiograph_landmarks(pa, pixel_spacing = 0.1)
#' cal <- read_landmarks(system.file("extdata", "phantom",
#'                                   "landmarks_calcaneus_lateral.csv",
#'                                   package = "fracimagR"))
#' plot_radiograph_landmarks(cal, pixel_spacing = 0.1)
plot_radiograph_landmarks <- function(landmarks, image = NULL,
                                      measures = "auto",
                                      pixel_spacing = NULL,
                                      pauwels_ref = c("shaft_perpendicular",
                                                      "horizontal"),
                                      labels = TRUE, max_pixels = 600L) {
  pauwels_ref <- rlang::arg_match(pauwels_ref)
  if (inherits(image, "frx_radiograph") && is.null(pixel_spacing) &&
      !anyNA(image$pixel_spacing)) {
    pixel_spacing <- image$pixel_spacing
  }
  pixel_spacing <- pixel_spacing %||% 1
  sp <- lm_spacing(pixel_spacing)
  cases <- lm_cases(landmarks, character(), sp)
  if (length(cases) != 1L) {
    cli::cli_abort("{.fn plot_radiograph_landmarks} draws one case.",
                   class = "fracimagR_error_input")
  }
  m <- cases[[1]][, 1:2, drop = FALSE]
  all_measures <- c("radial_inclination", "radial_height", "ulnar_variance",
                    "volar_tilt", "bohler", "gissane", "pauwels",
                    "garden_alignment", "tip_apex", "medial_clear_space",
                    "tibiofibular_clear_space")
  needs <- list(
    radial_inclination = c("shaft_proximal", "shaft_distal", "radial_styloid", "ulnar_corner"),
    radial_height = c("shaft_proximal", "shaft_distal", "radial_styloid", "ulnar_corner"),
    ulnar_variance = c("shaft_proximal", "shaft_distal", "ulnar_corner", "ulnar_head"),
    volar_tilt = c("shaft_proximal", "shaft_distal", "dorsal_rim", "volar_rim"),
    bohler = c("anterior_process", "posterior_facet", "tuberosity"),
    gissane = c("gissane_posterior", "gissane_apex", "gissane_anterior"),
    pauwels = c("fracture_superior", "fracture_inferior",
                if (pauwels_ref == "shaft_perpendicular") c("shaft_proximal", "shaft_distal")),
    garden_alignment = c("trabecular_head", "trabecular_neck", "cortex_proximal", "cortex_distal"),
    tip_apex = c("screw_tip", "apex"),
    medial_clear_space = c("plafond_medial", "plafond_lateral", "medial_malleolus", "talus_medial"),
    tibiofibular_clear_space = c("plafond_medial", "plafond_lateral", "tibia_incisura", "fibula_medial")
  )
  if (identical(measures, "auto")) {
    measures <- all_measures[vapply(needs, function(n) all(n %in% rownames(m)), logical(1))]
  } else {
    measures <- rlang::arg_match(measures, all_measures, multiple = TRUE)
    miss <- setdiff(unlist(needs[measures]), rownames(m))
    if (length(miss)) {
      cli::cli_abort("Landmarks missing for the chosen measures: {.val {miss}}.",
                     class = "fracimagR_error_input")
    }
  }
  segs <- list()
  labs <- list()
  seg <- function(a, b, role) {
    segs[[length(segs) + 1L]] <<- data.frame(x = a[1], y = a[2], xend = b[1],
                                             yend = b[2], role = role)
  }
  lab <- function(p, text) {
    labs[[length(labs) + 1L]] <<- data.frame(x = p[1], y = p[2], text = text)
  }
  pt <- function(n) m[n, ]
  deg <- "\u00b0"
  fmt <- function(v, unit) paste0(formatC(v, format = "f", digits = 1), unit)
  lm1 <- landmarks
  if ("case" %in% names(lm1)) lm1$case <- NULL
  axis_frame <- function() {
    u <- lm_unit(pt("shaft_distal") - pt("shaft_proximal"))
    t <- (m %*% u)[, 1]
    o <- pt("shaft_proximal")
    t0 <- sum(o * u)
    list(u = u, n = c(-u[2], u[1]),
         a = o + (min(t) - t0 - 5) * u, b = o + (max(t) - t0 + 5) * u)
  }
  perp <- function(p, fr, half) seg(p - half * fr$n, p + half * fr$n, "reference")
  if (any(c("radial_inclination", "radial_height", "ulnar_variance",
            "volar_tilt") %in% measures)) {
    fr <- axis_frame()
    seg(fr$a, fr$b, "axis")
  }
  if ("radial_inclination" %in% measures || "radial_height" %in% measures) {
    s <- pt("radial_styloid")
    c0 <- pt("ulnar_corner")
    half <- abs(sum((s - c0) * fr$n)) + 8
    perp(c0, fr, half)
    perp(s, fr, half)
    if ("radial_inclination" %in% measures) {
      seg(s, c0, "measure")
      lab((s + c0) / 2 + 4 * fr$u,
          paste0("radial inclination ", fmt(radial_inclination(lm1, pixel_spacing), deg)))
    }
    if ("radial_height" %in% measures) {
      lab(s + 6 * fr$u, paste0("radial height ", fmt(radial_height(lm1, pixel_spacing), " mm")))
    }
  }
  if ("ulnar_variance" %in% measures) {
    perp(pt("ulnar_head"), fr, 10)
    lab(pt("ulnar_head") - 6 * fr$u,
        paste0("ulnar variance ", fmt(ulnar_variance(lm1, pixel_spacing), " mm")))
  }
  if ("volar_tilt" %in% measures) {
    d <- pt("dorsal_rim")
    v <- pt("volar_rim")
    half <- sqrt(sum((d - v)^2)) / 2 + 6
    perp((d + v) / 2, fr, half)
    seg(d, v, "measure")
    lab((d + v) / 2 + 8 * fr$u,
        paste0("volar tilt ", fmt(volar_tilt(lm1, pixel_spacing), deg)))
  }
  if ("bohler" %in% measures) {
    seg(pt("anterior_process"), pt("posterior_facet"), "measure")
    seg(pt("tuberosity"), pt("posterior_facet"), "measure")
    lab(pt("posterior_facet") + c(0, 8),
        paste0("B\u00f6hler ", fmt(bohler_angle(lm1, pixel_spacing), deg)))
  }
  if ("gissane" %in% measures) {
    seg(pt("gissane_apex"), pt("gissane_posterior"), "reference")
    seg(pt("gissane_apex"), pt("gissane_anterior"), "reference")
    lab(pt("gissane_apex") - c(0, 6),
        paste0("Gissane ", fmt(gissane_angle(lm1, pixel_spacing), deg)))
  }
  if ("pauwels" %in% measures) {
    a <- pt("fracture_superior")
    b <- pt("fracture_inferior")
    mid <- (a + b) / 2
    seg(a + 0.3 * (a - b), b - 0.3 * (a - b), "measure")
    half <- sqrt(sum((a - b)^2)) * 0.8
    if (pauwels_ref == "shaft_perpendicular") {
      fr <- axis_frame()
      seg(fr$a, fr$b, "axis")
      perp(mid, fr, half)
    } else {
      h <- if (all(c("horizontal_a", "horizontal_b") %in% rownames(m)))
        lm_unit(pt("horizontal_b") - pt("horizontal_a")) else c(1, 0)
      seg(mid - half * h, mid + half * h, "reference")
    }
    lab(mid + c(half * 0.6, 6), paste0("Pauwels ", fmt(pauwels_angle(lm1, pauwels_ref, pixel_spacing), deg)))
  }
  if ("garden_alignment" %in% measures) {
    seg(pt("trabecular_neck"), pt("trabecular_head"), "measure")
    seg(pt("cortex_proximal"), pt("cortex_distal"), "reference")
    lab(pt("trabecular_head") - c(0, 5),
        paste0("Garden index ", fmt(garden_alignment_index(lm1, pixel_spacing), deg)))
  }
  if ("tip_apex" %in% measures) {
    seg(pt("screw_tip"), pt("apex"), "measure")
    if (all(c("screw_edge_a", "screw_edge_b") %in% rownames(m))) {
      seg(pt("screw_edge_a"), pt("screw_edge_b"), "reference")
    }
    x <- sqrt(sum((pt("screw_tip") - pt("apex"))^2))
    lab(pt("apex") - c(0, 6), paste0("tip-apex ", fmt(x, " mm (uncorrected)")))
  }
  for (cs in intersect(c("medial_clear_space", "tibiofibular_clear_space"), measures)) {
    p2 <- if (cs == "medial_clear_space") c("medial_malleolus", "talus_medial") else
      c("tibia_incisura", "fibula_medial")
    seg(pt("plafond_medial"), pt("plafond_lateral"), "reference")
    seg(pt(p2[1]), pt(p2[2]), "measure")
    val <- if (cs == "medial_clear_space") medial_clear_space(lm1, pixel_spacing) else
      tibiofibular_clear_space(lm1, pixel_spacing)
    nm <- if (cs == "medial_clear_space") "medial clear space " else "tibiofibular clear space "
    lab((pt(p2[1]) + pt(p2[2])) / 2 - c(0, 5), paste0(nm, fmt(val, " mm")))
  }
  # back from mm to pixels
  to_px <- function(df, cols) {
    for (k in cols) {
      df[[k]] <- df[[k]] / if (k %in% c("x", "xend")) sp[2] else sp[1]
    }
    df
  }
  pts <- data.frame(name = rownames(m), x = m[, 1] / sp[2], y = m[, 2] / sp[1])
  segs <- if (length(segs)) to_px(do.call(rbind, segs), c("x", "y", "xend", "yend"))
  labs <- if (length(labs)) to_px(do.call(rbind, labs), c("x", "y"))

  p <- ggplot2::ggplot()
  if (!is.null(image)) {
    img <- if (inherits(image, "frx_radiograph")) image$data else image
    if (!is.matrix(img) || !is.numeric(img)) {
      cli::cli_abort("{.arg image} must be a {.cls frx_radiograph} or a numeric matrix.",
                     class = "fracimagR_error_input")
    }
    step <- max(1L, ceiling(max(dim(img)) / max_pixels))
    ri <- seq(1L, nrow(img), by = step)
    ci <- seq(1L, ncol(img), by = step)
    sub <- img[ri, ci, drop = FALSE]
    rng <- stats::quantile(sub, c(0.005, 0.995), na.rm = TRUE, names = FALSE)
    rdf <- data.frame(x = rep(ci - 1, each = length(ri)),
                      y = rep(ri - 1, times = length(ci)),
                      v = pmin(pmax(as.vector(sub), rng[1]), rng[2]))
    p <- p + ggplot2::geom_raster(ggplot2::aes(.data$x, .data$y, fill = .data$v),
                                  data = rdf, interpolate = TRUE) +
      ggplot2::scale_fill_gradient(low = "black", high = "white", guide = "none")
  }
  role_col <- c(axis = "#0072B2", reference = "#009E73", measure = "#D55E00")
  if (!is.null(segs)) {
    p <- p + ggplot2::geom_segment(
      ggplot2::aes(x = .data$x, y = .data$y, xend = .data$xend, yend = .data$yend,
                   colour = .data$role, linetype = .data$role),
      data = segs, linewidth = 0.7
    ) +
      ggplot2::scale_colour_manual(values = role_col, name = NULL) +
      ggplot2::scale_linetype_manual(values = c(axis = "longdash", reference = "dashed",
                                                measure = "solid"), name = NULL)
  }
  p <- p + ggplot2::geom_point(ggplot2::aes(.data$x, .data$y), data = pts,
                               shape = 21, size = 2.6, fill = "#F0E442",
                               colour = "black")
  if (isTRUE(labels)) {
    dark <- !is.null(image)
    p <- p + ggplot2::geom_label(ggplot2::aes(.data$x, .data$y, label = .data$name),
                                 data = pts, size = 2.6, hjust = -0.15, vjust = 0.5,
                                 fill = if (dark) "black" else "white", alpha = 0.6,
                                 colour = if (dark) "white" else "grey20",
                                 linewidth = 0)
  }
  if (!is.null(labs)) {
    p <- p + ggplot2::geom_label(ggplot2::aes(.data$x, .data$y, label = .data$text),
                                 data = labs, size = 3.2, fill = "white",
                                 alpha = 0.85, linewidth = 0, fontface = "bold",
                                 colour = "#7A2E00")
  }
  p + ggplot2::scale_y_reverse() +
    ggplot2::coord_equal(ratio = sp[1] / sp[2], clip = "off") +
    ggplot2::labs(x = "column (pixels)", y = "row (pixels)") +
    theme_frx()
}
