# ---------------------------------------------------------
# figure_hypotheses_random_skewers.R
# Random skewers similarity for all groups, with the boxes labelled with the
# hypotheses they test (presentation figure, size "Figure only"):
#  H1  = level I : pairs of species within a family
#  H2  = level W : each species vs the evolution matrix of its family
#  H3a = level B : pairs of families of the same class
#  H3b = level B between groups : pairs of families of different classes
# Same data and colours as 06_figures.R (all comparisons in each box).
# Input:  comparisons_I.csv and comparisons_W.csv of each family,
#         results/tables/comparisons_B.csv
# Output: results/figures/hypotheses_random_skewers.png
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- 1. All comparisons in one table (as in 06_figures.R) -----
comparisons <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    folder <- folder_family(group, family)
    
    comparisons_I <- read.csv(paste0(folder, "/comparisons_I.csv"))
    if (nrow(comparisons_I) > 0) {
      comparisons <- rbind(comparisons,
                           data.frame(level = "I", random_skewers = comparisons_I$random_skewers))
    }
    
    file_W <- paste0(folder, "/comparisons_W.csv")
    if (file.exists(file_W)) {
      comparisons_W <- read.csv(file_W)
      comparisons <- rbind(comparisons,
                           data.frame(level = "W", random_skewers = comparisons_W$random_skewers))
    }
  }
}

comparisons_B <- read.csv(paste0(folder_tables, "/comparisons_B.csv"))
comparisons <- rbind(comparisons,
                     data.frame(level = comparisons_B$level,
                                random_skewers = comparisons_B$random_skewers))

# ----- 2. One box per hypothesis -----
values <- list(
  "H1"  = comparisons$random_skewers[comparisons$level == "I"],
  "H2"  = comparisons$random_skewers[comparisons$level == "W"],
  "H3a" = comparisons$random_skewers[comparisons$level == "B"],
  "H3b" = comparisons$random_skewers[comparisons$level == "B between groups"]
)
colours <- c("darkmagenta", "darkorange3", "darkcyan", "grey50")

# ----- 3. Figure -----
open_png("hypotheses_random_skewers.png", figure_width_full)
par(mar = c(4, 4.5, 2, 0.5))
boxplot(values, ylim = c(0, 1), outline = FALSE, las = 1, xaxt = "n", col = colours,
        boxwex = 0.5, xlab = "", ylab = "similarity between matrices", main = "All groups")

# Labels of the boxes: "H3b" with "between classes" on a second line
axis(1, at = 1:4, labels = FALSE)
mtext(c("H1", "H2", "H3a", "H3b"), side = 1, at = 1:4, line = 1)
mtext("between classes", side = 1, at = 4, line = 2)
invisible(dev.off())

cat("Comparisons per box:\n")
print(sapply(values, length))
cat("Figure saved:", paste0(folder_figures, "/hypotheses_random_skewers.png"), "\n")