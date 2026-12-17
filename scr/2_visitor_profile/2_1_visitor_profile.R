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

# Proportion with a 95% Wilson confidence interval (no continuity correction)
prop.test(n_students, n_job, correct = FALSE)
# Result: 476 of 848 visitors with a recorded occupation were students
# (56.1%; 95% CI 52.8-59.4%).
# Interpretation: Students are the largest occupational group.


# 2. Sex and age ----------------------------------------------------------------
# 2.1. Sex-----------------------------------------------------------------------
table(data$sex)
round(100 * prop.table(table(data$sex)), 1)
# Result: 703 men (53.7%) and 607 women (46.3%) of 1,310 who answered.
# Interpretation: The sample is balanced between sexes.


# 2.2. Age-----------------------------------------------------------------------
sum(!is.na(data$age))
mean(data$age, na.rm = TRUE)
sd(data$age, na.rm = TRUE)
range(data$age, na.rm = TRUE)
# Result: Mean age 35.78 years (SD 9.92; range 9-72; n = 1,339).
# Interpretation: Visitors are mostly young and middle-aged adults.


# 3. Origin ---------------------------------------------------------------------
# 3.1. Country of origin---------------------------------------------------------
# Percentages refer to the full sample (1,366), including unanswered origin
country_counts <- sort(table(data$country), decreasing = TRUE)
head(country_counts, 5)
round(100 * head(country_counts, 5) / nrow(data), 1)
# Result: Spain 1,084 (79.4%), Germany 91 (6.7%), France 60 (4.4%),
# Switzerland 22 (1.6%), United Kingdom 12 (0.9%).
# Interpretation: The market is mainly domestic and proximity-based.


# 3.2. Spanish provinces---------------------------------------------------------
province_counts <- sort(table(data$province[data$country %in% "españa"]), decreasing = TRUE)
head(province_counts, 5)
# Result: Pending verification (after merging spelling variants in 1_1, expect
# Bizkaia 199, Madrid 177, Barcelona 141 and Gipuzkoa 112).
# Interpretation: Visitors come both from the local province and from large cities.


# 4. Length of stay -------------------------------------------------------------
# 4.1. Days of stay and visitors without an overnight stay-----------------------
sum(!is.na(data$d_stay))
median(data$d_stay, na.rm = TRUE)
mean(data$d_stay, na.rm = TRUE)
sd(data$d_stay, na.rm = TRUE)

# Share of visitors reporting 0 nights, among those who answered
round(100 * mean(data$d_stay == 0, na.rm = TRUE), 1)
# Result: Median stay 1 day (mean 1.93, SD 2.82; n = 1,271); 15.2% did not stay
# overnight.
# Interpretation: Most visits are short, which limits local spending.
