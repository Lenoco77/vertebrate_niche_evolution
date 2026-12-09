# ---------------------------------------------------------
# 04b_evolution_matrices_pic.R
# Step 4b: same as step 4 (supervisor's method: mvBM, BM1, with and without
# covariances, AICc choice), but fitted with method = "pic" (phylogenetic
# independent contrasts). For BM1, the likelihood is the same as with the
# default method, but the computation is much faster.
# These matrices are used for the comparisons when use_pic_matrices is TRUE.
# Input:  data/processed/<group>/<family>/species_means.csv and tree.tre
# Output: data/processed/<group>/<family>/R_matrix_pic.rds
#         results/tables/step_04b_summary.csv
# ---------------------------------------------------------

library(ape)
library(mvMORPH)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

start_time <- Sys.time()
summary_table <- data.frame()

for (group in groups) {
  cat("\n=====", group, "=====\n")
  
  for (family in list_families(group)) {
    
    folder <- folder_family(group, family)
    file_means <- paste0(folder, "/species_means.csv")
    file_tree  <- paste0(folder, "/tree.tre")
    file_R     <- paste0(folder, "/R_matrix_pic.rds")
    
    if (!file.exists(file_means) | !file.exists(file_tree)) {
      cat("   ", family, ": no species means or tree, skipped\n")
      next
    }
    
    means <- read.csv(file_means)
    n_species <- nrow(means)
    
    if (n_species < min_species_R) {
      cat("   ", family, ":", n_species, "species, fewer than", min_species_R, ", skipped\n")
      next
    }
    
    # Skip the family if its output is more recent than its inputs and the parameters
    if (is_up_to_date(file_R, c(file_means, file_tree, "R/parameters.R"))) {
      result <- readRDS(file_R)
      cat("   ", family, ": up to date (", result$model, ")\n")
      summary_table <- rbind(summary_table,
                             data.frame(group = group, family = family, n_species = n_species,
                                        AICc_covariances = result$AICc_covariances,
                                        AICc_variances = result$AICc_variances,
                                        model = result$model, minutes = result$minutes))
      next
    }
    
    family_start <- Sys.time()
    tree <- read.tree(file_tree)
    
    # Species means, one row per species, in the order of the tree tips
    rownames(means) <- means$species
    data_mv <- means[tree$tip.label, climate_variables]
    
    # Same models as step 4, fitted with independent contrasts
    fit_covariances <- mvBM(tree, data_mv, model = "BM1", method = "pic",
                            echo = FALSE, diagnostic = FALSE)
    fit_variances <- mvBM(tree, data_mv, model = "BM1", method = "pic",
                          param = list(constraint = "diagonal"),
                          echo = FALSE, diagnostic = FALSE)
    
    # Covariances kept only with strong support (AICc lower by more than aicc_threshold)
    if (fit_covariances$AICc < fit_variances$AICc - aicc_threshold) {
      R <- fit_covariances$sigma
      model <- "covariances"
    } else {
      R <- fit_variances$sigma
      model <- "variances only"
    }
    rownames(R) <- climate_variables
    colnames(R) <- climate_variables
    
    minutes <- round(as.numeric(difftime(Sys.time(), family_start, units = "mins")), 2)
    
    result <- list(R = R, model = model, n_species = n_species,
                   AICc_covariances = fit_covariances$AICc,
                   AICc_variances = fit_variances$AICc,
                   method = "pic", minutes = minutes)
    
    # Write via a temporary file, then rename (no half-written file if interrupted)
    saveRDS(result, paste0(file_R, ".tmp"))
    file.rename(paste0(file_R, ".tmp"), file_R)
    
    cat("   ", family, ":", n_species, "species,", model, "|", minutes, "min\n")
    summary_table <- rbind(summary_table,
                           data.frame(group = group, family = family, n_species = n_species,
                                      AICc_covariances = fit_covariances$AICc,
                                      AICc_variances = fit_variances$AICc,
                                      model = model, minutes = minutes))
    rm(fit_covariances, fit_variances)
    gc()
  }
}

write.csv(summary_table, paste0(folder_tables, "/step_04b_summary.csv"), row.names = FALSE)

cat("\nFamilies with an R matrix:", nrow(summary_table), "\n")
cat("Model with covariances:", sum(summary_table$model == "covariances"), "\n")
cat("Model with variances only:", sum(summary_table$model == "variances only"), "\n")
cat("Total computing time (all runs):", round(sum(summary_table$minutes), 1), "minutes\n")
cat("Step 4b finished in", round(as.numeric(difftime(Sys.time(), start_time, units = "mins")), 1), "minutes\n")