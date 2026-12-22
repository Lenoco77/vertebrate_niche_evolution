# ---------------------------------------------------------
# 00_run_all.R
# Runs the whole pipeline in order, with the check scripts.
# Each step skips the families that are already up to date, so the pipeline
# can be rerun at any time: only what changed is recomputed.
# Each script runs in its own empty environment, so that no object is passed
# from one step to the next.
# ---------------------------------------------------------

# ----- Settings of this run -----
run_default_method <- FALSE        # step 4 (supervisor's method): very slow (more than a day);
# step 4b gives the same matrices in less than a minute
run_checks <- TRUE                 # run the check scripts after each step
run_check_01 <- FALSE              # needs the former project (path in check_01_climate.R)
run_presentation_figures <- TRUE   # scripts in scripts/figures/ (conceptual figure, presentation figures)

start_all <- Sys.time()

# Runs one script in an empty environment and prints its duration
run_script <- function(script) {
  cat("\n#####", script, "#####\n")
  step_start <- Sys.time()
  source(script, local = new.env())
  minutes <- round(as.numeric(difftime(Sys.time(), step_start, units = "mins")), 1)
  cat(">>>", script, "done in", minutes, "min\n")
}

# ----- Step 0: standardise the occurrence files -----
run_script("scripts/00_standardise_occurrences.R")

# ----- Step 1: extract the climate -----
run_script("scripts/01_extract_climate.R")
if (run_checks & run_check_01) {
  run_script("scripts/checks/check_01_climate.R")
}

# ----- Step 2: prepare the families -----
run_script("scripts/02_prepare_families.R")
if (run_checks) {
  run_script("scripts/checks/check_02_families.R")
}

# ----- Step 3: P matrices -----
run_script("scripts/03_P_matrices.R")
if (run_checks) {
  run_script("scripts/checks/check_03_P_matrices.R")
}

# ----- Step 4: evolution matrices (default method, optional) and 4b (pic) -----
if (run_default_method) {
  run_script("scripts/04_evolution_matrices.R")
}
run_script("scripts/04b_evolution_matrices_pic.R")
if (run_checks & run_default_method) {
  run_script("scripts/checks/check_04_pic_vs_default.R")
}

# ----- Step 5: comparisons I, W, B -----
run_script("scripts/05_comparisons_I_W_B.R")
if (run_checks) {
  run_script("scripts/checks/check_05_comparisons.R")
}

# ----- Step 5b: comparison with the global climate (E) -----
# Needs the covariance matrix of the global climate (see README, "Data")
run_script("scripts/05b_comparisons_E.R")

# ----- Step 6: figures -----
# Format of the figures (paper or presentation): figure_format in R/parameters_figures.R
run_script("scripts/06_figures.R")
if (run_presentation_figures) {
  for (script in list.files("scripts/figures", pattern = "\\.R$", full.names = TRUE)) {
    run_script(script)
  }
}

cat("\nWhole pipeline finished in",
    round(as.numeric(difftime(Sys.time(), start_all, units = "mins")), 1), "minutes\n")