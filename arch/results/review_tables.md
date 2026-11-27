# Arch GDC runs

## summary.csv

| run | experiment | param_group | E | A | Iz | Ne | Nn | ndof | ndof_free | load_case | corrector | lambda11 | tol_abs | tol_rel | maxiter | termination | n_steps | P_end | v_crown_end | u_crown_end | n_load_turning | load_turning_P | n_disp_turning | avg_n_pass | max_n_pass | n_nonconv | wall_s | csv |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| E1_E2000_RBR_Ne26_lam0.1 | E1 | E2000 | 2000 | 10 | 1 | 26 | 27 | 81 | 77 | asym_offset_3p6deg | RBR | 0.1 | 1.000e-08 | 1.000e-08 | 30 | Pmax | 8227 | -106.2 | 75.37 | 20.43 | 13 | [5.81107 -8.48253 16.1133 -22.1525 38.3915 -42.6864 -42.6854 -49.7906 64.345 -78.6629 -78.3876 -82.1949 103.679] | 8 | 4.079 | 7 | 0 | 22.7 | E1_E2000_RBR_Ne26_lam0.1.csv |
| E1_E2000_RBR_Ne26_lam0.05 | E1 | E2000 | 2000 | 10 | 1 | 26 | 27 | 81 | 77 | asym_offset_3p6deg | RBR | 0.05 | 1.000e-08 | 1.000e-08 | 30 | Pmax | 1.650e+04 | -106.1 | 75.35 | 20.43 | 13 | [5.81108 -8.48255 16.1133 -22.1523 38.3913 -42.6844 -42.6833 -49.7902 64.3452 -78.656 -78.3773 -82.1912 103.679] | 8 | 3.958 | 5 | 0 | 39.73 | E1_E2000_RBR_Ne26_lam0.05.csv |
| E1_E2000_RBR_Ne50_lam0.1 | E1 | E2000 | 2000 | 10 | 1 | 50 | 51 | 153 | 149 | asym_offset_3p6deg | RBR | 0.1 | 1.000e-08 | 1.000e-08 | 30 | Pmax | 8281 | -106.2 | 77.2 | 19.59 | 13 | [5.80608 -8.47316 16.1075 -19.1339 -19.124 -21.9596 38.4445 -49.451 65.0268 -76.9363 -76.443 -81.0406 104.619] | 8 | 4.059 | 6 | 0 | 42.8 | E1_E2000_RBR_Ne50_lam0.1.csv |
| E5_E2000_RBR_Ne20_lam0.1 | E5 | E2000 | 2000 | 10 | 1 | 20 | 21 | 63 | 59 | sym_crown | RBR | 0.1 | 1.000e-08 | 1.000e-08 | 30 | Pmax | 5065 | 190.2 | 16.47 | 4.807e-15 | 6 | [8.20036 -21.9793 48.7855 -82.3559 131.755 -185.614] | 5 | 4.056 | 6 | 0 | 8.71 | E5_E2000_RBR_Ne20_lam0.1.csv |
| E5_E2000_RBR_Ne26_lam0.1 | E5 | E2000 | 2000 | 10 | 1 | 26 | 27 | 81 | 77 | sym_crown | RBR | 0.1 | 1.000e-08 | 1.000e-08 | 30 | Pmax | 5112 | 190 | 14.59 | 1.032e-12 | 6 | [8.16724 -21.8297 48.2659 -81.5568 128.328 -177.339] | 5 | 4.062 | 6 | 0 | 19.07 | E5_E2000_RBR_Ne26_lam0.1.csv |

## Computed vs printed limit loads, Fig. 8 (asymmetric case)

Reference values: Yang YB, Shieh MS (1990), AIAA J 28(12):2110-2116, p. 2115 (Fig. 8, asymmetric loading), read from the printed figure.

Matching: closest turning point of the same sign after the previous match, tolerance 15 per cent. A blank row is unmatched. The computed path contains small load undulations in addition to the lettered extrema; the raw lists are in summary.csv (load_turning_P) and in the per-run .mat files.

| run | letter | P_ref | P_computed | rel_diff | v_computed | matched_step |
|---|---|---|---|---|---|---|
| E1_E2000_RBR_Ne26_lam0.05.mat | A | 5.817 | 5.811 | -0.001018 | 34.22 | 951 |
| E1_E2000_RBR_Ne26_lam0.05.mat | B | -8.562 | -8.483 | 0.009279 | 77.81 | 3401 |
| E1_E2000_RBR_Ne26_lam0.05.mat | C | 16.13 | 16.11 | -7.898e-04 | 16.19 | 5081 |
| E1_E2000_RBR_Ne26_lam0.05.mat | D | -22.31 | -22.15 | 0.007158 | 79.78 | 7011 |
| E1_E2000_RBR_Ne26_lam0.05.mat | E | 38.32 | 38.39 | 0.001964 | 15.04 | 8651 |
| E1_E2000_RBR_Ne26_lam0.05.mat | F | -51.99 | -49.79 | 0.04235 | 85.11 | 1.050e+04 |
| E1_E2000_RBR_Ne26_lam0.05.mat | G | 62.55 | 64.35 | 0.02867 | 15.62 | 1.198e+04 |
| E1_E2000_RBR_Ne26_lam0.05.mat | H | -84.63 | -82.19 | 0.02881 | 85.32 | 1.367e+04 |
| E1_E2000_RBR_Ne26_lam0.05.mat | I | 105.9 | 103.7 | -0.02142 | 12.43 | 1.519e+04 |
| E1_E2000_RBR_Ne26_lam0.1.mat | A | 5.817 | 5.811 | -0.00102 | 34.29 | 475 |
| E1_E2000_RBR_Ne26_lam0.1.mat | B | -8.562 | -8.483 | 0.009282 | 77.7 | 1700 |
| E1_E2000_RBR_Ne26_lam0.1.mat | C | 16.13 | 16.11 | -7.852e-04 | 16.26 | 2540 |
| E1_E2000_RBR_Ne26_lam0.1.mat | D | -22.31 | -22.15 | 0.007149 | 79.78 | 3504 |
| E1_E2000_RBR_Ne26_lam0.1.mat | E | 38.32 | 38.39 | 0.001972 | 15.11 | 4324 |
| E1_E2000_RBR_Ne26_lam0.1.mat | F | -51.99 | -49.79 | 0.04234 | 85.09 | 5249 |
| E1_E2000_RBR_Ne26_lam0.1.mat | G | 62.55 | 64.34 | 0.02866 | 15.74 | 5990 |
| E1_E2000_RBR_Ne26_lam0.1.mat | H | -84.63 | -82.19 | 0.02876 | 85.29 | 6815 |
| E1_E2000_RBR_Ne26_lam0.1.mat | I | 105.9 | 103.7 | -0.02143 | 12.4 | 7575 |
| E1_E2000_RBR_Ne50_lam0.1.mat | A | 5.817 | 5.806 | -0.001877 | 34.3 | 482 |
| E1_E2000_RBR_Ne50_lam0.1.mat | B | -8.562 | -8.473 | 0.01038 | 77.83 | 1729 |
| E1_E2000_RBR_Ne50_lam0.1.mat | C | 16.13 | 16.11 | -0.001145 | 16.44 | 2579 |
| E1_E2000_RBR_Ne50_lam0.1.mat | D | -22.31 | -21.96 | 0.0158 | 79.89 | 3545 |
| E1_E2000_RBR_Ne50_lam0.1.mat | E | 38.32 | 38.44 | 0.003354 | 15.49 | 4372 |
| E1_E2000_RBR_Ne50_lam0.1.mat | F | -51.99 | -49.45 | 0.04887 | 85.63 | 5295 |
| E1_E2000_RBR_Ne50_lam0.1.mat | G | 62.55 | 65.03 | 0.03956 | 16.2 | 6045 |
| E1_E2000_RBR_Ne50_lam0.1.mat | H | -84.63 | -81.04 | 0.0424 | 85.76 | 6888 |
| E1_E2000_RBR_Ne50_lam0.1.mat | I | 105.9 | 104.6 | -0.01256 | 13.25 | 7643 |

## Computed vs printed limit loads, Fig. 7 (symmetric case)

Reference values: Yang YB, Shieh MS (1990), AIAA J 28(12):2110-2116, p. 2115 (Fig. 7, symmetric loading), read from the printed figure.

Matching: closest turning point of the same sign after the previous match, tolerance 15 per cent. A blank row is unmatched. The computed path contains small load undulations in addition to the lettered extrema; the raw lists are in summary.csv (load_turning_P) and in the per-run .mat files.

| run | letter | P_ref | P_computed | rel_diff | v_computed | matched_step |
|---|---|---|---|---|---|---|
| E5_E2000_RBR_Ne20_lam0.1.mat | B | 8.156 | 8.2 | 0.005439 | 36.69 | 292 |
| E5_E2000_RBR_Ne20_lam0.1.mat | C | -22.94 | -21.98 | 0.04184 | 81.09 | 1232 |
| E5_E2000_RBR_Ne20_lam0.1.mat | D | 47.55 | 48.79 | 0.02596 | 15.28 | 2104 |
| E5_E2000_RBR_Ne20_lam0.1.mat | E | -82.16 | -82.36 | -0.00236 | 88.71 | 2917 |
| E5_E2000_RBR_Ne20_lam0.1.mat | F | 130.6 | 131.8 | 0.008476 | 11.89 | 3707 |
| E5_E2000_RBR_Ne20_lam0.1.mat | G | -182.7 | -185.6 | -0.01571 | 89.03 | 4461 |
| E5_E2000_RBR_Ne26_lam0.1.mat | B | 8.156 | 8.167 | 0.001378 | 36.53 | 292 |
| E5_E2000_RBR_Ne26_lam0.1.mat | C | -22.94 | -21.83 | 0.04836 | 81.21 | 1208 |
| E5_E2000_RBR_Ne26_lam0.1.mat | D | 47.55 | 48.27 | 0.01503 | 15.28 | 2070 |
| E5_E2000_RBR_Ne26_lam0.1.mat | E | -82.16 | -81.56 | 0.007366 | 88.46 | 2882 |
| E5_E2000_RBR_Ne26_lam0.1.mat | F | 130.6 | 128.3 | -0.01775 | 10.38 | 3682 |
| E5_E2000_RBR_Ne26_lam0.1.mat | G | -182.7 | -177.3 | 0.02957 | 91.71 | 4455 |
