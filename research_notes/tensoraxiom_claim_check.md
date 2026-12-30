# TensorAxiom: check of the published claims (as of 30 December 2026)

Method note: TensorAxiom is a physics foundation model that TensorWorld released on 2026-12-23. **The model itself was not run.** This note tests the published evidence only. The official report page, the GeoPT paper and the DrivAerML paper were read directly. The report's data-sources page is on a blocked host and was not read, so train/test splits are unchecked. Tags: [CLAIM] = stated by TensorWorld, not independently verified; [CHECKED] = read directly in the named source; [COMPUTED] = calculated here from published figures; [SECONDARY] = from a third-party review.

## Takeaway

The headline accuracy arithmetic is correct, but the claims are not proven. All accuracy and speed results are self-reported, and no independent replication was found. Three points matter most:

- The 39.30% median error reduction is against models trained from scratch. Against GeoPT, the team's own earlier model, the median reduction is 18.2%.
- The speed comparison sets 8 GPUs against 1,536 CPU cores. The GPU name shown on the page is not the GPU that was used.
- "Industrial-grade accuracy" has no stated threshold. Relative L2 error is above 5% on 15 of the 30 tasks.

## 1. Availability

- [CHECKED] The report offers only "Request access" and "Contact us" — [TensorAxiom report](https://research.tensorworld.com/blog/tensoraxiom).
- [CHECKED] On 2026-12-30, Hugging Face model and dataset searches for "tensoraxiom" and "tensorworld" returned nothing. A GitHub repository search for "tensoraxiom" also returned nothing.
- [SECONDARY] DClaw also found no public weights, repository or licence text — [DClaw review](https://dclawai.com/zh/tools/tensoraxiom/).

## 2. Verdict by claim

| Claim | Verdict | Basis |
|---|---|---|
| Lowest error on all 30 tasks | Consistent with their data | Per-task errors embedded in the report page |
| 39.30% median error reduction | Arithmetic correct; baseline is training from scratch | Recomputed, section 3 |
| Industrial-grade accuracy | Not shown | No threshold given |
| 1,000x faster than classical solvers | Not like for like | Section 5 |
| Applies to all physical simulation tasks | Not shown | 30 tasks, each separately fine-tuned; zero-shot is a stated future goal |
| Real-world validation | Weak | Section 6 |

## 3. Accuracy, recomputed

The report page embeds errors for each task, which allows the summary figures to be recomputed.

| Quantity | Report [CLAIM] | Recomputed [COMPUTED] |
|---|---|---|
| Median error, scratch | 0.074988 | 0.074988 |
| Median error, GeoPT | 0.062832 | 0.062832 |
| Median error, TensorAxiom | 0.048601 | 0.048601 |
| Median per-task reduction, GeoPT vs scratch | 21.82% | 21.82% |
| Median per-task reduction, TensorAxiom vs scratch | 39.30% | 39.30% |
| Median per-task reduction, TensorAxiom vs GeoPT | not found | 18.21% (range 2.4% to 41.7%) |

- [COMPUTED] TensorAxiom is lowest on 30 of 30 tasks. Its error is above 5% on 15 tasks, above 10% on 4 and below 1% on 6.
- [CHECKED] No repeat runs or error bars were found for the accuracy results. This matters most where the lead over GeoPT is small: AhmedML (2.4%), WindsorML (3.4%), PoreML (3.4%), Bionic Fish (3.9%) and DrivAerML (4.3%).
- [CHECKED] Three metric labels raise the question of whether the scores are truly held out: Shifted Spheres ("validation set"), LithoBench-PDE ("development set") and RoboCFD-4D ("Val68"). The labels alone do not prove that tuning used these sets.
- [CHECKED] PoreML and RoboCFD-4D are scored on the first three frames only.

## 4. Baseline cross-check

Four tasks also appear in the [GeoPT paper](https://arxiv.org/html/2602.20399v2). The paper columns show the 32-layer models from its Table 6. The report does not say here which model size it used, so exact agreement is not expected.

| Task | Scratch, report | Scratch, paper | GeoPT, report | GeoPT, paper |
|---|---|---|---|---|
| DrivAerML | 0.0898 | 0.0839 | 0.0665 | 0.0687 |
| NASA-CRM | 0.0963 | 0.0989 | 0.0850 | 0.0851 |
| Car-Crash | 0.1873 | 0.1905 | 0.1622 | 0.1657 |
| AirCraft | 0.0602 | 0.1153 | 0.0428 | 0.0836 |

- The first three tasks agree closely, so there is no sign of weakened baselines there.
- AirCraft errors are about half the paper's. A different split, training size or metric could explain this, but the cause was not established.

## 5. Speed

- [CLAIM] 45.25 s for TensorAxiom against about 40 hours for OpenFOAM on 1,536 CPU cores.
- [CHECKED] The 40-hour figure is real. It is the typical run time in the [DrivAerML paper](https://arxiv.org/html/2408.11969v2), not a run timed by TensorWorld alongside its model.
- [COMPUTED] The ratio is about 3,180x in wall-clock time. The report says both "1,000x" and "several thousand times".
- [CHECKED] The hardware is labelled "8 × H100". The label's tooltip reads: "H100 is the display name. The median of three warm runs was measured on 8 GPUs of a different model." The actual GPU is not named there.
- The comparison leaves out pretraining, fine-tuning and the solver runs needed to create fine-tuning data. A fair figure would spread those costs over the number of predictions made.

## 6. Physical tests

- **Circuit board:** [CLAIM] mean absolute error of 0.072 °C on 1,292 points. The model was calibrated on part of the same infrared image, so this tests interpolation within one image, not prediction of a new board.
- **Car wind tunnel:** the report describes smoke patterns and gives no measured drag figure.
- **Car simulation:** [CLAIM] TensorAxiom predicted 16.19% lower *pressure* drag; OpenFOAM gave 14.89% lower *total* drag. These are different quantities, so they do not directly validate each other.
- **Airfoil wind tunnel:** the report says drag is "much lower" at the same lift-to-drag ratio but gives no number in the text.
- **Hook load test:** [CLAIM] the optimized hook opened about 57% less in one recording. This supports the design improvement, but is a single test and not a check of predicted against measured displacement.

## 7. What would count as proof

1. Obtain access and choose the test cases independently, including geometries and conditions TensorWorld has not seen.
2. Agree an error limit for each engineering quantity before testing (for example drag, peak stress or peak temperature), not only relative L2 error.
3. Fine-tune TensorAxiom, GeoPT and a scratch model on the same data, with several random seeds each.
4. Score them against independent solver runs, and against physical measurements where possible.
5. Report total cost, including fine-tuning data, on named hardware.

## Appendix: errors for all 30 tasks

Relative L2 error as embedded in the report page [CLAIM]; reductions are [COMPUTED]. Sorted by TensorAxiom error, highest first. Task and domain names follow the embedded data. Page retrieved 2026-12-30, SHA-256 `909b0d330f77b3c89559ac3f8abd35ecbd01ede33e025a78e42f1cb98e39d78e`.

| Task | Domain | Metric | Scratch | GeoPT | TensorAxiom | vs scratch | vs GeoPT |
|---|---|---|---|---|---|---|---|
| Shifted Spheres | Exploration | Pressure, validation set | 0.3124 | 0.1876 | 0.1675 | 46.4% | 10.7% |
| Car-Crash | Racing | Full mesh, joint fields | 0.1873 | 0.1622 | 0.132 | 29.6% | 18.6% |
| Glioma | Biomedicine | Displacement vector | 0.1608 | 0.141 | 0.1235 | 23.2% | 12.4% |
| PoreML | Exploration | Velocity, first three frames | 0.1306 | 0.1248 | 0.1206 | 7.7% | 3.4% |
| LithoBench-PDE | Lithography | Complex field, development set | 0.1843 | 0.1636 | 0.09542 | 48.2% | 41.7% |
| RoboCFD-4D | Robotics | Volume velocity, first three frames (Val68) | 0.1176 | 0.1128 | 0.0949 | 19.3% | 15.9% |
| FinHeat | Chips | Spatial field | 0.1856 | 0.1007 | 0.09418 | 49.3% | 6.4% |
| WindsorML | Racing | Macro average | 0.1032 | 0.09298 | 0.08984 | 12.9% | 3.4% |
| Underfill | Chips | Three fields over 64 frames | 0.1327 | 0.1259 | 0.08542 | 35.6% | 32.1% |
| Bionic Fish | Marine Engineering | Water velocity vector | 0.1108 | 0.08712 | 0.08368 | 24.5% | 3.9% |
| NASA-CRM | Aerospace | Full mesh, joint fields | 0.09626 | 0.08497 | 0.07389 | 23.2% | 13.0% |
| PyBaMM | Energy Storage | Current density (Δj) | 0.1375 | 0.1079 | 0.06918 | 49.7% | 35.9% |
| DrivAerML | Racing | Full mesh, joint fields | 0.08976 | 0.06649 | 0.06364 | 29.1% | 4.3% |
| PET-Grasp | Robotics | Bottle von Mises stress | 0.1192 | 0.0832 | 0.0626 | 47.5% | 24.8% |
| Warped-IFW | Aerospace | Window average, equal weight per geometry | 0.05961 | 0.05917 | 0.05437 | 8.8% | 8.1% |
| AhmedML | Racing | Macro average | 0.04926 | 0.04391 | 0.04284 | 13.0% | 2.4% |
| HiLiftAeroML | Aerospace | Three-field average | 0.08995 | 0.06751 | 0.0404 | 55.1% | 40.2% |
| DeepJEB | Aerospace | Displacement vector | 0.05124 | 0.04133 | 0.03606 | 29.6% | 12.7% |
| AirCraft | Aerospace | Full mesh, joint fields | 0.06022 | 0.04278 | 0.03602 | 40.2% | 15.8% |
| Suboff | Marine Engineering | Macro average | 0.04378 | 0.03408 | 0.02364 | 46.0% | 30.6% |
| Hohlraum | Energy | Scalar flux | 0.05804 | 0.03598 | 0.0224 | 61.4% | 37.7% |
| CanCrush | Mechanical Engineering | Displacement vector | 0.0448 | 0.0274 | 0.0213 | 52.5% | 22.3% |
| Rotor37 | Energy | Three flow fields | 0.03338 | 0.0226 | 0.01378 | 58.7% | 39.0% |
| Single-Vessel Flow | Biomedicine | Macro average | 0.03788 | 0.01846 | 0.01337 | 64.7% | 27.6% |
| LaptopStand | Mechanical Engineering | Displacement vector | 0.03184 | 0.01177 | 0.009674 | 69.6% | 17.8% |
| Ship Propeller | Marine Engineering | Pressure coefficient | 0.006769 | 0.005454 | 0.005012 | 26.0% | 8.1% |
| LFP-Electrode | Energy Storage | Lithium filling fraction | 0.00747 | 0.006264 | 0.004748 | 36.4% | 24.2% |
| Multi-topology | Chips | Macro average | 0.01088 | 0.004884 | 0.003483 | 68.0% | 28.7% |
| PCB | Electronics | Temperature field | 0.006763 | 0.003703 | 0.002283 | 66.2% | 38.3% |
| QuantizeHeat | Chips | Macro average | 8.619e-05 | 6.695e-05 | 5.307e-05 | 38.4% | 20.7% |

## Sources

- [TensorAxiom report](https://research.tensorworld.com/blog/tensoraxiom), TensorWorld, 2026-12-23
- [GeoPT paper](https://arxiv.org/html/2602.20399v2), arXiv 2602.20399
- [DrivAerML paper](https://arxiv.org/html/2408.11969v2), arXiv 2408.11969
- [DClaw review](https://dclawai.com/zh/tools/tensoraxiom/) [SECONDARY]
