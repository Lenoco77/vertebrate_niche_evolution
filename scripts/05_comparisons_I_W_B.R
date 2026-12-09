# ---------------------------------------------------------
# 05_comparisons_I_W_B.R
# Step 5: comparison of matrices at three levels, with random skewers
# (evolqg::RandomSkewers, n_skewers new random vectors for each comparison)
# and Krzanowski (evolqg::KrzCor, krz_axes axes).
#   I : P vs P, all pairs of species within a family
#   W : P vs R, each species vs the evolutionary rate matrix of its family
#   B : R vs R, all pairs of families ("B" within a group, "B between groups")
# The R matrices come from step 4b (pic) if use_pic_matrices is TRUE,
# otherwise from step 4 (default method).
# The random seed is set at the start of each family, so results are
# reproducible even when some families are skipped.
# Input:  data/processed/<group>/<family>/P_matrices.rds and R_matrix(_pic).rds
# Output: data/processed/<group>/<family>/comparisons_I.csv and comparisons_W.csv
#         results/tables/comparisons_B.csv
#         results/tables/step_05_summary.csv
# ---------------------------------------------------------

library(evolqg)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

start_time <- Sys.time()

if (use_pic_matrices) {
  R_file_name <- "R_matrix_pic.rds"
} else {
  R_file_name <- "R_matrix.rds"
}

summary_table <- data.frame()
all_R <- list()       # R matrices of all families, for level B
R_group <- c()        # group of each family with an R matrix

for (group in groups) {
  cat("\n=====", group, "=====\n")
  
  for (family in list_families(group)) {
    
    folder <- folder_family(group, family)
    file_P <- paste0(folder, "/P_matrices.rds")
    file_R <- paste0(folder, "/", R_file_name)
    file_I <- paste0(folder, "/comparisons_I.csv")
    file_W <- paste0(folder, "/comparisons_W.csv")
    
    if (!file.exists(file_P)) {
      cat("   ", family, ": no P matrices, skipped\n")
      next
    }
    
    P_list <- readRDS(file_P)
    species <- names(P_list)
    
    has_R <- file.exists(file_R)
    inputs <- c(file_P, "R/parameters.R")
    if (has_R) {
      R <- readRDS(file_R)$R
      all_R[[family]] <- R
      R_group[family] <- group
      inputs <- c(inputs, file_R)
    }
    
    # Skip the family if its outputs are more recent than its inputs
    up_to_date <- is_up_to_date(file_I, inputs)
    if (has_R) {
      up_to_date <- up_to_date & is_up_to_date(file_W, inputs)
    }
    
    family_start <- Sys.time()
    
    if (up_to_date) {
      comparisons_I <- read.csv(file_I)
      if (has_R) {
        comparisons_W <- read.csv(file_W)
      }
      cat("   ", family, ": up to date\n")
    } else {
      
      set.seed(seed)
      
      # ----- Level I: all pairs of species -----
      if (length(species) >= 2) {
        pairs <- t(combn(species, 2))
        n_pairs <- nrow(pairs)
        rs  <- numeric(n_pairs)
        krz <- numeric(n_pairs)
        for (i in 1:n_pairs) {
          P1 <- P_list[[pairs[i, 1]]]
          P2 <- P_list[[pairs[i, 2]]]
          rs[i]  <- RandomSkewers(P1, P2, num.vectors = n_skewers)[1]   # [1] = mean correlation
          krz[i] <- KrzCor(P1, P2, ret.dim = krz_axes)
        }
        comparisons_I <- data.frame(species_1 = pairs[, 1], species_2 = pairs[, 2],
                                    random_skewers = rs, krzanowski = krz)
      } else {
        comparisons_I <- data.frame(species_1 = character(0), species_2 = character(0),
                                    random_skewers = numeric(0), krzanowski = numeric(0))
      }
      write.csv(comparisons_I, paste0(file_I, ".tmp"), row.names = FALSE)
      file.rename(paste0(file_I, ".tmp"), file_I)
      
      # ----- Level W: each species vs the R matrix of its family -----
      if (has_R) {
        rs  <- numeric(length(species))
        krz <- numeric(length(species))
        for (i in 1:length(species)) {
          P <- P_list[[species[i]]]
          rs[i]  <- RandomSkewers(P, R, num.vectors = n_skewers)[1]
          krz[i] <- KrzCor(P, R, ret.dim = krz_axes)
        }
        comparisons_W <- data.frame(species = species, random_skewers = rs, krzanowski = krz)
        write.csv(comparisons_W, paste0(file_W, ".tmp"), row.names = FALSE)
        file.rename(paste0(file_W, ".tmp"), file_W)
      }
      
      minutes <- round(as.numeric(difftime(Sys.time(), family_start, units = "mins")), 1)
      cat("   ", family, ":", length(species), "P,", nrow(comparisons_I), "pairs I,",
          ifelse(has_R, "W done", "no R (no W)"), "|", minutes, "min\n")
    }
    
    # ----- Summary of the family -----
    median_W_rs <- NA
    median_W_krz <- NA
    if (has_R) {
      median_W_rs  <- median(comparisons_W$random_skewers)
      median_W_krz <- median(comparisons_W$krzanowski)
    }
    summary_table <- rbind(summary_table,
                           data.frame(group = group, family = family,
                                      n_P = length(species),
                                      n_pairs_I = nrow(comparisons_I),
                                      has_R = has_R,
                                      median_I_random_skewers = median(comparisons_I$random_skewers),
                                      median_I_krzanowski = median(comparisons_I$krzanowski),
                                      median_W_random_skewers = median_W_rs,
                                      median_W_krzanowski = median_W_krz))
  }
}

# ----- Level B: all pairs of families -----
cat("\n===== Level B =====\n")
set.seed(seed)
families_R <- names(all_R)
pairs <- t(combn(families_R, 2))
n_pairs <- nrow(pairs)
rs  <- numeric(n_pairs)
krz <- numeric(n_pairs)
for (i in 1:n_pairs) {
  R1 <- all_R[[pairs[i, 1]]]
  R2 <- all_R[[pairs[i, 2]]]
  rs[i]  <- RandomSkewers(R1, R2, num.vectors = n_skewers)[1]
  krz[i] <- KrzCor(R1, R2, ret.dim = krz_axes)
}
group_1 <- R_group[pairs[, 1]]
group_2 <- R_group[pairs[, 2]]
level <- ifelse(group_1 == group_2, "B", "B between groups")
comparisons_B <- data.frame(family_1 = pairs[, 1], group_1 = group_1,
                            family_2 = pairs[, 2], group_2 = group_2,
                            level = level,
                            random_skewers = rs, krzanowski = krz)
write.csv(comparisons_B, paste0(folder_tables, "/comparisons_B.csv"), row.names = FALSE)
cat("   ", length(families_R), "families,", n_pairs, "pairs\n")

write.csv(summary_table, paste0(folder_tables, "/step_05_summary.csv"), row.names = FALSE)

# ----- Overview: medians of the family medians (I, W) and of all pairs (B) -----
cat("\nMedians (random skewers | Krzanowski):\n")
cat("I:", round(median(summary_table$median_I_random_skewers, na.rm = TRUE), 2), "|",
    round(median(summary_table$median_I_krzanowski, na.rm = TRUE), 2), "\n")
cat("W:", round(median(summary_table$median_W_random_skewers, na.rm = TRUE), 2), "|",
    round(median(summary_table$median_W_krzanowski, na.rm = TRUE), 2), "\n")
cat("B:", round(median(comparisons_B$random_skewers[comparisons_B$level == "B"]), 2), "|",
    round(median(comparisons_B$krzanowski[comparisons_B$level == "B"]), 2), "\n")
cat("B between groups:", round(median(comparisons_B$random_skewers[comparisons_B$level == "B between groups"]), 2), "|",
    round(median(comparisons_B$krzanowski[comparisons_B$level == "B between groups"]), 2), "\n")
cat("Step 5 finished in", round(as.numeric(difftime(Sys.time(), start_time, units = "mins")), 1), "minutes\n")