#--------------------------------------------------------------------------------
# 0_setup.R  Project setup: data paths and folders
#--------------------------------------------------------------------------------
# Scripts run from the repository root (RStudio project); data paths are absolute,
# so the working directory is not changed.
#--------------------------------------------------------------------------------

# 1. Main folder ----------------------------------------------------------------
main_dir <- "C:/Users/maras/OneDrive/Desktop/Socioeconomic"


# 2. Data paths -----------------------------------------------------------------
# Original survey database (read only, never modified)
input_data <- paste(main_dir, "input", sep = "/")
raw_file <- paste(input_data, "socioeconomic_data_makopako.xlsx", sep = "/")

# Stop early if the survey file is not where the scripts expect it
if (!file.exists(raw_file)) stop("Survey file not found: ", raw_file)

# Intermediate files (cleaned database, imputed transport costs)
temp_data <- paste(main_dir, "temp", sep = "/")
if (!dir.exists(temp_data)) dir.create(temp_data, recursive = TRUE)

# Final outputs (tables and maps for the manuscript)
output_data <- paste(main_dir, "output", sep = "/")
if (!dir.exists(output_data)) dir.create(output_data, recursive = TRUE)
