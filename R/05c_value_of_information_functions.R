#' EVSI with a linear metamodel and the Gaussian approximation
#'
#' Computes the expected value of sample information (EVSI) per person for a
#' study that informs one or more parameters, from a single probabilistic
#' sensitivity analysis (PSA).
#'
#' @details
#' The net monetary benefit (NMB) of each strategy is regressed on the
#' parameters of interest with a linear model without interactions, as in
#' Jutkowitz et al. (2019). Each parameter is then shrunk toward its mean by
#' \eqn{\sqrt{n / (n + n_0)}}, the Gaussian approximation of Jalal and
#' Alarid-Escudero (2018). The EVSI is the mean, over PSA samples, of the
#' highest predicted gain over the strategy that is optimal with current
#' information. It is 0 when `n_samp` is 0, and equals the EVPPI of the same
#' linear metamodel when `n_samp` is `Inf`.
#'
#' [dampack::calc_evsi()] uses the same approximation with a spline metamodel,
#' so its results differ.
#'
#' @section Meaning of the sample size:
#' Whether `n_samp` is the sample size **per arm or in total** is awaiting
#' confirmation from the authors. This function applies `n_samp` to every
#' parameter in `v_params`. For a two-arm trial, [calc_research_cost()]
#' charges the cost of two patients for each unit of `n_samp`, which treats it
#' as the sample size per arm, while the paper describes the optimal sample
#' size as the total. Results are not labeled as either.
#'
#' @param psa Object of class `psa`; see [dampack::make_psa_obj()].
#' @param v_wtp Willingness-to-pay (WTP) thresholds ($ per QALY).
#' @param v_params Names of the parameters that the study informs.
#' @param v_n0 Named vector of effective prior sample sizes, matched to
#'   `v_params` by name; see [match_n0()].
#' @param n_samp Sample sizes of the study. Whether they are per arm or in
#'   total is awaiting confirmation; see the section below.
#' @param n_chunk Number of sample sizes to compute at once. It affects only
#'   memory use and speed.
#'
#' @return Matrix with the EVSI per person ($), with one row per `n_samp` and
#'   one column per `v_wtp`.
#' @references
#' Jalal H, Alarid-Escudero F (2018). A Gaussian Approximation Approach for
#' Value of Information Analysis. *Medical Decision Making*, 38(2), 174-188.
#' \doi{10.1177/0272989X17715627}
#'
#' Jutkowitz E, Alarid-Escudero F, Kuntz KM, Jalal H (2019). The Curve of
#' Optimal Sample Size (COSS): A Graphical Representation of the Optimal
#' Sample Size from a Value of Information Analysis. *PharmacoEconomics*,
#' 37(7), 871-877. \doi{10.1007/s40273-019-00770-z}
#' @examples
#' calc_evsi_linear(psa      = generate_psa_gout(),
#'                  v_wtp    = c(50000, 60000),
#'                  v_params = c("u_flare", "u_disutility_delta"),
#'                  v_n0     = v_n0_gout,
#'                  n_samp   = c(0, 100, 1000))
#' @export
calc_evsi_linear <- function(psa, v_wtp, v_params, v_n0, n_samp,
                             n_chunk = 25) {
  check_n_samp(n_samp)
  v_unknown <- setdiff(v_params, names(psa$parameters))
  if (length(v_params) == 0 || length(v_unknown) > 0) {
    stop("`v_params` must name parameters in the PSA. Not found: ",
         paste(v_unknown, collapse = ", "), call. = FALSE)
  }
  v_n0 <- match_n0(v_n0, v_params)

  # NMB is linear in WTP, so one regression of costs and one of effects give
  # the metamodel at every WTP. drop = FALSE keeps a matrix with one parameter.
  m_c <- as.matrix(psa$cost)
  m_e <- as.matrix(psa$effectiveness)
  m_x <- as.matrix(psa$parameters[, v_params, drop = FALSE])
  m_x <- sweep(m_x, 2, colMeans(m_x))
  qr_x <- qr(cbind(1, m_x))
  if (qr_x$rank < ncol(m_x) + 1) {
    stop("Parameters in `v_params` are constant or linearly dependent.",
         call. = FALSE)
  }
  m_beta_c <- qr.coef(qr_x, m_c)[-1, , drop = FALSE]
  m_beta_e <- qr.coef(qr_x, m_e)[-1, , drop = FALSE]
  v_mean_c <- colMeans(m_c)
  v_mean_e <- colMeans(m_e)

  # sqrt(n / (n + n0)), written so that n = 0 gives 0 and n = Inf gives 1
  m_shrink <- sqrt(1 / (1 + outer(v_n0, n_samp, "/")))
  l_chunks <- split(seq_along(n_samp), (seq_along(n_samp) - 1) %/% n_chunk)

  m_evsi <- matrix(0, nrow = length(n_samp), ncol = length(v_wtp),
                   dimnames = list(format_dim(n_samp), format_dim(v_wtp)))
  for (j in seq_along(v_wtp)) {
    v_mean_nmb <- v_wtp[j] * v_mean_e - v_mean_c
    i_opt <- which.max(v_mean_nmb)
    # Gain of each strategy over the current optimal one, which has a gain of 0
    v_mean_gain <- v_mean_nmb - v_mean_nmb[i_opt]
    m_beta_nmb  <- v_wtp[j] * m_beta_e - m_beta_c
    m_beta_gain <- m_beta_nmb - m_beta_nmb[, i_opt]
    for (v_i in l_chunks) {
      m_max <- matrix(0, nrow = nrow(m_x), ncol = length(v_i))
      for (s in seq_along(v_mean_nmb)[-i_opt]) {
        m_max <- pmax(m_max, v_mean_gain[s] +
                        m_x %*% (m_beta_gain[, s] *
                                   m_shrink[, v_i, drop = FALSE]))
      }
      m_evsi[v_i, j] <- colMeans(m_max)
    }
  }
  m_evsi
}

#' Cost of a research study
#'
#' Computes the cost of a study for each sample size and willingness-to-pay
#' (WTP) threshold.
#'
#' @details
#' For a trial, the cost is
#' `c_fixed + n_arms * n_samp * c_per_patient + n_samp * loss`, where `loss` is
#' the absolute incremental net benefit between arms, which patients in the
#' inferior arm forgo. For other designs it is
#' `c_fixed + n_samp * c_per_patient`.
#'
#' A sample size of 0 means that no study is done, so it costs nothing and its
#' ENBS is 0. Jutkowitz et al. (2019) charged the fixed cost at a sample size
#' of 0; set `charge_no_study = TRUE` to reproduce the published results.
#'
#' @inheritSection calc_evsi_linear Meaning of the sample size
#'
#' @inheritParams calc_evsi_linear
#' @param c_fixed Fixed cost of the study (million $).
#' @param c_per_patient Cost per patient (million $).
#' @param c_delta,q_delta Incremental cost (million $) and QALYs between the
#'   trial arms. Not used when `trial` is `FALSE`.
#' @param trial `TRUE` for a clinical trial, `FALSE` for a study in which no
#'   patient is assigned to an inferior arm.
#' @param n_arms Number of trial arms.
#' @param charge_no_study If `TRUE`, charges the fixed cost at a sample size of
#'   0, as in Jutkowitz et al. (2019).
#'
#' @return Matrix with the cost of the study (million $), with one row per
#'   `n_samp` and one column per `v_wtp`.
#' @examples
#' calc_research_cost(n_samp = c(0, 100), v_wtp = c(50000, 100000),
#'                    c_fixed = 0.05, c_per_patient = 0.0005, trial = FALSE)
#' @export
calc_research_cost <- function(n_samp, v_wtp, c_fixed = 0, c_per_patient,
                               c_delta = 0, q_delta = 0, trial = TRUE,
                               n_arms = 2, charge_no_study = FALSE) {
  check_n_samp(n_samp)
  if (trial) {
    # WTP in million $ per QALY, to match the units of the costs
    v_loss <- abs(q_delta * (v_wtp / 1e6) - c_delta)
    m_cost <- c_fixed + n_arms * n_samp * c_per_patient +
      outer(n_samp, v_loss)
  } else {
    m_cost <- outer(c_fixed + n_samp * c_per_patient, rep(1, length(v_wtp)))
  }
  if (!charge_no_study) {
    m_cost[n_samp == 0, ] <- 0
  }
  dimnames(m_cost) <- list(format_dim(n_samp), format_dim(v_wtp))
  m_cost
}

#' Expected net benefit of sampling (ENBS)
#'
#' Computes the population EVSI minus the cost of the study.
#'
#' @param m_evsi EVSI per person ($), from [calc_evsi_linear()].
#' @param m_cost Cost of the study (million $), from [calc_research_cost()].
#'   Its row and column names must be the sample sizes and WTP values of
#'   `m_evsi`, in the same order; otherwise the function stops.
#' @param n_pop Population that benefits from the decision (millions); see
#'   [calc_total_pop()].
#'
#' @return Matrix with the ENBS (million $), with one row per sample size and
#'   one column per WTP.
#' @examples
#' m_evsi <- calc_evsi_linear(generate_psa_gout(), 50000, "u_flare",
#'                            v_n0_gout, c(0, 500))
#' m_cost <- calc_research_cost(c(0, 500), 50000, c_per_patient = 0.0005,
#'                              trial = FALSE)
#' calc_enbs(m_evsi, m_cost, n_pop = 2.76)
#' @export
calc_enbs <- function(m_evsi, m_cost, n_pop) {
  check_same_dim(m_evsi, m_cost, 1, "sample sizes")
  check_same_dim(m_evsi, m_cost, 2, "WTP values")
  n_pop * m_evsi - m_cost
}

#' Curve of optimal sample size (COSS)
#'
#' Finds the sample size with the highest expected net benefit of sampling
#' (ENBS) at each willingness-to-pay (WTP) threshold.
#'
#' @inheritSection calc_evsi_linear Meaning of the sample size
#'
#' @param m_enbs ENBS (million $), from [calc_enbs()].
#'
#' @return Data frame with one row per WTP and columns:
#' \describe{
#'   \item{wtp}{WTP threshold ($ per QALY).}
#'   \item{n_star}{Optimal sample size: the smallest one with the highest
#'     ENBS.}
#'   \item{enbs}{ENBS at `n_star` (million $).}
#' }
#' @examples
#' m_enbs <- matrix(c(0, 2, 1, 0, -1, -2), nrow = 3,
#'                  dimnames = list(c(0, 50, 100), c(50000, 100000)))
#' calc_coss(m_enbs)
#' @export
calc_coss <- function(m_enbs) {
  if (!is.matrix(m_enbs) || is.null(rownames(m_enbs)) ||
        is.null(colnames(m_enbs)) || anyNA(m_enbs)) {
    stop("`m_enbs` must be a matrix without missing values, with sample ",
         "sizes as row names and WTP values as column names.", call. = FALSE)
  }
  v_i <- apply(m_enbs, 2, which.max)
  data.frame(wtp    = as.numeric(colnames(m_enbs)),
             n_star = as.numeric(rownames(m_enbs))[v_i],
             enbs   = m_enbs[cbind(v_i, seq_len(ncol(m_enbs)))])
}

# Internal helpers ------------------------------------------------------------

# Dimension names that keep 15 digits and avoid "1e+05"
format_dim <- function(x) sprintf("%.15g", x)

check_n_samp <- function(n_samp) {
  if (!is.numeric(n_samp) || length(n_samp) == 0 || anyNA(n_samp) ||
        any(n_samp < 0)) {
    stop("`n_samp` must be zero or positive.", call. = FALSE)
  }
}

check_same_dim <- function(m_evsi, m_cost, i_dim, what) {
  v_evsi <- dimnames(m_evsi)[[i_dim]]
  v_cost <- dimnames(m_cost)[[i_dim]]
  if (is.null(v_evsi) || is.null(v_cost)) {
    stop("`m_evsi` and `m_cost` must be matrices with ", what, " as ",
         c("row", "column")[i_dim], " names.", call. = FALSE)
  }
  if (!identical(as.numeric(v_evsi), as.numeric(v_cost))) {
    stop("The ", what, " of `m_cost` do not match those of `m_evsi`.",
         call. = FALSE)
  }
}
