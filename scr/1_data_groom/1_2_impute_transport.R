#--------------------------------------------------------------------------------
# 1_2_impute_transport.R  Reconstruct missing transport costs
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: temp/survey_transport.rds (adds transport_mode and transport_rec)
#
# Methods: missing transport costs are reconstructed only where a
# comparable journey exists, using the median observed cost of journeys with the
# same origin and transport mode.
#   - Domestic visitors: car journeys and, where possible, air journeys.
#   - Train journeys are not imputed (few, heterogeneous observations).
#   - International visitors: only Germany-car, Germany-air, Switzerland-air and
#     UK-air.
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Classify the main transport mode -------------------------------------------
# 1.1. Assign one mode per visitor-----------------------------------------------
# Air takes priority (a flight plus a rental car is an air journey), then train,
# then any road vehicle; the rest is "other" (bus, ferry, taxi, unanswered)
transport_text <- tolower(data$transport)
is_air <- data$avion %in% 1 | grepl("avi", transport_text)
is_train <- data$tren %in% 1 | grepl("tren", transport_text)
is_car <- data$own_car %in% 1 | data$rent_car %in% 1 | data$furgo %in% 1 | data$autocaravana %in% 1 | grepl("coche|furgo|autocarav|car", transport_text)

data$transport_mode <- "other"
data$transport_mode[is_car] <- "car"
data$transport_mode[is_train] <- "train"
data$transport_mode[is_air] <- "air"

# Observed and missing transport costs by mode
table(data$transport_mode, observed = !is.na(data$transport_cost))
# Result: Pending verification.
# Interpretation: Car travellers often left the cost blank, which is why the
# reconstruction focuses on them.


# 2. Domestic visitors ----------------------------------------------------------
# 2.1. Median observed cost by province and mode---------------------------------
# Only car and air journeys from Spain are used as references
domestic_ref <- data %>%
  filter(country == "españa", transport_mode %in% c("car", "air"), !is.na(transport_cost)) %>%
  group_by(province, transport_mode) %>%
  summarise(median_cost = median(transport_cost), n_ref = n(), .groups = "drop")

print(domestic_ref, n = 20)
# Result: Pending verification.
# Interpretation: A province-mode median based on one journey is a weak reference;
# decide whether a minimum number of references was used originally.


# 2.2. Fill missing domestic costs-----------------------------------------------
# Join the reference median to each visitor with the same province and mode
data <- data %>% left_join(domestic_ref, by = c("province", "transport_mode"))

# Use the median only when the cost is missing and the visitor is domestic car or air
data$transport_rec <- data$transport_cost
fill_domestic <- is.na(data$transport_rec) & data$country %in% "españa" & data$transport_mode %in% c("car", "air") & !is.na(data$median_cost)
data$transport_rec[fill_domestic] <- data$median_cost[fill_domestic]

sum(fill_domestic)


# 3. International visitors -----------------------------------------------------
# 3.1. Fill the four homogeneous origin-mode combinations-------------------------
# Germany by car
sel <- data$country %in% "alemania" & data$transport_mode == "car"
data$transport_rec[sel & is.na(data$transport_cost)] <- median(data$transport_cost[sel], na.rm = TRUE)

# Germany by air
sel <- data$country %in% "alemania" & data$transport_mode == "air"
data$transport_rec[sel & is.na(data$transport_cost)] <- median(data$transport_cost[sel], na.rm = TRUE)

# Switzerland by air
sel <- data$country %in% "suiza" & data$transport_mode == "air"
data$transport_rec[sel & is.na(data$transport_cost)] <- median(data$transport_cost[sel], na.rm = TRUE)

# United Kingdom by air
sel <- data$country %in% "uk" & data$transport_mode == "air"
data$transport_rec[sel & is.na(data$transport_cost)] <- median(data$transport_cost[sel], na.rm = TRUE)


# 4. Check the reconstruction ---------------------------------------------------
# 4.1. Number of reconstructed costs and summary---------------------------------
n_observed <- sum(!is.na(data$transport_cost))
n_reconstructed <- sum(!is.na(data$transport_rec) & is.na(data$transport_cost))
n_with_cost <- sum(!is.na(data$transport_rec))

c(observed = n_observed, reconstructed = n_reconstructed, with_cost = n_with_cost)
summary(data$transport_rec)
# Result: Pending verification.
# Interpretation: These numbers are reported in Methods (n reconstructed, n with
# a cost) and Table 1 (mean and median transport). Visitors without a recorded
# province are matched to other journeys without a province by left_join().


# 5. Save -----------------------------------------------------------------------
data <- data %>% select(-median_cost, -n_ref)

file <- paste(temp_data, "survey_transport.rds", sep = "/")
saveRDS(data, file)
