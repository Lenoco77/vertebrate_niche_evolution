# ---------------------------------------------------------
# figure_I_W_B_schema.R
# Illustrative scheme of the three levels of comparison
# (size "Figure only" of the PowerPoint template):
#  I : P vs P (two species of the same family)
#  W : P vs R (a species vs the evolution matrix of its family)
#  B : R vs R (evolution matrices of two families)
# Binary tree; ellipses are fictitious (shapes and orientations chosen for illustration).
# Legends on the right of the tree.
# Output: results/figures/schema_I_W_B.png
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

colour_P <- "darkcyan"
colour_R <- "firebrick"
colour_I <- "darkmagenta"
colour_W <- "darkorange3"
colour_B <- "darkgreen"

# ----- Small function: an ellipse filled in white (centre, half-axes a and b, angle in degrees) -----
draw_ellipse <- function(x0, y0, a, b, angle, colour, thickness = 2.5) {
  t <- seq(0, 2 * pi, length.out = 200)
  r <- angle * pi / 180
  x <- x0 + a * cos(t) * cos(r) - b * sin(t) * sin(r)
  y <- y0 + a * cos(t) * sin(r) + b * sin(t) * cos(r)
  polygon(x, y, col = "white", border = colour, lwd = thickness)
}

# ----- Positions -----
x_root <- 1
x_family <- 3.2          # node of each family
x_sister <- 4.6          # node of the two sister species in each family
x_tips_end <- 6.3
x_P <- 7
x_legend <- 9            # left side of the legends

# Family 1: tips at y = 7, 6 (sisters) and 5 ; Family 2: tips at y = 3 and 2, 1 (sisters)
y_sister1 <- 6.5         # node of the sisters 7 and 6
y_family1 <- 5.75        # node of family 1 (between 6.5 and 5)
y_sister2 <- 1.5         # node of the sisters 2 and 1
y_family2 <- 2.25        # node of family 2 (between 3 and 1.5)

# Fictitious ellipses: half-axes (a, b) and angle, different for each species
shapes_P <- data.frame(y = c(7, 6, 5, 3, 2, 1),
                       a = c(0.55, 0.50, 0.45, 0.55, 0.40, 0.50),
                       b = c(0.18, 0.25, 0.15, 0.20, 0.28, 0.14),
                       angle = c(35, 20, 50, 65, 40, 10))

open_png("schema_I_W_B.png", figure_width_full)
par(mar = c(0, 0, 2.6, 0))
plot.new()
plot.window(xlim = c(0.6, 14.2), ylim = c(0.5, 7.6))

# ----- Tree (binary) -----
# Root
segments(x_root, y_family2, x_root, y_family1, lwd = 2)
segments(x_root, y_family1, x_family, y_family1, lwd = 2)
segments(x_root, y_family2, x_family, y_family2, lwd = 2)

# Family 1: node -> sisters (6.5) and species at 5
segments(x_family, 5, x_family, y_sister1, lwd = 2)
segments(x_family, y_sister1, x_sister, y_sister1, lwd = 2)
segments(x_family, 5, x_tips_end, 5, lwd = 2)
segments(x_sister, 6, x_sister, 7, lwd = 2)
segments(x_sister, 7, x_tips_end, 7, lwd = 2)
segments(x_sister, 6, x_tips_end, 6, lwd = 2)

# Family 2: node -> species at 3 and sisters (1.5)
segments(x_family, y_sister2, x_family, 3, lwd = 2)
segments(x_family, 3, x_tips_end, 3, lwd = 2)
segments(x_family, y_sister2, x_sister, y_sister2, lwd = 2)
segments(x_sister, 1, x_sister, 2, lwd = 2)
segments(x_sister, 2, x_tips_end, 2, lwd = 2)
segments(x_sister, 1, x_tips_end, 1, lwd = 2)

# ----- P ellipses (species) and R ellipses (families) -----
for (k in 1:nrow(shapes_P)) {
  draw_ellipse(x_P, shapes_P$y[k], shapes_P$a[k], shapes_P$b[k], shapes_P$angle[k], colour_P)
}
draw_ellipse(x_family, y_family1, 0.6, 0.24, 30, colour_R, 3)
draw_ellipse(x_family, y_family2, 0.55, 0.28, 55, colour_R, 3)

text(x_family - 0.15, 6.6, "Family 1", adj = 1, font = 2)
text(x_family - 0.15, 1.4, "Family 2", adj = 1, font = 2)

# ----- I: two sister species of the same family -----
x_I <- 7.85
segments(x_I, 7, x_I, 6, lwd = 3, col = colour_I)
segments(x_I, 7, x_I - 0.12, 7, lwd = 3, col = colour_I)
segments(x_I, 6, x_I - 0.12, 6, lwd = 3, col = colour_I)
text(x_I + 0.15, 6.5, "I", adj = 0, col = colour_I, font = 2, cex = 1.6)

# ----- W: one species vs the evolution matrix of its family (free space between 5 and 6.5) -----
arrows(x_P - 0.55, 5.2, x_family + 0.65, 5.75, lty = 2, lwd = 2.5, col = colour_W,
       code = 3, length = 0.1)
text(5.3, 5.75, "W", col = colour_W, font = 2, cex = 1.6)

# ----- B: evolution matrices of two families -----
x_B <- 2.55
arrows(x_B, y_family1 - 0.35, x_B, y_family2 + 0.35, lty = 2, lwd = 2.5, col = colour_B,
       code = 3, length = 0.1)
text(x_B - 0.15, (y_family1 + y_family2) / 2, "B", adj = 1, col = colour_B, font = 2, cex = 1.6)

# ----- Legends on the right -----
legend(x_legend, 6.8, bty = "n", lwd = c(3, 3), col = c(colour_P, colour_R),
       legend = c("P: niche of a species", "R: evolution matrix of a family"))
legend(x_legend, 4.2, bty = "n", lwd = c(3, 2.5, 2.5), lty = c(1, 2, 2),
       col = c(colour_I, colour_W, colour_B),
       legend = c("I: P vs P (species of the same family)",
                  "W: P vs R (species vs its family)",
                  "B: R vs R (families vs each other)"))

title(main = "Three levels of comparison", cex.main = 1.2, line = 1.3)
mtext("Illustrative example: ellipses are fictitious", side = 3, line = 0.1, cex = 0.9, font = 3)
invisible(dev.off())
cat("Figure saved:", paste0(folder_figures, "/schema_I_W_B.png"), "\n")