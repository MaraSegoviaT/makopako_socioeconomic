#--------------------------------------------------------------------------------
# 5_4_multivariate_models.R  Joint model of local spending
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed models (exploratory, not reported in the manuscript)
#
# Linear models with stay, age, activities, country and ticket period together.
# The ticket period controls for the price change.
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Model data -----------------------------------------------------------------
# 1.1. Complete cases------------------------------------------------------------
# Visitors with local spending and all predictors recorded
model_data <- data %>% filter(!is.na(local_total), !is.na(d_stay), !is.na(age), !is.na(country), !is.na(ticket_period))
model_data$country <- factor(model_data$country)
nrow(model_data)
# Result: 995 visitors with complete data.


# 2. Local total spending -------------------------------------------------------
# 2.1. Full model----------------------------------------------------------------
model_full <- lm(local_total ~ d_stay + age + n_activities + country + ticket_period, data = model_data)
summary(model_full)
# Result: €250.94 per day of stay (p < 0.001); age €0.16 per year (p = 0.93);
# activities +€59.83 (p = 0.06); 2025 period -€82.61 (p = 0.11). Countries vs.
# Germany (reference): Spain +€459.10, France +€426.41, UK +€736.07, USA
# +€1,012.77 (all p < 0.001). R² = 0.63 (n = 995).
# Interpretation: Length of stay remains the dominant driver. For the same stay,
# Germans spend less than most origins (they spend a lot per visit because they
# stay longer). Coefficients for countries with one or two visitors are
# unstable, and residuals are strongly skewed.


# 3. Third-party spending -------------------------------------------------------
# 3.1. Same model without the ticket---------------------------------------------
model_third_party <- lm(third_party ~ d_stay + age + n_activities + country + ticket_period, data = model_data)
summary(model_third_party)
# Result: Same coefficients as the full model except the intercept and the 2025
# period: -€102.61 (p = 0.045).
# Interpretation: For the same stay, 2025 visitors spent about €100 less with
# third parties, a possible small compensation for the higher ticket that the
# raw comparison in 5_1 hides because 2025 stays were longer. It remains
# confounded with the 2025 season.
