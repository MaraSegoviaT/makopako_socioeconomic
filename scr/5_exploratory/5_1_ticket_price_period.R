#--------------------------------------------------------------------------------
# 5_1_ticket_price_period.R  Spending before and after the ticket price change
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed comparisons (exploratory, not reported in the manuscript)
#
# The ticket rose from €180 (2021-2024) to €200 (2025). Because the new price
# only applies to one season, price and season effects cannot be separated;
# these comparisons are descriptive only.
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Summary by period ----------------------------------------------------------
# 1.1. Local spending and stay per period----------------------------------------
period_summary <- data %>%
  filter(!is.na(ticket_period)) %>%
  group_by(ticket_period) %>%
  summarise(n = n(), n_local = sum(!is.na(local_total)), mean_ticket = mean(sharktour_cost), mean_local = mean(local_total, na.rm = TRUE), sd_local = sd(local_total, na.rm = TRUE), median_local = median(local_total, na.rm = TRUE), mean_third_party = mean(third_party, na.rm = TRUE), mean_daily_local = mean(daily_local_total, na.rm = TRUE), mean_stay = mean(d_stay, na.rm = TRUE), .groups = "drop")

print(period_summary)
# Result: Pending verification.
# Interpretation: Inspect whether third-party spending fell when the ticket rose
# (visitors compensating), keeping in mind the single-season confound.


# 2. Welch's t-tests ------------------------------------------------------------
# 2.1. Local total spending------------------------------------------------------
t.test(local_total ~ ticket_period, data = data)
# Result: Pending verification.
# Interpretation: Part of any difference is the €20 ticket itself.


# 2.2. Third-party spending------------------------------------------------------
t.test(third_party ~ ticket_period, data = data)
# Result: Pending verification.
# Interpretation: Not affected mechanically by the ticket price.


# 2.3. Length of stay------------------------------------------------------------
t.test(d_stay ~ ticket_period, data = data)
# Result: Pending verification.
# Interpretation: A change in stay would point to a different visitor mix in 2025.


# 2.4. Daily local spending------------------------------------------------------
t.test(daily_local_total ~ ticket_period, data = data)
# Result: Pending verification.
# Interpretation: Spending per day removes the effect of stay length.
