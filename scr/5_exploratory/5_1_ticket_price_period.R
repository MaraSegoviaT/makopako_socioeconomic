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
# Result: 1,182 visitors at €180 (915 with local spending) and 184 at €200 (139),
# including the 22 undated records. Medians: €290 vs. €350 (local total).
# Interpretation: Raw third-party spending did not fall when the ticket rose;
# holding stay constant it is about €100 lower in 2025 (5_4), so a small
# compensation cannot be ruled out. The single-season confound remains.


# 2. Welch's t-tests ------------------------------------------------------------
# 2.1. Local total spending------------------------------------------------------
t.test(local_total ~ ticket_period, data = data)
# Result: €450.02 vs. €561.76; Welch t = -1.95, p = 0.052.
# Interpretation: Part of any difference is the €20 ticket itself.


# 2.2. Third-party spending------------------------------------------------------
t.test(third_party ~ ticket_period, data = data)
# Result: €270.02 vs. €361.76; Welch t = -1.60, p = 0.11.
# Interpretation: Not affected mechanically by the ticket price.


# 2.3. Length of stay------------------------------------------------------------
t.test(d_stay ~ ticket_period, data = data)
# Result: 1.80 vs. 2.77 days; Welch t = -3.83, p < 0.001.
# Interpretation: 2025 visitors stayed almost one day longer, pointing to a
# different visitor mix in that season.


# 2.4. Daily local spending------------------------------------------------------
t.test(daily_local_total ~ ticket_period, data = data)
# Result: €256.31 vs. €241.09 per day; Welch t = 0.82, p = 0.41.
# Interpretation: Spending per day did not change, so the higher 2025 spending
# comes from longer stays, not from the price; length of stay drives spending.
