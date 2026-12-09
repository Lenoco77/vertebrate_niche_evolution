# ---------------------------------------------------------
# figure_P_matrix_2D.R
# Two-dimensional example to introduce P matrices and ellipses
# (size "Figure + text" of the PowerPoint template):
#  1. the distinct climatic points of one species, on two variables
#  2. the same points with their 95 % ellipse
#  3. the same, with the 2 x 2 covariance matrix (variances and covariances in colour)
# The matrix is drawn in a panel on the right; in figures 1 and 2 this panel is
# empty, so that the points do not move from one figure to the next.
# Same data as the pipeline (variables transformed and scaled on the world climate).
# Species chosen automatically: no extreme point, most elongated ellipse.
# Input:  data/processed/<group>/<family>/climatic_points.csv
# Output: results/figures/P_2D_1_points.png, P_2D_2_ellipse.png, P_2D_3_ellipse_matrix.png
# ---------------------------------------------------------

library(data.table)
library(ellipse)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- Settings of this figure -----
group <- "amphibians"
family <- "Mantellidae"
species <- ""                        # leave "" for the automatic choice, or write a species name
min_points <- 30
variable_x <- "bio_1"
variable_y <- "elev"
name_x <- "Mean annual temperature (world SD units)"
name_y <- "Elevation (world SD units)"
label_x <- "Temp."                   # short names written next to the matrix
label_y <- "Elev."
colour_ellipse <- "darkcyan"

all_points <- as.data.frame(fread(paste0(folder_family(group, family), "/climatic_points.csv")))

# ----- Automatic choice of the species -----
if (species == "") {
  candidates <- data.frame()
  limit_99 <- qchisq(0.99, df = 2)          # squared distance of the 99 % ellipse
  for (s in unique(all_points$species)) {
    pts <- unique(all_points[all_points$species == s, c(variable_x, variable_y)])
    if (nrow(pts) >= min_points) {
      distances <- mahalanobis(pts, colMeans(pts), cov(pts))
      candidates <- rbind(candidates,
                          data.frame(species = s, n_points = nrow(pts),
                                     max_distance = round(max(distances), 1),
                                     correlation = round(cor(pts[, 1], pts[, 2]), 2)))
    }
  }
  # Species without extreme point, from the most elongated ellipse to the least
  good <- candidates[candidates$max_distance < limit_99, ]
  good <- good[order(abs(good$correlation), decreasing = TRUE), ]
  cat("Candidate species (no point outside the 99 % ellipse):\n")
  print(head(good, 10))
  species <- good$species[1]
}

species_points <- unique(all_points[all_points$species == species, c(variable_x, variable_y)])
cat("\nChosen species:", species, "|", nrow(species_points), "distinct climatic points\n")

# ----- 2 x 2 covariance matrix, centre and ellipse -----
P <- cov(species_points)
centre <- colMeans(species_points)
contour <- ellipse(P, centre = centre, level = 0.95)
limits_x <- range(c(species_points[, 1], contour[, 1]))
limits_y <- range(c(species_points[, 2], contour[, 2]))
species_label <- gsub("_", " ", species)

# Draws the left panel: points, with or without the ellipse
draw_points <- function(show_ellipse) {
  par(mar = c(4, 4.5, 2, 0.5))
  transparency <- ifelse(show_ellipse, 0.35, 0.6)
  plot(species_points[, 1], species_points[, 2], pch = 16,
       col = adjustcolor("grey30", alpha.f = transparency),
       xlim = limits_x, ylim = limits_y, xlab = name_x, ylab = name_y, las = 1)
  if (show_ellipse) {
    polygon(contour[, 1], contour[, 2], col = adjustcolor(colour_ellipse, alpha.f = 0.15), border = NA)
    lines(contour[, 1], contour[, 2], col = colour_ellipse, lwd = 3)
    points(centre[1], centre[2], pch = 3, cex = 1.5, lwd = 2, col = colour_ellipse)
    title(main = bquote(italic(.(species_label)) ~ "- 95 % ellipse"), cex.main = 1.1)
  } else {
    title(main = bquote(italic(.(species_label)) ~ "-" ~ .(nrow(species_points)) ~ "distinct points"),
          cex.main = 1.1)
  }
}

# ----- The three figures (same layout: plot on the left, matrix panel on the right) -----
for (step in 1:3) {
  file_name <- c("P_2D_1_points.png", "P_2D_2_ellipse.png", "P_2D_3_ellipse_matrix.png")[step]
  open_png(file_name, figure_width_text)
  layout(matrix(1:2, nrow = 1), widths = c(2.3, 1))
  draw_points(show_ellipse = step >= 2)
  par(mar = c(4, 0, 2, 0.5))
  if (step == 3) {
    draw_matrix_2D(P, "P", colour_ellipse, label_x, label_y, "variance", "covariance")
  } else {
    plot.new()      # empty panel, so the plot keeps the same position
  }
  invisible(dev.off())
}

cat("Variances:", round(P[1, 1], 3), "(", variable_x, ") and", round(P[2, 2], 3), "(", variable_y, ")\n")
cat("Covariance:", round(P[1, 2], 3), "| correlation:", round(cov2cor(P)[1, 2], 2), "\n")
cat("Figures saved in", folder_figures, "\n")