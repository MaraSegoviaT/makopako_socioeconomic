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
# Empty cells and cells typed as "NA" are read as missing values
data <- read_excel(raw_file, na = c("", "NA"))

# Check that the columns used in the analysis are present
required_cols <- c("code", "date", "age", "sex", "job_group", "country", "province", "transport", "own_car", "rent_car", "furgo", "autocaravana", "bus", "tren", "avion", "transport_cost", "shark_driven", "d_stay", "accomodation_cost", "restaurant_cost", "birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak", "activities_cost", "sharktour_cost")
missing_cols <- setdiff(required_cols, names(data))
if (length(missing_cols) > 0) stop("Missing columns: ", paste(missing_cols, collapse = ", "))

# One row should be one questionnaire
nrow(data)
# Result: 1,366 questionnaires.
# Interpretation: This is the full sample used for the visitor profile.


# 1.2. Survey year and ticket period---------------------------------------------
# The date column has empty cells, so the year is taken from its first four
# characters; empty dates give NA without an error
data$year <- suppressWarnings(as.integer(substr(as.character(data$date), 1, 4)))

# The ticket price identifies the period, including the records without a date
data$ticket_period <- factor(ifelse(data$sharktour_cost == 180, "2021-2024 (EUR180)", ifelse(data$sharktour_cost == 200, "2025 (EUR200)", NA)), levels = c("2021-2024 (EUR180)", "2025 (EUR200)"))

# Cross-tabulate year and ticket price to document the price change
table(data$year, data$sharktour_cost, useNA = "ifany")
# Result: 386, 298, 311 and 187 records in 2021-2024 at €180; 162 in 2025 and
# 22 undated records at €200.
# Interpretation: The higher price only occurs in the 2025 season, so its effect
# cannot be separated from that season; price periods are only compared in the
# exploratory script 5_1.


# 2. Clean variables ------------------------------------------------------------
# 2.1. Convert text columns to numbers-------------------------------------------
# Age and restaurant cost contain "-" for unanswered questions; these become NA
data$age <- suppressWarnings(as.numeric(data$age))
data$food <- suppressWarnings(as.numeric(data$restaurant_cost))


# 2.2. Harmonise categorical answers---------------------------------------------
# Motivation was typed with mixed case ("si", "Si")
data$shark_driven <- tolower(trimws(data$shark_driven))

# Sex and occupation group without surrounding spaces
data$sex <- trimws(data$sex)
data$job_group <- trimws(data$job_group)

# Country and province names are standardised in lower case
data$country <- tolower(trimws(data$country))
data$province <- tolower(trimws(data$province))

# "euskadi" was written as a country by a few Spanish visitors
data$country[data$country == "euskadi"] <- "españa"

# Spelling variants of the same province are merged under one name; regions
# (e.g. "pais_vasco", "galicia") are left as written. All merged names fall in
# the same distance zone as their variants (1_2)
data$province[data$province %in% c("vizcaya", "vizcay", "bilbao")] <- "bizkaia"
data$province[data$province %in% c("guipuzcoa", "guipuzkoa", "guipuzcua", "huipuzcua")] <- "gipuzkoa"
data$province[data$province %in% "alava"] <- "araba"
data$province[data$province %in% "larioja"] <- "la_rioja"
data$province[data$province %in% "coruña"] <- "a coruña"
data$province[data$province %in% "lerida"] <- "lleida"
data$province[data$province %in% c("islas_baleares", "mallorca", "ibiza")] <- "baleares"
data$province[data$province %in% "tenerife"] <- "santa_cruz_de_tenerife"
data$province[data$province %in% "lanzarote"] <- "las_palmas"

# Age classes used in the age comparisons
data$age_class <- cut(data$age, breaks = c(0, 25, 35, 45, 55, 100), labels = c("<=25", "26-35", "36-45", "46-55", "56+"))


# 3. Missing expenditure --------------------------------------------------------
# 3.1. Count undeclared costs per category---------------------------------------
# Undeclared costs stay as NA: a visitor who travelled, slept or ate out spent money
n_total <- nrow(data)
missing_costs <- data.frame(category = c("transport", "accommodation", "food", "activities"), n_missing = c(sum(is.na(data$transport_cost)), sum(is.na(data$accomodation_cost)), sum(is.na(data$food)), sum(is.na(data$activities_cost))))
missing_costs$pct_missing <- round(100 * missing_costs$n_missing / n_total, 1)
print(missing_costs)
# Result: Undeclared costs: transport 853 (62.4%), accommodation 264 (19.3%),
# food 258 (18.9%), activities 0.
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
# Result: 1,054 visitors with complete local spending.
# Interpretation: All local spending results refer to this subsample.


# 4.2. Daily local spending------------------------------------------------------
# Only for visitors who stayed at least one night (no division by zero)
data$daily_local_total <- ifelse(data$d_stay > 0, data$local_total / data$d_stay, NA)
data$daily_third_party <- ifelse(data$d_stay > 0, data$third_party / data$d_stay, NA)


# 4.3. Total declared spending (origin maps)-------------------------------------
# Sum of the four declared categories without the ticket; NA if any is missing.
# Used by the origin maps (2_2)
data$total_spending <- data$transport_cost + data$accomodation_cost + data$food + data$activities_cost


# 4.4. Number of complementary activities----------------------------------------
# Each activity column is 1 if the visitor did it; NA is read as not done
activity_cols <- c("birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak")
data$n_activities <- rowSums(data[, activity_cols] == 1, na.rm = TRUE)


# 5. Save -----------------------------------------------------------------------
file <- paste(temp_data, "survey_clean.rds", sep = "/")
saveRDS(data, file)
