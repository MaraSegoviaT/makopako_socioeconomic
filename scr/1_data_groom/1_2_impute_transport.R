#--------------------------------------------------------------------------------
# 1_2_impute_transport.R  Reconstruct missing transport costs
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: temp/survey_transport.rds (adds transport_rec, tc_imputed and mode flags)
#
# Methods: missing transport costs are replaced by the median declared cost of
# comparable visitors (transport_cost > 0), only where a comparable group exists:
#   - National car-only visitors: median of their distance zone (province).
#   - National air visitors: air-only and air + car medians.
#   - International: Germany car-only, Germany air, Switzerland air-only and
#     United Kingdom air, using same-country same-mode donors.
# Not imputed: national train or bus journeys, nationals without a declared mode,
# and international visitors without enough
# same-country same-mode donors (e.g. France car: 3 donors).
# transport_cost keeps the declared values; transport_rec holds declared +
# reconstructed values.
#--------------------------------------------------------------------------------

library(dplyr)
library(tidyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Transport mode and distance zone -------------------------------------------
# 1.1. Mode flags----------------------------------------------------------------
# National visitors (Spain, including "euskadi" recoded in 1_1)
data$is_national <- data$country %in% "españa"

# Road vehicle: own car, rental car, van or motorhome
data$is_car <- data$own_car == 1 | data$rent_car == 1 | replace_na(data$furgo, 0) == 1 | replace_na(data$autocaravana, 0) == 1

# Car-only journeys do not combine plane, train or bus
data$uses_other <- replace_na(data$avion, 0) == 1 | replace_na(data$tren, 0) == 1 | replace_na(data$bus, 0) == 1
data$is_car_only <- data$is_car & !data$uses_other

# Air journeys: plane only, or plane combined with a car, never with train or bus
data$has_avion <- replace_na(data$avion, 0) == 1
data$no_train_bus <- replace_na(data$tren, 0) != 1 & replace_na(data$bus, 0) != 1
data$avion_only <- data$has_avion & !data$is_car & data$no_train_bus
data$avion_car <- data$has_avion & data$is_car & data$no_train_bus


# 1.2. Distance zones for Spanish provinces--------------------------------------
# Province names as typed in the survey (including spelling variants)
basque_prov <- c("bizkaia", "vizcaya", "vizcay", "bilbao", "guipuzcoa", "guipuzcua", "guipuzkoa", "gipuzkoa", "alava", "araba", "pais_vasco", "huipuzcua")
north_prov <- c("madrid", "cantabria", "asturias", "burgos", "navarra", "la_rioja", "larioja", "zaragoza", "leon", "palencia", "calencia", "valladolid", "soria", "segovia", "huesca", "guadalajara", "castilla y león", "avila", "salamanca", "pontevedra", "a coruña", "coruña", "ourense", "galicia", "teruel", "cuenca", "ciudad real", "lleida", "lerida", "girona", "barcelona", "tarragona", "logroño")
south_prov <- c("valencia", "alicante", "castellon", "murcia", "sevilla", "malaga", "cadiz", "cordoba", "granada", "jaen", "almeria", "badajoz", "caceres", "toledo", "albacete", "baleares", "islas_baleares", "ibiza", "mallorca", "canarias", "las_palmas", "tenerife", "santa_cruz_de_tenerife", "lanzarote", "zomora")

# Basque Country (~100 km round trip), north + Madrid (~400-800 km) and
# south + Levante (~1,200-1,600 km); unmapped provinces stay NA
data$distance_zone <- NA
data$distance_zone[data$province %in% basque_prov] <- "basque_cercanias"
data$distance_zone[data$province %in% north_prov] <- "north_madrid"
data$distance_zone[data$province %in% south_prov] <- "south_levante"

table(data$distance_zone[data$is_national], useNA = "ifany")


# 2. National car-only visitors -------------------------------------------------
# 2.1. Donor medians by distance zone--------------------------------------------
# Donors: national car-only visitors who declared a positive transport cost
donors_car <- data %>% filter(is_national, is_car_only, !is.na(transport_cost), transport_cost > 0, !is.na(distance_zone))

zone_medians <- donors_car %>%
  group_by(distance_zone) %>%
  summarise(n_donors = n(), median_tc = median(transport_cost), mean_tc = round(mean(transport_cost), 1), q25_tc = quantile(transport_cost, 0.25), q75_tc = quantile(transport_cost, 0.75), .groups = "drop")

print(zone_medians)
# Result: Zone medians €20 (Basque Country, 54 donors), €100 (north + Madrid,
# 178 donors) and €100 (south + Levante, 28 donors).
# Interpretation: Medians are used because declared costs are right-skewed. The
# medians are consistent with shared-car travel at the official vehicle cost of
# €0.26 km⁻¹ (BOE-A-2023-16474).


# 2.2. Fill missing costs--------------------------------------------------------
# transport_rec starts as the declared cost; tc_imputed flags reconstructed values
data$transport_rec <- data$transport_cost
data$tc_imputed <- FALSE

# National car-only visitors with a missing cost and a mapped province
fill_car <- (data$is_national & data$is_car_only & is.na(data$transport_cost) & !is.na(data$distance_zone)) %in% TRUE
data$transport_rec[fill_car] <- zone_medians$median_tc[match(data$distance_zone[fill_car], zone_medians$distance_zone)]
data$tc_imputed[fill_car] <- TRUE

# Number of reconstructed costs by zone
table(data$distance_zone[fill_car])
# Result: 538 reconstructed costs (204 Basque Country, 280 north + Madrid, 54
# south + Levante).
# Interpretation: Car-only nationals are the largest group with missing costs,
# because driving is rarely perceived as a separate expense.


# 3. National air visitors ------------------------------------------------------
# 3.1. Donor medians-------------------------------------------------------------
# Air only (no car, train or bus)
donors_avion_only <- data$transport_cost[(data$is_national & data$avion_only & data$transport_cost > 0) %in% TRUE]
median_avion_only <- median(donors_avion_only)

# Air + car (no train or bus)
donors_avion_car <- data$transport_cost[(data$is_national & data$avion_car & data$transport_cost > 0) %in% TRUE]
median_avion_car <- median(donors_avion_car)

c(n_avion_only = length(donors_avion_only), median_avion_only = median_avion_only, n_avion_car = length(donors_avion_car), median_avion_car = median_avion_car)
# Result: Air only €150 (20 donors); air + car €115 (28 donors).
# Interpretation: These visitors mostly come from distant provinces and islands.


# 3.2. Fill missing costs--------------------------------------------------------
# Air-only nationals with a missing cost
fill_avion_only <- (data$is_national & data$avion_only & is.na(data$transport_rec)) %in% TRUE
data$transport_rec[fill_avion_only] <- median_avion_only
data$tc_imputed[fill_avion_only] <- TRUE

# Air + car nationals with a missing cost
fill_avion_car <- (data$is_national & data$avion_car & is.na(data$transport_rec)) %in% TRUE
data$transport_rec[fill_avion_car] <- median_avion_car
data$tc_imputed[fill_avion_car] <- TRUE

c(avion_only = sum(fill_avion_only), avion_car = sum(fill_avion_car))
# Result: 9 air-only and 21 air + car costs reconstructed.
# Interpretation: Air + train combinations are left missing (too few donors).


# 4. International visitors -----------------------------------------------------
# 4.1. Donor medians by country and mode-----------------------------------------
# Countries are not pooled because costs differ widely between them
# (e.g. car-only: France €120, Germany €295, Austria €400)

# Germany, car only
sel_de_car <- (!data$is_national & data$country == "alemania" & data$is_car & !data$has_avion & data$no_train_bus) %in% TRUE
median_de_car <- median(data$transport_cost[sel_de_car & data$transport_cost > 0], na.rm = TRUE)

# Germany, any journey including a plane
sel_de_av <- (!data$is_national & data$country == "alemania" & data$has_avion) %in% TRUE
median_de_av <- median(data$transport_cost[sel_de_av & data$transport_cost > 0], na.rm = TRUE)

# Switzerland, donors with any journey including a plane
sel_ch_av <- (!data$is_national & data$country == "suiza" & data$has_avion) %in% TRUE
median_ch_av <- median(data$transport_cost[sel_ch_av & data$transport_cost > 0], na.rm = TRUE)

# United Kingdom, any journey including a plane
sel_uk_av <- (!data$is_national & data$country == "uk" & data$has_avion) %in% TRUE
median_uk_av <- median(data$transport_cost[sel_uk_av & data$transport_cost > 0], na.rm = TRUE)

c(de_car = median_de_car, de_av = median_de_av, ch_av = median_ch_av, uk_av = median_uk_av)
# Result: Germany car €295, Germany air €550, Switzerland air €550, UK air €264.
# Interpretation: Only these four combinations have enough same-country,
# same-mode donors. France car (3 donors), Belgium car (1) and Switzerland car
# (0) are not imputed.


# 4.2. Fill missing costs--------------------------------------------------------
# Germany car only
fill_de_car <- sel_de_car & is.na(data$transport_rec)
data$transport_rec[fill_de_car] <- median_de_car

# Germany with a plane
fill_de_av <- sel_de_av & is.na(data$transport_rec)
data$transport_rec[fill_de_av] <- median_de_av

# Switzerland air only (no car, train or bus)
fill_ch_av <- sel_ch_av & (!data$is_car & data$no_train_bus) %in% TRUE & is.na(data$transport_rec)
data$transport_rec[fill_ch_av] <- median_ch_av

# United Kingdom with a plane
fill_uk_av <- sel_uk_av & is.na(data$transport_rec)
data$transport_rec[fill_uk_av] <- median_uk_av

# Flag the international reconstructions
data$tc_imputed[fill_de_car | fill_de_av | fill_ch_av | fill_uk_av] <- TRUE

c(de_car = sum(fill_de_car), de_av = sum(fill_de_av), ch_av = sum(fill_ch_av), uk_av = sum(fill_uk_av))
# Result: 8 Germany car, 11 Germany air, 2 Switzerland air and 1 UK air costs
# reconstructed (22 in total).


# 5. Check the reconstruction ---------------------------------------------------
# 5.1. Declared, reconstructed and remaining missing costs-----------------------
n_declared <- sum(!is.na(data$transport_cost))
n_reconstructed <- sum(data$tc_imputed)
n_with_cost <- sum(!is.na(data$transport_rec))
c(declared = n_declared, reconstructed = n_reconstructed, with_cost = n_with_cost, still_missing = sum(is.na(data$transport_rec)))

# Remaining missing costs by origin
table(national = data$is_national[is.na(data$transport_rec)])

summary(data$transport_rec)
# Result: 513 declared + 590 reconstructed = 1,103 visitors with a transport
# cost; 263 still missing (132 national, 131 international). Mean €141.8,
# median €100.
# Interpretation: These numbers are reported in Methods (declared,
# reconstructed and total with a cost) and Table 1 (mean and median transport).
# Remaining missing costs are nationals without a declared mode and
# international visitors without enough comparable donors.


# 6. Save -----------------------------------------------------------------------
file <- paste(temp_data, "survey_transport.rds", sep = "/")
saveRDS(data, file)
