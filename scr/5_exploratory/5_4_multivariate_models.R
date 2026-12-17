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


# 2. Local total spending -------------------------------------------------------
# 2.1. Full model----------------------------------------------------------------
model_full <- lm(local_total ~ d_stay + age + n_activities + country + ticket_period, data = model_data)
summary(model_full)
# Result: Pending verification.
# Interpretation: Check whether length of stay stays dominant once the other
# variables are included. Countries with one or two visitors give unstable
# coefficients, and residuals are strongly skewed.


# 3. Third-party spending -------------------------------------------------------
# 3.1. Same model without the ticket---------------------------------------------
model_third_party <- lm(third_party ~ d_stay + age + n_activities + country + ticket_period, data = model_data)
summary(model_third_party)
# Result: Pending verification.
# Interpretation: The ticket-period coefficient here is not affected by the
# ticket price itself.
