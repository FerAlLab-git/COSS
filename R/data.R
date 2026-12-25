#' PSA dataset of the gout example
#'
#' Probabilistic sensitivity analysis (PSA) of three urate-lowering strategies
#' for the management of gout, used in Jutkowitz et al. (2019).
#'
#' Definitions marked TODO are pending the data dictionary in the supplement of
#' the paper (eTable 1).
#'
#' @format A data frame with 10,000 rows (PSA samples) and 24 columns:
#' \describe{
#'   \item{ITERATION}{PSA sample.}
#'   \item{STRATEGY_1_COST, STRATEGY_1_EFF}{Cost (2013 US$) and QALYs of
#'     allopurinol-febuxostat sequential therapy, dose-escalation.}
#'   \item{STRATEGY_2_COST, STRATEGY_2_EFF}{Cost (2013 US$) and QALYs of
#'     febuxostat-allopurinol sequential therapy, dose-escalation.}
#'   \item{STRATEGY_4_COST, STRATEGY_4_EFF}{Cost (2013 US$) and QALYs of
#'     allopurinol only, dose-escalation.}
#'   \item{u_disutility_delta}{TODO.}
#'   \item{t_max_fail}{TODO.}
#'   \item{p_allo_success_de}{TODO.}
#'   \item{u_disutility_off}{TODO.}
#'   \item{p_hyper_D}{TODO.}
#'   \item{p_die_hyper_D}{TODO.}
#'   \item{p_allo_ae}{TODO.}
#'   \item{p_flare}{TODO.}
#'   \item{p_flare_uncon}{TODO.}
#'   \item{p_flare_uncon_off}{TODO.}
#'   \item{p_stop_low}{TODO.}
#'   \item{p_stop_med}{TODO.}
#'   \item{p_stop_hi}{TODO.}
#'   \item{p_sto_ae_allo}{TODO. The original script calls it `p_stop_ae_allo`
#'     in a comment.}
#'   \item{u_flare}{TODO.}
#'   \item{u_flare_ae}{TODO.}
#'   \item{u_hyper}{TODO.}
#' }
#' @source Jutkowitz E, Alarid-Escudero F, Kuntz KM, Jalal H (2019). The Curve
#'   of Optimal Sample Size (COSS): A Graphical Representation of the Optimal
#'   Sample Size from a Value of Information Analysis. *PharmacoEconomics*,
#'   37(7), 871-877. \doi{10.1007/s40273-019-00770-z}
"df_gout_psa"

#' Effective prior sample sizes of the gout parameters
#'
#' Number of observations that the current information about each parameter is
#' worth, used by [calc_evsi_linear()].
#'
#' TODO: source of each value, pending the supplement of the paper.
#'
#' @format Named numeric vector with one value for each of the 17 parameters
#'   in [df_gout_psa].
#' @source Original script of Jutkowitz et al. (2019).
#'   \doi{10.1007/s40273-019-00770-z}
"v_n0_gout"

#' Inputs of the value of information analysis of the gout example
#'
#' TODO: sources of the epidemiological and cost inputs, pending the supplement
#' of the paper (eTable 2).
#'
#' @format A list with:
#' \describe{
#'   \item{v_names_str}{Strategy names.}
#'   \item{v_wtp}{Willingness-to-pay thresholds ($ per QALY).}
#'   \item{d_rate}{Annual discount rate.}
#'   \item{n_years}{Decision lifetime (years).}
#'   \item{n_prev, n_incid}{Prevalent cases, and incident cases per year, that
#'     could benefit from the decision (millions).}
#'   \item{p_cost_change}{Proportional change in the cost per patient in the
#'     sensitivity analysis.}
#'   \item{l_designs}{List with the two study designs, `trial` and
#'     `observational`. Each has a `label`; `v_params`, the parameters it
#'     informs; `n_samp`, the sample sizes to evaluate; and `l_cost`, the
#'     arguments of [calc_research_cost()] (million $).}
#' }
#' @source Original script of Jutkowitz et al. (2019).
#'   \doi{10.1007/s40273-019-00770-z}. The incremental cost and QALYs of the
#'   trial come from Jutkowitz E, Choi HK, Pizzi LT, Kuntz KM (2014),
#'   Cost-effectiveness of allopurinol and febuxostat for the management of
#'   gout. *Annals of Internal Medicine*, 161(9), 617-626.
#'   \doi{10.7326/M14-0227}
"l_params_voi"
