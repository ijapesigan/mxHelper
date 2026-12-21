# Bounds of Variances on the Softplus Scale

Translates the lower or the upper bounds of the variances in
\\(\boldsymbol{D}\\) into bounds of the unconstrained diagonal elements,
for `d_lbound` and `d_ubound` of
[`MxHelperSigmaDiagFromLDLMxMatrix()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaDiagFromLDLMxMatrix.md)
and
[`MxHelperSigmaFromLDLMxMatrix()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaFromLDLMxMatrix.md).
Their algebras add \\(10^{-8}\\) to the softplus, so a free variance is
always above \\(10^{-8}\\): a bound at or below it is an error, and
\\(10^{-8}\\) is taken off the others, so that they hold for the
variance itself. The arguments are checked first; the internal version,
without checks, is the one other projects copy.

## Usage

``` r
MxHelperVarBound(p, val, free_val = NULL, arg = "val")
```

## Arguments

- p:

  Positive integer. Number of variances.

- val:

  Numeric vector or matrix, or `NULL`. Bounds of the variances: a vector
  of length `p`, or a `p` by `p` matrix whose diagonal is used. A single
  value is recycled; `NULL` or `NA` means none.

- free_val:

  Logical vector or matrix, or `NULL`. Which variances are free, in the
  same forms as `val`. `NULL` means all.

- arg:

  Character string. Name of the bound, for the error message.

## Value

Returns a numeric vector of length `p`, with `NA` where there is no
bound and for fixed variances.

## See also

Other Covariance Matrix Functions:
[`MxHelperInvLDL()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperInvLDL.md),
[`MxHelperInvSoftplus()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperInvSoftplus.md),
[`MxHelperLDL()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperLDL.md),
[`MxHelperSigmaDiagFromLDLMxMatrix()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaDiagFromLDLMxMatrix.md),
[`MxHelperSigmaDiagFromLDLSoftplusAlgebra()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaDiagFromLDLSoftplusAlgebra.md),
[`MxHelperSigmaFixed()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaFixed.md),
[`MxHelperSigmaFromLDLFixed()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaFromLDLFixed.md),
[`MxHelperSigmaFromLDLLogAlgebra()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaFromLDLLogAlgebra.md),
[`MxHelperSigmaFromLDLMxMatrix()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaFromLDLMxMatrix.md),
[`MxHelperSigmaFromLDLSoftplusAlgebra()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSigmaFromLDLSoftplusAlgebra.md),
[`MxHelperSoftplus()`](https://ijapesigan.github.io/mxHelper/reference/MxHelperSoftplus.md)

## Author

Ivan Jacob Agaloos Pesigan

## Examples

``` r
MxHelperVarBound(
  p = 2,
  val = c(NA, 0.1)
)
#> [1]        NA -2.252169
```
