#' coss: Curve of Optimal Sample Size
#'
#' Computes the optimal sample size of a study over a range of
#' willingness-to-pay (WTP) thresholds, and reproduces the gout example of
#' Jutkowitz et al. (2019).
#'
#' The steps are:
#' 1. [calc_evsi_linear()]: expected value of sample information (EVSI).
#' 2. [calc_research_cost()]: cost of the study.
#' 3. [calc_enbs()]: expected net benefit of sampling (ENBS).
#' 4. [calc_coss()]: optimal sample size at each WTP.
#' 5. [plot_coss()]: the curve.
#'
#' The expected value of perfect information (EVPI) and of partial perfect
#' information (EVPPI) come from [dampack::calc_evpi()] and
#' [dampack::calc_evppi()].
#'
#' @references
#' Jutkowitz E, Alarid-Escudero F, Kuntz KM, Jalal H (2019). The Curve of
#' Optimal Sample Size (COSS): A Graphical Representation of the Optimal
#' Sample Size from a Value of Information Analysis. *PharmacoEconomics*,
#' 37(7), 871-877. \doi{10.1007/s40273-019-00770-z}
#'
#' @importFrom dampack make_psa_obj
#' @importFrom ggplot2 .data aes ggplot
#' @keywords internal
"_PACKAGE"
