# -*- coding: utf-8 -*-
"""Plot the truss paths of Fig. 9 of the paper from results/*.csv (run run_truss.py first).
Output: results/fig9_truss.png.  Usage: python plot_truss.py
"""
from pathlib import Path

import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

R = Path(__file__).resolve().parent / "results"
RUNS = [("gdc_eq25_80", "GDC, Eq. (25), $\\lambda_1^1$ = 80 lb (qualified)", dict(color="tab:blue", lw=0, marker="o", ms=2.5)),
        ("gdc_eq27_10", "GDC, Eq. (27), $\\lambda_1^1$ = 10 lb (violating)", dict(color="tab:orange", lw=1.0)),
        ("gdc_eq27_80", "GDC, Eq. (27), $\\lambda_1^1$ = 80 lb (violating)", dict(color="tab:red", lw=1.0, ls="--"))]


def load(name):
    return np.genfromtxt(R / f"{name}.csv", delimiter=",", names=True)


A = load("analytic")
fig, axs = plt.subplots(1, 2, figsize=(10, 4.2))
for ax, xk, xl in zip(axs, ["v_in", "u_in"], ["Downward vertical displacement, v (in)", "Horizontal displacement, u (in)"]):
    ax.plot(A[xk], A["Pv_lb"], color="black", lw=0.9, label="Closed form, Pecknold et al. (1985)")
    for name, lab, sty in RUNS:
        d = load(name)
        ax.plot(d[xk], d["Pv_lb"], label=lab, **sty)
    ax.set_xlabel(xl)
    ax.set_ylabel("Vertical load, $P_v$ (lb)")
    ax.grid(alpha=0.3)
axs[0].legend(fontsize=7)
fig.tight_layout()
fig.savefig(R / "fig9_truss.png", dpi=200)
print("written:", R / "fig9_truss.png")
