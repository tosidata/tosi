## -- Discovery result S3 classes ---------------------------------------------

#' Construct discovery result tables
#'
#' These technical constructors attach a result-kind marker class to an
#' ordinary tibble. The resulting tables retain ordinary tibble dimensions,
#' truncation, and subsetting. The connector listing prints as
#' "Available connectors", one connector's data objects as "Connector catalog",
#' and search matches as "Search results". Empty connector catalogs and search
#' results print guidance instead of an empty table.
#'
#' @param x A tibble-like discovery result.
#'
#' @return `x` as an ordinary tibble with its discovery result marker class.
#' @name discovery-results
#' @keywords internal
NULL

#' @rdname discovery-results
#' @export
new_tosi_connector_catalog <- function(x) {
  tibble::new_tibble(x, class = "tosi_connector_catalog")
}

#' @rdname discovery-results
#' @export
new_tosi_dataset_catalog <- function(x) {
  tibble::new_tibble(x, class = "tosi_dataset_catalog")
}

#' @rdname discovery-results
#' @export
new_tosi_search_results <- function(x) {
  tibble::new_tibble(x, class = "tosi_search_results")
}

#' @export
print.tosi_dataset_catalog <- function(x, ...) {
  if (nrow(x) > 0L) {
    return(NextMethod())
  }
  cat_line(
    col_yellow("! "),
    col_cyan(style_bold("No data objects found in this catalog. ")),
    style_dim("Try a shorter path or browse the connector.")
  )
  invisible(x)
}

#' @export
print.tosi_search_results <- function(x, ...) {
  if (nrow(x) > 0L) {
    return(NextMethod())
  }
  cat_line(
    col_yellow("! "),
    col_cyan(style_bold("No matching data objects found. ")),
    style_dim("Try broader search terms.")
  )
  invisible(x)
}

## -- Pillar summaries ---------------------------------------------------------

#' @importFrom pillar tbl_sum
#' @export
tbl_sum.tosi_connector_catalog <- function(x, ...) {
  summary <- NextMethod()
  names(summary)[[1]] <- col_cyan(style_bold("Available connectors"))
  summary
}

#' @export
tbl_sum.tosi_dataset_catalog <- function(x, ...) {
  summary <- NextMethod()
  names(summary)[[1]] <- col_cyan(style_bold("Connector catalog"))
  summary
}

#' @export
tbl_sum.tosi_search_results <- function(x, ...) {
  summary <- NextMethod()
  names(summary)[[1]] <- col_cyan(style_bold("Search results"))
  summary
}
