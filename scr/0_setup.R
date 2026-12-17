#--------------------------------------------------------------------------------
# 0_setup.R  Project setup: computer, data paths and folders
#--------------------------------------------------------------------------------

# 1. Set computer ---------------------------------------------------------------
# Uncomment the line of the computer you are working on
cpu <- "pc"
#cpu <- "irta"

# 2. Set main data path (Dropbox folder) ----------------------------------------
# Each computer points to the local copy of the synced project folder
if (cpu == "pc")   main_dir <- "C:/Users/maras/Dropbox/MakoPako/socioeconomic_makopako"
if (cpu == "irta") main_dir <- "C:/Users/msegovia/Dropbox/MakoPako/socioeconomic_makopako"

# Set main working directory
setwd(main_dir)

# 3. Data paths -----------------------------------------------------------------
# Original survey database (read only, never modified)
input_data <- paste(main_dir, "input", sep = "/")
raw_file <- paste(input_data, "socioeconomic_data_makopako.xlsx", sep = "/")

# Intermediate files (cleaned database, imputed transport costs)
temp_data <- paste(main_dir, "temp", sep = "/")
if (!dir.exists(temp_data)) dir.create(temp_data, recursive = TRUE)

# Final outputs (tables for the manuscript)
output_data <- paste(main_dir, "output", sep = "/")
if (!dir.exists(output_data)) dir.create(output_data, recursive = TRUE)
