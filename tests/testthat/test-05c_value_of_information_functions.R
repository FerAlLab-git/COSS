#### EVSI ####

# Computed once, because the full grids take a few seconds
l_evsi <- sapply(v_names_design, calc_design_evsi, simplify = FALSE)

test_that("EVSI matches the baseline at every WTP and sample size", {
  for (design in v_names_design) {
    expect_lt(max_diff(l_evsi[[design]], l_base$evsi[[design]]), 1e-8)
  }
})

test_that("EVSI is 0 at n = 0 and does not decrease with n", {
  for (design in v_names_design) {
    expect_true(all(l_evsi[[design]]["0", ] == 0))
    expect_gte(min(diff(l_evsi[[design]])), -1e-10)
  }
})

test_that("EVSI approaches the EVPPI", {
  for (design in v_names_design) {
    v_evppi <- df_evppi_base$evppi[df_evppi_base$design == design]
    m_evsi <- calc_design_evsi(design, n_samp = c(1e4, 1e6, 1e8, Inf))
    v_gap <- apply(abs(sweep(m_evsi, 2, v_evppi)), 1, max)
    expect_true(all(diff(v_gap) < 0))
    expect_lt(v_gap[["100000000"]] / max(v_evppi), 1e-4)
    expect_lt(v_gap[["Inf"]], 1e-8)
  }
})

test_that("EVSI works with one parameter", {
  # Closed form for one parameter and two strategies: the gain is linear in x
  set.seed(1)
  x <- rnorm(500)
  psa <- dampack::make_psa_obj(cost = data.frame(a = 0 * x, b = 100 * x + 10),
                               effectiveness = data.frame(a = 0 * x, b = 0 * x),
                               parameters = data.frame(x = x),
                               strategies = c("a", "b"))
  v_gain <- -(100 * (mean(x) + sqrt(30 / 40) * (x - mean(x))) + 10)
  m_evsi <- calc_evsi_linear(psa, 1000, "x", c(x = 10), c(0, 30))
  expect_equal(unname(m_evsi[, 1]), c(0, mean(pmax(v_gain, 0))))

  # One gout parameter: the limit is dampack's EVPPI for that parameter
  psa <- generate_psa_gout()
  m_evsi <- calc_evsi_linear(psa, c(5e4, 6e4), "u_disutility_delta", v_n0_gout,
                             c(0, 100, Inf))
  df_evppi <- dampack::calc_evppi(psa, c(5e4, 6e4), "u_disutility_delta",
                                  type = "poly", poly.order = 1,
                                  progress = FALSE)$df_evppi
  expect_equal(dim(m_evsi), c(3L, 2L))
  expect_lt(max(abs(m_evsi["Inf", ] - df_evppi$EVPPI)), 1e-8)
  expect_gt(m_evsi["100", "60000"], 0)
})

test_that("EVSI does not depend on parameter order, column order or chunks", {
  psa <- generate_psa_gout()
  v_params <- l_params_voi$l_designs$trial$v_params
  v_n <- seq(0, 300, by = 50)
  m_evsi <- calc_evsi_linear(psa, 5e4, v_params, v_n0_gout, v_n)
  psa_sorted <- psa
  psa_sorted$parameters <- psa$parameters[sort(names(psa$parameters))]
  expect_equal(calc_evsi_linear(psa_sorted, 5e4, rev(v_params), v_n0_gout, v_n),
               m_evsi, tolerance = 1e-10)
  expect_equal(calc_evsi_linear(psa, 5e4, v_params, v_n0_gout, v_n,
                                n_chunk = 2), m_evsi)
})

test_that("invalid EVSI inputs are errors", {
  psa <- generate_psa_gout()
  expect_error(calc_evsi_linear(psa, 5e4, "p_typo", v_n0_gout, 10), "p_typo")
  expect_error(calc_evsi_linear(psa, 5e4, "u_flare", c(u_hyper = 1), 10),
               "no value for: u_flare")
  expect_error(calc_evsi_linear(psa, 5e4, "u_flare", v_n0_gout, -1), "n_samp")
  psa$parameters$u_copy <- 2 * psa$parameters$u_flare
  expect_error(calc_evsi_linear(psa, 5e4, c("u_flare", "u_copy"),
                                c(u_flare = 1, u_copy = 1), 10), "dependent")
})

#### Cost of research ####

test_that("research cost matches the baseline in every cost scenario", {
  for (design in v_names_design) for (scenario in names(v_cost_mult)) {
    m_cost_base <- l_base$tot_pop * l_base$evsi[[design]] -
      l_base$enbs[[design]][[scenario]]
    m_cost <- calc_design_cost(design, v_cost_mult[[scenario]],
                               charge_no_study = TRUE)
    expect_lt(max_diff(m_cost, m_cost_base), 1e-8)
  }
})

test_that("research cost matches a hand calculation", {
  m_cost <- calc_research_cost(c(10, 20), c(5e4, 1e5), c_fixed = 1,
                               c_per_patient = 0.01, c_delta = 0.001,
                               q_delta = -0.5)
  # Loss per patient in the inferior arm: 0.5 * WTP + $1,000, in millions
  expect_equal(unname(m_cost), rbind(1 + 2 * 10 * 0.01 + 10 * c(0.026, 0.051),
                                     1 + 2 * 20 * 0.01 + 20 * c(0.026, 0.051)))
  expect_equal(dimnames(m_cost), list(c("10", "20"), c("50000", "100000")))
  m_cost <- calc_research_cost(c(10, 20), c(5e4, 1e5), c_fixed = 1,
                               c_per_patient = 0.01, trial = FALSE)
  expect_equal(unname(m_cost), cbind(c(1.1, 1.2), c(1.1, 1.2)))
})

#### ENBS ####

test_that("ENBS is the population EVSI minus the cost, and matches baseline", {
  for (design in v_names_design) for (scenario in names(v_cost_mult)) {
    m_cost <- calc_design_cost(design, v_cost_mult[[scenario]],
                               charge_no_study = TRUE)
    m_enbs <- calc_enbs(l_evsi[[design]], m_cost, n_pop)
    expect_equal(m_enbs + m_cost, l_evsi[[design]] * n_pop)
    expect_lt(max_diff(m_enbs, l_base$enbs[[design]][[scenario]]), 1e-8)
  }
})

test_that("ENBS stops if the cost does not match the EVSI", {
  m_evsi <- matrix(1, 2, 2, dimnames = list(c(0, 10), c(5e4, 1e5)))
  m_cost <- calc_research_cost(c(0, 10), c(5e4, 1e5), c_per_patient = 0.1,
                               trial = FALSE)
  expect_equal(unname(calc_enbs(m_evsi, m_cost, 2)), 2 - unname(m_cost))
  # Different values, different order, different number, or no names
  expect_error(calc_enbs(m_evsi, `colnames<-`(m_cost, c(5e4, 9e4)), 1), "WTP")
  expect_error(calc_enbs(m_evsi, m_cost[, 2:1], 1), "WTP")
  expect_error(calc_enbs(m_evsi, m_cost[, 1, drop = FALSE], 1), "WTP")
  expect_error(calc_enbs(m_evsi, `colnames<-`(m_cost, NULL), 1), "WTP")
  expect_error(calc_enbs(m_evsi, `rownames<-`(m_cost, c(0, 20)), 1),
               "sample sizes")
})

#### COSS ####

test_that("n* matches the baseline exactly in every cost scenario", {
  for (design in v_names_design) for (scenario in names(v_cost_mult)) {
    m_enbs <- calc_enbs(l_evsi[[design]],
                        calc_design_cost(design, v_cost_mult[[scenario]],
                                         charge_no_study = TRUE),
                        n_pop)
    df_coss <- calc_coss(m_enbs)
    df_base <- df_nstar[df_nstar$design == design &
                          df_nstar$cost_scenario == scenario, ]
    expect_identical(df_coss$wtp, as.numeric(df_base$wtp))
    expect_identical(df_coss$n_star, as.numeric(df_base$n_star))
    expect_lt(max(abs(df_coss$enbs - df_base$enbs_millions)), 1e-8)
  }
})

test_that("n* at $50,000 per QALY matches the paper", {
  v_n_star <- sapply(v_names_design, function(design) {
    m_enbs <- calc_enbs(l_evsi[[design]], calc_design_cost(design), n_pop)
    df_coss <- calc_coss(m_enbs)
    df_coss$n_star[df_coss$wtp == 50000]
  })
  expect_identical(v_n_star, c(trial = 90, observational = 4280))
})

test_that("no study has an ENBS of 0, which changes only the listed n*", {
  # Changes from the published results, listed in NEWS.md: WTP values at which
  # n* was positive although every study had a negative ENBS
  l_wtp_changed <- list(trial = list(base = c(4e4, seq(13e4, 15e4, 5e3)),
                                     low  = c(4e4, seq(13e4, 145e3, 5e3)),
                                     high = c(4e4, seq(13e4, 15e4, 5e3))),
                        observational = list(base = numeric(0),
                                             low  = numeric(0),
                                             high = numeric(0)))
  for (design in v_names_design) for (scenario in names(v_cost_mult)) {
    m_enbs <- calc_enbs(l_evsi[[design]],
                        calc_design_cost(design, v_cost_mult[[scenario]]),
                        n_pop)
    expect_true(all(m_enbs["0", ] == 0))
    # ENBS changes only at a sample size of 0
    expect_lt(max(abs(m_enbs[-1, ] -
                        l_base$enbs[[design]][[scenario]][-1, ])), 1e-8)
    df_coss <- calc_coss(m_enbs)
    df_base <- df_nstar[df_nstar$design == design &
                          df_nstar$cost_scenario == scenario, ]
    v_changed <- df_coss$n_star != df_base$n_star
    expect_identical(df_coss$wtp[v_changed], l_wtp_changed[[design]][[scenario]])
    expect_true(all(df_coss$n_star[v_changed] == 0))
    expect_true(all(df_coss$enbs >= 0))
    expect_true(all((df_coss$enbs == 0) == (df_coss$n_star == 0)))
  }
})

test_that("ties go to the smallest sample size, and bad input is an error", {
  m_enbs <- matrix(c(1, 3, 3, 0, 0, 0), 3,
                   dimnames = list(c(0, 5, 10), c(1e5, 2e5)))
  expect_equal(calc_coss(m_enbs),
               data.frame(wtp = c(1e5, 2e5), n_star = c(5, 0), enbs = c(3, 0)))
  expect_error(calc_coss(unname(m_enbs)), "row names")
  m_enbs[1, 1] <- NA
  expect_error(calc_coss(m_enbs), "missing")
})

#### dampack: EVPPI, EVPI and CEAC ####

test_that("dampack's linear EVPPI matches the baseline", {
  psa <- generate_psa_gout()
  for (design in v_names_design) {
    df_evppi <- dampack::calc_evppi(psa, v_wtp,
                                    l_params_voi$l_designs[[design]]$v_params,
                                    outcome = "nmb", type = "poly",
                                    poly.order = 1, pop = n_pop,
                                    progress = FALSE)$df_evppi
    v_base <- df_evppi_base$pop_evppi_millions[df_evppi_base$design == design]
    expect_lt(max(abs(df_evppi$EVPPI - v_base)), 1e-8)
  }
})

test_that("dampack's EVPI and CEAC match the baseline, except random ties", {
  # CRAN dampack 1.0.2, used for the baseline, broke near-ties at random. The
  # tolerances are the largest differences measured: $0.036 for the EVPI and
  # 0.002 for the CEAC. The pinned version of dampack is exact.
  psa <- generate_psa_gout()
  df_evpi_base <- read.csv(test_path("fixtures", "evpi.csv"))
  v_evpi <- dampack::calc_evpi(psa, v_wtp)$EVPI
  expect_lt(max(abs(v_evpi - df_evpi_base$evpi_dampack_seed1)), 0.036)
  expect_lt(max(abs(v_evpi - df_evpi_base$evpi_exact)), 1e-6)

  df_ceac_base <- read.csv(test_path("fixtures", "ceac.csv"))
  df_ceac <- as.data.frame(dampack::ceac(psa, v_wtp))
  v_i <- match(paste(as.integer(df_ceac_base$wtp), df_ceac_base$strategy),
               paste(as.integer(df_ceac$WTP), df_ceac$Strategy))
  expect_false(anyNA(v_i))
  expect_lt(max(abs(df_ceac$Proportion[v_i] - df_ceac_base$proportion)), 0.002)
  expect_identical(df_ceac$On_Frontier[v_i], df_ceac_base$on_frontier)
})
