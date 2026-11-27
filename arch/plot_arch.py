# -*- coding: utf-8 -*-
"""Plot the arch path of Fig. 10 of the paper from results/ (run run_arch.m first).
Output: results/fig10_arch.png.  Usage: python plot_arch.py
"""
from pathlib import Path

import matplotlib
import pandas as pd

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

R = Path(__file__).resolve().parent / "results"
RUN = "E1_E2000_RBR_Ne26_lam0.1"
d = pd.read_csv(R / f"{RUN}.csv")
c = pd.read_csv(R / "fig8_comparison.csv")
c = c[c.run == f"{RUN}.mat"]

fig, ax = plt.subplots(figsize=(6, 4.5))
ax.plot(d.v_crown, d.lambda_total, color="black", lw=0.8, label="GDC, rigid-body-qualified recovery, Ne = 26")
ax.plot(c.v_computed, c.P_computed, "o", mfc="white", mec="black", ms=4, ls="none",
        label="Limit points A-I (cf. Yang and Shieh 1990, Fig. 8)")
for _, r in c.iterrows():
    ax.annotate(r.letter, (r.v_computed, r.P_computed), textcoords="offset points", xytext=(4, 4), fontsize=8)
ax.set_xlabel("Downward vertical displacement of the crown, v (in)")
ax.set_ylabel("Applied load, P (lb)")
ax.grid(alpha=0.3)
ax.legend(fontsize=7)
fig.tight_layout()
fig.savefig(R / "fig10_arch.png", dpi=200)
print("written:", R / "fig10_arch.png")
