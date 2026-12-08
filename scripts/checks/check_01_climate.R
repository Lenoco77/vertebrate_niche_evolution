# ---------------------------------------------------------
# check_01_climate.R
# Checks step 1: compares the climate extracted by the new pipeline with the
# climate files of the former project (supervisor's files and former extraction).
# 14 families are expected to differ: the former script (get_clim.R) read the raw
# files with read.table(), which treats apostrophes as quotes and lost occurrences
# (see the README). The check fails only for unexpected differences.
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

# Families known to differ from the former extraction (see the README)
known_differences <- c("Bufonidae", "Ranidae", "Salamandridae",
                       "Canidae", "Cervidae", "Cricetidae", "Leporidae", "Muridae",
                       "Mustelidae", "Sciuridae", "Soricidae", "Vespertilionidae",
                       "Lacertidae", "Viperidae")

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

# ----- Status of each family -----
check_table$status <- "identical"
check_table$status[!check_table$identical_values & check_table$family %in% known_differences] <- "expected difference (see README)"
check_table$status[!check_table$identical_values & !(check_table$family %in% known_differences)] <- "UNEXPECTED DIFFERENCE"

write.csv(check_table, paste0(folder_tables, "/check_01_climate.csv"), row.names = FALSE)

cat("\nFamilies compared:", nrow(check_table), "\n")
cat("Identical:", sum(check_table$status == "identical"), "\n")
cat("Expected differences:", sum(check_table$status == "expected difference (see README)"), "\n")
cat("Unexpected differences:", sum(check_table$status == "UNEXPECTED DIFFERENCE"), "\n")

if (sum(check_table$status == "UNEXPECTED DIFFERENCE") == 0) {
  cat("\nCHECK PASSED\n")
} else {
  cat("\nCHECK FAILED for:\n")
  print(check_table[check_table$status == "UNEXPECTED DIFFERENCE", ])
}