# =====================================================================
# composite_panel_template.R  —  multi-panel composite (bars + bubble)
# =====================================================================
# WHEN TO USE:
#   A single "Figure 1"-style display made of several sub-plots laid out
#   on a grid with A/B/C/D tags and one shared legend. Building blocks:
#     - horizontal bar chart with value labels (counts / percentages)
#     - horizontal bar chart with error bars (risk with 95% CI)
#     - bubble/scatter with ggrepel labels (risk vs follow-up, size = N)
#   Assembled with cowplot::plot_grid() and a pulled-out legend column.
#
#   This mirrors Paper 1 Figure 1 and Paper 2 Figure 4.
#
# DESIGN NOTES:
#   - geom_col(width = 0.78, colour = "black", linewidth = 0.15) for a
#     thin crisp bar outline.
#   - expansion(mult = c(0, 0.35)) leaves head-room for right-side labels;
#     coord_cartesian(clip = "off") lets labels spill past the panel.
#   - One legend is extracted with cowplot::get_legend() and placed in a
#     narrow right-hand column so panels stay aligned.
# =====================================================================

source("00_design_system.R")
suppressPackageStartupMessages({
  library(dplyr); library(forcats); library(ggrepel); library(cowplot)
})

# ---- EXAMPLE DATA ----------------------------------------------------
etiols <- c("TBI", "ICH", "SAH", "Tumor", "Stroke", "CVT", "Abscess", "MS")
cols   <- etiology_palette(etiols)      # accent ramp, one colour per etiology
set.seed(3)
d <- tibble::tibble(
  etiology = factor(etiols, levels = etiols),
  cases    = round(runif(8, 500, 9000)),
  risk     = runif(8, 5, 40),
  risk_lo  = NA, risk_hi = NA,
  followup = runif(8, 400, 2200),
  n_cohort = round(runif(8, 800, 12000))
) %>% mutate(risk_lo = risk - 3, risk_hi = risk + 3,
             lab_n = scales::comma(cases),
             lab_r = sprintf("%.1f%%", risk))

# ---- PANEL A: counts bar --------------------------------------------
pA <- ggplot(d, aes(cases, fct_rev(etiology), fill = etiology)) +
  geom_col(width = 0.78, colour = "black", linewidth = 0.15) +
  geom_text(aes(label = lab_n), hjust = -0.05, size = 3) +
  scale_fill_manual(values = cols, guide = "none") +
  scale_x_continuous(labels = scales::comma, expand = expansion(mult = c(0, 0.35))) +
  coord_cartesian(clip = "off") +
  labs(title = "A", x = "Epilepsy cases (N)", y = NULL) +
  theme_classic(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 14),
        axis.text.y = element_text(size = 7))

# ---- PANEL B: risk bar with CI --------------------------------------
pB <- ggplot(d, aes(risk, fct_rev(etiology), fill = etiology)) +
  geom_col(width = 0.78, colour = "black", linewidth = 0.15) +
  geom_errorbarh(aes(xmin = risk_lo, xmax = risk_hi),
                 height = 0, linewidth = 0.45, colour = NEAR_BLACK, alpha = 0.8) +
  geom_text(aes(label = lab_r), hjust = -0.05, size = 3) +
  scale_fill_manual(values = cols, guide = "none") +
  scale_x_continuous(labels = function(x) paste0(x, "%"),
                     expand = expansion(mult = c(0, 0.35))) +
  coord_cartesian(clip = "off") +
  labs(title = "B", x = "10-year cumulative incidence", y = NULL) +
  theme_classic(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 14),
        axis.text.y = element_text(size = 7))

# ---- PANEL C: bubble (risk vs follow-up, size = N) ------------------
pC <- ggplot(d, aes(followup, risk, colour = etiology)) +
  geom_point(aes(size = n_cohort), alpha = 0.92) +
  ggrepel::geom_text_repel(aes(label = etiology), size = 2.6,
                           max.overlaps = Inf, min.segment.length = 0,
                           segment.size = 0.22, seed = 1) +
  scale_colour_manual(values = cols, name = "Etiology") +
  scale_size_continuous(range = c(2.3, 9), labels = scales::comma,
                        name = "N (cohort)") +
  labs(title = "C", x = "Mean follow-up (days)", y = "10-year risk (%)") +
  theme_classic(base_size = 11) +
  theme(plot.title = element_text(face = "bold", size = 14),
        legend.position = "right")

# ---- ASSEMBLE with a shared legend column ---------------------------
legend_col <- cowplot::get_legend(pC + theme(legend.box.margin = margin(0, 0, 0, 6)))
pC_noleg   <- pC + theme(legend.position = "none")

panels <- cowplot::plot_grid(pA, pB, pC_noleg, ncol = 1,
                             rel_heights = c(1, 1, 1.3))
final  <- cowplot::plot_grid(panels, legend_col, nrow = 1,
                             rel_widths = c(1, 0.20))

# ---- EXPORT (A4 landscape) ------------------------------------------
save_figure(final, "composite_panel_example",
            width = A4_LANDSCAPE["w"], height = A4_LANDSCAPE["h"], png_dpi = 600)

# TIP: for a 2x2 arrangement instead of a stack:
#   top    <- plot_grid(pA, pB, nrow = 1)
#   bottom <- plot_grid(pC_noleg, pD, nrow = 1)
#   plot_grid(top, bottom, ncol = 1)
