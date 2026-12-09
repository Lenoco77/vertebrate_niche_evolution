# ---------------------------------------------------------
# figure_phylogeny_methods.R
# Why we need a phylogeny (size "Figure only" of the PowerPoint template):
#  A. Classification: tree of the group, branches coloured by family (units compared in I, W, B)
#  B. Branch lengths: zoom on one family, with a time axis and the values of one variable
#     at the tips (close relatives have similar niches; Brownian motion needs time)
# A bracket around the example family in A and an arrow to the root of B show the zoom.
# Input:  MCC tree of the group, tree.tre and species_means.csv of each family (step 2)
# Output: results/figures/phylogeny_methods.png
# ---------------------------------------------------------

library(ape)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- Settings of this figure -----
group <- "amphibians"
example_family <- "Mantellidae"
example_variable <- "bio_1"
example_variable_name <- "Mean annual\ntemperature"     # written above the colour scale

# =========================================================
# Data
# =========================================================

# ----- Family of each species kept in the pipeline (step 2) -----
species_family <- c()
for (f in list_families(group)) {
  file_tree <- paste0(folder_family(group, f), "/tree.tre")
  if (file.exists(file_tree)) {
    tips <- read.tree(file_tree)$tip.label
    family_of_tips <- rep(f, length(tips))
    names(family_of_tips) <- tips
    species_family <- c(species_family, family_of_tips)
  }
}

# ----- Group tree, restricted to these species -----
group_tree <- read.tree(path_tree_mcc(group))
group_tree <- keep.tip(group_tree, intersect(group_tree$tip.label, names(species_family)))
group_tree <- ladderize(group_tree)
n_tips <- Ntip(group_tree)
tip_family <- species_family[group_tree$tip.label]

# ----- Colours: one per family, branches inside a family get its colour -----
family_names <- sort(unique(tip_family))
family_colours <- hcl.colors(length(family_names), "Dark 3")
names(family_colours) <- family_names

edge_colours <- rep("grey75", nrow(group_tree$edge))
edge_widths <- rep(0.8, nrow(group_tree$edge))
for (f in family_names) {
  tips_f <- group_tree$tip.label[tip_family == f]
  if (length(tips_f) >= 2) {
    edges_f <- which.edge(group_tree, tips_f)
    edge_colours[edges_f] <- family_colours[f]
    if (f == example_family) {
      edge_widths[edges_f] <- 1.8      # example family drawn a bit thicker
    }
  }
}

# ----- Example family tree and values of the example variable -----
folder_f <- folder_family(group, example_family)
family_tree <- ladderize(read.tree(paste0(folder_f, "/tree.tre")))
means <- read.csv(paste0(folder_f, "/species_means.csv"))
rownames(means) <- means$species
values <- means[family_tree$tip.label, example_variable]

gradient <- hcl.colors(100, "Zissou 1")
position <- round(99 * (values - min(values)) / (max(values) - min(values))) + 1
tip_colours <- gradient[position]

# ----- Rotation of the fan tree so that the example family faces the right panel -----
# First plot in a temporary file, only to know where the tips are
png(tempfile())
plot(group_tree, type = "fan", show.tip.label = FALSE)
coords <- get("last_plot.phylo", envir = .PlotPhyloEnv)
invisible(dev.off())

tips_example <- which(tip_family == example_family)
angles <- atan2(coords$yy[tips_example], coords$xx[tips_example])
mean_angle <- atan2(mean(sin(angles)), mean(cos(angles)))
rotation <- -mean_angle * 180 / pi            # in degrees, brings the family to the right

# =========================================================
# Figure
# =========================================================
open_png("phylogeny_methods.png", figure_width_full)
layout(matrix(1:2, nrow = 1), widths = c(1, 2.1))     # panel A about square

# ----- Panel A: classification -----
par(mar = c(0.5, 0.5, 2, 0.5))
plot(group_tree, type = "fan", show.tip.label = FALSE, rotate.tree = rotation,
     edge.color = edge_colours, edge.width = edge_widths)
title(main = paste0("A. ", format(n_tips, big.mark = ","), " species, ",
                    length(family_names), " families"), cex.main = 1.1)

# Bracket (arc) around the example family
coords <- get("last_plot.phylo", envir = .PlotPhyloEnv)
radius_tips <- max(sqrt(coords$xx[1:n_tips]^2 + coords$yy[1:n_tips]^2))
angles <- atan2(coords$yy[tips_example], coords$xx[tips_example])
radius_arc <- radius_tips * 1.05
arc_angles <- seq(min(angles), max(angles), length.out = 100)

par(xpd = NA)
lines(radius_arc * cos(arc_angles), radius_arc * sin(arc_angles), lwd = 3,
      col = family_colours[example_family])
for (a in c(min(angles), max(angles))) {
  segments(radius_tips * 1.01 * cos(a), radius_tips * 1.01 * sin(a),
           radius_arc * cos(a), radius_arc * sin(a), lwd = 3, col = family_colours[example_family])
}

# Starting point of the arrow, in coordinates of the whole figure
start_x <- grconvertX(radius_arc * 1.02, from = "user", to = "ndc")
start_y <- grconvertY(0, from = "user", to = "ndc")
par(xpd = FALSE)

# ----- Panel B: branch lengths -----
depth <- max(node.depth.edgelength(family_tree))
par(mar = c(3.5, 3, 2, 0.5))
plot(family_tree, show.tip.label = FALSE, edge.width = 1, x.lim = c(0, depth * 1.35))
tiplabels(pch = 15, col = tip_colours, cex = 0.6)     # small coloured squares at the tips
axisPhylo(backward = TRUE)
mtext("Time since divergence (tree units)", side = 1, line = 2.2, adj = 0.4)
title(main = paste0("B. Branch lengths: ", example_family, " (", Ntip(family_tree), " species)"),
      cex.main = 1.1)

# Arrow from the bracket (panel A) to the root of this tree
coords_b <- get("last_plot.phylo", envir = .PlotPhyloEnv)
root <- Ntip(family_tree) + 1
x0 <- grconvertX(start_x, from = "ndc", to = "user")
y0 <- grconvertY(start_y, from = "ndc", to = "user")
x1 <- coords_b$xx[root] - depth * 0.01
y1 <- coords_b$yy[root]

par(xpd = NA)
arrows(x0, y0, x1, y1, lwd = 3, length = 0.12, col = family_colours[example_family])

# Name of the family, in the middle of the arrow, tilted like the arrow, just above it
dx <- grconvertX(x1, from = "user", to = "inches") - grconvertX(x0, from = "user", to = "inches")
dy <- grconvertY(y1, from = "user", to = "inches") - grconvertY(y0, from = "user", to = "inches")
angle_arrow <- atan2(dy, dx) * 180 / pi
text((x0 + x1) / 2, (y0 + y1) / 2, example_family, srt = angle_arrow, adj = c(0.5, -0.6),
     col = family_colours[example_family], font = 2)
par(xpd = FALSE)

# Colour scale, to the right of the tree
n_b <- Ntip(family_tree)
bar_left <- depth * 1.14
bar_right <- depth * 1.19
bar_bottom <- n_b * 0.25
bar_top <- n_b * 0.65
steps <- seq(bar_bottom, bar_top, length.out = 101)
for (k in 1:100) {
  rect(bar_left, steps[k], bar_right, steps[k + 1], col = gradient[k], border = NA)
}
rect(bar_left, bar_bottom, bar_right, bar_top, border = "grey25")
text(bar_right, bar_top, "high", pos = 4, cex = 0.9)
text(bar_right, bar_bottom, "low", pos = 4, cex = 0.9)
par(xpd = NA)
text((bar_left + bar_right) / 2, bar_top + n_b * 0.12, example_variable_name, cex = 0.9, font = 2)
par(xpd = FALSE)

invisible(dev.off())
cat("Figure saved:", paste0(folder_figures, "/phylogeny_methods.png"), "\n")