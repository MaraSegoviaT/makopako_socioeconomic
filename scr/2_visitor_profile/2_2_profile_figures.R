#--------------------------------------------------------------------------------
# 2_2_profile_figures.R  Descriptive figures of visitors and spending
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: output/*.png (sex, occupation, age, activities and spending figures)
#--------------------------------------------------------------------------------

library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)
library(ggrepel)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)


# 1. Figure theme ---------------------------------------------------------------
# Grey panel with white grid, shared by all bar charts and histograms
theme_mako <- theme_minimal(base_size = 14) +
  theme(panel.background = element_rect(fill = "gray85", colour = NA), plot.background = element_rect(fill = "white", colour = NA), panel.grid.major = element_line(color = "white", linewidth = 0.8), panel.grid.minor = element_line(color = "white", linewidth = 0.4), axis.title = element_text(size = 14, face = "bold"), axis.text = element_text(size = 11), plot.title = element_text(size = 16, face = "bold"), legend.title = element_text(face = "bold"), plot.margin = margin(15, 20, 15, 15))


# 2. Sex ------------------------------------------------------------------------
# 2.1. Bar chart-----------------------------------------------------------------
# Proportion of each sex among visitors who answered
sex_dist <- data %>% filter(!is.na(sex)) %>% count(sex) %>% mutate(prop = n / sum(n))

sex_plot <- ggplot(sex_dist, aes(x = sex, y = prop, fill = sex)) +
  geom_col(width = 0.6, color = "white") +
  geom_text(aes(label = percent(prop, accuracy = 1)), vjust = -0.5, size = 4) +
  scale_fill_manual(values = c("#2F6F79", "#99D8C9")) +
  scale_y_continuous(labels = percent_format(), expand = expansion(mult = c(0, 0.1))) +
  theme_mako +
  labs(x = "", y = "Proportion", title = "Sex distribution") +
  theme(legend.position = "none")

print(sex_plot)
ggsave(paste(output_data, "sex_distribution.png", sep = "/"), plot = sex_plot, width = 6, height = 6, dpi = 500)
# Result: Pending verification.
# Interpretation: Check that the split matches the visitor profile (2_1).


# 2.2. Pie chart-----------------------------------------------------------------
# Label position at the centre of each slice
sex_dist$ypos <- cumsum(sex_dist$prop) - 0.5 * sex_dist$prop

sex_pie <- ggplot(sex_dist, aes(x = "", y = prop, fill = sex)) +
  geom_col(width = 1, color = "white") +
  coord_polar(theta = "y") +
  geom_text(aes(y = ypos, label = percent(prop, accuracy = 1)), color = "white", size = 5) +
  scale_fill_manual(values = c("#2F6F79", "#99D8C9")) +
  theme_void() +
  labs(title = "Sex distribution") +
  theme(legend.title = element_blank())

print(sex_pie)
ggsave(paste(output_data, "sex_distribution_pie.png", sep = "/"), plot = sex_pie, width = 6, height = 6, dpi = 500)


# 3. Occupation -----------------------------------------------------------------
# 3.1. Occupation groups for the figures-----------------------------------------
# For the figures only, "don't know" answers become NA and two labels are merged
job_fig <- data$job_group
job_fig[job_fig %in% c("NS", "ns", "No sabe")] <- NA
job_fig[job_fig %in% "doc"] <- "docencia"
job_fig[job_fig %in% "comunicación"] <- "comunicacion"

# The six largest groups are shown and the rest pooled as "Other"
top_n <- 6
job_dist <- data.frame(job_group = job_fig) %>%
  filter(!is.na(job_group)) %>%
  count(job_group, sort = TRUE) %>%
  mutate(job_group = ifelse(row_number() <= top_n, job_group, "Other")) %>%
  group_by(job_group) %>%
  summarise(n = sum(n), .groups = "drop") %>%
  mutate(prop = n / sum(n))


# 3.2. Bar chart-----------------------------------------------------------------
job_plot <- ggplot(job_dist, aes(x = reorder(job_group, prop), y = prop, fill = job_group)) +
  geom_col(width = 0.7, color = "white") +
  geom_text(aes(label = percent(prop, accuracy = 1)), hjust = -0.1, size = 3.5) +
  coord_flip() +
  scale_fill_manual(values = rep("#2F6F79", nrow(job_dist))) +
  scale_y_continuous(labels = percent_format(), expand = expansion(mult = c(0, 0.15))) +
  theme_mako +
  labs(x = "", y = "Proportion", title = "Professional groups") +
  theme(legend.position = "none")

print(job_plot)
ggsave(paste(output_data, "job_distribution.png", sep = "/"), plot = job_plot, width = 7, height = 7, dpi = 500)
# Result: Pending verification.
# Interpretation: Students should be the largest group.


# 3.3. Pie chart with labels outside---------------------------------------------
# Label position at the centre of each slice
job_dist$midpoint <- cumsum(job_dist$prop) - job_dist$prop / 2

# One colour per group; the last one is used for "Other"
job_palette <- c("#275C66", "#2F6F79", "#3E8E9A", "#2C5F8A", "#0D1B2A", "#16324F", "#4b9e99")

job_pie <- ggplot(job_dist, aes(x = 1, y = prop, fill = job_group)) +
  geom_col(color = "white", width = 1) +
  coord_polar(theta = "y") +
  geom_text_repel(aes(y = midpoint, label = paste0(job_group, " (", percent(prop, accuracy = 1), ")")), x = 1.1, size = 4, color = "white", segment.color = "gray50", segment.size = 0.5, box.padding = 0.3, point.padding = 0.3, show.legend = FALSE, hjust = ifelse(job_dist$midpoint > 0.5, 1, 0)) +
  scale_fill_manual(values = job_palette) +
  theme_void() +
  labs(title = "Professional groups") +
  theme(legend.position = "none", plot.title = element_text(size = 18, face = "bold", hjust = 0.5, color = "#0D1B2A"))

print(job_pie)
ggsave(paste(output_data, "job_distribution_pie.png", sep = "/"), plot = job_pie, width = 7, height = 7, dpi = 500)


# 4. Age ------------------------------------------------------------------------
# 4.1. Histogram-----------------------------------------------------------------
age_plot <- ggplot(data, aes(x = age)) +
  geom_histogram(bins = 15, fill = "#2F6F79", color = "white") +
  theme_mako +
  labs(x = "Age", y = "Frequency", title = "Age distribution")

print(age_plot)
ggsave(paste(output_data, "age_distribution.png", sep = "/"), plot = age_plot, width = 8, height = 5, dpi = 500)
# Result: Pending verification.
# Interpretation: Check the concentration of young adults described in 2_1.


# 5. Complementary activities ---------------------------------------------------
# 5.1. Participants per activity-------------------------------------------------
# One row per visitor and activity done
activity_cols <- c("birdw", "boat", "whale", "cities", "trekking", "diving", "snorkell", "surf", "kayak")
activity_df <- data %>%
  select(all_of(activity_cols)) %>%
  pivot_longer(cols = everything(), names_to = "activity", values_to = "participation") %>%
  filter(participation == 1) %>%
  count(activity)

activities_plot <- ggplot(activity_df, aes(x = reorder(activity, n), y = n)) +
  geom_col(fill = "#2F6F79") +
  geom_text(aes(label = n), hjust = -0.1) +
  coord_flip() +
  theme_mako +
  labs(x = "", y = "Number of participants", title = "Participation in complementary activities")

print(activities_plot)
ggsave(paste(output_data, "activities_distribution.png", sep = "/"), plot = activities_plot, width = 8, height = 5, dpi = 500)
# Result: Pending verification.
# Interpretation: Uptake of every activity is low (see 3_2).


# 6. Spending -------------------------------------------------------------------
# 6.1. Mean expenditure by category----------------------------------------------
# Means over the declarants of each category
spending <- data.frame(category = c("Transport", "Accommodation", "Food", "Activities"), mean_spending = c(mean(data$transport_cost, na.rm = TRUE), mean(data$accomodation_cost, na.rm = TRUE), mean(data$food, na.rm = TRUE), mean(data$activities_cost, na.rm = TRUE)))

spending_plot <- ggplot(spending, aes(x = category, y = mean_spending)) +
  geom_col(fill = "#2F6F79", width = 0.6) +
  geom_text(aes(label = round(mean_spending, 0)), vjust = -0.5) +
  theme_mako +
  labs(x = "", y = "Mean expenditure (€)", title = "Mean expenditure by category")

print(spending_plot)
ggsave(paste(output_data, "mean_spending.png", sep = "/"), plot = spending_plot, width = 8, height = 5, dpi = 500)
# Result: Pending verification.
# Interpretation: Values match the declared means in Table 1 (3_1).


# 6.2. Distribution of total declared spending-----------------------------------
# Total of the four declared categories (visitors who declared all four)
total_spending_plot <- ggplot(data, aes(x = total_spending)) +
  geom_histogram(bins = 20, fill = "#2F6F79", color = "white") +
  theme_mako +
  labs(x = "Total spending (€)", y = "Frequency", title = "Total spending per visitor")

print(total_spending_plot)
ggsave(paste(output_data, "total_spending_distribution.png", sep = "/"), plot = total_spending_plot, width = 8, height = 5, dpi = 500)
# Result: Pending verification.
# Interpretation: The distribution is strongly right-skewed.


# 6.3. Spending against length of stay-------------------------------------------
# Three stays of 30 (n = 2) and 56 days (n = 1) are far outside the main range
# (max 14 days) and are excluded from this figure only; analyses keep them
data_plot <- data %>% filter(d_stay <= 14)

spending_stay_plot <- ggplot(data_plot, aes(x = d_stay, y = total_spending)) +
  geom_point(color = "#2F6F79", alpha = 0.6, size = 2.5) +
  geom_smooth(method = "lm", color = "black", linewidth = 1) +
  theme_mako +
  labs(x = "Length of stay (days)", y = "Total spending (€)", title = "Relationship between stay duration and spending")

print(spending_stay_plot)
ggsave(paste(output_data, "spending_vs_stay.png", sep = "/"), plot = spending_stay_plot, width = 8, height = 5, dpi = 500)
# Result: Pending verification.
# Interpretation: Visual support for the length-of-stay effect tested in 3_2.
