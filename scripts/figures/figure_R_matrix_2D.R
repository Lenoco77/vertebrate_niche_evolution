# ---------------------------------------------------------
# figure_R_matrix_2D.R
# Two-dimensional example to introduce the evolutionary rate matrix (R) of a family
# (size "Figure + text" of the PowerPoint template):
#  1. the mean niche of each species of the family (one point per species)
#  2. the same points with the ellipse expected from R after the age of the family
#     (R x age), centred on the estimated niche of the ancestor
#  3. the same, with the 2 x 2 matrix R (rates and co-evolution in colour)
#  4. P of one species and R of its family, same size and centre (shape and orientation)
# R is the 2 x 2 part of the matrix of the pipeline (step 4b, or step 4).
# Input:  species_means.csv, tree.tre, R_matrix_pic.rds (or R_matrix.rds),
#         climatic_points.csv of the family
# Output: results/figures/R_2D_1_species.png, R_2D_2_ellipse.png,
#         R_2D_3_ellipse_matrix.png, compare_P_R_2D.png
# ---------------------------------------------------------

library(ape)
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

# ----- R: 2 x 2 part of the matrix of the pipeline -----
if (use_pic_matrices) {
  R_file <- paste0(folder, "/R_matrix_pic.rds")
} else {
  R_file <- paste0(folder, "/R_matrix.rds")
}
R_full <- readRDS(R_file)$R
R <- R_full[c(variable_x, variable_y), c(variable_x, variable_y)]

# ----- Ellipse: shape of R, scaled to the spread of the species -----
# The comparisons (random skewers, Krzanowski) only use the shape and orientation
# of R, not its size. Here R is scaled so that its total variance equals the total
# variance of the species means: the ellipse shows the shape of R at the size of
# the cloud of points. The matrix panel shows the real values of R.
species_values <- cbind(values_x, values_y)
scale_factor <- sum(diag(cov(species_values))) / sum(diag(R))

centre <- c(ace(values_x, tree, method = "pic")$ace[1],      # estimated niche of the ancestor
            ace(values_y, tree, method = "pic")$ace[1])
contour <- ellipse(R * scale_factor, centre = centre, level = 0.95)
limits_x <- range(c(values_x, contour[, 1]))
limits_y <- range(c(values_y, contour[, 2]))

# For information: spread predicted by Brownian motion compared with the real spread
shared_times <- vcv(tree)
n_species <- Ntip(tree)
effective_time <- (mean(diag(shared_times)) - mean(shared_times)) * n_species / (n_species - 1)
age_family <- max(node.depth.edgelength(tree))

# Draws the left panel: species means, with or without the ellipse
draw_species <- function(show_ellipse) {
  par(mar = c(4, 4.5, 2, 0.5))
  transparency <- ifelse(show_ellipse, 0.35, 0.6)
  plot(values_x, values_y, pch = 16, col = adjustcolor("grey30", alpha.f = transparency),
       xlim = limits_x, ylim = limits_y, xlab = name_x, ylab = name_y, las = 1)
  if (show_ellipse) {
    polygon(contour[, 1], contour[, 2], col = adjustcolor(colour_ellipse, alpha.f = 0.12), border = NA)
    lines(contour[, 1], contour[, 2], col = colour_ellipse, lwd = 3)
    points(centre[1], centre[2], pch = 3, cex = 1.5, lwd = 2, col = colour_ellipse)
    title(main = paste0(family, ": evolution matrix R"), cex.main = 1.1)
  } else {
    title(main = paste0(family, ": mean niche of ", Ntip(tree), " species"), cex.main = 1.1)
  }
}

# ----- Figures 1 to 3 (same layout: plot on the left, matrix panel on the right) -----
for (step in 1:3) {
  file_name <- c("R_2D_1_species.png", "R_2D_2_ellipse.png", "R_2D_3_ellipse_matrix.png")[step]
  open_png(file_name, figure_width_text)
  layout(matrix(1:2, nrow = 1), widths = c(2.3, 1))
  draw_species(show_ellipse = step >= 2)
  par(mar = c(4, 0, 2, 0.5))
  if (step == 3) {
    draw_matrix_2D(R, "R", colour_ellipse, label_x, label_y, "rate", "co-evolution")
  } else {
    plot.new()      # empty panel, so the plot keeps the same position
  }
  invisible(dev.off())
}

# ----- Figure 4: P of one species and R of its family, same size and centre -----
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

cat("Age of the family:", round(age_family, 2), "| effective time:", round(effective_time, 2), "\n")
cat("Total variance of the species means:", round(sum(diag(cov(species_values))), 3),
    "| predicted by Brownian motion (R x effective time):", round(sum(diag(R)) * effective_time, 3), "\n")
cat("Rates:", round(R[1, 1], 3), "(", variable_x, ") and", round(R[2, 2], 3), "(", variable_y, ")\n")
cat("Co-evolution:", round(R[1, 2], 3), "| correlation:", round(cov2cor(R)[1, 2], 2), "\n")
cat("Figures saved in", folder_figures, "\n")