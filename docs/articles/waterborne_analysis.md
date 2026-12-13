# Regional Differences in Waterborne Disease

## Introduction

In this part of the project, I want to look at how reported waterborne
disease outbreaks differ across regions in the US. I am mainly
interested in the number of outbreaks and the number of people getting
sick in each outbreak.

## Data

The waterborne dataset contains records of disease outbreaks. For this
analysis, I will focus on outbreaks where water is the primary mode of
transmission.

``` r

library(finalproject)
library(dplyr)
```


    Attaching package: 'dplyr'

    The following objects are masked from 'package:stats':

        filter, lag

    The following objects are masked from 'package:base':

        intersect, setdiff, setequal, union

``` r

library(ggplot2)

data(waterborne)
```

The data comes from the CDC outbreak surveillance data rovided in the
BST260 project template.

The original dataset contains 66,713 records. After selecting water as
the primary mode of transmission, 3,106 records remained. I excluded
another 25 records that could not be assigned to one of the four US
regions.

The final dataset contains 3,081 records from 1971 to 2023. There were
no missing values in the selected variables.

## Data Cleaning

The original dataset is stored as a list. I first extract the variables
that are needed for my analysis.

``` r

water_data <- data.frame(
  year = sapply(waterborne, function(x)
    if (is.null(x$year)) NA else x$year),
  state = sapply(waterborne, function(x)
    if (is.null(x$state)) NA else x$state),
  primary_mode = sapply(waterborne, function(x)
    if (is.null(x$primary_mode)) NA else x$primary_mode),
  illnesses = sapply(waterborne, function(x)
    if (is.null(x$illnesses)) NA else x$illnesses)
)

water_data$year <- as.numeric(water_data$year)
water_data$illnesses <- as.numeric(water_data$illnesses)

water_data <- water_data |>
  filter(primary_mode == "Water")

head(water_data)
```

      year      state primary_mode illnesses
    1 1971 California        Water         2
    2 1971    Alabama        Water         3
    3 1971   Arkansas        Water        98
    4 1971   Missouri        Water         2
    5 1971     Oregon        Water       200
    6 1971    Vermont        Water         3

``` r

dim(water_data)
```

    [1] 3106    4

## Geographic Regions

The dataset includes records from US states, territories, and outbreaks
involving multiple states. Since I want to compare four geographic
regions, I will focus on the 50 states and Washington, DC.

``` r

water_data$Region <- get_region(water_data$state)

water_data <- water_data |>
  filter(!is.na(Region))

table(water_data$Region)
```


      Midwest Northeast     South      West
          938       660       835       648 

``` r

dim(water_data)
```

    [1] 3081    5

## Summary Statistics

I first compare the number of reported outbreaks and the number of
illnesses across the four regions.

``` r

region_summary <- water_data |>
  group_by(Region) |>
  summarize(
    outbreaks = n(),
    total_illnesses = sum(illnesses),
    mean_illnesses = mean(illnesses),
    median_illnesses = median(illnesses)
  )

region_summary
```

    # A tibble: 4 × 5
      Region    outbreaks total_illnesses mean_illnesses median_illnesses
      <chr>         <int>           <dbl>          <dbl>            <dbl>
    1 Midwest         938          437246          466.               8
    2 Northeast       660           69091          105.              13
    3 South           835           63464           76.0              5
    4 West            648           62361           96.2             13.5

## Number of Reported Outbreaks

``` r

ggplot(region_summary, aes(x = Region, y = outbreaks)) +
  geom_col(fill = "red") +
  labs(
    title = "Reported Waterborne Disease Outbreaks by Region",
    x = "Region",
    y = "Number of outbreaks"
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-5-1.png)

## Size of Outbreaks

The mean number of illnesses is much higher than the median. This
suggests that a small number of large outbreaks may have a strong effect
on the mean. I use a log scale to make the distribution easier to
compare across regions.

``` r

ggplot(water_data, aes(x = Region, y = illnesses)) +
  geom_boxplot(fill = "blue") +
  scale_y_log10() +
  labs(
    title = "Number of Illnesses per Outbreak by Region",
    x = "Region",
    y = "Number of illnesses (log scale)"
  ) +
  theme_minimal()
```

![](waterborne_analysis_files/figure-html/unnamed-chunk-6-1.png)

## Effect of the Largest Outbreak

One thing I noticed is that the mean number of illnesses in the Midwest
is much higher than its median. I want to see how much the largest
outbreak affects the mean.

``` r

water_data |>
  arrange(desc(illnesses)) |>
  head(5)
```

      year        state primary_mode illnesses    Region
    1 1993    Wisconsin        Water    403000   Midwest
    2 1987      Georgia        Water     13000     South
    3 1983 Pennsylvania        Water     11400 Northeast
    4 1980        Texas        Water      8000     South
    5 2007         Utah        Water      5697      West

``` r

water_data |>
  filter(Region == "Midwest") |>
  summarize(
    original_mean = mean(illnesses),
    adjusted_mean = (sum(illnesses) - max(illnesses)) /
      (n() - 1),
    median_illnesses = median(illnesses)
  )
```

      original_mean adjusted_mean median_illnesses
    1      466.1471      36.54856                8

The largest outbreak in the dataset occurred in Wisconsin in 1993, with
403,000 reported illnesses.

After removing this one outbreak, the mean number of illnesses in the
Midwest decreased from 466.15 to 36.55. You can seehow much one
observation could affect the average.

This is a good example of why the median can be more useful when
describing a typical outbreak. I still keep this observation in the main
analysis because there is no reason based on the current data to
consider it an error.

## Results

After data cleaning, there were 3,081 outbreak records included in the
analysis.

The Midwest had the highest number of reported outbreaks (938), followed
by the South (835). The Northeast and West had fewer reported outbreaks,
with 660 and 648, respectively.

However, the results were different when I looked at the number of
illnesses per outbreak. The West had the highest median of 13.5,
followed by the Northeast with a median of 13. The South had the lowest
median of 5.

The Midwest had a much higher mean than the other regions, but its
median was only 8. From the boxplot, we can see that there was one
extremely large outbreak in the Midwest. This helps explain why the mean
is so high.

## Discussion

I found it interesting that the region with the most reported outbreaks
did not have the highest median number of illnesses per outbreak.

The results also show why it is important to look at both the mean and
median. In this case, the mean can be strongly affected by a few large
outbreaks and may not represent the size of a typical outbreak very
well.

## Limitations

One limitation is that the four regions have different population sizes
and different numbers of states. Therefore, comparing the total number
of outbreaks does not directly tell us which region has a higher risk of
waterborne disease.

Reporting practices may also differ across states and change over time.
Since the data covers more than 50 years, these changes could affect the
results. I did not control for other factors such as climate,n
population size, or water quality.

## Conclusion

The number and size of reported waterborne disease outbreaks differ
across regions in the US. The Midwest had the most reported outbreaks,
while the West and Northeast had larger median outbreak sizes.

The results describe geographic patterns in reported outbreaks, but they
do not explain what causes these differences.

## AI Disclosure

I used ChatGPT to help with the following two technical questions
(summarized from my interaction):

1.  How can I extract selected variables from a nested list in R when
    some records have missing fields?

2.  How can I group US states into four geographic regions using
    state.name and state.region in R?
