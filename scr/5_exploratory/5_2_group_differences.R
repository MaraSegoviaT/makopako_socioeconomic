#--------------------------------------------------------------------------------
# 5_2_group_differences.R  Local spending by occupation, age, country and motivation
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed tables and tests (exploratory, not reported in the manuscript)
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Occupation -----------------------------------------------------------------
# 1.1. One-way ANOVA on local spending-------------------------------------------
model_job <- aov(local_total ~ job_group, data = data %>% filter(!is.na(job_group)))
summary(model_job)
# Result: F(25, 651) = 1.84, p = 0.008 (n = 677).
# Interpretation: Not reliable: many groups have one or two visitors (e.g.
# fishing, n = 2, with very high spending), residuals are far from normal, and
# "comunicación"/"comunicacion" are split by an accent. Not reported.


# 1.2. Daily local spending by occupation----------------------------------------
daily_by_job <- data %>%
  filter(!is.na(daily_local_total), !is.na(job_group)) %>%
  group_by(job_group) %>%
  summarise(n = n(), mean_daily = mean(daily_local_total), sd_daily = sd(daily_local_total), median_daily = median(daily_local_total), .groups = "drop") %>%
  arrange(desc(mean_daily))

print(daily_by_job, n = Inf)
# Result: Students €245 per day (median €200; n = 307); larger employed groups
# between €195 (biological sciences) and €354 (administration and finance).
# Interpretation: Students spend per day close to most employed groups.


# 2. Age class ------------------------------------------------------------------
# 2.1. Pairwise comparisons after the ANOVA in 3_2-------------------------------
model_age <- aov(local_total ~ age_class, data = data %>% filter(!is.na(age_class)))
TukeyHSD(model_age)
# Result: No pairwise difference between age classes (all adjusted p >= 0.61).
# Interpretation: Consistent with the non-significant ANOVA in 3_2.


# 2.2. Daily local spending by age class-----------------------------------------
daily_by_age <- data %>%
  filter(!is.na(daily_local_total), !is.na(age_class)) %>%
  group_by(age_class) %>%
  summarise(n = n(), mean_daily = mean(daily_local_total), sd_daily = sd(daily_local_total), median_daily = median(daily_local_total), .groups = "drop")

print(daily_by_age)
# Result: Mean daily local spending €240-302 across age classes (highest 46-55).


# 3. Country of origin ----------------------------------------------------------
# 3.1. Local spending per country------------------------------------------------
spending_by_country <- data %>%
  filter(!is.na(country)) %>%
  group_by(country) %>%
  summarise(n = n(), n_transport = sum(!is.na(transport_cost)), mean_transport = mean(transport_cost, na.rm = TRUE), mean_third_party = mean(third_party, na.rm = TRUE), mean_local = mean(local_total, na.rm = TRUE), sd_local = sd(local_total, na.rm = TRUE), mean_daily = mean(daily_local_total, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(mean_local))

print(spending_by_country, n = Inf)
# Result: Among countries with >= 20 visitors: Germany €1,400 per visitor (€181
# per day), Switzerland €650 (€139), France €431 (€289) and Spain €362 (€258).
# Interpretation: Most countries have very few visitors; means for them are
# unstable.


# 4. Motivation -----------------------------------------------------------------
# 4.1. Third-party spending, activities and stay by motivation-------------------
# Welch's t-tests between visitors who came mainly for the shark and the rest
t.test(third_party ~ shark_driven, data = data)
t.test(n_activities ~ shark_driven, data = data)
t.test(d_stay ~ shark_driven, data = data)
# Result: Not shark-motivated vs. shark-motivated: third-party spending €383.66
# vs. €270.62 (p = 0.10); activities 0.26 vs. 0.21 (p = 0.33); stay 1.64 vs.
# 1.97 days (p = 0.22).
# Interpretation: Their higher spending is not explained by longer stays or more
# activities, so they spend more per day; part of the trip value is not
# shark-driven.
