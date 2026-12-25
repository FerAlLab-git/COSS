test_that("total population matches the baseline and a hand calculation", {
  expect_lt(abs(n_pop - l_base$tot_pop), 1e-12)
  expect_equal(calc_total_pop(10, 2, 2, 0.1), 10 + 2 / 1.1 + 2 / 1.21)
  expect_equal(calc_total_pop(10, 2, 3), 16)
  expect_equal(calc_total_pop(10, 2, 0, 0.1), 10)
})

test_that("n0 is matched by name, whatever the order", {
  v_params <- c("u_hyper", "p_allo_success_de", "t_max_fail")
  expect_equal(match_n0(v_n0_gout, v_params),
               c(u_hyper = 898, p_allo_success_de = 64, t_max_fail = 2))
  expect_equal(match_n0(rev(v_n0_gout), v_params),
               match_n0(v_n0_gout, v_params))
})

test_that("missing, repeated, unnamed or invalid n0 values are errors", {
  expect_error(match_n0(v_n0_gout, c("u_hyper", "p_stop_ae_allo")),
               "no value for: p_stop_ae_allo")
  expect_error(match_n0(unname(v_n0_gout), "u_hyper"), "named vector")
  expect_error(match_n0(c(a = 1, a = 2), "a"), "more than one value")
  expect_error(match_n0(c(a = 0), "a"), "positive")
  expect_error(match_n0(c(a = NA_real_), "a"), "positive")
})

test_that("the PSA object has the right columns for each strategy", {
  psa <- generate_psa_gout()
  expect_equal(psa$strategies, l_params_voi$v_names_str)
  expect_equal(psa$cost[["Allopurinol only dose-escalation"]],
               df_gout_psa$STRATEGY_4_COST)
  expect_equal(psa$effectiveness[[2]], df_gout_psa$STRATEGY_2_EFF)
  expect_equal(psa$parnames, names(v_n0_gout))
})
