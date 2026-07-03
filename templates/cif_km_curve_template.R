# =====================================================================
# cif_km_curve_template.R  —  cumulative-incidence / survival step curves
# =====================================================================
# WHEN TO USE:
#   Time-to-event figures: Aalen-Johansen cumulative incidence functions
#   (competing risks) or Kaplan-Meier curves. Multiple outcomes/arms are
#   overlaid as step lines with shaded 95% CI ribbons.
#
#   This is the layout used for Paper 1's per-etiology CIF panels
#   (epilepsy incidence vs competing mortality).
#
# DESIGN NOTES:
#   - geom_ribbon() for the CI band (alpha ~0.28), geom_line() for the
#     estimate (linewidth ~0.95). Colour + linetype both encode the series
#     so the figure survives greyscale printing.
#   - Faint horizontal gridlines + a dashed vertical line at the horizon.
#   - Optional coloured plot border per etiology (ties a small-multiple
#     grid together).
#   - y as % with axis starting exactly at 0.
#
# Feed it a long data frame with columns: time_years, outcome, est, lo, hi.
# =====================================================================

source("00_design_system.R")
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(tidyr))

# ---- EXAMPLE DATA (replace with your CIF/KM estimates) --------------
set.seed(1)
grid_t <- seq(0, 10, by = 0.1)
mk <- function(rate, cap) cap * (1 - exp(-rate * grid_t))
df <- bind_rows(
  tibble::tibble(time_years = grid_t, outcome = "Epilepsy",
                 est = mk(0.25, 34)),
  tibble::tibble(time_years = grid_t, outcome = "Mortality",
                 est = mk(0.12, 22))
) %>%
  mutate(lo = pmax(est - 0.12 * est - 1, 0),
         hi = est + 0.12 * est + 1)

# ---- BUILD -----------------------------------------------------------
plot_cif <- function(df, title = "Etiology",
                     horizon_years = 10, y_max = 70,
                     border_col = ACCENT, ci_alpha = 0.28) {

  y_breaks <- seq(0, y_max, by = 10)

  ggplot() +
    # faint reference grid + horizon marker
    geom_hline(yintercept = y_breaks[-1], linetype = "dashed",
               linewidth = 0.25, colour = "grey80") +
    geom_vline(xintercept = horizon_years, linetype = "dashed",
               linewidth = 0.35, colour = "grey55") +
    # CI ribbon
    geom_ribbon(data = df,
                aes(x = time_years, ymin = lo, ymax = hi, fill = outcome),
                alpha = ci_alpha, linewidth = 0) +
    # estimate step line
    geom_line(data = df,
              aes(x = time_years, y = est, colour = outcome, linetype = outcome),
              linewidth = 0.95) +
    scale_colour_manual(values = OUTCOME_COLS, name = NULL) +
    scale_fill_manual(values = OUTCOME_FILLS, guide = "none") +
    scale_linetype_manual(values = OUTCOME_LINETYPES, name = NULL) +
    scale_x_continuous(limits = c(0, horizon_years),
                       breaks = 0:horizon_years,
                       labels = function(x) paste0(x, "y")) +
    scale_y_continuous(breaks = y_breaks,
                       labels = function(x) paste0(x, "%"),
                       expand = expansion(mult = c(0, 0))) +
    coord_cartesian(ylim = c(0, y_max)) +
    labs(title = title, x = "Time since index event",
         y = "Cumulative incidence") +
    theme_classic(base_size = 12) +
    theme(
      legend.position  = "bottom",
      plot.title       = element_text(colour = "black", face = "bold"),
      plot.background  = element_rect(colour = border_col, fill = NA, linewidth = 1.2),
      plot.margin      = margin(10, 10, 10, 10)
    )
}

p <- plot_cif(df, title = "Example: acquired epilepsy vs mortality")

# ---- EXPORT ----------------------------------------------------------
save_figure(p, "cif_curve_example", width = 8.5, height = 5.5, png_dpi = 600)

# TIP (small multiples): loop over etiologies, give each its own border
# colour from etiology_palette(), then tile with:
#   cowplot::plot_grid(plotlist = plots, ncol = 4)
# For a true Kaplan-Meier, feed survival probabilities (est = S(t)*100)
# and drop the competing-risk second series.
