# ---------------------------------------------------------
# parameters.R
# All thresholds and settings of the pipeline, with their justification.
# This is the ONLY place where they are defined.
# ---------------------------------------------------------

# =========================================================
# Groups analysed
# =========================================================
groups <- c("amphibians", "birds", "mammals", "squamates")

# =========================================================
# Climate (steps 0 and 1)
# =========================================================
# 8 variables selected by the supervisor (var_sel.R): low redundancy.
#   bio_1  mean annual temperature        bio_15 precipitation seasonality
#   bio_2  mean diurnal range             bio_16 precipitation of wettest quarter
#   bio_7  temperature annual range       bio_17 precipitation of driest quarter
#   elev   elevation                      bio_19 precipitation of coldest quarter
climate_variables <- c("bio_1", "bio_2", "bio_7", "bio_15", "bio_16", "bio_17", "bio_19", "elev")
n_variables <- length(climate_variables)

# WorldClim resolution in arc-minutes (10 = about 18 km at the equator)
worldclim_resolution <- 10

# Number of occurrences processed at once when extracting the climate (memory)
chunk_size <- 2000000

# =========================================================
# Species selection (step 2)
# =========================================================
# Minimum number of occurrences to compute a species mean.
# A mean has no mathematical minimum; this only avoids means based on one or two
# (possibly erroneous) records.
min_occurrences_mean <- 10

# Species placed far from their family in the phylogeny, detected once with the former
# pipeline and removed manually. (Acrocephalus_palustris was also flagged, but it was a
# false positive of the former detection rule: Acrocephalus is the type genus of
# Acrocephalidae.)
misplaced_species <- c("Pachycare_flavogriseum")

# =========================================================
# P matrices (step 3)
# =========================================================
# Minimum number of distinct climatic points per species.
# At least 9 points are needed for an ellipse defined in 8 dimensions.
min_distinct_points <- 10

# Optional filter removing species with a very small niche (total variance below a
# fraction of the family median). Switched off by default: no clear justification,
# kept only to test its effect.
use_variance_filter <- FALSE
variance_filter_fraction <- 0.1

# =========================================================
# Evolution matrices (step 4)
# =========================================================
# Minimum number of species in a family tree.
# R has 36 values; n species give n - 1 independent contrasts, and at least 8 are needed
# for R to be defined in 8 dimensions (n >= 9). 15 adds a safety margin.
min_species_R <- 15

# The model with covariances is kept if its AICc is lower by more than this value than
# the variances-only model (supervisor's rule; a difference of 6 is considered strong).
aicc_threshold <- 6

# Matrices used in step 5: TRUE = from step 4b (method "pic"), FALSE = from step 4
# (default method). Both give the same matrices (checked in step 4b).
use_pic_matrices <- TRUE

# =========================================================
# Comparisons (step 5)
# =========================================================
# Number of random skewers per comparison (evolqg::RandomSkewers)
n_skewers <- 1000

# Number of axes kept for Krzanowski's comparison (evolqg::KrzCor, argument ret.dim).
# 3 = evolqg default for 8 variables (n / 2 - 1). Random expectation = 3 / 8.
# CAN BE CHANGED to test the sensitivity of the results.
krz_axes <- 3

# Seed for the random numbers: results are reproducible when the pipeline is rerun
seed <- 1

# =========================================================
# Figures (step 6)
# =========================================================
# Figure areas of the PowerPoint template (16:9 slide, 13.33 x 7.5 in).
# Exporting at the exact size means PowerPoint does not resize the image,
# so text sizes in R are the sizes seen on screen.
figure_height        <- 4.25    # all areas have the same height (in)
figure_width_text    <- 7.4     # "Figure + text" layout (in)
figure_width_two     <- 5.9     # "Two figures" layout, each figure (in)
figure_width_full    <- 12.13   # "Figure only" layout (in)
figure_resolution    <- 300     # dpi
figure_text_size     <- 14      # pt, minimum for readability on a projector
