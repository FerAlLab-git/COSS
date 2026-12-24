# Baseline from the ORIGINAL code (tag v1.0.0-paper), before any refactoring.
# Run from a directory holding an export of that tag:
#   mkdir orig && git archive v1.0.0-paper | tar -x -C orig && cd orig
#   Rscript <path to>/make_baseline.R <output directory>
# Input definitions are evaluated from the original script itself, not retyped.
# EVSI comes from the original EVPSI(); ENBS and n* come from the original ENBS().
args <- commandArgs(TRUE); out <- normalizePath(args[1])
suppressMessages({library(reshape2); library(dplyr); library(matrixStats); library(ggplot2); library(dampack)})
source("Jutkowitz et al VOI R Functions Pharmacoeconomics.R")
script <- parse("Jutkowitz et al VOI R Script Pharmacoeconomics.R")
inputs <- c("m.psa","n.sim","n.strategies","names.strategies","Outcomes","m.e","m.c","m.parms","v.wtp","disc","LT","time",
  "prev.factor","prev","incid.factor","incid","cost.factor","fixed.cost.d1","fixed.cost.d2","cost.factor.variable",
  "cost.per.patient.d1","cost.per.patient.d2","tot.pop","selParams.allo","selParams.u","n0","n0.allo","n.allo",
  "cost.res.allo","n0.u","n.u","cost.res.u","sa","cost.res.allo.low","cost.res.allo.high")
for (e in script) if (is.call(e) && as.character(e[[1]]) %in% c("<-", "=") && is.name(e[[2]]) &&
                      as.character(e[[2]]) %in% inputs) eval(e, globalenv())
stopifnot(all(vapply(inputs, exists, logical(1))))
# Not in the paper: +/-50% variable cost for the observational study
cost.res.u.low  <- CostRes(fixed.cost.d2, n.u, cost.per.patient.d2 * (1 - sa), 0, 0, v.wtp, clin.trial = FALSE)
cost.res.u.high <- CostRes(fixed.cost.d2, n.u, cost.per.patient.d2 * (1 + sa), 0, 0, v.wtp, clin.trial = FALSE)
des <- list(
  trial = list(sel = selParams.allo, n0 = n0.allo, n = n.allo, cost = list(base = cost.res.allo, low = cost.res.allo.low, high = cost.res.allo.high)),
  observational = list(sel = selParams.u, n0 = n0.u, n = n.u, cost = list(base = cost.res.u, low = cost.res.u.low, high = cost.res.u.high)))
# The original functions are slow, so the 2 EVPSI() and 6 ENBS() runs go in parallel (forked; serial on Windows).
# They use no random numbers, so the results do not depend on the number of cores.
n_cores <- if (.Platform$OS.type == "windows") 1L else min(8L, max(1L, parallel::detectCores() - 2L))
jobs <- expand.grid(scen = c("evsi", "base", "low", "high"), d = names(des), stringsAsFactors = FALSE)
res <- parallel::mclapply(seq_len(nrow(jobs)), function(i) { x <- des[[jobs$d[i]]]; s <- jobs$scen[i]
  if (s == "evsi") EVPSI(v.wtp, names.strategies, Outcomes, m.parms, x$sel, x$n0, x$n)
  else ENBS(v.wtp, names.strategies, Outcomes, m.parms, tot.pop, x$sel, x$n0, x$n, x$cost[[s]], parm = jobs$d[i])
}, mc.cores = n_cores, mc.preschedule = FALSE)
stopifnot(!vapply(res, inherits, logical(1), "try-error"))
names(res) <- paste(jobs$d, jobs$scen)
evppi <- evsi <- enbs <- nstar <- list()
for (d in names(des)) { x <- des[[d]]
  capture.output(e <- EVPPI(v.wtp, names.strategies, Outcomes, m.parms, x$sel, parm = d))
  evppi[[d]] <- data.frame(design = d, wtp = v.wtp, evppi = e$EVPPI, pop_evppi_millions = e$EVPPI * tot.pop)
  evsi[[d]] <- res[[paste(d, "evsi")]]
  for (s in names(x$cost)) { r <- res[[paste(d, s)]]
    m <- tot.pop * evsi[[d]] - x$cost[[s]]; dimnames(m) <- dimnames(evsi[[d]])
    stopifnot(identical(as.numeric(r$OSS), as.numeric(x$n[apply(m, 2, which.max)])))
    enbs[[d]][[s]] <- m
    nstar[[paste(d, s)]] <- data.frame(design = d, cost_scenario = s, in_paper = !(d == "observational" && s != "base"),
                                       wtp = r$WTP, n_star = r$OSS, enbs_millions = r$ENBS) } }
O <- as.matrix(Outcomes); nmb <- function(w) w * O[, c(2, 4, 6)] - O[, c(1, 3, 5)]
evpi <- data.frame(wtp = v.wtp, evpi_exact = sapply(v.wtp, function(w) mean(rowMaxs(nmb(w))) - max(colMeans(nmb(w)))))
psa <- suppressWarnings(make_psa_obj(cost = m.c, effectiveness = m.e, parameters = m.parms, strategies = names.strategies))
# CRAN dampack 1.0.2 breaks near-ties at random (max.col), so its EVPI and CEAC vary slightly between runs; seed fixed here
set.seed(1); evpi$evpi_dampack_seed1 <- calc_evpi(psa, v.wtp)$EVPI
set.seed(1); ce <- as.data.frame(ceac(wtp = v.wtp, psa = psa))
ceac_out <- data.frame(wtp = ce$WTP, strategy = names.strategies[match(ce$Strategy, make.names(names.strategies))],
                       proportion = ce$Proportion, on_frontier = ce$On_Frontier)
stopifnot(!anyNA(ceac_out))
wr <- function(x, f) { x[] <- lapply(x, function(v) if (is.double(v)) formatC(v, digits = 17, format = "g", width = 1) else v)
  write.csv(x, file.path(out, f), row.names = FALSE, quote = FALSE) }
wr(do.call(rbind, evppi), "evppi.csv"); wr(do.call(rbind, nstar), "nstar_enbs.csv"); wr(evpi, "evpi.csv"); wr(ceac_out, "ceac.csv")
saveRDS(list(tot_pop = tot.pop, evsi = evsi, enbs = enbs), file.path(out, "evsi_enbs_full_grid.rds"), compress = "xz")
writeLines(capture.output(sessionInfo()), file.path(out, "sessionInfo.txt"))
ns <- do.call(rbind, nstar); print(ns[ns$wtp == 50000, ], row.names = FALSE)
stopifnot(ns$n_star[ns$wtp == 50000 & ns$cost_scenario == "base"] == c(90, 4280))
