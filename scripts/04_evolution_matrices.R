# ---------------------------------------------------------
# 04_evolution_matrices.R
# Step 4: evolutionary rate matrix (R) of each family, with the supervisor's
# method (covar_matrix_comparisons.R): multivariate Brownian motion (mvMORPH::mvBM,
# model BM1, default method) fitted to the species means, with and without
# covariances. The model with covariances is kept only if its AICc is lower
# by more than aicc_threshold; otherwise the model with variances only is kept.
# R is the sigma matrix of the chosen model.
# Only families with at least min_species_R species.
# This method is slow for large families (several hours in total).
# Input:  data/processed/<group>/<family>/species_means.csv and tree.tre
# Output: data/processed/<group>/<family>/R_matrix.rds
#         results/tables/step_04_summary.csv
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
    file_R     <- paste0(folder, "/R_matrix.rds")
    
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
    
    # Supervisor's method: BM1 with covariances, and with variances only
    fit_covariances <- mvBM(tree, data_mv, model = "BM1",
                            echo = FALSE, diagnostic = FALSE)
    fit_variances <- mvBM(tree, data_mv, model = "BM1",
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
    
    minutes <- round(as.numeric(difftime(Sys.time(), family_start, units = "mins")), 1)
    
    result <- list(R = R, model = model, n_species = n_species,
                   AICc_covariances = fit_covariances$AICc,
                   AICc_variances = fit_variances$AICc,
                   method = "default", minutes = minutes)
    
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

write.csv(summary_table, paste0(folder_tables, "/step_04_summary.csv"), row.names = FALSE)

cat("\nFamilies with an R matrix:", nrow(summary_table), "\n")
cat("Model with covariances:", sum(summary_table$model == "covariances"), "\n")
cat("Model with variances only:", sum(summary_table$model == "variances only"), "\n")
cat("Step 4 finished in", round(as.numeric(difftime(Sys.time(), start_time, units = "mins")), 1), "minutes\n")