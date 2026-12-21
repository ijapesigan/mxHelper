#' Bounds of Variances on the Softplus Scale
#'
#' Translates the lower or the upper bounds of the variances in
#' \eqn{\boldsymbol{D}} into bounds of the unconstrained diagonal
#' elements, for `d_lbound` and `d_ubound` of
#' [MxHelperSigmaDiagFromLDLMxMatrix()] and
#' [MxHelperSigmaFromLDLMxMatrix()].
#' Their algebras add \eqn{10^{-8}} to the softplus, so a free
#' variance is always above \eqn{10^{-8}}: a bound at or below it is an
#' error, and \eqn{10^{-8}} is taken off the others, so that they hold
#' for the variance itself.
#' The arguments are checked first; the internal version,
#' without checks, is the one other projects copy.
#'
#' @author Ivan Jacob Agaloos Pesigan
#'
#' @param p Positive integer.
#'   Number of variances.
#' @param val Numeric vector or matrix, or `NULL`.
#'   Bounds of the variances: a vector of length `p`, or a
#'   `p` by `p` matrix whose diagonal is used.
#'   A single value is recycled; `NULL` or `NA` means none.
#' @param free_val Logical vector or matrix, or `NULL`.
#'   Which variances are free, in the same forms as `val`.
#'   `NULL` means all.
#' @param arg Character string.
#'   Name of the bound, for the error message.
#'
#' @return Returns a numeric vector of length `p`, with `NA` where there is
#'   no bound and for fixed variances.
#'
#' @examples
#' MxHelperVarBound(
#'   p = 2,
#'   val = c(NA, 0.1)
#' )
#'
#' @family Covariance Matrix Functions
#' @keywords mxHelper
#' @export
MxHelperVarBound <- function(p,
                             val,
                             free_val = NULL,
                             arg = "val") {
  .CheckCount(
    x = p,
    arg = "p"
  )
  .CheckVal(
    x = val,
    arg = "val",
    mode = "numeric",
    na = TRUE
  )
  .CheckVal(
    x = free_val,
    arg = "free_val",
    mode = "logical",
    na = FALSE
  )
  .CheckString(
    x = arg,
    arg = "arg"
  )
  .MxHelperVarBound(
    p = p,
    val = val,
    free_val = free_val,
    arg = arg
  )
}
