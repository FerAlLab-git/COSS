#' Total population that benefits from the decision
#'
#' Adds the present number of prevalent cases to the discounted number of
#' incident cases in each following year of the decision lifetime.
#'
#' @param n_prev Number of prevalent cases today.
#' @param n_incid Number of incident cases per year.
#' @param n_years Decision lifetime, in years. Incident cases are counted at
#'   the end of years 1 to `n_years`.
#' @param d_rate Annual discount rate.
#'
#' @return Total population, in the units of `n_prev` and `n_incid`.
#' @examples
#' calc_total_pop(n_prev = 2.49, n_incid = 0.0597, n_years = 5, d_rate = 0.03)
#' @export
calc_total_pop <- function(n_prev, n_incid, n_years, d_rate = 0) {
  stopifnot(length(n_years) == 1, n_years >= 0, n_years == round(n_years))
  v_time <- 0:n_years
  v_n_cases <- c(n_prev, rep(n_incid, n_years))
  sum(v_n_cases / (1 + d_rate)^v_time)
}

#' PSA object for the gout example
#'
#' Builds the `psa` object that dampack and [calc_evsi_linear()] use.
#'
#' @param df_psa Data frame with the columns of [df_gout_psa].
#' @param v_names_str Strategy names, in the order of the cost and
#'   effectiveness columns (`STRATEGY_1`, `STRATEGY_2`, `STRATEGY_4`).
#'
#' @return An object of class `psa`; see [dampack::make_psa_obj()].
#' @examples
#' psa_gout <- generate_psa_gout()
#' psa_gout$strategies
#' @export
generate_psa_gout <- function(df_psa = coss::df_gout_psa,
                              v_names_str = coss::l_params_voi$v_names_str) {
  v_cols_str <- c("STRATEGY_1", "STRATEGY_2", "STRATEGY_4")
  v_cols_c <- paste0(v_cols_str, "_COST")
  v_cols_e <- paste0(v_cols_str, "_EFF")
  v_cols_params <- setdiff(names(df_psa), c("ITERATION", v_cols_c, v_cols_e))
  make_psa_obj(cost          = df_psa[, v_cols_c],
               effectiveness = df_psa[, v_cols_e],
               parameters    = df_psa[, v_cols_params],
               strategies    = v_names_str)
}

#' Match effective prior sample sizes to parameters by name
#'
#' @param v_n0 Named vector of effective prior sample sizes.
#' @param v_params Names of the parameters that need one.
#'
#' @return The values of `v_n0` for `v_params`, in that order. Stops with an
#'   error if any parameter has no value, or if a value is not positive.
#' @examples
#' match_n0(v_n0_gout, c("u_flare", "p_flare"))
#' @export
match_n0 <- function(v_n0, v_params) {
  if (is.null(names(v_n0))) {
    stop("`v_n0` must be a named vector, with one name per parameter.",
         call. = FALSE)
  }
  v_missing <- setdiff(v_params, names(v_n0))
  if (length(v_missing) > 0) {
    stop("`v_n0` has no value for: ", paste(v_missing, collapse = ", "),
         call. = FALSE)
  }
  v_repeated <- intersect(v_params, names(v_n0)[duplicated(names(v_n0))])
  if (length(v_repeated) > 0) {
    stop("`v_n0` has more than one value for: ",
         paste(v_repeated, collapse = ", "), call. = FALSE)
  }
  v_out <- v_n0[v_params]
  if (!is.numeric(v_out) || anyNA(v_out) || any(v_out <= 0)) {
    stop("Values in `v_n0` must be positive numbers.", call. = FALSE)
  }
  v_out
}
