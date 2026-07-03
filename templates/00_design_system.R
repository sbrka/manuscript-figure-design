# =====================================================================
# 00_design_system.R
# Shared figure DESIGN SYSTEM for TriNetX manuscript figures
# (Paper 1 "Acquired/Lesional Epilepsy Burden" + Paper 2 "ASM-DOAC")
#
# Source this file at the top of every figure script:
#     source("00_design_system.R")
#
# It defines: colour palettes, ggplot themes, and export helpers.
# Nothing here reads data — it is pure styling.
# =====================================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(scales)
  library(grid)
  # cowplot is used for multi-panel assembly (loaded by the templates that need it)
})

# ---------------------------------------------------------------------
# 1. COLOUR PALETTES
# ---------------------------------------------------------------------

## 1a. JAMA accent palette (ggsci::pal_jama). Used for etiology/category
##     coding and as the source of the single "house accent" colour.
JAMA <- c(
  Slate    = "#374E55",
  Amber    = "#DF8F44",   # <- house accent used throughout Paper 1
  Blue     = "#00A1D5",
  BrickRed = "#B24745",
  Green    = "#79AF97",
  Purple   = "#6A6599",
  WarmGray = "#80796B"
)
ACCENT   <- unname(JAMA["Amber"])   # primary accent
OFF_WHITE <- "#F7F7F7"
NEAR_BLACK <- "#121212"

## 1b. Okabe-Ito "Acton" palette for drug / exposure groups (colour-blind safe).
##     This is the canonical ASM-group colouring used in BOTH papers.
ASM_COLS <- c(
  "LTG+LCM (neutral)" = "#009E73",  # reference / neutral
  "Moderate EI"       = "#E69F00",
  "Strong EI"         = "#D55E00",
  "Valproate"         = "#CC79A7",
  "Levetiracetam"     = "#0072B2"
)

## 1c. Outcome coding for time-to-event overlays (CIF / KM).
OUTCOME_COLS      <- c("Epilepsy" = "#DF8F44", "Mortality" = "#000000")
OUTCOME_FILLS     <- c("Epilepsy" = "#DF8F44", "Mortality" = "#BDBDBD")
OUTCOME_LINETYPES <- c("Epilepsy" = "solid",   "Mortality" = "dotted")

## 1d. Diverging scale for "fingerprint" heatmaps (effect sizes around 0).
HEAT_LOW  <- "#00A1D5"   # JAMA blue  (protective / below reference)
HEAT_MID  <- "white"
HEAT_HIGH <- "#B24745"   # JAMA red   (harmful / above reference)

## 1e. Sequential ramp (0 -> accent -> near black) for magnitude heatmaps
##     and for shading many etiologies along one axis.
make_ramp <- function(n, low = OFF_WHITE, mid = ACCENT, high = NEAR_BLACK) {
  grDevices::colorRampPalette(c(low, mid, high))(n)
}

## Convenience: n distinct etiology colours along the accent ramp.
etiology_palette <- function(keys) {
  setNames(make_ramp(length(keys)), keys)
}

# ---------------------------------------------------------------------
# 2. THEMES
# ---------------------------------------------------------------------

## 2a. Clean "Acton" theme for forest plots and line/bar figures.
theme_acton_clean <- function(base_size = 11) {
  theme_classic(base_size = base_size) +
    theme(
      plot.title   = element_text(face = "bold"),
      plot.subtitle = element_text(size = 8),
      legend.title = element_text(face = "bold"),
      axis.title   = element_text(face = "bold"),
      panel.grid   = element_blank()
    )
}

## 2b. Theme for the "table" half of a table+forest panel: no axes at all,
##     text is placed manually with geom_text().
theme_table_panel <- function(base_size = 11) {
  theme_minimal(base_size = base_size) +
    theme(
      panel.grid  = element_blank(),
      axis.text   = element_blank(),
      axis.ticks  = element_blank(),
      axis.title  = element_blank(),
      plot.margin = margin(t = 10, r = 0, b = 5, l = 5)
    )
}

## 2c. Theme for the "forest" half of a table+forest panel.
theme_forest_panel <- function(base_size = 11) {
  theme_minimal(base_size = base_size) +
    theme(
      panel.grid.minor   = element_blank(),
      panel.grid.major.y = element_blank(),
      axis.text.y        = element_blank(),
      axis.ticks.y       = element_blank(),
      plot.title         = element_text(size = base_size, hjust = 0.5, face = "bold"),
      plot.subtitle      = element_text(size = 7),
      plot.margin        = margin(t = 10, r = 5, b = 5, l = 0)
    )
}

## 2d. Minimal heatmap theme (no grid, vertical colourbar on the right).
heat_theme_base <- function(base_size = 11,
                            axis_text_size = 8.5,
                            leg_bar_w_pt = 8, leg_bar_h_pt = 70) {
  theme_minimal(base_size = base_size) %+replace%
    theme(
      panel.grid        = element_blank(),
      panel.border      = element_blank(),
      axis.title        = element_blank(),
      axis.ticks.y      = element_blank(),
      axis.text.y       = element_text(size = axis_text_size, hjust = 1,
                                       lineheight = 0.85, margin = margin(r = 1)),
      legend.position   = "right",
      legend.direction  = "vertical",
      legend.title      = element_text(size = 9, face = "bold"),
      legend.text       = element_text(size = 8),
      legend.key.width  = grid::unit(leg_bar_w_pt, "pt"),
      legend.key.height = grid::unit(leg_bar_h_pt, "pt"),
      plot.margin       = margin(t = 2, r = 5, b = 2, l = 0)
    )
}

# ---------------------------------------------------------------------
# 3. EXPORT HELPERS
# ---------------------------------------------------------------------
# Prefer cairo_pdf when available (embeds fonts, handles alpha cleanly).
pdf_device <- if (capabilities("cairo")) grDevices::cairo_pdf else grDevices::pdf

## Standard page geometries (inches).
A4_LANDSCAPE <- c(w = 11.69, h = 8.27)
A4_PORTRAIT  <- c(w = 8.27,  h = 11.69)
JOURNAL_1COL <- c(w = 3.50,  h = 3.50)   # ~89 mm single column
JOURNAL_2COL <- c(w = 7.20,  h = 5.00)   # ~183 mm double column

## Save a figure to PDF (vector) + PNG (600 dpi) + optional TIFF (600 dpi, lzw).
save_figure <- function(plot, path_noext, width, height, units = "in",
                        tiff = FALSE, png_dpi = 600, tiff_dpi = 600) {
  ggsave(paste0(path_noext, ".pdf"), plot, width = width, height = height,
         units = units, device = pdf_device)
  ggsave(paste0(path_noext, ".png"), plot, width = width, height = height,
         units = units, dpi = png_dpi)
  if (tiff) {
    ggsave(paste0(path_noext, ".tiff"), plot, width = width, height = height,
           units = units, dpi = tiff_dpi, device = "tiff", compression = "lzw")
  }
  invisible(path_noext)
}
