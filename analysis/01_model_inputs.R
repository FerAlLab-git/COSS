################################################################################
# 01_model_inputs.R: tables of the inputs of the value of information analysis.
#
# The inputs are the datasets df_gout_psa, v_n0_gout and l_params_voi, which
# data-raw/make_data.R creates.
#
# Writes: tables/01_voi_inputs.csv, tables/01_effective_sample_sizes.csv
################################################################################

devtools::load_all(".", quiet = TRUE)

#### Population ####
n_pop <- calc_total_pop(n_prev  = l_params_voi$n_prev,
                        n_incid = l_params_voi$n_incid,
                        n_years = l_params_voi$n_years,
                        d_rate  = l_params_voi$d_rate)

#### Table of inputs ####
l_cost_trial <- l_params_voi$l_designs$trial$l_cost
l_cost_obs   <- l_params_voi$l_designs$observational$l_cost

df_inputs <- data.frame(
  input = c("Annual discount rate", "Decision lifetime", "Prevalent cases",
            "Incident cases per year", "Total population, discounted",
            "Trial: fixed cost", "Trial: cost per patient",
            "Trial: incremental cost between arms",
            "Trial: incremental QALYs between arms",
            "Observational study: fixed cost",
            "Observational study: cost per patient"),
  value = c(l_params_voi$d_rate, l_params_voi$n_years, l_params_voi$n_prev,
            l_params_voi$n_incid, n_pop, l_cost_trial$c_fixed,
            l_cost_trial$c_per_patient, l_cost_trial$c_delta,
            l_cost_trial$q_delta, l_cost_obs$c_fixed,
            l_cost_obs$c_per_patient),
  unit = c("proportion", "years", rep("million people", 3),
           rep("million $", 3), "QALYs", rep("million $", 2))
)
write.csv(df_inputs, "tables/01_voi_inputs.csv", row.names = FALSE)

#### Effective prior sample sizes, and the design that informs each one ####
df_n0 <- data.frame(parameter = names(v_n0_gout), n0 = unname(v_n0_gout),
                    design = NA_character_)
for (design in names(l_params_voi$l_designs)) {
  v_params <- l_params_voi$l_designs[[design]]$v_params
  df_n0$design[df_n0$parameter %in% v_params] <- design
}
write.csv(df_n0, "tables/01_effective_sample_sizes.csv", row.names = FALSE)
