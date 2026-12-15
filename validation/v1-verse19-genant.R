# V1: vertebral body heights and Genant grades from the VerSe'19 reference
# vertebra masks, compared with the Genant grades of the dataset's readers;
# and calibration ("training") of the grade thresholds and an ordinal model
# on the training and validation splits, reported on the test split.
#
# Data: VerSe'19 (Loeffler et al. 2020, doi:10.1148/ryai.2020190138;
# Sekuboyina et al. 2021, doi:10.1016/j.media.2021.102166), CC BY-SA 4.0
# (the OSF license.txt holds CC BY-SA 2.0 text). The Genant grades are in
# appendix E1 of Loeffler et al. 2020 (Europe PMC supplementary files of
# PMC8082364). VerSe contains osteoporotic and insufficiency fractures only.
#
# Set FRX_VERSE19_DIR to a folder that contains (at any depth)
# dataset-verse19training.zip, dataset-verse19validation.zip,
# dataset-verse19test.zip and the supplement (verse19_supplement.zip or the
# appendix xlsx). Masks are extracted one at a time into a temporary folder
# under FRX_TMP (default /data/tmp) that is removed afterwards.
#
#   FRX_VERSE19_DIR=/path Rscript validation/v1-verse19-genant.R
#
# Outputs (numbers only):
#   validation/results/v1-verse19-genant.csv        agreement on the test split
#   validation/results/v1-verse19-thresholds.csv    calibrated thresholds
#   validation/results/v1-verse19-ordinal.csv       ordinal model coefficients
# Per-vertebra heights are derived data of a ShareAlike dataset; they are
# cached outside the repository (FRX_VERSE19_CACHE, default
# FRX_TMP/verse19-heights.csv) and not distributed.
if (requireNamespace("devtools", quietly = TRUE) && file.exists("DESCRIPTION")) {
  devtools::load_all(".", quiet = TRUE)
} else {
  library(fracimagR)
}
root <- Sys.getenv("FRX_VERSE19_DIR")
if (!nzchar(root) || !dir.exists(root)) {
  message("FRX_VERSE19_DIR is not set: V1 skipped.")
  quit(save = "no", status = 0)
}
out_dir <- Sys.getenv("FRX_VALIDATION_OUTPUT", "validation/results")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
tmp_root <- Sys.getenv("FRX_TMP", "/data/tmp")
dir.create(tmp_root, recursive = TRUE, showWarnings = FALSE)
cache <- Sys.getenv("FRX_VERSE19_CACHE", file.path(tmp_root, "verse19-heights.csv"))
cores <- as.integer(Sys.getenv("FRX_CORES", "6"))

find1 <- function(pattern) {
  f <- list.files(root, pattern = pattern, recursive = TRUE, full.names = TRUE)
  f <- f[!grepl("\\.part$", f)]
  if (length(f)) f[1] else NA_character_
}
zips <- c(training = find1("^dataset-verse19training\\.zip$"),
          validation = find1("^dataset-verse19validation\\.zip$"),
          test = find1("^dataset-verse19test\\.zip$"))
if (anyNA(zips)) {
  message("Missing VerSe'19 archives: ", paste(names(zips)[is.na(zips)], collapse = ", "),
          ". V1 skipped.")
  quit(save = "no", status = 0)
}

# 1. Heights from the reference masks ---------------------------------------
heights_of_zip <- function(split, zip) {
  members <- utils::unzip(zip, list = TRUE)$Name
  masks <- members[grepl("seg-vert_msk\\.nii\\.gz$", members) &
                   !grepl("(^|/)__MACOSX/|(^|/)\\._", members)]
  message(split, ": ", length(masks), " masks")
  rows <- parallel::mclapply(masks, function(m) {
    tmp <- tempfile("verse19-", tmpdir = tmp_root)
    dir.create(tmp)
    on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
    t0 <- Sys.time()
    res <- tryCatch({
      utils::unzip(zip, files = m, exdir = tmp, junkpaths = TRUE)
      f <- file.path(tmp, basename(m))
      h <- vertebral_heights(f)
      h <- h[, c("label", "name", "ha_mm", "hm_mm", "hp_mm", "depth_mm", "note")]
      h$subject <- sub("_seg-vert_msk\\.nii\\.gz$", "", basename(m))
      h$split <- split
      h$seconds <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
      h
    }, error = function(e) {
      data.frame(label = NA_integer_, name = NA_character_, ha_mm = NA_real_,
                 hm_mm = NA_real_, hp_mm = NA_real_, depth_mm = NA_real_,
                 note = paste("error:", conditionMessage(e)),
                 subject = sub("_seg-vert_msk\\.nii\\.gz$", "", basename(m)),
                 split = split, seconds = NA_real_)
    })
    res
  }, mc.cores = cores)
  do.call(rbind, lapply(rows, as.data.frame))
}

if (file.exists(cache)) {
  hts <- utils::read.csv(cache, stringsAsFactors = FALSE)
} else {
  hts <- do.call(rbind, Map(heights_of_zip, names(zips), zips))
  utils::write.csv(hts, cache, row.names = FALSE)
}
message(nrow(hts), " vertebrae measured; errors: ", sum(grepl("^error", hts$note)))

# 2. Reader grades from the supplement --------------------------------------
supp <- Sys.getenv("FRX_VERSE19_GRADES", find1("(verse19_supplement\\.zip|appendixe1.*\\.xlsx)$"))
if (is.na(supp)) {
  message("Grade supplement not found: heights cached, agreement skipped.")
  quit(save = "no", status = 0)
}
gtmp <- tempfile("verse19-grades-", tmpdir = tmp_root)
dir.create(gtmp)
on.exit(unlink(gtmp, recursive = TRUE), add = TRUE)
xlsx <- if (grepl("\\.zip$", supp)) {
  utils::unzip(supp, exdir = gtmp)
  list.files(gtmp, pattern = "\\.xlsx$", recursive = TRUE, full.names = TRUE)[1]
} else supp
# Sheet "VerSe_dataset": one row per image series (verse_ID); columns
# <level>_fx-g (Genant grade 0-3, "x" = foreign material) and <level>_fx-s
# (shape 1 wedge, 2 biconcave, 3 crush) for T1-L6.
sheet <- as.data.frame(readxl::read_excel(xlsx, sheet = "VerSe_dataset"))
lev <- sub("_fx-g$", "", grep("_fx-g$", names(sheet), value = TRUE))
grades <- do.call(rbind, lapply(lev, function(l) {
  g <- as.character(sheet[[paste0(l, "_fx-g")]])
  s <- as.character(sheet[[paste0(l, "_fx-s")]])
  data.frame(verse_id = as.integer(sheet$verse_ID), name = l,
             grade = suppressWarnings(as.integer(g)),
             shape = suppressWarnings(as.integer(s)),
             foreign = g %in% "x", dataset = sheet$dataset)
}))
grades <- grades[!is.na(grades$grade) | grades$foreign, ]
grades$grade[grades$foreign] <- NA_integer_

# 3. Join ----------------------------------------------------------------------
hts$verse_id <- as.integer(sub("^sub-verse0*([0-9]+).*$", "\\1", hts$subject))
d <- merge(hts[!is.na(hts$label), ], grades, by = c("verse_id", "name"))
d <- d[!is.na(d$grade) & !is.na(d$ha_mm) & !is.na(d$hm_mm) & !is.na(d$hp_mm), ]
message(nrow(d), " graded vertebrae with heights (",
        sum(d$grade > 0), " fractures)")

# neighbour mean heights within the same series (VerSe order, T13 included)
ord <- verse_labels()
d$order <- ord$order[match(d$label, ord$label)]
# neighbours from all measured vertebrae (graded or not)
all_h <- hts[!is.na(hts$label) & !is.na(hts$hp_mm), ]
all_h$order <- ord$order[match(all_h$label, ord$label)]
nb_mean <- function(col) {
  vapply(seq_len(nrow(d)), function(i) {
    s <- all_h[all_h$subject == d$subject[i], ]
    nb <- s[[col]][abs(s$order - d$order[i]) == 1]
    if (length(nb)) mean(nb) else NA_real_
  }, numeric(1))
}
d$ha_adj <- nb_mean("ha_mm"); d$hm_adj <- nb_mean("hm_mm"); d$hp_adj <- nb_mean("hp_mm")
gp <- genant_grade(d$ha_mm, d$hm_mm, d$hp_mm)
ga <- genant_grade(d$ha_mm, d$hm_mm, d$hp_mm, ref = "adjacent_mean",
                   ref_height = cbind(d$ha_adj, d$hm_adj, d$hp_adj))
d$red_post <- gp$reduction_pct
d$red_adj <- ga$reduction_pct
d$red_max <- pmax(d$red_post, d$red_adj, na.rm = TRUE)
d$pred_post <- gp$grade
d$pred_adj <- ga$grade
d$pred_max <- genant_from_ratio(d$red_max)
d$morph_post <- gp$morphology
d$fit_set <- d$split %in% c("training", "validation")

# 4. Rule-based agreement (default thresholds) ---------------------------------
auc <- function(score, y) {
  ok <- !is.na(score) & !is.na(y)
  s <- score[ok]; y <- y[ok]
  if (length(unique(y)) < 2) return(NA_real_)
  r <- rank(s); n1 <- sum(y); n0 <- sum(!y)
  (sum(r[y]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
agree <- function(set, pred_col, label, rule) {
  x <- d[set, ]
  a <- grade_agreement(x$grade, x[[pred_col]], levels = 0:3)
  score <- x[[sub("pred_", "red_", pred_col)]]
  cbind(data.frame(split = label, rule = rule, n_vertebrae = nrow(x),
                   n_fractures = sum(x$grade > 0)),
        as.data.frame(a)[, c("agreement", "kappa", "sens_ge1", "spec_ge1",
                             "sens_ge2", "spec_ge2")],
        auc_ge1 = auc(score, x$grade >= 1), auc_ge2 = auc(score, x$grade >= 2))
}
res <- list()
for (sp in list(list(d$split == "test", "test"), list(d$fit_set, "training+validation"))) {
  res[[length(res) + 1]] <- agree(sp[[1]], "pred_post", sp[[2]], "Genant 20/25/40, posterior reference")
  res[[length(res) + 1]] <- agree(sp[[1]], "pred_adj", sp[[2]], "Genant 20/25/40, adjacent reference")
  res[[length(res) + 1]] <- agree(sp[[1]], "pred_max", sp[[2]], "Genant 20/25/40, larger of both")
}

# 5. Calibration on training+validation -----------------------------------------
kappa_q <- function(t, p) grade_agreement(t, p, levels = 0:3, threshold = NULL)$kappa
grid_fit <- function(red, truth) {
  best <- c(-Inf, NA, NA, NA)
  for (t1 in seq(5, 30, by = 1)) for (t2 in seq(t1 + 1, 45, by = 1))
    for (t3 in seq(t2 + 1, 60, by = 1)) {
      p <- findInterval(red, c(t1, t2, t3))
      k <- kappa_q(truth, p)
      if (!is.na(k) && k > best[1]) best <- c(k, t1, t2, t3)
    }
  best
}
fitd <- d[d$fit_set, ]
cal <- lapply(c(post = "red_post", adj = "red_adj", max = "red_max"), function(col) {
  ok <- !is.na(fitd[[col]])
  grid_fit(fitd[[col]][ok], fitd$grade[ok])
})
cal_tab <- data.frame(reference = c("posterior", "adjacent_mean", "larger of both"),
                      score = c("red_post", "red_adj", "red_max"),
                      kappa_fit = vapply(cal, `[`, numeric(1), 1),
                      t1 = vapply(cal, `[`, numeric(1), 2),
                      t2 = vapply(cal, `[`, numeric(1), 3),
                      t3 = vapply(cal, `[`, numeric(1), 4))
best <- which.max(cal_tab$kappa_fit)
for (i in seq_len(nrow(cal_tab))) {
  col <- cal_tab$score[i]
  d[[paste0("pred_cal_", i)]] <- findInterval(d[[col]], unlist(cal_tab[i, c("t1", "t2", "t3")]))
  x <- d[d$split == "test", ]
  a <- grade_agreement(x$grade, x[[paste0("pred_cal_", i)]], levels = 0:3)
  res[[length(res) + 1]] <- cbind(
    data.frame(split = "test", rule = sprintf("calibrated %g/%g/%g, %s reference",
                                               cal_tab$t1[i], cal_tab$t2[i], cal_tab$t3[i],
                                               cal_tab$reference[i]),
               n_vertebrae = nrow(x), n_fractures = sum(x$grade > 0)),
    as.data.frame(a)[, c("agreement", "kappa", "sens_ge1", "spec_ge1", "sens_ge2", "spec_ge2")],
    auc_ge1 = NA_real_, auc_ge2 = NA_real_)
}

# 6. Ordinal model ----------------------------------------------------------------
d$ha_hp <- d$ha_mm / d$hp_mm
d$hm_hp <- d$hm_mm / d$hp_mm
d$hp_hpadj <- d$hp_mm / d$hp_adj
d$ha_haadj <- d$ha_mm / d$ha_adj
d$hm_hmadj <- d$hm_mm / d$hm_adj
vars <- c("ha_hp", "hm_hp", "hp_hpadj", "ha_haadj", "hm_hmadj")
md <- d[complete.cases(d[, vars]), ]
md$grade_f <- factor(md$grade, levels = 0:3, ordered = TRUE)
fit <- MASS::polr(stats::reformulate(vars, "grade_f"), data = md[md$fit_set, ],
                  Hess = TRUE)
pt <- predict(fit, newdata = md[md$split == "test", ], type = "class")
x <- md[md$split == "test", ]
a <- grade_agreement(x$grade, as.integer(as.character(pt)), levels = 0:3)
res[[length(res) + 1]] <- cbind(
  data.frame(split = "test", rule = "ordinal model (polr) of five height ratios",
             n_vertebrae = nrow(x), n_fractures = sum(x$grade > 0)),
  as.data.frame(a)[, c("agreement", "kappa", "sens_ge1", "spec_ge1", "sens_ge2", "spec_ge2")],
  auc_ge1 = NA_real_, auc_ge2 = NA_real_)

out <- do.call(rbind, res)
num <- vapply(out, is.numeric, logical(1))
out[num] <- lapply(out[num], function(v) signif(v, 4))
utils::write.csv(out, file.path(out_dir, "v1-verse19-genant.csv"), row.names = FALSE)
utils::write.csv(cal_tab, file.path(out_dir, "v1-verse19-thresholds.csv"), row.names = FALSE)

co <- summary(fit)$coefficients
coefs <- data.frame(term = rownames(co), estimate = signif(co[, 1], 6),
                    std_error = signif(co[, 2], 4),
                    type = ifelse(grepl("\\|", rownames(co)), "intercept", "slope"))
utils::write.csv(coefs, file.path(out_dir, "v1-verse19-ordinal.csv"), row.names = FALSE)

# morphology agreement among vertebrae graded as fractured by both
both <- d$grade > 0 & d$pred_post > 0 & !is.na(d$shape)
morph <- data.frame(n = sum(both),
                    agreement = mean(c("wedge", "biconcave", "crush")[d$shape[both]] ==
                                       d$morph_post[both]))
utils::write.csv(morph, file.path(out_dir, "v1-verse19-morphology.csv"), row.names = FALSE)

summ <- data.frame(n_series = length(unique(hts$subject)),
                   n_vertebrae_measured = sum(!is.na(hts$hp_mm)),
                   n_errors = sum(grepl("^error", hts$note)),
                   n_graded_joined = nrow(d),
                   median_seconds_per_series = stats::median(tapply(hts$seconds, hts$subject, max), na.rm = TRUE))
utils::write.csv(summ, file.path(out_dir, "v1-verse19-summary.csv"), row.names = FALSE)
print(summ); print(out); print(cal_tab); print(coefs); print(morph)
