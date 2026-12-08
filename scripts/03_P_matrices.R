# ---------------------------------------------------------
# 03_P_matrices.R
# Step 3: within-species climatic covariance matrices (P).
# For each species, P is the covariance of the 8 climate variables over its
# distinct climatic points. Only species with at least min_distinct_points
# distinct points get a P matrix. An optional filter removes species with a
# very low total variance (use_variance_filter, FALSE by default).
# Input:  data/processed/<group>/<family>/climatic_points.csv
# Output: data/processed/<group>/<family>/P_matrices.rds
#         data/processed/<group>/<family>/P_species.csv
#         results/tables/step_03_summary.csv
# ---------------------------------------------------------

library(data.table)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

start_time <- Sys.time()
summary_table <- data.frame()

for (group in groups) {
  cat("\n=====", group, "=====\n")
  
  for (family in list_families(group)) {
    
    folder <- folder_family(group, family)
    file_points <- paste0(folder, "/climatic_points.csv")
    file_P      <- paste0(folder, "/P_matrices.rds")
    file_info   <- paste0(folder, "/P_species.csv")
    
    if (!file.exists(file_points)) {
      cat("   ", family, ": no climatic points, skipped\n")
      next
    }
    
    # Skip the family if its output is more recent than its input and the parameters
    if (is_up_to_date(file_P, c(file_points, "R/parameters.R"))) {
      info <- read.csv(file_info)
      cat("   ", family, ": up to date,", sum(info$kept), "P matrices\n")
      summary_table <- rbind(summary_table,
                             data.frame(group = group, family = family,
                                        n_species = nrow(info),
                                        too_few_points = sum(info$reason == "too few distinct points"),
                                        low_variance = sum(info$reason == "low variance"),
                                        n_P = sum(info$kept)))
      next
    }
    
    points <- as.data.frame(fread(file_points))
    
    # One table of points per species
    points_by_species <- split(points[, climate_variables], points$species)
    
    P_list <- list()
    info <- data.frame()
    
    for (species in names(points_by_species)) {
      species_points <- points_by_species[[species]]
      n_points <- nrow(species_points)
      
      if (n_points < min_distinct_points) {
        info <- rbind(info, data.frame(species = species, n_distinct_points = n_points,
                                       total_variance = NA, kept = FALSE,
                                       reason = "too few distinct points"))
        next
      }
      
      P <- cov(species_points)
      P_list[[species]] <- P
      info <- rbind(info, data.frame(species = species, n_distinct_points = n_points,
                                     total_variance = sum(diag(P)), kept = TRUE,
                                     reason = "kept"))
    }
    
    # Optional filter: remove species with a very low total variance
    if (use_variance_filter & sum(info$kept) > 0) {
      threshold <- variance_filter_fraction * median(info$total_variance[info$kept])
      low <- info$kept & info$total_variance < threshold
      info$kept[low] <- FALSE
      info$reason[low] <- "low variance"
      P_list <- P_list[info$species[info$kept]]
    }
    
    # Write via temporary files, then rename (no half-written files if interrupted)
    saveRDS(P_list, paste0(file_P, ".tmp"))
    write.csv(info, paste0(file_info, ".tmp"), row.names = FALSE)
    file.rename(paste0(file_info, ".tmp"), file_info)
    file.rename(paste0(file_P, ".tmp"), file_P)
    
    cat("   ", family, ":", nrow(info), "species,", sum(info$kept), "P matrices\n")
    summary_table <- rbind(summary_table,
                           data.frame(group = group, family = family,
                                      n_species = nrow(info),
                                      too_few_points = sum(info$reason == "too few distinct points"),
                                      low_variance = sum(info$reason == "low variance"),
                                      n_P = sum(info$kept)))
    rm(points, points_by_species, P_list)
    gc()
  }
}

write.csv(summary_table, paste0(folder_tables, "/step_03_summary.csv"), row.names = FALSE)

cat("\nSpecies:", sum(summary_table$n_species), "\n")
cat("Removed (too few distinct points):", sum(summary_table$too_few_points), "\n")
cat("Removed (low variance):", sum(summary_table$low_variance), "\n")
cat("P matrices:", sum(summary_table$n_P), "\n")
cat("Step 3 finished in", round(as.numeric(difftime(Sys.time(), start_time, units = "mins")), 1), "minutes\n")