# Shared test helpers (testthat sources helper-*.R before the tests).
# rProject writes this file once; it is yours after that.

# Slow tests: run on CI and on request, skipped in local builds and on CRAN.
.SkipSlow <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_not(
    condition = Sys.getenv(x = "CI") == "true" ||
      Sys.getenv(x = "RPROJECT_SLOW_TESTS") == "true",
    message = "set RPROJECT_SLOW_TESTS=true to run slow tests"
  )
}

# Proprietary software: never on CI or CRAN, and only where it is found.
.SkipIfMissing <- function(program) {
  testthat::skip_on_cran()
  testthat::skip_on_ci()
  testthat::skip_if(
    condition = Sys.which(names = program) == "",
    message = paste0(program, " is not installed")
  )
}

# Data for the fit tests: two correlated variables.
.TestData <- function() {
  set.seed(seed = 42)
  x <- data.frame(
    y1 = stats::rnorm(n = 100),
    y2 = stats::rnorm(n = 100)
  )
  x$y2 <- x$y2 + 0.5 * x$y1
  x
}

# The saturated model of .MxHelperMuSigma(), not fitted
# (data `x`, by default .TestData()).
.TestModel <- function(x = .TestData()) {
  manifests <- names(x = x)
  lbound <- matrix(data = NA_real_, nrow = 2, ncol = 2)
  diag(x = lbound) <- 1e-6
  OpenMx::mxModel(
    model = "test",
    OpenMx::mxData(observed = x, type = "raw"),
    OpenMx::mxMatrix(
      type = "Lower",
      nrow = 2,
      ncol = 2,
      free = TRUE,
      values = diag(x = 2),
      lbound = lbound,
      name = "l",
      dimnames = list(manifests, manifests)
    ),
    OpenMx::mxAlgebraFromString(algString = "l %*% t(l)", name = "sigma"),
    OpenMx::mxMatrix(
      type = "Full",
      nrow = 1,
      ncol = 2,
      free = TRUE,
      values = 0,
      name = "mu",
      dimnames = list(NULL, manifests)
    ),
    OpenMx::mxExpectationNormal(
      covariance = "sigma",
      means = "mu",
      dimnames = manifests
    ),
    OpenMx::mxFitFunctionML()
  )
}

# The fitted model, once per test run.
.mxhelper_test <- new.env()
.TestFit <- function() {
  if (is.null(x = .mxhelper_test$fit)) {
    .mxhelper_test$fit <- OpenMx::mxRun(model = .TestModel(), silent = TRUE)
  }
  .mxhelper_test$fit
}

# The fit with the lower bound of test.l[2,1] at its estimate.
.TestAtBound <- function() {
  fit <- .TestFit()
  est <- OpenMx::omxGetParameters(model = fit)
  OpenMx::omxSetParameters(
    model = fit,
    labels = "test.l[2,1]",
    lbound = est[["test.l[2,1]"]]
  )
}

# Data with a near-zero variance: y2 scaled by 0.01 (variance about 1e-4).
.TestDataSmall <- function() {
  x <- .TestData()
  x$y2 <- 0.01 * x$y2
  x
}

# The fit to .TestDataSmall(), once per test run: it converges, but its
# largest absolute gradient is above 1e-2 and its Newton decrement is far
# below 1e-4 (the case of fitVARMxID's small-variance cells).
.TestFitSmall <- function() {
  if (is.null(x = .mxhelper_test$fit_small)) {
    .mxhelper_test$fit_small <- OpenMx::mxRun(
      model = .TestModel(x = .TestDataSmall()),
      silent = TRUE
    )
  }
  .mxhelper_test$fit_small
}

# A fit stopped after one major iteration (status code 6).
.TestFitEarly <- function() {
  OpenMx::mxRun(
    model = OpenMx::mxOption(
      model = .TestModel(),
      key = "Major iterations",
      value = 1
    ),
    silent = TRUE,
    suppressWarnings = TRUE
  )
}

# The good fit with other values, not fitted again: its output is that of
# .TestFit().
.TestChanged <- function() {
  fit <- .TestFit()
  par <- OpenMx::omxGetParameters(model = fit)
  OpenMx::omxSetParameters(
    model = fit,
    labels = names(x = par),
    values = par + 0.3
  )
}

# A model that fails in every run: its covariance matrix does not exist.
.TestBroken <- function(model) {
  model$expectation$covariance <- "missing"
  model
}
