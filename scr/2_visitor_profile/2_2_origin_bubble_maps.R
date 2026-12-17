#--------------------------------------------------------------------------------
# 2_2_origin_bubble_maps.R  Geographical origin of visitors (Fig. S2)
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: output/bubble_map_*.jpg (world, Europe and Spain)
#
# Bubble size = % of total visitors; colour = mean total declared spending
# (transport + accommodation + food + activities, visitors who declared all four).
#--------------------------------------------------------------------------------

library(dplyr)
library(ggplot2)
library(maps)

source("scr/0_setup.R")

file <- paste(temp_data, "survey_clean.rds", sep = "/")
data <- readRDS(file)

# World outline used as background in every map
world <- map_data("world")


# 1. Visitors by country --------------------------------------------------------
# 1.1. Country names in English--------------------------------------------------
# Survey countries (Spanish, lower case) translated to the region names used by
# the maps package; names already in English are kept
country_en <- c(españa = "spain", francia = "france", suiza = "switzerland", alemania = "germany", polonia = "poland", brasil = "brazil", turquia = "turkey", italia = "italy", dinamarca = "denmark", "paises bajos" = "netherlands", grecia = "greece", mauricio = "mauritius", belgica = "belgium", noruega = "norway", sudafrica = "south africa")
data$country_clean <- ifelse(data$country %in% names(country_en), country_en[data$country], data$country)


# 1.2. Share of visitors and mean spending per country---------------------------
# Percentages refer to all visitors, including those without a recorded country
country_map <- data %>%
  group_by(country_clean) %>%
  summarise(n = n(), mean_spending = mean(total_spending, na.rm = TRUE), .groups = "drop") %>%
  mutate(pct = n / sum(n) * 100)

print(country_map %>% arrange(desc(n)), n = 30)
# Result: 26 origins: Spain 1,084 (79.4%), Germany 91 (6.7%), France 60 (4.4%),
# no country 45 (3.3%), Switzerland 22 (1.6%), UK 12 (0.9%); mean total declared
# spending ranges from €322 (Spain) to €1,929 (Germany) and €3,022 (USA, n = 5).
# Interpretation: Spain dominates; it is removed from the world and Europe maps
# so that foreign origins remain visible.


# 1.3. Country centroids---------------------------------------------------------
# Centre of each country's bounding box in the maps package
world_centroids <- world %>%
  group_by(region) %>%
  summarise(long = mean(range(long)), lat = mean(range(lat)), .groups = "drop") %>%
  mutate(region = tolower(region))

# Countries without a matching map region are dropped from the maps
map_countries <- country_map %>% inner_join(world_centroids, by = c("country_clean" = "region"))
setdiff(country_map$country_clean, map_countries$country_clean)
# Result: Every country matches a map region; only the 45 visitors without a
# country are not drawn.

# Foreign countries only
map_countries_intl <- map_countries %>% filter(country_clean != "spain")


# 2. World maps -----------------------------------------------------------------
# 2.1. Number of visitors, all countries-----------------------------------------
bubble_map_n <- ggplot() +
  geom_polygon(data = world, aes(x = long, y = lat, group = group), fill = "grey90", color = "white") +
  geom_point(data = map_countries, aes(x = long, y = lat, size = n, color = mean_spending), alpha = 0.7) +
  scale_size(range = c(2, 12), name = "Number of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)") +
  theme_minimal() +
  labs(title = "Origin of visitors (bubble size = number of visitors, colour = mean spending)", x = "", y = "")

print(bubble_map_n)
ggsave(paste(output_data, "bubble_map_total.jpg", sep = "/"), plot = bubble_map_n, width = 10, height = 6, dpi = 300)


# 2.2. Share of visitors, excluding Spain (Fig. S2, top)-------------------------
bubble_map_prop <- ggplot() +
  geom_polygon(data = world, aes(x = long, y = lat, group = group), fill = "grey90", color = "white") +
  geom_point(data = map_countries_intl, aes(x = long, y = lat, size = pct, color = mean_spending), alpha = 0.7) +
  scale_size(range = c(2, 12), name = "% of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)") +
  theme_minimal() +
  labs(title = "Origin of visitors (% of total, colour = mean spending)", x = "", y = "")

print(bubble_map_prop)
ggsave(paste(output_data, "bubble_map_prop_sinesp.jpg", sep = "/"), plot = bubble_map_prop, width = 10, height = 6, dpi = 300)
# Result: Pending verification.
# Interpretation: Foreign visitors come mainly from neighbouring European
# countries; grey bubbles are countries where no visitor declared all four costs.


# 3. Europe map (Fig. S2, bottom left) ------------------------------------------
# 3.1. European countries excluding Spain----------------------------------------
europe_countries <- c("france", "germany", "italy", "portugal", "netherlands", "belgium", "denmark", "norway", "switzerland", "austria", "poland", "greece")
map_europe <- map_countries_intl %>% filter(country_clean %in% europe_countries)

bubble_map_europe <- ggplot() +
  geom_polygon(data = world, aes(x = long, y = lat, group = group), fill = "grey90", color = "white") +
  geom_point(data = map_europe, aes(x = long, y = lat, size = pct, color = mean_spending), alpha = 0.7) +
  scale_size(range = c(2, 12), name = "% of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)") +
  coord_cartesian(xlim = c(-12, 25), ylim = c(34, 72)) +
  theme_minimal() +
  labs(title = "Origin of European visitors (% of total, colour = mean spending)", x = "", y = "")

print(bubble_map_europe)
ggsave(paste(output_data, "bubble_map_europe_sinesp.jpg", sep = "/"), plot = bubble_map_europe, width = 8, height = 6, dpi = 300)
# Result: Pending verification.
# Interpretation: Germany and France contribute the largest foreign shares.


# 4. Spain map (Fig. S2, bottom right) ------------------------------------------
# 4.1. Visitors and mean spending per province-----------------------------------
# Percentages refer to all Spanish visitors
spain_provinces <- data %>%
  filter(country == "españa") %>%
  group_by(province) %>%
  summarise(n = n(), mean_spending = mean(total_spending, na.rm = TRUE), .groups = "drop") %>%
  mutate(pct = n / sum(n) * 100)


# 4.2. Province centroids--------------------------------------------------------
# Approximate coordinates of the provinces shown on the map
spain_centroids <- data.frame(province = c("bizkaia", "gipuzkoa", "araba", "madrid", "barcelona", "valencia", "sevilla", "zaragoza", "malaga", "a coruña", "pontevedra"), long = c(-2.93, -1.98, -2.67, -3.70, 2.17, -0.38, -5.99, -0.88, -4.42, -8.41, -8.64), lat = c(43.26, 43.32, 42.85, 40.42, 41.38, 39.47, 37.39, 41.65, 36.72, 43.36, 42.43))

# Provinces without coordinates are not drawn
map_spain <- spain_provinces %>% inner_join(spain_centroids, by = "province")


# 4.3. Map-----------------------------------------------------------------------
bubble_map_spain <- ggplot() +
  geom_polygon(data = world, aes(x = long, y = lat, group = group), fill = "grey95", color = "white") +
  coord_cartesian(xlim = c(-10, 5), ylim = c(35, 45)) +
  geom_point(data = map_spain, aes(x = long, y = lat, size = pct, color = mean_spending), alpha = 0.8) +
  scale_size(range = c(3, 10), name = "% of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)") +
  theme_minimal() +
  labs(title = "Origin of Spanish visitors (% of total, colour = mean spending)", x = "", y = "")

print(bubble_map_spain)
ggsave(paste(output_data, "bubble_map_esp.jpg", sep = "/"), plot = bubble_map_spain, width = 8, height = 6, dpi = 300)
# Result: Pending verification.
# Interpretation: Bizkaia, Madrid and Barcelona are the main Spanish origins.
