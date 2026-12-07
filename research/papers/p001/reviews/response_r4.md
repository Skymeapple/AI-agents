# Response to Round-4 Review

We thank the reviewer for a careful review, including an independent reproduction and two sets of independent calculations (the noise fraction and the allocation-drift sizes). Both turned out to be right, and both changed the paper.

## 0. Diagnosis and the new contribution

**Why the paper was not a strong accept.** Novelty and significance were scored 5. The reviewer's diagnosis was accurate:
- Theorem 2 applies a standard technique.
- "Public evidence cannot settle it" was close to the premise.
- The "next growth point" half was a measurement prescription without data.

Patching would not change any of this. We asked what an expert would *not* already know. The answer we pursued is that the *other* half of the slowdown debate, curvature ("the exponent is falling"), has a precise and directional confound with the irreducible loss. That confound can be tested on public data, and the public data bear on the debate.

**New contributions in this revision**, all run here; outputs are in `results/`.

1. **Theorem 3 (floor–exponent confounding, §3.4).**
   - On a one-recipe ladder, $\partial_E\ln L=\rho(u)e^{\kappa u}/R_0$ *exactly*, while the exponent parameters contribute $\rho\cdot\{1,u,u^2\}$.
   - Consequences:
     - (i) the variance inflation from leaving $E$ free is $1/(1-r^2)$, a closed-form partial correlation;
     - (ii) a falling exponent and a higher floor are equivalent to second order, with exchange rate $\Delta E=|\Delta d|R_0/(\gamma^2\ln10)$;
     - (iii) $\varphi\approx5.1/(\gamma W)$, and the $E$-free resolution scales as $\sigma/(\gamma\bar\rho\sqrt kW^3)$.
   - Verification (Exp. 29, Table 7): the leading-order forms are within 0.2–4% of exact Fisher values for $W\le3$ and within 13% at $W=6$. The exchange rate predicts the $E$ shift of a refit to within 3–20%.
2. **The confound has a direction (§5.3, Table 8).** $E$ is bounded above by the smallest observed loss, so the ridge is asymmetric.
   - Under no drift, global least-squares fits report a falling exponent in 64–74% of replicates.
   - A Wald "slowing" test rejects in 40–51% of replicates at nominal 5% wherever it can fire.
   - LR and $F$ tests keep size 0.02–0.06.
   - To our knowledge this is new. It is directly relevant to claims based on broken power laws or curvature.
3. **Public-ladder evidence (§5.4, Tables 9–10, Fig. 12).** This answers Q3. We extracted the released compute-optimal ladders and seed study of Porian et al. (2024) and verified that re-extraction from a fresh clone reproduces our CSVs byte for byte.
   - All eight disjoint primary ladders have $\hat d<0$. The calibrated null reproduces this ($P(\hat d<0)=0.52$–$0.70$), and the combined one-sided $p$ is 0.35.
   - The two clean tuned ladders bound the drift to within $\pm0.010$ per decade.
   - Law-free compute multipliers show that recipe levers are strongly scale-dependent. The warm-up fix is worth 2.4–2.7× at $2.5\times10^{16}$ FLOP and 1.0× at $2.6\times10^{19}$. Tuned constant-LR goes from 3.1–3.3× better to about 2× worse than cosine decay. The two datasets agree to about 10%.
   - These are the first data in the paper on the "next growth point" half of the question.

The paper is retitled and rewritten around these results ("Floor or Slowdown?"). Theorems 1–2 are kept, recalibrated and shortened.

## 1. Major issues

### Major 1: the Theorem 2 headline is not "most favourable to detection", and it is a minimax statement

**We agree, and we have done the reviewer's Q1 analysis** (new Exp. 28).

- **Noise fraction.** Richer classes (Chinchilla form plus polynomial surfaces in $(\log N,\log D)$, degrees 2–6) give ddof-corrected residual SDs of $6.26$, $5.15$, $4.35$, $4.24$ and $4.25\times10^{-3}$; BIC picks degree 4. The nearest-neighbour rough SD is $3.92\times10^{-3}$. The reviewer's 27%-noise estimate ($3.9\times10^{-3}$) is confirmed.
- **Theorem 2 at that noise.** No test detects, uniformly over any class containing the Chinchilla form, penalties below 3.3–3.7× at $5\times10^{26}$ FLOP and 3.8–4.3× at $9.4\times10^{26}$ FLOP (50% power). At 80% power these are 5.4–6.2× and 6.6–7.8×. See Table 3b, new rows.
- **Wording.**
  - The abstract, §1, §5.1, §6 and §8 now state the range: about 3–4× at the estimated noise, and 7.7–9.7× if the misfit is noise.
  - "Most favourable to detection" is used only with the explicit proviso that the smooth structure is modelled at no cost.
  - "No analysis can detect" is replaced by "no test detects uniformly over the class". Remark *Scope* in §3.3 states that the bound concerns the least-favourable alternative.
  - The phrases "information-theoretically invisible … whatever the analysis" and "the reason is not methodological" are removed.
- **Remaining limitation.** Whether a realistic richer class actually recovers the information is open, and we say so in §7.

### Major 2: the four-rung ladder is fragile to allocation drift, and its feasibility is optimistic

**We agree, and we have quantified it** (Exp. 29d, Table 11). The numbers reproduce the reviewer's calculation:
- fixed $M\in\{20,100,1000\}$: $|V|\le1.3\times10^{-4}$, size 0.050–0.051;
- $M$ drifting 20→100, 200 and 600: $V=+0.011$, $+0.022$ and $+0.044$, with size 0.12, 0.21 and 0.46 at $\sigma=10^{-4}$;
- top rung over-trained 5×: $V=-0.085$, which masks a 50%-power break completely (power 0.00).

Changes to the paper:
- **Assumptions.** Assumptions (A1)–(A3) are now part of Proposition 5's statement. We recommend fixed-$M$ ladders, which preserve the null; this answers Q2.
- **Unknown $\sigma$.** We added the $k$-rung $F$ test, which estimates $\sigma$ from the residuals. Its size is 0.05–0.06, but its power is low with few residual dof: 8% against $d=-2\,\mathrm{sd}_{\rm Fisher}$ at $k=6$, and 28% at $k=12$. Replicate seeds are recommended.
- **Feasibility.** We added real seed-noise anchors from Porian et al.: $5.4\times10^{-4}$–$1.2\times10^{-3}$ at 3.6–33M parameters, which is 5–10× above $10^{-4}$. We state that ladder feasibility at the frontier is conditional, and we no longer write "would settle the exponent question".

### Major 3: significance is bounded

This was the binding constraint, and it is what the new contributions address (Section 0).
- *Nearer the frontier.* The paper now gives (a) a theorem about the curvature half of the debate, with no counterpart in the earlier revisions; (b) a directional bias result that affects how published curvature claims should be read (prediction P3); and (c) real public ladder data on both the exponent question and lever values.
- *Applying the machinery to data closer to the frontier.* The reviewer suggested this. The Porian ladders reach only $2.6\times10^{19}$ FLOP, and we say so (§7). They are, however, the only public multi-recipe, one-recipe-per-ladder, compute-optimal ladders with released seeds that we found.
- *Ho et al.* We still do not re-analyse Ho et al.'s compute-equivalent estimates. Our law-free multipliers are a direct small-scale measurement of the same quantity, and they show the scale dependence that such estimates would have to model.

## 2. Minor issues

| issue | action |
|---|---|
| Ho et al. version mismatch | We could not open the NeurIPS proceedings PDF from this environment, so we cannot verify the 9.6× figure. The reference now quotes the arXiv v1 range (3–46×), which a web search confirms, and says the figures are from v1. |
| Gadre noise has one residual dof (ddof = 0) | Stated. The band at the ddof-corrected $5.8\times10^{-3}$ is added: $[0.11,3.4]$ (C4 $[0.14,3.12]$, RedPajama $[0.11,3.40]$, RefinedWeb $[0.12,3.35]$; Exp. 28). The conclusion is weakened to "up to about 3× worse or 9× better". |
| Exp. 25 "own $s$" is an oracle | Stated in §5.1 and Appendix B. The feasible plug-in test has size 0.107. |
| Abstract "rule out" wording | Removed. The abstract now speaks of detection. |
| 0.31–0.44 and 0.047–0.053 | Corrected to 0.31–0.43, and to the Monte Carlo range 0.048–0.052. |
| "Locally minimax" | Qualified as first-order (LAN), with the exact–linear discrepancy stated. |
| SLSQP optimum | Remark added in §3.3: a non-global optimum makes $P_{\rm any}$ conservative. |
| C4 6.9B explanation incomplete | Agreed and stated: the other two 6.9B runs share the changed settings, so we have no complete explanation. |
| Lovelace et al. venue | A web search did not confirm COLM 2026, so we cite the arXiv version only. |

## 3. Things we found ourselves

- **Joint-optimiser artefact.** While developing Exp. 29, a joint four-parameter least-squares fit started near the truth stalled on the $E$–$d$ ridge and understated the spread of $\hat d$. All ladder fits now use a global fitter that profiles over $E$ and refines every local minimum (`horizon.fit_ladder`; documented in §4). The previous partial Exp. 27 log, produced with a multi-start joint fitter, is superseded.
- **Size of the Porian rerun.** The non-tuned Porian ladders misfit any smooth saturating law at their smallest budgets. Their residual SDs are 2.6–9.5× the reported per-budget SDs. We report this, and show that the null result on slowing is unchanged when the two smallest budgets are dropped (combined $p=0.31$), while the combined $F$ signal of misfit disappears (0.020 → 0.137).

## 4. Reproducibility

New scripts: `prep_porian_data.py`, `exp27_public_ladders.py`, `exp28_noise_calibrated_bound.py`, `exp29_floor_exponent_confounding.py`, and the ladder fitter in `horizon.py`. The run script is `results/run_logs/run_all_r4.sh`. Outputs are `results/exp27_*`, `exp28_*`, `exp29_*` and `fig12_public_ladders.png`. On a shared 4-core machine, Exps. 27 and 29 take about 30 minutes each, and Exp. 28 about 3 minutes. Every number in the revision traces to these outputs or to a cited source.
