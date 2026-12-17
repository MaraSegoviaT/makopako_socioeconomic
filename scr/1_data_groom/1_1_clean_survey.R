#--------------------------------------------------------------------------------
# 1_1_clean_survey.R  Clean the visitor survey and build the expenditure flows
#--------------------------------------------------------------------------------
# Input:  input/socioeconomic_data_makopako.xlsx (original survey, never modified)
# Output: temp/survey_clean.rds (one row = one visitor questionnaire)
#
# Methods: undeclared costs are treated as missing, not zero.
# Local spending analyses use respondents with complete accommodation and food data.
#--------------------------------------------------------------------------------

library(readxl)
library(dplyr)

source("scr/0_setup.R")


# 1. Load the survey ------------------------------------------------------------
# 1.1. Read the original database------------------------------------------------
data <- read_excel(raw_file)

# Check that the columns used in the analysis are present
required_cols <- c("code", "date", "age", "sex", "job_group", "country", "province", "transport", "own_car", "rent_car", "furgo", "autocaravana", "tren", "avion", "transport_cost", "shark_driven", "d_stay", "accomodation_cost", "restaurant_cost", "birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak", "activities_cost", "sharktour_cost")
missing_cols <- setdiff(required_cols, names(data))
if (length(missing_cols) > 0) stop("Missing columns: ", paste(missing_cols, collapse = ", "))

# One row should be one questionnaire
nrow(data)
# Result: Pending verification.
# Interpretation: This is the full sample used for the visitor profile.


# 1.2. Records per year and ticket price-----------------------------------------
# Extract the survey year from the date (22 records have no date)
data$year <- as.integer(format(data$date, "%Y"))

# Cross-tabulate year and ticket price to document the price change
table(data$year, data$sharktour_cost, useNA = "ifany")
# Result: Pending verification.
# Interpretation: The higher price only occurs in the 2025 season, so its effect
# cannot be separated from that season and price periods are not compared.


# 2. Clean variables ------------------------------------------------------------
# 2.1. Convert text columns to numbers-------------------------------------------
# Age and restaurant cost contain "-" for unanswered questions; these become NA
data$age <- suppressWarnings(as.numeric(data$age))
data$food <- suppressWarnings(as.numeric(data$restaurant_cost))


# 2.2. Harmonise categorical answers---------------------------------------------
# Motivation was typed with mixed case ("si", "Si")
data$shark_driven <- tolower(trimws(data$shark_driven))

# Country and province names are standardised in lower case
data$country <- tolower(trimws(data$country))
data$province <- tolower(trimws(data$province))

# "euskadi" was written as a country by a few Spanish visitors
data$country[data$country == "euskadi"] <- "españa"


# 3. Missing expenditure --------------------------------------------------------
# 3.1. Count undeclared costs per category---------------------------------------
# Undeclared costs stay as NA: a visitor who travelled, slept or ate out spent money
n_total <- nrow(data)
missing_costs <- data.frame(category = c("transport", "accommodation", "food", "activities"), n_missing = c(sum(is.na(data$transport_cost)), sum(is.na(data$accomodation_cost)), sum(is.na(data$food)), sum(is.na(data$activities_cost))))
missing_costs$pct_missing <- round(100 * missing_costs$n_missing / n_total, 1)
print(missing_costs)
# Result: Pending verification.
# Interpretation: Means are conditional on declarants, so n differs by category.
# Activity zeros are kept as non-participation.


# 4. Expenditure flows ----------------------------------------------------------
# 4.1. Local third-party and total local spending--------------------------------
# Flow B (third-party) is only computed when both accommodation and food are known
complete_local <- !is.na(data$accomodation_cost) & !is.na(data$food)
data$third_party <- ifelse(complete_local, data$accomodation_cost + data$food + data$activities_cost, NA)

# Flow B + C: locally retained spending, adding the operator ticket
data$local_total <- data$third_party + data$sharktour_cost

# Number of respondents in the local spending analyses
sum(!is.na(data$local_total))
# Result: Pending verification.
# Interpretation: All local spending results refer to this subsample.


# 4.2. Number of complementary activities----------------------------------------
# Each activity column is 1 if the visitor did it; NA is read as not done
activity_cols <- c("birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak")
data$n_activities <- rowSums(data[, activity_cols] == 1, na.rm = TRUE)


# 5. Save -----------------------------------------------------------------------
file <- paste(temp_data, "survey_clean.rds", sep = "/")
saveRDS(data, file)
