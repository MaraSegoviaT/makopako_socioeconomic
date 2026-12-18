#--------------------------------------------------------------------------------
# 3_3_comparison_table.R  Mako Pako vs. other shark-tourism destinations
#--------------------------------------------------------------------------------
# Input:  temp/survey_transport.rds (output of 1_2)
# Output: output/comparison_shark_tourism.csv
#
# Values for other destinations are taken from the cited studies; currencies were
# converted to euros (USD × 0.92, AUD × 0.60).
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_transport.rds", sep = "/")
data <- readRDS(file)


# 1. Mako Pako values -----------------------------------------------------------
# 1.1. Ticket, local spending, stay and retention--------------------------------
mp_ticket <- mean(data$sharktour_cost, na.rm = TRUE)
mp_local <- mean(data$local_total, na.rm = TRUE)
mp_daily <- mean(data$daily_local_total, na.rm = TRUE)
mp_stay <- mean(data$d_stay, na.rm = TRUE)

# Local retention as in 3_1 (mean transport vs. mean local spending)
mp_transport <- mean(data$transport_rec, na.rm = TRUE)
mp_retained <- 100 * mp_local / (mp_transport + mp_local)

round(c(ticket = mp_ticket, local = mp_local, daily = mp_daily, stay = mp_stay, retained_pct = mp_retained), 2)
# Result: Ticket €182.69, local spending €464.76, daily local spending €254.15,
# mean stay 1.93 days and 76.6% retained locally.
# Interpretation: These are the Mako Pako values entered in the comparison table.


# 2. Comparison table -----------------------------------------------------------
# 2.1. Destinations, species, interaction type and published spending-----------
# Destinations without a published spending value are not included
comparison <- data.frame(
  site = c("Bermeo, Spain (Mako Pako)", "Azores, Portugal", "French Polynesia", "Palau, Micronesia", "Fiji", "Maldives", "Australia"),
  species = c("Prionace glauca", "Prionace glauca", "Negaprion acutidens", "Carcharhinus amblyrhynchos", "Carcharhinus leucas", "Mixed reef sharks", "Mixed"),
  interaction_type = c("Pelagic boat encounter", "Pelagic boat encounter", "Reef dive", "Reef dive", "Reef dive", "Reef dive / snorkel", "Cage / reef dive"),
  tour_ticket_eur = c(round(mp_ticket, 2), 120, 130, NA, NA, NA, NA),
  mean_local_spend_eur = c(round(mp_local, 2), 600, 2760, 580, 792, 1261, 1055),
  local_retention = c(paste0(round(mp_retained, 1), "%"), NA, "<40%", "~60%", "~60%", "<30%", NA),
  reference = c("This study", "Torres et al. 2017", "Clua et al. 2011, 2013", "Vianna et al. 2010", "Vianna et al. 2011, 2012", "Vianna et al. 2018", "Huveneers et al. 2017"),
  stringsAsFactors = FALSE
)

print(comparison, row.names = FALSE)
# Result: Pending verification (Table 2; other destinations as in the manuscript).
# Interpretation: Mako Pako spending is in the lower range of shark tourism,
# consistent with short domestic visits, but a larger share stays local than in
# resort-based destinations. Published values are not fully comparable (some
# include travel or refer to whole trips).

file <- paste(output_data, "comparison_shark_tourism.csv", sep = "/")
write.csv(comparison, file, row.names = FALSE)
