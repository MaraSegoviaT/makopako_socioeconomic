#--------------------------------------------------------------------------------
# 1_3_transport_sensitivity.R  Extended transport imputation (sensitivity)
#--------------------------------------------------------------------------------
# Input:  temp/survey_transport.rds (output of 1_2)
# Output: printed comparison of leakage with the main and extended imputation
#
# Extended variant: national visitors who left the whole transport section blank
# (no mode ticked, no text) also receive the median of their distance zone.
# Most are from the Basque Country with short stays, the same profile as the
# car-only visitors imputed in 1_2. It assumes the mode from the province rather
# than from the answer, so it is only used as a sensitivity check.
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_transport.rds", sep = "/")
data <- readRDS(file)


# 1. Extended imputation --------------------------------------------------------
# 1.1. Nationals without a declared transport mode-------------------------------
# No road vehicle, plane, train or bus ticked, and no transport text; visitors who
# wrote "moto" or "taxi" are excluded because their cost structure differs
transport_text <- tolower(trimws(data$transport))
no_mode_national <- (data$is_national & is.na(data$transport_rec) & !data$is_car & !data$has_avion & data$no_train_bus & (is.na(transport_text) | transport_text == "na")) %in% TRUE

# Only those with a mapped province can receive a zone median
fill_no_mode <- no_mode_national & !is.na(data$distance_zone)

c(no_mode_national = sum(no_mode_national), with_zone = sum(fill_no_mode))
table(data$distance_zone[fill_no_mode])
# Result: Pending verification.
# Interpretation: Check that most are Basque visitors, which supports giving
# them the car-only median of their zone.


# 1.2. Zone medians (same donors as 1_2)-----------------------------------------
donors_car <- data %>% filter(is_national, is_car_only, !is.na(transport_cost), transport_cost > 0, !is.na(distance_zone))
zone_medians <- donors_car %>% group_by(distance_zone) %>% summarise(median_tc = median(transport_cost), .groups = "drop")


# 1.3. Fill missing costs--------------------------------------------------------
data$transport_sens <- data$transport_rec
data$transport_sens[fill_no_mode] <- zone_medians$median_tc[match(data$distance_zone[fill_no_mode], zone_medians$distance_zone)]

c(with_cost_main = sum(!is.na(data$transport_rec)), with_cost_extended = sum(!is.na(data$transport_sens)))


# 2. Effect on leakage ----------------------------------------------------------
# 2.1. Transport share with the main and the extended imputation-----------------
# Ratio of mean transport to mean transport + mean local spending (Methods)
mean_local <- mean(data$local_total, na.rm = TRUE)

leak_main <- 100 * mean(data$transport_rec, na.rm = TRUE) / (mean(data$transport_rec, na.rm = TRUE) + mean_local)
leak_extended <- 100 * mean(data$transport_sens, na.rm = TRUE) / (mean(data$transport_sens, na.rm = TRUE) + mean_local)

round(c(mean_transport_main = mean(data$transport_rec, na.rm = TRUE), mean_transport_extended = mean(data$transport_sens, na.rm = TRUE), leakage_main = leak_main, leakage_extended = leak_extended), 2)
# Result: Pending verification.
# Interpretation: Adding short-distance Basque visitors with a low cost lowers
# mean transport, so leakage can only decrease; if the change is small, the
# retention estimate does not depend on this assumption.
