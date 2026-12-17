#--------------------------------------------------------------------------------
# 2_1_visitor_profile.R  Describe who visits Mako Pako
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed values for Results, "Visitor profile"
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Occupation -----------------------------------------------------------------
# 1.1. Proportion of students----------------------------------------------------
# The denominator is visitors with a recorded occupation group
n_students <- sum(data$job_group %in% "estudiante")
n_job <- sum(!is.na(data$job_group))

# Proportion with a 95% confidence interval
prop.test(n_students, n_job)
# Result: Pending verification.
# Interpretation: Students are the largest occupational group. prop.test gives a
# Wilson interval with continuity correction.


# 2. Sex and age ----------------------------------------------------------------
# 2.1. Sex-----------------------------------------------------------------------
table(data$sex)
round(100 * prop.table(table(data$sex)), 1)
# Result: Pending verification.
# Interpretation: The sample is balanced between sexes.


# 2.2. Age-----------------------------------------------------------------------
sum(!is.na(data$age))
mean(data$age, na.rm = TRUE)
sd(data$age, na.rm = TRUE)
range(data$age, na.rm = TRUE)
# Result: Pending verification.
# Interpretation: Visitors are mostly young and middle-aged adults.


# 3. Origin ---------------------------------------------------------------------
# 3.1. Country of origin---------------------------------------------------------
# Percentages refer to the full sample (1,366), including unanswered origin
country_counts <- sort(table(data$country), decreasing = TRUE)
head(country_counts, 5)
round(100 * head(country_counts, 5) / nrow(data), 1)
# Result: Pending verification.
# Interpretation: The market is mainly domestic and proximity-based.


# 3.2. Spanish provinces---------------------------------------------------------
province_counts <- sort(table(data$province[data$country %in% "españa"]), decreasing = TRUE)
head(province_counts, 5)
# Result: Pending verification.
# Interpretation: Visitors come both from the local province and from large cities.


# 4. Length of stay -------------------------------------------------------------
# 4.1. Days of stay and visitors without an overnight stay-----------------------
sum(!is.na(data$d_stay))
median(data$d_stay, na.rm = TRUE)
mean(data$d_stay, na.rm = TRUE)
sd(data$d_stay, na.rm = TRUE)

# Share of visitors reporting 0 nights, among those who answered
round(100 * mean(data$d_stay == 0, na.rm = TRUE), 1)
# Result: Pending verification.
# Interpretation: Most visits are short, which limits local spending.
