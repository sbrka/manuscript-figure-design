"""
composite_bars_template.py  —  table + horizontal bar chart with CI whiskers

WHEN TO USE:
   A composite panel where a text table sits left of a horizontal bar chart
   (risk %, contribution %) with 95% CI/UI whiskers. Laid out with GridSpec.
   This is the matplotlib port of Paper 2's Figure 4 (Panel A + bars).

DESIGN NOTES:
   - An axis with set_axis_off() becomes a "table": text placed at fixed
     data-x positions, light-grey hlines as row separators.
   - Bars via ax.barh(color=ASM_COLS[group], edgecolor="black").
   - Whiskers drawn manually with two ax.plot() calls (cap + stem).
   - GridSpec width_ratios put a wide table next to a narrow bar column.
"""

import numpy as np
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
from design_system import ASM_COLS, apply_style, save_figure

apply_style(base_size=10)

# ---- EXAMPLE DATA ----------------------------------------------------
rows = [  # group, N, events, risk %, lo %, hi %
    ("Strong EI",     412, 38, 9.2, 6.8, 12.3),
    ("Moderate EI",   631, 41, 6.5, 4.9,  8.6),
    ("Valproate",     288, 17, 5.9, 3.7,  9.2),
    ("Levetiracetam", 905, 44, 4.9, 3.7,  6.4),
]
order = [r[0] for r in rows]
y_pos = {g: len(rows) - i for i, g in enumerate(order)}

# ---- FIGURE / GRID ---------------------------------------------------
fig = plt.figure(figsize=(11, 4.5))
gs = gridspec.GridSpec(1, 3, width_ratios=[2.4, 0.05, 1.0],
                       wspace=0.15, left=0.04, right=0.98, top=0.86, bottom=0.14)

# ---- TABLE (left) ----------------------------------------------------
ax_t = fig.add_subplot(gs[0, 0]); ax_t.set_axis_off()
ax_t.text(-0.02, 1.08, "A", transform=ax_t.transAxes,
          fontsize=14, fontweight="bold", va="top")
C_GRP, C_N, C_EV, C_RISK = 0.0, 3.2, 4.6, 6.2
top = len(rows) + 1.1
for lab, x, ha in [("ASM group", C_GRP, "left"), ("N", C_N, "center"),
                   ("Events", C_EV, "center"), ("Risk % (95% CI)", C_RISK, "left")]:
    ax_t.text(x, top, lab, ha=ha, weight="bold", fontsize=10)
ax_t.hlines(top - 0.55, -0.1, 8.5, colors="grey", linewidth=0.8)
for g, n, ev, r, lo, hi in rows:
    y = y_pos[g]
    ax_t.hlines(y - 0.5, -0.1, 8.5, colors="lightgrey", linewidth=0.5)
    ax_t.text(C_GRP, y, g, ha="left", fontsize=10)
    ax_t.text(C_N,  y, f"{n}",  ha="center", fontsize=10)
    ax_t.text(C_EV, y, f"{ev}", ha="center", fontsize=10)
    ax_t.text(C_RISK, y, f"{r:.1f} ({lo:.1f}–{hi:.1f})", ha="left", fontsize=9)
ax_t.set_xlim(-0.1, 8.5); ax_t.set_ylim(0.3, top + 0.3)

# ---- BARS (right) with upper CI whisker ------------------------------
ax_b = fig.add_subplot(gs[0, 2])
for g, n, ev, r, lo, hi in rows:
    y = y_pos[g]
    ax_b.barh(y, r, height=0.6, color=ASM_COLS.get(g, "#888888"),
              edgecolor="black", linewidth=0.6)
    ax_b.plot([lo, hi], [y, y], color="black", linewidth=0.8)          # stem
    ax_b.plot([hi, hi], [y - 0.1, y + 0.1], color="black", linewidth=0.8)  # cap
    ax_b.plot([lo, lo], [y - 0.1, y + 0.1], color="black", linewidth=0.8)
ax_b.set_xlim(0, 14); ax_b.set_xticks(range(0, 15, 2))
ax_b.set_xticklabels([f"{x}%" for x in range(0, 15, 2)])
ax_b.set_yticks([]); ax_b.set_ylim(0.3, top + 0.3)
ax_b.set_xlabel("Risk (%) with Wilson 95% CI", fontsize=9)
ax_b.set_title("Event risk by ASM group", fontsize=10, loc="left")
ax_b.grid(axis="x", linestyle=":", alpha=0.5)

save_figure(fig, "composite_bars_example", dpi=300)
