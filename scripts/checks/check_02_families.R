# ---------------------------------------------------------
# check_02_families.R
# Checks step 2: for each family, the three output files exist and are consistent
# with each other and with the parameters.
# Output: results/tables/check_02_families.csv
# ---------------------------------------------------------

library(data.table)
library(ape)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

check_table <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    
    folder <- folder_family(group, family)
    file_means  <- paste0(folder, "/species_means.csv")
    file_points <- paste0(folder, "/climatic_points.csv")
    file_tree   <- paste0(folder, "/tree.tre")
    
    files_exist <- file.exists(file_means) & file.exists(file_points) & file.exists(file_tree)
    if (!files_exist) {
      check_table <- rbind(check_table, data.frame(group = group, family = family,
                                                   n_species = NA, files_exist = FALSE,
                                                   tree_matches = NA, threshold_ok = NA,
                                                   no_misplaced = NA, no_missing_values = NA,
                                                   points_match = NA, all_ok = FALSE))
      cat(group, "/", family, ": MISSING FILES\n")
      next
    }
    
    means  <- as.data.frame(fread(file_means))
    points <- as.data.frame(fread(file_points))
    tree   <- read.tree(file_tree)
    
    # 1. The tree contains exactly the kept species
    tree_matches <- setequal(tree$tip.label, means$species)
    
    # 2. All kept species have enough occurrences
    threshold_ok <- all(means$n_occurrences >= min_occurrences_mean)
    
    # 3. No misplaced species
    no_misplaced <- !any(means$species %in% misplaced_species)
    
    # 4. No missing values in the means
    no_missing_values <- !anyNA(means[, climate_variables])
    
    # 5. The number of distinct points per species is the same in both files
    points_per_species <- table(points$species)
    points_match <- setequal(names(points_per_species), means$species) &
      all(as.numeric(points_per_species[means$species]) == means$n_distinct_points)
    
    all_ok <- tree_matches & threshold_ok & no_misplaced & no_missing_values & points_match
    
    check_table <- rbind(check_table, data.frame(group = group, family = family,
                                                 n_species = nrow(means), files_exist = TRUE,
                                                 tree_matches = tree_matches, threshold_ok = threshold_ok,
                                                 no_misplaced = no_misplaced, no_missing_values = no_missing_values,
                                                 points_match = points_match, all_ok = all_ok))
    cat(group, "/", family, ":", ifelse(all_ok, "OK", "PROBLEM"), "\n")
    rm(means, points, tree)
    gc()
  }
}

write.csv(check_table, paste0(folder_tables, "/check_02_families.csv"), row.names = FALSE)

cat("\nFamilies checked:", nrow(check_table), "\n")
cat("Species kept:", sum(check_table$n_species, na.rm = TRUE), "\n")
if (all(check_table$all_ok)) {
  cat("\nCHECK PASSED\n")
} else {
  cat("\nCHECK FAILED for:\n")
  print(check_table[!check_table$all_ok, ])
}