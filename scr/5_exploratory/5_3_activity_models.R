#--------------------------------------------------------------------------------
# 5_3_activity_models.R  Complementary activities and local spending
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed models (exploratory, not reported in the manuscript)
#
# Activity costs are part of local spending, so positive effects are partly
# mechanical. Several activities have very few participants.
#--------------------------------------------------------------------------------

library(dplyr)
library(broom)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)

activity_cols <- c("birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak")


# 1. Participation --------------------------------------------------------------
# 1.1. Number of activities per visitor------------------------------------------
table(data$n_activities)
round(c(mean = mean(data$n_activities), sd = sd(data$n_activities)), 3)
# Result: 1,128 visitors did no activity, 193 one, 38 two, 5 three and 2 four
# (mean 0.21, SD 0.51).


# 1.2. Co-occurrence between activities------------------------------------------
# Correlation between the 0/1 participation columns (NA read as not done)
activity_matrix <- data[, activity_cols]
activity_matrix[is.na(activity_matrix)] <- 0
round(cor(activity_matrix), 2)
# Result: All correlations are weak (<= 0.22); the highest are boat trips with
# diving (0.22) and whale watching with diving (0.18).
# Interpretation: Positive correlations show activities done together (e.g.
# water sports).


# 2. Effect of each activity ----------------------------------------------------
# 2.1. One regression per activity-----------------------------------------------
# Local spending regressed on each activity separately; one row per activity
activity_effects <- data.frame()
for (act in activity_cols) {

  # Fit the model for this activity
  model <- lm(data$local_total ~ data[[act]])

  # Keep the slope, its p-value and the number of participants
  slope_row <- tidy(model)[2, c("estimate", "p.value")]
  slope_row$activity <- act
  slope_row$n_participants <- sum(data[[act]] == 1, na.rm = TRUE)
  activity_effects <- rbind(activity_effects, slope_row)
}

activity_effects <- activity_effects %>% arrange(p.value)
print(activity_effects)
# Result: Largest effects for birdwatching (+€2,174; n = 12), surfing (+€625;
# n = 62), snorkelling (+€1,285; n = 4) and boat trips (+€371; n = 40); the rest
# are not significant.
# Interpretation: Nine tests without correction. Effects for activities with few
# participants are driven by single visitors: record 1145 (56 days, €20,000
# accommodation) did birdwatching, which explains its effect. Surfing is the only
# effect backed by a reasonable sample.


# 2.2. All activities in one model-----------------------------------------------
model_activities <- lm(local_total ~ birdw + boat + whale + cities + trekking + diving + snorkell + surf + kayak, data = data)
summary(model_activities)
# Result: Birdwatching (+€2,125), surfing (+€583) and snorkelling (+€1,057)
# remain significant; R² = 0.11 (n = 1,052).
# Interpretation: Each coefficient is the difference associated with one
# activity holding the others constant.


# 3. Motivation × activities ----------------------------------------------------
# 3.1. Interaction model---------------------------------------------------------
# Does the effect of activities on spending differ for shark-motivated visitors?
model_interaction <- lm(local_total ~ d_stay + n_activities + shark_driven + n_activities:shark_driven, data = data)
summary(model_interaction)
# Result: For the same stay, shark-motivated visitors spent €193.22 less
# (p = 0.002); the activities × motivation interaction is not significant
# (p = 0.87); R² = 0.60 (n = 1,023).
# Interpretation: Holding stay constant, non-shark-motivated visitors spend more,
# which supports the 3_2 result (p = 0.10) with a stronger test.
