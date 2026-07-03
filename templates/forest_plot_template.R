# =====================================================================
# forest_plot_template.R   —  "Acton-style" table + forest plot
# =====================================================================
# WHEN TO USE:
#   Hazard ratios / risk ratios / odds ratios across several outcomes or
#   subgroups, shown as an aligned two-column layout:
#       LEFT  = text table (labels, HR text, RD text)
#       RIGHT = forest (point + 95% CI on a log x-axis, reference line at 1)
#
#   This is the layout used for the pooled-analysis forests in Paper 1
#   and the burn-in sensitivity forests in Paper 2.
#
# DESIGN NOTES:
#   - Points are filled SQUARES (shape 22); fill encodes significance or
#     drug group, black border always.
#   - x-axis is log10 with "nice" HR breaks; dashed grey reference line at 1.
#   - The table and forest are glued with cowplot::plot_grid(align = "h").
#
# The block below builds a self-contained example so the file runs as-is.
# Replace `dat` with your own data frame with the same columns.
# =====================================================================

source("00_design_system.R")
suppressPackageStartupMessages(library(cowplot))
suppressPackageStartupMessages(library(dplyr))

# ---- EXAMPLE DATA (replace with your estimates) ---------------------
# One row per outcome/subgroup. hr/hr_lo/hr_hi on the ratio scale (>0).
dat <- tibble::tribble(
  ~label,                 ~hr,  ~hr_lo, ~hr_hi, ~rd,   ~group,
  "Ischemic stroke",      1.42, 1.10,   1.83,   12.4,  "Strong EI",
  "Systemic embolism",    1.18, 0.79,   1.77,    4.1,  "Moderate EI",
  "Major bleeding",       0.86, 0.64,   1.16,   -6.8,  "Levetiracetam",
  "All-cause mortality",  1.05, 0.88,   1.25,    2.2,  "Valproate",
  "MI",                   1.31, 0.97,   1.77,    7.9,  "Strong EI"
)

# ---- BUILD -----------------------------------------------------------
make_forest_panel <- function(dat, title = "", x_lab = "Hazard ratio (95% CI)") {

  dat <- dat %>%
    filter(is.finite(hr), is.finite(hr_lo), is.finite(hr_hi), hr > 0) %>%
    arrange(desc(rd)) %>%                      # order rows by effect magnitude
    mutate(
      y        = rev(seq_len(dplyr::n())),     # top row = first
      hr_label = sprintf("%.2f (%.2f–%.2f)", hr, hr_lo, hr_hi),
      rd_label = sprintf("%.1f", rd),
      # point fill = drug group colour (fall back to accent if unknown)
      fill_col = ifelse(group %in% names(ASM_COLS), ASM_COLS[group], ACCENT)
    )

  y_top <- max(dat$y) + 1.1

  ## LEFT: text table drawn with geom_text at fixed x positions
  x_out <- 0; x_hr <- 1.75; x_rd <- 2.7
  p_table <- ggplot(dat) +
    geom_segment(aes(x = -0.05, xend = 2.8, y = y - 0.5, yend = y - 0.5),
                 colour = "grey80", linewidth = 0.3) +
    geom_text(aes(x = x_out, y = y, label = label), hjust = 0, size = 3.1) +
    geom_text(aes(x = x_hr,  y = y, label = hr_label), hjust = 1, size = 3.1) +
    geom_text(aes(x = x_rd,  y = y, label = rd_label), hjust = 1, size = 3.1) +
    # headers
    annotate("text", x = x_out, y = y_top, label = "Outcome",
             hjust = 0, fontface = "bold", size = 3.2) +
    annotate("text", x = x_hr, y = y_top, label = "HR (95% CI)",
             hjust = 1, fontface = "bold", size = 3.2) +
    annotate("text", x = x_rd, y = y_top, label = "RD/1,000",
             hjust = 1, fontface = "bold", size = 3.2) +
    coord_cartesian(xlim = c(-0.1, 2.8), ylim = c(0.3, y_top + 0.3), clip = "off") +
    theme_table_panel()

  ## RIGHT: forest on log scale
  ci <- c(dat$hr_lo, dat$hr_hi); ci <- ci[is.finite(ci) & ci > 0]
  x_min <- max(min(ci) * 0.85, 0.3); x_max <- min(max(ci) * 1.25, 8)

  p_forest <- ggplot(dat) +
    geom_vline(xintercept = 1, linetype = "dashed", colour = "grey50") +
    geom_segment(aes(x = hr_lo, xend = hr_hi, y = y, yend = y),
                 colour = "black", linewidth = 0.6) +
    geom_point(aes(x = hr, y = y, fill = fill_col),
               shape = 22, size = 3, colour = "black") +
    scale_fill_identity() +
    scale_y_continuous(limits = c(0.3, y_top + 0.3), breaks = NULL) +
    scale_x_log10(limits = c(x_min, x_max),
                  breaks = c(0.5, 0.75, 1, 1.5, 2, 3, 4, 6),
                  labels = number_format(accuracy = 0.01)) +
    labs(title = title, x = x_lab, y = NULL) +
    theme_forest_panel()

  cowplot::plot_grid(p_table, p_forest, ncol = 2,
                     rel_widths = c(0.72, 0.28), align = "h")
}

fig <- make_forest_panel(dat, title = "Example forest")

# ---- EXPORT ----------------------------------------------------------
save_figure(fig, "forest_plot_example",
            width = 9, height = 4.5, png_dpi = 600)

# TIP: for a 2x2 grid of forests (like the burn-in figure), build four
# panels and combine:
#   cowplot::plot_grid(pA, pB, pC, pD, ncol = 2,
#                      labels = c("A","B","C","D"), label_size = 14)
