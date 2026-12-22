# ---------------------------------------------------------
# figure_concept.R
# Conceptual figure of the introduction (paper format):
#  a. niche of one species: distinct climatic points and 95 % ellipse of P
#  b. niche evolution of its family: evolutionary changes (one phylogenetic
#     contrast per node) and 95 % ellipse of R
#  c. scheme of the three levels of comparison, the comparison of P and R
#     with the global climate (E) and the four hypotheses
# Two variables only (mean annual temperature and elevation), for illustration.
# Family and species chosen automatically: no extreme point, and the strongest
# correlation between the two variables. The ellipses of panel c are fictitious.
# Output: concept_figure.png (results/figures/paper/ in the paper format)
# ---------------------------------------------------------

library(ape)
library(ellipse)
library(data.table)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- Settings of this figure -----
variable_x <- "bio_1"
variable_y <- "elev"
min_species <- 30             # families with at least this number of species
min_points <- 30              # species with at least this number of distinct points
max_distance_allowed <- 20    # no evolutionary change far outside the ellipse of R
colour_P <- "steelblue4"
colour_R <- "firebrick"
colour_I <- "darkmagenta"     # same colours as the levels in the result figures
colour_W <- "darkorange3"
colour_B <- "darkcyan"
colour_E <- "darkgreen"
figure_width_concept <- 6.3   # in (16 cm, the width of the text in Word)
figure_height_concept <- 6.9  # in (17.5 cm, leaves room for the caption)

if (use_pic_matrices) {
  R_file_name <- "R_matrix_pic.rds"
} else {
  R_file_name <- "R_matrix.rds"
}
limit_99 <- qchisq(0.99, df = 2)   # squared distance of the 99 % ellipse

# ----- Evolutionary changes and R of one family (2 variables) -----
family_changes <- function(group, family) {
  folder <- folder_family(group, family)
  tree <- read.tree(paste0(folder, "/tree.tre"))
  means <- read.csv(paste0(folder, "/species_means.csv"))
  rownames(means) <- means$species
  values_x <- means[tree$tip.label, variable_x]
  values_y <- means[tree$tip.label, variable_y]
  names(values_x) <- tree$tip.label
  names(values_y) <- tree$tip.label
  R <- readRDS(paste0(folder, "/", R_file_name))$R[c(variable_x, variable_y), c(variable_x, variable_y)]
  return(list(changes = cbind(pic(values_x, tree), pic(values_y, tree)),
              R = R, n_species = Ntip(tree)))
}

# ----- 1. Automatic choice of the family -----
candidates <- data.frame()
for (group in groups) {
  for (family in list_families(group)) {
    if (!file.exists(paste0(folder_family(group, family), "/", R_file_name))) {
      next
    }
    result <- family_changes(group, family)
    if (result$n_species < min_species) {
      next
    }
    distances <- mahalanobis(result$changes, c(0, 0), result$R)
    candidates <- rbind(candidates,
                        data.frame(group = group, family = family, n_species = result$n_species,
                                   max_distance = round(max(distances), 1),
                                   correlation = round(cov2cor(result$R)[1, 2], 2)))
  }
}
# Families without extreme changes, then the strongest correlation
good_families <- candidates[candidates$max_distance < max_distance_allowed, ]
good_families <- good_families[order(abs(good_families$correlation), decreasing = TRUE), ]
cat("Candidate families (strongest correlation first):\n")
print(head(good_families, 10))
group <- good_families$group[1]
family <- good_families$family[1]
cat("\nChosen family:", family, "(", group, ")\n")

result <- family_changes(group, family)
changes <- result$changes
R <- result$R
contour_R <- ellipse(R, centre = c(0, 0), level = 0.95)

# ----- 2. Automatic choice of the species in this family -----
all_points <- as.data.frame(fread(paste0(folder_family(group, family), "/climatic_points.csv")))
species_candidates <- data.frame()
for (s in unique(all_points$species)) {
  points_s <- unique(all_points[all_points$species == s, c(variable_x, variable_y)])
  if (nrow(points_s) >= min_points) {
    distances <- mahalanobis(points_s, colMeans(points_s), cov(points_s))
    species_candidates <- rbind(species_candidates,
                                data.frame(species = s, n_points = nrow(points_s),
                                           max_distance = max(distances),
                                           correlation = cor(points_s[, 1], points_s[, 2])))
  }
}
good <- species_candidates[species_candidates$max_distance < limit_99, ]
good <- good[order(abs(good$correlation), decreasing = TRUE), ]
cat("\nCandidate species (strongest correlation first):\n")
print(head(good, 5))
example_species <- good$species[1]
cat("\nChosen species:", example_species, "\n")

points_P <- unique(all_points[all_points$species == example_species, c(variable_x, variable_y)])
P <- cov(points_P)
contour_P <- ellipse(P, centre = colMeans(points_P), level = 0.95)

# ----- Small functions -----
# Ellipse filled in white (centre, half-axes a and b, angle in degrees)
draw_ellipse <- function(x0, y0, a, b, angle, colour, thickness = 2) {
  t <- seq(0, 2 * pi, length.out = 200)
  r <- angle * pi / 180
  x <- x0 + a * cos(t) * cos(r) - b * sin(t) * sin(r)
  y <- y0 + a * cos(t) * sin(r) + b * sin(t) * cos(r)
  polygon(x, y, col = "white", border = colour, lwd = thickness)
}

# Letter of a panel, at its top left
panel_letter <- function(letter) {
  mtext(letter, side = 3, line = 0.6, at = grconvertX(0.01, "nfc", "user"),
        adj = 0, font = 2, cex = 1.5)
}

# ----- Figure -----
open_png("concept_figure.png", figure_width_concept, figure_height_concept)
layout(matrix(c(1, 2, 3, 3), nrow = 2, byrow = TRUE), heights = c(1, 1.5))
par(cex = 1)    # R reduces the text with several panels: this cancels it

# a. P
par(mar = c(4.5, 5.2, 2, 1), mgp = c(3.4, 0.7, 0))
plot(points_P[, 1], points_P[, 2], pch = 16, cex = 0.6, col = adjustcolor("grey30", alpha.f = 0.4),
     xlim = range(c(points_P[, 1], contour_P[, 1])), ylim = range(c(points_P[, 2], contour_P[, 2])),
     las = 1, xlab = "", ylab = "Elevation")
title(xlab = "Mean annual temperature", line = 2.5)
polygon(contour_P[, 1], contour_P[, 2], col = adjustcolor(colour_P, alpha.f = 0.15), border = NA)
lines(contour_P[, 1], contour_P[, 2], col = colour_P, lwd = 2)
top <- which.max(contour_P[, 2])
text(contour_P[top, 1], contour_P[top, 2], "P", pos = 3, col = colour_P, font = 2, cex = 1.3, xpd = NA)
panel_letter("a")

# b. R
plot(changes[, 1], changes[, 2], pch = 16, cex = 0.6, col = adjustcolor("grey30", alpha.f = 0.5),
     xlim = range(c(changes[, 1], contour_R[, 1])), ylim = range(c(changes[, 2], contour_R[, 2])),
     las = 1, xlab = "", ylab = "Change in elevation")
title(xlab = "Change in temperature", line = 2.5)
abline(h = 0, v = 0, lty = 3, col = "grey60")
polygon(contour_R[, 1], contour_R[, 2], col = adjustcolor(colour_R, alpha.f = 0.12), border = NA)
lines(contour_R[, 1], contour_R[, 2], col = colour_R, lwd = 2)
top <- which.max(contour_R[, 2])
text(contour_R[top, 1], contour_R[top, 2], "R", pos = 3, col = colour_R, font = 2, cex = 1.3, xpd = NA)
panel_letter("b")

# c. Scheme of the three levels of comparison and of the comparison with E
par(mar = c(0, 0, 1.5, 0))
plot.new()
plot.window(xlim = c(-1.5, 10.2), ylim = c(-1, 8))

x_root <- 1
x_family <- 3.2
x_sister <- 4.6
x_tips_end <- 6.3
x_P <- 7
y_sister1 <- 6.5
y_family1 <- 5.75
y_sister2 <- 1.5
y_family2 <- 2.25

# Tree
segments(x_root, y_family2, x_root, y_family1, lwd = 1.5)
segments(x_root, y_family1, x_family, y_family1, lwd = 1.5)
segments(x_root, y_family2, x_family, y_family2, lwd = 1.5)
segments(x_family, 5, x_family, y_sister1, lwd = 1.5)
segments(x_family, y_sister1, x_sister, y_sister1, lwd = 1.5)
segments(x_family, 5, x_tips_end, 5, lwd = 1.5)
segments(x_sister, 6, x_sister, 7, lwd = 1.5)
segments(x_sister, 7, x_tips_end, 7, lwd = 1.5)
segments(x_sister, 6, x_tips_end, 6, lwd = 1.5)
segments(x_family, y_sister2, x_family, 3, lwd = 1.5)
segments(x_family, 3, x_tips_end, 3, lwd = 1.5)
segments(x_family, y_sister2, x_sister, y_sister2, lwd = 1.5)
segments(x_sister, 1, x_sister, 2, lwd = 1.5)
segments(x_sister, 2, x_tips_end, 2, lwd = 1.5)
segments(x_sister, 1, x_tips_end, 1, lwd = 1.5)

# Fictitious ellipses: P of each species, R of each family
shapes_P <- data.frame(y = c(7, 6, 5, 3, 2, 1),
                       a = c(0.55, 0.50, 0.45, 0.55, 0.40, 0.50),
                       b = c(0.18, 0.25, 0.15, 0.20, 0.28, 0.14),
                       angle = c(35, 20, 50, 65, 40, 10))
for (k in 1:nrow(shapes_P)) {
  draw_ellipse(x_P, shapes_P$y[k], shapes_P$a[k], shapes_P$b[k], shapes_P$angle[k], colour_P)
}
draw_ellipse(x_family, y_family1, 0.6, 0.24, 30, colour_R, 2.5)
draw_ellipse(x_family, y_family2, 0.55, 0.28, 55, colour_R, 2.5)

# Labels: P above the species, R next to the R of family 2, family names along the branches
text(x_P, 7.75, "P", col = colour_P, font = 2, cex = 1.3)
text(x_family + 0.75, y_family2, "R", col = colour_R, font = 2, cex = 1.3)
text(x_root + 0.1, y_family1 + 0.3, "Family 1", adj = 0, font = 2)
text(x_root + 0.1, y_family2 - 0.3, "Family 2", adj = 0, font = 2)

# H1 (level I): two species of the same family
x_I <- 7.85
segments(x_I, 7, x_I, 6, lwd = 2.5, col = colour_I)
segments(x_I, 7, x_I - 0.12, 7, lwd = 2.5, col = colour_I)
segments(x_I, 6, x_I - 0.12, 6, lwd = 2.5, col = colour_I)
text(x_I + 0.15, 6.5, "H1 (I)", adj = 0, col = colour_I, font = 2, cex = 1.2)

# H2 (level W): a species and the R matrix of its family
arrows(x_P - 0.55, 5.2, x_family + 0.65, 5.75, lty = 2, lwd = 2, col = colour_W, code = 3, length = 0.08)
text(5.3, 5.75, "H2 (W)", col = colour_W, font = 2, cex = 1.2)

# H3 (level B): R matrices of two families
x_B <- 2.55
arrows(x_B, y_family1 - 0.45, x_B, y_family2 + 0.45, lty = 2, lwd = 2, col = colour_B, code = 3, length = 0.08)
text(x_B - 0.15, (y_family1 + y_family2) / 2, "H3 (B)", adj = 1, col = colour_B, font = 2, cex = 1.2)

# H4: P and R compared with the global climate (E), below the tree
x_E <- 2.2
y_E <- -0.35
draw_ellipse(x_E, y_E, 0.7, 0.4, 15, colour_E, 2.5)
text(x_E - 0.85, y_E + 0.2, "E", adj = 1, col = colour_E, font = 2, cex = 1.3)
text(x_E - 0.85, y_E - 0.25, "Global climate", adj = 1, col = colour_E, cex = 0.9)
arrows(x_E + 0.3, y_E + 0.45, x_family - 0.35, y_family2 - 0.55, lty = 2, lwd = 2, col = colour_E, code = 3, length = 0.08)
arrows(x_E + 0.75, y_E + 0.1, x_P - 0.55, 0.85, lty = 2, lwd = 2, col = colour_E, code = 3, length = 0.08)
text(5, -0.05, "H4", col = colour_E, font = 2, cex = 1.2)

panel_letter("c")
invisible(dev.off())

cat("Figure saved in", folder_figures, figure_folder_name, "\n")