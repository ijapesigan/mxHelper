#' Fit a Model Unless It Is Already Good
#'
#' Fits the model with `OpenMx::mxTryHard()`, accepting status
#' codes 0, 1, 5, and 6, unless it is already a good fit
#' ([MxHelperIsGoodFit()]) with a positive definite Hessian
#' ([MxHelperHasPdHessian()]).
#' A model changed after it was fitted (for example, new starting
#' values or bounds) is always fitted again.
#' When the run fails, `NULL` is returned with a warning, never the input
#' model: its output would not be about its values.
#' The arguments are checked first; the internal version,
#' without checks, is the one other projects copy.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param model An OpenMx model (`MxModel`).
#' @param grad_tol Positive number.
#'   Largest absolute gradient of a good fit.
#' @param nd_tol Non-negative number or `NULL`.
#'   Largest Newton decrement of a good fit: a fit that fails
#'   `grad_tol` is still good when `g' H^{-1} g < nd_tol`, with `g`
#'   the gradient and `H` the Hessian (positive definite) of the fit.
#'   `NULL` or `0` switches this test off.
#' @param ok_codes Integer vector.
#'   OpenMx status codes accepted as converged.
#' @param require_finite_fit Logical.
#'   If `TRUE`, a good fit needs a finite fit value.
#' @param hess_tol_abs Positive number.
#'   Absolute tolerance on the smallest eigenvalue
#'   of the Hessian.
#' @param hess_tol_rel Positive number.
#'   Tolerance on the smallest eigenvalue of the Hessian,
#'   relative to its largest absolute eigenvalue.
#' @param check_condition Logical.
#'   If `TRUE`, the Hessian must also have a condition
#'   number of at most `cond_max`.
#' @param cond_max Positive number.
#'   Largest condition number of the Hessian.
#' @param silent Logical.
#'   If `TRUE`, suppress the progress output of OpenMx.
#' @param force Logical.
#'   If `TRUE`, fit the model even when it is already good,
#'   for example, when an estimate is at a bound.
#' @param ... Further arguments to `OpenMx::mxTryHard()`.
#'
#' @return Returns the fitted OpenMx model, or `NULL` when the run failed.
#'
#' @examples
#' set.seed(seed = 42)
#' x <- data.frame(
#'   y1 = rnorm(n = 50),
#'   y2 = rnorm(n = 50)
#' )
#' fit <- MxHelperQuiet(
#'   expr = MxHelperMuSigma(
#'     x = x,
#'     extraTries = 2
#'   )
#' )
#' fit <- MxHelperRun(
#'   model = fit
#' )
#' fit$output$status$code
#'
#' @family Model Fitting Functions
#' @keywords mxHelper
#' @export
MxHelperRun <- function(model,
                        grad_tol = 1e-2,
                        nd_tol = 1e-4,
                        ok_codes = 0L,
                        require_finite_fit = TRUE,
                        hess_tol_abs = 1e-8,
                        hess_tol_rel = 1e-10,
                        check_condition = FALSE,
                        cond_max = 1e12,
                        silent = FALSE,
                        force = FALSE,
                        ...) {
  .CheckMxModel(
    x = model,
    arg = "model"
  )
  .CheckPositive(
    x = grad_tol,
    arg = "grad_tol"
  )
  .CheckNonNegativeOrNull(
    x = nd_tol,
    arg = "nd_tol"
  )
  .CheckCodes(
    x = ok_codes,
    arg = "ok_codes"
  )
  .CheckFlag(
    x = require_finite_fit,
    arg = "require_finite_fit"
  )
  .CheckPositive(
    x = hess_tol_abs,
    arg = "hess_tol_abs"
  )
  .CheckPositive(
    x = hess_tol_rel,
    arg = "hess_tol_rel"
  )
  .CheckFlag(
    x = check_condition,
    arg = "check_condition"
  )
  .CheckPositive(
    x = cond_max,
    arg = "cond_max"
  )
  .CheckFlag(
    x = silent,
    arg = "silent"
  )
  .CheckFlag(
    x = force,
    arg = "force"
  )
  out <- .MxHelperRun(
    model = model,
    grad_tol = grad_tol,
    nd_tol = nd_tol,
    ok_codes = ok_codes,
    require_finite_fit = require_finite_fit,
    hess_tol_abs = hess_tol_abs,
    hess_tol_rel = hess_tol_rel,
    check_condition = check_condition,
    cond_max = cond_max,
    silent = silent,
    force = force,
    ...
  )
  if (is.null(x = out)) {
    warning(
      "The fit failed: check the starting values and the model.",
      call. = FALSE
    )
  }
  out
}
