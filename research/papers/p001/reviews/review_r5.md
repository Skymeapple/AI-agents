# Review (Round 5): "Floor or Slowdown? Identification Limits for Auditing Pretraining Scaling, with Calibrated Tests on Public Compute-Optimal Ladders"

Reviewer role: independent area-chair-level reviewer. I did not write the paper. Research question: 预训练的扩展定律是否正在放缓？下一个增长点在哪里？

Date of review: 2026-12-07. Version reviewed: `paper.md` ("Revision 4"), with `reviews/response_r4.md`. I read rounds 1–4 and their responses but formed my own judgement of this version.

## 1. Summary

The paper has been restructured around one question: can loss data tell a falling scaling exponent from a higher irreducible loss $E$?

- **Frontier audits (Theorems 1–2, retained).** The Theorem 2 minimax bound is now evaluated at an estimated pure-noise level of $3.9$–$4.4\times10^{-3}$ on the 240 public Chinchilla runs. The result is that no test uniformly detects penalties below 3.3–3.7× at $5\times10^{26}$ FLOP. If all of the misfit is treated as noise, the figure is 7.7×.
- **Theorem 3 (new).** On a one-recipe ladder, $\partial_E\ln L=\rho e^{\kappa u}/R_0$ exactly. Three consequences follow:
  - a second-order equivalence between a falling exponent and a raised floor, with exchange rate $\Delta E=|\Delta d|R_0/(\gamma^2\ln10)$;
  - a closed-form variance inflation $\varphi\approx5.1/(\gamma W)$;
  - an $E$-free drift precision that scales as $W^{-3}$.
- **Directional bias (new, Monte Carlo).** Because $E<\min L$, free-floor fits report a falling exponent in 64–74% of no-drift replicates. A Wald "slowing" test is badly oversized. LR and $F$ tests keep their size.
- **Public ladders (new).** The authors run bootstrap-calibrated $E$-free drift tests on the eight Porian et al. (2024) compute-optimal ladders ($10^{16}$–$2.6\times10^{19}$ FLOP).
  - All eight point estimates are negative. The calibrated combined $p$ is 0.35.
  - The two tuned constant-LR ladders give 95% profile intervals inside $\pm0.010$ per decade.
  - Law-free compute multipliers of recipe changes drift by 0.11–0.25 decades of compute per decade.

## 2. Reproduction

I copied `code/`, `data/` and `results/` to a scratch directory and ran `results/run_logs/run_all_r4.sh`, which runs Exps. 28, 29 and 27 with single-thread BLAS on 4 cores. The full run took about 35 minutes.

| output | comparison with shipped file |
|---|---|
| `exp28_noise_calibrated_bound.json` | byte-identical; log identical up to line order and timings |
| `exp29_floor_exponent.json`, `exp29_log.txt` | byte-identical (log differs only in total wall-clock time) |
| `exp27_public_ladders.json`, `exp27_log.txt` | byte-identical (log differs only in wall-clock time) |
| `fig12_public_ladders.png` | byte-identical |

**Numbers checked against the outputs.** Unless listed under the discrepancies below, all of these match to the stated rounding.

- **Table 3b, new rows.** These include the bracketed Theorem 1 values. The resolvable effective compute is $2.2$–$2.5\times10^{26}$.
- **§5.1.** The polynomial-surface residual SDs are 6.26, 5.15, 4.35, 4.24 and 4.25 ×10⁻³, with BIC choosing degree 4. The nearest-neighbour estimate is $3.92\times10^{-3}$.
- **Table 7, in full.** This covers the "0.2–4% for $W\le3$, 13% at $W=6$" statements and the uniform formula being within 5–11%. The $\gamma$ series is 32.4/16.2/8.9/5.2/3.0 against 34.3/17.1/9.5/5.7/3.4. The $W^{-3}$ factors are 11.8 and 5.8, and the frontier/small-scale ratio is 5.4.
- **Table 8, in full.** Also checked: size-adjusted LR power 0.30–0.54; $F$ rejecting 4–44%; and $F$ power 8% at $k=6$ against 28% at $k=12$.
- **Table 11, in full.**
- **Table 9, in full.** The Fisher-combined $p$ is 0.352 (0.310 after dropping the two smallest budgets). The combined $F$ is 0.020 (0.137 after the drop). The four-rung $\max|z(V)|$ is 1.70.
- **Table 10, every cell and slope.** The derived figures check out: 2.4–2.7×, 1.85×, 3.1–3.3× and 2.0–2.1×.
- **Seed-noise anchors**, including the 95% interval at 33M parameters.
- **Gadre band at the ddof-corrected noise.** It is $[0.108,3.40]$, and "up to about 3× worse or 9× better" follows.

**Independent check of the tuned-ladder profile intervals.** These are the paper's strongest public-data claims. I recomputed the profile RSS with my own code: a dense 800-point $E$ grid on $[0,\min L)$, LM for $(a,g)$ at each $E$, and a finer $d$ grid of step 0.0025. The intervals agree: $[-0.005,+0.005]$ for both tuned ladders, and $[-0.0375,+0.015]$ / $[-0.040,+0.0225]$ for the RW and OWT2 short-warm-up ladders. However, the profile shows *why* the slowing side is so tight. At $d=-0.005$ (RW) and $d=-0.0075$ (OWT2), the profile-optimal $E$ sits on the boundary $E=0$. The lower limit of the interval is set by the constraint $E\ge0$, which is reached quickly because $\gamma\approx0.09$ makes the exchange rate $R_0/(\gamma^2\ln10)$ very large. It is not set by local information. Lower limits fixed by a boundary are legitimate, since $E\ge0$ is a true constraint, but the paper should say this. The Fisher SD of $\hat d$ printed by the same script (0.006 and 0.009) would by itself suggest intervals about twice as wide.

**Small discrepancies.**
- §5.2 says that after the refit "the largest log-residual is 3–6% of the drift's own effect". The Exp. 29 log gives ratios of 2.5–3.7% (for example $1.09\times10^{-4}/4.31\times10^{-3}=2.5\%$). This is harmless, but the stated range is wrong.
- The English abstract says the leading-order $\varphi$ is within 13% of the exact value. The Chinese abstract says 12% (不超过 12%). Make them consistent; 13% is correct (5.67 against 5.04).
- The response letter says the exchange rate predicts the $E$ shift "within 3–20%". The paper reports only the $5\times10^{26}$ rows (3–20% there as well: 0.0057/0.0059 to 0.0190/0.0237). The $10^{22}$ rows (0.130 against 0.163) belong in the text as well, because they show second-order equivalence degrading when $\rho$ is large.

**Verdict on reproducibility.** Every number in the new sections traces to code output. All three new experiments and the new figure reproduce byte for byte, and the data extraction is documented, including a safe unpickler and a pinned commit. This remains exemplary.

## 3. Proofs, checked line by line

- **Theorem 3(i).** At $d=0$, $R=R_0e^{-\kappa u}$, so $\partial_E\ln L=1/L=\rho e^{\kappa u}/R_0$. The $(a,g,d)$ scores $\ln10\,\rho(1,-u,-u^2/2)$ are correct. Every column carries the factor $\rho_i$, so the Fisher information is a Gram matrix in the $\rho^2$-weighted inner product. The variance ratio is the standard partial-correlation identity, $1/(1-r^2)$ after projecting out $\{1,u\}$. **Correct.**
- **Theorem 3(ii).** Holding $L$ fixed requires $\delta\ln R=-(\Delta E/R_0)e^{\kappa u}$. Matching the Taylor coefficients up to $u^2$ gives $(\Delta a,\Delta g,\Delta d)=\frac{\Delta E}{R_0\ln10}(-1,\kappa,\kappa^2)$, with a cubic remainder. The sign reading is consistent: data with $d<0$ are fitted by M0 with a *higher* $\hat E$, and in M1 a lower floor pairs with a falling exponent. The exchange rate $|\Delta d|R_0/(\gamma^2\ln10)$ is correct. **Correct.**
- **Theorem 3(iii).** The projected $E$-column is $\tfrac{\kappa^2}{2}p_2+\tfrac{\kappa^3}{6}(cp_2+p_3)+O(\kappa^4)$. The sine of its angle with $p_2$ is $\kappa\|p_3\|/(3\|p_2\|)$. The residual norm of the $d$-column is $\tfrac{\ln10}{2}\cdot\tfrac{\kappa}{3}\|p_3\|$, so $\mathrm{sd}(\hat d)=6\sigma/(\ln10\,\kappa\|p_3\|)$.
  - For the uniform design, the monic Legendre norms on $[-h,h]$ are $\|p_2\|^2\propto 4h^4/45$ and $\|p_3\|^2\propto4h^6/175$. This gives $\varphi\approx 6\sqrt{175/45}/(\kappa W)=11.83/(\kappa W)=5.14/(\gamma W)$.
  - With $\|p_3\|=\sqrt k\,\bar\rho\,W^3/(4\sqrt{175})$, $\mathrm{sd}(\hat d)\approx59.9\,\sigma/(\gamma\bar\rho\sqrt kW^3)$.
  - I reproduced both constants. **Correct.**
- **"$\varphi$ applies to every regular estimator."** True locally, in the Fisher sense. However, §5.3 and my profile check above both show that the global behaviour departs strongly from the local behaviour: the ridge is asymmetric, the boundary $E\ge0$ binds, and the intervals are narrower than the Fisher SD. The reading should say "locally".
- **Theorems 1–2 and the "larger classes" remark.** A minimax bound attained at $\theta_0,\theta_1\in\Theta$ holds for any $\Theta'\supseteq\Theta$. Using the post-modelling noise level for $\Sigma$ is a modelling choice the paper now states openly. The pure-noise SD is itself an estimate, and its uncertainty (for example a bootstrap of the degree-4 residual SD) is not propagated into Table 3b. This is minor.
- **Proposition 5 with assumptions A1–A3.** Correct. The allocation-drift numbers (Table 11) reproduce my round-4 calculation exactly.

There are no mathematical errors. Theorem 3 is a clean, correct and useful identity.

## 4. References (spot-checked by web search, prioritising entries added or relied on since round 4)

| reference | result |
|---|---|
| Porian et al. (2024), NeurIPS 2024, arXiv:2406.19146 | Exists, and the description of the three factors is correct. **However**, the paper's own text (arXiv HTML v4, cost discussion) states that with constant or fixed-length (Kaplan-style) cosine schedules, "we can extract performance at different FLOP values from the same run". This bears directly on the validity of §5.4 (Major 1). |
| *Improving Data-Constrained Scaling with Hyperparameter Transfer and Ensembling*, arXiv:2610.37842 | Exists, and the title matches. Authors are omitted in the reference list; add them. |
| Xu, Wu, Cho, Hu & Wang (2026), arXiv:2606.06888 | Exists (first author Zhiwei Xu), and the title matches. |
| Kim, Kotha, Liang & Hashimoto (2025), arXiv:2509.14786 | Exists. The authors and title are correct. |
| Pearce & Song (2024), TMLR, arXiv:2406.12907 | Exists. TMLR 2024 is correct. |
| Choshen, Zhang & Andreas (2025), ICML 2025, arXiv:2410.11840 | Exists (PMLR 267:10683–10699). |
| Kricheli et al. (2026), Ho et al. (2024), Gadre et al. (2025), Lu (2026), Qin et al. (2026), Bryant & Liu (2026), Le Cam (1973) | Verified in round 4. I did not re-verify them. |

No reference is fabricated or misdescribed.

**Novelty search.** I searched for floor–exponent confounding, irreducible-loss identifiability and saturation bias in scaling-law fits.
- That an unmodelled or misestimated floor biases fitted exponents and creates apparent curvature is standard teaching. Statistical physics has the analogous corrections-to-scaling trade-off.
- I found no prior statement of the exact score identity, the closed-form $\varphi$, the explicit exchange rate, or the $W^{-3}$ law for the $E$-free drift. Theorem 3 is a genuine, if modest, formalisation of folklore.
- The asymmetric-ridge bias toward "slowing" is new as a quantified statement, as far as I can find.
- The finding that recipe levers are scale-dependent multipliers is much less novel than presented. The central result of Porian et al. is that warm-up, last-layer FLOP accounting and optimizer tuning *change the fitted scaling exponents*. Expressing the same data as $P_{XY}(C)$ is a useful re-presentation of a known finding, not a new empirical result. The related-work section and §5.4 should credit this explicitly.

## 5. Status of round-4 issues

| round-4 issue | status |
|---|---|
| Major 1: Theorem 2 headline not "most favourable"; minimax wording | **Resolved.** Exp. 28 estimates the noise fraction, and the headline is now a range (3.3–3.7× to 7.7×) with uniform-over-class wording. |
| Major 2: four-rung ladder fragile to allocation drift; feasibility | **Resolved.** Table 11, assumptions A1–A3, the $F$ test for unknown $\sigma$ and real seed anchors are all added. |
| Major 3: significance bounded | **Partly addressed.** Theorem 3 and §5.3 give a genuinely new angle on the curvature half of the debate. The public-ladder evidence, however, sits at $10^{16}$–$10^{19}$ FLOP, and its validity has a new problem (Major 1 below). |
| Minor: Ho et al. version | Resolved (arXiv v1 range quoted and labelled). |
| Minor: Gadre noise ddof | Resolved. |
| Minor: Exp. 25 oracle; "rule out" wording; 0.31–0.43; 0.048–0.052; LAN; SLSQP; C4 6.9B; Lovelace venue | All resolved. |

## 6. Strengths

1. **Theorem 3 is the best result the paper has had.** It is exact, short and correct, and it states precisely why curvature-based slowdown claims are claims about $E$. The exchange rate and $\varphi\approx5/(\gamma W)$ are memorable and immediately usable.
2. **The directional bias is a useful practical warning,** and it comes with a valid alternative: calibrated LR or $F$ tests, or a parametric bootstrap.
3. **First calibrated look at public ladders.** The paper does this rather than arguing in the abstract. It reports the negative point estimates honestly, together with their calibrated null.
4. **Responsiveness.** Both round-4 majors were addressed with new computation, not rewording.
5. **Reproducibility.** Everything reproduces byte for byte.

## 7. Weaknesses

### Major

1. **The Porian ladder rungs are not independent runs, and some ladders are not one-recipe ladders in the sense Theorem 3 and the bootstrap assume.**
   - Porian et al. state that with constant-LR and fixed-length (Kaplan-style) cosine schedules, performance at different FLOP budgets is extracted from the *same* training run. That covers 6 of the 8 primary ladders: the tuned constant-LR ladders and the long- and short-warm-up "Kaplan cosine" ladders.
   - Each rung $L^*(C)$ is therefore an interpolated iso-FLOP minimum built from intermediate checkpoints of runs shared with the neighbouring rungs.
   - The consequence is that the rung errors are strongly and positively correlated along $C$. Smooth, low-frequency errors are exactly what mimics or masks curvature. A parametric bootstrap with iid noise at the residual SD (Exp. 27) is not calibrated for such errors, and the direction of the miscalibration is unknown.
   - The headline "95% interval inside $\pm0.010$ per decade" for the tuned ladders uses an $F$ profile with iid errors and $k-4=8$ residual dof. Under correlated errors, the residual SD of $7.5\times10^{-4}$ (close to the reported per-budget SD) likely *understates* the uncertainty about curvature.
   - For the Kaplan-cosine ladders, a checkpoint at budget $C$ sits at a schedule-dependent point of a cosine whose length is not matched to $C$. The effective recipe (the LR state at evaluation) can therefore vary systematically along the ladder. This violates the paper's own assumptions A1/A3: "one recipe" and "per-rung recipe deviations well below $\sigma$". It would also contribute to the large misfit of those ladders, 7–9.5× the reported SD.
   - The paper's statement that "these 8 ladders use disjoint runs" is true *across* ladders. It does not address dependence *within* a ladder.
   - **Required.**
     - State the checkpoint-sharing structure.
     - Use a dependence-aware calibration, for example resampling whole training runs (model sizes) and recomputing every iso-FLOP minimum, which the released per-run data should allow.
     - Report the tuned-ladder intervals under that calibration.
     - Make the Chinchilla-cosine ladders, which are the ones with independent runs per budget, the primary evidence.
     - Say that the lower limit of the tuned-ladder interval is set by the boundary $E\ge0$ (§2 above).

2. **The Wald-test result uses an oracle standard error, and the abstract does not say so.**
   - In Exp. 29, the Wald statistic divides by the Fisher SD *at the true parameters* (`dh / sdF`), and the caption of Table 8 says so. The abstract and §1 ("rejects in 40–51% … at the nominal 5% level"; "8–10 times its nominal rate") and the practical conclusion in §5.3 ("what one expects to see about half the time with no slowdown at all") present it as the behaviour of a practitioner's test.
   - A practitioner uses the plug-in SE at the fitted parameters. On the ridge, where $\hat E$ has dropped, that SE can be very different, and plausibly much larger.
   - The bias in $P(\hat d<0)$ (64–74%) is estimator-level and stands. The oversizing claim needs to be redone with the plug-in SE, or qualified as an oracle result in the abstract.

3. **Significance for the research question is still bounded, and the "next growth point" answer partly restates Porian et al.**
   - The public evidence on the exponent stops at $2.6\times10^{19}$ FLOP, seven decades below the frontier. The answer "no calibrated evidence of a falling exponent" is therefore a statement about small models.
   - It is combined with Theorem 2, which shows that the frontier cannot be audited from public data. The paper is honest about both points, but together they mean the paper establishes what public loss data *cannot* show, plus a modest small-scale null.
   - The lever-drift result is the paper's only data on "next growth points". It is a re-expression of the main finding of Porian et al. (that these recipe factors change scaling exponents), and it is confounded:
     - The warm-up correction matters only at small scale by construction, because the long warm-up is a fixed token count that becomes a negligible fraction at large budgets.
     - The const-LR comparison mixes tuning with the absence of decay, as the paper admits.
     - No uncertainty is propagated (§7 admits this too).
   - P5 ("more than 1.25× per decade") holds with a margin of 1.29 against 1.25 for the weakest lever.
   - The paper is a careful methods paper with a new identity. It does not yet deliver a top-venue answer to "where is the next growth point".

### Minor

- **Boundary behaviour.** Report the profile-optimal $\hat E$ along the interval, and note which interval ends are set by the boundary.
- **Fisher SD against the profile.** For the non-tuned ladders, the printed Fisher SD of $\hat d$ (0.044–0.081) is about twice as wide as the profile intervals. Explain the discrepancy (global nonlinearity, bounded $E$), or drop the Fisher SD from the text.
- **Skewness of the null.** The bootstrap null of $\hat d$ is strongly right-skewed. For example, the RW long-warm-up null has median −0.036 but a 90% range of $[-0.057,+0.121]$. "Biased toward slowing" holds for the median and the sign probability, not necessarily for the mean. Say so, because P3 is phrased in terms of sign frequency, which is fine.
- **Uncertainty of the noise estimate.** Give a confidence interval for the pure-noise SD and carry it into Table 3b.
- **Small numeric statements.** §5.2 says "3–6%"; the log gives 2.5–3.7%. The Chinese abstract says 12%; the correct figure is 13%. Add the $10^{22}$ exchange-rate rows (20% error at $d=-0.02$).
- **Reference 11.** Add the authors.
- **Credit to Porian et al.** In §2 and §5.4, credit them explicitly with the finding that these recipe factors alter scaling exponents.
- **Abstract length.** The English abstract is about 450 words, long for NeurIPS. Theorems 1–2 could be compressed to one sentence.

## 8. Questions for the authors

1. Can the per-run curves in the Porian release be resampled by model size, with the iso-FLOP minima recomputed, to give a dependence-aware null and intervals? Does the tuned-ladder $\pm0.010$ survive?
2. With the plug-in SE, what is the Wald size in Table 8?
3. Restricted to the two Chinchilla-cosine ladders (independent runs per budget), what are $\hat d$, its interval and $p_{\rm slow}$? These are already in Table 9, but they should be primary.

## 9. Scores

| criterion | score (1–10) |
|---|---|
| Novelty | 6 |
| Rigor | 6 |
| Correctness | 7 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **6 (borderline; a good TMLR paper, below the NeurIPS main-track bar as it stands)** |

## 10. Decision

**Major revision.**

The theory is correct, and Theorem 3 is a real addition. Every number reproduces byte for byte, and both round-4 majors are resolved. The new public-data section is the paper's main empirical claim, but its calibration assumes independent rungs and a constant recipe along each ladder, and the source paper says neither holds for six of the eight ladders. The "8–10× oversized Wald test" headline also relies on an oracle SE.

Neither problem requires new theory. Both require a re-analysis before the empirical headlines can stand:
- a run-level, dependence-aware bootstrap;
- the Chinchilla-cosine ladders as the primary evidence;
- a plug-in-SE Wald test.

If the null result survives that re-analysis, the paper would be a solid 6–7.
