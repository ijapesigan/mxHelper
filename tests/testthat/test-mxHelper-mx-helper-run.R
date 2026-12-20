## ---- test-mxHelper-mx-helper-run
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "fits a model and keeps a good fit"),
      code = {
        fit <- .MxHelperRun(model = .TestModel(), silent = TRUE)
        testthat::expect_equal(
          object = fit$output$status$code,
          expected = 0
        )
        good <- .TestFit()
        testthat::expect_identical(
          object = .MxHelperRun(model = good, silent = TRUE),
          expected = good
        )
        testthat::expect_null(
          object = .MxHelperRun(model = 1)
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the exported version equals the internal version"),
      code = {
        testthat::expect_identical(
          object = MxHelperRun(
            model = .TestFit()
          ),
          expected = .MxHelperRun(
            model = .TestFit()
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the exported version rejects a bad argument"),
      code = {
        testthat::expect_error(
          object = MxHelperRun(
            model = .TestFit(),
            grad_tol = -1
          ),
          regexp = "`grad_tol` must be"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "fits a model changed after its fit again"),
      code = {
        fit <- .TestFit()
        par <- OpenMx::omxGetParameters(model = fit)
        moved <- OpenMx::omxSetParameters(
          model = fit,
          labels = names(x = par),
          values = par + 0.3
        )
        testthat::expect_equal(
          object = OpenMx::omxGetParameters(
            model = .MxHelperRun(model = moved, silent = TRUE)
          ),
          expected = par,
          tolerance = 1e-3
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "`force = TRUE` fits a good model again"),
      code = {
        fit <- .TestFit()
        time <- fit$output$timestamp
        testthat::expect_identical(
          object = MxHelperRun(model = fit, silent = TRUE)$output$timestamp,
          expected = time
        )
        testthat::expect_false(
          object = identical(
            x = MxHelperRun(
              model = fit,
              silent = TRUE,
              force = TRUE
            )$output$timestamp,
            y = time
          )
        )
        testthat::expect_error(
          object = MxHelperRun(model = fit, force = NA),
          regexp = "`force` must be"
        )
      }
    )
  },
  text = "test-mxHelper-mx-helper-run"
)
