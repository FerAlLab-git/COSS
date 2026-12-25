################################################################################
# 05c_value_of_information.R: value of information analysis and COSS.
#
# Writes:
#   output/05c_value_of_information.rds   EVSI and ENBS at every sample size
#   tables/05c_evppi.csv                  population EVPI and EVPPI
#   tables/05c_coss.csv                   optimal sample size (n*) and its ENBS
#   figs/                                 Figures 1-2 and eFigures 1-4
#
# Whether n* is per arm or in total for the trial is awaiting confirmation; see
# "Meaning of the sample size" in ?calc_coss.
################################################################################

devtools::load_all(".", quiet = TRUE)
library(ggplot2)

#### Inputs ####
psa       <- generate_psa_gout()
v_wtp     <- l_params_voi$v_wtp
d_rate    <- l_params_voi$d_rate
n_years   <- l_params_voi$n_years
l_designs <- l_params_voi$l_designs
n_pop <- calc_total_pop(n_prev  = l_params_voi$n_prev,
                        n_incid = l_params_voi$n_incid,
                        n_years = n_years, d_rate = d_rate)

# Labels in the order of the published legends, which sets colors and markers
v_labels_design <- c(l_designs$observational$label, l_designs$trial$label)

save_fig <- function(plot, name, ...) {
  ggsave(file.path("figs", name), plot, width = 15, height = 11, dpi = 300, ...)
}

#### eFigure 1: CEAC and CEAF ####
df_ceac <- dampack::ceac(psa, v_wtp)
# Strategies in the order of the published legend, which sets the colors
df_ceac$Strategy <- factor(as.character(df_ceac$Strategy),
                           levels = psa$strategies[c(3, 1, 2)])
df_ceac <- df_ceac[order(df_ceac$WTP, df_ceac$Strategy), ]
gg_ceaf <- plot(df_ceac, n_x_ticks = 12, txtsize = 16, col = "full") +
  guides(color = guide_legend(ncol = 1)) +
  theme(legend.position = "bottom")
save_fig(gg_ceaf, "eFig1_CEAF.jpg")

#### eFigure 2: population EVPI ####
df_evpi <- dampack::calc_evpi(psa, v_wtp, pop = n_pop)
gg_evpi <- plot(df_evpi, txtsize = 16) +
  ylab("Population EVPI (Million $)") +
  annotate_voi(d_rate, n_years, x = 0.05)
save_fig(gg_evpi, "eFig2_popEVPI.jpg")

#### eFigure 3: population EVPPI by study design ####
# A polynomial of degree 1 is the linear metamodel of the paper
l_evppi <- lapply(l_designs, function(l_design) {
  df <- dampack::calc_evppi(psa, v_wtp, params = l_design$v_params,
                            outcome = "nmb", type = "poly", poly.order = 1,
                            pop = n_pop, progress = FALSE)$df_evppi
  data.frame(wtp = df$WTP, evppi = df$EVPPI, design = l_design$label)
})
df_evppi <- do.call(rbind, unname(l_evppi))
df_evppi$design <- factor(df_evppi$design, levels = v_labels_design)
save_fig(plot_evppi(df_evppi, d_rate, n_years), "eFig3_popEVPPI.jpg")

#### EVSI, once per study design ####
l_evsi <- lapply(l_designs, function(l_design) {
  calc_evsi_linear(psa, v_wtp, v_params = l_design$v_params,
                   v_n0 = v_n0_gout, n_samp = l_design$n_samp)
})

#### ENBS and optimal sample size by cost scenario ####
# The paper varies the cost per patient only for the trial
p_change <- l_params_voi$p_cost_change
df_scenarios <- data.frame(
  design = c("trial", "trial", "trial", "observational"),
  cost   = c("low", "base", "high", "base"),
  mult   = c(1 - p_change, 1, 1 + p_change, 1)
)
l_enbs <- Map(function(design, mult) {
  l_cost <- l_designs[[design]]$l_cost
  l_cost$c_per_patient <- l_cost$c_per_patient * mult
  m_cost <- do.call(calc_research_cost,
                    c(list(n_samp = l_designs[[design]]$n_samp,
                           v_wtp = v_wtp), l_cost))
  calc_enbs(l_evsi[[design]], m_cost, n_pop)
}, df_scenarios$design, df_scenarios$mult)
names(l_enbs) <- paste(df_scenarios$design, df_scenarios$cost, sep = "_")

df_coss <- do.call(rbind, lapply(seq_along(l_enbs), function(i) {
  data.frame(design = l_designs[[df_scenarios$design[i]]]$label,
             cost = df_scenarios$cost[i], calc_coss(l_enbs[[i]]))
}))
df_coss$design <- factor(df_coss$design, levels = v_labels_design)
df_coss_base <- df_coss[df_coss$cost == "base", ]

#### Figure 1 and eFigure 4: COSS, and ENBS at n* ####
save_fig(plot_coss(df_coss_base, d_rate, n_years), "Fig1_COSS.tiff",
         compression = "zip")
save_fig(plot_coss_enbs(df_coss_base), "eFig4_COSS_ENBS.jpg")

#### Figure 2: COSS of the trial by cost per patient ####
df_coss_cost <- df_coss[df_coss$design == l_designs$trial$label, ]
df_coss_cost$cost <- factor(df_coss_cost$cost,
                            levels = c("low", "base", "high"),
                            labels = c("Low (-50%)", "Base case ($8,500)",
                                       "High (+50%)"))
save_fig(plot_coss_cost(df_coss_cost, d_rate, n_years), "Fig2_COSS_SA.jpg")

#### Save results ####
saveRDS(list(n_pop = n_pop, l_evsi = l_evsi, l_enbs = l_enbs),
        "output/05c_value_of_information.rds")
df_evppi_wide <- data.frame(wtp = v_wtp, evpi = df_evpi$EVPI,
                            evppi_trial = l_evppi$trial$evppi,
                            evppi_observational = l_evppi$observational$evppi)
write.csv(df_evppi_wide, "tables/05c_evppi.csv", row.names = FALSE)
write.csv(df_coss, "tables/05c_coss.csv", row.names = FALSE)

print(df_coss_base[df_coss_base$wtp == 50000, ], row.names = FALSE)
