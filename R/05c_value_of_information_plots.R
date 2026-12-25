#' Plot population EVPPI by study design
#'
#' @param df_evppi Data frame with columns `wtp` ($ per QALY), `evppi`
#'   (population EVPPI, million $) and `design` (label of the study design; a
#'   factor sets the order of colors and markers).
#' @param d_rate,n_years Annual discount rate and decision lifetime (years)
#'   used to compute the population, shown on the plot.
#' @param txtsize Base text size.
#'
#' @return A ggplot object.
#' @examples
#' df_evppi <- data.frame(wtp = c(5e4, 6e4), evppi = c(160, 500), design = "A")
#' plot_evppi(df_evppi, d_rate = 0.03, n_years = 5)
#' @export
plot_evppi <- function(df_evppi, d_rate, n_years, txtsize = 16) {
  n_designs <- length(unique(df_evppi$design))
  ggplot(df_evppi, aes(x = .data$wtp / 1000, y = .data$evppi,
                       color = .data$design, shape = .data$design)) +
    annotate_voi(d_rate, n_years, x = 0.05, txtsize = txtsize) +
    ggplot2::geom_point() +
    ggplot2::geom_line() +
    # Colors and open markers of the published figure, made before R 4.0.0
    ggplot2::scale_color_manual(
      values = unname(grDevices::palette.colors(n_designs, "R3"))
    ) +
    ggplot2::scale_shape_manual(values = seq_len(n_designs)) +
    ggplot2::scale_x_continuous(breaks = pretty_breaks(12)) +
    ggplot2::scale_y_continuous(breaks = pretty_breaks(6),
                                labels = scales::comma) +
    ggplot2::labs(x = "Willingness to pay (Thousand $/QALY)",
                  y = "Population EVPPI (Million $)",
                  color = "Data collection study design",
                  shape = "Data collection study design") +
    ggplot2::theme_bw(base_size = txtsize) +
    ggplot2::theme(legend.position = "bottom")
}

#' Plot the curve of optimal sample size (COSS)
#'
#' `plot_coss()` shows the optimal sample size of each study design,
#' `plot_coss_enbs()` adds the expected net benefit of sampling (ENBS) at the
#' optimal sample size, and `plot_coss_cost()` compares cost scenarios of one
#' design.
#'
#' @inheritSection calc_evsi_linear Meaning of the sample size
#'
#' @param df_coss Data frame with the columns of [calc_coss()], plus `design`
#'   (label of the study design; a factor sets the order of colors and markers)
#'   or, for `plot_coss_cost()`, `cost` (an ordered
#'   factor with the low, base-case and high cost scenarios).
#' @inheritParams plot_evppi
#'
#' @return A ggplot object.
#' @examples
#' df_coss <- data.frame(wtp = c(5e4, 6e4), n_star = c(90, 130),
#'                       enbs = c(140, 468), design = "A")
#' plot_coss(df_coss, d_rate = 0.03, n_years = 5)
#' plot_coss_enbs(df_coss)
#' @export
plot_coss <- function(df_coss, d_rate, n_years, txtsize = 16) {
  ggplot(df_coss, aes(x = .data$wtp / 1000, y = .data$n_star,
                      color = .data$design, shape = .data$design)) +
    annotate_voi(d_rate, n_years, x = 0.1, txtsize = txtsize) +
    ggplot2::geom_point() +
    ggplot2::geom_line() +
    ggplot2::scale_color_hue("Data collection study design", l = 50) +
    ggplot2::scale_shape_discrete("Data collection study design") +
    ggplot2::scale_x_continuous(breaks = pretty_breaks(12)) +
    ggplot2::scale_y_continuous(breaks = pretty_breaks(6),
                                labels = scales::comma) +
    ggplot2::labs(x = "Willingness to pay (Thousand $/QALY)",
                  y = "Optimal Sample Size (n*)") +
    ggplot2::theme_bw(base_size = txtsize) +
    ggplot2::theme(legend.position = "bottom")
}

#' @rdname plot_coss
#' @export
plot_coss_enbs <- function(df_coss, txtsize = 16) {
  v_labels <- c(enbs   = "Expected Net Benefit of Sampling ($ Millions)",
                n_star = "Optimal Sample Size (n*)")
  df_plot <- rbind(
    data.frame(df_coss[c("wtp", "design")], outcome = "enbs",
               value = df_coss$enbs),
    data.frame(df_coss[c("wtp", "design")], outcome = "n_star",
               value = df_coss$n_star)
  )
  ggplot(df_plot, aes(x = .data$wtp / 1000, y = .data$value,
                      color = .data$design, shape = .data$design)) +
    ggplot2::facet_wrap("outcome", scales = "free_y", ncol = 1,
                        labeller = ggplot2::as_labeller(v_labels),
                        strip.position = "left") +
    ggplot2::geom_point() +
    ggplot2::geom_line() +
    ggplot2::scale_color_hue("Data collection study design", l = 50) +
    ggplot2::scale_shape_discrete("Data collection study design") +
    ggplot2::scale_x_continuous(breaks = pretty_breaks(12)) +
    ggplot2::scale_y_continuous(breaks = pretty_breaks(10),
                                labels = scales::comma) +
    ggplot2::labs(x = "Willingness to pay (Thousand $/QALY)", y = NULL) +
    ggplot2::theme_bw(base_size = txtsize) +
    ggplot2::theme(legend.position  = "bottom",
                   strip.background = ggplot2::element_blank(),
                   strip.placement  = "outside")
}

#' @rdname plot_coss
#' @export
plot_coss_cost <- function(df_coss, d_rate, n_years, txtsize = 16) {
  stopifnot(is.factor(df_coss$cost), nlevels(df_coss$cost) == 3)
  ggplot(df_coss, aes(x = .data$wtp / 1000, y = .data$n_star,
                      shape = .data$cost, linetype = .data$cost)) +
    annotate_voi(d_rate, n_years, x = 0.01, txtsize = txtsize) +
    # Points only for the base case, the second level
    ggplot2::geom_point(color = "#CB4D42", size = 2.5, na.rm = TRUE) +
    ggplot2::geom_line(color = "#CB4D42", linewidth = 1.1) +
    ggplot2::scale_linetype_manual("Cost per patient", values = c(3, 1, 2)) +
    ggplot2::scale_shape_manual("Cost per patient", values = c(NA, 16, NA)) +
    ggplot2::scale_x_continuous(breaks = pretty_breaks(10)) +
    ggplot2::scale_y_continuous(breaks = pretty_breaks(25),
                                labels = scales::comma) +
    ggplot2::labs(x = "Willingness to pay (Thousand $/QALY)",
                  y = "Optimal Sample Size (n*)") +
    ggplot2::theme_bw(base_size = txtsize) +
    ggplot2::theme(legend.position        = "inside",
                   legend.position.inside = c(0.1, 0.5))
}

# Internal helpers ------------------------------------------------------------

pretty_breaks <- function(n) function(v_limits) pretty(v_limits, n)

# Text with the discount rate and decision lifetime; x and y are fractions of
# the plot panel
annotate_voi <- function(d_rate, n_years, x, y = 0.9, txtsize = 16) {
  ggplot2::annotation_custom(
    grid::textGrob(paste0("Discount factor: ", d_rate, "\n",
                          "Technology Life Time: ", n_years, " years"),
                   x = x, y = y, hjust = 0,
                   gp = grid::gpar(col = "black", fontsize = txtsize - 2,
                                   fontface = "italic"))
  )
}
