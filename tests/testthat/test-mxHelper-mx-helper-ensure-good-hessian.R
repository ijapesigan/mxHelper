## ---- test-mxHelper-mx-helper-ensure-good-hessian
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    testthat::skip_on_cran()
    testthat::test_that(
      desc = paste(text, "returns a fit that meets the criteria"),
      code = {
        fit <- .MxHelperEnsureGoodHessian(
          model = .TestModel(),
          tries_explore = 2,
          tries_local = 2,
          max_attempts = 2
        )
        testthat::expect_true(
          object = .MxHelperIsGoodFit(x = fit)
        )
        testthat::expect_true(
          object = .MxHelperHasPdHessian(x = fit)
        )
        testthat::expect_identical(
          object = .MxHelperEnsureGoodHessian(model = 1),
          expected = 1
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the exported version equals the internal version"),
      code = {
        testthat::expect_identical(
          object = MxHelperEnsureGoodHessian(
            model = .TestFit()
          ),
          expected = .MxHelperEnsureGoodHessian(
            model = .TestFit()
          )
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "the exported version rejects a bad argument"),
      code = {
        testthat::expect_error(
          object = MxHelperEnsureGoodHessian(
            model = .TestFit(),
            factor = 0
          ),
          regexp = "`factor` must be"
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "fits a model changed after its fit again"),
      code = {
        fit <- .MxHelperEnsureGoodHessian(
          model = .TestChanged(),
          tries_explore = 2,
          tries_local = 2,
          max_attempts = 2
        )
        testthat::expect_equal(
          object = OpenMx::omxGetParameters(model = fit),
          expected = OpenMx::omxGetParameters(model = .TestFit()),
          tolerance = 1e-3
        )
      }
    )
    testthat::test_that(
      desc = paste(text, "returns a model that needs rescue if all runs fail"),
      code = {
        for (model in list(.TestModel(), .TestChanged())) {
          utils::capture.output(
            fit <- suppressWarnings(
              expr = .MxHelperEnsureGoodHessian(
                model = .TestBroken(model = model),
                tries_explore = 1,
                tries_local = 1,
                max_attempts = 2
              )
            ),
            type = "message"
          )
          testthat::expect_s4_class(object = fit, class = "MxModel")
          testthat::expect_true(object = .MxHelperNeedsRescue(model = fit))
        }
      }
    )
  },
  text = "test-mxHelper-mx-helper-ensure-good-hessian"
)
