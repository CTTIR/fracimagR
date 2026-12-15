test_that("the catalogue is complete", {
  ds <- frx_datasets()
  expect_gte(nrow(ds), 20L)
  expect_false(anyNA(ds$licence))
  expect_false(anyNA(ds$url))
  expect_false(any(duplicated(ds$id)))
  expect_type(ds$redistributable, "logical")
  # only CC0 and CC BY may be marked redistributable
  expect_true(all(grepl("^CC0$|^CC BY [0-9]",
                        ds$licence[ds$redistributable])))
  # ShareAlike and non-commercial data are never redistributable
  expect_false(any(ds$redistributable[grepl("SA|NC|ND", ds$licence)]))
  expect_false(ds$redistributable[ds$id == "verse19"])
  expect_true(all(grepl("CT", frx_datasets(modality = "ct")$modality,
                        ignore.case = TRUE)))
  expect_true("pengwin2024-ct" %in% frx_datasets(open_only = TRUE)$id)
})

test_that("restricted datasets only print access information", {
  local_mocked_bindings(fetch_file = function(...) stop("no network"))
  expect_message(res <- download_dataset("rsna-csfd"), "cannot be downloaded")
  expect_true(is.na(res))
  expect_message(res <- download_dataset("spine-mets-ct-seg"), "idc-index")
  expect_true(is.na(res))
  expect_error(download_dataset("nope"), class = "fracimagR_error_input")
})

test_that("open datasets are downloaded once into the cache", {
  dest <- withr::local_tempdir()
  calls <- 0L
  local_mocked_bindings(fetch_file = function(url, file) {
    calls <<- calls + 1L
    file.create(file)
  })
  f <- suppressMessages(download_dataset("pengwin2024-ct", dest = dest))
  expect_equal(basename(f), "PENGWIN_CT_train_labels.zip")
  suppressMessages(download_dataset("pengwin2024-ct", dest = dest))
  expect_equal(calls, 1L)
  f2 <- suppressMessages(download_dataset("fracatlas", dest = dest))
  expect_equal(basename(f2), "fracatlas.zip")
  f3 <- suppressMessages(download_dataset("ctpelvic1k-ds6", dest = dest))
  expect_equal(basename(f3), "CTPelvic1K_dataset6_Anonymized_mask.tar.gz")
  local_mocked_bindings(fetch_file = function(url, file) FALSE)
  expect_warning(res <- suppressMessages(download_dataset("verse19", dest = dest)),
                 class = "fracimagR_warning_download")
  expect_true(is.na(res))
  expect_match(frx_cache_dir(), "fracimagR")
})
