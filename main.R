# Replication of Eichholtz et al. (2021), Amsterdam 1900-1979
# Run from the repository root:  Rscript main.R
# Base R only, no packages needed.
dir.create("output", showWarnings = FALSE)
source("code/01_price_index.R")
source("code/02_yields.R")
source("code/03_table_figures.R")
source("code/04_checks.R")
source("code/05_web_data.R")
