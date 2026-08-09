# Extracted from test-return_cohorts.R:14

# prequel ----------------------------------------------------------------------
library(testthat)
library(FINN)

# test -------------------------------------------------------------------------
f <- FINN:::resolve_record_years
expect_length(f(FALSE, 10), 0)
expect_length(f(NULL, 10), 0)
expect_identical(f(TRUE, 10), 1:10)
expect_identical(f("all", 10), 1:10)
expect_identical(f("last", 10), 10L)
