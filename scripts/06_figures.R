# ---------------------------------------------------------
# 06_figures.R
# Step 6: I / W / B boxplots.
#  Version 1 (same figures as the former project): each box contains all the
#  comparisons of its level (every pair of species for I, every species for W,
#  every pair of families for B).
#  Version 2: one value per family for I and W (median of the family), so that
#  every family has the same weight; B as in version 1.
#  For each version and method: one figure with all classes and one panel per class.
#  The size of the figures depends on figure_format (R/parameters_figures.R).
# Input:  comparisons_I.csv and comparisons_W.csv of each family,
#         results/tables/comparisons_B.csv
#         results/tables/step_05_summary.csv (version 2)
# Output: I_W_B_all_classes_<method>.png
#         I_W_B_by_class_<method>.png
#         I_W_B_family_medians_all_classes_<method>.png
#         I_W_B_family_medians_by_class_<method>.png
#         (in results/figures/, or results/figures/paper/ for the paper format)
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# Names of the classes in the figures
class_labels <- c(amphibians = "Amphibians", birds = "Birds",
                  mammals = "Mammals", squamates = "Squamates")

# ----- 1. All comparisons in one table -----
comparisons <- data.frame()

for (class_name in groups) {
  for (family in list_families(class_name)) {
    folder <- folder_family(class_name, family)
    
    comparisons_I <- read.csv(paste0(folder, "/comparisons_I.csv"))
    if (nrow(comparisons_I) > 0) {
      comparisons <- rbind(comparisons,
                           data.frame(level = "I", class_1 = class_name, class_2 = class_name,
                                      random_skewers = comparisons_I$random_skewers,
                                      krzanowski = comparisons_I$krzanowski))
    }
    
    file_W <- paste0(folder, "/comparisons_W.csv")
    if (file.exists(file_W)) {
      comparisons_W <- read.csv(file_W)
      comparisons <- rbind(comparisons,
                           data.frame(level = "W", class_1 = class_name, class_2 = class_name,
                                      random_skewers = comparisons_W$random_skewers,
                                      krzanowski = comparisons_W$krzanowski))
    }
  }
}

# Step 5 wrote "B between groups": renamed "B between classes" for the figures
comparisons_B <- read.csv(paste0(folder_tables, "/comparisons_B.csv"))
comparisons_B$level[comparisons_B$level == "B between groups"] <- "B between classes"

comparisons <- rbind(comparisons,
                     data.frame(level = comparisons_B$level,
                                class_1 = comparisons_B$group_1, class_2 = comparisons_B$group_2,
                                random_skewers = comparisons_B$random_skewers,
                                krzanowski = comparisons_B$krzanowski))

summary_table <- read.csv(paste0(folder_tables, "/step_05_summary.csv"))

cat("Comparisons:", nrow(comparisons), "\n")
print(table(comparisons$level))

# ----- 2. Settings of the figures -----
colours <- c("darkmagenta", "darkorange3", "darkcyan", "grey50")
krz_random <- krz_axes / n_variables
show_titles <- figure_format == "presentation"   # in a paper, the caption replaces the title)

# Draws one boxplot panel. values: a list with one vector per box.
draw_boxplot <- function(values, title, y_label, add_points, krz_line) {
  n_boxes <- length(values)
  boxplot(values, ylim = c(0, 1), outline = FALSE, las = 1, xaxt = "n",
          col = colours[1:n_boxes], xlab = "", ylab = y_label, main = title)
  
  # Labels of the boxes: "B between classes" on two lines, the others on one line
  axis(1, at = 1:n_boxes, labels = FALSE)
  for (i in 1:n_boxes) {
    if (names(values)[i] == "B between classes") {
      mtext("B between", side = 1, at = i, line = 1)
      mtext("classes", side = 1, at = i, line = 2)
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

# Margins of the figures by class: space on top for the overall title only in presentations
if (show_titles) {
  outer_margins <- c(0, 0, 1.5, 0)
} else {
  outer_margins <- c(0, 0, 0, 0)
}

# ----- 3. Figures -----
for (method in c("random_skewers", "krzanowski")) {
  method_name <- ifelse(method == "random_skewers", "Random skewers", "Krzanowski")
  krz_line <- method == "krzanowski"
  
  # ===== Version 1: all comparisons =====
  
  # All classes (one figure)
  values <- list()
  for (level in c("I", "W", "B", "B between classes")) {
    values[[level]] <- comparisons[[method]][comparisons$level == level]
  }
  title <- ifelse(show_titles, paste0("All classes - ", method_name), "")
  open_png(paste0("I_W_B_all_classes_", method, ".png"), figure_width_two)
  par(mar = c(4, 4.5, 2, 0.5))
  draw_boxplot(values, title, "similarity between matrices", add_points = FALSE, krz_line = FALSE)
  invisible(dev.off())
  
  # One panel per class
  open_png(paste0("I_W_B_by_class_", method, ".png"), figure_width_full, figure_height_full)
  par(mfrow = figure_panels, mar = c(2.5, 4.5, 2, 0.5), oma = outer_margins)
  for (i in 1:length(groups)) {
    class_name <- groups[i]
    in_class <- comparisons$class_1 == class_name & comparisons$class_2 == class_name
    values <- list()
    for (level in c("I", "W", "B")) {
      values[[level]] <- comparisons[[method]][in_class & comparisons$level == level]
    }
    first_in_row <- (i - 1) %% figure_panels[2] == 0
    y_label <- ifelse(first_in_row, "similarity between matrices", "")
    draw_boxplot(values, class_labels[class_name], y_label, add_points = FALSE, krz_line = FALSE)
  }
  if (show_titles) {
    mtext(method_name, side = 3, outer = TRUE, line = 0.2)
  }
  invisible(dev.off())
  
  # ===== Version 2: one value per family for I and W =====
  
  # All classes (one figure)
  values <- list(
    "I" = summary_table[[paste0("median_I_", method)]],
    "W" = na.omit(summary_table[[paste0("median_W_", method)]]),
    "B" = comparisons_B[[method]][comparisons_B$level == "B"],
    "B between classes" = comparisons_B[[method]][comparisons_B$level == "B between classes"]
  )
  title <- ifelse(show_titles, paste0(method_name, " (family medians)"), "")
  open_png(paste0("I_W_B_family_medians_all_classes_", method, ".png"), figure_width_two)
  par(mar = c(4, 4.5, 2, 0.5))
  draw_boxplot(values, title, "similarity between matrices", add_points = TRUE, krz_line = krz_line)
  invisible(dev.off())
  
  # One panel per class
  open_png(paste0("I_W_B_family_medians_by_class_", method, ".png"), figure_width_full, figure_height_full)
  par(mfrow = figure_panels, mar = c(2.5, 4.5, 2, 0.5), oma = outer_margins)
  for (i in 1:length(groups)) {
    class_name <- groups[i]
    in_class <- summary_table$group == class_name
    B_in_class <- comparisons_B$level == "B" & comparisons_B$group_1 == class_name
    values <- list(
      "I" = summary_table[[paste0("median_I_", method)]][in_class],
      "W" = na.omit(summary_table[[paste0("median_W_", method)]][in_class]),
      "B" = comparisons_B[[method]][B_in_class]
    )
    first_in_row <- (i - 1) %% figure_panels[2] == 0
    y_label <- ifelse(first_in_row, "similarity between matrices", "")
    draw_boxplot(values, class_labels[class_name], y_label, add_points = TRUE, krz_line = krz_line)
  }
  if (show_titles) {
    mtext(paste0(method_name, " (family medians)"), side = 3, outer = TRUE, line = 0.2)
  }
  invisible(dev.off())
}

# ----- 4. Combined figure by class (paper only): a = random skewers, b = Krzanowski -----
if (figure_format == "paper") {
  methods <- c("random_skewers", "krzanowski")
  panel_letters <- c("a", "b")
  
  open_png("I_W_B_by_class_both_methods.png", figure_width_full, figure_height_page)
  # cex = 1: R reduces all text by 0.66 with 4 rows of panels, this cancels it
  # oma: space on the left for one common y-axis title
  par(mfrow = c(4, 2), oma = c(0, 2, 0, 0), cex = 1)
  
  for (m in 1:2) {
    method <- methods[m]
    
    for (i in 1:length(groups)) {
      class_name <- groups[i]
      
      # More space above the first row of each part, for the letter
      if (i <= 2) {
        par(mar = c(2.5, 3, 3.5, 0.5))
      } else {
        par(mar = c(2.5, 3, 2, 0.5))
      }
      
      in_class <- comparisons$class_1 == class_name & comparisons$class_2 == class_name
      values <- list()
      for (level in c("I", "W", "B")) {
        values[[level]] <- comparisons[[method]][in_class & comparisons$level == level]
      }
      par(cex.main = 1.3)   # size of the class names
      draw_boxplot(values, class_labels[class_name], "",
                   add_points = FALSE, krz_line = method == "krzanowski")
      
      # Letter of the part (a or b), at the far left, above the first panel
      if (i == 1) {
        mtext(panel_letters[m], side = 3, line = 2, at = grconvertX(0.01, "ndc", "user"),
              adj = 0, font = 2, cex = 1.5)
      }
    }
  }
  
  # One y-axis title per part, centred on its half of the figure (a = top, b = bottom)
  mtext("Similarity between matrices", side = 2, outer = TRUE, line = 0.5, cex = 1.2, at = 0.75)
  mtext("Similarity between matrices", side = 2, outer = TRUE, line = 0.5, cex = 1.2, at = 0.25)
  invisible(dev.off())
}

# ----- 5. Combined figure for all classes (paper only): a = random skewers, b = Krzanowski -----
if (figure_format == "paper") {
  methods <- c("random_skewers", "krzanowski")
  panel_letters <- c("a", "b")
  
  open_png("I_W_B_all_classes_both_methods.png", figure_width_full, figure_height)
  par(mfrow = c(1, 2), mar = c(4, 4.5, 2.5, 0.5))
  
  for (m in 1:2) {
    method <- methods[m]
    
    values <- list()
    for (level in c("I", "W", "B", "B between classes")) {
      values[[level]] <- comparisons[[method]][comparisons$level == level]
    }
    y_label <- ifelse(m == 1, "Similarity between matrices", "")
    draw_boxplot(values, "", y_label, add_points = FALSE, krz_line = method == "krzanowski")
    
    # Letter of the part (a or b), at the top left of its panel
    mtext(panel_letters[m], side = 3, line = 1, at = grconvertX(0.02, "nfc", "user"),
          adj = 0, font = 2, cex = 1.5)
  }
  invisible(dev.off())
}

# ----- 6. Figure S1 (paper only): family medians, all classes, a = random skewers, b = Krzanowski -----
if (figure_format == "paper") {
  methods <- c("random_skewers", "krzanowski")
  panel_letters <- c("a", "b")
  
  open_png("I_W_B_family_medians_all_classes_both_methods.png", figure_width_full, figure_height)
  par(mfrow = c(1, 2), mar = c(4, 4.5, 2.5, 0.5))
  
  for (m in 1:2) {
    method <- methods[m]
    values <- list(
      "I" = summary_table[[paste0("median_I_", method)]],
      "W" = na.omit(summary_table[[paste0("median_W_", method)]]),
      "B" = comparisons_B[[method]][comparisons_B$level == "B"],
      "B between classes" = comparisons_B[[method]][comparisons_B$level == "B between classes"]
    )
    y_label <- ifelse(m == 1, "Similarity between matrices", "")
    draw_boxplot(values, "", y_label, add_points = TRUE, krz_line = method == "krzanowski")
    mtext(panel_letters[m], side = 3, line = 1, at = grconvertX(0.02, "nfc", "user"),
          adj = 0, font = 2, cex = 1.5)
  }
  invisible(dev.off())
}

# ----- 7. Figure S2 (paper only): family medians by class, a = random skewers, b = Krzanowski -----
if (figure_format == "paper") {
  methods <- c("random_skewers", "krzanowski")
  panel_letters <- c("a", "b")
  
  open_png("I_W_B_family_medians_by_class_both_methods.png", figure_width_full, figure_height_page)
  par(mfrow = c(4, 2), oma = c(0, 2, 0, 0), cex = 1)
  
  for (m in 1:2) {
    method <- methods[m]
    
    for (i in 1:length(groups)) {
      class_name <- groups[i]
      
      if (i <= 2) {
        par(mar = c(2.5, 3, 3.5, 0.5))
      } else {
        par(mar = c(2.5, 3, 2, 0.5))
      }
      
      in_class <- summary_table$group == class_name
      B_in_class <- comparisons_B$level == "B" & comparisons_B$group_1 == class_name
      values <- list(
        "I" = summary_table[[paste0("median_I_", method)]][in_class],
        "W" = na.omit(summary_table[[paste0("median_W_", method)]][in_class]),
        "B" = comparisons_B[[method]][B_in_class]
      )
      par(cex.main = 1.3)
      draw_boxplot(values, class_labels[class_name], "",
                   add_points = TRUE, krz_line = method == "krzanowski")
      
      if (i == 1) {
        mtext(panel_letters[m], side = 3, line = 2, at = grconvertX(0.01, "ndc", "user"),
              adj = 0, font = 2, cex = 1.5)
      }
    }
  }
  
  mtext("Similarity between matrices", side = 2, outer = TRUE, line = 0.5, cex = 1.2, at = 0.75)
  mtext("Similarity between matrices", side = 2, outer = TRUE, line = 0.5, cex = 1.2, at = 0.25)
  invisible(dev.off())
}

cat("Figures written in", folder_figures, figure_folder_name, "\n")