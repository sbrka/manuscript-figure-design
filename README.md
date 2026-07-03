# Manuscript figure design — a Claude skill

A reusable **figure design system** for scientific manuscripts, packaged as a
[Claude](https://claude.com/claude-code) skill. It gives Claude (or you) ready-to-run
**R (ggplot2)** and **Python (matplotlib)** templates for the common publication
figure types, all sharing one colour-blind-safe palette, a consistent theme, and
submission-ready export settings.

It was distilled from two real TriNetX epidemiology papers so the output has a
coherent "house style" across every figure — the same palette, the same axis and
legend conventions, the same vector-PDF + high-DPI-PNG export.

![Figure types in the house design system](reference/figure_type_examples.png)

## What it covers

| Figure type | Template | Typical use |
|---|---|---|
| **Forest plot** | `forest_plot_template.R` | HR / RR / OR + 95% CI across outcomes or subgroups |
| **Cumulative incidence / Kaplan–Meier** | `cif_km_curve_template.R` | risk over time, competing risks, survival |
| **Effect-size "fingerprint" heatmap** | `heatmap_fingerprint_template.R` | grid of log(HR) / risk differences with significance dots |
| **Composite multi-panel** | `composite_panel_template.R`, `composite_bars_template.py` | counts / risk bars / bubble charts in one figure |
| **Cascade / population-impact infographic** | `infographic_funnel_template.py` | schematic patient-flow narrowing |
| **Shared design system** | `00_design_system.R`, `design_system.py` | palettes + themes + export helpers (source/import first) |

Each template is **self-contained and runnable**: it builds a small dummy dataset,
draws the figure, and writes a PDF + PNG. Replace the `EXAMPLE DATA` block with your
own data and keep everything below it.

## The palette

- **JAMA accent** (`ggsci::pal_jama`) for categories / etiologies — house accent is
  amber `#DF8F44`.
- **Okabe–Ito ("Acton")** colour-blind-safe palette for drug / exposure groups.
- **Diverging** blue → white → red (`#00A1D5` → white → `#B24745`) for effect sizes
  around zero, always with symmetric limits so 0 = white.
- **Sequential** off-white → accent → near-black for magnitudes and proportions.

Full spec — every theme, geom, and export setting, plus copy-paste prompts — is in
[`reference/FIGURE_DESIGN_GUIDE.md`](reference/FIGURE_DESIGN_GUIDE.md).

## Install

### As a Claude Code skill (personal)

Clone this repo into your Claude skills directory:

```bash
git clone https://github.com/<your-username>/manuscript-figure-design.git \
  ~/.claude/skills/manuscript-figure-design
```

Restart Claude Code. The skill auto-triggers when you ask for any of the figure
types above, or you can invoke it explicitly with `/manuscript-figure-design`.

### Just the templates (no Claude)

You don't need Claude to use the templates — they are ordinary scripts:

```bash
git clone https://github.com/<your-username>/manuscript-figure-design.git
cd manuscript-figure-design/templates
Rscript forest_plot_template.R        # R
python3 composite_bars_template.py    # Python
```

## Requirements

- **R:** `ggplot2`, `scales`, `cowplot`, `dplyr`, `tidyr`, `forcats`, `ggrepel`, `gt`
- **Python:** `matplotlib`, `numpy` (`pandas` for real data)

Run each template from inside `templates/` so its `source()` / `import` of the shared
design file resolves.

## Repository layout

```
manuscript-figure-design/
├── SKILL.md                     # Claude skill entry point
├── templates/                   # runnable R + Python figure templates
├── reference/
│   ├── FIGURE_DESIGN_GUIDE.md   # full design spec + copy-paste prompts
│   └── figure_type_examples.png # the preview above
├── README.md
└── LICENSE
```

## License

MIT — see [LICENSE](LICENSE). The palettes referenced (JAMA / ggsci, Okabe–Ito) are
public colour schemes; this repo only bundles the styling conventions and template code.
