# ---------------------------------------------------------
# 00_standardise_occurrences.R
# Step 0: standardise the raw occurrence files.
# Two raw formats exist:
#  - old format: columns "longitude" and "latitude" are swapped
#    (the column named "latitude" contains the longitude, and vice versa);
#  - new format: shifted header ("lon" = longitude, "V3" = latitude).
# Output: one file per family with three columns: species, longitude, latitude
# (decimal degrees, WGS84). Raw files are never modified.
# Input:  data/occurrences_raw/<group>/occ_<Family>.txt
# Output: data/occurrences_standardised/<group>/occ_<Family>.csv
#         data/occurrences_standardised/standardisation_log.csv
# ---------------------------------------------------------

library(data.table)   # fread() and fwrite(): fast reading and writing

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

start_total <- Sys.time()
log_table <- data.frame()

for (group in groups) {
  
  dir.create(paste0(folder_occurrences_standardised, "/", group), recursive = TRUE, showWarnings = FALSE)
  families <- list_families(group)
  cat("\n=====", group, ":", length(families), "families =====\n")
  
  for (family in families) {
    
    input_file <- path_occurrences_raw(group, family)
    output_file <- path_occurrences_standardised(group, family)
    
    # Skip the family if it is already standardised with the current raw file
    if (is_up_to_date(output_file, input_file)) {
      next
    }
    
    # ----- Detect the format from the header -----
    header <- names(fread(input_file, nrows = 0))
    
    if (all(c("species", "longitude", "latitude") %in% header)) {
      format <- "old (swapped columns)"
      occ <- as.data.frame(fread(input_file, select = c("species", "longitude", "latitude")))
      longitude <- occ$latitude      # the column named "latitude" contains the longitude
      latitude <- occ$longitude      # the column named "longitude" contains the latitude
    } else if (all(c("species", "lon", "V3") %in% header)) {
      format <- "new (shifted header)"
      occ <- as.data.frame(fread(input_file, select = c("species", "lon", "V3")))
      longitude <- occ$lon
      latitude <- occ$V3
    } else {
      cat("   ", family, ": unknown format, family skipped\n")
      log_table <- rbind(log_table, data.frame(group = group, family = family, format = "unknown",
                                               n_raw = NA, n_removed = NA, n_kept = NA))
      next
    }
    
    # ----- Clean the coordinates -----
    standardised <- data.frame(species = gsub(" ", "_", occ$species),
                               longitude = suppressWarnings(as.numeric(longitude)),
                               latitude = suppressWarnings(as.numeric(latitude)))
    
    n_raw <- nrow(standardised)
    valid <- !is.na(standardised$longitude) & !is.na(standardised$latitude) &
      abs(standardised$longitude) <= 180 & abs(standardised$latitude) <= 90 &
      !is.na(standardised$species) & standardised$species != ""
    standardised <- standardised[valid, ]
    
    # ----- Write the file (temporary name first, renamed when complete) -----
    temporary_file <- paste0(output_file, ".tmp")
    fwrite(standardised, temporary_file)
    file.rename(temporary_file, output_file)
    
    log_table <- rbind(log_table, data.frame(group = group, family = family, format = format,
                                             n_raw = n_raw, n_removed = n_raw - nrow(standardised),
                                             n_kept = nrow(standardised)))
    cat("   ", family, ":", format, "|", nrow(standardised), "occurrences kept,",
        n_raw - nrow(standardised), "removed\n")
    
    rm(occ, standardised, longitude, latitude)
    gc()
  }
}

# ----- Log of this run (added to the log of previous runs) -----
log_file <- paste0(folder_occurrences_standardised, "/standardisation_log.csv")
if (nrow(log_table) > 0) {
  if (file.exists(log_file)) {
    previous <- read.csv(log_file)
    previous <- previous[!paste(previous$group, previous$family) %in% paste(log_table$group, log_table$family), ]
    log_table <- rbind(previous, log_table)
  }
  write.csv(log_table, log_file, row.names = FALSE)
}

cat("\nStep 0 finished in", round(as.numeric(difftime(Sys.time(), start_total, units = "mins")), 1), "minutes\n")

# Step 0 finished in 6 minutes