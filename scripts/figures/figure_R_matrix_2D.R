# ---------------------------------------------------------
# figure_R_matrix_2D.R
# Two-dimensional example to introduce the evolutionary rate matrix (R) of a family
# (size "Figure + text" of the PowerPoint template). Same logic as the figures of P:
# points, then their ellipse, then their matrix.
#  1. the mean niche of each species of the family
#  2. the same, with the tree drawn in the climate space (where the changes happen)
#  3. the evolutionary changes: one point per node of the tree (phylogenetic
#     contrast = difference between the two daughter lineages, divided by the
#     square root of the time since they split)
#  4. the same, with the 95 % ellipse of R
#  5. the same, with the 2 x 2 matrix R (rates and co-evolution in colour)
#  6. P of one species and R of its family, same size and centre (shape and orientation)
# R is the covariance of the changes; it is the 2 x 2 part of the matrix of the
# pipeline (step 4b, or step 4).
# Input:  species_means.csv, tree.tre, R_matrix_pic.rds (or R_matrix.rds),
#         climatic_points.csv of the family
# Output: results/figures/R_2D_1_species.png ... R_2D_5_changes_ellipse_matrix.png,
#         compare_P_R_2D.png
# ---------------------------------------------------------

library(ape)
library(phytools)
library(ellipse)
library(data.table)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- Settings of this figure -----
group <- "amphibians"
family <- "Mantellidae"
variable_x <- "bio_1"
variable_y <- "elev"
name_x <- "Mean annual temperature (world SD units)"
name_y <- "Elevation (world SD units)"
label_x <- "Temp."
label_y <- "Elev."
colour_ellipse <- "firebrick"
example_species_P <- "Guibemantis_pulcher"     # species used for the comparison P vs R

folder <- folder_family(group, family)

# ----- Species means and tree (as in the pipeline) -----
tree <- read.tree(paste0(folder, "/tree.tre"))
means <- read.csv(paste0(folder, "/species_means.csv"))
rownames(means) <- means$species
values_x <- means[tree$tip.label, variable_x]
values_y <- means[tree$tip.label, variable_y]
names(values_x) <- tree$tip.label
names(values_y) <- tree$tip.label

# ----- Evolutionary changes: one phylogenetic contrast per node -----
# The sign of a contrast is arbitrary (which daughter lineage is subtracted),
# but it is the same for both variables, so the cloud is centred on 0 and its
# covariance shows whether the two variables change together.
changes_x <- pic(values_x, tree)
changes_y <- pic(values_y, tree)

# ----- R: 2 x 2 part of the matrix of the pipeline -----
if (use_pic_matrices) {
  R_file <- paste0(folder, "/R_matrix_pic.rds")
} else {
  R_file <- paste0(folder, "/R_matrix.rds")
}
R_full <- readRDS(R_file)$R
R <- R_full[c(variable_x, variable_y), c(variable_x, variable_y)]
contour <- ellipse(R, centre = c(0, 0), level = 0.95)

limits_x <- range(c(changes_x, contour[, 1]))
limits_y <- range(c(changes_y, contour[, 2]))

# Opens a figure with the same layout as the figures of P
# (plot on the left, panel for the matrix on the right)
open_figure <- function(file_name) {
  open_png(file_name, figure_width_text)
  layout(matrix(1:2, nrow = 1), widths = c(2.3, 1))
  par(mar = c(4, 4.5, 2, 0.5))
}

# Closes a figure: matrix panel on the right (or empty panel)
close_figure <- function(show_matrix) {
  par(mar = c(4, 0, 2, 0.5))
  if (show_matrix) {
    draw_matrix_2D(R, "R", colour_ellipse, label_x, label_y, "rate", "co-evolution")
  } else {
    plot.new()      # empty panel, so the plot keeps the same position
  }
  invisible(dev.off())
}

# ----- Figure 1: mean niche of each species -----
open_figure("R_2D_1_species.png")
plot(values_x, values_y, pch = 16, col = adjustcolor("grey30", alpha.f = 0.6),
     xlab = name_x, ylab = name_y, las = 1)
title(main = paste0(family, ": mean niche of ", Ntip(tree), " species"), cex.main = 1.1)
close_figure(show_matrix = FALSE)

# ----- Figure 2: the tree in the climate space -----
open_figure("R_2D_2_tree.png")
phylomorphospace(tree, cbind(values_x, values_y), label = "off",
                 node.size = c(0, 1), xlab = name_x, ylab = name_y, las = 1)
title(main = paste0(family, ": species and tree"), cex.main = 1.1)
close_figure(show_matrix = FALSE)

# ----- Figures 3 to 5: the changes, their ellipse and the matrix R -----
for (step in 3:5) {
  file_name <- c("R_2D_3_changes.png", "R_2D_4_changes_ellipse.png",
                 "R_2D_5_changes_ellipse_matrix.png")[step - 2]
  open_figure(file_name)
  plot(changes_x, changes_y, pch = 16, col = adjustcolor("grey30", alpha.f = 0.5),
       xlim = limits_x, ylim = limits_y, las = 1,
       xlab = "Change in temperature", ylab = "Change in elevation")
  abline(h = 0, v = 0, lty = 3, col = "grey60")
  if (step >= 4) {
    polygon(contour[, 1], contour[, 2], col = adjustcolor(colour_ellipse, alpha.f = 0.12), border = NA)
    lines(contour[, 1], contour[, 2], col = colour_ellipse, lwd = 3)
  }
  title(main = paste0(family, ": ", length(changes_x), " evolutionary changes"), cex.main = 1.1)
  close_figure(show_matrix = (step == 5))
}

# ----- Figure 6: P of one species and R of its family, same size and centre -----
all_points <- as.data.frame(fread(paste0(folder, "/climatic_points.csv")))
points_P <- unique(all_points[all_points$species == example_species_P, c(variable_x, variable_y)])
P <- cov(points_P)

# Same size for both matrices (divided by the sum of their variances): only shape and orientation remain
contour_P <- ellipse(P / sum(diag(P)), centre = c(0, 0), level = 0.95)
contour_R <- ellipse(R / sum(diag(R)), centre = c(0, 0), level = 0.95)
limits <- range(c(contour_P, contour_R))

open_png("compare_P_R_2D.png", figure_width_text)
par(mar = c(4, 4.5, 2, 0.5))
plot(0, 0, type = "n", xlim = limits, ylim = limits, asp = 1, las = 1,
     xlab = "Mean annual temperature", ylab = "Elevation")
abline(h = 0, v = 0, lty = 3, col = "grey60")
lines(contour_P[, 1], contour_P[, 2], col = "darkcyan", lwd = 3)
lines(contour_R[, 1], contour_R[, 2], col = colour_ellipse, lwd = 3)
legend("topright", bty = "n", lwd = 3, col = c("darkcyan", colour_ellipse),
       legend = c(paste0("P (", gsub("_", " ", example_species_P), ")"), paste0("R (", family, ")")))
title(main = "Same size: same shape and orientation?", cex.main = 1.1)
invisible(dev.off())

# ----- Check: R from the pipeline and covariance of the changes -----
cat("R from the pipeline:\n")
print(round(R, 3))
cat("Covariance of the", length(changes_x), "changes (sum of squares / number of species):\n")
print(round(crossprod(cbind(changes_x, changes_y)) / Ntip(tree), 3))
cat("Figures saved in", folder_figures, "\n")