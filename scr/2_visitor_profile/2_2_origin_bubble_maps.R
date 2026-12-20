#--------------------------------------------------------------------------------
# 2_2_origin_bubble_maps.R  Geographical origin of visitors (Fig. S2)
#--------------------------------------------------------------------------------
# Input:  temp/survey_clean.rds (output of 1_1)
# Output: output/bubble_map_*.jpg (world, Europe and Spain) and
#         output/fig_s2_origin_maps.png (the three maps combined)
#
# Bubble size = % of total visitors; colour = mean total declared spending
# (transport + accommodation + food + activities, visitors who declared all four).
#--------------------------------------------------------------------------------

library(dplyr)
library(ggplot2)
library(maps)
library(patchwork)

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


# 1.3. Country positions---------------------------------------------------------
# Each country is placed at its capital city (maps::world.cities), so that
# bubbles always fall on land; countries without a capital in the list fall
# back to the centre of their bounding box. When a country has several capitals
# listed, the most populated one is kept
data(world.cities)
capitals <- world.cities %>%
  filter(capital == 1) %>%
  arrange(desc(pop)) %>%
  transmute(region = tolower(country.etc), long_cap = long, lat_cap = lat) %>%
  distinct(region, .keep_all = TRUE)

world_centroids <- world %>%
  group_by(region) %>%
  summarise(long = mean(range(long)), lat = mean(range(lat)), .groups = "drop") %>%
  mutate(region = tolower(region)) %>%
  left_join(capitals, by = "region") %>%
  mutate(long = coalesce(long_cap, long), lat = coalesce(lat_cap, lat)) %>%
  select(region, long, lat)

# Countries without a matching map region are dropped from the maps
map_countries <- country_map %>% inner_join(world_centroids, by = c("country_clean" = "region"))
setdiff(country_map$country_clean, map_countries$country_clean)
map_countries %>% select(country_clean, long, lat) %>% arrange(country_clean) %>% print(n = 30)
# Result: All 25 countries match a map region and are placed at their capital
# (e.g. Chile -70.6/-33.5, France 2.34/48.9, USA -77.0/38.9, Norway 10.8/59.9);
# only the 45 visitors without a country are not drawn.

# Foreign countries only
map_countries_intl <- map_countries %>% filter(country_clean != "spain")


# 2. World maps -----------------------------------------------------------------
# 2.1. Number of visitors, all countries-----------------------------------------
bubble_map_n <- ggplot() +
  geom_polygon(data = world %>% filter(region != "Antarctica"), aes(x = long, y = lat, group = group), fill = "grey90", color = "white") +
  coord_quickmap(ylim = c(-56, 84)) +
  geom_point(data = map_countries, aes(x = long, y = lat, size = n, color = mean_spending), alpha = 0.7) +
  scale_size(range = c(2, 12), name = "Number of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)") +
  theme_minimal() +
  labs(title = "Origin of visitors (bubble size = number of visitors, colour = mean spending)", x = "", y = "")

print(bubble_map_n)
ggsave(paste(output_data, "bubble_map_total.jpg", sep = "/"), plot = bubble_map_n, width = 10, height = 5, dpi = 300)


# 2.2. Share of visitors, excluding Spain (Fig. S2, top)-------------------------
bubble_map_prop <- ggplot() +
  geom_polygon(data = world %>% filter(region != "Antarctica"), aes(x = long, y = lat, group = group), fill = "grey90", color = "white") +
  coord_quickmap(ylim = c(-56, 84)) +
  geom_point(data = map_countries_intl, aes(x = long, y = lat, size = pct, color = mean_spending), alpha = 0.7) +
  scale_size(range = c(2, 12), name = "% of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)") +
  theme_minimal() +
  labs(title = "Origin of visitors (% of total, colour = mean spending)", x = "", y = "")

print(bubble_map_prop)
ggsave(paste(output_data, "bubble_map_prop_sinesp.jpg", sep = "/"), plot = bubble_map_prop, width = 10, height = 5, dpi = 300)
# Result: Pending verification.
# Interpretation: Foreign visitors come mainly from neighbouring European
# countries; grey bubbles are countries where no visitor declared all four costs.


# 3. Europe map (Fig. S2, bottom left) ------------------------------------------
# 3.1. European countries excluding Spain----------------------------------------
europe_countries <- c("france", "germany", "italy", "portugal", "netherlands", "belgium", "denmark", "norway", "switzerland", "austria", "poland", "greece", "uk")
map_europe <- map_countries_intl %>% filter(country_clean %in% europe_countries)


# 3.2. Mercator coordinates------------------------------------------------------
# Mercator latitude computed by hand, so that coord_fixed clips polygons cleanly
# (coord_map distorts polygons that cross the map limits); polar points dropped
world_merc <- world %>%
  filter(lat > -80, lat < 85) %>%
  mutate(y_merc = 180 / pi * log(tan(pi / 4 + lat * pi / 360)))

map_europe_merc <- map_europe %>%
  mutate(y_merc = 180 / pi * log(tan(pi / 4 + lat * pi / 360)))


# 3.3. Map-----------------------------------------------------------------------
bubble_map_europe <- ggplot() +
  geom_polygon(data = world_merc, aes(x = long, y = y_merc, group = group), fill = "grey90", color = "white") +
  geom_point(data = map_europe_merc, aes(x = long, y = y_merc, size = pct, color = mean_spending), alpha = 0.7) +
  scale_size(range = c(2, 12), name = "% of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)", na.value = "grey60") +
  scale_y_continuous(breaks = 180 / pi * log(tan(pi / 4 + c(40, 50, 60) * pi / 360)), labels = c(40, 50, 60)) +
  coord_fixed(xlim = c(-12, 25), ylim = 180 / pi * log(tan(pi / 4 + c(34, 62) * pi / 360))) +
  theme_minimal() +
  labs(title = "Origin of European visitors (% of total, colour = mean spending)", x = "", y = "")

print(bubble_map_europe)
ggsave(paste(output_data, "bubble_map_europe_sinesp.jpg", sep = "/"), plot = bubble_map_europe, width = 8, height = 7, dpi = 300)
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
# Approximate coordinates of each provincial capital ("zomora" = Zamora, as typed)
spain_centroids <- data.frame(
  province = c("madrid", "bizkaia", "barcelona", "gipuzkoa", "araba", "navarra", "asturias", "zaragoza", "baleares", "valencia", "burgos", "murcia", "cantabria", "la_rioja", "alicante", "toledo", "a coruña", "girona", "malaga", "las_palmas", "teruel", "pontevedra", "leon", "cadiz", "tarragona", "sevilla", "caceres", "avila", "santa_cruz_de_tenerife", "palencia", "granada", "huesca", "guadalajara", "salamanca", "lleida", "ciudad real", "valladolid", "ourense", "almeria", "castellon", "segovia", "jaen", "cordoba", "soria", "albacete", "zomora", "cuenca", "badajoz"),
  long = c(-3.70, -2.93, 2.17, -1.98, -2.67, -1.64, -5.85, -0.88, 2.65, -0.38, -3.70, -1.13, -3.81, -2.45, -0.48, -4.02, -8.41, 2.82, -4.42, -15.43, -1.11, -8.64, -5.57, -6.29, 1.25, -5.99, -6.37, -4.70, -16.25, -4.53, -3.60, -0.41, -3.17, -5.66, 0.62, -3.93, -4.72, -7.86, -2.46, -0.04, -4.12, -3.79, -4.78, -2.46, -1.86, -5.75, -2.13, -6.97),
  lat = c(40.42, 43.26, 41.38, 43.32, 42.85, 42.82, 43.36, 41.65, 39.57, 39.47, 42.34, 37.99, 43.46, 42.47, 38.35, 39.86, 43.36, 41.98, 36.72, 28.10, 40.34, 42.43, 42.60, 36.53, 41.12, 37.39, 39.47, 40.66, 28.47, 42.01, 37.18, 42.14, 40.63, 40.97, 41.62, 38.99, 41.65, 42.34, 36.84, 39.99, 40.95, 37.78, 37.89, 41.76, 38.99, 41.50, 40.07, 38.88)
)

# Join coordinates to the provinces
map_spain <- spain_provinces %>% inner_join(spain_centroids, by = "province")

# Answers that cannot be placed (regions, unclear or wrong provinces)
spain_provinces %>% filter(!province %in% spain_centroids$province)
# Result: 30 of 1,084 Spanish visitors cannot be placed: 23 without a province,
# 5 regions instead of a province (canarias 2, pais_vasco, galicia, castilla y
# león), "calencia" (1) and one German region typed as a Spanish province.
# Interpretation: They are counted in the percentages but not drawn (2.8% of
# Spanish visitors).


# 4.3. Map-----------------------------------------------------------------------
# The Canary Islands are drawn in an inset box (shifted north-east) so that the
# map can zoom in on the Peninsula and the Balearic Islands
canary_shift_long <- 5.0
canary_shift_lat <- 6.9

# Canary Islands outline (its own region in the maps package), shifted
canary_outline <- world %>%
  filter(region %in% c("Spain", "Canary Islands"), lat < 30, long < -13) %>%
  mutate(long = long + canary_shift_long, lat = lat + canary_shift_lat)

# Canary provinces, shifted the same way; the rest stay in place
canary_prov <- c("las_palmas", "santa_cruz_de_tenerife")
map_spain_plot <- map_spain %>%
  mutate(long = ifelse(province %in% canary_prov, long + canary_shift_long, long),
         lat = ifelse(province %in% canary_prov, lat + canary_shift_lat, lat))

bubble_map_spain <- ggplot() +
  geom_polygon(data = world, aes(x = long, y = lat, group = group), fill = "grey95", color = "white") +
  annotate("rect", xmin = -13.6, xmax = -8.0, ymin = 34.2, ymax = 36.6, fill = "white", color = "grey60") +
  geom_polygon(data = canary_outline, aes(x = long, y = lat, group = group), fill = "grey95", color = "grey80") +
  geom_point(data = map_spain_plot, aes(x = long, y = lat, size = pct, color = mean_spending), alpha = 0.8) +
  coord_quickmap(xlim = c(-13.8, 4.6), ylim = c(34.0, 44.2)) +
  scale_size(range = c(3, 10), name = "% of visitors") +
  scale_color_gradient(low = "lightblue", high = "#275C66", name = "Mean spending (€)", na.value = "grey60") +
  theme_minimal() +
  labs(title = "Origin of Spanish visitors (% of total, colour = mean spending)", x = "", y = "")

print(bubble_map_spain)
ggsave(paste(output_data, "bubble_map_esp.jpg", sep = "/"), plot = bubble_map_spain, width = 8, height = 6, dpi = 300)
# Result: Pending verification.
# Interpretation: Bizkaia, Madrid and Barcelona are the main Spanish origins.


# 5. Combined figure (Fig. S2) ---------------------------------------------------
# 5.1. Layout--------------------------------------------------------------------
# Spain (top left) and Europe without Spain (top right) above the world map
# without Spain (bottom, full width); each panel gets a short title stating the
# base of its percentages, and panels are tagged a)-c) for the figure caption
fig_s2 <- (bubble_map_spain + labs(title = "Spain (% of Spanish visitors)") |
             bubble_map_europe + labs(title = "Europe, excluding Spain (% of all visitors)")) /
  (bubble_map_prop + labs(title = "World, excluding Spain (% of all visitors)")) +
  plot_layout(heights = c(1, 1.1)) +
  plot_annotation(tag_levels = "a", tag_suffix = ")") &
  theme(plot.title = element_text(size = 11),
        legend.title = element_text(size = 9),
        legend.text = element_text(size = 8),
        plot.margin = margin(4, 4, 4, 4))

print(fig_s2)
ggsave(paste(output_data, "fig_s2_origin_maps.png", sep = "/"), plot = fig_s2, width = 12, height = 9, dpi = 300, bg = "white")
# Result: Pending verification.
