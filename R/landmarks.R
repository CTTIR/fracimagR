#' Landmark Templates for Radiograph Measurements
#'
#' Lists the landmarks that the radiograph geometry functions expect for a
#' region, with a short description of where each point is placed. Use it
#' as a checklist when annotating (e.g. in 3D Slicer or any image viewer)
#' and name the points exactly as given in `name`.
#'
#' Regions and the functions that use them:
#'
#' | Region | View | Functions |
#' |---|---|---|
#' | `distal_radius_pa` | posteroanterior wrist | [radial_inclination()], [radial_height()], [ulnar_variance()] |
#' | `distal_radius_lateral` | lateral wrist | [volar_tilt()] |
#' | `calcaneus_lateral` | lateral calcaneus | [bohler_angle()], [gissane_angle()] |
#' | `proximal_femur_ap` | anteroposterior hip | [pauwels_angle()], [garden_alignment_index()] |
#' | `hip_tad` | anteroposterior and lateral hip, one set per view | [tip_apex_distance()] |
#' | `ankle_mortise` | mortise view of the ankle | [medial_clear_space()], [tibiofibular_clear_space()] |
#'
#' The descriptions are written for this package; they summarise the
#' usual way of placing the points and do not replace the original
#' definitions cited in the measurement functions.
#'
#' @param region Character. One of the regions above.
#' @return A tibble with `region`, `name`, `required` (logical; optional
#'   points refine a measurement) and `description`.
#' @seealso [read_landmarks()] to read annotated points.
#' @export
#' @examples
#' landmarks_template("distal_radius_pa")
#' landmarks_template("calcaneus_lateral")
landmarks_template <- function(region = c("distal_radius_pa",
                                          "distal_radius_lateral",
                                          "calcaneus_lateral",
                                          "proximal_femur_ap", "hip_tad",
                                          "ankle_mortise")) {
  region <- rlang::arg_match(region)
  tab <- lm_templates()
  tab[tab$region == region, , drop = FALSE]
}

lm_templates <- function() {
  shaft <- c(
    "Point on the long axis of the shaft, far from the fracture (proximal).",
    "Point on the long axis of the shaft, nearer the joint (distal)."
  )
  rows <- list(
    tibble::tibble(
      region = "distal_radius_pa",
      name = c("shaft_proximal", "shaft_distal", "radial_styloid",
               "ulnar_corner", "ulnar_head"),
      required = c(TRUE, TRUE, TRUE, TRUE, FALSE),
      description = c(
        paste(shaft[1], "Radius: midpoint between the cortices."),
        paste(shaft[2], "Radius: midpoint between the cortices."),
        "Tip of the radial styloid process.",
        "Ulnar (medial) corner of the lunate fossa of the radius, at the sigmoid notch.",
        "Most distal point of the articular surface of the ulnar head (for ulnar variance)."
      )
    ),
    tibble::tibble(
      region = "distal_radius_lateral",
      name = c("shaft_proximal", "shaft_distal", "dorsal_rim", "volar_rim"),
      required = TRUE,
      description = c(
        paste(shaft[1], "Radius on the lateral view."),
        paste(shaft[2], "Radius on the lateral view."),
        "Most distal point of the dorsal rim of the radial articular surface.",
        "Most distal point of the volar (palmar) rim of the radial articular surface."
      )
    ),
    tibble::tibble(
      region = "calcaneus_lateral",
      name = c("anterior_process", "posterior_facet", "tuberosity",
               "gissane_posterior", "gissane_apex", "gissane_anterior"),
      required = c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE),
      description = c(
        "Highest point of the anterior process of the calcaneus.",
        "Highest point of the posterior articular facet.",
        "Highest point of the superior border of the posterior tuberosity.",
        "Point on the cortical strut along the posterior facet, behind the critical angle.",
        "Apex of the critical angle (the angle of Gissane) below the lateral process of the talus.",
        "Point on the cortical strut that runs forward towards the anterior process (beak)."
      )
    ),
    tibble::tibble(
      region = "proximal_femur_ap",
      name = c("shaft_proximal", "shaft_distal", "fracture_superior",
               "fracture_inferior", "horizontal_a", "horizontal_b",
               "trabecular_head", "trabecular_neck", "cortex_proximal",
               "cortex_distal"),
      required = c(TRUE, TRUE, TRUE, TRUE, rep(FALSE, 6)),
      description = c(
        "Point on the femoral shaft axis below the lesser trochanter.",
        "Point on the femoral shaft axis further distal.",
        "Superior (lateral) end of the femoral neck fracture line.",
        "Inferior (medial) end of the femoral neck fracture line.",
        "Optional point defining the horizontal reference (e.g. one teardrop); without it the image horizontal is used.",
        "Optional second point of the horizontal reference (e.g. the other teardrop).",
        "Point on the central axis of the medial compressive trabeculae in the femoral head.",
        "Point on the same trabecular axis towards the femoral neck.",
        "Point on the medial cortex of the femoral shaft, proximal.",
        "Point on the medial cortex of the femoral shaft, distal."
      )
    ),
    tibble::tibble(
      region = "hip_tad",
      name = c("screw_tip", "apex", "screw_edge_a", "screw_edge_b"),
      required = TRUE,
      description = c(
        "Tip of the lag screw (or blade) in the femoral head.",
        "Apex of the femoral head: where the axis of the femoral neck (through the screw) meets the subchondral bone.",
        "One edge of the lag screw shaft, measured across the screw (for the magnification correction).",
        "Opposite edge of the lag screw shaft at the same level."
      )
    ),
    tibble::tibble(
      region = "ankle_mortise",
      name = c("plafond_medial", "plafond_lateral", "medial_malleolus",
               "talus_medial", "tibia_incisura", "fibula_medial"),
      required = c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE),
      description = c(
        "Medial end of the tibial plafond (defines the joint line).",
        "Lateral end of the tibial plafond.",
        "Lateral (articular) border of the medial malleolus at the level of the talar dome.",
        "Medial border of the talus at the same level.",
        "Medial border of the fibula's tibial incisura (posterior tibial margin) above the plafond.",
        "Medial border of the fibula at the same level."
      )
    )
  )
  do.call(rbind, rows)
}

#' Read Landmark Coordinates
#'
#' Reads annotated points from a CSV file, a 3D Slicer markups fiducial
#' file (`.fcsv`) or a 3D Slicer markups JSON file (`.mrk.json`) into a
#' tidy table for the radiograph geometry functions.
#'
#' - CSV: needs a column `name` (or `label`) and `x`, `y`, optionally `z`
#'   and `case` (to hold several cases in one file). Coordinates are taken
#'   as stored: pixel coordinates of an image (`x` = column to the right,
#'   `y` = row downwards) or millimetres.
#' - `.fcsv`: the comment lines starting with `#` are read for the
#'   coordinate system (`# CoordinateSystem = RAS`, `LPS`, `0` or `1`; 0
#'   is RAS and 1 is LPS in older Slicer versions); the point name is the
#'   `label` column.
#' - `.mrk.json`: control points of every markup in the file (needs the
#'   'jsonlite' package).
#'
#' Slicer coordinates are millimetres in patient space. They are always
#' returned in RAS (as NIfTI and the rest of `fracimagR`): LPS
#' coordinates are converted by negating `x` and `y`. Note that a 2D
#' radiograph shown in Slicer has its own patient-space frame; for the
#' radiograph functions, landmarks in image pixel coordinates (CSV) are
#' usually simpler.
#'
#' @param file Character. Path to a `.csv`, `.fcsv` or `.mrk.json` file.
#' @return A tibble with `case` (if present in a CSV, or the markup name in
#'   `.mrk.json`), `name`, `x`, `y`, `z` (`NA` for 2D CSV) and attribute
#'   `coordinate_system` (`"image"` for CSV files, `"RAS"` for Slicer
#'   files).
#' @references Fedorov A, Beichel R, Kalpathy-Cramer J, et al. (2012). 3D
#'   Slicer as an image computing platform for the Quantitative Imaging
#'   Network. *Magnetic Resonance Imaging* 30(9):1323-1341.
#'   \doi{10.1016/j.mri.2012.05.001}
#' @seealso [landmarks_template()] for the expected names.
#' @export
#' @examples
#' f <- tempfile(fileext = ".fcsv")
#' writeLines(c(
#'   "# Markups fiducial file version = 4.11",
#'   "# CoordinateSystem = LPS",
#'   "# columns = id,x,y,z,ow,ox,oy,oz,vis,sel,lock,label,desc,associatedNodeID",
#'   "vtkMRMLMarkupsFiducialNode_0,10,20,30,0,0,0,1,1,1,0,apex,,",
#'   "vtkMRMLMarkupsFiducialNode_1,12,22,31,0,0,0,1,1,1,0,screw_tip,,"
#' ), f)
#' read_landmarks(f)
#' unlink(f)
read_landmarks <- function(file) {
  check_string(file)
  if (!file.exists(file)) {
    cli::cli_abort("File not found: {.path {file}}",
                   class = "fracimagR_error_input")
  }
  lower <- tolower(file)
  if (grepl("\\.fcsv$", lower)) {
    out <- lm_read_fcsv(file)
  } else if (grepl("\\.json$", lower)) {
    out <- lm_read_mrk_json(file)
  } else {
    out <- lm_read_csv(file)
  }
  out
}

lm_read_csv <- function(file) {
  df <- utils::read.csv(file, stringsAsFactors = FALSE, check.names = FALSE)
  names(df) <- tolower(trimws(names(df)))
  if (!"name" %in% names(df) && "label" %in% names(df)) {
    names(df)[names(df) == "label"] <- "name"
  }
  if (!all(c("name", "x", "y") %in% names(df))) {
    cli::cli_abort(
      "A landmark CSV needs columns {.field name} (or {.field label}), {.field x} and {.field y}.",
      class = "fracimagR_error_input"
    )
  }
  out <- tibble::tibble(
    name = as.character(df$name),
    x = as.numeric(df$x),
    y = as.numeric(df$y),
    z = if ("z" %in% names(df)) as.numeric(df$z) else NA_real_
  )
  if ("case" %in% names(df)) {
    out <- tibble::add_column(out, case = as.character(df$case), .before = 1)
  }
  attr(out, "coordinate_system") <- "image"
  out
}

lm_read_fcsv <- function(file) {
  lines <- readLines(file, warn = FALSE)
  head <- lines[startsWith(lines, "#")]
  body <- lines[!startsWith(lines, "#") & nzchar(trimws(lines))]
  cs <- "RAS"
  hit <- grep("CoordinateSystem", head, value = TRUE)
  if (length(hit)) {
    v <- toupper(trimws(sub(".*=", "", hit[1])))
    cs <- switch(v, "0" = "RAS", "RAS" = "RAS", "1" = "LPS", "LPS" = "LPS",
                 {
                   cli::cli_abort("Unknown coordinate system {.val {v}} in {.path {file}}.",
                                  class = "fracimagR_error_input")
                 })
  }
  cols <- c("id", "x", "y", "z", "ow", "ox", "oy", "oz", "vis", "sel",
            "lock", "label", "desc", "associatedNodeID")
  colline <- grep("^#\\s*columns\\s*=", head, value = TRUE)
  if (length(colline)) {
    cols <- trimws(strsplit(sub("^#\\s*columns\\s*=", "", colline[1]), ",")[[1]])
  }
  if (!length(body)) {
    cli::cli_abort("{.path {file}} holds no points.", class = "fracimagR_error_input")
  }
  df <- utils::read.csv(text = paste(body, collapse = "\n"), header = FALSE,
                        col.names = cols[seq_len(max(length(cols), 1))],
                        stringsAsFactors = FALSE, fill = TRUE,
                        colClasses = "character")
  if (!all(c("x", "y", "z", "label") %in% names(df))) {
    cli::cli_abort("{.path {file}} lacks the columns x, y, z or label.",
                   class = "fracimagR_error_input")
  }
  xyz <- cbind(as.numeric(df$x), as.numeric(df$y), as.numeric(df$z))
  if (cs == "LPS") xyz[, 1:2] <- -xyz[, 1:2]
  out <- tibble::tibble(name = df$label, x = xyz[, 1], y = xyz[, 2], z = xyz[, 3])
  attr(out, "coordinate_system") <- "RAS"
  out
}

lm_read_mrk_json <- function(file) {
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    cli::cli_abort("Install {.pkg jsonlite} to read Slicer markups JSON files.",
                   class = "fracimagR_error_dependency")
  }
  j <- jsonlite::fromJSON(file, simplifyVector = FALSE)
  if (is.null(j$markups)) {
    cli::cli_abort("{.path {file}} is not a Slicer markups JSON file.",
                   class = "fracimagR_error_input")
  }
  rows <- lapply(j$markups, function(m) {
    cs <- toupper(m$coordinateSystem %||% "LPS")
    pts <- m$controlPoints
    if (!length(pts)) return(NULL)
    xyz <- t(vapply(pts, function(p) as.numeric(unlist(p$position))[1:3],
                    numeric(3)))
    if (cs == "LPS") xyz[, 1:2] <- -xyz[, 1:2]
    tibble::tibble(
      case = as.character(m$name %||% NA_character_),
      name = vapply(pts, function(p) as.character(p$label %||% NA_character_), ""),
      x = xyz[, 1], y = xyz[, 2], z = xyz[, 3]
    )
  })
  out <- do.call(rbind, rows)
  if (is.null(out)) {
    cli::cli_abort("{.path {file}} holds no points.", class = "fracimagR_error_input")
  }
  if (length(unique(out$case)) <= 1L) out$case <- NULL
  attr(out, "coordinate_system") <- "RAS"
  out
}

# Internal geometry ----------------------------------------------------------

# Validate a landmark table and split it into cases. Returns a named list
# (by case) of matrices with one row per landmark name and columns x, y
# (and z when present and finite), in mm after scaling by pixel_spacing.
lm_cases <- function(landmarks, required, pixel_spacing = 1,
                     arg = rlang::caller_arg(landmarks),
                     call = rlang::caller_env()) {
  if (!is.data.frame(landmarks) ||
      !all(c("name", "x", "y") %in% names(landmarks))) {
    cli::cli_abort(
      "{.arg {arg}} must be a data frame with columns {.field name}, {.field x} and {.field y}.",
      class = "fracimagR_error_input", call = call
    )
  }
  sp <- lm_spacing(pixel_spacing, call = call)
  has_z <- "z" %in% names(landmarks) && any(is.finite(landmarks$z))
  if (has_z && any(sp != 1)) {
    cli::cli_abort(
      "3D landmarks must already be in mm; leave {.arg pixel_spacing} at 1.",
      class = "fracimagR_error_input", call = call
    )
  }
  case <- if ("case" %in% names(landmarks)) as.character(landmarks$case) else
    rep("1", nrow(landmarks))
  ids <- unique(case)
  out <- lapply(ids, function(id) {
    d <- landmarks[case == id, , drop = FALSE]
    nm <- as.character(d$name)
    if (anyDuplicated(nm)) {
      cli::cli_abort("Landmark names must be unique within a case; duplicated: {.val {unique(nm[duplicated(nm)])}}.",
                     class = "fracimagR_error_input", call = call)
    }
    missing <- setdiff(required, nm)
    if (length(missing)) {
      cli::cli_abort(c(
        "{.arg {arg}} lacks required landmarks{if (length(ids) > 1) paste0(' (case ', id, ')')}: {.val {missing}}.",
        "i" = "See {.fn landmarks_template} for the names."
      ), class = "fracimagR_error_input", call = call)
    }
    m <- cbind(x = as.numeric(d$x) * sp[2], y = as.numeric(d$y) * sp[1])
    if (has_z) m <- cbind(m, z = as.numeric(d$z))
    rownames(m) <- nm
    m
  })
  names(out) <- ids
  out
}

# Pixel spacing as c(row, column) mm, i.e. (dy, dx), as DICOM PixelSpacing.
lm_spacing <- function(pixel_spacing, call = rlang::caller_env()) {
  if (!is.numeric(pixel_spacing) || !length(pixel_spacing) %in% 1:2 ||
      any(!is.finite(pixel_spacing)) || any(pixel_spacing <= 0)) {
    cli::cli_abort(
      "{.arg pixel_spacing} must be one or two positive numbers (mm per pixel; row, column).",
      class = "fracimagR_error_input", call = call
    )
  }
  rep_len(as.numeric(pixel_spacing), 2L)
}

# Apply fun(matrix) to every case; return a vector named by case (unnamed
# for a single unnamed case).
lm_apply <- function(cases, fun) {
  out <- vapply(cases, fun, numeric(1))
  if (identical(names(cases), "1")) unname(out) else out
}

lm_unit <- function(v) {
  n <- sqrt(sum(v^2))
  if (!is.finite(n) || n == 0) {
    cli::cli_abort("Two landmarks that define a line coincide.",
                   class = "fracimagR_error_input")
  }
  v / n
}

# Angle (degrees, 0-180) between two direction vectors.
lm_angle <- function(u, v) {
  cs <- sum(lm_unit(u) * lm_unit(v))
  acos(max(-1, min(1, cs))) * 180 / pi
}

# Acute angle (0-90) between two undirected lines.
lm_line_angle <- function(u, v) {
  a <- lm_angle(u, v)
  min(a, 180 - a)
}

# Signed components of vector `v` along unit axis `u` and its length
# perpendicular to it.
lm_along <- function(v, u) sum(v * u)
lm_across <- function(v, u) {
  p <- v - sum(v * u) * u
  sqrt(sum(p^2))
}

# Distance from point p to the line through a and b.
lm_point_line <- function(p, a, b) {
  lm_across(p - a, lm_unit(b - a))
}

# Orthogonal projection of p onto the line through a and b.
lm_project <- function(p, a, b) {
  u <- lm_unit(b - a)
  a + sum((p - a) * u) * u
}
