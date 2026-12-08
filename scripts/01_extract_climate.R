# ---------------------------------------------------------
# 01_extract_climate.R
# Step 1: extract the 8 climatic variables for each occurrence.
# Same computation as the supervisor's get_clim.R:
#  - WorldClim 2.1, 10 arc-minutes, 19 bioclimatic variables + elevation;
#  - 8 variables kept (see parameters.R);
#  - precipitation transformed: sqrt(bio_15), log1p(bio_16), log1p(bio_17), log1p(bio_19);
#  - every variable scaled on all land cells of the world (mean 0, sd 1).
# Occurrences without climate (e.g. at sea) are removed.
# Input:  data/occurrences_standardised/<group>/occ_<Family>.csv, WorldClim (wc/)
# Output: data/climate/<group>/<Family>_clim_occ.tsv
#         data/climate/extraction_log.csv
# ---------------------------------------------------------

library(terra)        # rasters: extract()
library(geodata)      # worldclim_global(): WorldClim layers
library(data.table)   # fread() and fwrite()

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

start_total <- Sys.time()

# =========================================================
# 1. World climate: 8 variables, transformed and scaled on the world
# =========================================================
bio  <- worldclim_global(var = "bio",  res = worldclim_resolution, path = folder_worldclim)
elev <- worldclim_global(var = "elev", res = worldclim_resolution, path = folder_worldclim)
all_layers <- c(bio, elev)
names(all_layers) <- c(paste0("bio_", 1:19), "elev")

climate <- all_layers[[climate_variables]]
climate[["bio_15"]] <- sqrt(climate[["bio_15"]])
climate[["bio_16"]] <- log1p(climate[["bio_16"]])
climate[["bio_17"]] <- log1p(climate[["bio_17"]])
climate[["bio_19"]] <- log1p(climate[["bio_19"]])
climate <- scale(climate)      # mean 0 and sd 1 over all land cells of the world

# =========================================================
# 2. Extraction, family by family
# =========================================================
log_table <- data.frame()

for (group in groups) {
  
  dir.create(paste0(folder_climate, "/", group), recursive = TRUE, showWarnings = FALSE)
  families <- list_families(group)
  cat("\n=====", group, ":", length(families), "families =====\n")
  
  for (family in families) {
    
    input_file <- path_occurrences_standardised(group, family)
    output_file <- path_climate(group, family)
    
    if (!file.exists(input_file)) {
      cat("   ", family, ": no standardised occurrence file, family skipped\n")
      next
    }
    if (is_up_to_date(output_file, input_file)) {
      next
    }
    
    start <- Sys.time()
    occ <- as.data.frame(fread(input_file))
    n <- nrow(occ)
    temporary_file <- paste0(output_file, ".tmp")
    if (file.exists(temporary_file)) {
      file.remove(temporary_file)
    }
    
    # ----- Extraction by chunks (memory) -----
    n_kept <- 0
    chunk_starts <- seq(1, n, by = chunk_size)
    
    for (s in chunk_starts) {
      e <- min(s + chunk_size - 1, n)
      chunk <- occ[s:e, ]
      
      values <- terra::extract(climate, chunk[, c("longitude", "latitude")])
      values <- values[, climate_variables]          # removes the ID column
      values$species <- chunk$species
      values <- na.omit(values)                      # occurrences without climate
      
      fwrite(values, temporary_file, sep = "\t", append = (s > 1))
      n_kept <- n_kept + nrow(values)
      rm(chunk, values)
      gc()
    }
    
    file.rename(temporary_file, output_file)
    
    duration <- round(as.numeric(difftime(Sys.time(), start, units = "mins")), 1)
    log_table <- rbind(log_table, data.frame(group = group, family = family,
                                             n_occurrences = n, n_with_climate = n_kept,
                                             n_without_climate = n - n_kept))
    cat("   ", family, ":", n_kept, "occurrences with climate,", n - n_kept, "without |",
        duration, "min\n")
    
    rm(occ)
    gc()
  }
}

# ----- Log of this run (added to the log of previous runs) -----
log_file <- paste0(folder_climate, "/extraction_log.csv")
if (nrow(log_table) > 0) {
  if (file.exists(log_file)) {
    previous <- read.csv(log_file)
    previous <- previous[!paste(previous$group, previous$family) %in% paste(log_table$group, log_table$family), ]
    log_table <- rbind(previous, log_table)
  }
  write.csv(log_table, log_file, row.names = FALSE)
}

cat("\nStep 1 finished in", round(as.numeric(difftime(Sys.time(), start_total, units = "mins")), 1), "minutes\n")

# Step 1 finished in 21 minutes