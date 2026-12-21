## ---- test-mxHelper-mx-helper-var-bound
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "the bound holds for the variance itself"),
      code = {
        val <- c(1.5e-8, 1e-6, 0.1, 50)
        testthat::expect_equal(
          object = .MxHelperSoftplus(
            x = .MxHelperVarBound(p = 4, val = val)
          ) + 1e-8,
          expected = val,
          tolerance = 1e-10
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "NULL, NA, a single value, and a matrix"),
      code = {
        one <- .MxHelperVarBound(p = 1, val = 0.1)
        none <- rep(x = NA_real_, times = 2)
        testthat::expect_identical(
          object = .MxHelperVarBound(p = 2, val = NULL),
          expected = none
        )
        testthat::expect_identical(
          object = .MxHelperVarBound(p = 2, val = NA),
          expected = none
        )
        testthat::expect_identical(
          object = .MxHelperVarBound(p = 2, val = 0.1),
          expected = c(one, one)
        )
        testthat::expect_identical(
          object = .MxHelperVarBound(
            p = 2,
            val = matrix(data = c(NA, NA, NA, 0.1), nrow = 2)
          ),
          expected = c(NA, one)
        )
        testthat::expect_error(
          object = .MxHelperVarBound(p = 2, val = c(0.1, 0.2, 0.3))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "a bound at or below the floor is an error"),
      code = {
        for (val in c(1e-8, 5e-9, 0, -1)) {
          testthat::expect_error(
            object = .MxHelperVarBound(
              p = 2,
              val = c(0.1, val),
              arg = "ubound$noise"
            ),
            regexp = "`ubound$noise` must be greater than 1e-8 (element 2)",
            fixed = TRUE
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "the bound of a fixed element is dropped"),
      code = {
        for (free_val in list(
          c(TRUE, FALSE),
          matrix(data = c(TRUE, FALSE, FALSE, FALSE), nrow = 2)
        )) {
          testthat::expect_identical(
            object = .MxHelperVarBound(
              p = 2,
              val = c(0.1, 1e-9),
              free_val = free_val
            ),
            expected = c(.MxHelperVarBound(p = 1, val = 0.1), NA)
          )
        }
      }
    )
    testthat::test_that(
      desc = paste(text, "the exported version equals the internal version"),
      code = {
        testthat::expect_identical(
          object = MxHelperVarBound(p = 2, val = c(NA, 0.1)),
          expected = .MxHelperVarBound(p = 2, val = c(NA, 0.1))
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the exported version rejects a bad argument"),
      code = {
        testthat::expect_error(
          object = MxHelperVarBound(p = 2, val = "a"),
          regexp = "`val` must be"
        )
      }
    )
  },
  text = "test-mxHelper-mx-helper-var-bound"
)
