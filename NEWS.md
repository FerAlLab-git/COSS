# coss 2.0.0

The code of Jutkowitz et al. (2019) is now an R package. The original files are in `PharmacoEconomics_2019/`, and the tag `v1.0.0-paper` marks the code as published.

Unless listed under "Changes in results", every result matches the original code: EVSI, ENBS, EVPPI and research costs within 1e-8, and the optimal sample size (n\*) exactly, at every willingness-to-pay (WTP) value, sample size and cost scenario. The original results are in `PharmacoEconomics_2019/expected_results/`.

## Changes in results

### "No study" now has an ENBS of 0

The original code charged the fixed cost of the study at a sample size of 0, so "no study" had a negative expected net benefit of sampling (ENBS). At some WTP values it recommended a trial although every trial size had a negative ENBS. Doing no study now costs nothing. To reproduce the published values, use `calc_research_cost(charge_no_study = TRUE)`.

n\* and its ENBS change for the trial at these WTP values. Every new value is n\* = 0 and ENBS = 0.

| WTP ($/QALY) | Old n\* (ENBS, million $): base case | Old: cost per patient -50% | Old: cost per patient +50% |
|---|---|---|---|
| 40,000 | 30 (-4.04) | 35 (-3.77) | 30 (-4.29) |
| 130,000 | 65 (-0.86) | 75 (-0.27) | 60 (-1.38) |
| 135,000 | 65 (-2.51) | 75 (-1.93) | 60 (-3.06) |
| 140,000 | 75 (-3.56) | 100 (-2.85) | 70 (-4.16) |
| 145,000 | 105 (-3.07) | 120 (-2.11) | 100 (-3.92) |
| 150,000 | 135 (-0.65) | No change: 145 (0.54) | 130 (-1.78) |

Where n\* was already 0, it stays 0 and only its ENBS changes:

| Design | WTP ($/QALY) | Old ENBS (million $) | New ENBS |
|---|---|---|---|
| Trial, all cost scenarios | 5,000 to 35,000 | -8.74 | 0 |
| Observational study | 5,000 to 40,000 and 85,000 to 150,000 | -0.05 | 0 |

These changes affect Figure 1, Figure 2 and eFigure 4. Results at $50,000 per QALY do not change: n\* is 90 for the trial and 4,280 for the observational study.

### EVPI and CEAC no longer vary between runs

CRAN dampack 1.0.2 broke near-ties between strategies at random. The version now used, DARTH-git/dampack at commit `a509dcb`, does not. Compared with the results saved from the original code, the EVPI changes by less than $0.04 per person (0.04% or less), and the probability of being cost-effective by less than 0.002. The cost-effectiveness frontier is the same.

## Figures

* Study designs and strategies keep their published colors and markers. In R 4.0.0 or later, the original code swapped them between designs in Figure 1, eFigure 3 and eFigure 4.
* The y-axis of eFigure 2 now reads "Population EVPI (Million $)". It read "EVPI ($)", but the values were always the population EVPI in million $.

## Under review

* **Sample size of the trial.** The cost function treats the sample size, `n_samp`, as the number of patients per arm, while the paper reports n\* as the total. The authors are reviewing which one is meant. Until then, results keep the original values and are not labeled as either.

## New functions

| Original | Now |
|---|---|
| `TotPop()` | `calc_total_pop()` |
| `CostRes()` | `calc_research_cost()` |
| `EVPPI()`, `popEVPPI()` | `dampack::calc_evppi()`, with `type = "poly"` and `poly.order = 1` |
| `EVPSI()` | `calc_evsi_linear()` |
| `ENBS()` | `calc_enbs()` |
| `COSS()` | `calc_coss()` |
| `popEVPPIplot()` | `plot_evppi()` |
| Plot code in the script | `plot_coss()`, `plot_coss_enbs()`, `plot_coss_cost()` |

* Effective prior sample sizes (`v_n0`) are matched to parameters by name, and a missing value is an error. They were matched by column position, so reordering the data gave wrong results without warning. The published results were not affected.
* `calc_evsi_linear()` works with a single parameter; `EVPSI()` failed.
* `calc_enbs()` stops if the WTP values or sample sizes of the cost and the EVSI differ. `COSS()` relabeled the cost without checking.
* The EVSI is computed once per study design. The full analysis takes about 15 seconds instead of 5 minutes.
* `plotEVPPI()`, `plotEVPSI()`, `makeFootnote()` and `gg_color_hue()` were removed: the analysis no longer needs them.

# coss 1.0.0

* Code, data and figures published with Jutkowitz E, Alarid-Escudero F, Kuntz KM, Jalal H (2019). *PharmacoEconomics*, 37(7), 871-877. [doi:10.1007/s40273-019-00770-z](https://doi.org/10.1007/s40273-019-00770-z). Tag `v1.0.0-paper`.
