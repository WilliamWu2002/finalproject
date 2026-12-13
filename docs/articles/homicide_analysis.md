# Regional Differences in Homicide Mortality

## Introduction

In this part of the project, I want to look at how homicide death rates
differ across regions in the US. I am also interested in whether these
differences have changed over time.

## Data

I use the cdcmurd dataset provided in the BST260 project template. The
dataset contains homicide death rates and the number of deaths for each
state in different years. The data was originally collected from the CDC
National Center for Health Statistics (NCHS) state mortality statistics.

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

data(cdcmurd)

head(cdcmurd)
```

      YEAR Location Death.Rate Deaths                              URL
    1 2024       AL       13.3    645 /nchs/state-stats/states/al.html
    2 2024       AK        7.7     56 /nchs/state-stats/states/ak.html
    3 2024       AZ        6.4    467 /nchs/state-stats/states/az.html
    4 2024       AR        8.5    247 /nchs/state-stats/states/ar.html
    5 2024       CA        4.5   1768 /nchs/state-stats/states/ca.html
    6 2024       CO        5.1    305 /nchs/state-stats/states/co.html

``` r

dim(cdcmurd)
```

    [1] 612   5

## Data Cleaning

The original dataset contains data from 2005 and 2014 to 2024. Since
there is a gap between 2005 and 2014, I will only use data from 2014 to
2024.I also remove observations with missing death rates.

``` r

murder_data <- cdcmurd |>
  filter(YEAR >= 2014, !is.na(Death.Rate))

dim(murder_data)
```

    [1] 536   5

``` r

colSums(is.na(murder_data))
```

          YEAR   Location Death.Rate     Deaths        URL
             0          0          0          0          0 

## Geographic Regions

Similar to my waterborne disease analysis, I divide the states into four
geographic regions.

``` r

murder_data$Region <- get_region(murder_data$Location)

table(murder_data$Region)
```


      Midwest Northeast     South      West
          129        82       187       138 

## Summary Statistics

I first compare the mean and median homicide death rates across the four
regions.

``` r

murder_summary <- murder_data |>
  group_by(Region) |>
  summarize(
    observations = n(),
    mean_rate = mean(Death.Rate),
    median_rate = median(Death.Rate),
    sd_rate = sd(Death.Rate)
  )

murder_summary
```

    # A tibble: 4 × 5
      Region    observations mean_rate median_rate sd_rate
      <chr>            <int>     <dbl>       <dbl>   <dbl>
    1 Midwest            129      5.87        5.7     2.74
    2 Northeast           82      3.45        3.15    1.78
    3 South              187     10.1         8.7     4.83
    4 West               138      5.19        4.55    2.81

## Homicide Death Rates by Region

``` r

ggplot(murder_data, aes(x = Region, y = Death.Rate)) +
  geom_boxplot(fill = "blue") +
  labs(
    title = "Homicide Death Rates by Region",
    x = "Region",
    y = "Death rate"
  ) +
  theme_minimal()
```

![](homicide_analysis_files/figure-html/unnamed-chunk-5-1.png)

## Changes over Time

To compare the trends, I calculate the average state-leveldeath rate for
each region in each year.

``` r

yearly_summary <- murder_data |>
  group_by(YEAR, Region) |>
  summarize(
    mean_rate = mean(Death.Rate),
    .groups = "drop"
  )

head(yearly_summary)
```

    # A tibble: 6 × 3
       YEAR Region    mean_rate
      <int> <chr>         <dbl>
    1  2014 Midwest        4.4
    2  2014 Northeast      3.2
    3  2014 South          7.35
    4  2014 West           3.85
    5  2015 Midwest        5.06
    6  2015 Northeast      3.39

``` r

ggplot(yearly_summary,
       aes(x = YEAR, y = mean_rate, color = Region)) +
  geom_line() +
  geom_point() +
  labs(
    title = "Homicide Death Rate Trends by Region",
    x = "Year",
    y = "Average state death rate",
    color = "Region"
  ) +
  theme_minimal()
```

![](homicide_analysis_files/figure-html/unnamed-chunk-7-1.png)

## Linear Regression

I use a linear regression model to explore whether the change in
homicide death rates over time differs across regions. The interaction
between year and region allows each region to have a different slope.

``` r

murder_data$year_centered <- murder_data$YEAR - 2014

murder_data$Region <- factor(murder_data$Region)

fit <- lm(Death.Rate ~ year_centered * Region,
          data = murder_data)

summary(fit)
```


    Call:
    lm(formula = Death.Rate ~ year_centered * Region, data = murder_data)

    Residuals:
        Min      1Q  Median      3Q     Max
    -6.5781 -2.1896 -0.6095  1.3249 21.4253

    Coefficients:
                                  Estimate Std. Error t value Pr(>|t|)
    (Intercept)                    5.06289    0.57435   8.815  < 2e-16 ***
    year_centered                  0.15891    0.09611   1.653   0.0988 .
    RegionNortheast               -1.68544    0.93969  -1.794   0.0734 .
    RegionSouth                    2.98096    0.74255   4.014 6.82e-05 ***
    RegionWest                    -0.87362    0.79142  -1.104   0.2702
    year_centered:RegionNortheast -0.14497    0.15288  -0.948   0.3434
    year_centered:RegionSouth      0.24451    0.12476   1.960   0.0505 .
    year_centered:RegionWest       0.04252    0.13328   0.319   0.7498
    ---
    Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1

    Residual standard error: 3.44 on 528 degrees of freedom
    Multiple R-squared:  0.3763,    Adjusted R-squared:  0.368
    F-statistic:  45.5 on 7 and 528 DF,  p-value: < 2.2e-16

## Results

After excluding data from 2005, there were 561 observations. I removed
25 observations with missing death rates, leaving 536 observations for
the analysis.

The South had the highest mean homicide death rate of 10.06, while the
Northeast had the lowest mean of 3.45. The Midwest and West were
relatively similar, with mean death rates of 5.87 and 5.19.

From the boxplot, the South also had more variation in death rates
comparefile.edit(“R/get_region.R”)d to the other regions.

Looking at the trends over time, the South had the highest average death
rate throughout the study period. There was a noticeable increase from
2019 to 2021, followed by a decrease in the following years.

The Northeast had relatively small changes over time. The Midwest and
West showed somewhat similar patterns, with an overall increase followed
by a recent decline.

## Regression Interpretation

The Midwest is the reference group in my regression model. The estimated
yearly increase in death rate for the Midwest is about 0.159.

To compare the slopes across regions, I add the interaction coefficients
to the coefficient for year_centered.

``` r

slopes <- data.frame(
  Region = c("Midwest", "Northeast", "South", "West"),
  Slope = c(
    coef(fit)[2],
    coef(fit)[2] + coef(fit)[6],
    coef(fit)[2] + coef(fit)[7],
    coef(fit)[2] + coef(fit)[8]
  )
)

slopes
```

         Region      Slope
    1   Midwest 0.15891226
    2 Northeast 0.01394323
    3     South 0.40342246
    4      West 0.20143060

The South had the largest estimated yearly increase of about 0.403,
while the Northeast had the smallest increase of about 0.014. However,
the interaction between year and South had a p-value of 0.0505, which is
slightly above 0.05. Therefore, I cannot conclude that the slope in the
South is significantly different from the Midwest at the 5% level.The
R-squared value is about 0.376, meaning that the model explains around
37.6% of the variation in homicide death rates.

## Discussion

One thing I noticed is that the South had consistently higher homicide
death rates than the other regions. The difference became larger around
2020 and 2021.

Although the regression shows an overall positive trend in the South,
the line plot shows that the death rate did not increase every year. It
actually decreased after 2021. A simple linear model may not fully
capture these changes over time.

## Limitations

There are several limitations in this analysis. First, I calculated the
average death rate across states without considering their population
sizes. This means that each state has the same weight in the regional
average.

Second, some death rates were missing and were excluded from the
analysis. This could affect the regional comparisons.

Another limitation is that the same states appear in multiple years, so
the observations may not be independent. This may affect the standard
errors and p-values from the regression model.

I also did not control for factors such as income, unemployment, or
other socioeconomic conditions.

## Conclusion

Homicide death rates differ across regions in the US. The South had the
highest average death rate, while the Northeast had the lowest.

The estimated time trends also differed across regions, with the South
showing the largest overall increase. However, the statistical evidence
for differences in slopes was limited.

This analysis helps describe regional patterns but does not explain what
causes these differences.

## AI Disclosure

I used ChatGPT to help with the following two technical questions

1.  How can I use an interaction term in a linear regression model to
    compare time trends across different regions?

2.  How can I calculate and interpret the slope for each region from the
    regression coefficients?

3.  ChatGPT also helped me turn the repeated geographic region
    assignment code into a reusable R function
