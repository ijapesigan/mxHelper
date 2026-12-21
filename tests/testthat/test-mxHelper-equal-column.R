## ---- test-mxHelper-equal-column
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    Column <- function(diag,
                       lbound = NA,
                       ubound = NA,
                       free = TRUE,
                       values = NULL) {
      # the column of D of each builder, with equal elements
      args <- list(
        p = 2,
        name = "s",
        column_name = "s_d",
        d_free = free,
        d_values = values,
        d_lbound = lbound,
        d_ubound = ubound,
        d_rows = NULL,
        d_cols = NULL,
        d_equal = TRUE
      )
      if (diag) {
        out <- do.call(
          what = .MxHelperSigmaDiagFromLDLMxMatrix,
          args = args
        )
      } else {
        out <- do.call(
          what = .MxHelperSigmaFromLDLMxMatrix,
          args = c(
            args,
            list(
              sdiag_name = "s_l",
              iden_name = NULL,
              l_free = TRUE,
              l_values = NULL,
              l_lbound = NA,
              l_ubound = NA,
              l_rows = NULL,
              l_cols = NULL
            )
          )
        )
      }
      out$s_d
    }
    for (diag in c(TRUE, FALSE)) {
      builder <- paste0("(diagonal: ", diag, ")")
      testthat::test_that(
        desc = paste(text, "the position of a bound does not matter", builder),
        code = {
          for (ubound in list(c(NA, 0.1), c(0.1, NA))) {
            testthat::expect_equal(
              object = c(Column(diag = diag, ubound = ubound)$ubound),
              expected = c(0.1, 0.1)
            )
          }
          for (lbound in list(c(NA, -3), c(-3, NA))) {
            testthat::expect_equal(
              object = c(Column(diag = diag, lbound = lbound)$lbound),
              expected = c(-3, -3)
            )
          }
        }
      )
      testthat::test_that(
        desc = paste(text, "the bounds are the intersection", builder),
        code = {
          column <- Column(
            diag = diag,
            lbound = c(-5, -1),
            ubound = c(3, 2)
          )
          testthat::expect_equal(
            object = c(column$lbound),
            expected = c(-1, -1)
          )
          testthat::expect_equal(
            object = c(column$ubound),
            expected = c(2, 2)
          )
          column <- Column(diag = diag)
          testthat::expect_true(
            object = all(is.na(x = c(column$lbound, column$ubound)))
          )
        }
      )
      testthat::test_that(
        desc = paste(text, "an empty intersection is an error", builder),
        code = {
          for (ubound in list(c(1, 3), c(2, 3))) {
            testthat::expect_error(
              object = Column(
                diag = diag,
                lbound = c(-5, 2),
                ubound = ubound
              ),
              regexp = "`s_d`.*no value"
            )
          }
        }
      )
      testthat::test_that(
        desc = paste(text, "a fixed element gives no bound or start", builder),
        code = {
          column <- Column(
            diag = diag,
            ubound = c(0.1, 2),
            free = c(FALSE, TRUE),
            values = c(5, 1)
          )
          testthat::expect_equal(
            object = c(column$ubound),
            expected = c(NA, 2)
          )
          testthat::expect_equal(
            object = c(column$values),
            expected = c(5, 1)
          )
          testthat::expect_equal(
            object = c(column$labels),
            expected = c(NA, "s_d_eq")
          )
        }
      )
      testthat::test_that(
        desc = paste(text, "a start outside the bounds is moved", builder),
        code = {
          testthat::expect_equal(
            object = c(
              Column(
                diag = diag,
                ubound = c(NA, 1),
                values = c(2, 0)
              )$values
            ),
            expected = c(1, 1)
          )
          testthat::expect_equal(
            object = c(
              Column(
                diag = diag,
                lbound = c(NA, 1),
                values = c(0, 2)
              )$values
            ),
            expected = c(1, 1)
          )
        }
      )
    }
    testthat::test_that(
      desc = paste(text, "a fit respects the bound of the second element"),
      code = {
        ubound <- .MxHelperInvSoftplus(x = 0.1)
        model <- OpenMx::mxModel(
          model = "m",
          .MxHelperSigmaDiagFromLDLMxMatrix(
            p = 2,
            name = "s",
            column_name = "s_d",
            d_free = TRUE,
            d_values = NULL,
            d_lbound = NA,
            d_ubound = c(NA, ubound),
            d_rows = NULL,
            d_cols = NULL,
            d_equal = TRUE
          ),
          # without the bound, both variances go to 1
          OpenMx::mxAlgebraFromString(
            algString = "sum((diag2vec(s) - 1) * (diag2vec(s) - 1))",
            name = "distance"
          ),
          OpenMx::mxFitFunctionAlgebra(algebra = "distance")
        )
        fit <- OpenMx::mxRun(
          model = model,
          silent = TRUE,
          suppressWarnings = TRUE
        )
        testthat::expect_equal(
          object = diag(x = OpenMx::mxEval(expression = s, model = fit)),
          expected = c(0.1, 0.1),
          tolerance = 1e-4
        )
      }
    )
  },
  text = "test-mxHelper-equal-column"
)
