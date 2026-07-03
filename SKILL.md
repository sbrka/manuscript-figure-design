---
name: manuscript-figure-design
description: >-
  Build publication figures in the house style used across the TriNetX papers
  (Paper 1 "Acquired/Lesional Epilepsy Burden", Paper 2 "ASM-DOAC"). Use when
  the user wants a forest plot, Kaplan-Meier / cumulative-incidence (CIF) curve,
  effect-size "fingerprint" heatmap, multi-panel composite figure, risk bars
  with CI, or a cascade/population-impact infographic — in R (ggplot2) or Python
  (matplotlib) — and wants it to match the palettes, themes, and export settings
  of those manuscripts. Also use to set up figure "design templates" for a
  collaborator, or when the user mentions the JAMA / Okabe-Ito ("Acton") palette,
  the amber accent, or "house style" figures.
---

# Manuscript figure design

A reusable design system for TriNetX manuscript figures. Everything here is
about the **look** of the figure — palette, theme, layout, export — not the
statistics. R (ggplot2) and Python (matplotlib) toolchains are colour-matched;
use whichever the user prefers.

## Workflow

1. **Identify the figure type** the user needs (see the table below).
2. **Copy the matching template** from `templates/` into the user's project as a
   starting point. Each template is self-contained: it builds dummy data, draws
   the figure, and writes PDF + PNG. Keep everything below the `EXAMPLE DATA`
   block; replace the dummy data with the user's real data.
3. **Keep the shared design file alongside it.** R templates `source("00_design_system.R")`;
   Python templates `from design_system import ...`. Always copy that shared file too.
4. **Never hardcode hex.** Use the named palette objects (`ACCENT`, `ASM_COLS`,
   `JAMA`, `HEAT_LOW/HIGH`, `make_ramp`) so a palette change propagates.
5. **Export** via the shared `save_figure()` helper — vector PDF + 600 dpi PNG
   (+ TIFF when the journal needs it).

For full detail — every theme, geom, and export spec — read
`reference/FIGURE_DESIGN_GUIDE.md`. A rendered preview of the four core types is
in `reference/figure_type_examples.png`.

## Which template for which figure

| Show… | Figure type | Template |
|---|---|---|
| Effect estimates (HR/RR/OR) + 95% CI across outcomes/subgroups | Forest (table + log-axis points) | `forest_plot_template.R` |
| Risk over time / competing risks / survival | CIF or Kaplan-Meier step curves | `cif_km_curve_template.R` |
| Grid of effect sizes (outcomes × groups) | "Fingerprint" heatmap + significance dots | `heatmap_fingerprint_template.R` |
| Counts/percent/risk by category, several sub-plots | Composite multi-panel (bars + bubble) | `composite_panel_template.R` / `composite_bars_template.py` |
| Schematic population-impact / patient-flow narrowing | Cascade / funnel infographic | `infographic_funnel_template.py` |
| Shared palettes + themes + export helpers | (source/import first) | `00_design_system.R` / `design_system.py` |

## The palette (one source of truth)

**JAMA accent** (`ggsci::pal_jama`) — categories / etiologies / the house accent:
Slate `#374E55`, **Amber `#DF8F44` (house accent)**, Blue `#00A1D5`,
BrickRed `#B24745`, Green `#79AF97`, Purple `#6A6599`, WarmGray `#80796B`.

**Okabe-Ito "Acton"** (colour-blind safe) — drug / exposure groups:
LTG+LCM neutral `#009E73`, Moderate EI `#E69F00`, Strong EI `#D55E00`,
Valproate `#CC79A7`, Levetiracetam `#0072B2`.

**Diverging** (effect sizes around 0, e.g. log HR / risk difference):
`#00A1D5` blue → white → `#B24745` red, always with **symmetric limits** so 0 = white.

**Sequential** (magnitudes / proportions 0→max): off-white `#F7F7F7` → accent →
near-black `#121212` via `make_ramp()` / `BLUE_RAMP`.

## Conventions baked into the templates

- Themes: `theme_classic()` for line/bar, `theme_minimal()` for heatmaps and
  table panels; grids removed or faint dashed. Titles/axis titles bold.
- Forest points = filled squares (`shape = 22`, black border); dashed grey
  reference line at HR = 1; **log10 x-axis** with nice breaks (0.5/0.75/1/1.5/2/3/4…).
- Bars = thin black outline (`linewidth = 0.15`), head-room via
  `expansion(mult = c(0, 0.35))` + `coord_cartesian(clip = "off")` for labels.
- Time-to-event series encode by **colour AND linetype** (survives greyscale).
- Multi-panel = `cowplot::plot_grid()` (R) / `GridSpec` (Python), A/B/C tags at
  `label_size = 14`, one shared legend pulled into a narrow column.
- Base font 10–12 pt; small annotations 7–9 pt; Arial in Python.
- JAMA tables use `gt()` — bold significance, `#F8F9FA` row striping, left headers.

## Copy-paste prompts

`reference/FIGURE_DESIGN_GUIDE.md` §7 has a ready prompt per figure type. Offer
one when the user wants to hand the spec to an assistant or scaffold quickly.
