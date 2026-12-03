# Construct discovery result tables

These technical constructors attach a result-kind marker class to an
ordinary tibble. The resulting tables retain ordinary tibble dimensions,
truncation, and subsetting. The connector listing prints as "Available
connectors", one connector's data objects as "Connector catalog", and
search matches as "Search results". Empty connector catalogs and search
results print guidance instead of an empty table.

## Usage

``` r
new_tosi_connector_catalog(x)

new_tosi_dataset_catalog(x)

new_tosi_search_results(x)
```

## Arguments

- x:

  A tibble-like discovery result.

## Value

`x` as an ordinary tibble with its discovery result marker class.
