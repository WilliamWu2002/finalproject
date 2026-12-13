# Get geographic regions for US states

Assign US states to one of four geographic regions.

## Usage

``` r
get_region(state)
```

## Arguments

- state:

  A character vector of state names or abbreviations.

## Value

A character vector of geographic regions.

## Examples

``` r
get_region(c("California", "NY", "Texas", "IL"))
#> [1] "West"      "Northeast" "South"     "Midwest"  
```
