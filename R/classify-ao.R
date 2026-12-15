#' Parse, Validate and Describe AO/OTA Fracture Codes
#'
#' Splits fracture codes of the AO/OTA Fracture and Dislocation
#' Classification Compendium 2018 (Meinberg et al. 2018) into their parts
#' and checks them against the grammar of the code.
#'
#' Three forms are recognised (column `format`):
#'
#' - `"2018"`: bone and segment, optional bone letter for the forearm
#'   (`2R` radius, `2U` ulna), type letter, group, optional diaphyseal
#'   location letter, optional subgroup after a dot, qualifiers as lower-case
#'   letters in parentheses and universal modifiers in square brackets, e.g.
#'   `2R3A2.1`, `42A1b`, `31B2.1(a)[2]`.
#' - `"legacy"`: the earlier form with a hyphen between location and type,
#'   e.g. `23-A2.1` (distal radius and ulna together), as used before 2018
#'   and in many registries.
#' - `"pediatric"`: codes in the form of the AO Pediatric Comprehensive
#'   Classification of Long Bone Fractures (Slongo et al. 2006, 2007), e.g.
#'   `23r-M/2.1`, `22u-D/4.1`, `23-E/2.1`: bone, segment, optional lower-case
#'   bone letter, the child region (`E` epiphysis, `M` metaphysis, `D`
#'   diaphysis), the child pattern number after the slash and a severity
#'   digit after the dot. Only the grammar and the region letters are
#'   decoded; the meanings of the pattern numbers are not tabulated because
#'   the original publications could not be checked. Data sets of children
#'   (e.g. GRAZPEDWRI-DX) describe such codes as "AO/OTA 2018"; treat the
#'   format column, not the label of the data set, as authoritative.
#'
#' The code tables shipped in `inst/extdata/ao/` are written for this package
#' and hold only names of bones and segments and the generic meanings of
#' the types A, B and C: for end segments (extra-articular, partial
#' articular, complete articular), for diaphyses (simple, wedge,
#' multifragmentary) and for the pelvic ring 61 (posterior arch intact,
#' incompletely or completely disrupted). Segments whose types have
#' segment-specific definitions (proximal humerus 11, proximal femur 31,
#' malleolar segment 44, acetabulum 62) and the special bone codes (14
#' scapula, 15 clavicle, 34 patella, 7x hand, 8x foot including 81 talus and
#' 82 calcaneus, 5 spine, 9 craniomaxillofacial) are parsed but their types
#' are not described; consult the compendium. Hand and foot codes may carry
#' dotted ray and segment numbers before the type (e.g. `77.1.1A`). The universal modifiers 1
#' (non-displaced), 2 (displaced) and 3 (impacted) are described; other
#' modifier numbers are kept but not described. No text or figure of the
#' compendium is reproduced.
#'
#' Groups and subgroups must be 1 to 3. Lower-case and upper-case input is
#' accepted (`2r3a2.1` reads as `2R3A2.1`; pediatric bone letters stay
#' lower-case). A field that holds several codes (separated by `;`, `|`,
#' `+`, `&`, commas outside brackets or white space) gives one row per code;
#' column `id` points back to the element of `x`.
#'
#' @param x Character vector of codes. `NA` and empty strings give a row
#'   with `valid = NA`.
#' @param split Logical. Split fields holding several codes. Default `TRUE`.
#' @return `ao_parse()`: a tibble with one row per code: `id`, `input`,
#'   `code` (normalised), `format`, `valid`, `bone`, `bone_name`,
#'   `segment`, `segment_name`, `type`, `type_meaning`, `group`,
#'   `subgroup`, `location` (diaphyseal location letter), `child_region`,
#'   `child_pattern`, `severity`, `qualifiers`, `modifiers` (both as
#'   comma-separated text) and `message` (why a code is invalid, or what is
#'   not tabulated). `ao_validate()`: logical, one per element of `x`,
#'   `TRUE` when every code in it is valid. `ao_describe()`: character, one
#'   per element of `x`.
#' @references Meinberg EG, Agel J, Roberts CS, Karam MD, Kellam JF (2018).
#'   Fracture and Dislocation Classification Compendium-2018. *Journal of
#'   Orthopaedic Trauma* 32(Suppl 1):S1-S170.
#'   \doi{10.1097/BOT.0000000000001063}
#'
#'   Slongo T, Audige L, et al. (2006, 2007). The AO Pediatric Comprehensive
#'   Classification of Long Bone Fractures (cited for the grammar of the
#'   pediatric codes; the originals could not be checked for this package).
#' @export
#' @examples
#' ao_parse(c("2R3A2.1", "31B2.1(a)[2]", "42A1b", "23-A2.1", "23r-M/2.1"))
#' ao_validate(c("2R3A2.1", "2R3D2.1", NA))
#' ao_describe(c("2R3C1.2", "61B1", "23r-E/2.1"))
#' # several codes in one field
#' ao_parse("23r-M/2.1; 23u-M/2.1")[, c("id", "code", "bone_name")]
ao_parse <- function(x, split = TRUE) {
  if (is.factor(x)) x <- as.character(x)
  if (is.logical(x) && all(is.na(x))) x <- as.character(x)
  if (!is.character(x)) {
    cli::cli_abort("{.arg x} must be a character vector of codes.",
                   class = "fracimagR_error_input")
  }
  if (!is.logical(split) || length(split) != 1L || is.na(split)) {
    cli::cli_abort("{.arg split} must be TRUE or FALSE.",
                   class = "fracimagR_error_input")
  }
  pieces <- lapply(x, function(s) {
    if (is.na(s) || !nzchar(trimws(s))) return(NA_character_)
    if (split) cls_ao_split(s) else trimws(s)
  })
  ids <- rep(seq_along(x), lengths(pieces))
  codes <- unlist(pieces, use.names = FALSE)
  # parse each distinct code once; registries repeat a few codes many times
  uniq <- unique(codes)
  rows <- dplyr::bind_rows(lapply(uniq, cls_ao_parse_one))
  if (!nrow(rows)) rows <- cls_ao_row(NA_character_)[0, ]
  out <- rows[match(codes, uniq), ]
  tibble::add_column(out, id = ids, .before = 1)
}

#' @rdname ao_parse
#' @export
ao_validate <- function(x) {
  p <- ao_parse(x)
  out <- rep(NA, length(x))
  if (!nrow(p)) return(out)
  agg <- tapply(p$valid, p$id, function(v) if (all(is.na(v))) NA else all(v, na.rm = FALSE))
  out[as.integer(names(agg))] <- as.logical(agg)
  out
}

#' @rdname ao_parse
#' @export
ao_describe <- function(x) {
  p <- ao_parse(x)
  out <- rep(NA_character_, length(x))
  if (!nrow(p)) return(out)
  desc <- vapply(seq_len(nrow(p)), function(i) cls_ao_text(p[i, ]), character(1))
  agg <- tapply(desc, p$id, function(v) if (all(is.na(v))) NA_character_ else paste(v, collapse = "; "))
  out[as.integer(names(agg))] <- as.character(agg)
  out
}

# Internal ----------------------------------------------------------------

cls_ao_env <- new.env(parent = emptyenv())

cls_ao_table <- function(name) {
  if (is.null(cls_ao_env[[name]])) {
    f <- system.file("extdata", "ao", paste0(name, ".csv"),
                     package = "fracimagR", mustWork = TRUE)
    cls_ao_env[[name]] <- utils::read.csv(f, stringsAsFactors = FALSE,
                                          colClasses = "character")
  }
  cls_ao_env[[name]]
}

# Split a field holding several codes at separators outside brackets.
cls_ao_split <- function(s) {
  ch <- strsplit(s, "")[[1]]
  depth <- 0L
  cur <- character()
  out <- character()
  for (c in ch) {
    if (c %in% c("(", "[")) depth <- depth + 1L
    if (c %in% c(")", "]")) depth <- max(0L, depth - 1L)
    if (depth == 0L && grepl("[;|+&,[:space:]]", c)) {
      out <- c(out, paste(cur, collapse = ""))
      cur <- character()
    } else {
      cur <- c(cur, c)
    }
  }
  out <- c(out, paste(cur, collapse = ""))
  out <- out[nzchar(out)]
  if (!length(out)) NA_character_ else out
}

cls_ao_row <- function(input) {
  tibble::tibble(
    input = input, code = NA_character_, format = NA_character_,
    valid = if (is.na(input)) NA else FALSE,
    bone = NA_character_, bone_name = NA_character_,
    segment = NA_integer_, segment_name = NA_character_,
    type = NA_character_, type_meaning = NA_character_,
    group = NA_integer_, subgroup = NA_integer_, location = NA_character_,
    child_region = NA_character_, child_pattern = NA_integer_,
    severity = NA_integer_, qualifiers = NA_character_,
    modifiers = NA_character_, message = NA_character_
  )
}

cls_ao_parse_one <- function(s) {
  row <- cls_ao_row(s)
  if (is.na(s)) return(row)
  s0 <- gsub("[[:space:]]", "", s)
  # universal modifiers [..] and qualifiers (..) at the end
  mods <- regmatches(s0, gregexpr("\\[[^]]*\\]", s0))[[1]]
  s1 <- gsub("\\[[^]]*\\]", "", s0)
  quals <- regmatches(s1, gregexpr("\\([^)]*\\)", s1))[[1]]
  core <- gsub("\\([^)]*\\)", "", s1)
  mod_v <- unlist(strsplit(gsub("[][]", "", mods), "[,;]"))
  qual_v <- unlist(strsplit(gsub("[()]", "", quals), "[,;]"))
  mod_v <- mod_v[nzchar(mod_v)]
  qual_v <- qual_v[nzchar(qual_v)]
  notes <- character()
  bad <- function(msg) {
    row$valid <- FALSE
    row$message <- msg
    row
  }
  if (length(qual_v) && !all(grepl("^[a-z][0-9]?$", qual_v))) {
    return(bad("qualifiers must be lower-case letters in parentheses"))
  }
  if (length(mod_v) && !all(grepl("^[0-9]{1,2}[a-z]?$", mod_v))) {
    return(bad("universal modifiers must be numbers in square brackets"))
  }

  ped <- regmatches(core, regexec("^([1-9])([1-4])([rRuUtTfF]?)-([EMDemd])/([0-9]{1,2})(\\.([1-9]))?$", core))[[1]]
  leg <- regmatches(core, regexec("^([1-9])([1-9])-([A-Ca-c])([1-9])?(\\.([1-9]))?$", core))[[1]]
  new <- regmatches(core, regexec("^([1-9])([RrUuFf]?)([1-9])(\\.[1-3])?([A-Ca-c])?([1-9])?([a-z])?(\\.([1-9]))?$", core))[[1]]

  hf <- regmatches(core, regexec("^([78][1-9])((\\.[1-9]){1,2})([A-Ca-c])([1-9])?(\\.([1-9]))?$", core))[[1]]

  if (length(hf)) {
    # hand and foot bones with ray and segment numbers, e.g. 77.1.1A
    row$format <- "2018"
    tab <- cls_ao_table("bones")
    two <- hf[2]
    row$bone <- two
    row$bone_name <- if (two %in% tab$code) tab$name[tab$code == two] else
      tab$name[tab$code == substr(two, 1, 1)]
    row$type <- toupper(hf[5])
    row$group <- if (nzchar(hf[6])) as.integer(hf[6]) else NA_integer_
    row$subgroup <- if (nzchar(hf[8])) as.integer(hf[8]) else NA_integer_
    row$code <- paste0(two, hf[3], row$type,
                       if (!is.na(row$group)) row$group,
                       if (!is.na(row$subgroup)) paste0(".", row$subgroup))
    notes <- c(notes, "hand and foot ray and segment numbers are not tabulated")
  } else if (length(ped)) {
    row$format <- "pediatric"
    bone <- ped[2]
    seg <- as.integer(ped[3])
    letter <- tolower(ped[4])
    row$bone <- paste0(bone, letter)
    row$bone_name <- cls_ao_bone_name(bone, letter)
    row$segment <- seg
    row$segment_name <- cls_ao_segment_name(bone, seg, row$bone_name)
    row$child_region <- toupper(ped[5])
    row$child_pattern <- as.integer(ped[6])
    row$severity <- if (nzchar(ped[8])) as.integer(ped[8]) else NA_integer_
    row$code <- paste0(bone, seg, letter, "-", row$child_region, "/",
                       row$child_pattern,
                       if (!is.na(row$severity)) paste0(".", row$severity))
    if (!bone %in% c("1", "2", "3", "4") || seg > 3L) {
      return(bad("pediatric codes cover the long bones 1-4, segments 1-3"))
    }
    if (nzchar(letter) && !(bone == "2" && letter %in% c("r", "u")) &&
        !(bone == "4" && letter %in% c("t", "f"))) {
      return(bad(sprintf("bone letter %s is not used for bone %s", letter, bone)))
    }
    notes <- c(notes, "pediatric pattern numbers are not tabulated")
  } else if (length(leg)) {
    row$format <- "legacy"
    bone <- leg[2]
    seg <- as.integer(leg[3])
    row$bone <- bone
    row$type <- toupper(leg[4])
    row$group <- if (nzchar(leg[5])) as.integer(leg[5]) else NA_integer_
    row$subgroup <- if (nzchar(leg[7])) as.integer(leg[7]) else NA_integer_
    row$code <- paste0(bone, seg, "-", row$type,
                       if (!is.na(row$group)) row$group,
                       if (!is.na(row$subgroup)) paste0(".", row$subgroup))
    loc <- cls_ao_location(bone, "", seg)
    if (!is.null(loc$error)) return(bad(loc$error))
    row$bone <- loc$bone
    row$bone_name <- loc$bone_name
    row$segment <- loc$segment
    row$segment_name <- loc$segment_name
    notes <- c(notes, loc$note)
  } else if (length(new)) {
    row$format <- "2018"
    bone <- new[2]
    letter <- toupper(new[3])
    seg <- as.integer(new[4])
    clav <- new[5]
    if (!nzchar(new[6])) {
      return(bad("no fracture type letter (A, B or C)"))
    }
    row$type <- toupper(new[6])
    row$group <- if (nzchar(new[7])) as.integer(new[7]) else NA_integer_
    row$location <- if (nzchar(new[8])) new[8] else NA_character_
    row$subgroup <- if (nzchar(new[10])) as.integer(new[10]) else NA_integer_
    loc <- cls_ao_location(bone, letter, seg, clav)
    if (!is.null(loc$error)) return(bad(loc$error))
    row$bone <- loc$bone
    row$bone_name <- loc$bone_name
    row$segment <- loc$segment
    row$segment_name <- loc$segment_name
    notes <- c(notes, loc$note)
    row$code <- paste0(loc$code, row$type,
                       if (!is.na(row$group)) row$group,
                       if (!is.na(row$location)) row$location,
                       if (!is.na(row$subgroup)) paste0(".", row$subgroup))
    if (!is.na(row$location) && !identical(loc$class, "diaphysis")) {
      return(bad("location letters are used for diaphyseal segments only"))
    }
    if (!is.na(row$location) && !row$location %in% letters[1:3]) {
      notes <- c(notes, "location letter not checked")
    }
  } else {
    return(bad("not an AO/OTA code (2018, legacy or pediatric form)"))
  }

  if (!is.na(row$group) && !row$group %in% 1:3) {
    return(bad("groups run from 1 to 3"))
  }
  if (!is.na(row$subgroup) && !row$subgroup %in% 1:3) {
    return(bad("subgroups run from 1 to 3"))
  }
  if (!is.na(row$subgroup) && is.na(row$group)) {
    return(bad("a subgroup needs a group"))
  }
  if (!is.na(row$type)) {
    cls <- cls_ao_class(row$bone, row$segment)
    types <- cls_ao_table("types")
    hit <- types$meaning[!is.na(cls) & types$class %in% cls & types$type == row$type]
    if (length(hit)) {
      row$type_meaning <- hit
    } else if (!is.na(cls)) {
      notes <- c(notes, "type meaning specific to this segment, not tabulated")
    }
  }
  if (length(qual_v)) {
    row$qualifiers <- paste(qual_v, collapse = ",")
    notes <- c(notes, "qualifier meanings are not tabulated")
  }
  if (length(mod_v)) {
    row$modifiers <- paste(mod_v, collapse = ",")
    row$code <- paste0(row$code,
                       if (length(qual_v)) paste0("(", row$qualifiers, ")"),
                       paste0("[", mod_v, "]", collapse = ""))
    known <- cls_ao_table("modifiers")$code
    if (!all(mod_v %in% known)) {
      notes <- c(notes, "some universal modifiers are not tabulated")
    }
  } else if (length(qual_v)) {
    row$code <- paste0(row$code, "(", row$qualifiers, ")")
  }
  row$valid <- TRUE
  notes <- notes[!is.na(notes) & nzchar(notes)]
  row$message <- if (length(notes)) paste(unique(notes), collapse = "; ") else NA_character_
  row
}

cls_ao_bone_name <- function(bone, letter = "") {
  b <- cls_ao_table("bones")
  key <- paste0(bone, toupper(letter))
  if (key %in% b$code) return(b$name[b$code == key])
  if (bone == "4" && tolower(letter) == "t") return("tibia")
  b$name[b$code == bone]
}

cls_ao_segment_name <- function(bone, seg, bone_name) {
  if (bone == "6") return(c("pelvic ring", "acetabulum")[seg])
  if (seg == 4L) return("malleolar segment")
  pos <- c("proximal", "diaphyseal", "distal")[seg]
  paste(pos, bone_name)
}

cls_ao_class <- function(bone, seg) {
  if (is.na(seg)) return(NA_character_)
  b <- substr(bone, 1, 1)
  s <- cls_ao_table("segments")
  hit <- s$class[s$bone == b & s$segment == as.character(seg)]
  if (length(hit)) hit else NA_character_
}

# Resolve the location digits into bone and segment. Returns a list with
# bone, bone_name, segment, segment_name, class, code, note or error.
cls_ao_location <- function(bone, letter, seg, clav = "") {
  special <- c("14", "15", "34")
  two <- paste0(bone, seg)
  if (bone %in% c("5", "7", "8", "9") || two %in% special) {
    tab <- cls_ao_table("bones")
    nm <- if (two %in% tab$code) tab$name[tab$code == two] else tab$name[tab$code == bone]
    note <- if (two %in% tab$code) tab$note[tab$code == two] else tab$note[tab$code == bone]
    if (nzchar(letter)) return(list(error = "bone letters are used for the forearm (R, U) only"))
    return(list(bone = two, bone_name = nm, segment = NA_integer_,
                segment_name = NA_character_, class = NA_character_,
                code = paste0(two, clav), note = note))
  }
  if (nzchar(clav)) return(list(error = "a dotted segment is used for the clavicle only"))
  allowed <- switch(bone, "1" = 1:3, "2" = 1:3, "3" = 1:3, "4" = 1:4,
                    "6" = 1:2, integer())
  if (!seg %in% allowed) {
    return(list(error = sprintf("segment %s does not exist for bone %s", seg, bone)))
  }
  note <- NULL
  if (nzchar(letter)) {
    if (bone == "2" && letter %in% c("R", "U")) {
      NULL
    } else if (bone == "4" && letter == "F") {
      note <- "bone letter F (fibula) accepted provisionally, not checked"
    } else {
      return(list(error = sprintf("bone letter %s is not used for bone %s", letter, bone)))
    }
  }
  bone_code <- paste0(bone, letter)
  bn <- cls_ao_bone_name(bone, letter)
  list(bone = bone_code, bone_name = bn, segment = as.integer(seg),
       segment_name = cls_ao_segment_name(bone, seg, bn),
       class = cls_ao_class(bone, seg), code = paste0(bone_code, seg),
       note = note)
}

cls_ao_text <- function(r) {
  if (is.na(r$valid)) return(NA_character_)
  if (!r$valid) return(paste0("invalid code (", r$message, ")"))
  where <- if (!is.na(r$segment_name)) r$segment_name else r$bone_name
  parts <- where
  if (r$format == "pediatric") {
    reg <- cls_ao_table("pediatric")
    parts <- c(parts, paste0("child fracture of the ",
                             reg$meaning[reg$code == r$child_region],
                             ", pattern ", r$child_pattern),
               if (!is.na(r$severity)) paste0("severity ", r$severity))
  } else {
    t <- paste0("type ", r$type,
                if (!is.na(r$type_meaning)) paste0(" (", r$type_meaning, ")"))
    parts <- c(parts, t,
               if (!is.na(r$group)) paste0("group ", r$group),
               if (!is.na(r$location)) paste0("location ", r$location),
               if (!is.na(r$subgroup)) paste0("subgroup ", r$subgroup))
  }
  if (!is.na(r$modifiers)) {
    m <- strsplit(r$modifiers, ",")[[1]]
    tab <- cls_ao_table("modifiers")
    mm <- ifelse(m %in% tab$code, tab$meaning[match(m, tab$code)],
                 paste("modifier", m))
    parts <- c(parts, paste(mm, collapse = ", "))
  }
  paste(parts, collapse = ", ")
}
