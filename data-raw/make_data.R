# Creates the datasets in data/ from Gout_PSA_Data.csv and the inputs of
# Jutkowitz et al. (2019). Run from the project root.
#
# Values come from the original script, PharmacoEconomics_2019/, and keep the
# way they were written there (for example, 8.3 * 0.30).

#### PSA dataset ####
df_gout_psa <- read.csv("data-raw/Gout_PSA_Data.csv")

#### Effective prior sample sizes ####
# Named by parameter. The original script listed these by column position, with
# the names in comments; it called p_sto_ae_allo "p_stop_ae_allo".
v_n0_gout <- c(
  u_disutility_delta = 263,
  t_max_fail         = 2,
  p_allo_success_de  = 64,
  u_disutility_off   = 212,
  p_hyper_D          = 1835,
  p_die_hyper_D      = 101,
  p_allo_ae          = 253,
  p_flare            = 735,
  p_flare_uncon      = 735,
  p_flare_uncon_off  = 735,
  p_stop_low         = 2,
  p_stop_med         = 2,
  p_stop_hi          = 2,
  p_sto_ae_allo      = 254,
  u_flare            = 386,
  u_flare_ae         = 10,
  u_hyper            = 898
)

#### Inputs of the value of information analysis ####
l_params_voi <- list(
  v_names_str = c("Allopurinol-febuxostat sequential therapy dose-escalation",
                  "Febuxostat-allopurinol sequential therapy dose-escalation",
                  "Allopurinol only dose-escalation"),
  v_wtp   = seq(5000, 150000, by = 5000), # $ per QALY
  d_rate  = 0.03,                         # annual discount rate
  n_years = 5,                            # decision lifetime
  n_prev  = 8.3 * 0.30,                   # prevalent cases (millions)
  n_incid = 0.30 * 0.199,                 # incident cases per year (millions)
  p_cost_change = 0.5,                    # +/- change in the cost per patient
  l_designs = list(
    trial = list(
      label = paste("Study Design 1: Randomized trial allopurinol",
                    "dose-escalation vs placebo"),
      v_params = c("p_allo_success_de", "p_hyper_D", "p_die_hyper_D",
                   "t_max_fail", "p_allo_ae", "p_stop_low", "p_stop_med",
                   "p_stop_hi", "p_flare_uncon", "p_flare",
                   "p_flare_uncon_off", "p_sto_ae_allo"),
      n_samp = seq(0, 5000, by = 5),
      # Costs in million $
      l_cost = list(c_fixed = 8.740032, c_per_patient = 0.008438,
                    # From Jutkowitz et al. (2014), doi:10.7326/M14-0227
                    c_delta = 0.001298, q_delta = -0.867,
                    trial = TRUE, n_arms = 2)
    ),
    observational = list(
      label = paste("Study Design 2: Observational study evaluating health",
                    "utilities"),
      v_params = c("u_disutility_delta", "u_disutility_off", "u_flare",
                   "u_flare_ae", "u_hyper"),
      n_samp = seq(0, 12000, by = 5),
      l_cost = list(c_fixed = 0.05, c_per_patient = 0.0005, trial = FALSE)
    )
  )
)

v_params_psa <- setdiff(names(df_gout_psa),
                        c("ITERATION", grep("^STRATEGY", names(df_gout_psa),
                                            value = TRUE)))
stopifnot(identical(names(v_n0_gout), v_params_psa))

save(df_gout_psa, file = "data/df_gout_psa.rda", compress = "xz")
save(v_n0_gout, file = "data/v_n0_gout.rda", compress = "xz")
save(l_params_voi, file = "data/l_params_voi.rda", compress = "xz")
