# COSS: Curve of Optimal Sample Size

<!-- badges: start -->
[![R-CMD-check](https://github.com/FerAlLab-git/COSS/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/FerAlLab-git/COSS/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

R package, data and analysis for:

> Jutkowitz E, Alarid-Escudero F, Kuntz KM, Jalal H. The Curve of Optimal Sample Size (COSS): A Graphical Representation of the Optimal Sample Size from a Value of Information Analysis. *PharmacoEconomics*. 2019;37(7):871-877. [doi:10.1007/s40273-019-00770-z](https://doi.org/10.1007/s40273-019-00770-z)

The COSS shows the optimal sample size of a study (n\*) over a range of willingness-to-pay (WTP) thresholds. n\* is the sample size with the highest expected net benefit of sampling (ENBS): the value of the information from the study minus its cost. The example compares a randomized trial and an observational study to inform the management of gout.

![Curve of optimal sample size by cost per patient, for the trial](figs/Fig2_COSS_SA.jpg)

## Reproduce the results

You need R 4.2.0 or later. Open `COSS.Rproj` and run:

```r
renv::restore()              # once, to install the recorded package versions
source("analysis/_master.R") # about 15 seconds
```

This writes the figures to `figs/` and the tables to `tables/`.

At a WTP of $50,000 per QALY, n\* is **4,280** for the observational study and **90** for the trial. The paper reports these as 4,300 and 100.

Some results differ from the paper on purpose. "No study" now has an ENBS of 0, so in the base case n\* for the trial becomes 0 at WTP values of $40,000 and of $130,000 or more, where no trial was worth its cost. [NEWS.md](NEWS.md) lists every old and new value. The original code, figures and results are in [`PharmacoEconomics_2019/`](PharmacoEconomics_2019).

> **Under review:** the code treats the sample size of the trial as the number of patients per arm, while the paper reports it as the total. The authors are reviewing which one is meant, so results are not labeled as either.

## Use it with your own analysis

Install the package:

```r
# install.packages("remotes")
remotes::install_github("FerAlLab-git/COSS")
```

You need a probabilistic sensitivity analysis (PSA) as a [dampack](https://github.com/DARTH-git/dampack) `psa` object, and the effective prior sample size (n0) of each parameter that the study would inform. This example uses the gout data:

```r
library(coss)

psa    <- generate_psa_gout() # or dampack::make_psa_obj() with your PSA
v_wtp  <- seq(40000, 80000, by = 5000)
n_samp <- seq(0, 10000, by = 50)

# EVSI per person of a study of two utility parameters
m_evsi <- calc_evsi_linear(psa, v_wtp,
                           v_params = c("u_disutility_delta", "u_flare"),
                           v_n0 = v_n0_gout, n_samp = n_samp)

# Cost of the study (million $), ENBS and optimal sample size
m_cost <- calc_research_cost(n_samp, v_wtp, c_fixed = 0.05,
                             c_per_patient = 0.0005, trial = FALSE)
m_enbs <- calc_enbs(m_evsi, m_cost, n_pop = 2.76) # population in millions
calc_coss(m_enbs)
```

`calc_evsi_linear()` uses a linear metamodel and the Gaussian approximation of [Jalal and Alarid-Escudero (2018)](https://doi.org/10.1177/0272989X17715627). For a spline metamodel, see `dampack::calc_evsi()` and [VOI-Gaussian-Approximation](https://github.com/FerAlLab-git/VOI-Gaussian-Approximation).

## Repository structure

| Folder | Contents |
|---|---|
| `R/` | Functions and dataset documentation |
| `analysis/` | Scripts that produce the results; `_master.R` runs them all |
| `data-raw/`, `data/` | PSA dataset and inputs, and the script that prepares them |
| `figs/`, `tables/` | Figures and tables |
| `tests/` | Tests, including comparisons with the original results |
| `PharmacoEconomics_2019/` | Original code, data and figures, and their results |

The layout and names follow the [DARTH coding framework](https://doi.org/10.1007/s40273-019-00837-x). Only two of its components are needed here: model inputs (01) and value of information (05c).

Definitions of the PSA parameters and sources of the inputs are marked TODO in the documentation until the supplement of the paper is added.

## How to cite

Please cite the paper above and this software; see [CITATION.cff](CITATION.cff) or run `citation("coss")`.

## Funding

From the paper:

> Financial support for this study was provided in part by a Doctoral Dissertation Fellowship from the Graduate School of the University of Minnesota as part of Dr. Alarid-Escudero's doctoral program. Drs. Kuntz and Alarid-Escudero were supported by a grant from the National Cancer Institute (U01-CA-199335) as part of the Cancer Intervention and Surveillance Modeling Network (CISNET). Dr. Jutkowitz was supported by a grant from the National Institute on Aging (1R21AG059623-01) and a grant from the Brown School of Public Health. The funding agencies had no role in the design of the study, interpretation of results, or writing of the manuscript. The content is solely the responsibility of the authors and does not necessarily represent the official views of the National Institutes of Health. The funding agreement ensured the authors' independence in designing the study, interpreting the data, writing, and publishing the report.

## Authors

Eric Jutkowitz, [Fernando Alarid-Escudero](https://github.com/feralaes) (maintainer), Karen M. Kuntz and [Hawre Jalal](https://github.com/hjalal). For questions and bug reports, please [open an issue](https://github.com/FerAlLab-git/COSS/issues).

## License

MIT License. See [LICENSE.md](LICENSE.md).
