#--------------------------------------------------------------------------------
# 3_2_expenditure_correlates.R  Length of stay and other correlates of spending
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed values for Results, "Length of stay and other correlates"
#
# Methods: Pearson correlation and linear regression for length of stay and number
# of activities; Welch's t-tests or one-way ANOVA between groups; key regressions
# repeated without the single most extreme record.
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Length of stay -------------------------------------------------------------
# 1.1. Correlation between stay and local spending-------------------------------
# Visitors with both length of stay and complete local spending
stay_data <- data %>% filter(!is.na(local_total), !is.na(d_stay))
nrow(stay_data)

cor.test(stay_data$d_stay, stay_data$local_total, method = "pearson")
# Result: r = 0.77 (95% CI 0.74-0.79; n = 1,024; p < 0.001).
# Interpretation: Longer stays go with higher local spending.


# 1.2. Regression of local spending on length of stay----------------------------
model_stay <- lm(local_total ~ d_stay, data = stay_data)
summary(model_stay)
# Result: €225.20 per day of stay (SE 5.86); R² = 0.59.
# Interpretation: Each extra day adds about €225 of local spending on average.


# 1.3. Same regression for third-party spending only-----------------------------
model_stay_3p <- lm(third_party ~ d_stay, data = stay_data)
summary(model_stay_3p)
# Result: €224.95 per day of stay; R² = 0.59.
# Interpretation: Almost all the stay effect goes to third-party businesses,
# because the ticket is nearly constant.


# 1.4. Sensitivity: remove the most extreme record-------------------------------
# The most extreme record is a 56-day stay with €20,000 of accommodation
extreme_row <- which.max(stay_data$accomodation_cost)
stay_data[extreme_row, c("code", "d_stay", "accomodation_cost", "local_total")]

stay_data_noext <- stay_data[-extreme_row, ]
model_stay_noext <- lm(local_total ~ d_stay, data = stay_data_noext)
summary(model_stay_noext)
cor(stay_data_noext$d_stay, stay_data_noext$local_total)
# Result: Without record 1145 (56 days, €20,000 accommodation): €123.50 per
# day (SE 4.75); R² = 0.40; r = 0.63.
# Interpretation: The slope roughly halves without one record, but the
# association remains strong; report both values.


# 2. International and domestic visitors ----------------------------------------
# 2.1. Stay and local spending by origin-----------------------------------------
# International = any recorded country other than Spain
data$origin <- ifelse(is.na(data$country), NA, ifelse(data$country == "españa", "domestic", "international"))

tapply(data$d_stay, data$origin, mean, na.rm = TRUE)
tapply(data$local_total, data$origin, median, na.rm = TRUE)

wilcox.test(local_total ~ origin, data = data)
# Result: Mean stay 4.33 (international) vs. 1.40 days (domestic); median local
# spending €540.00 vs. €280.00; Mann-Whitney W = 38,585, p < 0.001.
# Interpretation: International visitors stay longer and spend more locally.


# 3. Sex, age and motivation ----------------------------------------------------
# 3.1. Sex-----------------------------------------------------------------------
tapply(data$local_total, data$sex, mean, na.rm = TRUE)
t.test(local_total ~ sex, data = data)
# Result: Men €470.74, women €458.47; Welch t = -0.24, p = 0.81.
# Interpretation: Local spending does not differ by sex.


# 3.2. Age class-----------------------------------------------------------------
# Age classes (<=25, 26-35, 36-45, 46-55, 56+) are defined in 1_1
table(data$age_class)

model_age <- aov(local_total ~ age_class, data = data)
summary(model_age)
# Result: F(4, 1029) = 0.65, p = 0.63 (n = 1,034).
# Interpretation: Local spending does not differ between age classes.


# 3.3. Shark as main motivation--------------------------------------------------
# Share of visitors who came mainly for the shark, among those who answered
round(100 * mean(data$shark_driven == "si", na.rm = TRUE), 1)
sum(!is.na(data$shark_driven))

tapply(data$local_total, data$shark_driven, mean, na.rm = TRUE)
table(data$shark_driven[!is.na(data$local_total)])
t.test(local_total ~ shark_driven, data = data)
# Result: 89.0% of 1,354 came mainly for the shark; local spending €453.30
# (n = 946) vs. €565.91 (n = 107) for the rest; Welch t = 1.67, p = 0.10.
# Interpretation: Visitors who did not come mainly for the shark spent somewhat
# more, which supports noting that part of the trip value is not shark-driven.


# 4. Complementary activities ---------------------------------------------------
# 4.1. Participation-------------------------------------------------------------
round(100 * mean(data$n_activities == 0), 1)
mean(data$n_activities)

# Share of visitors doing each activity
activity_cols <- c("birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak")
sort(round(100 * colMeans(data[, activity_cols] == 1, na.rm = TRUE), 1), decreasing = TRUE)
# Result: 82.6% did no complementary activity (mean 0.21); surfing 4.5%,
# diving 4.4%, city tourism 3.5%, boat trips 2.9%, whale watching 2.7%.
# Interpretation: Uptake is low, and single activities are too rare to test.


# 4.2. Regression of local spending on number of activities----------------------
activity_data <- data %>% filter(!is.na(local_total))
model_act <- lm(local_total ~ n_activities, data = activity_data)
summary(model_act)
# Result: €292.16 per activity (SE 47.25); R² = 0.035.
# Interpretation: The effect is partly mechanical, because activity costs are
# part of local spending.


# 4.3. Sensitivity: remove the most extreme record-------------------------------
extreme_row <- which.max(activity_data$accomodation_cost)
model_act_noext <- lm(local_total ~ n_activities, data = activity_data[-extreme_row, ])
summary(model_act_noext)
# Result: €161.03 per activity without the extreme record (SE 25.86).
# Interpretation: As for length of stay, one record inflates the slope.
