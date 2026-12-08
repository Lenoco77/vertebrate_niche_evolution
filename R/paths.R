# ---------------------------------------------------------
# paths.R
# All paths of the project. Every script starts with source("R/paths.R").
# Paths are relative to the project root (open the .Rproj file in RStudio).
# ---------------------------------------------------------

# ----- Main folders -----
folder_occurrences_raw          <- "data/occurrences_raw"
folder_occurrences_standardised <- "data/occurrences_standardised"
folder_climate                  <- "data/climate"
folder_processed                <- "data/processed"
folder_trees                    <- "data/trees"
folder_worldclim                <- "wc"
folder_tables                   <- "results/tables"
folder_figures                  <- "results/figures"

# ----- Small functions returning the path of a file -----

# Raw occurrence file of a family (supervisor's file, never modified)
path_occurrences_raw <- function(group, family) {
  return(paste0(folder_occurrences_raw, "/", group, "/occ_", family, ".txt"))
}

# Standardised occurrence file of a family (step 0)
path_occurrences_standardised <- function(group, family) {
  return(paste0(folder_occurrences_standardised, "/", group, "/occ_", family, ".csv"))
}

# Climate of the occurrences of a family (step 1)
path_climate <- function(group, family) {
  return(paste0(folder_climate, "/", group, "/", family, "_clim_occ.tsv"))
}

# Folder of the processed files of a family (step 2)
folder_family <- function(group, family) {
  return(paste0(folder_processed, "/", group, "/", family))
}

# Species-level MCC tree of a group
path_tree_mcc <- function(group) {
  return(paste0(folder_trees, "/MCC/", group, ".tre"))
}

# Posterior trees of a group
path_trees_posterior <- function(group) {
  return(paste0(folder_trees, "/posterior/", group, ".trees"))
}

# ----- Create the output folders if they do not exist -----
dir.create(folder_tables, recursive = TRUE, showWarnings = FALSE)
dir.create(folder_figures, recursive = TRUE, showWarnings = FALSE)