## ---- test-mxHelper-dot-links
lapply(
  X = 1,
  FUN = function(i,
                 text) {
    # not test_path(): it stops when the LaTeX documents run the tests
    path <- file.path("..", "..", "R")
    testthat::skip_if_not(
      condition = dir.exists(paths = path),
      message = "package sources not found"
    )
    testthat::test_that(
      desc = paste(text, "internal docs have no links to package topics"),
      code = {
        files <- list.files(
          path = path,
          pattern = "-(dot|check)\\.R$",
          full.names = TRUE
        )
        testthat::skip_if(
          condition = length(x = files) == 0,
          message = "no -dot.R or -check.R sources (installed or coverage copy)"
        )
        hits <- unlist(
          x = lapply(
            X = files,
            FUN = function(file) {
              lines <- readLines(con = file, warn = FALSE)
              found <- grepl(
                pattern = "^#'.*\\[[.A-Za-z0-9_]+\\(\\)\\]",
                x = lines
              )
              if (any(found)) {
                paste0(basename(path = file), ":", which(x = found))
              } else {
                character(length = 0)
              }
            }
          )
        )
        testthat::expect_equal(
          object = as.character(x = hits),
          expected = character(length = 0)
        )
      }
    )
  },
  text = "test-mxHelper-dot-links"
)
