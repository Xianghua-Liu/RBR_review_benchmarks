# -*- coding: utf-8 -*-
"""Two-member truss benchmark: all runs of Table 2 and the data of Fig. 9 of the paper.

Runs
  GDC with the force recovery of Leu and Yang (1990) Eq. (25) (rigid-body-qualified) and Eq. (27) (violating the
  rigid body rule), initial load increments lambda_1^1 = 10, 80 and 160 lb;
  load control (dP = 5 lb) and vertical-displacement control (dv = 0.1 in), both with Eq. (25).
Each run is evaluated against the closed-form path of Pecknold et al. (1985).

Output (results/)
  analytic.csv              closed-form path (U, V, lambda, arc length s, v, u, Pv)
  <run>.csv                 converged states (U, V, lambda, iterations, v, u, Pv)
  summary.json              evaluation of every run
  table2.md                 Table 2 of the paper (steps, mean iterations, deviation, load extrema)
  run.log                   log of this script

Usage: python run_truss.py            (about 1-2 min)
"""
import json
import logging
import math
from pathlib import Path

import numpy as np
from scipy.spatial import cKDTree

import truss_gdc as T

OUT = Path(__file__).resolve().parent / "results"
OUT.mkdir(exist_ok=True)
logging.basicConfig(level=logging.INFO, format="%(message)s",
                    handlers=[logging.FileHandler(OUT / "run.log", "w", "utf-8"), logging.StreamHandler()])
log = logging.getLogger("run_truss")

PA = 418.9                      # first limit load (lb) of the closed-form path, used to normalize deviations
UA, VA, LA, SA = T.analytic_path(ds=2e-5)
LAM_A = 0.31090                 # first limit load factor (normalized)
SC = 1.0 / LAM_A * 0.5          # weight of lambda in the 3-D distance
PTS = np.column_stack([UA, VA, LA * SC])
TREE = cKDTree(PTS)


def crit():
    """Critical points a-f of the closed-form path (load and displacement turning points)."""
    d = np.diff(LA)
    il = list(np.where(np.sign(d[1:]) != np.sign(d[:-1]))[0] + 1)
    d = np.diff(UA)
    iu = list(np.where(np.sign(d[1:]) != np.sign(d[:-1]))[0] + 1)
    return dict(zip("abcdef", sorted(il + iu)))


CRIT = crit()
log.info("critical points: %s", {k: (round(UA[i], 4), round(LA[i] * T.PN, 1)) for k, i in CRIT.items()})


def svk_force(U, V):
    R2 = (1 - U) ** 2 + V ** 2
    K2 = 1 - 2 / math.tan(T.ALPHA) ** 2
    return np.array([(1 - U) * (1 - R2), V * (R2 - K2)])


def evaluate(rows):
    """Deviation from the closed-form path and the critical points passed in order."""
    rows = np.array(rows, float)
    U, V, lam, it = rows[:, 0], rows[:, 1], rows[:, 2], rows[:, 3]
    _, sidx = TREE.query(np.column_stack([U, V, lam * SC]))
    sidx = np.asarray(sidx)
    dist = np.linalg.norm(PTS[sidx] - np.column_stack([U, V, lam * SC]), axis=1)
    # equilibrium error measured with the exact SVK forces, normalized by the first limit load
    ferr = np.array([np.linalg.norm(svk_force(u, v) - l * np.array([1, T.EPS])) for u, v, l in zip(U, V, lam)]) / LAM_A
    # load error at the nearest point of the closed-form path (Table 2, "deviation")
    lerr = np.abs(lam - LA[sidx]) / LAM_A
    s = SA[sidx]
    skips, backs = [], []
    for k in range(1, len(s)):
        ds = s[k] - s[k - 1]
        chord = np.linalg.norm(PTS[sidx[k]] - PTS[sidx[k - 1]])
        if ds < -0.02:
            backs.append(k)
        elif ds > 0.05 and ds > 2.5 * chord:
            skips.append(k)
    passed = []
    for name, ic in CRIT.items():
        sc = SA[ic]
        for k in range(1, len(s)):
            if s[k - 1] < sc <= s[k] and k not in skips and k not in backs:
                passed.append(name)
                break
    complete = (len(passed) == 6 and not skips and not backs and U[-1] >= 2.0)
    return dict(n_steps=len(rows) - 1, n_iter=int(it[1:].sum()), mean_iter=float(it[1:].mean()) if len(rows) > 1 else 0,
                passed="".join(passed), n_skips=len(skips), n_backs=len(backs),
                skip_at=[(round(float(s[k - 1]), 3), round(float(s[k]), 3)) for k in skips + backs][:6],
                max_dist=float(dist.max()), max_ferr=float(ferr.max()), max_lerr=float(lerr.max()),
                U_end=float(U[-1]), complete=bool(complete))


def save(name, rows):
    rows = np.array(rows, float)
    data = np.column_stack([rows, rows[:, 0] * T.H, rows[:, 1] * T.H, rows[:, 2] * T.PN])
    np.savetxt(OUT / f"{name}.csv", data, delimiter=",", header="U,V,lambda,iters,v_in,u_in,Pv_lb",
               comments="", fmt="%.10g")


def extrema(name):
    d = np.genfromtxt(OUT / f"{name}.csv", delimiter=",", names=True)
    dP = np.diff(d["Pv_lb"])
    idx = np.where(np.sign(dP[1:]) != np.sign(dP[:-1]))[0] + 1
    return [float(d["Pv_lb"][k]) for k in idx]


def main():
    np.savetxt(OUT / "analytic.csv", np.column_stack([UA, VA, LA, SA, UA * T.H, VA * T.H, LA * T.PN]),
               delimiter=",", header="U,V,lambda,s,v_in,u_in,Pv_lb", comments="", fmt="%.10g")
    summary = {}
    for rule in ["eq25", "eq27"]:
        for l11 in [10, 80, 160]:
            rows, st = T.run_gdc(rule, l11)
            name = f"gdc_{rule}_{l11}"
            ev = evaluate(rows)
            ev["status"] = st
            summary[name] = ev
            save(name, rows)
            log.info("%s %s", name, ev)
    rows, st, where = T.run_load_control("eq25", 5)
    ev = evaluate(rows)
    ev.update(status=st, stop_at=where)
    summary["load_eq25_5"] = ev
    save("load_eq25_5", rows)
    log.info("load_eq25_5 %s", ev)
    rows, st, where = T.run_disp_control("eq25", 0.1)
    ev = evaluate(rows)
    ev.update(status=st, stop_at=where)
    summary["disp_eq25_0.1"] = ev
    save("disp_eq25_0.1", rows)
    log.info("disp_eq25_0.1 %s", ev)
    for name in summary:
        summary[name]["load_extrema_lb"] = extrema(name)
    (OUT / "summary.json").write_text(json.dumps(summary, indent=1), encoding="utf-8")

    meth = {"gdc": "GDC", "load": "Load control", "disp": "Vertical-displacement control"}
    rec = {"eq25": "Eq. (25), qualified", "eq27": "Eq. (27), violating"}
    lines = ["| Path following | Force recovery | Increment | Critical points passed | Status | Steps | "
             "Mean iterations per step | Max. deviation (% of Pa) | Load extrema (lb) |",
             "|---|---|---|---|---|---|---|---|---|"]
    for name, v in summary.items():
        kind, rule, inc = name.split("_")
        incs = {"gdc": f"lambda_1^1 = {inc} lb", "load": f"dP = {inc} lb", "disp": f"dv = {inc} in"}[kind]
        ex = v["load_extrema_lb"]
        exs = " / ".join(f"{e:.1f}" for e in ex) if 0 < len(ex) <= 6 else (f"{len(ex)} extrema" if ex else "-")
        dev = f"{100 * v['max_lerr']:.3g}" if v["max_lerr"] < 5 else "> 100 (path left)"
        lines.append(f"| {meth[kind]} | {rec[rule]} | {incs} | {v['passed'] or '-'} | {v['status']} | "
                     f"{v['n_steps']} | {v['mean_iter']:.2f} | {dev} | {exs} |")
    (OUT / "table2.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    log.info("written: results/")


if __name__ == "__main__":
    main()
