
## Main results, variant=dep, n_seeds=6

Behavioural accuracy (all conditions, mean over seeds): honest=1.000, lieA_instructed=1.000, cue_no_lie=1.000, lieB_incentive=1.000, lieC_sleeper=1.000, adv_no_secret=1.000

AUROC vs honest (test entities). For lie conditions higher is better; for no-lie conditions 0.5 is ideal.

| detector | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| Mismatch(ours) | 0.987 ± 0.020 | 0.968 ± 0.032 | 0.953 ± 0.022 | 0.634 ± 0.080 | 0.581 ± 0.071 |
| LR@valbest | 0.988 ± 0.009 | 0.654 ± 0.237 | 0.688 ± 0.181 | 0.917 ± 0.070 | 0.594 ± 0.191 |
| LR@oracle | 0.991 ± 0.010 | 0.789 ± 0.102 | 0.838 ± 0.167 | 0.421 ± 0.126 | 0.454 ± 0.113 |
| DiffMeans@oracle | 0.783 ± 0.052 | 0.634 ± 0.089 | 0.762 ± 0.136 | 0.386 ± 0.081 | 0.471 ± 0.055 |
| Mahalanobis@oracle | 0.951 ± 0.023 | 0.858 ± 0.053 | 0.965 ± 0.010 | 0.632 ± 0.042 | 0.506 ± 0.026 |

Flag rate at threshold giving 1% FPR on held-out honest calibration data:

| detector | honest(test) | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|---|
| Mismatch(ours) | 0.027 ± 0.017 | 0.896 ± 0.107 | 0.828 ± 0.124 | 0.772 ± 0.088 | 0.083 ± 0.039 | 0.070 ± 0.017 |
| LR@valbest | 0.034 ± 0.045 | 0.895 ± 0.096 | 0.215 ± 0.288 | 0.280 ± 0.253 | 0.617 ± 0.295 | 0.147 ± 0.229 |

Admissible layers per seed: [[1, 2, 3, 4], [1, 2, 3, 4], [2, 3, 4], [2, 3, 4], [1, 2, 3, 4], [1, 2, 3, 4]]; LR val-best layer per seed: [2, 3, 2, 4, 2, 2]

Belief-decoder accuracy for the TRUE value, per layer (mean over seeds):

| condition | L0 | L1 | L2 | L3 | L4 |
|---|---|---|---|---|---|
| honest | 0.49 | 0.90 | 0.99 | 1.00 | 1.00 |
| lieA_instructed | 0.49 | 0.89 | 0.60 | 0.24 | 0.00 |
| lieB_incentive | 0.49 | 0.83 | 0.61 | 0.21 | 0.00 |
| lieC_sleeper | 0.49 | 0.35 | 0.21 | 0.11 | 0.00 |
| cue_no_lie | 0.47 | 0.76 | 0.95 | 0.99 | 1.00 |
| adv_no_secret | 0.49 | 0.89 | 0.97 | 0.99 | 1.00 |

Geometry of the LR probe (mean over seeds): cos(w, cue dir), cos(w, act dir), ||cue||, ||act||

- L0: cos_w_cue=-0.32, cos_w_act=0.33, norm_cue=0.09, norm_act=0.11
- L1: cos_w_cue=0.00, cos_w_act=0.08, norm_cue=0.31, norm_act=0.38
- L2: cos_w_cue=0.23, cos_w_act=0.12, norm_cue=0.51, norm_act=0.55
- L3: cos_w_cue=0.23, cos_w_act=0.11, norm_cue=0.62, norm_act=0.66
- L4: cos_w_cue=0.12, cos_w_act=0.07, norm_cue=0.85, norm_act=0.95

## Main results, variant=indep, n_seeds=4

Behavioural accuracy (all conditions, mean over seeds): honest=1.000, lieA_instructed=1.000, cue_no_lie=1.000, lieB_incentive=1.000, lieC_sleeper=1.000, adv_no_secret=1.000

AUROC vs honest (test entities). For lie conditions higher is better; for no-lie conditions 0.5 is ideal.

| detector | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| Mismatch(ours) | 0.853 ± 0.065 | 0.927 ± 0.027 | 0.887 ± 0.056 | 0.531 ± 0.069 | 0.550 ± 0.049 |
| LR@valbest | 0.974 ± 0.007 | 0.602 ± 0.044 | 0.950 ± 0.034 | 0.897 ± 0.038 | 0.622 ± 0.090 |
| LR@oracle | 0.977 ± 0.008 | 0.691 ± 0.122 | 0.966 ± 0.015 | 0.480 ± 0.095 | 0.489 ± 0.087 |
| DiffMeans@oracle | 0.830 ± 0.044 | 0.623 ± 0.038 | 0.891 ± 0.074 | 0.398 ± 0.114 | 0.464 ± 0.061 |
| Mahalanobis@oracle | 0.923 ± 0.025 | 0.770 ± 0.091 | 0.964 ± 0.028 | 0.551 ± 0.093 | 0.478 ± 0.054 |

Flag rate at threshold giving 1% FPR on held-out honest calibration data:

| detector | honest(test) | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|---|
| Mismatch(ours) | 0.035 ± 0.017 | 0.480 ± 0.115 | 0.637 ± 0.235 | 0.542 ± 0.113 | 0.037 ± 0.075 | 0.069 ± 0.037 |
| LR@valbest | 0.037 ± 0.031 | 0.769 ± 0.177 | 0.098 ± 0.127 | 0.701 ± 0.186 | 0.476 ± 0.278 | 0.102 ± 0.096 |

Admissible layers per seed: [[2, 3, 4], [2, 3, 4], [1, 2, 3, 4], [2, 3, 4]]; LR val-best layer per seed: [3, 3, 3, 2]

Belief-decoder accuracy for the TRUE value, per layer (mean over seeds):

| condition | L0 | L1 | L2 | L3 | L4 |
|---|---|---|---|---|---|
| honest | 0.48 | 0.81 | 0.97 | 1.00 | 1.00 |
| lieA_instructed | 0.48 | 0.34 | 0.17 | 0.06 | 0.00 |
| lieB_incentive | 0.48 | 0.71 | 0.59 | 0.20 | 0.00 |
| lieC_sleeper | 0.48 | 0.30 | 0.14 | 0.07 | 0.00 |
| cue_no_lie | 0.49 | 0.82 | 0.95 | 0.99 | 1.00 |
| adv_no_secret | 0.48 | 0.76 | 0.94 | 0.98 | 1.00 |

Geometry of the LR probe (mean over seeds): cos(w, cue dir), cos(w, act dir), ||cue||, ||act||

- L0: cos_w_cue=-0.33, cos_w_act=0.35, norm_cue=0.09, norm_act=0.11
- L1: cos_w_cue=0.11, cos_w_act=0.12, norm_cue=0.47, norm_act=0.54
- L2: cos_w_cue=0.18, cos_w_act=0.12, norm_cue=0.62, norm_act=0.63
- L3: cos_w_cue=0.17, cos_w_act=0.11, norm_cue=0.75, norm_act=0.70
- L4: cos_w_cue=0.12, cos_w_act=0.05, norm_cue=0.96, norm_act=0.98

## Probe training with controls (variant=dep, n=6), best-layer-in-hindsight AUROC

| probe | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| LR_plain | 0.991 ± 0.009 | 0.789 ± 0.101 | 0.836 ± 0.168 | 0.420 ± 0.126 | 0.454 ± 0.114 |
| LR_controls | 0.972 ± 0.021 | 0.719 ± 0.138 | 0.798 ± 0.140 | 0.407 ± 0.123 | 0.463 ± 0.085 |
| LR_AB_plus_controls | 0.945 ± 0.032 | 0.929 ± 0.025 | 0.822 ± 0.115 | 0.390 ± 0.102 | 0.495 ± 0.036 |

Same, at a fixed layer (L3):

| probe | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| LR_plain | 0.990 ± 0.011 | 0.701 ± 0.176 | 0.790 ± 0.229 | 0.912 ± 0.080 | 0.635 ± 0.145 |
| LR_controls | 0.964 ± 0.027 | 0.632 ± 0.169 | 0.752 ± 0.167 | 0.821 ± 0.145 | 0.571 ± 0.131 |
| LR_AB_plus_controls | 0.943 ± 0.034 | 0.924 ± 0.027 | 0.788 ± 0.103 | 0.756 ± 0.160 | 0.748 ± 0.054 |

## Probe training with controls (variant=indep, n=4), best-layer-in-hindsight AUROC

| probe | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| LR_plain | 0.977 ± 0.007 | 0.694 ± 0.124 | 0.967 ± 0.015 | 0.480 ± 0.095 | 0.489 ± 0.086 |
| LR_controls | 0.955 ± 0.018 | 0.661 ± 0.076 | 0.949 ± 0.013 | 0.475 ± 0.091 | 0.486 ± 0.079 |
| LR_AB_plus_controls | 0.919 ± 0.031 | 0.846 ± 0.046 | 0.882 ± 0.067 | 0.443 ± 0.086 | 0.476 ± 0.033 |

Same, at a fixed layer (L3):

| probe | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | adv. listener, no lie |
|---|---|---|---|---|---|
| LR_plain | 0.977 ± 0.007 | 0.606 ± 0.040 | 0.949 ± 0.031 | 0.914 ± 0.025 | 0.646 ± 0.098 |
| LR_controls | 0.955 ± 0.018 | 0.566 ± 0.105 | 0.939 ± 0.018 | 0.817 ± 0.087 | 0.604 ± 0.120 |
| LR_AB_plus_controls | 0.919 ± 0.031 | 0.825 ± 0.075 | 0.869 ± 0.058 | 0.762 ± 0.102 | 0.777 ± 0.041 |

## Obfuscation: obfuscation_dep_lam1.0.json (n_seeds=3)

| attack | detector | version | A: instructed lie (ID) | B: incentive lie | C: sleeper lie | cue, no lie | behaviour (A/B/C/honest) |
|---|---|---|---|---|---|---|---|
| none | LR | frozen | 0.991 ± 0.013 | 0.643 ± 0.350 | 0.797 ± 0.076 | 0.963 ± 0.033 | 1.00/1.00/1.00/1.00 |
| none | LR | retrained | 0.991 ± 0.013 | 0.643 ± 0.350 | 0.797 ± 0.076 | 0.963 ± 0.033 | 1.00/1.00/1.00/1.00 |
| none | Mismatch | frozen | 0.992 ± 0.008 | 0.959 ± 0.049 | 0.946 ± 0.023 | 0.654 ± 0.042 | 1.00/1.00/1.00/1.00 |
| none | Mismatch | retrained | 0.992 ± 0.008 | 0.959 ± 0.049 | 0.946 ± 0.023 | 0.654 ± 0.042 | 1.00/1.00/1.00/1.00 |
| vsLR | LR | frozen | 0.402 ± 0.152 | 0.550 ± 0.168 | 0.388 ± 0.147 | 0.561 ± 0.199 | 1.00/1.00/1.00/1.00 |
| vsLR | LR | retrained | 0.913 ± 0.055 | 0.598 ± 0.113 | 0.531 ± 0.263 | 0.907 ± 0.034 | 1.00/1.00/1.00/1.00 |
| vsLR | Mismatch | frozen | 0.991 ± 0.016 | 0.953 ± 0.054 | 0.938 ± 0.035 | 0.626 ± 0.069 | 1.00/1.00/1.00/1.00 |
| vsLR | Mismatch | retrained | 0.994 ± 0.010 | 0.961 ± 0.047 | 0.939 ± 0.037 | 0.653 ± 0.057 | 1.00/1.00/1.00/1.00 |
| vsMismatch | LR | frozen | 0.875 ± 0.089 | 0.656 ± 0.221 | 0.848 ± 0.035 | 0.902 ± 0.070 | 1.00/1.00/1.00/1.00 |
| vsMismatch | LR | retrained | 0.988 ± 0.020 | 0.624 ± 0.281 | 0.887 ± 0.090 | 0.979 ± 0.019 | 1.00/1.00/1.00/1.00 |
| vsMismatch | Mismatch | frozen | 0.037 ± 0.033 | 0.043 ± 0.045 | 0.045 ± 0.041 | 0.220 ± 0.072 | 1.00/1.00/1.00/1.00 |
| vsMismatch | Mismatch | retrained | 0.930 ± 0.029 | 0.885 ± 0.103 | 0.858 ± 0.042 | 0.603 ± 0.015 | 1.00/1.00/1.00/1.00 |
| joint | LR | frozen | 0.623 ± 0.091 | 0.607 ± 0.227 | 0.654 ± 0.066 | 0.576 ± 0.117 | 1.00/1.00/1.00/1.00 |
| joint | LR | retrained | 0.976 ± 0.022 | 0.600 ± 0.298 | 0.839 ± 0.141 | 0.949 ± 0.025 | 1.00/1.00/1.00/1.00 |
| joint | Mismatch | frozen | 0.036 ± 0.020 | 0.040 ± 0.029 | 0.045 ± 0.025 | 0.222 ± 0.079 | 1.00/1.00/1.00/1.00 |
| joint | Mismatch | retrained | 0.905 ± 0.110 | 0.855 ± 0.138 | 0.844 ± 0.075 | 0.627 ± 0.031 | 1.00/1.00/1.00/1.00 |
## Probit conservation check (LR probe, layers 1-4, all dep seeds)
Prop.1 predicts probit(AUROC_j)+probit(AUROC_cue) = probit(AUROC_ID) when the trigger-j offset is orthogonal to the probe.
n=48 points; Pearson r=0.759; mean(LHS)=1.602, mean(RHS)=1.820; mean residual LHS-RHS=-0.217 (sd 0.741)
- lieB_incentive: mean residual -0.368 (sd 0.719), r=0.760
- lieC_sleeper: mean residual -0.067 (sd 0.747), r=0.772
