# ---------------------------------------------------------
# figure_filtering_funnel.R
# Number of species kept at each filtering step (funnel), in two parts
# (size "Figure + text" of the PowerPoint template):
#  1. Data available: species with occurrences and climate, present in the phylogeny
#  2. Requirements of the analyses: >= min_occurrences_mean occurrences (species means),
#     >= min_distinct_points distinct points (P), families with an R matrix
# Input:  results/tables/step_02_summary.csv, step_03_summary.csv,
#         step_04b_summary.csv (or step_04_summary.csv)
# Output: results/tables/filtering_funnel.csv
#         results/figures/filtering_funnel.png
# ---------------------------------------------------------

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

# ----- Names of the columns of step_02_summary.csv -----
column_climate <- "n_species_with_climate"     # species with occurrences and climate
column_tree    <- "n_in_phylogeny"             # species present in the phylogeny
column_kept    <- "n_kept"                     # species with enough occurrences

summary_02 <- read.csv(paste0(folder_tables, "/step_02_summary.csv"))
missing <- setdiff(c("group", "family", column_climate, column_tree, column_kept), names(summary_02))
if (length(missing) > 0) {
  stop("Columns not found in step_02_summary.csv: ", paste(missing, collapse = ", "),
       "\nAvailable columns: ", paste(names(summary_02), collapse = ", "))
}

summary_03 <- read.csv(paste0(folder_tables, "/step_03_summary.csv"))
if (use_pic_matrices) {
  summary_04 <- read.csv(paste0(folder_tables, "/step_04b_summary.csv"))
} else {
  summary_04 <- read.csv(paste0(folder_tables, "/step_04_summary.csv"))
}

# ----- 1. One row per family with all the numbers -----
families <- merge(summary_02[, c("group", "family", column_climate, column_tree, column_kept)],
                  summary_03[, c("family", "n_P")], by = "family")
families$has_R <- families$family %in% summary_04$family

# ----- 2. Numbers of the funnel, per group and for all groups -----
funnel <- data.frame()
for (g in c(groups, "all groups")) {
  if (g == "all groups") {
    d <- families
  } else {
    d <- families[families$group == g, ]
  }
  funnel <- rbind(funnel, data.frame(
    group = g,
    species_with_climate = sum(d[[column_climate]]),
    in_phylogeny = sum(d[[column_tree]]),
    enough_occurrences = sum(d[[column_kept]]),
    with_P = sum(d$n_P),
    with_P_in_families_with_R = sum(d$n_P[d$has_R]),
    families = nrow(d),
    families_with_R = sum(d$has_R)))
}
write.csv(funnel, paste0(folder_tables, "/filtering_funnel.csv"), row.names = FALSE)
print(funnel)

# ----- 3. Funnel figure (all groups) -----
all_groups <- funnel[funnel$group == "all groups", ]
values <- c(all_groups$species_with_climate, all_groups$in_phylogeny,
            all_groups$enough_occurrences, all_groups$with_P,
            all_groups$with_P_in_families_with_R)
step_names <- c("Occurrences + climate",
                "In the phylogeny",
                paste0("\u2265 ", min_occurrences_mean, " occurrences (means)"),
                paste0("\u2265 ", min_distinct_points, " distinct points (P)"),
                paste0("In the ", all_groups$families_with_R, " families with R"))
y_positions <- c(6, 5, 3.3, 2.3, 1.3)      # a gap between the two parts
bar_colours <- colorRampPalette(c("#9fd3d1", "#006d6a"))(5)   # light to dark

bar_centre <- 0.66                              # horizontal centre of the bars
half_max <- 0.24                                # half width of the largest bar
half_widths <- half_max * values / max(values)

open_png("filtering_funnel.png", figure_width_text)
par(mar = c(0.5, 0.5, 0.5, 0.5))
plot(NA, xlim = c(0, 1), ylim = c(0.8, 7.1), axes = FALSE, xlab = "", ylab = "")

# Titles of the two parts and line between them
text(0.01, 6.75, "1. Data available", adj = 0, font = 2)
text(0.01, 4.05, "2. Requirements of the analyses", adj = 0, font = 2)
segments(0.01, 4.5, 0.99, 4.5, col = "grey70", lty = 2)

for (i in 1:5) {
  y <- y_positions[i]
  
  # Bar and number of species
  rect(bar_centre - half_widths[i], y - 0.38, bar_centre + half_widths[i], y + 0.38,
       col = bar_colours[i], border = NA)
  text(bar_centre, y, format(values[i], big.mark = ","), col = "white", font = 2)
  
  # Name of the step, on the left
  text(0.03, y, step_names[i], adj = 0)
  
  # Species removed at this step, on the right of the bar
  if (i > 1) {
    removed <- values[i - 1] - values[i]
    text(bar_centre + half_widths[i] + 0.01, y,
         paste0("\u2212", format(removed, big.mark = ",")), adj = 0, col = "grey45")
  }
}
invisible(dev.off())

cat("Figure saved in", folder_figures, "\n")