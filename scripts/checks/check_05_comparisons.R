# ---------------------------------------------------------
# check_05_comparisons.R
# Checks step 5:
#   1. each family has the expected number of comparisons, with no missing values
#   2. level B has one row per pair of families
#   3. random skewers and Krzanowski give 1 for a matrix compared with itself
#   4. Krzanowski with all 8 axes always gives 1 (why only krz_axes are used)
#   5. results are reproducible: the first pairs of one random family are recomputed
# Output: results/tables/check_05_comparisons.csv
# ---------------------------------------------------------

library(evolqg)

source("R/paths.R")
source("R/parameters.R")
source("R/functions.R")

if (use_pic_matrices) {
  R_file_name <- "R_matrix_pic.rds"
} else {
  R_file_name <- "R_matrix.rds"
}

# ----- 1. Number of comparisons and missing values, family by family -----
check_table <- data.frame()
families_with_P <- data.frame()

for (group in groups) {
  for (family in list_families(group)) {
    folder <- folder_family(group, family)
    P_list <- readRDS(paste0(folder, "/P_matrices.rds"))
    n_P <- length(P_list)
    comparisons_I <- read.csv(paste0(folder, "/comparisons_I.csv"))
    
    I_ok <- nrow(comparisons_I) == choose(n_P, 2) & !anyNA(comparisons_I)
    
    has_R <- file.exists(paste0(folder, "/", R_file_name))
    W_ok <- NA
    if (has_R) {
      comparisons_W <- read.csv(paste0(folder, "/comparisons_W.csv"))
      W_ok <- nrow(comparisons_W) == n_P & !anyNA(comparisons_W)
    }
    
    all_ok <- I_ok & !isFALSE(W_ok)
    check_table <- rbind(check_table, data.frame(group = group, family = family, n_P = n_P,
                                                 I_ok = I_ok, has_R = has_R, W_ok = W_ok,
                                                 all_ok = all_ok))
    if (n_P >= 3) {
      families_with_P <- rbind(families_with_P, data.frame(group = group, family = family))
    }
  }
}
write.csv(check_table, paste0(folder_tables, "/check_05_comparisons.csv"), row.names = FALSE)
cat("1. Families with correct comparisons:", sum(check_table$all_ok), "/", nrow(check_table), "\n")

# ----- 2. Level B -----
comparisons_B <- read.csv(paste0(folder_tables, "/comparisons_B.csv"))
n_families_R <- sum(check_table$has_R)
B_ok <- nrow(comparisons_B) == choose(n_families_R, 2) & !anyNA(comparisons_B)
cat("2. Level B:", nrow(comparisons_B), "pairs for", n_families_R, "families:",
    ifelse(B_ok, "OK", "PROBLEM"), "\n")

# ----- 3 and 4. Properties of the two methods, on one random family -----
set.seed(seed)
chosen <- families_with_P[sample(1:nrow(families_with_P), 1), ]
P_list <- readRDS(paste0(folder_family(chosen$group, chosen$family), "/P_matrices.rds"))
P1 <- P_list[[1]]
P2 <- P_list[[2]]

self_rs  <- RandomSkewers(P1, P1, num.vectors = n_skewers)[1]
self_krz <- KrzCor(P1, P1, ret.dim = krz_axes)
self_ok <- abs(self_rs - 1) < 1e-8 & abs(self_krz - 1) < 1e-8
cat("3. Matrix vs itself: random skewers =", round(self_rs, 6), "| Krzanowski =", round(self_krz, 6),
    ":", ifelse(self_ok, "OK", "PROBLEM"), "\n")

krz_all_axes <- KrzCor(P1, P2, ret.dim = n_variables)
all_axes_ok <- abs(krz_all_axes - 1) < 1e-8
cat("4. Krzanowski with all", n_variables, "axes between two different species =",
    round(krz_all_axes, 6), ":", ifelse(all_axes_ok, "OK", "PROBLEM"), "\n")

# ----- 5. Reproducibility: recompute the first 5 pairs of the chosen family -----
comparisons_I <- read.csv(paste0(folder_family(chosen$group, chosen$family), "/comparisons_I.csv"))
set.seed(seed)    # same seed as step 5 at the start of the family
n_test <- min(5, nrow(comparisons_I))
reproducible <- TRUE
for (i in 1:n_test) {
  rs  <- RandomSkewers(P_list[[comparisons_I$species_1[i]]], P_list[[comparisons_I$species_2[i]]],
                       num.vectors = n_skewers)[1]
  krz <- KrzCor(P_list[[comparisons_I$species_1[i]]], P_list[[comparisons_I$species_2[i]]],
                ret.dim = krz_axes)
  if (abs(rs - comparisons_I$random_skewers[i]) > 1e-8) { reproducible <- FALSE }
  if (abs(krz - comparisons_I$krzanowski[i]) > 1e-8) { reproducible <- FALSE }
}
cat("5. Reproducibility (", chosen$family, ", first", n_test, "pairs):",
    ifelse(reproducible, "OK", "PROBLEM"), "\n")

if (all(check_table$all_ok) & B_ok & self_ok & all_axes_ok & reproducible) {
  cat("\nCHECK PASSED\n")
} else {
  cat("\nCHECK FAILED\n")
  print(check_table[!check_table$all_ok, ])
}