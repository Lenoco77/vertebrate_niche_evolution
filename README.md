# Vertebrate niche evolution

Do the climatic niches of vertebrate species have the same shape as the directions in
which their families have evolved?

This repository contains the full pipeline of a master first step project at the University of
Lausanne. It compares, across amphibians, birds, mammals and squamates:

- **P matrices**: the covariance of 8 climatic variables within the niche of each species;
- **evolution matrices (R)**: the evolutionary rate matrix of each family, estimated with a
  multivariate Brownian motion model on the species means and the family phylogeny.

Matrices are compared at three levels:

| Level | Comparison |
|---|---|
| **I** | P vs P (two species of the same family) |
| **W** | P vs R (a species vs the evolution matrix of its family) |
| **B** | R vs R (two families, of the same class or of different classes) |

Similarity of shape and orientation is measured with random skewers and Krzanowski's
subspace comparison (`evolqg`), from 0 (different shapes) to 1 (same shape and
orientation). Both P and R matrices are also compared with **E**, the covariance matrix of
the 8 climatic variables across all land cells of the world, to estimate how much of
their similarity comes from the structure of the global climate.

Amphibians, birds, mammals and squamates are called "classes" for simplicity, although
squamates are an order.

---

## Main results

86 families, 8,210 species with species means, 6,636 species with a P matrix,
81 families with an evolution matrix.

Median similarity of all comparisons:

| | I | W | B | B between classes |
|---|---|---|---|---|
| Random skewers | 0.61 | 0.73 | 0.77 | 0.76 |
| Krzanowski (3 axes) | 0.66 | 0.71 | 0.72 | 0.70 |

Median similarity with the global climate matrix E (Krzanowski, 3 axes; expected for two
random subspaces: 3/8 = 0.375):

| | P vs E (median of family medians) | R vs E |
|---|---|---|
| All classes | 0.51 | 0.57 |

The same pattern, I < W < B, is found with both methods. Species niches resemble the
evolution matrix of their family more than they resemble each other, and families
evolved in similar directions, even across classes. All matrices are more similar to
each other than to E, so the structure of the global climate explains only part of this
similarity. Part of the difference between I and W may come from estimation noise in P
(41% of species have fewer than 50 distinct climatic points).

---

## Repository structure

```
vertebrate_niche_evolution/
├── R/
│   ├── paths.R                all paths of the project
│   ├── parameters.R           all thresholds and settings, with their justification
│   ├── parameters_figures.R   figure format ("paper" or "presentation") and sizes
│   └── functions.R            shared helper functions
├── scripts/
│   ├── 00_run_all.R           runs the whole pipeline
│   ├── 00_ ... 06_            one script per step, run in numerical order
│   ├── checks/                one check script per step
│   └── figures/               conceptual figure (figure_concept.R) and presentation figures
├── data/                      raw and intermediate data (not versioned)
├── wc/                        WorldClim layers (not versioned)
├── results/                   tables and figures created by the pipeline (not versioned)
├── README.md
├── LICENSE
└── vertebrate_niche_evolution.Rproj
```

The folders `data/`, `wc/` and `results/` are listed in `.gitignore`: they are created
or filled locally when the pipeline is run.

---

## Pipeline

| Step | Script | Does | Check |
|---|---|---|---|
| 0 | `00_standardise_occurrences.R` | Standardises the raw occurrence files (species, longitude, latitude) | — |
| 1 | `01_extract_climate.R` | Extracts the 8 climatic variables for each occurrence | `check_01_climate.R` |
| 2 | `02_prepare_families.R` | Keeps usable species, computes species means and distinct climatic points, prunes the trees | `check_02_families.R` |
| 3 | `03_P_matrices.R` | Computes the P matrix of each species | `check_03_P_matrices.R` |
| 4 | `04_evolution_matrices.R` | Evolution matrix of each family, default `mvBM` method (slow, reference) | — |
| 4b | `04b_evolution_matrices_pic.R` | Same models with `method = "pic"` (used for the comparisons) | `check_04_pic_vs_default.R` |
| 5 | `05_comparisons_I_W_B.R` | Compares matrices at the I, W and B levels | `check_05_comparisons.R` |
| 5b | `05b_comparisons_E.R` | Compares P and R matrices with the global climate matrix E, and draws the E figure | — |
| 6 | `06_figures.R` | I / W / B figures, by class and for all classes | — |
| — | `figures/figure_concept.R` | Conceptual figure: example P and R ellipses (family and species chosen automatically) and scheme of the comparisons | — |

Each step skips the families that are already up to date (outputs more recent than
their inputs and than `R/parameters.R`), so new data can be added and the pipeline
rerun at any time: only what changed is recomputed.

## Main settings

All thresholds are defined and justified in `R/parameters.R`.

| Setting | Value | Used for |
|---|---|---|
| Climatic variables | bio_1, bio_2, bio_7, bio_15, bio_16, bio_17, bio_19, elevation | all steps |
| `min_occurrences_mean` | 10 | species means (step 2) |
| `min_distinct_points` | 10 | P matrices (step 3) |
| `use_variance_filter` | FALSE | optional filter of species with a very small niche (step 3) |
| `min_species_R` | 15 | evolution matrices (step 4) |
| `aicc_threshold` | 6 | choice of the model with covariances (step 4) |
| `n_skewers` | 1000 | random skewers (step 5) |
| `krz_axes` | 3 | Krzanowski (step 5) |
| `seed` | 1 | reproducibility (step 5) |

## Requirements

R (≥ 4.4) and the packages:

- pipeline: `terra`, `geodata`, `data.table`, `ape`, `mvMORPH`, `evolqg`;
- figures: `ellipse`, `phytools`.

```r
install.packages(c("terra", "geodata", "data.table", "ape", "mvMORPH", "evolqg",
                   "ellipse", "phytools"))
```

## How to run

1. Open `vertebrate_niche_evolution.Rproj` in RStudio.
2. Place the data in the following folders:
   - occurrence files: `data/occurrences_raw/<group>/occ_<Family>.txt`;
   - phylogenies: `data/trees/MCC/<group>.tre` and `data/trees/posterior/<group>.trees`;
   - WorldClim layers (10 arc-minutes): `wc/` (downloaded automatically if missing);
   - global climate matrix E: `wc/climate/covariance_matrix.rds` (provided by the
     supervisor; needed for step 5b).
3. Run `source("scripts/00_run_all.R")`.

Options at the top of `scripts/00_run_all.R`:

| Option | Default | Effect |
|---|---|---|
| `run_default_method` | FALSE | runs step 4 (more than a day); step 4b gives the same matrices |
| `run_checks` | TRUE | runs the check script after each step |
| `run_check_01` | FALSE | compares the climate with the former project (path set in `check_01_climate.R`) |
| `run_presentation_figures` | TRUE | runs the scripts in `scripts/figures/` |

The format of all figures is set by `figure_format` in `R/parameters_figures.R`:
`"paper"` (sizes for a Word report, 600 dpi) or `"presentation"` (sizes for the PowerPoint
template, with titles). Figures are saved in `results/figures/<format>/`.

---

## Data

The data are not included in this repository.

- Occurrences: GBIF, downloaded by the supervisor in February 2026 and filtered by IUCN
  species ranges and verified sources. Download DOIs: 10.15468/dl.bnrwdp,
  10.15468/dl.kkxuvt, 10.15468/dl.gekkse, 10.15468/dl.fj7tsx, 10.15468/dl.9ucssu,
  10.15468/dl.7h95wg. The raw files are never modified; corrections applied during
  standardisation are described below.
- Climate: WorldClim 2.1 (Fick & Hijmans 2017), 1970–2000, 10 arc-minutes (~18 km).
- Phylogenies: MCC and posterior trees, provided by the supervisor: amphibians (Jetz &
  Pyron 2018), birds (Jetz et al. 2012), mammals (Upham et al. 2019), squamates (Tonini et
  al. 2016).
- Global climate matrix E: covariance matrix of the 8 transformed and scaled variables
  across all land cells of the world, provided by the supervisor.

### Climate variables

Precipitation variables are skewed: bio_15 (precipitation seasonality) is
square-root transformed, and bio_16, bio_17 and bio_19 (precipitation of the wettest,
driest and coldest quarters) are transformed with log(1 + x), because some deserts
have no rain in their driest quarter. All 8 variables are then scaled on all land cells
of the world (mean 0, standard deviation 1), so that all species, families and classes
are measured in the same climate space.

### Standardised occurrence files

Created by `scripts/00_standardise_occurrences.R` from the raw files in
`data/occurrences_raw/`, which are never modified.

Each file `data/occurrences_standardised/<group>/occ_<Family>.csv` has three columns:

- `species`: species name, with `_` instead of spaces;
- `longitude`, `latitude`: decimal degrees (WGS84).

### Corrections applied

Two formats exist in the raw files:

1. **Old format**: the columns `longitude` and `latitude` are swapped. The column named
   `latitude` contains the longitude, and the column named `longitude` contains the
   latitude. They are swapped back.
2. **New format**: the header is shifted. The column `lon` contains the longitude, and the
   column `V3` contains the latitude.

In both formats, rows with non-numeric coordinates, coordinates out of range
(|longitude| > 180 or |latitude| > 90), or no species name are removed.

The format detected and the number of rows removed for each family are listed in
`data/occurrences_standardised/standardisation_log.csv`, created when step 0 is run.

---

## Methodological notes

### Note on the former climate extraction

The former extraction script (`get_clim.R`) read the raw occurrence files with
`read.table(header = TRUE, sep = "\t")`. With its default settings, `read.table()`
treats an apostrophe as the start of a quoted field, so every apostrophe in a raw
file (e.g. in a locality name) merged all the lines up to the next apostrophe into
a single line. This silently removed occurrences in 14 of 86 families (amphibians:
Bufonidae, Ranidae, Salamandridae; mammals: Canidae, Cervidae, Cricetidae, Leporidae,
Muridae, Mustelidae, Sciuridae, Soricidae, Vespertilionidae; squamates: Lacertidae,
Viperidae). For Bufonidae, 271 lines containing an apostrophe caused the loss of
472,686 occurrences (31%).

This pipeline reads the raw files with `data.table::fread()`, which does not have
this problem. The 72 other families are identical to the former extraction
(checked with `scripts/checks/check_01_climate.R`).

### Note on flat P matrices

48 of the 6,636 P matrices have one eigenvalue equal to zero (a "flat"
ellipse). For 42 species, two precipitation variables are identical at all
their points: bio_17 = bio_19 (the coldest quarter is also the driest one,
e.g. monsoon climates with dry winters; 37 species) or bio_16 = bio_19 (the
coldest quarter is also the wettest one, e.g. Mediterranean climates; 5
species). For 6 species, bio_17 is constant (no rain in the driest quarter).
These matrices are valid and describe a real property of the climate where
these species live, so they are kept. Random skewers and Krzanowski do not
need to invert P.

### Note on the evolution matrices: default method vs "pic"

The evolution matrices are estimated with `mvMORPH::mvBM` (model BM1), with and
without covariances, the covariance model being kept when its AICc is lower by
more than 6 (supervisor's method, step 4). Step 4b fits the same models with
`method = "pic"` (phylogenetic independent contrasts), which maximises the same
likelihood much faster. The two methods give identical matrices: for the 71
families computed with both, the largest AICc difference is 1e-9 and the largest
relative difference in R is 3e-8 (`scripts/checks/check_04_pic_vs_default.R`).
Computing time for these 71 families: about 19 hours with the default method,
less than 1 minute with "pic". The comparisons (step 5) use the "pic" matrices.
The 10 other families (squamates) are, so far, only computed with "pic", because the
default method takes several days for them.

### Note on the units of the trees

The branch lengths of the trees are in units of 100 million years. Changing the time unit
multiplies each evolution matrix R by a constant: its size changes, but not its shape
or orientation. Since only shapes and orientations are compared, the results do not
depend on the units of the trees.

---

## Use of AI

Claude Opus 5.5 (Anthropic) was used to write and debug most of the R code, to explain
methods, and to write and improve the documentation. All analyses were run, checked
and interpreted by the author.

## Author

Aaron Coole, University of Lausanne.

Project director: Nicolas Salamin. Supervisor: Théo Gaboriau, with the help of
Thibault Latrille, Anna Marcionetti, Lucy Fitzgerald and Floriane Coulmance.

## License

MIT License, see `LICENSE`.

## References

- Cheverud, J. M. & Marroig, G. (2007). Comparing covariance matrices: random skewers
  method compared to the common principal components model. *Genetics and Molecular
  Biology*, 30(2), 461–469.
- Clavel, J., Escarguel, G. & Merceron, G. (2015). mvMORPH: an R package for fitting
  multivariate evolutionary models to morphometric data. *Methods in Ecology and
  Evolution*, 6(11), 1311–1319.
- Felsenstein, J. (1985). Phylogenies and the comparative method. *The American
  Naturalist*, 125(1), 1–15.
- Fick, S. E. & Hijmans, R. J. (2017). WorldClim 2: new 1-km spatial resolution climate
  surfaces for global land areas. *International Journal of Climatology*, 37(12),
  4302–4315.
- Jetz, W. & Pyron, R. A. (2018). The interplay of past diversification and evolutionary
  isolation with present imperilment across the amphibian tree of life. *Nature Ecology &
  Evolution*, 2(5), 850–858.
- Jetz, W., Thomas, G. H., Joy, J. B., Hartmann, K. & Mooers, A. O. (2012). The global
  diversity of birds in space and time. *Nature*, 491(7424), 444–448.
- Krzanowski, W. J. (1979). Between-groups comparison of principal components.
  *Journal of the American Statistical Association*, 74(367), 703–707.
- Melo, D., Garcia, G., Hubbe, A., Assis, A. P. & Marroig, G. (2016). EvolQG – An R
  package for evolutionary quantitative genetics. *F1000Research*, 4, 925.
- Rossoni, D. M., Patterson, B. D., Marroig, G., Cheverud, J. M. & Houle, D. (2024). The
  role of (co)variation in shaping the response to selection in New World leaf-nosed
  bats. *The American Naturalist*, 203(4), E107–E127.
- Tonini, J. F. R., Beard, K. H., Ferreira, R. B., Jetz, W. & Pyron, R. A. (2016).
  Fully-sampled phylogenies of squamates reveal evolutionary patterns in threat status.
  *Biological Conservation*, 204, 23–31.
- Upham, N. S., Esselstyn, J. A. & Jetz, W. (2019). Inferring the mammal tree:
  species-level sets of phylogenies for questions in ecology, evolution, and
  conservation. *PLoS Biology*, 17(12), e3000494.
