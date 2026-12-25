# Original files (as published, 2019)

These are the code, data and figures released with Jutkowitz et al. (2019), PharmacoEconomics, [doi:10.1007/s40273-019-00770-z](https://doi.org/10.1007/s40273-019-00770-z). They are kept for the record, and match the tag `v1.0.0-paper` except for one file: `figs/Fig1_COSS.tiff` was uncompressed (59 MB) and now uses lossless Deflate compression (0.6 MB). Its pixels are identical.

**For new work, use the maintained code in [`R/`](../R) and [`analysis/`](../analysis).**

| File | Contents |
|---|---|
| `Jutkowitz et al VOI R Script Pharmacoeconomics.R` | Main script: computes all results and figures |
| `Jutkowitz et al VOI R Functions Pharmacoeconomics.R` | Functions used by the main script |
| `Gout_PSA_Data.csv` | PSA dataset (10,000 samples) |
| `figs/` | Figures as published |
| `expected_results/` | Results of the original code, added in 2026 (see below) |

To run the original script, set the working directory to this folder. It takes about 5 minutes and overwrites the files in `figs/`.

## Expected results

`expected_results/` holds the output of the original functions, unchanged, for every willingness-to-pay (WTP) value, study design and cost scenario. The tests of the maintained code compare against copies of these files. `make_baseline.R` creates them in about 1 minute.

| File | Contents |
|---|---|
| `nstar_enbs.csv` | Optimal sample size (n\*) and its expected net benefit of sampling (ENBS, million $). `in_paper` is `FALSE` for the cost scenarios of the observational study, which the paper does not report |
| `evppi.csv` | EVPPI per person ($) and for the population (million $) |
| `evsi_enbs_full_grid.rds` | EVSI per person ($) and ENBS (million $) for every sample size in the grid |
| `evpi.csv` | EVPI per person ($), computed directly and with CRAN dampack 1.0.2 |
| `ceac.csv` | Cost-effectiveness acceptability curves and frontier, with CRAN dampack 1.0.2 |
| `sessionInfo.txt` | R and package versions used |

At a WTP of $50,000 per QALY, n\* is 4,280 for the observational study and 90 for the trial. The paper reports them as 4,300 and 100.

## Known issues

- **Sample size of the trial.** `CostRes()` charges the cost of two patients for each unit of `samp.size`, which treats it as the sample size per arm. The paper reports n\* as the total sample size. The authors are reviewing which one is meant.
- **No study.** The fixed cost is charged at a sample size of 0, so "no study" has a negative ENBS, and n\* can be positive when every study has a negative ENBS.
- **EVPI and CEAC.** CRAN dampack 1.0.2 breaks near-ties at random, so these vary slightly between runs.
- **Colors.** In R 4.0.0 or later, study designs swap colors and markers in Figure 1, eFigure 3 and eFigure 4. The values are the same.
- **eFigure 2.** The y-axis label is "EVPI ($)", but the figure shows population EVPI in million $.
