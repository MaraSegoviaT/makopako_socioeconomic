# makopako_socioeconomic

Socioeconomic assessment of pelagic shark ecotourism in northern Spain, based on visitor
questionnaires collected between 2021 and 2025 by the blue shark (*Prionace glauca*) encounter
operator Mako Pako (Bermeo, Basque Country).
Analysis code for Segovia, Cruz & Barría (2026), *Blue sharks, blue economy*.

## Data

The survey database (`socioeconomic_data_makopako.xlsx`, one row per visitor questionnaire) is
**not** stored in this repository. It is kept in the project Dropbox folder
(`MakoPako/socioeconomic_makopako`) with this structure:

- `input/`: original survey database (never modified).
- `temp/`: intermediate files written by the scripts (`.rds`).
- `output/`: tables for the manuscript (`.csv`).

## How to run

1. Set your computer (`pc` or `irta`) in `scr/0_setup.R`.
2. Open this folder as an RStudio project, so scripts run from the repository root.
3. Run `1_1` and `1_2` first; all other scripts read the files they write to `temp/`.

Packages: `readxl`, `dplyr`, `tidyr`, `ggplot2`, `scales`, `ggrepel`, `maps`, `broom`.

## Analysis workflow

### Expenditure flows

Visitor spending is split into three flows:

- **A. Transport**: paid mostly to operators outside the destination; treated as external leakage.
- **B. Local third-party spending**: accommodation + food + complementary activities.
- **C. Operator revenue**: the Mako Pako tour ticket (€180 up to 2024, €200 in 2025).

Locally retained spending is B + C. Undeclared costs are treated as missing, not as zero, so
local spending is only computed for visitors with both accommodation and food declared.
Monetary values are reported with two decimals.

### Scripts

**`scr/0_setup.R`**: selects the computer, sets the Dropbox paths and creates `temp/` and
`output/` if needed. Every script sources it at the top.

#### 1. Data preparation

**`1_data_groom/1_1_clean_survey.R`**: reads the original database (empty and `"NA"` cells as
missing) and checks the required columns. Converts text answers to numbers (age, restaurant cost),
harmonises country, province, sex, occupation and motivation, and derives the survey year, ticket
period and age classes. Counts undeclared costs, then builds third-party (B) and locally retained
(B + C) spending, daily local spending, total declared spending and the number of complementary
activities. Writes `temp/survey_clean.rds`.

**`1_data_groom/1_2_impute_transport.R`**: reconstructs missing transport costs with the median
declared cost of comparable visitors: national car-only visitors by distance zone (Basque Country,
north + Madrid, south + Levante), national air-only and air + car visitors, and four international
groups with enough same-country donors (Germany car and air, Switzerland air, United Kingdom air).
Keeps declared costs in `transport_cost`, declared + reconstructed in `transport_rec` and flags
reconstructed values (`tc_imputed`). Writes `temp/survey_transport.rds`.

**`1_data_groom/1_3_transport_sensitivity.R`**: sensitivity check that also gives the zone median
to national visitors who left the transport section blank, and compares the resulting leakage with
the main imputation.

#### 2. Visitor profile

**`2_visitor_profile/2_1_visitor_profile.R`**: share of students (95% CI), sex, age, country and
Spanish province of origin, length of stay and visitors without an overnight stay.

**`2_visitor_profile/2_2_profile_figures.R`**: descriptive figures (sex, occupation, age,
complementary activities, mean spending by category, total spending and spending against length of
stay), saved to `output/`.

**`2_visitor_profile/2_3_origin_bubble_maps.R`**: bubble maps of visitor origin (world, Europe and
Spain; Fig. S2). Bubble size = % of visitors, colour = mean total declared spending.

#### 3. Expenditure

**`3_expenditure/3_1_expenditure_flows.R`**: Table 1 (mean, median and n per category and flow),
share of visitors who spent nothing besides the ticket, daily local spending and the transport
share of trip expenditure (leakage vs. local retention), with sensitivity checks (same-sample
estimate; declared vs. reconstructed transport costs).

**`3_expenditure/3_2_expenditure_correlates.R`**: correlates of local spending: length of stay
(Pearson correlation and regression, also for third-party spending), origin (Mann–Whitney), sex
(Welch's t-test), age class (ANOVA), shark as main motivation (Welch's t-test) and number of
activities (regression). Stay and activity regressions are repeated without the most extreme record.

**`3_expenditure/3_3_comparison_table.R`**: Mako Pako values next to published values for other
shark-tourism destinations.

#### 4. Value of a living shark

**`4_shark_value/4_1_living_shark_value.R`**: gross local spending of one full trip (8
passengers) vs. the first-sale value of one blue shark in a maximum-value scenario: the largest
shark in the Vigo landings sample (77 kg) at the highest 2025 first-sale price at the Vigo fish
market (€6.30 kg⁻¹, 11 July 2025), with fins (6.5% of round mass) at €16 kg⁻¹.

#### 5. Exploratory analyses (not reported in the manuscript)

- **`5_exploratory/5_1_ticket_price_period.R`**: spending and stay before and after the ticket rose
  from €180 to €200 (confounded with the 2025 season).
- **`5_exploratory/5_2_group_differences.R`**: local spending by occupation, age class (Tukey),
  country and motivation.
- **`5_exploratory/5_3_activity_models.R`**: activity co-occurrence, effect of each activity, all
  activities in one model and the motivation × activities interaction.
- **`5_exploratory/5_4_multivariate_models.R`**: joint linear models of local and third-party
  spending (stay, age, activities, country, ticket period).
- **`5_exploratory/5_5_origin_tests.R`**: total declared spending by origin (national vs.
  international, Bizkaia vs. rest of Spain, between foreign countries).
- **`5_exploratory/5_6_travel_cost_model.R`**: zonal travel cost model (local, national,
  international) and consumer surplus per visit.

## Working rules

See `AGENTS.md`.
