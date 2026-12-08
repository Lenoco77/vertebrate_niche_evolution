# ---------------------------------------------------------
# check_01_climate.R
# Checks step 1: the climate extracted by the new pipeline must be identical to
# the climate files of the former project (supervisor's files and former extraction).
# For very large files, only the first rows are compared (memory).
# Output: results/tables/check_01_climate.csv
# ---------------------------------------------------------

library(data.table)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- Settings of this check -----
folder_former_climate <- "C:/AAA_MASTER/AAA_FIRST_STEP/climate_selection_gradient/data/grid_clim/land"
max_rows_compared <- 2000000     # number of rows compared for very large files

check_table <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    
    new_file <- path_climate(group, family)
    old_file <- paste0(folder_former_climate, "/", group, "/", family, "_clim_occ.tsv")
    if (!file.exists(new_file) | !file.exists(old_file)) {
      next
    }
    
    # Same columns in both files (the supervisor's files also have a column of row names)
    columns <- c(climate_variables, "species")
    new <- as.data.frame(fread(new_file, select = columns, nrows = max_rows_compared))
    old <- as.data.frame(fread(old_file, select = columns, nrows = max_rows_compared))
    
    same_rows <- nrow(new) == nrow(old)
    same_values <- FALSE
    if (same_rows) {
      same_values <- isTRUE(all.equal(new, old, check.attributes = FALSE, tolerance = 1e-6))
    }
    
    check_table <- rbind(check_table,
                         data.frame(group = group, family = family,
                                    rows_compared = nrow(new),
                                    full_file = nrow(new) < max_rows_compared,
                                    same_number_of_rows = same_rows,
                                    identical_values = same_values))
    cat(group, "/", family, ":", ifelse(same_values, "identical", "DIFFERENT"), "\n")
    rm(new, old)
    gc()
  }
}

write.csv(check_table, paste0(folder_tables, "/check_01_climate.csv"), row.names = FALSE)

cat("\nFamilies compared:", nrow(check_table), "\n")
cat("Identical:", sum(check_table$identical_values), "\n")
if (all(check_table$identical_values)) {
  cat("CHECK PASSED: the new climate files are identical to the former ones\n")
} else {
  cat("CHECK FAILED for:\n")
  print(check_table[!check_table$identical_values, ])
}

#Text added for proper commit