# Baseline: results of the original code (see fixtures/README.md)
l_base   <- readRDS(test_path("fixtures", "evsi_enbs_full_grid.rds"))
df_nstar <- utils::read.csv(test_path("fixtures", "nstar_enbs.csv"))
df_evppi_base <- utils::read.csv(test_path("fixtures", "evppi.csv"))

v_names_design <- names(l_params_voi$l_designs)
v_wtp <- l_params_voi$v_wtp
v_cost_mult <- c(base = 1, low = 0.5, high = 1.5)
n_pop <- with(l_params_voi, calc_total_pop(n_prev, n_incid, n_years, d_rate))

# Largest absolute difference; stops if dimensions or names differ
max_diff <- function(m_new, m_base) {
  stopifnot(identical(dim(m_new), dim(m_base)))
  if (is.matrix(m_new)) {
    stopifnot(identical(as.numeric(rownames(m_new)),
                        as.numeric(rownames(m_base))),
              identical(as.numeric(colnames(m_new)),
                        as.numeric(colnames(m_base))))
  }
  max(abs(unname(m_new) - unname(m_base)))
}

# Cost of a design with the cost per patient multiplied by `mult`
calc_design_cost <- function(design, mult = 1, ...) {
  l_design <- l_params_voi$l_designs[[design]]
  l_cost <- l_design$l_cost
  l_cost$c_per_patient <- l_cost$c_per_patient * mult
  do.call(calc_research_cost,
          c(list(n_samp = l_design$n_samp, v_wtp = v_wtp), l_cost, list(...)))
}

# EVSI of a design; uses the baseline grid unless n_samp is given
calc_design_evsi <- function(design, wtp = v_wtp, n_samp = NULL) {
  l_design <- l_params_voi$l_designs[[design]]
  if (is.null(n_samp)) n_samp <- l_design$n_samp
  calc_evsi_linear(generate_psa_gout(), wtp, l_design$v_params, v_n0_gout,
                   n_samp)
}
