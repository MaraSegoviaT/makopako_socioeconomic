#--------------------------------------------------------------------------------
# 5_5_origin_tests.R  Spending differences by geographical origin
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: printed tests (exploratory, not reported in the manuscript)
#
# Uses total declared spending (transport + accommodation + food + activities),
# the variable shown in the origin maps (2_3).
#--------------------------------------------------------------------------------

library(dplyr)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. National vs. international -------------------------------------------------
# 1.1. Summary and Welch's t-test------------------------------------------------
data$visitor_group <- ifelse(data$country == "españa", "National", "International")

data %>%
  filter(!is.na(visitor_group)) %>%
  group_by(visitor_group) %>%
  summarise(n = n(), n_spending = sum(!is.na(total_spending)), mean_spending = mean(total_spending, na.rm = TRUE), sd_spending = sd(total_spending, na.rm = TRUE), mean_stay = mean(d_stay, na.rm = TRUE), .groups = "drop")

t.test(total_spending ~ visitor_group, data = data)
# Result: Pending verification.
# Interpretation: Total spending includes transport, which is much higher for
# international visitors; the manuscript compares local spending instead (3_2).


# 2. Bizkaia vs. rest of Spain --------------------------------------------------
# 2.1. Summary and Welch's t-test------------------------------------------------
national <- data %>% filter(visitor_group == "National")
national$province_group <- ifelse(national$province %in% "bizkaia", "Bizkaia", "Other")

national %>%
  group_by(province_group) %>%
  summarise(n = n(), mean_spending = mean(total_spending, na.rm = TRUE), mean_stay = mean(d_stay, na.rm = TRUE), .groups = "drop")

t.test(total_spending ~ province_group, data = national)
# Result: Pending verification.
# Interpretation: Local (Bizkaia) visitors are expected to spend less, mainly
# through shorter stays and cheaper travel.


# 3. Between foreign countries --------------------------------------------------
# 3.1. One-way ANOVA and pairwise comparisons------------------------------------
international <- data %>% filter(visitor_group == "International")

model_country <- aov(total_spending ~ country, data = international)
summary(model_country)
TukeyHSD(model_country)
# Result: Pending verification.
# Interpretation: Most countries have very few visitors with complete costs;
# pairwise comparisons are unreliable.


# 4. Origin in a joint model ----------------------------------------------------
# 4.1. Linear model--------------------------------------------------------------
model_origin <- lm(total_spending ~ d_stay + age + n_activities + visitor_group, data = data)
summary(model_origin)
# Result: Pending verification.
# Interpretation: The origin coefficient shows the national-international gap
# for the same stay, age and activities.
