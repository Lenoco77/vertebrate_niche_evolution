# ---------------------------------------------------------
# check_03_P_matrices.R
# Checks step 3: for each family, the P matrices are consistent with
# P_species.csv, are valid covariance matrices (8 x 8, named, symmetric,
# no missing values, no negative eigenvalues), and one random species is
# recomputed from its climatic points.
# Some P are "flat" (one eigenvalue equal to zero): for these species, two
# precipitation variables are identical at all points (e.g. bio_17 = bio_19
# when the coldest quarter is also the driest one) or bio_17 is constant.
# These P are valid and kept; they are only counted (n_flat).
# Output: results/tables/check_03_P_matrices.csv
# ---------------------------------------------------------

library(data.table)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

set.seed(seed)
check_table <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    
    folder <- folder_family(group, family)
    P_list <- readRDS(paste0(folder, "/P_matrices.rds"))
    info   <- read.csv(paste0(folder, "/P_species.csv"))
    
    # 1. Same species in the list of P and in P_species.csv
    count_matches <- setequal(names(P_list), info$species[info$kept])
    
    # 2. Every P is a valid covariance matrix
    valid <- TRUE
    n_flat <- 0
    for (species in names(P_list)) {
      P <- P_list[[species]]
      eigenvalues <- eigen(P, symmetric = TRUE, only.values = TRUE)$values
      if (!all(dim(P) == c(n_variables, n_variables))) { valid <- FALSE }
      if (!all(colnames(P) == climate_variables)) { valid <- FALSE }
      if (anyNA(P)) { valid <- FALSE }
      if (!isSymmetric(unname(P))) { valid <- FALSE }
      if (min(eigenvalues) < -1e-10) { valid <- FALSE }     # truly negative: impossible for a covariance
      if (min(eigenvalues) < 1e-10) { n_flat <- n_flat + 1 } # zero (rounding): flat P, valid
    }
    
    # 3. One random species: recompute P from its points
    recomputed_ok <- NA
    if (length(P_list) > 0) {
      species <- sample(names(P_list), 1)
      points <- as.data.frame(fread(paste0(folder, "/climatic_points.csv")))
      species_points <- points[points$species == species, climate_variables]
      recomputed_ok <- isTRUE(all.equal(cov(species_points), P_list[[species]]))
      rm(points)
    }
    
    all_ok <- count_matches & valid & !isFALSE(recomputed_ok)
    check_table <- rbind(check_table,
                         data.frame(group = group, family = family,
                                    n_P = length(P_list),
                                    n_flat = n_flat,
                                    count_matches = count_matches,
                                    valid_matrices = valid,
                                    recomputed_ok = recomputed_ok,
                                    all_ok = all_ok))
    cat(group, "/", family, ":", ifelse(all_ok, "OK", "PROBLEM"), "\n")
  }
}

write.csv(check_table, paste0(folder_tables, "/check_03_P_matrices.csv"), row.names = FALSE)

cat("\nFamilies checked:", nrow(check_table), "\n")
cat("P matrices:", sum(check_table$n_P), "\n")
cat("Flat P matrices (valid, kept):", sum(check_table$n_flat), "\n")
if (all(check_table$all_ok)) {
  cat("\nCHECK PASSED\n")
} else {
  cat("\nCHECK FAILED for:\n")
  print(check_table[!check_table$all_ok, ])
}