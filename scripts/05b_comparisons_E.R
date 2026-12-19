# ---------------------------------------------------------
# 05b_comparisons_E.R
# Step 5b: comparison of P and R matrices with the covariance matrix of the
# global climate (E), with Krzanowski (evolqg::KrzCor, krz_axes axes).
# Analysis proposed by Theo Gaboriau.
#   P vs E: each species of the families with an R matrix (median per family)
#   R vs E: the evolutionary rate matrix of each family
# Input:  wc/climate/covariance_matrix.rds (E)
#         data/processed/<group>/<family>/P_matrices.rds and R_matrix(_pic).rds
# Output: data/processed/<group>/<family>/comparisons_E.csv
#         results/tables/step_05b_summary.csv
#         E_similarity_by_class.png (results/figures/, or results/figures/paper/)
# ---------------------------------------------------------

library(evolqg)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

E <- readRDS(paste0(folder_worldclim, "/climate/covariance_matrix.rds"))

if (use_pic_matrices) {
  R_file_name <- "R_matrix_pic.rds"
} else {
  R_file_name <- "R_matrix.rds"
}

# ----- 1. Comparisons with E, family by family -----
summary_E <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    folder <- folder_family(group, family)
    file_P <- paste0(folder, "/P_matrices.rds")
    file_R <- paste0(folder, "/", R_file_name)
    
    # Only the families with an R matrix
    if (!file.exists(file_P) | !file.exists(file_R)) {
      next
    }
    
    P_list <- readRDS(file_P)
    species <- names(P_list)
    R <- readRDS(file_R)$R
    
    # P vs E: one value per species
    krz_P <- numeric(length(species))
    for (i in 1:length(species)) {
      krz_P[i] <- KrzCor(P_list[[species[i]]], E, ret.dim = krz_axes)
    }
    write.csv(data.frame(species = species, krzanowski = krz_P),
              paste0(folder, "/comparisons_E.csv"), row.names = FALSE)
    
    # R vs E: one value per family
    krz_R <- KrzCor(R, E, ret.dim = krz_axes)
    
    summary_E <- rbind(summary_E,
                       data.frame(group = group, family = family,
                                  n_P = length(species),
                                  median_P_E = median(krz_P),
                                  R_E = krz_R))
  }
}

write.csv(summary_E, paste0(folder_tables, "/step_05b_summary.csv"), row.names = FALSE)

# ----- 2. Overview -----
cat("Families:", nrow(summary_E), "\n")
cat("All classes: P vs E (median of family medians)", round(median(summary_E$median_P_E), 2),
    "| R vs E (median)", round(median(summary_E$R_E), 2), "\n")
for (class_name in groups) {
  in_class <- summary_E$group == class_name
  cat(class_name, ": P vs E", round(median(summary_E$median_P_E[in_class]), 2),
      "| R vs E", round(median(summary_E$R_E[in_class]), 2), "\n")
}

# ----- 3. Figure: a = P vs E, b = R vs E, one point per family -----
class_labels <- c(amphibians = "Amphibians", birds = "Birds",
                  mammals = "Mammals", squamates = "Squamates")
krz_random <- krz_axes / n_variables
columns <- c("median_P_E", "R_E")
panel_letters <- c("a", "b")

open_png("E_similarity_by_class.png", figure_width_full, figure_height)
par(mfrow = c(1, 2), mar = c(3, 4.5, 2.5, 0.5))

for (m in 1:2) {
  values <- list()
  for (class_name in groups) {
    values[[class_labels[class_name]]] <- summary_E[[columns[m]]][summary_E$group == class_name]
  }
  y_label <- ifelse(m == 1, "Similarity with the global climate (E)", "")
  colours_E <- c("darkmagenta", "darkcyan")   # P like level I, R like level B
  boxplot(values, ylim = c(0, 1), outline = FALSE, las = 1, col = colours_E[m],
          xlab = "", ylab = y_label)
  stripchart(values, vertical = TRUE, method = "jitter", jitter = 0.15,
             pch = 16, cex = 0.4, col = "#00000050", add = TRUE)
  abline(h = krz_random, lty = 2, col = "grey40")
  mtext(panel_letters[m], side = 3, line = 1, at = grconvertX(0.02, "nfc", "user"),
        adj = 0, font = 2, cex = 1.5)
}
invisible(dev.off())

cat("Figure written in", folder_figures, figure_folder_name, "\n")