# RBR review benchmarks

Source code, input data and computed equilibrium paths of the two benchmarks in Section 2.4 of

> X. Liu, H. Xu, D.-S. Yang, Y. Xu, Y.-B. Yang, *Review of rigid body rule in computational nonlinear analysis of
> framed structures with excursion to looping postbuckling response* (under review).

**Note.** Only this README and the LICENSE are published at present. The source code, input data and computed results listed below will be released after the paper is accepted.

Both benchmarks use the generalized displacement control (GDC) method of Yang and Shieh (1990) with Updated
Lagrangian elements. The truss example compares a rigid-body-qualified force recovery with one that violates the
rigid body rule (RBR) under the same GDC procedure; the arch example traces the looping path with the
rigid-body-qualified force recovery.

## Contents

```
truss/                         two-member truss (Python)
  truss_gdc.py                 element, force recoveries, closed-form path, GDC / load / displacement control
  run_truss.py                 all runs of Table 2 and the data of Fig. 9
  plot_truss.py                plot of Fig. 9 from the CSV files
  results/                     computed paths (CSV), summary.json, table2.md
arch/                          semicircular arch (MATLAB)
  setup_paths.m                adds src/ and lib/ to the MATLAB path
  run_arch.m                   all runs reported in the paper
  plot_arch.py                 plot of Fig. 10 from the CSV files (Python)
  src/                         arch model, GDC step, path tracking, post-processing
  lib/                         2-D frame element routines (force recovery, geometric stiffness, assembly)
  results/                     computed paths (CSV), summary.csv, comparison tables
```

## Requirements

- Python 3.10 with NumPy 1.26, SciPy 1.15, Matplotlib 3.10 and pandas 2.2 (versions used for the results).
- MATLAB R2022b (no toolbox required).

## Usage

```
cd truss
python run_truss.py        # under 1 min
python plot_truss.py

cd arch
matlab -batch "setup_paths; run_arch"     # about 3 min
python plot_arch.py
```

## Correspondence with the paper

### Two-member truss (Section 2.4, Table 2, Fig. 9)

Truss of Yang and Shieh (1990), load case 1 (horizontal load 0.05 times the vertical load), EA = 1884.694 lb,
one truss element per member. Reference: closed-form path of Pecknold et al. (1985), with four limit points
(a, c, d, f) and two snap-back points (b, e).

| Run (`truss/results/`) | Path following | Force recovery | Increment |
|---|---|---|---|
| `gdc_eq25_10`, `gdc_eq25_80`, `gdc_eq25_160` | GDC | Eq. (25) of Leu and Yang (1990), rigid-body-qualified | lambda_1^1 = 10, 80, 160 lb |
| `gdc_eq27_10`, `gdc_eq27_80`, `gdc_eq27_160` | GDC | Eq. (27) of Leu and Yang (1990), violates the RBR | lambda_1^1 = 10, 80, 160 lb |
| `load_eq25_5` | load control | Eq. (25) | dP = 5 lb |
| `disp_eq25_0.1` | vertical-displacement control | Eq. (25) | dv = 0.1 in |

`table2.md` lists the number of steps, the mean number of iterations per step, the maximum deviation from the
closed-form path (in % of the first limit load Pa = 418.9 lb) and the load extrema of each run. The CSV columns
are the normalized displacements U = v/H and V = u/H, the normalized load, the number of iterations of the step,
the displacements v and u (in) and the vertical load Pv (lb). The column "Critical points passed" of
`table2.md` is an automatic check: a critical point counts as passed when the nearest points of two consecutive
converged states on the closed-form path enclose it in arc length, without a jump or a step back. It does not
look at the size of the deviation, so for `gdc_eq27_160` it also lists e, although the path has left the
closed-form curve after d (deviation above 100 % of Pa; Table 2 of the paper reports a-d), and for
`disp_eq25_0.1` it lists a and f, while the jump at b skips the loop b-e. Fig. 9 shows `analytic`, `gdc_eq25_80`,
`gdc_eq27_10` and `gdc_eq27_80`.

### Semicircular arch (Section 2.4, Fig. 10)

Two-hinged semicircular arch of Yang and Shieh (1990): span 100 in, radius 50 in, E = 2000 psi, A = 10 in^2,
I = 1 in^4 (this retains the ratio EI/(EA L^2) = 1e-5 of Harrison 1978), GDC with lambda_1^1 = 0.1 and residual
tolerance 1e-8.

| Run (`arch/results/`) | Load | Mesh | lambda_1^1 | Use in the paper |
|---|---|---|---|---|
| `E1_E2000_RBR_Ne26_lam0.1` | at the node adjacent to the crown (offset pi/50) | 26 elements | 0.1 | Fig. 10, limit and snap-back points, iterations |
| `E1_E2000_RBR_Ne26_lam0.05` | same | 26 elements | 0.05 | effect of halving lambda_1^1 |
| `E1_E2000_RBR_Ne50_lam0.1` | same | 50 elements | 0.1 | effect of mesh refinement |
| `E5_E2000_RBR_Ne20_lam0.1`, `E5_E2000_RBR_Ne26_lam0.1` | at the crown | 20 and 26 elements | 0.1 | comparison with Xu and Mirmiran (1997) and Harrison (1978) |

`summary.csv` gives, for each run, the number of steps, the load turning (limit) points `load_turning_P`, the
number of displacement turning (snap-back) points, and the mean number of iterations per step (`avg_n_pass`).
`fig8_comparison.csv` and `fig7_comparison.csv` compare the computed limit loads with the values lettered in
Figs. 8 and 7 of Yang and Shieh (1990). The CSV of each run contains the load `lambda_total` (lb), the crown and
load-point displacements, the current stiffness parameter `GSP`, the number of iterations and the residual norm
of every converged step.

## Reproducibility

The results in `truss/results/` and `arch/results/` were produced with the commands above (Python 3.10.16,
MATLAB R2022b on Windows) and agree with the values reported in the paper.

## License

MIT License, see `LICENSE`.

## References

- Harrison HB (1978) Post-buckling behaviour of elastic circular arches. Proc Inst Civ Eng 65:283-98.
  https://doi.org/10.1680/iicep.1978.2946
- Leon SE, Lages EN, de Araujo CN, Paulino GH (2014) On the effect of constraint parameters on the generalized
  displacement control method. Mech Res Commun 56:123-9. https://doi.org/10.1016/j.mechrescom.2013.12.009
- Leu LJ, Yang YB (1990) Effects of rigid body and stretching on nonlinear analysis of trusses. J Struct Eng
  116:2582-98. https://doi.org/10.1061/(ASCE)0733-9445(1990)116:10(2582)
- Pecknold DA, Ghaboussi J, Healey TJ (1985) Snap-through and bifurcation in a simple structure. J Eng Mech
  111:909-22. https://doi.org/10.1061/(ASCE)0733-9399(1985)111:7(909)
- Xu Z, Mirmiran A (1997) Looping behavior of arches using corotational finite element. Comput Struct
  62:1059-71. https://doi.org/10.1016/S0045-7949(96)00300-8
- Yang YB, Shieh MS (1990) Solution method for nonlinear problems with multiple critical points. AIAA J
  28:2110-6. https://doi.org/10.2514/3.10529
