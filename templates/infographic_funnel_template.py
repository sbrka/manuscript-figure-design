"""
infographic_funnel_template.py  —  cascade / funnel "population impact" figure

WHEN TO USE:
   A stepped cascade of blocks that narrows from a broad population down to a
   specific sub-population (e.g. all patients -> on treatment -> events ->
   preventable events). A schematic, presentation-friendly graphic — not a
   statistical plot. This is Paper 2's eFigure "population impact".

DESIGN NOTES:
   - Blocks are Rectangles whose width shrinks linearly top to bottom.
   - A monochrome blue ramp (light -> dark) plus flipped text colour keeps
     labels legible on every block.
   - Arrows + italic "derivation notes" connect consecutive blocks.
   - Footer carries the assumptions/caveat in small grey text.
"""

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import textwrap
from design_system import BLUE_RAMP, apply_style, save_figure

apply_style(base_size=10)

# ---- CONTENT: (big number, label, derivation note to reach this block) ----
stages = [
    ("1,200,000", "Adults with epilepsy on a DOAC",       ""),
    ("480,000",   "On enzyme-active ASM monotherapy",     "≈ 40% of the population"),
    ("43,000",    "Ischemic events over the horizon",     "observed event rate"),
    ("21,000",    "Events per year (2-year horizon)",     "annualised"),
    ("8,500",     "Potentially preventable per year",     "if switched to neutral ASM"),
]
text_cols = ["#16324d", "#16324d", "#0d2236", "#ffffff", "#ffffff"]

# ---- GEOMETRY --------------------------------------------------------
fig, ax = plt.subplots(figsize=(7.0, 8.4))
ax.set_xlim(0, 10); ax.set_ylim(0, 10); ax.axis("off")

top_w, bot_w = 9.2, 4.4
n = len(stages)
block_h, gap = 1.30, 0.42
widths = [top_w - (top_w - bot_w) * i / (n - 1) for i in range(n)]

y = 9.7
for i, (num, desc, note) in enumerate(stages):
    w = widths[i]; x0 = 5 - w / 2; y0 = y - block_h
    ax.add_patch(plt.Rectangle((x0, y0), w, block_h, facecolor=BLUE_RAMP[i],
                               edgecolor="white", linewidth=2, zorder=2))
    tc = text_cols[i]; last = (i == n - 1)
    ax.text(5, y0 + block_h * 0.60, num, ha="center", va="center",
            fontsize=24 if last else 21, fontweight="bold", color=tc, zorder=3)
    ax.text(5, y0 + block_h * 0.25, desc, ha="center", va="center",
            fontsize=11, fontweight="bold", color=tc, zorder=3)
    if i < n - 1:
        ax.annotate("", xy=(5, y0 - gap + 0.04), xytext=(5, y0 - 0.04),
                    arrowprops=dict(arrowstyle="-|>", color="#9aa0a6", lw=1.6), zorder=1)
        if stages[i + 1][2]:
            ax.text(5, y0 - gap / 2, stages[i + 1][2], ha="center", va="center",
                    fontsize=8.5, style="italic", color="#5f6368", zorder=4,
                    bbox=dict(facecolor="white", edgecolor="none", pad=1.5))
    y = y0 - gap

foot = ("Illustrative, assumption-dependent projection (not derived directly from the "
        "matched analysis). Figures are schematic and rounded for presentation.")
ax.text(5, 0.35, "\n".join(textwrap.wrap(foot, 92)),
        ha="center", va="center", fontsize=7.6, color="#5f6368")

plt.subplots_adjust(left=0.02, right=0.98, top=0.995, bottom=0.02)
save_figure(fig, "infographic_funnel_example", dpi=300, formats=("pdf", "svg", "png"))
