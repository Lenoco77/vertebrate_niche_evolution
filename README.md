# Vertebrate niche evolution

Do the climatic niches of vertebrate species have the same shape as the directions in
which their families have evolved?

This repository contains the full pipeline used to compare, across amphibians, birds,
mammals and squamates:

- **P matrices**: the covariance of 8 climatic variables within the niche of each species;
- **evolution matrices (R)**: the evolutionary rate matrix of each family, estimated with a
  multivariate Brownian motion model on the species means and the family phylogeny.

Matrices are compared at three levels:

| Level | Comparison |
|---|---|
| **I** | P vs P (two species of the same family) |
| **W** | P vs R (a species vs the evolution matrix of its family) |
| **B** | R vs R (two families, of the same group or of different groups) |

Similarity is measured with random skewers and Krzanowski's subspace comparison
(`evolqg`).

---

## Repository structure

```
vertebrate_niche_evolution/
├── R/
│   ├── paths.R          all paths of the project
│   ├── parameters.R     all thresholds and settings, with their justification
│   └── functions.R      shared helper functions
├── scripts/             one script per step, run in numerical order
├── data/                raw and intermediate data (not versioned)
├── wc/                  WorldClim layers (not versioned)
└── results/             tables and figures
```

## Pipeline

| Step | Script | Does |
|---|---|---|
| 0 | `00_standardise_occurrences.R` | Standardises the raw occurrence files (species, longitude, latitude) |
| 1 | `01_extract_climate.R` | Extracts the 8 climatic variables for each occurrence |
| 2 | `02_prepare_families.R` | Keeps usable species, computes species means, prunes family trees |
| 3 | `03_P_matrices.R` | Computes the P matrix of each species |
| 4 | `04_evolution_matrices.R` | Estimates the evolution matrix of each family (default `mvBM` method) |
| 4b | `04b_evolution_matrices_pic.R` | Same with `method = "pic"`, and comparison of both methods |
| 5 | `05_comparisons_I_W_B.R` | Compares matrices at the I, W and B levels |
| 6 | `06_figures.R` | Produces the figures |

All thresholds are defined in `R/parameters.R`.

## How to run

1. Open `vertebrate_niche_evolution.Rproj` in RStudio.
2. Place the data in the following folders:
   - occurrence files: `data/occurrences_raw/<group>/occ_<Family>.txt`;
   - phylogenies: `data/trees/`;
   - WorldClim layers (10 arc-minutes): `wc/` (downloaded automatically if missing).
3. Run `scripts/00_run_all.R`.

Steps that have already been run for a family are skipped, so new data can be added and
the pipeline rerun at any time.

## Data

- Occurrences: GBIF, provided by the supervisor. The raw files are never modified;
  corrections applied during standardisation are described in
  `data/occurrences_standardised/README.md`.
- Climate: WorldClim 2.1 (Fick & Hijmans 2017), 10 arc-minutes.
- Phylogenies: provided by the supervisor (MCC and posterior trees).

### Standardised occurrence files

Created by `scripts/00_standardise_occurrences.R` from the raw files in
`data/occurrences_raw/`, which are never modified.

Each file `<group>/occ_<Family>.csv` has three columns:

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
`standardisation_log.csv`.

## Requirements

R (≥ 4.4) and the packages `terra`, `geodata`, `data.table`, `ape`, `mvMORPH`, `evolqg`.

## Author

Aaron Coole, University of Lausanne.
