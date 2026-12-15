#' Read a Radiograph
#'
#' Reads a plain radiograph into a matrix of pixel values, with the pixel
#' spacing when the file records it.
#'
#' - PNG (8 or 16 bit, needs the 'png' package): 'png' scales values to
#'   0-1; they are returned as the stored integers (0-255 or 0-65535), as
#'   in the 16-bit images of GRAZPEDWRI-DX. Colour images are converted to
#'   grey by averaging the channels; an alpha channel is dropped.
#' - JPEG (needs the 'jpeg' package): integers 0-255, grey as above.
#' - DICOM (single-frame, uncompressed, e.g. DX, CR or one CT slice): read
#'   in pure R. Values are rescaled with RescaleSlope and RescaleIntercept
#'   and MONOCHROME1 images (where high values are dark) are inverted so
#'   that bone is always bright. The pixel spacing comes from PixelSpacing,
#'   or else from ImagerPixelSpacing; the latter is measured at the
#'   detector and includes the geometric magnification of the projection,
#'   so distances in the patient are slightly smaller (see the magnification
#'   correction of [tip_apex_distance()]).
#'
#' PNG and JPEG files carry no reliable pixel spacing; give it to the
#' measurement functions yourself (e.g. from a calibration marker).
#'
#' @param path Character. Path to a `.png`, `.jpg`/`.jpeg` or DICOM file.
#' @param pixel_spacing Numeric. Pixel spacing (row, column) in mm to
#'   record for PNG or JPEG files, or to override the DICOM value. Default
#'   `NULL`.
#' @return A `frx_radiograph`: a list with `data` (numeric matrix,
#'   `data[row, column]`, row 1 at the top of the image), `pixel_spacing`
#'   (numeric length 2, row and column spacing in mm, `NA` if unknown),
#'   `spacing_source`, `bit_depth`, `format` and `path`.
#' @seealso [plot_radiograph_landmarks()] to draw it with landmarks.
#' @export
#' @examples
#' if (requireNamespace("png", quietly = TRUE)) {
#'   f <- tempfile(fileext = ".png")
#'   png::writePNG(matrix(seq(0, 1, length.out = 200), 10, 20), f)
#'   rx <- read_radiograph(f, pixel_spacing = 0.14)
#'   rx
#'   unlink(f)
#' }
read_radiograph <- function(path, pixel_spacing = NULL) {
  check_string(path)
  if (!file.exists(path)) {
    cli::cli_abort("File not found: {.path {path}}",
                   class = "fracimagR_error_input")
  }
  if (!is.null(pixel_spacing)) pixel_spacing <- lm_spacing(pixel_spacing)
  ext <- tolower(tools::file_ext(path))
  out <- if (ext == "png") {
    rg_read_png(path)
  } else if (ext %in% c("jpg", "jpeg")) {
    rg_read_jpeg(path)
  } else {
    rg_read_dicom(path)
  }
  if (!is.null(pixel_spacing)) {
    out$pixel_spacing <- pixel_spacing
    out$spacing_source <- "user"
  }
  out$path <- path
  structure(out, class = "frx_radiograph")
}

#' @export
print.frx_radiograph <- function(x, ...) {
  d <- dim(x$data)
  sp <- if (all(is.na(x$pixel_spacing))) "unknown spacing" else
    paste0(paste(format(x$pixel_spacing, digits = 3), collapse = " x "),
           " mm (", x$spacing_source, ")")
  rng <- suppressWarnings(range(x$data, na.rm = TRUE))
  cli::cli_text(
    "<frx_radiograph> {x$format}, {d[1]} rows x {d[2]} columns, {sp}; ",
    "values {format(rng[1], digits = 5)} to {format(rng[2], digits = 5)}"
  )
  invisible(x)
}

rg_need <- function(pkg) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    cli::cli_abort("Install the {.pkg {pkg}} package to read this file.",
                   class = "fracimagR_error_dependency")
  }
}

rg_grey <- function(a) {
  if (length(dim(a)) == 3L) {
    k <- dim(a)[3]
    if (k %in% c(2L, 4L)) a <- a[, , seq_len(k - 1L), drop = FALSE]
    a <- if (dim(a)[3] == 1L) a[, , 1] else apply(a, 1:2, mean)
  }
  a
}

rg_read_png <- function(path) {
  rg_need("png")
  a <- png::readPNG(path, info = TRUE)
  info <- attr(a, "info")
  bits <- info$bit.depth %||% 8L
  a <- rg_grey(unclass(a))
  attributes(a) <- list(dim = dim(a))
  maxval <- if (bits == 16) 65535 else 255
  list(data = round(a * maxval), pixel_spacing = c(NA_real_, NA_real_),
       spacing_source = NA_character_, bit_depth = as.integer(bits),
       format = "PNG")
}

rg_read_jpeg <- function(path) {
  rg_need("jpeg")
  a <- rg_grey(jpeg::readJPEG(path))
  attributes(a) <- list(dim = dim(a))
  list(data = round(a * 255), pixel_spacing = c(NA_real_, NA_real_),
       spacing_source = NA_character_, bit_depth = 8L, format = "JPEG")
}

rg_read_dicom <- function(path) {
  px <- dicom_read_pixels(path)
  data <- px$data
  if (length(dim(data)) > 2L) {
    if (dim(data)[3] != 1L) {
      cli::cli_abort("{.path {basename(path)}} holds several frames; {.fn read_radiograph} reads single images.",
                     class = "fracimagR_error_input")
    }
    data <- data[, , 1]
  }
  phot <- toupper(px$photometric %||% NA_character_)
  if (!is.na(phot) && phot == "MONOCHROME1") {
    data <- max(data, na.rm = TRUE) + min(data, na.rm = TRUE) - data
  }
  sp <- px$pixel_spacing %||% c(NA_real_, NA_real_)
  hdr <- px$header
  ps <- if (is.data.frame(hdr) && "tag" %in% names(hdr)) {
    hdr$value[match("(0028,0030)", hdr$tag)]
  } else {
    NA_character_
  }
  src <- if (all(is.na(sp))) NA_character_ else if (!is.na(ps) && nzchar(ps))
    "PixelSpacing" else "ImagerPixelSpacing"
  list(data = data, pixel_spacing = rep_len(as.numeric(sp), 2L),
       spacing_source = src,
       bit_depth = as.integer(px$bits_stored %||% NA_integer_),
       format = "DICOM")
}

#' Read Object Annotations of Radiographs
#'
#' Reads bounding boxes, polygons and lines from the common annotation
#' formats of open fracture radiograph datasets into one table.
#'
#' | `format` | Files | Used by |
#' |---|---|---|
#' | `"coco"` | one JSON file with `images`, `annotations`, `categories`; boxes `[x, y, width, height]` | FracAtlas |
#' | `"yolo"` | one text file per image: `class x_centre y_centre width height`, normalised to 0-1 (or a polygon `class x1 y1 x2 y2 ...`) | FracAtlas, GRAZPEDWRI-DX |
#' | `"voc"` | one Pascal VOC XML file per image (needs 'xml2') | FracAtlas |
#' | `"vgg"` | one VGG Image Annotator JSON file (`regions` per image) | FracAtlas |
#' | `"grazpedwri"` | one Supervisely JSON file per image (`size`, `tags`, `objects` with `classTitle` and `points$exterior`); the shape of each class comes from `geometryType` or the project's `meta.json` | GRAZPEDWRI-DX (`supervisely/wrist/ann`) |
#'
#' `path` is a file or a folder; for a folder every file with the matching
#' extension is read. `format = "auto"` guesses the format from the file
#' extension and, for JSON, from its top-level fields.
#'
#' Coordinates are pixels with the origin at the top-left corner, `x` to
#' the right and `y` downwards, as stored (Pascal VOC files are
#' conventionally 1-based; no shift is applied). YOLO coordinates are
#' converted to pixels with the image size, from `image_size` or by
#' reading the image of the same name in `image_dir`; without either they
#' stay normalised (0-1) and `normalised = TRUE` is set. YOLO class numbers
#' are mapped to names with `classes` (zero-based order), or else with a
#' `classes.txt` or `labels.txt` (one name per line, as in FracAtlas), or
#' a `meta.yaml` or `data.yaml` (`names:` list) in the label folder or the
#' folder above it (as in GRAZPEDWRI-DX `yolov5/`).
#'
#' In GRAZPEDWRI-DX the Supervisely files hold the image tags, including
#' the AO/OTA code (e.g. `ao_classification=23r-M/2.1`), returned in
#' `image_tags`; the lines marking the bone axis are class `"axis"`, and the
#' Pascal VOC files there have no image size.
#'
#' @param path Character. A file or a folder.
#' @param format Character. `"auto"` (default), `"coco"`, `"yolo"`,
#'   `"voc"`, `"vgg"` or `"grazpedwri"`.
#' @param image_size For YOLO: numeric `c(width, height)` for all images,
#'   or a data frame with columns `image`, `width`, `height`.
#' @param image_dir For YOLO: folder of the images, used to read their
#'   size when `image_size` is not given.
#' @param classes For YOLO: character vector of class names, in the order
#'   of the class numbers (0 first).
#' @param recursive Logical. Search sub-folders of a folder. Default
#'   `FALSE`.
#' @return A tibble with one row per object: `image` (file name),
#'   `image_width`, `image_height`, `class`, `geometry` (`"box"`,
#'   `"polygon"`, `"line"` or `"point"`), `xmin`, `ymin`, `xmax`, `ymax`
#'   (the enclosing box), `points` (list of two-column matrices `x`, `y`
#'   for polygons, lines and points; `NULL` for plain boxes; for COCO the
#'   stored `bbox` gives the box even when a polygon is present) and
#'   `normalised`, and `image_tags` (Supervisely image tags joined by `;`,
#'   else `NA`).
#' @references Abedeen I, Rahman MA, Prottyasha FZ, et al. (2023).
#'   FracAtlas: a dataset for fracture classification, localization and
#'   segmentation of musculoskeletal radiographs. *Scientific Data* 10:521.
#'   \doi{10.1038/s41597-023-02432-4}
#'
#'   Nagy E, Janisch M, Hrzic F, Sorantin E, Tschauner S (2022). A
#'   pediatric wrist trauma X-ray dataset (GRAZPEDWRI-DX) for machine
#'   learning. *Scientific Data* 9:222. \doi{10.1038/s41597-022-01328-z}
#' @seealso [detection_metrics()] to compare predicted and annotated boxes.
#' @export
#' @examples
#' d <- tempfile()
#' dir.create(d)
#' writeLines("0 0.5 0.5 0.2 0.1", file.path(d, "img1.txt"))
#' read_annotations(d, format = "yolo", image_size = c(400, 300),
#'                  classes = "fracture")
#' unlink(d, recursive = TRUE)
read_annotations <- function(path, format = c("auto", "coco", "yolo", "voc",
                                              "vgg", "grazpedwri"),
                             image_size = NULL, image_dir = NULL,
                             classes = NULL, recursive = FALSE) {
  check_string(path)
  format <- rlang::arg_match(format)
  if (!file.exists(path)) {
    cli::cli_abort("Not found: {.path {path}}", class = "fracimagR_error_input")
  }
  files <- if (dir.exists(path)) {
    list.files(path, pattern = "\\.(json|txt|xml)$", full.names = TRUE,
               recursive = recursive, ignore.case = TRUE)
  } else {
    path
  }
  files <- files[!tolower(basename(files)) %in% c("classes.txt", "labels.txt")]
  if (!length(files)) {
    cli::cli_abort("No annotation files in {.path {path}}.",
                   class = "fracimagR_error_input")
  }
  if (format == "auto") format <- rg_guess_format(files)
  ext <- switch(format, coco = , vgg = , grazpedwri = "json", yolo = "txt",
                voc = "xml")
  files <- files[tolower(tools::file_ext(files)) == ext]
  if (!length(files)) {
    cli::cli_abort("No {.val {ext}} files for format {.val {format}} in {.path {path}}.",
                   class = "fracimagR_error_input")
  }
  if (format %in% c("coco", "vgg", "grazpedwri")) rg_need("jsonlite")
  if (format == "voc") rg_need("xml2")
  rows <- switch(format,
    coco = lapply(files, rg_read_coco),
    vgg = lapply(files, rg_read_vgg),
    grazpedwri = lapply(files, rg_read_supervisely,
                        shapes = rg_supervisely_shapes(dirname(files[1]))),
    voc = lapply(files, rg_read_voc),
    yolo = {
      if (is.null(classes)) classes <- rg_yolo_classes(dirname(files[1]))
      lapply(files, rg_read_yolo, image_size = image_size,
             image_dir = image_dir, classes = classes)
    }
  )
  rows <- rows[!vapply(rows, is.null, logical(1))]
  if (!length(rows)) return(rg_empty())
  do.call(rbind, rows)
}

rg_empty <- function() {
  tibble::tibble(image = character(), image_width = numeric(),
                 image_height = numeric(), class = character(),
                 geometry = character(), xmin = numeric(), ymin = numeric(),
                 xmax = numeric(), ymax = numeric(), points = list(),
                 normalised = logical(), image_tags = character())
}

# Build rows from a list of objects, each list(class, geometry, pts) where
# pts is a 2-column matrix (box: two corners).
rg_rows <- function(image, width, height, objs, normalised = FALSE) {
  if (!length(objs)) return(NULL)
  pts <- lapply(objs, function(o) {
    m <- matrix(as.numeric(o$pts), ncol = 2)
    colnames(m) <- c("x", "y")
    m
  })
  geom <- vapply(objs, function(o) o$geometry, "")
  # the stored box where the format has one (COCO), else the extent
  ext <- t(vapply(seq_along(objs), function(i) {
    objs[[i]]$box %||% c(min(pts[[i]][, 1]), min(pts[[i]][, 2]),
                         max(pts[[i]][, 1]), max(pts[[i]][, 2]))
  }, numeric(4)))
  tibble::tibble(
    image = image,
    image_width = as.numeric(width %||% NA_real_),
    image_height = as.numeric(height %||% NA_real_),
    class = vapply(objs, function(o) as.character(o$class %||% NA_character_), ""),
    geometry = geom,
    xmin = ext[, 1], ymin = ext[, 2], xmax = ext[, 3], ymax = ext[, 4],
    points = lapply(seq_along(pts), function(i) if (geom[i] == "box") NULL else pts[[i]]),
    normalised = normalised,
    image_tags = NA_character_
  )
}

rg_guess_format <- function(files) {
  ext <- tolower(tools::file_ext(files))
  if (any(ext == "xml")) return("voc")
  if (any(ext == "json")) {
    rg_need("jsonlite")
    j <- jsonlite::fromJSON(files[ext == "json"][1], simplifyVector = FALSE)
    if (all(c("images", "annotations") %in% names(j))) return("coco")
    if ("objects" %in% names(j)) return("grazpedwri")
    if (length(j) && is.list(j[[1]]) && "regions" %in% names(j[[1]])) return("vgg")
    cli::cli_abort("Cannot tell the JSON annotation format of {.path {files[1]}}; set {.arg format}.",
                   class = "fracimagR_error_input")
  }
  if (any(ext == "txt")) return("yolo")
  cli::cli_abort("Cannot tell the annotation format; set {.arg format}.",
                 class = "fracimagR_error_input")
}

rg_read_coco <- function(file) {
  j <- jsonlite::fromJSON(file, simplifyVector = FALSE)
  if (!all(c("images", "annotations") %in% names(j))) {
    cli::cli_abort("{.path {file}} is not a COCO file.", class = "fracimagR_error_input")
  }
  img_id <- vapply(j$images, function(i) as.character(i$id), "")
  cats <- j$categories %||% list()
  cat_name <- stats::setNames(vapply(cats, function(c) as.character(c$name), ""),
                              vapply(cats, function(c) as.character(c$id), ""))
  by_img <- split(j$annotations, vapply(j$annotations, function(a) as.character(a$image_id), ""))
  rows <- lapply(seq_along(j$images), function(k) {
    im <- j$images[[k]]
    anns <- by_img[[img_id[k]]]
    objs <- lapply(anns, function(a) {
      cl <- cat_name[as.character(a$category_id)]
      if (is.na(cl)) cl <- as.character(a$category_id)
      seg <- a$segmentation
      b <- as.numeric(unlist(a$bbox))
      box <- if (length(b) == 4L) c(b[1], b[2], b[1] + b[3], b[2] + b[4])
      if (is.list(seg) && length(seg) && length(unlist(seg[[1]])) >= 6) {
        p <- as.numeric(unlist(seg[[1]]))
        return(list(class = cl, geometry = "polygon", box = box,
                    pts = cbind(p[c(TRUE, FALSE)], p[c(FALSE, TRUE)])))
      }
      list(class = cl, geometry = "box",
           pts = rbind(box[1:2], box[3:4]))
    })
    rg_rows(im$file_name, im$width, im$height, objs)
  })
  do.call(rbind, rows[!vapply(rows, is.null, logical(1))])
}

rg_read_vgg <- function(file) {
  j <- jsonlite::fromJSON(file, simplifyVector = FALSE)
  if (!is.null(j[["_via_img_metadata"]])) j <- j[["_via_img_metadata"]]
  rows <- lapply(j, function(e) {
    regions <- e$regions
    objs <- lapply(regions, function(r) {
      sa <- r$shape_attributes
      ra <- r$region_attributes
      cl <- if (length(ra)) as.character(unlist(ra)[1]) else NA_character_
      if (identical(sa$name, "rect")) {
        x <- sa$x; y <- sa$y
        return(list(class = cl, geometry = "box",
                    pts = rbind(c(x, y), c(x + sa$width, y + sa$height))))
      }
      if (sa$name %in% c("polygon", "polyline")) {
        return(list(class = cl, geometry = if (sa$name == "polygon") "polygon" else "line",
                    pts = cbind(as.numeric(unlist(sa$all_points_x)),
                                as.numeric(unlist(sa$all_points_y)))))
      }
      if (identical(sa$name, "point")) {
        return(list(class = cl, geometry = "point", pts = cbind(sa$cx, sa$cy)))
      }
      NULL
    })
    objs <- objs[!vapply(objs, is.null, logical(1))]
    rg_rows(e$filename, NA_real_, NA_real_, objs)
  })
  do.call(rbind, rows[!vapply(rows, is.null, logical(1))])
}

rg_read_supervisely <- function(file, shapes = NULL) {
  j <- jsonlite::fromJSON(file, simplifyVector = FALSE)
  if (is.null(j$objects)) return(NULL)
  objs <- lapply(j$objects, function(o) {
    ext <- o$points$exterior
    if (!length(ext)) return(NULL)
    pts <- t(vapply(ext, function(p) as.numeric(unlist(p))[1:2], numeric(2)))
    type <- o$geometryType %||% unname(shapes[o$classTitle]) %||% NA_character_
    if (is.na(type)) type <- if (nrow(pts) == 2L) "rectangle" else "polygon"
    g <- switch(type, rectangle = "box", polygon = "polygon", line = "line",
                point = "point", type)
    list(class = o$classTitle, geometry = g, pts = pts)
  })
  objs <- objs[!vapply(objs, is.null, logical(1))]
  image <- sub("\\.json$", "", basename(file), ignore.case = TRUE)
  out <- rg_rows(image, j$size$width, j$size$height, objs)
  if (!is.null(out)) out$image_tags <- rg_tags(j$tags)
  out
}

# Image tags of a Supervisely file as "name=value" strings joined by ";".
rg_tags <- function(tags) {
  if (!length(tags)) return(NA_character_)
  paste(vapply(tags, function(t) {
    if (is.list(t)) {
      if (is.null(t$value)) as.character(t$name) else paste0(t$name, "=", t$value)
    } else {
      as.character(t)
    }
  }, ""), collapse = ";")
}

# Class shapes from a Supervisely project meta.json in the folder of the
# annotations or up to three levels above it.
rg_supervisely_shapes <- function(dir) {
  for (k in 0:3) {
    f <- file.path(dir, "meta.json")
    if (file.exists(f)) {
      m <- jsonlite::fromJSON(f, simplifyVector = FALSE)
      if (length(m$classes)) {
        return(stats::setNames(vapply(m$classes, function(c) as.character(c$shape), ""),
                               vapply(m$classes, function(c) as.character(c$title), "")))
      }
    }
    dir <- dirname(dir)
  }
  NULL
}

# YOLO class names from classes.txt, or the names list of a meta.yaml or
# data.yaml, in the label folder or the folder above it.
rg_yolo_classes <- function(dir) {
  for (d in c(dir, dirname(dir))) {
    for (ct in file.path(d, c("classes.txt", "labels.txt"))) {
      if (file.exists(ct)) {
        v <- trimws(readLines(ct, warn = FALSE))
        return(v[nzchar(v)])
      }
    }
    for (y in file.path(d, c("meta.yaml", "data.yaml"))) {
      if (!file.exists(y)) next
      l <- readLines(y, warn = FALSE)
      i <- grep("^names\\s*:", l)
      if (!length(i)) next
      inline <- trimws(sub("^names\\s*:", "", l[i[1]]))
      if (nzchar(inline)) {
        v <- strsplit(gsub("[][]", "", inline), ",")[[1]]
        return(trimws(gsub("[\"']", "", v)))
      }
      rest <- l[-seq_len(i[1])]
      items <- character()
      for (r in rest) {
        if (!grepl("^\\s*-\\s*", r)) break
        items <- c(items, trimws(gsub("[\"']", "", sub("^\\s*-\\s*", "", r))))
      }
      if (length(items)) return(items)
    }
  }
  NULL
}

rg_read_voc <- function(file) {
  x <- xml2::read_xml(file)
  txt <- function(node, p) trimws(xml2::xml_text(xml2::xml_find_first(node, p)))
  image <- txt(x, "./filename")
  w <- as.numeric(txt(x, "./size/width"))
  h <- as.numeric(txt(x, "./size/height"))
  objs <- lapply(xml2::xml_find_all(x, "./object"), function(o) {
    num <- function(p) as.numeric(txt(o, p))
    list(class = txt(o, "./name"), geometry = "box",
         pts = rbind(c(num("./bndbox/xmin"), num("./bndbox/ymin")),
                     c(num("./bndbox/xmax"), num("./bndbox/ymax"))))
  })
  rg_rows(image, w, h, objs)
}

rg_read_yolo <- function(file, image_size, image_dir, classes) {
  stem <- tools::file_path_sans_ext(basename(file))
  lines <- trimws(readLines(file, warn = FALSE))
  lines <- lines[nzchar(lines)]
  wh <- rg_yolo_size(stem, image_size, image_dir)
  image <- attr(wh, "image") %||% stem
  if (!length(lines)) return(NULL)
  norm <- anyNA(wh)
  sx <- if (norm) 1 else wh[1]
  sy <- if (norm) 1 else wh[2]
  objs <- lapply(strsplit(lines, "\\s+"), function(v) {
    v <- as.numeric(v)
    id <- v[1]
    cl <- if (!is.null(classes) && id + 1 <= length(classes)) classes[id + 1] else as.character(id)
    p <- v[-1]
    if (length(p) == 4L || length(p) == 5L) {
      cx <- p[1] * sx; cy <- p[2] * sy; bw <- p[3] * sx; bh <- p[4] * sy
      return(list(class = cl, geometry = "box",
                  pts = rbind(c(cx - bw / 2, cy - bh / 2), c(cx + bw / 2, cy + bh / 2))))
    }
    list(class = cl, geometry = "polygon",
         pts = cbind(p[c(TRUE, FALSE)] * sx, p[c(FALSE, TRUE)] * sy))
  })
  rg_rows(image, wh[1], wh[2], objs, normalised = norm)
}

rg_yolo_size <- function(stem, image_size, image_dir) {
  if (is.numeric(image_size) && length(image_size) == 2L) {
    return(as.numeric(image_size))
  }
  if (is.data.frame(image_size)) {
    i <- match(stem, tools::file_path_sans_ext(basename(image_size$image)))
    if (!is.na(i)) {
      out <- c(image_size$width[i], image_size$height[i])
      attr(out, "image") <- basename(image_size$image[i])
      return(out)
    }
    return(c(NA_real_, NA_real_))
  }
  if (!is.null(image_dir)) {
    cand <- list.files(image_dir, pattern = paste0("^", gsub("([.()\\[\\]+^$])", "\\\\\\1", stem),
                                                   "\\.(png|jpe?g)$"),
                       full.names = TRUE, ignore.case = TRUE)
    if (length(cand)) {
      d <- dim(read_radiograph(cand[1])$data)
      out <- c(d[2], d[1])
      attr(out, "image") <- basename(cand[1])
      return(out)
    }
  }
  c(NA_real_, NA_real_)
}

#' Detection Metrics for Boxes
#'
#' Compares predicted boxes (e.g. from a fracture detector, see
#' [yolo_detect()]) with annotated boxes. Within each image (and class),
#' predictions are taken in order of decreasing score and each is matched
#' to the unmatched annotated box with which it has the highest
#' intersection over union (IoU), if that IoU is at least `iou`; a match
#' is a true positive, anything else a false positive, and unmatched
#' annotations are false negatives (the matching of the PASCAL VOC
#' challenge). Average precision (AP) is the area under the
#' precision-recall curve with all-point interpolation: precision is made
#' monotonically decreasing and summed over every change in recall.
#'
#' `box_iou()` gives the IoU matrix of two sets of boxes.
#'
#' @param pred Data frame with `image`, `xmin`, `ymin`, `xmax`, `ymax`,
#'   `score` and optionally `class`.
#' @param truth Data frame with `image`, `xmin`, `ymin`, `xmax`, `ymax`
#'   and optionally `class`, e.g. from [read_annotations()].
#' @param iou Numeric. IoU threshold for a match. Default 0.5.
#' @param by_class Logical. Match and summarise per class (when both
#'   tables have `class`). Default `TRUE`.
#' @param a,b Data frames or matrices with `xmin`, `ymin`, `xmax`, `ymax`.
#' @return `detection_metrics()`: a tibble with one row per class (or
#'   `"all"`): `class`, `n_truth`, `n_pred`, `tp`, `fp`, `fn`,
#'   `precision`, `recall` (at all predictions) and `ap`; attribute
#'   `per_image` holds `tp`, `fp` and `fn` per image and class.
#'   `box_iou()`: a numeric matrix, rows `a`, columns `b`.
#' @references Everingham M, Van Gool L, Williams CKI, Winn J, Zisserman A
#'   (2010). The PASCAL Visual Object Classes (VOC) challenge.
#'   *International Journal of Computer Vision* 88(2):303-338.
#'   \doi{10.1007/s11263-009-0275-4}
#' @export
#' @examples
#' truth <- data.frame(image = c("a", "a", "b"), xmin = c(10, 50, 5),
#'                     ymin = c(10, 50, 5), xmax = c(30, 80, 25),
#'                     ymax = c(30, 80, 25))
#' pred <- data.frame(image = c("a", "a", "b", "b"),
#'                    xmin = c(11, 100, 6, 40), ymin = c(9, 100, 5, 40),
#'                    xmax = c(31, 120, 24, 60), ymax = c(31, 120, 26, 60),
#'                    score = c(0.9, 0.8, 0.7, 0.2))
#' detection_metrics(pred, truth)
#' box_iou(truth, pred)
detection_metrics <- function(pred, truth, iou = 0.5, by_class = TRUE) {
  box_cols <- c("image", "xmin", "ymin", "xmax", "ymax")
  if (!is.data.frame(pred) || !all(c(box_cols, "score") %in% names(pred))) {
    cli::cli_abort("{.arg pred} needs columns {.field {c(box_cols, 'score')}}.",
                   class = "fracimagR_error_input")
  }
  if (!is.data.frame(truth) || !all(box_cols %in% names(truth))) {
    cli::cli_abort("{.arg truth} needs columns {.field {box_cols}}.",
                   class = "fracimagR_error_input")
  }
  if (!is.numeric(iou) || length(iou) != 1L || !is.finite(iou) || iou <= 0 || iou > 1) {
    cli::cli_abort("{.arg iou} must be one number in (0, 1].",
                   class = "fracimagR_error_input")
  }
  use_class <- isTRUE(by_class) && "class" %in% names(pred) && "class" %in% names(truth)
  pc <- if (use_class) as.character(pred$class) else rep("all", nrow(pred))
  tc <- if (use_class) as.character(truth$class) else rep("all", nrow(truth))
  pimg <- as.character(pred$image)
  timg <- as.character(truth$image)
  classes <- sort(unique(c(pc, tc)))
  per_image <- list()
  summary <- lapply(classes, function(cl) {
    p <- pred[pc == cl, , drop = FALSE]
    pi <- pimg[pc == cl]
    t <- truth[tc == cl, , drop = FALSE]
    ti <- timg[tc == cl]
    o <- order(-p$score)
    p <- p[o, , drop = FALSE]
    pi <- pi[o]
    hit <- logical(nrow(p))
    for (im in unique(c(pi, ti))) {
      pr <- which(pi == im)
      tr <- which(ti == im)
      used <- logical(length(tr))
      if (length(pr) && length(tr)) {
        m <- box_iou(p[pr, , drop = FALSE], t[tr, , drop = FALSE])
        for (r in seq_along(pr)) {
          cand <- m[r, ]
          cand[used] <- -1
          j <- which.max(cand)
          if (length(j) && cand[j] >= iou) {
            hit[pr[r]] <- TRUE
            used[j] <- TRUE
          }
        }
      }
      per_image[[length(per_image) + 1L]] <<- tibble::tibble(
        image = im, class = cl, tp = sum(used), fp = length(pr) - sum(used),
        fn = length(tr) - sum(used))
    }
    n_t <- nrow(t)
    tp <- cumsum(hit)
    fp <- cumsum(!hit)
    rec <- if (n_t > 0) tp / n_t else rep(NA_real_, length(tp))
    prec <- tp / pmax(tp + fp, 1)
    tibble::tibble(
      class = cl, n_truth = n_t, n_pred = nrow(p), tp = sum(hit),
      fp = sum(!hit), fn = n_t - sum(hit),
      precision = if (nrow(p)) sum(hit) / nrow(p) else NA_real_,
      recall = if (n_t) sum(hit) / n_t else NA_real_,
      ap = rg_ap(rec, prec, n_t)
    )
  })
  out <- do.call(rbind, summary)
  attr(out, "per_image") <- do.call(rbind, per_image)
  out
}

# All-point interpolated average precision.
rg_ap <- function(rec, prec, n_truth) {
  if (n_truth == 0) return(NA_real_)
  if (!length(rec)) return(0)
  mrec <- c(0, rec, 1)
  mpre <- c(0, prec, 0)
  for (i in rev(seq_len(length(mpre) - 1L))) mpre[i] <- max(mpre[i], mpre[i + 1L])
  i <- which(mrec[-1] != mrec[-length(mrec)]) + 1L
  sum((mrec[i] - mrec[i - 1L]) * mpre[i])
}

#' @rdname detection_metrics
#' @export
box_iou <- function(a, b) {
  cols <- c("xmin", "ymin", "xmax", "ymax")
  get <- function(x, arg) {
    if (is.matrix(x) && is.null(colnames(x)) && ncol(x) == 4L) colnames(x) <- cols
    if (!all(cols %in% colnames(x))) {
      cli::cli_abort("{.arg {arg}} needs columns {.field {cols}}.",
                     class = "fracimagR_error_input")
    }
    m <- as.matrix(as.data.frame(x)[, cols])
    storage.mode(m) <- "double"
    m
  }
  a <- get(a, "a")
  b <- get(b, "b")
  iw <- pmax(0, outer(a[, 3], b[, 3], pmin) - outer(a[, 1], b[, 1], pmax))
  ih <- pmax(0, outer(a[, 4], b[, 4], pmin) - outer(a[, 2], b[, 2], pmax))
  inter <- iw * ih
  area <- function(m) (m[, 3] - m[, 1]) * (m[, 4] - m[, 2])
  u <- outer(area(a), area(b), `+`) - inter
  out <- ifelse(u > 0, inter / u, 0)
  matrix(out, nrow(a), nrow(b))
}
