#' Get geographic regions for US states
#'
#' Assign US states to one of four geographic regions.
#'
#' @param state A character vector of state names or abbreviations.
#' @return A character vector of geographic regions.
#' @export
#'
#' @examples
#' get_region(c("California", "NY", "Texas", "IL"))

get_region <- function(state) {
  index <- match(state, datasets::state.name)
  
  missing <- is.na(index)
  index[missing] <- match(state[missing], datasets::state.abb)
  
  region <- as.character(datasets::state.region[index])
  
  region[which(state %in% c("District of Columbia", "DC"))] <- "South"
  region[which(region == "North Central")] <- "Midwest"
  
  return(region)
}
