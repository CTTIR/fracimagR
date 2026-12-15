# The fracimagR logo: a CTTIR v5 hex drawn entirely in R with the shared CTTIR
# renderer in R/ (primitives, palette, tokens). Family `clinical` (Okabe-Ito
# #D55E00), shared with scimagR and pressR; the silhouette tells them apart.
# Motif: a long bone with a displaced oblique shaft fracture; the distal
# fragment in the accent colour.
#
#   Rscript tools/branding/render.R /path/to/review   # review copy
#   Rscript tools/branding/render.R --apply           # update man/figures
#
# Requires the installed JetBrains Mono ExtraBold for the name: the supplied
# v5 names are heavier than the bundled SemiBold cut, and ExtraBold is the
# closest measured match.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !nzchar(args)) stop("Supply an output directory or --apply.")
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
branding <- dirname(normalizePath(script, mustWork = TRUE))
repository <- dirname(dirname(branding))
Sys.setenv(CTTIR_FONTCONFIG = "off")
source(file.path(branding, "R", "cttir_hex.R"))
if (!capabilities("cairo")) stop("Cairo graphics are required.")

installed <- systemfonts::system_fonts()
if (!any(installed$family == "JetBrains Mono" & installed$style == "ExtraBold")) {
  stop("Install JetBrains Mono ExtraBold.")
}
name_font <- "JetBrains Mono ExtraBold"
cttir_name <- function(name, y = .049, max_width = .90, size = 34, colour = "#212121",
                       font = name_font) {
  repeat {
    g <- grid::textGrob(name, gp = grid::gpar(fontfamily = name_font, fontsize = size))
    if (grid::convertWidth(grid::grobWidth(g), "npc", valueOnly = TRUE) <= max_width ||
        size <= 12) break
    size <- size - .25
  }
  grid::grid.text(name, .5, y, gp = grid::gpar(fontfamily = name_font, fontsize = size,
                                               col = colour))
  invisible(size)
}

fracimagR_motif <- function(s, small = FALSE) {
  g <- cttir_primitives(s, small)
  a <- s$mid; p <- s$paper
  # A long bone broken obliquely in the middle of its shaft: the proximal
  # part in the light bone colour, the distal fragment in the accent colour,
  # shifted sideways and slightly angulated (a displaced shaft fracture).
  cx <- .50; cy <- .49
  th <- 50 * pi / 180
  to_xy <- function(t, w, rot = 0, dt = 0, dw = 0) {
    tt <- t * cos(rot) - w * sin(rot) + dt
    ww <- t * sin(rot) + w * cos(rot) + dw
    list(x = cx + tt * cos(th) - ww * sin(th), y = cy + tt * sin(th) + ww * cos(th))
  }
  hw <- if (small) .085 else .068     # half width of the shaft
  len <- if (small) .25 else .27      # centre of the end knobs along the axis
  cw <- hw * .72                      # knob centres either side of the axis
  r <- hw * 1.22                      # knob radius
  # Outline of one bone end: from the +hw side round two knobs to the -hw side.
  end_outline <- function(sign) {
    u1 <- seq(pi - asin((hw - cw) / r), -asin(cw / r), length.out = 40)
    u2 <- seq(asin(cw / r), -pi + asin((hw - cw) / r), length.out = 40)
    t <- c(len + r * cos(u1), len + r * cos(u2))
    w <- c(cw + r * sin(u1), -cw + r * sin(u2))
    list(t = sign * t, w = w)
  }
  # Oblique, slightly jagged fracture line across the shaft.
  m <- if (small) 4L else 7L
  w_line <- seq(-hw, hw, length.out = m)
  t_line <- .06 * w_line / hw + c(0, rep(c(.013, -.013), length.out = m - 2L), 0)
  piece <- function(sign, fill, rot = 0, dt = 0, dw = 0) {
    e <- end_outline(sign)
    q <- to_xy(c(t_line, e$t), c(w_line, e$w), rot, dt, dw)
    g$P(q$x, q$y, fill, shadow = TRUE)
  }
  piece(1, p)
  piece(-1, a, rot = -9 * pi / 180, dt = -.045, dw = if (small) .075 else .06)
}
v5_motif <- cttir_motif
cttir_motif <- function(name, s, small = FALSE) {
  if (name == "fracimagR") fracimagR_motif(s, small) else v5_motif(name, s, small)
}

output <- if (identical(args, "--apply")) tempfile("fracimagR-logo-") else args
dir.create(output, recursive = TRUE, showWarnings = FALSE)
font <- cttir_token("type", "brand_font")
for (mode in c("light", "dark", "mono")) for (layout in c("hex", "lockup")) {
  stem <- paste0(layout, if (mode == "light") "" else paste0("-", mode))
  d <- cttir_dimensions(layout)
  draw <- function() cttir_draw("fracimagR", "clinical", mode, layout)
  cttir_device(function() grDevices::svg(file.path(output, paste0(stem, ".svg")),
    width = d$width, height = d$height, bg = "transparent", family = font), draw)
  cttir_device(function() grDevices::png(file.path(output, paste0(stem, ".png")),
    width = 1600L, height = 1848L, res = 1600 / d$width, bg = "transparent",
    type = "cairo", antialias = "gray"), draw)
  cttir_device(function() grDevices::cairo_pdf(file.path(output, paste0(stem, ".pdf")),
    width = d$width, height = d$height, bg = "transparent", family = font), draw)
}
for (px in c(16L, 32L, 48L, 64L, 96L, 128L, 180L, 192L, 256L, 512L)) {
  cttir_device(function() grDevices::png(file.path(output, paste0("icon-", px, ".png")),
    width = px, height = px, res = px / 6, bg = "transparent", type = "cairo",
    antialias = "gray"), function() {
      grid::grid.newpage()
      grid::pushViewport(grid::viewport(width = sqrt(3) / 2, height = 1))
      cttir_draw("fracimagR", "clinical", mode = "dark", layout = "hex", small = TRUE,
                 newpage = FALSE)
      grid::popViewport()
    })
}

# favicon.ico with PNG frames, as in the other CTTIR packages.
ico_sizes <- c(16L, 32L, 48L, 256L)
ico_images <- lapply(ico_sizes, function(size) {
  path <- file.path(output, paste0("icon-", size, ".png"))
  readBin(path, "raw", n = file.info(path)$size)
})
con <- file(file.path(output, "favicon.ico"), "wb")
writeBin(as.integer(c(0, 1, length(ico_images))), con, size = 2L, endian = "little")
offset <- 6L + 16L * length(ico_images)
for (i in seq_along(ico_images)) {
  size <- if (ico_sizes[i] == 256L) 0L else ico_sizes[i]
  writeBin(as.raw(c(size, size, 0, 0)), con)
  writeBin(as.integer(c(1, 32)), con, size = 2L, endian = "little")
  writeBin(as.integer(c(length(ico_images[[i]]), offset)), con, size = 4L, endian = "little")
  offset <- offset + length(ico_images[[i]])
}
for (raw in ico_images) writeBin(raw, con)
close(con)

if (identical(args, "--apply")) {
  map <- utils::read.csv(file.path(branding, "assets.csv"), stringsAsFactors = FALSE)
  targets <- stats::setNames(map$destination, map$rendered)
  for (d in unique(dirname(map$destination))) {
    dir.create(file.path(repository, d), recursive = TRUE, showWarnings = FALSE)
  }
  for (i in seq_along(targets)) {
    if (!file.copy(file.path(output, names(targets)[i]), file.path(repository, targets[[i]]),
                   overwrite = TRUE)) stop("Could not update ", targets[[i]])
  }
  unlink(output, recursive = TRUE)
  message("Updated the fracimagR logo, icons and favicons.")
} else message("fracimagR logo rendered into ", normalizePath(output))
