# makopako_socioeconomic

Socioeconomic assessment of pelagic shark ecotourism in northern Spain, using 2021–2025
visitor questionnaires from the operator Mako Pako (Bermeo, Basque Country).
Analysis code for Segovia, Cruz & Barría (2026), *Blue sharks, blue economy*.

## Data

The survey database (`socioeconomic_data_makopako.xlsx`) is **not** stored in this repository.
It is kept in the project Dropbox folder (`MakoPako/socioeconomic_makopako`) with this structure:

- `input/`: original survey database (never modified).
- `temp/`: intermediate files written by the scripts.
- `output/`: tables for the manuscript.

Set your computer in `scr/0_setup.R` before running any script. Run the scripts from the
repository root (e.g. an RStudio project in this folder), in numerical order.

## Scripts

- `scr/0_setup.R`: computer, data paths and folders.
- `scr/1_data_groom/1_1_clean_survey.R`: cleans the survey, treats undeclared costs as missing and builds the expenditure flows.
- `scr/1_data_groom/1_2_impute_transport.R`: reconstructs missing transport costs from comparable origin–mode journeys.
- `scr/2_visitor_profile/2_1_visitor_profile.R`: visitor profile (occupation, sex, age, origin, stay).
- `scr/3_expenditure/3_1_expenditure_flows.R`: Table 1 and local retention.
- `scr/3_expenditure/3_2_expenditure_correlates.R`: length of stay, origin, sex, age, motivation and activities.
- `scr/4_shark_value/4_1_living_shark_value.R`: value of a living blue shark vs. its first-sale value.

## Working rules

See `AGENTS.md`.
