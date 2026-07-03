"""
design_system.py  —  shared matplotlib DESIGN SYSTEM (Python port)

Mirrors 00_design_system.R so R and Python figures look identical.
Import at the top of any figure script:

    from design_system import PALETTE, ASM_COLS, apply_style, save_figure

Nothing here draws data — it is pure styling.
"""

import matplotlib.pyplot as plt

# ---------------------------------------------------------------------
# 1. COLOUR PALETTES
# ---------------------------------------------------------------------

# JAMA accent palette (matches ggsci::pal_jama)
PALETTE = {
    "Slate":    "#374E55",
    "Amber":    "#DF8F44",   # house accent
    "Blue":     "#00A1D5",
    "BrickRed": "#B24745",
    "Green":    "#79AF97",
    "Purple":   "#6A6599",
    "WarmGray": "#80796B",
}
ACCENT     = PALETTE["Amber"]
OFF_WHITE  = "#F7F7F7"
NEAR_BLACK = "#121212"

# Okabe-Ito "Acton" palette for drug / exposure groups (colour-blind safe)
ASM_COLS = {
    "LTG+LCM (neutral)": "#009E73",
    "Moderate EI":       "#E69F00",
    "Strong EI":         "#D55E00",
    "Valproate":         "#CC79A7",
    "Levetiracetam":     "#0072B2",
}

# Diverging heatmap anchors (blue - white - red)
HEAT_LOW, HEAT_MID, HEAT_HIGH = "#00A1D5", "#FFFFFF", "#B24745"

# Sequential blue ramp (used for cascade / funnel infographics)
BLUE_RAMP = ["#dce9f5", "#b3d1ea", "#7eb0d8", "#3f8cc4", "#0072B2"]


# ---------------------------------------------------------------------
# 2. STYLE
# ---------------------------------------------------------------------
def apply_style(base_size: int = 10):
    """Set the manuscript rcParams: Arial, no top/right spines, small ticks."""
    plt.rcParams.update({
        "font.family":        ["Arial", "DejaVu Sans"],
        "font.size":          base_size,
        "axes.titlesize":     base_size,
        "axes.titleweight":   "bold",
        "axes.labelsize":     base_size,
        "axes.spines.top":    False,
        "axes.spines.right":  False,
        "xtick.labelsize":    base_size - 1,
        "ytick.labelsize":    base_size - 1,
    })


# ---------------------------------------------------------------------
# 3. EXPORT
# ---------------------------------------------------------------------
def save_figure(fig, path_noext, dpi=300, formats=("pdf", "png")):
    """Save a figure to vector PDF + raster PNG (and/or SVG) with tight bbox."""
    for ext in formats:
        fig.savefig(f"{path_noext}.{ext}",
                    dpi=(dpi if ext == "png" else None),
                    bbox_inches="tight")
        print("wrote", f"{path_noext}.{ext}")
