# Replication of Almgren, Gallegos, Kramer & Lima (2022): "Monetary Policy and Liquidity Constraints: Evidence from the Euro Area"

Problem Set 3, Empirical Methods (University of Zurich, HS 2026).
Group members: Elias Gabriel Gysi (21-703-319), Elizaveta Chistiakova (26-749-010), Saviano D’Incau (21-719-075), Sofia Bazinska (22-732-119)

This repository contains our own code for **part c) (main result)**: Table 1, column 1 of the paper
(correlation between the country-specific peak output response and the share of hand-to-mouth
(HtM) households), the cross-country regression behind the fitted line in Figure 5a, Figure 2
(country impulse responses) and Figure 5a.

## Original replication package (not included here)

The impulse responses are estimated with the authors' code, which we do not redistribute.

Authors' replication package: https://doi.org/10.3886/E140201V1 (openICPSR)

Paper: Almgren, M., Gallegos, J.-E., Kramer, J., and Lima, R. (2022), *American Economic Journal: Macroeconomics*, 14(4). DOI: 10.1257/mac.20200096

## Data and a note on availability

Part of the data behind the paper is **not freely available**. According to the authors' README,
the OIS swap rates come from Datascope (proprietary, Thomson Reuters) and the household
micro data come from the Household Finance and Consumption Survey (HFCS), which is
available only after an application to the ECB. Only the Eurostat, OECD and World Bank
series are openly accessible.

For this reason we **could not rebuild the data ourselves** and use the authors' prepared
dataset instead. It reproduces the paper's figures and tables. We therefore did not redo the
data cleaning, but documented it in the report based on the paper and the authors' README.

Files in `data/` (all originate from the authors' package; its terms of use apply):
- `database.xlsx`: the authors' prepared dataset (we only use the sheet `Characteristics`, which holds the HtM shares).
- `IRFs.xlsx`, `IRFsSumStat.xlsx`: output of the authors' code (run on `database.xlsx`, up to and including `_Aux/calcSumStat.R`): impulse responses, standard errors and peaks per country.

## Folder structure

```
replication_part_c.R   our script for part c)
data/                  inputs (see above)
tables/                created by the script (main.tex, baseline_correlation.csv)
figures/               created by the script (figure2_irfs.pdf, figure5a_peak_vs_htm.pdf)
```

## Order of steps

1. **Estimate the IRFs with the authors' code** (not in this repository). In the authors'
   package, set the path in `main/main.R`, read `database.xlsx` (not `database_new.xlsx`) and run
   `main.R` up to and including `_Aux/calcSumStat.R`. This creates `Results/IRFs.xlsx` and
   `Results/IRFsSumStat.xlsx`. Copy both files and `database.xlsx` into `data/`. (The copies
   in this repository are the ones we used.)
2. **Run our script** from the repository root: `source("replication_part_c.R")`.
   It prints the R version, writes the tables to `tables/` and the figures to `figures/`.

## What is ours and what is the authors'

- **Authors:** data preparation, instrument construction, LP-IV estimation of the country IRFs, peak calculation.
- **Ours:** `replication_part_c.R` (correlation, cross-country regression, LaTeX table, Figure 2 and Figure 5a). The script partly follows the structure of the authors' code.

## Software

R 4.6.1 (the authors used 4.0.5), `lpirfs` 0.2.5 (used in the authors' code), `readxl`, `ggplot2`, `stargazer`;
optional: `countrycode`, `ggrepel`. Our results match the paper's (rho = 0.783, t = 5.04, n = 18).
