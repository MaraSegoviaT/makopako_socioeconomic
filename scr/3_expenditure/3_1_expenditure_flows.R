#--------------------------------------------------------------------------------
# 3_1_expenditure_flows.R  Expenditure per visitor and local retention (Table 1)
#--------------------------------------------------------------------------------
# Input:  temp/survey_transport.rds (output of 1_2)
# Output: output/table1_expenditure.csv
#
# Flows (Methods): (A) transport = external leakage; (B) accommodation + food +
# activities = local third-party spending; (C) ticket = operator revenue.
# Locally retained spending = B + C.
# Monetary values are shown with two decimals throughout the manuscript.
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_transport.rds", sep = "/")
data <- readRDS(file)


# 1. Table 1: expenditure by category -------------------------------------------
# 1.1. Mean, median and n per category-------------------------------------------
# Each category uses its own declarants, so n differs between rows
table1 <- data.frame(
  category = c("Transport (observed)", "Transport (observed + reconstructed)", "Accommodation", "Food", "Complementary activities", "Shark tour ticket", "Local third-party spending", "Local total retained"),
  n = c(sum(!is.na(data$transport_cost)), sum(!is.na(data$transport_rec)), sum(!is.na(data$accomodation_cost)), sum(!is.na(data$food)), sum(!is.na(data$activities_cost)), sum(!is.na(data$sharktour_cost)), sum(!is.na(data$third_party)), sum(!is.na(data$local_total))),
  mean = c(mean(data$transport_cost, na.rm = TRUE), mean(data$transport_rec, na.rm = TRUE), mean(data$accomodation_cost, na.rm = TRUE), mean(data$food, na.rm = TRUE), mean(data$activities_cost, na.rm = TRUE), mean(data$sharktour_cost, na.rm = TRUE), mean(data$third_party, na.rm = TRUE), mean(data$local_total, na.rm = TRUE)),
  median = c(median(data$transport_cost, na.rm = TRUE), median(data$transport_rec, na.rm = TRUE), median(data$accomodation_cost, na.rm = TRUE), median(data$food, na.rm = TRUE), median(data$activities_cost, na.rm = TRUE), median(data$sharktour_cost, na.rm = TRUE), median(data$third_party, na.rm = TRUE), median(data$local_total, na.rm = TRUE))
)

# Two decimals for reporting
table1$mean <- round(table1$mean, 2)
table1$median <- round(table1$median, 2)
print(table1)
# Result: Means (medians): transport declared 205.49 (100.00; n = 513), declared +
# reconstructed 141.83 (100.00; n = 1,103), accommodation 182.76 (60.00; n = 1,102),
# food 81.44 (40.00; n = 1,108), activities 17.92 (0.00; n = 1,366), ticket 182.69
# (180.00; n = 1,366), third-party 282.12 (115.00) and local total 464.76 (300.00;
# n = 1,054).
# Interpretation: Distributions are strongly right-skewed (means far above
# medians), so medians are reported alongside means.

file <- paste(output_data, "table1_expenditure.csv", sep = "/")
write.csv(table1, file, row.names = FALSE)


# 1.2. Standard deviation of local spending--------------------------------------
sd(data$local_total, na.rm = TRUE)
sd(data$third_party, na.rm = TRUE)
# Result: SD 837.10 (local total) and 836.82 (third-party).
# Interpretation: The large SD reflects a few very high spenders.


# 1.3. Visitors spending nothing locally besides the ticket----------------------
# Among the 1,054 with complete local data, share with zero third-party spending
round(100 * mean(data$third_party == 0, na.rm = TRUE), 1)
# Result: 25.5% spent nothing locally besides the ticket.
# Interpretation: At least a quarter of visitors only paid for the tour.


# 1.4. Daily local spending------------------------------------------------------
# Visitors with complete local data who stayed at least one night
daily <- data$daily_local_total[!is.na(data$daily_local_total)]
round(c(n = length(daily), mean = mean(daily), sd = sd(daily), median = median(daily)), 2)
# Result: Mean 254.15 per day (SD 236.51; median 193.33; n = 854).
# Interpretation: Spending per day of stay, used to compare with destinations
# where visitors stay longer.


# 2. Local retention ------------------------------------------------------------
# 2.1. Transport share of estimated trip expenditure-----------------------------
# Ratio of mean transport to the sum of mean transport and mean local spending,
# as stated in Methods (the two means come from different subsamples)
mean_transport <- mean(data$transport_rec, na.rm = TRUE)
mean_local <- mean(data$local_total, na.rm = TRUE)

leakage_pct <- 100 * mean_transport / (mean_transport + mean_local)
retained_pct <- 100 - leakage_pct
round(c(leakage = leakage_pct, retained = retained_pct), 1)
# Result: Transport 23.4% of estimated trip expenditure; 76.6% retained locally.
# Interpretation: Most estimated trip spending stays in the local economy. This
# only counts transport as leakage; foreign-owned businesses are not measured.


# 2.2. Same share computed within visitors with both values (sensitivity)--------
# Restricting to visitors with both a transport and a local value avoids mixing
# subsamples; it is a sensitivity check, not the main estimate
both <- !is.na(data$transport_rec) & !is.na(data$local_total)
sum(both)
round(100 * mean(data$transport_rec[both]) / (mean(data$transport_rec[both]) + mean(data$local_total[both])), 1)
# Result: 24.0% leakage among the 901 visitors with both values.
# Interpretation: Close to the main estimate (23.4%), so retention does not
# depend on combining means from different subsamples.


# 2.3. Declared vs. reconstructed transport costs (sensitivity)------------------
# Leakage among visitors with a declared cost and among those with a
# reconstructed cost, both restricted to visitors with complete local data
declared <- !is.na(data$transport_cost) & !is.na(data$local_total)
imputed <- data$tc_imputed & !is.na(data$local_total)

round(c(n_declared = sum(declared), leakage_declared = 100 * mean(data$transport_cost[declared]) / (mean(data$transport_cost[declared]) + mean(data$local_total[declared])), n_imputed = sum(imputed), leakage_imputed = 100 * mean(data$transport_rec[imputed]) / (mean(data$transport_rec[imputed]) + mean(data$local_total[imputed]))), 1)
# Result: 26.4% leakage among declarants (n = 466) and 19.3% among visitors with
# a reconstructed cost (n = 435).
# Interpretation: Declarants include more international visitors with expensive
# journeys, so their leakage is expected to be higher; reconstructed costs bring
# in short domestic car journeys.
