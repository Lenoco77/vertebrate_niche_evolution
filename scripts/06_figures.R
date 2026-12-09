# ---------------------------------------------------------
# 06_figures.R
# Step 6: I / W / B boxplots.
#  Version 1 (same figures as the former project): each box contains all the
#  comparisons of its level (every pair of species for I, every species for W,
#  every pair of families for B).
#  Version 2: one value per family for I and W (median of the family), so that
#  every family has the same weight; B as in version 1.
#  For each version: one figure with all groups and one panel per group,
#  for each method (random skewers, Krzanowski).
# Input:  comparisons_I.csv and comparisons_W.csv of each family,
#         results/tables/comparisons_B.csv
#         results/tables/step_05_summary.csv (version 2)
# Output: results/figures/I_W_B_all_groups_<method>.png
#         results/figures/I_W_B_by_group_<method>.png
#         results/figures/I_W_B_family_medians_all_groups_<method>.png
#         results/figures/I_W_B_family_medians_by_group_<method>.png
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- 1. All comparisons in one table -----
comparisons <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    folder <- folder_family(group, family)
    
    comparisons_I <- read.csv(paste0(folder, "/comparisons_I.csv"))
    if (nrow(comparisons_I) > 0) {
      comparisons <- rbind(comparisons,
                           data.frame(level = "I", group_1 = group, group_2 = group,
                                      random_skewers = comparisons_I$random_skewers,
                                      krzanowski = comparisons_I$krzanowski))
    }
    
    file_W <- paste0(folder, "/comparisons_W.csv")
    if (file.exists(file_W)) {
      comparisons_W <- read.csv(file_W)
      comparisons <- rbind(comparisons,
                           data.frame(level = "W", group_1 = group, group_2 = group,
                                      random_skewers = comparisons_W$random_skewers,
                                      krzanowski = comparisons_W$krzanowski))
    }
  }
}

comparisons_B <- read.csv(paste0(folder_tables, "/comparisons_B.csv"))
comparisons <- rbind(comparisons,
                     data.frame(level = comparisons_B$level,
                                group_1 = comparisons_B$group_1, group_2 = comparisons_B$group_2,
                                random_skewers = comparisons_B$random_skewers,
                                krzanowski = comparisons_B$krzanowski))

cat("Comparisons:", nrow(comparisons), "\n")
print(table(comparisons$level))

# ----- 2. Figures -----
level_order <- c("I", "W", "B", "B between groups")
colours <- c("darkmagenta", "darkorange3", "darkcyan", "grey50")

for (method in c("random_skewers", "krzanowski")) {
  method_name <- ifelse(method == "random_skewers", "Random skewers", "Krzanowski")
  
  # ----- All groups -----
  png(paste0(folder_figures, "/I_W_B_all_groups_", method, ".png"),
      width = 1200, height = 1400, res = 200)
  par(mar = c(4, 5, 4, 1))
  data <- comparisons
  levels_present <- level_order[level_order %in% data$level]
  data$level <- factor(data$level, levels = levels_present)
  boxplot(data[[method]] ~ data$level, ylim = c(0, 1), outline = FALSE, las = 1,
          col = colours[level_order %in% levels_present],
          xlab = "", ylab = "similarity between matrices",
          main = paste0("All groups - ", method_name))
  invisible(dev.off())
  
  # ----- One panel per group -----
  png(paste0(folder_figures, "/I_W_B_by_group_", method, ".png"),
      width = 900 * length(groups), height = 1400, res = 200)
  par(mfrow = c(1, length(groups)), mar = c(6, 5, 4, 1), oma = c(0, 0, 2, 0))
  for (g in groups) {
    data <- comparisons[comparisons$group_1 == g & comparisons$group_2 == g, ]
    levels_present <- level_order[level_order %in% data$level]
    data$level <- factor(data$level, levels = levels_present)
    boxplot(data[[method]] ~ data$level, ylim = c(0, 1), outline = FALSE, las = 1,
            col = colours[level_order %in% levels_present],
            xlab = "", ylab = "similarity between matrices", main = g)
  }
  mtext(method_name, side = 3, outer = TRUE, line = 0.5)
  invisible(dev.off())
}

# ----- 3. Second version: one value per family for I and W -----
# For I and W, each family is summarised by its median, so that every family
# has the same weight (large families do not dominate). B: one value per
# pair of families, as in the first version.
summary_table <- read.csv(paste0(folder_tables, "/step_05_summary.csv"))
krz_random <- krz_axes / n_variables

for (method in c("random_skewers", "krzanowski")) {
  method_name <- ifelse(method == "random_skewers", "Random skewers", "Krzanowski")
  
  # ----- All groups -----
  values <- list(
    "I" = summary_table[[paste0("median_I_", method)]],
    "W" = na.omit(summary_table[[paste0("median_W_", method)]]),
    "B" = comparisons_B[[method]][comparisons_B$level == "B"],
    "B between groups" = comparisons_B[[method]][comparisons_B$level == "B between groups"]
  )
  png(paste0(folder_figures, "/I_W_B_family_medians_all_groups_", method, ".png"),
      width = 1200, height = 1400, res = 200)
  par(mar = c(4, 5, 4, 1))
  boxplot(values, ylim = c(0, 1), outline = FALSE, las = 1, col = colours,
          xlab = "", ylab = "similarity between matrices",
          main = paste0("All groups - ", method_name, "\n(one value per family)"))
  stripchart(values, vertical = TRUE, method = "jitter", jitter = 0.15,
             pch = 16, cex = 0.4, col = "#00000050", add = TRUE)
  if (method == "krzanowski") {
    abline(h = krz_random, lty = 2, col = "grey40")
  }
  invisible(dev.off())
  
  # ----- One panel per group -----
  png(paste0(folder_figures, "/I_W_B_family_medians_by_group_", method, ".png"),
      width = 900 * length(groups), height = 1400, res = 200)
  par(mfrow = c(1, length(groups)), mar = c(6, 5, 4, 1), oma = c(0, 0, 2, 0))
  for (g in groups) {
    in_group <- summary_table$group == g
    B_in_group <- comparisons_B$level == "B" & comparisons_B$group_1 == g
    values <- list(
      "I" = summary_table[[paste0("median_I_", method)]][in_group],
      "W" = na.omit(summary_table[[paste0("median_W_", method)]][in_group]),
      "B" = comparisons_B[[method]][B_in_group]
    )
    boxplot(values, ylim = c(0, 1), outline = FALSE, las = 1, col = colours[1:3],
            xlab = "", ylab = "similarity between matrices", main = g)
    stripchart(values, vertical = TRUE, method = "jitter", jitter = 0.15,
               pch = 16, cex = 0.4, col = "#00000050", add = TRUE)
    if (method == "krzanowski") {
      abline(h = krz_random, lty = 2, col = "grey40")
    }
  }
  mtext(paste0(method_name, " (one value per family)"), side = 3, outer = TRUE, line = 0.5)
  invisible(dev.off())
}

cat("Figures written in", folder_figures, "\n")