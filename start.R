#!/usr/bin/env Rscript
# =============================================================================
# Clinical Pipeline — Quick Start
# =============================================================================

cat("=== Clinical Trial Analytics Pipeline ===\n\n")

# --- 1. Check dependencies ---
required_pkgs <- c(
  "shiny", "bs4Dash", "shinyjs", "waiter", "DT",       # UI
  "yaml", "dplyr", "gargoyle",                           # Core
  "admiral", "datacutr", "chevron", "xportr", "metacore" # Pipeline
)

cat("Checking packages...\n")
missing <- setdiff(required_pkgs, rownames(installed.packages()))
if (length(missing) > 0) {
  cat("Missing packages:", paste(missing, collapse = ", "), "\n")
  cat("Installing...\n")
  install.packages(missing, repos = "https://cran.r-project.org")
} else {
  cat("All packages installed.\n")
}

# --- 2. Load libraries ---
cat("\nLoading libraries...\n")
suppressPackageStartupMessages({
  library(shiny)
  library(bs4Dash)
  library(shinyjs)
  library(waiter)
  library(DT)
  library(yaml)
  library(dplyr)
})

# --- 3. Check config ---
cat("Checking config...\n")
if (!file.exists("config/cut_config.yml")) {
  cat("Creating default cut_config.yml...\n")
  dir.create("config", showWarnings = FALSE)
  write_yaml(list(
    cutoff_date = format(Sys.Date(), "%Y-%m-%d"),
    populations = list(
      ITT     = list(name = "ITT",    rule = "~TRUE"),
      mITT    = list(name = "mITT",   rule = '~TRT01P != "" & !is.na(AVAL01)'),
      Safety  = list(name = "Safety", rule = '~TRT01A != ""'),
      PP      = list(name = "PP",     rule = '~PPROTFL == "Y"')
    )
  ), "config/cut_config.yml")
}

# --- 4. Launch ---
cat("\nLaunching Clinical Pipeline...\n")
cat("Open http://127.0.0.1:3838 in your browser\n\n")
shiny::runApp("app.R", port = 3838, launch.browser = TRUE)
