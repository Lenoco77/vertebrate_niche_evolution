# ---------------------------------------------------------
# 06_figures.R
# Step 6: I / W / B boxplots.
#  Version 1 (same figures as the former project): each box contains all the
#  comparisons of its level (every pair of species for I, every species for W,
#  every pair of families for B).
#  Version 2: one value per family for I and W (median of the family), so that
#  every family has the same weight; B as in version 1.
#  For each version and method: one figure with all groups ("Two figures"
#  size of the PowerPoint template) and one panel per group ("Figure only" size).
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

summary_table <- read.csv(paste0(folder_tables, "/step_05_summary.csv"))

cat("Comparisons:", nrow(comparisons), "\n")
print(table(comparisons$level))

# ----- 2. Settings of the figures -----
colours <- c("darkmagenta", "darkorange3", "darkcyan", "grey50")
krz_random <- krz_axes / n_variables

# Draws one boxplot panel. values: a list with one vector per box.
draw_boxplot <- function(values, title, y_label, add_points, krz_line) {
  n_boxes <- length(values)
  boxplot(values, ylim = c(0, 1), outline = FALSE, las = 1, xaxt = "n",
          col = colours[1:n_boxes], xlab = "", ylab = y_label, main = title)
  
  # Labels of the boxes: "B between groups" on two lines, the others on one line
  axis(1, at = 1:n_boxes, labels = FALSE)
  for (i in 1:n_boxes) {
    if (names(values)[i] == "B between groups") {
      mtext("B between", side = 1, at = i, line = 1)
      mtext("groups", side = 1, at = i, line = 2)
    } else {
      mtext(names(values)[i], side = 1, at = i, line = 1)
    }
  }
  
  if (add_points) {
    stripchart(values, vertical = TRUE, method = "jitter", jitter = 0.15,
               pch = 16, cex = 0.4, col = "#00000050", add = TRUE)
  }
  if (krz_line) {
    abline(h = krz_random, lty = 2, col = "grey40")
  }
}

# Opens a png file with the size of a template area
open_png <- function(file_name, width) {
  png(paste0(folder_figures, "/", file_name), width = width, height = figure_height,
      units = "in", res = figure_resolution, pointsize = figure_text_size)
}

# ----- 3. Figures -----
for (method in c("random_skewers", "krzanowski")) {
  method_name <- ifelse(method == "random_skewers", "Random skewers", "Krzanowski")
  krz_line <- method == "krzanowski"
  
  # ===== Version 1: all comparisons =====
  
  # All groups ("Two figures" size)
  values <- list()
  for (level in c("I", "W", "B", "B between groups")) {
    values[[level]] <- comparisons[[method]][comparisons$level == level]
  }
  open_png(paste0("I_W_B_all_groups_", method, ".png"), figure_width_two)
  par(mar = c(4, 4.5, 2, 0.5))
  draw_boxplot(values, paste0("All groups - ", method_name),
               "similarity between matrices", add_points = FALSE, krz_line = FALSE)
  invisible(dev.off())
  
  # One panel per group ("Figure only" size)
  open_png(paste0("I_W_B_by_group_", method, ".png"), figure_width_full)
  par(mfrow = c(1, length(groups)), mar = c(2.5, 4.5, 2, 0.5), oma = c(0, 0, 1.5, 0))
  for (g in groups) {
    in_group <- comparisons$group_1 == g & comparisons$group_2 == g
    values <- list()
    for (level in c("I", "W", "B")) {
      values[[level]] <- comparisons[[method]][in_group & comparisons$level == level]
    }
    y_label <- ifelse(g == groups[1], "similarity between matrices", "")
    draw_boxplot(values, g, y_label, add_points = FALSE, krz_line = FALSE)
  }
  mtext(method_name, side = 3, outer = TRUE, line = 0.2)
  invisible(dev.off())
  
  # ===== Version 2: one value per family for I and W =====
  
  # All groups ("Two figures" size)
  values <- list(
    "I" = summary_table[[paste0("median_I_", method)]],
    "W" = na.omit(summary_table[[paste0("median_W_", method)]]),
    "B" = comparisons_B[[method]][comparisons_B$level == "B"],
    "B between groups" = comparisons_B[[method]][comparisons_B$level == "B between groups"]
  )
  open_png(paste0("I_W_B_family_medians_all_groups_", method, ".png"), figure_width_two)
  par(mar = c(4, 4.5, 2, 0.5))
  draw_boxplot(values, paste0(method_name, " (family medians)"),
               "similarity between matrices", add_points = TRUE, krz_line = krz_line)
  invisible(dev.off())
  
  # One panel per group ("Figure only" size)
  open_png(paste0("I_W_B_family_medians_by_group_", method, ".png"), figure_width_full)
  par(mfrow = c(1, length(groups)), mar = c(2.5, 4.5, 2, 0.5), oma = c(0, 0, 1.5, 0))
  for (g in groups) {
    in_group <- summary_table$group == g
    B_in_group <- comparisons_B$level == "B" & comparisons_B$group_1 == g
    values <- list(
      "I" = summary_table[[paste0("median_I_", method)]][in_group],
      "W" = na.omit(summary_table[[paste0("median_W_", method)]][in_group]),
      "B" = comparisons_B[[method]][B_in_group]
    )
    y_label <- ifelse(g == groups[1], "similarity between matrices", "")
    draw_boxplot(values, g, y_label, add_points = TRUE, krz_line = krz_line)
  }
  mtext(paste0(method_name, " (family medians)"), side = 3, outer = TRUE, line = 0.2)
  invisible(dev.off())
}

cat("Figures written in", folder_figures, "\n")