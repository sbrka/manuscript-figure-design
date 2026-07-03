# Figure Design Guide — TriNetX Manuscript Figures

A reusable design system distilled from two TriNetX studies:

- **Paper 1 — Acquired/Lesional Epilepsy Burden** (Nature Communications submission)
- **Paper 2 — ASM during DOAC therapy** (JAMA Neurology)

Everything here is about **the look of the figures** — palettes, themes, layout,
export settings — not the statistics. Drop these templates into a new project,
swap in your own numbers, and the output will match the house style of both
papers. Templates exist in **R (ggplot2)** and **Python (matplotlib)**; pick
whichever your collaborator prefers — they are colour-matched.

## What the four core figure types look like

![Figure types in the house design system](figure_type_examples.png)

*Schematic previews showing the palette and conventions only — the real
templates output vector PDF + 600 dpi PNG at journal dimensions. See §3 for
which template builds each.*

---

## 1. How the folder is organised

```
Figure_Design_Templates/
├── GUIDE/
│   ├── FIGURE_DESIGN_GUIDE.md        <- this file (also as .docx and .pdf)
│   ├── FIGURE_DESIGN_GUIDE.docx
│   ├── FIGURE_DESIGN_GUIDE.pdf
│   └── figure_type_examples.svg/.png/.pdf   <- the preview above
├── TEMPLATES/
│   ├── 00_design_system.R            <- R: palettes + themes + export (source this first)
│   ├── forest_plot_template.R        <- forest / table+HR plot
│   ├── cif_km_curve_template.R       <- cumulative incidence / Kaplan-Meier
│   ├── heatmap_fingerprint_template.R<- effect-size heatmap grid
│   ├── composite_panel_template.R    <- multi-panel Figure-1 style
│   ├── design_system.py              <- Python: palettes + style + export (import this first)
│   ├── composite_bars_template.py    <- table + bar chart with CI whiskers
│   └── infographic_funnel_template.py<- cascade / population-impact graphic
├── Paper1_Burden/
│   ├── drafts/                       <- latest clean manuscript + supplement
│   └── figure_code_original/         <- the real scripts these templates came from
└── Paper2_ASM_DOAC/
    ├── drafts/
    ├── figure_code_original/
    └── rendered_figures/            <- the actual published/revision figures
                                        (PDF/PNG/SVG). ASM-DOAC figures were
                                        separate files, not embedded in the docx.
```

Note: the ASM-DOAC figures live in `rendered_figures/` because that paper kept
its figures as standalone files (built in R/Python, finished in Affinity
Designer — `.afdesign` sources included). Paper 1's figures are embedded in its
manuscript `.docx`.

Each template is **self-contained and runnable**: it builds a small dummy
dataset, draws the figure, and writes a PDF + PNG. Replace the "EXAMPLE DATA"
block with real data and keep everything below it.

- **R:** every script starts with `source("00_design_system.R")`. Run from
  inside `TEMPLATES/` so the relative path resolves.
- **Python:** every script starts with `from design_system import ...`. Run
  from inside `TEMPLATES/`. Needs `matplotlib`, `numpy` (and `pandas` for real data).

---

## 2. The colour system (one source of truth)

All colours live in `00_design_system.R` / `design_system.py`. Use these names,
never raw hex, so a palette change propagates everywhere.

### 2a. JAMA accent palette — categories, etiologies, the "house accent"
Matches `ggsci::pal_jama`. The **Amber `#DF8F44`** is the single house accent.

| Name | Hex | Typical use |
|------|-----|-------------|
| Slate | `#374E55` | dark text / neutral series |
| **Amber** | `#DF8F44` | **house accent, primary outcome** |
| Blue | `#00A1D5` | secondary series / "protective" pole of heatmaps |
| BrickRed | `#B24745` | "harmful" pole of heatmaps |
| Green | `#79AF97` | tertiary series |
| Purple | `#6A6599` | quaternary series |
| WarmGray | `#80796B` | de-emphasised series |

### 2b. Okabe–Ito "Acton" palette — drug / exposure groups (colour-blind safe)
Use this **whenever the grouping variable is a treatment/exposure**. Consistent
across both papers.

| Group | Hex |
|-------|-----|
| LTG+LCM (neutral / reference) | `#009E73` |
| Moderate enzyme-inducer | `#E69F00` |
| Strong enzyme-inducer | `#D55E00` |
| Valproate | `#CC79A7` |
| Levetiracetam | `#0072B2` |

### 2c. Diverging scale — effect sizes around 0 (log HR, risk difference)
`#00A1D5` (blue, below reference) → **white** → `#B24745` (red, above reference).
Always use **symmetric limits** so 0 = white (see `sym_lim()` in the heatmap template).

### 2d. Sequential ramp — magnitudes / proportions (0 → max)
`#F7F7F7` (off-white) → accent → `#121212` (near-black), via `make_ramp()` /
`BLUE_RAMP`. Use for monochrome intensity (heatmap tiles, funnel blocks, shading
many etiologies along one axis).

---

## 3. Which template for which figure

| You want to show… | Figure type | Template | Palette |
|---|---|---|---|
| Effect estimates (HR/RR/OR) with 95% CI across outcomes or subgroups | **Forest plot** (table + points on log axis) | `forest_plot_template.R` | Acton (2b) for group fill; grey reference line at 1 |
| Risk over time / competing risks / survival | **CIF or Kaplan–Meier** step curves with CI ribbons | `cif_km_curve_template.R` | Outcome coding (2a): Amber = primary, black dotted = competing |
| A grid of effect sizes (outcomes × etiologies) | **"Fingerprint" heatmap** with significance dots | `heatmap_fingerprint_template.R` | Diverging (2c) for log HR/RD; sequential (2d) for proportions |
| Counts / percentages / risk by category, several sub-plots in one figure | **Composite multi-panel** (bars, bubble, shared legend) | `composite_panel_template.R` (R) or `composite_bars_template.py` (Py) | Etiology ramp (2d) or Acton (2b) |
| A schematic "population impact" / patient-flow narrowing | **Cascade / funnel infographic** | `infographic_funnel_template.py` | Sequential blue ramp (2d) |
| A results table (not a plot) | **JAMA-style `gt` table** | see §6 | bold for significance, `#F8F9FA` row striping |

---

## 4. Design conventions baked into every template

These are the details that make the figures read as "one house style":

- **Themes:** `theme_classic()` for line/bar figures, `theme_minimal()` for
  heatmaps and table panels. Panel grids are removed or reduced to faint dashed
  lines. Titles bold; axis titles bold.
- **Base font size** 10–12 pt; small annotations 7–9 pt; the font is Arial
  (Python) / the ggplot default (R).
- **Forest points** are filled squares (`shape = 22`) with a **black border**;
  fill encodes significance or group. Reference line is dashed grey at HR = 1.
  x-axis is **log10** with "nice" breaks (0.5, 0.75, 1, 1.5, 2, 3, 4, …).
- **Bars** use a thin crisp outline (`colour = "black", linewidth = 0.15`) and
  leave head-room on the value side (`expansion(mult = c(0, 0.35))`) so labels
  don't clip; pair with `coord_cartesian(clip = "off")`.
- **Error bars** are thin (`linewidth ≈ 0.45`), black, zero cap height for a
  clean look.
- **Table + plot panels** are glued with `cowplot::plot_grid(align = "h")` (R)
  or `GridSpec` (Python); the "table" is just an axis with text placed at fixed
  x-positions and grey `hline` row separators.
- **Multi-panel layout:** A/B/C/D tags at `label_size = 14`; a **single legend**
  is pulled out (`cowplot::get_legend`) and placed in its own narrow column so
  panels stay aligned.

---

## 5. Export settings (submission-ready)

Every template calls a shared `save_figure()` helper:

- **Vector PDF** for the journal (fonts embedded via `cairo_pdf` in R).
- **PNG at 600 dpi** (300 dpi for schematic infographics) for previews/slides.
- **TIFF at 600 dpi (LZW)** where the journal requires it (flag in the helper).
- Standard page geometries are predefined: A4 landscape/portrait, single-column
  (~89 mm) and double-column (~183 mm).

Typical sizes used in the papers: forests 9–12 × 4.5–8 in; CIF panels 8.5 × 5.5 in;
fingerprint heatmap 8.5 × 11 in; composite Figure-1 = A4 landscape.

---

## 6. JAMA-style tables (bonus)

Not a plot, but reused constantly. Built with the `gt` package:

```r
library(gt)
your_df %>%
  gt() %>%
  tab_header(title = md("**Table X. …**"), subtitle = md("…")) %>%
  tab_spanner(label = "HR (95% CI) vs reference",
              columns = c(Moderate_EI, Strong_EI, Valproate, Levetiracetam)) %>%
  tab_options(table.font.size = 11, data_row.padding = px(3),
              row.striping.background_color = "#F8F9FA",
              heading.align = "left") %>%
  tab_style(cell_text(weight = "bold"), cells_column_labels(everything()))
```
Convention: significant estimates are **bolded inline** (e.g. `"**1.76 (1.18–2.61)**"`),
light row striping `#F8F9FA`, left-aligned headers.

---

## 7. Copy-paste prompts

Hand any of these to an AI assistant (or use as a spec for yourself). They
already encode the house style so the output matches these papers. Replace the
CAPITALISED parts.

### Forest plot
> Build a publication forest plot in **R (ggplot2 + cowplot)** using the palette
> and themes in `00_design_system.R`. Layout: a **left text table** (outcome
> label, HR (95% CI) text, risk-difference text) glued to a **right forest**
> with filled-square points (shape 22, black border), thin black CI segments,
> a dashed grey reference line at HR = 1, and a **log10 x-axis** with breaks
> 0.5/0.75/1/1.5/2/3/4. Colour the points by DRUG GROUP using the Okabe–Ito
> "Acton" palette (`ASM_COLS`). My data has columns: `label, hr, hr_lo, hr_hi,
> rd, group`. Export PDF + PNG at 600 dpi. Start from `forest_plot_template.R`.

### Cumulative incidence / Kaplan–Meier
> Build cumulative-incidence step curves in **R (ggplot2)** using
> `00_design_system.R`. Overlay MY OUTCOMES as `geom_line` (linewidth 0.95) with
> shaded 95% CI `geom_ribbon` (alpha 0.28); colour + linetype both encode the
> series. Faint dashed horizontal gridlines, a dashed vertical line at the
> HORIZON, y-axis in % starting at 0. Primary outcome = Amber `#DF8F44` solid,
> competing outcome = black dotted. Data columns: `time_years, outcome, est, lo,
> hi`. Export PDF + PNG. Start from `cif_km_curve_template.R`.

### Effect-size heatmap
> Build a "fingerprint" heatmap in **R (ggplot2)** using `00_design_system.R`.
> Rows = OUTCOMES, columns = ETIOLOGIES, fill = log(HR) on a **diverging
> blue–white–red** scale (`scale_fill_gradient2`, midpoint 0, **symmetric
> limits** via `sym_lim`, `oob = squish`). White tile borders; a black dot on
> cells with p < 0.05; narrow vertical colourbar on the right. Data columns:
> `outcome, etiology, loghr, sig`. Export PDF + PNG (400 dpi) + TIFF (600 dpi).
> Start from `heatmap_fingerprint_template.R`.

### Composite Figure-1 (multi-panel)
> Build a multi-panel composite figure (A/B/C) in **R (ggplot2 + cowplot)** using
> `00_design_system.R`: (A) horizontal count bars with value labels, (B) risk
> bars with 95% CI error bars, (C) a bubble chart (x = follow-up, y = risk,
> size = N) with `ggrepel` labels. Colour etiologies with the accent ramp
> (`etiology_palette`), thin black bar outlines, one shared legend pulled into a
> narrow right column. Export at A4 landscape, PDF + PNG 600 dpi. Start from
> `composite_panel_template.R`.

### Table + bar composite (Python)
> Build a composite panel in **Python (matplotlib + GridSpec)** using
> `design_system.py`: a left **text-table axis** (`set_axis_off`, text at fixed
> x-positions, grey `hlines` as row separators) next to a right **horizontal bar
> chart** with upper 95% CI whiskers drawn as two `plot` calls. Colour bars by
> group with `ASM_COLS`. Arial font, no top/right spines. Export PDF + PNG 300
> dpi. Start from `composite_bars_template.py`.

### Cascade / population-impact infographic (Python)
> Build a cascade funnel in **Python (matplotlib)** using `design_system.py`:
> 4–5 stacked rectangle blocks that narrow top-to-bottom, filled with the
> `BLUE_RAMP` (light → dark) with flipped text colour for legibility, arrows +
> italic derivation notes between blocks, and a small grey caveat footer.
> Export PDF + SVG + PNG. Start from `infographic_funnel_template.py`.

---

*Provenance:* the templates were reverse-engineered from the original figure
scripts in each paper's `figure_code_original/` folder — keep those as the
ground-truth reference if you need to see the full data-wrangling pipeline.
