# ---------------------------------------------------------
# 02_prepare_families.R
# Step 2: prepare each family.
# For each species: number of occurrences, mean of the 8 variables over all its
# occurrences (as in the supervisor's script), and distinct climatic points
# (each climate combination counted once, used for P in step 3).
# Species kept: present in the phylogeny, not misplaced, and with at least
# min_occurrences_mean occurrences. The group tree is pruned to these species,
# made binary, and node labels are removed.
# The climate files are read by chunks (memory).
# Input:  data/climate/<group>/<Family>_clim_occ.tsv, data/trees/MCC/<group>.tre
# Output: data/processed/<group>/<Family>/species_means.csv
#         data/processed/<group>/<Family>/climatic_points.csv
#         data/processed/<group>/<Family>/tree.tre
#         results/tables/step_02_summary.csv
# ---------------------------------------------------------

library(ape)          # read.tree(), keep.tip(), multi2di()
library(data.table)   # fread() and fwrite()

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

start_total <- Sys.time()
summary_table <- data.frame()

for (group in groups) {
  
  tree_file <- path_tree_mcc(group)
  group_tree <- read.tree(tree_file)
  families <- list_families(group)
  cat("\n=====", group, ":", length(families), "families |", Ntip(group_tree), "species in the tree =====\n")
  
  for (family in families) {
    
    climate_file <- path_climate(group, family)
    if (!file.exists(climate_file)) {
      next
    }
    
    output_folder <- folder_family(group, family)
    dir.create(output_folder, recursive = TRUE, showWarnings = FALSE)
    means_file <- paste0(output_folder, "/species_means.csv")
    points_file <- paste0(output_folder, "/climatic_points.csv")
    tree_output <- paste0(output_folder, "/tree.tre")
    
    # Skip if already done with the current climate file, tree and parameters
    if (is_up_to_date(tree_output, c(climate_file, tree_file, "R/parameters.R"))) {
      next
    }
    start <- Sys.time()
    
    # =========================================================
    # 1. Read the climate by chunks: counts, sums and distinct points per species
    # =========================================================
    column_names <- c(climate_variables, "species")
    sums_list <- list()
    counts_list <- list()
    points_list <- list()
    first_line <- 1          # line 0 is the header
    k <- 0
    
    repeat {
      chunk <- as.data.frame(fread(climate_file, skip = first_line, nrows = chunk_size,
                                   header = FALSE, col.names = column_names))
      if (nrow(chunk) == 0) {
        break
      }
      k <- k + 1
      
      values <- as.matrix(chunk[, climate_variables])
      sums_list[[k]] <- rowsum(values, chunk$species)                  # sum of each variable per species
      counts_list[[k]] <- table(chunk$species)                         # occurrences per species
      points_list[[k]] <- unique(chunk)                                # distinct climatic points
      
      first_line <- first_line + nrow(chunk)
      if (nrow(chunk) < chunk_size) {
        break
      }
      rm(chunk, values)
      gc()
    }
    
    # Combine the chunks
    all_sums <- do.call(rbind, sums_list)
    sums <- rowsum(all_sums, rownames(all_sums))
    all_counts <- unlist(counts_list)
    counts <- tapply(all_counts, names(all_counts), sum)
    points <- unique(do.call(rbind, points_list))
    rm(sums_list, counts_list, points_list)
    
    # =========================================================
    # 2. Species kept
    # =========================================================
    species_climate <- rownames(sums)
    in_tree <- species_climate[species_climate %in% group_tree$tip.label]
    not_misplaced <- in_tree[!in_tree %in% misplaced_species]
    kept <- not_misplaced[counts[not_misplaced] >= min_occurrences_mean]
    
    # =========================================================
    # 3. Species means and distinct points of the kept species
    # =========================================================
    means <- sums[kept, , drop = FALSE] / as.numeric(counts[kept])
    n_distinct <- table(points$species)
    
    species_means <- data.frame(species = kept,
                                n_occurrences = as.numeric(counts[kept]),
                                n_distinct_points = as.numeric(n_distinct[kept]),
                                means[, climate_variables, drop = FALSE],
                                row.names = NULL)
    climatic_points <- points[points$species %in% kept, ]
    
    fwrite(species_means, means_file)
    fwrite(climatic_points, points_file)
    
    # =========================================================
    # 4. Family tree: pruned, binary, without node labels
    # =========================================================
    if (length(kept) >= 2) {
      family_tree <- keep.tip(group_tree, kept)
      if (!is.binary(family_tree)) {
        family_tree <- multi2di(family_tree, random = FALSE)
      }
      family_tree$node.label <- NULL
      write.tree(family_tree, tree_output)
    } else if (file.exists(tree_output)) {
      file.remove(tree_output)
    }
    
    # ----- Summary of the family -----
    summary_table <- rbind(summary_table,
                           data.frame(group = group, family = family,
                                      n_species_with_climate = length(species_climate),
                                      n_in_phylogeny = length(in_tree),
                                      n_misplaced_removed = length(in_tree) - length(not_misplaced),
                                      n_kept = length(kept)))
    duration <- round(as.numeric(difftime(Sys.time(), start, units = "mins")), 1)
    cat("   ", family, ":", length(species_climate), "species with climate,", length(in_tree),
        "in the phylogeny,", length(kept), "kept |", duration, "min\n")
    
    rm(sums, counts, points, means, species_means, climatic_points)
    gc()
  }
}

# ----- Summary of this run (added to previous runs) -----
summary_file <- paste0(folder_tables, "/step_02_summary.csv")
if (nrow(summary_table) > 0) {
  if (file.exists(summary_file)) {
    previous <- read.csv(summary_file)
    previous <- previous[!paste(previous$group, previous$family) %in% paste(summary_table$group, summary_table$family), ]
    summary_table <- rbind(previous, summary_table)
  }
  write.csv(summary_table, summary_file, row.names = FALSE)
}

cat("\nStep 2 finished in", round(as.numeric(difftime(Sys.time(), start_total, units = "mins")), 1), "minutes\n")