# ---------------------------------------------------------
# check_04_pic_vs_default.R
# Checks step 4b: for every family with both matrices, compares the R matrix
# fitted with the default method (step 4, supervisor's method) and with
# method = "pic" (step 4b): same chosen model, same AICc, same R.
# For BM1, both methods maximise the same likelihood, so the results should
# be identical up to the precision of the numerical optimisation.
# Output: results/tables/check_04_pic_vs_default.csv
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

check_table <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    
    folder <- folder_family(group, family)
    file_default <- paste0(folder, "/R_matrix.rds")
    file_pic     <- paste0(folder, "/R_matrix_pic.rds")
    if (!file.exists(file_default) | !file.exists(file_pic)) {
      next
    }
    
    default <- readRDS(file_default)
    pic     <- readRDS(file_pic)
    
    same_model <- default$model == pic$model
    AICc_difference <- abs(default$AICc_covariances - pic$AICc_covariances)
    
    # Largest difference between the two R, relative to the largest value of R
    R_relative_difference <- max(abs(default$R - pic$R)) / max(abs(pic$R))
    
    all_ok <- same_model & AICc_difference < 0.01 & R_relative_difference < 0.001
    
    check_table <- rbind(check_table,
                         data.frame(group = group, family = family,
                                    n_species = pic$n_species,
                                    same_model = same_model,
                                    AICc_difference = AICc_difference,
                                    R_relative_difference = R_relative_difference,
                                    minutes_default = default$minutes,
                                    minutes_pic = pic$minutes,
                                    all_ok = all_ok))
    cat(group, "/", family, ":", ifelse(all_ok, "identical", "DIFFERENT"), "\n")
  }
}

write.csv(check_table, paste0(folder_tables, "/check_04_pic_vs_default.csv"), row.names = FALSE)

cat("\nFamilies compared:", nrow(check_table), "\n")
cat("Largest AICc difference:", signif(max(check_table$AICc_difference), 3), "\n")
cat("Largest relative difference in R:", signif(max(check_table$R_relative_difference), 3), "\n")
cat("Computing time, default method:", round(sum(check_table$minutes_default), 1), "minutes\n")
cat("Computing time, pic:", round(sum(check_table$minutes_pic), 2), "minutes\n")
if (all(check_table$all_ok)) {
  cat("\nCHECK PASSED\n")
} else {
  cat("\nCHECK FAILED for:\n")
  print(check_table[!check_table$all_ok, ])
}