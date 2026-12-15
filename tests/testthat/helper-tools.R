# Helpers for the wrapper tests. No external tool is ever called:
# run_tool() is replaced by a stub that records its arguments and writes the
# files the real tool would write.

arg_value <- function(args, flag) {
  i <- match(flag, args)
  if (is.na(i)) NA_character_ else args[[i + 1L]]
}

tool_outputs <- function(cmd, args) {
  switch(cmd,
    "TotalSegmentator" = {
      out <- arg_value(args, "-o")
      if ("--ml" %in% args) {
        out
      } else {
        i <- match("--roi_subset", args)
        end <- match("--device", args) - 1L
        file.path(out, paste0(args[(i + 1L):end], ".nii.gz"))
      }
    },
    "nnUNetv2_predict" = {
      inp <- list.files(arg_value(args, "-i"))
      file.path(arg_value(args, "-o"), sub("_0000(\\.nii(\\.gz)?)$", "\\1", inp))
    },
    "yolo" = {
      proj <- sub("^project=", "", grep("^project=", args, value = TRUE))
      file.path(proj, "predict", "labels", "wrist.txt")
    },
    character()
  )
}

local_fake_tools <- function(exit_code = 0L, write = TRUE,
                             env = parent.frame()) {
  rec <- new.env()
  rec$calls <- list()
  testthat::local_mocked_bindings(
    find_tool = function(...) "",
    run_tool = function(cmd, args = character(), ...) {
      rec$calls[[length(rec$calls) + 1L]] <- list(cmd = cmd, args = args)
      if (exit_code == 0L && write) {
        for (f in tool_outputs(cmd, args)) {
          dir.create(dirname(f), recursive = TRUE, showWarnings = FALSE)
          if (cmd == "yolo") {
            writeLines(c("0 0.5 0.4 0.1 0.2 0.91", "3 0.2 0.3 0.05 0.05 0.40"), f)
          } else {
            file.create(f)
          }
        }
      }
      list(exit_code = as.integer(exit_code), stdout = character(),
           stderr = character(), cmd = cmd)
    },
    .env = env
  )
  rec
}

touch <- function(...) {
  paths <- c(...)
  for (p in paths) {
    dir.create(dirname(p), recursive = TRUE, showWarnings = FALSE)
    file.create(p)
  }
  invisible(paths)
}
