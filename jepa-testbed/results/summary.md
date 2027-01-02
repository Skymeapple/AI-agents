## T1 deep linear networks

### wide: lambda = [0.5, 0.8, 1.2, 1.8, 2.7, 4.0], rho = [0.95, 0.9, 0.8, 0.7, 0.6, 0.5]
| objective | L | init | Spearman(t*, lambda) | Spearman(t*, rho) | Spearman(t*, theory) |
|---|---|---|---|---|---|
| mae | 1 | assumption-4.1 | -0.845 ± 0.000 | 0.845 ± 0.000 | – |
| mae | 1 | gaussian | -0.899 ± 0.038 | 0.899 ± 0.038 | – |
| mae | 2 | assumption-4.1 | -0.971 ± 0.000 | 0.971 ± 0.000 | 0.971 ± 0.000 |
| mae | 2 | gaussian | -0.971 ± 0.031 | 0.971 ± 0.031 | 0.971 ± 0.031 |
| mae | 3 | assumption-4.1 | -0.986 ± 0.000 | 0.986 ± 0.000 | 0.986 ± 0.000 |
| mae | 3 | gaussian | -0.952 ± 0.014 | 0.952 ± 0.014 | 0.952 ± 0.014 |
| mae | 4 | assumption-4.1 | -0.986 ± 0.000 | 0.986 ± 0.000 | 0.986 ± 0.000 |
| mae | 4 | gaussian | -0.966 ± 0.030 | 0.966 ± 0.030 | 0.966 ± 0.030 |
| jepa | 1 | assumption-4.1 | -1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 |
| jepa | 1 | gaussian | -0.208 ± 0.557 | 0.208 ± 0.557 | 0.208 ± 0.557 |
| jepa | 2 | assumption-4.1 | -1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 |
| jepa | 2 | gaussian | 0.561 ± 0.153 | -0.561 ± 0.153 | -0.561 ± 0.153 |
| jepa | 3 | assumption-4.1 | -1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 |
| jepa | 3 | gaussian | 0.699 ± 0.207 | -0.699 ± 0.207 | -0.699 ± 0.207 |
| jepa | 4 | assumption-4.1 | -1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 |
| jepa | 4 | gaussian | 0.710 ± 0.051 | -0.710 ± 0.051 | -0.710 ± 0.051 |

wide/assumption-4.1: H1a PASS, H1b FAIL, H1c FAIL (Spearman(t*,rho) L=1 +1.00 -> L=4 +1.00)

wide/gaussian: H1a PASS, H1b FAIL, H1c PASS (Spearman(t*,rho) L=1 +0.21 -> L=4 -0.71)

### narrow: lambda = [1.0, 1.1, 1.2, 1.3, 1.4, 1.5], rho = [0.95, 0.9, 0.8, 0.7, 0.6, 0.5]
| objective | L | init | Spearman(t*, lambda) | Spearman(t*, rho) | Spearman(t*, theory) |
|---|---|---|---|---|---|
| mae | 1 | assumption-4.1 | -0.655 ± 0.000 | 0.655 ± 0.000 | – |
| mae | 1 | gaussian | -0.862 ± 0.024 | 0.862 ± 0.024 | – |
| mae | 2 | assumption-4.1 | -0.828 ± 0.000 | 0.828 ± 0.000 | 0.828 ± 0.000 |
| mae | 2 | gaussian | -0.567 ± 0.296 | 0.567 ± 0.296 | 0.567 ± 0.296 |
| mae | 3 | assumption-4.1 | -0.878 ± 0.000 | 0.878 ± 0.000 | 0.878 ± 0.000 |
| mae | 3 | gaussian | 0.080 ± 0.612 | -0.080 ± 0.612 | -0.080 ± 0.612 |
| mae | 4 | assumption-4.1 | -0.878 ± 0.000 | 0.878 ± 0.000 | 0.878 ± 0.000 |
| mae | 4 | gaussian | 0.014 ± 0.495 | -0.014 ± 0.495 | -0.014 ± 0.495 |
| jepa | 1 | assumption-4.1 | -1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 |
| jepa | 1 | gaussian | 0.593 ± 0.097 | -0.593 ± 0.097 | -0.593 ± 0.097 |
| jepa | 2 | assumption-4.1 | -1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 |
| jepa | 2 | gaussian | 0.734 ± 0.110 | -0.734 ± 0.110 | -0.734 ± 0.110 |
| jepa | 3 | assumption-4.1 | -0.257 ± 0.000 | 0.257 ± 0.000 | 0.886 ± 0.000 |
| jepa | 3 | gaussian | 0.699 ± 0.207 | -0.699 ± 0.207 | 0.119 ± 0.551 |
| jepa | 4 | assumption-4.1 | 0.657 ± 0.000 | -0.657 ± 0.000 | 0.943 ± 0.000 |
| jepa | 4 | gaussian | 0.696 ± 0.058 | -0.696 ± 0.058 | 0.313 ± 0.257 |

narrow/assumption-4.1: H1a FAIL, H1b FAIL, H1c PASS (Spearman(t*,rho) L=1 +1.00 -> L=4 -0.66)

narrow/gaussian: H1a FAIL, H1b FAIL, H1c PASS (Spearman(t*,rho) L=1 -0.59 -> L=4 -0.70)

### Gaussian init continued to 40,000,000 steps (PROTOCOL amendment 3)
Features below 0.04 at 400k steps, by class at the end (F settled non-zero, Z zero, U undecided); kick = Z features pushed back to 0.01 and run 2M more steps.
| objective | L | runs | unlearned at 400k | -> F | -> Z | -> U | kicked: stable / unstable / neither | all features: F / Z / U | F within 3% of theory | max grad entry |
|---|---|---|---|---|---|---|---|---|---|---|
| jepa | 1 | 6 | 7 | 0 | 7 | 0 | 5 / 2 / 0 | 29 / 7 / 0 | 29 of 29 | 2.7e-15 |
| jepa | 2 | 6 | 16 | 0 | 15 | 1 | 15 / 0 / 0 | 20 / 15 / 1 | 20 of 20 | 4.1e-11 |
| jepa | 3 | 6 | 20 | 5 | 15 | 0 | 15 / 0 / 0 | 21 / 15 / 0 | 10 of 21 | 7.4e-09 |
| jepa | 4 | 6 | 26 | 9 | 13 | 4 | 13 / 0 / 0 | 19 / 13 / 4 | 1 of 19 | 1.6e-08 |
| mae | 1 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 | 36 / 0 / 0 | 36 of 36 | 2.6e-15 |
| mae | 2 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 | 36 / 0 / 0 | 36 of 36 | 2.3e-15 |
| mae | 3 | 6 | 0 | 0 | 0 | 0 | 0 / 0 / 0 | 36 / 0 / 0 | 33 of 36 | 2.1e-15 |
| mae | 4 | 6 | 2 | 2 | 0 | 0 | 0 / 0 / 0 | 36 / 0 / 0 | 33 of 36 | 1.3e-15 |

H1d MIXED: of 69 JEPA features below 0.04 at 400k steps, 50 end in Z, 14 in F, 5 in U; 48 of 50 kicked Z features returned to zero.
MAE control: of 2 features below 0.04 at 400k steps, 2 end in F, 0 in Z, 0 in U.

## T2 collapse ablation
| method | seeds | eff_rank | linear | linear_1pct | mlp | feat_std |
|---|---|---|---|---|---|---|
| ijepa_noema | 2 | 13.049 ± 0.015 | 0.696 ± 0.003 | 0.633 ± 0.007 | 0.781 ± 0.007 | 0.389 ± 0.032 |
| ijepa_nosg | 2 | 45.525 ± 0.263 | 0.739 ± 0.001 | 0.577 ± 0.007 | 0.833 ± 0.003 | 0.000 ± 0.000 |
| ijepa | 3 | 26.840 ± 0.553 | 0.936 ± 0.006 | 0.890 ± 0.011 | 0.963 ± 0.002 | 0.597 ± 0.012 |
| ijepa_sigreg | 2 | 6.873 ± 0.085 | 0.712 ± 0.017 | 0.633 ± 0.019 | 0.810 ± 0.010 | 0.150 ± 0.004 |
| ijepa_vicreg | 2 | 54.074 ± 0.118 | 0.698 ± 0.010 | 0.538 ± 0.020 | 0.817 ± 0.002 | 0.002 ± 0.000 |
H2a FAIL
H2b PASS
H2c FAIL
H2d (open): no-EMA rank 13.0, linear 0.696

### LeJEPA as the reference builds it (PROTOCOL amendment 3)
| method | seeds | eff_rank | linear | linear_1pct | mlp | feat_std | pixel_r2 | sec_per_step |
|---|---|---|---|---|---|---|---|---|
| lejepa_ref | 2 | 21.278 ± 0.447 | 0.968 ± 0.003 | 0.939 ± 0.004 | 0.980 ± 0.002 | 0.215 ± 0.013 | 0.423 ± 0.006 | 1.132 ± 0.017 |
| random_rerun | 3 | 33.972 ± 0.686 | 0.787 ± 0.002 | 0.656 ± 0.010 | 0.869 ± 0.002 | 0.141 ± 0.004 | 0.379 ± 0.003 | 0.000 ± 0.000 |
| random | 3 | 33.972 ± 0.686 | 0.787 ± 0.003 | 0.656 ± 0.010 | 0.869 ± 0.002 | 0.141 ± 0.004 | 0.379 ± 0.003 | 0.000 ± 0.000 |
per-seed linear probe, lejepa_ref vs random_rerun: s0 0.972 vs 0.784, s2 0.965 vs 0.786
H2e PASS (seeds [0, 2]: rank 21.3, linear − random = +0.183)
H2f PASS (linear − I-JEPA = +0.032)

## T3 head-to-head
| method | seeds | linear | linear_1pct | mlp | pixel_r2 | eff_rank | sec_per_step |
|---|---|---|---|---|---|---|---|
| ijepa | 3 | 0.936 ± 0.006 | 0.890 ± 0.011 | 0.963 ± 0.002 | 0.547 ± 0.007 | 26.840 ± 0.553 | 0.254 ± 0.023 |
| mae | 3 | 0.933 ± 0.007 | 0.881 ± 0.010 | 0.964 ± 0.004 | 0.572 ± 0.010 | 29.243 ± 0.585 | 0.176 ± 0.014 |
| random | 3 | 0.787 ± 0.003 | 0.656 ± 0.010 | 0.869 ± 0.002 | 0.379 ± 0.003 | 33.972 ± 0.686 | 0.000 ± 0.000 |
| vicreg | 3 | 0.896 ± 0.010 | 0.830 ± 0.016 | 0.929 ± 0.008 | 0.443 ± 0.006 | 23.076 ± 0.210 | 0.400 ± 0.046 |
H3a PASS (I-JEPA − MAE linear = +0.003)
H3b PASS (pixel R² MAE 0.572 vs I-JEPA 0.547)
H3c PASS (gap at 1% labels +0.010 vs all labels +0.003)
H3d PASS (gap under MLP probe -0.001 vs linear +0.003)
  paired I-JEPA − MAE linear: per-seed [-0.008, 0.02, -0.002], paired t-test p = 0.73
  paired I-JEPA − MAE linear_1pct: per-seed [-0.011, 0.034, 0.006], paired t-test p = 0.54
  paired I-JEPA − MAE mlp: per-seed [-0.008, 0.007, -0.0], paired t-test p = 0.88
  paired I-JEPA − MAE pixel_r2: per-seed [-0.04, -0.004, -0.03], paired t-test p = 0.15

## T4 planning
| planner | distractor | seeds | all | near<0.2 | mid0.2-0.5 | far>0.5 | plan_sec |
|---|---|---|---|---|---|---|---|
| oracle | False | 3 | 1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 | 0.001 ± 0.000 |
| oracle | True | 3 | 1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 | 1.000 ± 0.000 | 0.001 ± 0.000 |
| random | False | 3 | 0.080 ± 0.022 | 0.438 ± 0.218 | 0.103 ± 0.051 | 0.000 ± 0.000 | 0.000 ± 0.000 |
| random | True | 3 | 0.080 ± 0.022 | 0.438 ± 0.218 | 0.103 ± 0.051 | 0.000 ± 0.000 | 0.000 ± 0.000 |
| jepa | False | 3 | 0.253 ± 0.012 | 1.000 ± 0.000 | 0.415 ± 0.061 | 0.000 ± 0.000 | 0.007 ± 0.000 |
| jepa | True | 3 | 0.290 ± 0.033 | 0.952 ± 0.067 | 0.484 ± 0.073 | 0.025 ± 0.024 | 0.007 ± 0.000 |
| pixel | False | 3 | 0.293 ± 0.033 | 1.000 ± 0.000 | 0.500 ± 0.098 | 0.012 ± 0.009 | 0.033 ± 0.000 |
| pixel | True | 3 | 0.320 ± 0.008 | 1.000 ± 0.000 | 0.530 ± 0.061 | 0.042 ± 0.046 | 0.034 ± 0.003 |
H4a PASS (pixel near 1.00, far 0.01)
H4b FAIL (far: jepa 0.00 vs pixel 0.01)
H4c PASS (jepa success drop with distractor -0.04)
