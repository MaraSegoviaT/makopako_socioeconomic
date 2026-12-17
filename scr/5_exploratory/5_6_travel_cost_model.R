#--------------------------------------------------------------------------------
# 5_6_travel_cost_model.R  Zonal travel cost model and consumer surplus
#--------------------------------------------------------------------------------
# Input:  input/socioeconomic_data_makopako.xlsx (original survey)
# Output: output/ztc_demand_curve.png (exploratory, not reported in the manuscript)
#
# Visits per zone (local, national, international) are modelled against the mean
# travel cost with a quasi-Poisson model and the zone population as offset.
# Consumer surplus per visit = -1 / cost coefficient.
# NOTE: this model has its own cost cleaning (undeclared costs set to 0 and then
# excluded) and only three zones, so it is a rough illustration.
#--------------------------------------------------------------------------------

library(readxl)
library(dplyr)
library(ggplot2)

source("scr/0_setup.R")


# 1. Travel cost data -----------------------------------------------------------
# 1.1. Read and clean costs------------------------------------------------------
data <- read_excel(raw_file, na = c("", "NA"))

# Remove "€" signs and commas, and set undeclared costs to 0
data$travel_cost <- suppressWarnings(as.numeric(gsub("[^0-9\\.]", "", gsub(",", ".", gsub("€", "", as.character(data$transport_cost))))))
data$travel_cost[is.na(data$travel_cost)] <- 0

data$country <- tolower(as.character(data$country))
data$province <- tolower(as.character(data$province))


# 1.2. Zones---------------------------------------------------------------------
# Local = Bizkaia; national = rest of Spain; international = other countries
data$zone <- ifelse(data$country %in% c("españa", "spain") & data$province %in% "bizkaia", "local", ifelse(data$country %in% c("españa", "spain"), "national", "international"))


# 1.3. Remove zero and extreme costs---------------------------------------------
# Only declared positive costs below the 99th percentile are kept
cost_q99 <- quantile(data$travel_cost, 0.99, na.rm = TRUE)
data <- data %>% filter(travel_cost > 0 & travel_cost < cost_q99)
table(data$zone)


# 2. Zonal model ----------------------------------------------------------------
# 2.1. Visits, mean cost and population per zone---------------------------------
# Populations are approximate: Bizkaia, Spain and Europe
zonal_data <- data %>% group_by(zone) %>% summarise(visits = n(), mean_cost = mean(travel_cost), .groups = "drop")
zonal_data$population <- ifelse(zonal_data$zone == "local", 1150000, ifelse(zonal_data$zone == "national", 47000000, 300000000))

print(zonal_data)


# 2.2. Quasi-Poisson model-------------------------------------------------------
model_ztcm <- glm(visits ~ mean_cost + offset(log(population)), family = quasipoisson(link = "log"), data = zonal_data)
summary(model_ztcm)
# Result: Pending verification.
# Interpretation: With three zones the model has one residual degree of freedom;
# the cost coefficient is very uncertain.


# 2.3. Consumer surplus per visit------------------------------------------------
# Only defined when the cost coefficient is negative
beta <- coef(model_ztcm)["mean_cost"]
consumer_surplus <- ifelse(beta < 0, -1 / beta, NA)
round(consumer_surplus, 2)
# Result: Pending verification.
# Interpretation: Rough willingness to pay above travel cost; not robust enough
# to report without more zones.


# 3. Demand curve ---------------------------------------------------------------
# 3.1. Predicted visits across travel costs--------------------------------------
demand_curve <- data.frame(mean_cost = seq(min(zonal_data$mean_cost), max(zonal_data$mean_cost) * 1.5, length.out = 100))
demand_curve$population <- mean(zonal_data$population)
demand_curve$pred_visits <- predict(model_ztcm, newdata = demand_curve, type = "response")

ztc_plot <- ggplot() +
  geom_point(data = zonal_data, aes(x = mean_cost, y = visits), size = 3) +
  geom_line(data = demand_curve, aes(x = mean_cost, y = pred_visits), linewidth = 1) +
  labs(title = "Zonal Travel Cost Demand Curve", x = "Travel Cost (€)", y = "Number of Visits") +
  theme_minimal()

print(ztc_plot)
ggsave(paste(output_data, "ztc_demand_curve.png", sep = "/"), plot = ztc_plot, width = 6, height = 6, dpi = 500)
