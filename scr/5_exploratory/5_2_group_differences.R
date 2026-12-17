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
# Result: Pending verification.
# Interpretation: Many groups are small, so the test has little power and
# residuals are far from normal; treat as exploratory.


# 1.2. Daily local spending by occupation----------------------------------------
daily_by_job <- data %>%
  filter(!is.na(daily_local_total), !is.na(job_group)) %>%
  group_by(job_group) %>%
  summarise(n = n(), mean_daily = mean(daily_local_total), sd_daily = sd(daily_local_total), median_daily = median(daily_local_total), .groups = "drop") %>%
  arrange(desc(mean_daily))

print(daily_by_job, n = Inf)
# Result: Pending verification.
# Interpretation: Compare students (largest group) with employed groups.


# 2. Age class ------------------------------------------------------------------
# 2.1. Pairwise comparisons after the ANOVA in 3_2-------------------------------
model_age <- aov(local_total ~ age_class, data = data %>% filter(!is.na(age_class)))
TukeyHSD(model_age)
# Result: Pending verification.
# Interpretation: Only informative if the ANOVA in 3_2 suggested differences.


# 2.2. Daily local spending by age class-----------------------------------------
daily_by_age <- data %>%
  filter(!is.na(daily_local_total), !is.na(age_class)) %>%
  group_by(age_class) %>%
  summarise(n = n(), mean_daily = mean(daily_local_total), sd_daily = sd(daily_local_total), median_daily = median(daily_local_total), .groups = "drop")

print(daily_by_age)


# 3. Country of origin ----------------------------------------------------------
# 3.1. Local spending per country------------------------------------------------
spending_by_country <- data %>%
  filter(!is.na(country)) %>%
  group_by(country) %>%
  summarise(n = n(), n_transport = sum(!is.na(transport_cost)), mean_transport = mean(transport_cost, na.rm = TRUE), mean_third_party = mean(third_party, na.rm = TRUE), mean_local = mean(local_total, na.rm = TRUE), sd_local = sd(local_total, na.rm = TRUE), mean_daily = mean(daily_local_total, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(mean_local))

print(spending_by_country, n = Inf)
# Result: Pending verification.
# Interpretation: Most countries have very few visitors; means for them are
# unstable.


# 4. Motivation -----------------------------------------------------------------
# 4.1. Third-party spending, activities and stay by motivation-------------------
# Welch's t-tests between visitors who came mainly for the shark and the rest
t.test(third_party ~ shark_driven, data = data)
t.test(n_activities ~ shark_driven, data = data)
t.test(d_stay ~ shark_driven, data = data)
# Result: Pending verification.
# Interpretation: If non-shark-motivated visitors stay longer or do more
# activities, that explains their higher local spending (3_2).
