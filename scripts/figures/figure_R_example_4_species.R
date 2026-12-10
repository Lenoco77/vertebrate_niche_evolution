# ---------------------------------------------------------
# figure_R_example_4_species.R
# Small example (4 fictitious species, one variable) to explain how the
# evolution matrix R is computed with phylogenetic contrasts:
#  - at each split, difference between the two lineages / sqrt(time)
#  - deeper split: the two ancestors are estimated (mean of their descendants)
#    and their branches are slightly lengthened (they are estimates)
# The changes are computed with ape::pic, as in the pipeline.
# Size "Figure + text" of the PowerPoint template.
# Output: results/figures/R_example_4_species.png
# ---------------------------------------------------------

library(ape)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- The example: tree and temperature of each species -----
tree <- read.tree(text = "((A:1,B:1):5,(C:4,D:4):2);")
temperature <- c(A = 20, B = 18, C = 10, D = 14)

# Changes (phylogenetic contrasts), one per node, as in the pipeline
changes <- pic(temperature, tree)
print(round(changes, 2))

# ----- Figure -----
open_png("R_example_4_species.png", figure_width_text)
par(mar = c(3.5, 0.5, 2, 0.5))
plot(tree, show.tip.label = FALSE, edge.width = 3, x.lim = c(0, 9.5), y.lim = c(0.5, 4.5))
axisPhylo(backward = TRUE)
mtext("Time before present", side = 1, line = 2.2)
title(main = "Changes along the tree (one variable)", cex.main = 1.1)

coords <- get("last_plot.phylo", envir = .PlotPhyloEnv)

# Species: name and temperature
for (i in 1:4) {
  text(coords$xx[i] + 0.2, coords$yy[i],
       paste0(tree$tip.label[i], ": ", temperature[i], " \u00B0C"), adj = 0, font = 2)
}

# Nodes: 5 = root, 6 = ancestor of A and B, 7 = ancestor of C and D
text(coords$xx[6], coords$yy[6], "ancestor 19 \u00B0C\nchange = 2/\u221A2 = 1.41",
     adj = c(1.05, -0.2), col = "firebrick", cex = 0.85)
text(coords$xx[7] + 0.15, coords$yy[7], "ancestor 12 \u00B0C\nchange = \u22124/\u221A8 = \u22121.41",
     adj = c(0, 0.5), col = "firebrick", cex = 0.85)
text(coords$xx[5], coords$yy[5], "change =\n7/\u221A9.5 = 2.27",
     adj = c(-0.1, 0.5), col = "firebrick", cex = 0.85)
points(coords$xx[5:7], coords$yy[5:7], pch = 16, cex = 1.5, col = "firebrick")

invisible(dev.off())
cat("Figure saved:", paste0(folder_figures, "/R_example_4_species.png"), "\n")