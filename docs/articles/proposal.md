# Final Project Proposal

To: BST260 Teaching Team, Fall 2026

## Project Overview

For my final project, I want to look at geographic differences in public
health in the US. I chose two datasets, waterborne and cdcmurd. Although
they are about different public health issues, I think it would be
interesting to see how both of them vary across different regions.

## Waterborne Disease Outbreaks

My first question is whether some regions have more reported waterborne
disease outbreaks than others. I also want to see if the number of
people getting sick per outbreak is different across regions.

I will use state, year, primary_mode, and illnesses from the waterborne
dataset. I will only include records where the primary mode is water. I
plan to divide the states into four regions and compare them using
summary statistics, bar plots, and boxplots.

## Homicide Mortality

My second question is whether the differences in homicide death rates
between regions have changed over time.

For this part, I will use the cdcmurd dataset. The main variables I will
use are YEAR, Location, and Death.Rate. I will focus on 2014 to 2024
since there is a gap in the earlier years of the dataset.

I plan to calculate the average state death rate within each region and
make a line plot to compare the trends. I also want to use linear
regression to see if the trends are different across regions.

## Limitations

One limitation is that states have different population sizes and may
also have different ways of reporting disease outbreaks. A higher number
of reported outbreaks does not necessarily mean a higher risk of getting
sick.

There are also some missing values in both datasets. For the homicide
data, the same states are observed over multiple years, so the
observations may not be independent.

There could be other factors that explain the differences between
regions. Therefore, I will mainly focus on describing the patterns
rather than making causal conclusions.
