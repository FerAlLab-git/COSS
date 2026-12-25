df_coss <- data.frame(wtp = rep(c(5e4, 6e4), 2), n_star = c(4280, 7480, 90, 130),
                      enbs = c(20.8, 206.2, 140.1, 467.9),
                      design = rep(c("Observational", "Trial"), each = 2))

test_that("plot_coss shows n* against WTP in thousands", {
  df_layer <- ggplot2::layer_data(plot_coss(df_coss, 0.03, 5), 2)
  expect_equal(sort(df_layer$y), sort(df_coss$n_star))
  expect_equal(sort(unique(df_layer$x)), c(50, 60))
})

test_that("plot_coss_enbs shows ENBS in the first panel and n* in the second", {
  df_layer <- ggplot2::layer_data(plot_coss_enbs(df_coss), 1)
  expect_equal(sort(df_layer$y[df_layer$PANEL == 1]), sort(df_coss$enbs))
  expect_equal(sort(df_layer$y[df_layer$PANEL == 2]), sort(df_coss$n_star))
})

test_that("plot_coss_cost shows points only for the base case", {
  df_cost <- data.frame(wtp = 5e4, n_star = c(100, 90, 85),
                        cost = factor(c("Low", "Base", "High"),
                                      levels = c("Low", "Base", "High")))
  p <- plot_coss_cost(df_cost, 0.03, 5)
  df_layer <- ggplot2::layer_data(p, 2)
  expect_equal(df_layer$y[!is.na(df_layer$shape)], 90)
  expect_error(plot_coss_cost(transform(df_cost, cost = "Low"), 0.03, 5))
})

test_that("plot_evppi shows population EVPPI and the assumptions", {
  df_evppi <- data.frame(wtp = c(5e4, 6e4), evppi = c(160, 500), design = "A")
  p <- plot_evppi(df_evppi, d_rate = 0.03, n_years = 5)
  expect_equal(ggplot2::layer_data(p, 2)$y, c(160, 500))
  expect_match(p$layers[[1]]$geom_params$grob$label, "0.03\n.*5 years")
})

test_that("designs keep the published colors and markers", {
  # The first factor level is a red circle in Figure 1 and eFigure 4, and a
  # black open circle in eFigure 3, whatever the alphabetical order
  df_coss$design <- factor(df_coss$design, levels = c("Trial", "Observational"))
  v_hue <- scales::hue_pal(l = 50)(2)
  for (p in list(plot_coss(df_coss, 0.03, 5), plot_coss_enbs(df_coss))) {
    df_layer <- ggplot2::layer_data(p, length(p$layers) - 1)
    expect_equal(unique(df_layer$colour[df_layer$group == 1]), v_hue[1])
    expect_true(any(df_layer$y[df_layer$group == 1] == 130))
  }
  df_evppi <- data.frame(wtp = 5e4, evppi = c(160, 25),
                         design = factor(c("Trial", "Observational"),
                                         levels = c("Trial", "Observational")))
  df_layer <- ggplot2::layer_data(plot_evppi(df_evppi, 0.03, 5), 2)
  expect_equal(df_layer$colour, c("#000000", "#FF0000"))
  expect_equal(df_layer$shape, 1:2)
})
