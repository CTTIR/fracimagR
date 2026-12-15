test_that("2018 codes are split into their parts", {
  p <- ao_parse(c("2R3A2.1", "31B2.1(a)[2]", "42A1b", "61C1.3"))
  expect_s3_class(p, "tbl_df")
  expect_equal(p$format, rep("2018", 4))
  expect_true(all(p$valid))
  expect_equal(p$bone, c("2R", "3", "4", "6"))
  expect_equal(p$segment, c(3L, 1L, 2L, 1L))
  expect_equal(p$type, c("A", "B", "A", "C"))
  expect_equal(p$group, c(2L, 2L, 1L, 1L))
  expect_equal(p$subgroup, c(1L, 1L, NA, 3L))
  expect_equal(p$location, c(NA, NA, "b", NA))
  expect_equal(p$qualifiers, c(NA, "a", NA, NA))
  expect_equal(p$modifiers, c(NA, "2", NA, NA))
  expect_equal(p$bone_name[1], "radius")
  expect_equal(p$segment_name[c(1, 3)], c("distal radius", "diaphyseal tibia"))
  expect_equal(p$type_meaning[c(1, 3, 4)],
               c("extra-articular", "simple", "complete disruption of the posterior arch"))
  # segment-specific types are not described
  expect_true(is.na(p$type_meaning[2]))
  expect_match(p$message[2], "not tabulated")
})

test_that("case is normalised", {
  p <- ao_parse("2r3c1.2")
  expect_equal(p$code, "2R3C1.2")
  expect_true(p$valid)
})

test_that("legacy codes with a hyphen are read", {
  p <- ao_parse(c("23-A2.1", "42-B", "31-A1"))
  expect_equal(p$format, rep("legacy", 3))
  expect_true(all(p$valid))
  expect_equal(p$bone, c("2", "4", "3"))
  expect_equal(p$segment, c(3L, 2L, 1L))
  expect_equal(p$code, c("23-A2.1", "42-B", "31-A1"))
})

test_that("pediatric codes are read with their child region", {
  p <- ao_parse(c("23r-M/2.1", "22u-D/4.1", "23-E/2.1", "23R-m/3.2"))
  expect_equal(p$format, rep("pediatric", 4))
  expect_true(all(p$valid))
  expect_equal(p$bone, c("2r", "2u", "2", "2r"))
  expect_equal(p$child_region, c("M", "D", "E", "M"))
  expect_equal(p$child_pattern, c(2L, 4L, 2L, 3L))
  expect_equal(p$severity, c(1L, 1L, 1L, 2L))
  expect_equal(p$code[4], "23r-M/3.2")
  expect_false(ao_parse("13r-M/2.1")$valid)
  expect_false(ao_parse("61-M/2.1")$valid)
})

test_that("invalid codes are flagged with a reason", {
  p <- ao_parse(c("2R3D2.1", "35A1", "2R3A4", "2R3A1.5", "x", "33A1b", "2X3A1",
                  "2R3A1(A)", "2R3"))
  expect_false(any(p$valid))
  expect_true(all(!is.na(p$message)))
  expect_match(p$message[2], "segment 5")
  expect_match(p$message[3], "groups")
  expect_match(p$message[4], "subgroups")
  expect_match(p$message[6], "diaphyseal")
})

test_that("special bone codes are accepted but not tabulated", {
  p <- ao_parse(c("34C", "82C", "15.2A", "14A"))
  expect_true(all(p$valid))
  expect_equal(p$bone_name, c("patella", "calcaneus", "clavicle", "scapula"))
  expect_true(all(is.na(p$type_meaning)))
})

test_that("NA and empty input give NA validity", {
  p <- ao_parse(c(NA, "", "2R3A1"))
  expect_equal(p$valid, c(NA, NA, TRUE))
  expect_equal(ao_validate(c(NA, "2R3A1", "foo")), c(NA, TRUE, FALSE))
  expect_equal(nrow(ao_parse(character())), 0L)
})

test_that("fields with several codes are split", {
  p <- ao_parse(c("23r-M/2.1; 23u-M/2.1", "2R3A2.1(a,b)"))
  expect_equal(p$id, c(1L, 1L, 2L))
  expect_equal(p$qualifiers[3], "a,b")
  expect_equal(nrow(ao_parse("23r-M/2.1; 23u-M/2.1", split = FALSE)), 1L)
  expect_equal(ao_validate(c("23r-M/2.1; 23u-M/2.1", "2R3A1 2X3")), c(TRUE, FALSE))
})

test_that("ao_describe gives readable text", {
  d <- ao_describe(c("2R3C1.2", "61B1", "23r-E/2.1", "44B1[3]", "nonsense", NA))
  expect_length(d, 6)
  expect_match(d[1], "distal radius, type C \\(complete articular\\), group 1, subgroup 2")
  expect_match(d[2], "pelvic ring")
  expect_match(d[3], "epiphysis")
  expect_match(d[4], "impacted")
  expect_match(d[5], "^invalid")
  expect_true(is.na(d[6]))
})

test_that("input checks", {
  expect_error(ao_parse(1:3), class = "fracimagR_error_input")
  expect_error(ao_parse("2R3A1", split = NA), class = "fracimagR_error_input")
  expect_equal(ao_parse(factor("2R3A1"))$code, "2R3A1")
})

test_that("hand and foot codes with ray numbers are read", {
  p <- ao_parse(c("77.1.1A", "72B(b)", "77.3.1C", "76.2.A", "23u/E/7", "23r-M3.1"))
  expect_equal(p$valid, c(TRUE, TRUE, TRUE, FALSE, FALSE, FALSE))
  expect_equal(p$code[1], "77.1.1A")
  expect_equal(p$type[3], "C")
  expect_equal(p$bone_name[1], "hand")
})
