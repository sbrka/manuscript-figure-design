# =====================================================================
# heatmap_fingerprint_template.R  —  effect-size "fingerprint" heatmap
# =====================================================================
# WHEN TO USE:
#   A grid of effect sizes: rows = outcomes, columns = etiologies / groups.
#   Two common variants:
#     (a) DIVERGING around 0  -> log(HR) or risk difference: blue–white–red.
#     (b) SEQUENTIAL 0..max   -> proportions / magnitudes: white–accent–black.
#   Significant cells are flagged with a dot; section dividers separate
#   outcome domains and etiology groups.
#
#   This is Paper 1's Figure 3 (log(HR) + RD per 1,000 two-panel heatmap).
#
# DESIGN NOTES:
#   - geom_tile(colour = "white") gives crisp cell borders.
#   - Symmetric limits (via sym_lim) keep 0 = white and the two colours
#     balanced. oob = scales::squish clamps outliers to the extremes.
#   - Vertical colourbar on the right (narrow + tall).
# =====================================================================

source("00_design_system.R")
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(tidyr))

# ---- EXAMPLE DATA (replace with your effect matrix) -----------------
set.seed(2)
outcomes  <- c("Stroke", "Bleeding", "MI", "Mortality", "Seizure")
etiols    <- c("TBI", "ICH", "SAH", "Tumor", "Stroke", "CVT")
dat <- expand_grid(outcome = outcomes, etiology = etiols) %>%
  mutate(loghr = rnorm(n(), 0, 0.4),
         sig   = abs(loghr) > 0.45,
         x_id  = as.integer(factor(etiology, levels = etiols)),
         y_id  = as.integer(factor(outcome,  levels = rev(outcomes))))

# ---- DIVERGING SCALE (log HR / risk difference) ---------------------
sym_lim <- function(v, q = 0.98) {
  v <- v[is.finite(v)]; if (!length(v)) return(c(-1, 1))
  m <- as.numeric(quantile(abs(v), q, na.rm = TRUE)); c(-m, m)
}
lim <- sym_lim(dat$loghr)

p <- ggplot(dat, aes(x = x_id, y = y_id)) +
  geom_tile(aes(fill = loghr), colour = "white", linewidth = 0.25) +
  # significance dots
  geom_point(data = filter(dat, sig), aes(x = x_id, y = y_id),
             inherit.aes = FALSE, size = 1.2, shape = 16) +
  scale_fill_gradient2(low = HEAT_LOW, mid = HEAT_MID, high = HEAT_HIGH,
                       midpoint = 0, limits = lim, oob = scales::squish,
                       na.value = "grey92", name = "log(HR)") +
  scale_x_continuous(breaks = seq_along(etiols), labels = etiols,
                     limits = c(0.5, length(etiols) + 0.5), expand = c(0, 0)) +
  scale_y_continuous(breaks = seq_along(outcomes), labels = rev(outcomes),
                     limits = c(0.5, length(outcomes) + 0.5), expand = c(0, 0)) +
  guides(fill = guide_colorbar(title.position = "top",
                               barwidth = grid::unit(8, "pt"),
                               barheight = grid::unit(70, "pt"))) +
  ggtitle("log(HR)   (● p < 0.05)") +
  heat_theme_base() +
  theme(axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5, size = 8.5),
        plot.title  = element_text(face = "bold", size = 12, margin = margin(b = 4)))

save_figure(p, "heatmap_fingerprint_example",
            width = 6.5, height = 6.5, tiff = TRUE, png_dpi = 400, tiff_dpi = 600)

# ---- SEQUENTIAL VARIANT (proportions 0..cap) ------------------------
# Swap the fill scale for a white -> accent -> black ramp:
#   scale_fill_gradientn(
#     colours = make_ramp(256, "#FFFFFF", ACCENT, NEAR_BLACK),
#     limits  = c(0, 0.6), oob = scales::squish, trans = "sqrt",
#     labels  = scales::label_percent(accuracy = 1), name = "% of cohort")
