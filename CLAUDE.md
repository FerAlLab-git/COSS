# CLAUDE.md

R package and analysis for the curve of optimal sample size (COSS) of Jutkowitz et al. (2019), PharmacoEconomics, doi:10.1007/s40273-019-00770-z. The example compares a randomized trial and an observational study to inform urate-lowering treatment of gout. Maintainer: Fernando Alarid-Escudero.

## Lab plugin

This repository follows FerAl Lab conventions, which come from the `decision-modeling` plugin. Install it once per machine:

```
/plugin marketplace add FerAlLab-git/feral-lab-os
/plugin install decision-modeling@feral-lab-os
```

Then run `/reload-plugins`, or restart Claude Code.

## Coding rules

The `lab-conventions` skill holds the coding rules: DARTH naming and prefixes, file, function and test-file names, the five components, the model as a function, and the supporting packages. Follow it, and do not restate or override it here. If a change would break a convention, say so and let the author decide.

Use `model-code-review` to review code.

## This repository

- `README.md` describes the folder layout and how to reproduce the results.
- Published results must stay reproducible. A change to any number needs the maintainer's approval, its own commit, and its old and new values in `NEWS.md`.
- Never edit the files in `PharmacoEconomics_2019/` or `tests/testthat/fixtures/`. They record the original code and its results.
- `dampack` is pinned to a commit in `DESCRIPTION` (Remotes) and `renv.lock`. When updating it, change both, and check that the tests of EVPPI, EVPI and CEAC still pass.
- Do not write our own EVPI, EVPPI or CEAC functions; use dampack. `dampack::calc_evsi()` does not reproduce the paper, because it uses a spline metamodel.
- The sample size argument is called `n_samp`, without the `v_` prefix, although it can be a vector. This was the maintainer's choice.
- Costs are in million $, WTP in $ per QALY, EVSI in $ per person, and the population in millions.

## Commands

```r
devtools::load_all(".")
devtools::document()
devtools::test()             # about 20 seconds
source("analysis/_master.R") # about 15 seconds
```

## Open decisions

- Whether `n_samp` is the sample size per arm or in total for the trial. Awaiting the coauthors. Keep the numbers as coded, and do not label results as either.
- Definitions of the PSA parameters and sources of the inputs (`TODO` in `R/data.R`). Awaiting the supplement of the paper. Do not guess them.
- ORCIDs of Jutkowitz and Kuntz, and affiliations of the coauthors (`TODO` in `CITATION.cff`). Do not look them up or fill them in without confirmation.
