# Review (Round 3): "How Much Slowdown Can a Loss Curve Hide? A Compute-Equivalent Audit Ceiling for Pretraining Scaling Laws"

Reviewer role: independent area-chair-level reviewer. I did not write the paper. Research question: 预训练的扩展定律是否正在放缓？下一个增长点在哪里？

Date of review: 2026-12-06.

## 1. Summary

The paper has been re-scoped since round 2. Its central object is the *compute-equivalent resolution* of a loss comparison.

- **Theorem 1.** Write any deviation from the frontier $L^*=E+GC^{-\gamma}$ as a compute penalty $P$. A one-sided Gaussian test with log-scale uncertainty $s$ can certify at most $C_{\rm cert}(C)=(G/((1+k)R+kE))^{1/\gamma}$, with $k=e^{zs}-1$. This is bounded by an "audit ceiling" $C^\dagger=(G/kE)^{1/\gamma}$, which has elasticity $-1/\gamma$ in $s$.
- **Corollary 1.** For forecast checks, $s_\infty\ge\mathrm{sd}(\ln\hat E)$.
- **Applications.**
  - For the public Chinchilla law, $C^\dagger$ is $1.3$–$7.6\times10^{26}$ FLOP. A nonparametric bootstrap bound says that a $5\times10^{26}$ run landing on the forecast certifies only $1.3$–$3.8\times10^{25}$ FLOP.
  - Chinchilla-form fits to the small Gadre et al. runs miss the 6.9B runs by up to 8%, which is several times in compute.
  - A design law gives $\mathrm{sd}(\ln\hat E)\propto\sigma_b K^{-0.38}$, with anchors for $\sigma_b$.
  - An "$E$-free" three-rung ladder test (Proposition 4).
- **Retained.** The round-1 and round-2 material (in-sweep break test, data-wall audit) is condensed.

The answer to the research question is that public loss data cannot tell whether frontier pretraining has slowed. Growth levers, which are compute multipliers, can only be measured by matched contrasts.

## 2. Reproduction

I copied `code/` and `data/` to a scratch directory and reran Exps. 13, 14, 15, 16, 18, 19 and 20 with single-thread BLAS. I did not rerun Exp. 17 (about 46 min), which supplies Table 6 and the §5.6 Huber and fitted-null numbers. I checked those against the shipped `results/exp17_log.txt` only.

- **Exps. 13, 14, 16, 18, 20.** The regenerated JSON outputs are byte-identical to the shipped files. Figures 8, 9 and 10 are also byte-identical.
- **Exps. 15 and 19.** The rerun log prints the same per-target lines as the shipped log. See the addendum at the end for the final byte comparison.

**Numbers checked against the outputs.** All of the following match to the stated rounding:

- Table 2, every entry: $C^\dagger$ $2.47\times10^{33}$, $5.19\times10^{30}$, $5.91\times10^{27}$, $1.16\times10^{26}$; $P_{\min}$ 1.43, 2.74, 17.1, 115; and $C_{\rm cert}$. Also the identity error ($<10^{-14}$) and the elasticities $-5.60/-5.61/-5.67$.
- Table 3, every entry. This covers $\mathrm{sd}(\ln\hat E)$, $C^\dagger$ at 50% and 80% power, $P_{\min}$, the nonlinear certification at $5\times10^{26}$ (3.83e25, 1.25e25, 3.23e25, 4.31e24, 1.10e24, 8.98e24) and the limits.
- Exp. 13: horizon $7.07\times10^{26}$.
- Table 4, every default residual, $z$, $\hat P$ and specification range. "floor" is encoded as $\hat P=0$ in `exp19_gadre_spec.json`.
- The jackknife range $[-0.10,+0.19]$ on C4.
- Correlated-noise anchors: between-bin SD $3.9\times10^{-4}$, within-bin SD $7.5\times10^{-3}$; warm-up gap median $2.4\times10^{-3}$, IQR $1.2$–$4.3\times10^{-3}$; head-count SD median $8.1\times10^{-3}$; cross-dataset correlation 0.87 with shared SD 0.030.
- Table 5, every entry, and the fitted exponents $\sigma_b^{0.995}K^{-0.378}$.
- Exp. 14 Monte Carlo: forecast SD against the delta method, the sizes, and the anti-conservative cells (size up to 0.10).
- Table 7, every entry, and $\mathrm{sd}_\gamma=0.0073$.
- Closed form against Monte Carlo within 0.005, and size 0.045–0.052.
- Size under a constant $P=5$: 0.051–0.053. Size under rung offsets: 0.31–0.41.
- Forecast-check power 0.07–0.08 / 0.27–0.38 against ladder power 0.61 / 1.00.
- Exp. 20: 0.0033, 0.0020, $P=1.68$ and 10, and $P_{\min}$ 1.43 / 1.70 / 2.74 / 4.31.

I found no number in the paper that lacks code or a source behind it. The code is clean, seeded and documented. **Reproducibility remains excellent.**

## 3. Proofs, checked line by line

- **Lemma 1.** Correct: $R(C/P)=P^\gamma R(C)$.
- **Theorem 1.**
  - (i) The mean shift must equal $zs$ under a known-variance Gaussian test. Correct.
  - (ii) $1+k/\rho=((1+k)R+kE)/R$ and $CR^{1/\gamma}=G^{1/\gamma}$ give the closed form. It is monotone, and its limit is $(G/kE)^{1/\gamma}$. Correct.
  - (iii) and (iv) follow directly.
  - (v) $d\ln k/d\ln s=zse^{zs}/(e^{zs}-1)$. Correct.
  - Note that "certify" in (ii) is a minimum-detectable-effect statement at 50% power, not a confidence bound. The paper's nonparametric bound is the one that deserves the word "certify", and the two concepts are sometimes blurred in the abstract.
- **Corollary 1.** Correct as an asymptotic statement. The parenthetical caveat about finite $C$ is appropriate.
- **Corollary 2.** Correct, and essentially a restatement of Lemma 1. "Exactly equally detectable" holds only for single-run residual tests, which the paper says.
- **Proposition 4.**
  - (a) Correct.
  - (b) I rederived $g_2-rg_1=R_0r(1-r10^\delta)(10^\delta-1)$. Correct.
  - (c) $T=(1+r)L_2-L_3-rL_1$ gives the stated delta-method variance, with $\partial T/\partial\gamma=\ln10\,r\,g_1$. Correct.
- **Prop. 3′.** Verified in round 2, unchanged.

There are no errors. The mathematics is, by the authors' own admission, elementary: Theorem 1 is a change of variables plus a known-variance $z$-test.

## 4. References (spot-checked by web search, prioritising those added since round 2)

| reference | result |
|---|---|
| *Improving Data-Constrained Scaling with Hyperparameter Transfer and Ensembling*, arXiv:2610.37842 | Exists (arXiv abstract page, HTML v1). Its content is as described: past work holds hyperparameters fixed, and ensembling is added as a scaling axis. Cited by title only, which is acceptable. |
| Xu et al. 2026, arXiv:2606.06888 | Exists. The title and the SoftQ / "additive Chinchilla misspecified in the data-constrained regime" description are accurate. |
| Gadre et al., arXiv:2403.08540 (ICLR 2025) | Exists. "104 models, 0.011B–6.9B, three distributions, 300× less compute" is accurate. **But see Major 1:** the paper does not tell the reader that Gadre et al.'s own law predicts the 6.9B run to **0.7% relative error**. |
| Epoch AI, "models over 1e25 FLOP" | Grok-3 at 4.6e26 is confirmed on that page. Grok 4 at 5e26 is an Epoch estimate (marked speculative), but it appears in Epoch's database and Grok-4 pages, not clearly on the cited data-insight page. **More importantly, the claim "largest known runs ≈ 4.6–5e26" is stale.** Several sources that cite Epoch's database as of November 2026 report GPT-6 Astra (September 2026) at about 9.4e26 FLOP (range 5e26–2e27, "likely"). I could not open the epoch.ai database page itself to confirm. See Major 4. |
| DeepSeek-AI 2025, Nature, doi:10.1038/s41586-025-09422-z | Correct. |
| Pearce & Song 2024, arXiv:2406.12907 | Exists. It was published in TMLR 2024, which the reference omits (minor). |
| Snell et al. 2024, arXiv:2408.03314 | Correct (ICLR 2025 oral under a slightly different title). |
| Ruan, Maddison & Hashimoto 2024, arXiv:2405.10938 | Correct. |

There are no nonexistent references and no misdescribed claims among those checked. One inconsistency: the text cites "Gadre et al. (2024)", while the reference list gives 2025.

**Missing related work (novelty search).**

- **Ho et al. (2024), *Algorithmic progress in language models* (NeurIPS 2024).** This paper already expresses LM improvements as compute-equivalent gains and reports their very wide uncertainty (for example, a transformer gain of 7.2×, 95% CI 3.3–45.7×). It is the closest prior work on "compute-equivalent measurement and its resolution", and it is not cited.
- **arXiv:2605.08541 (2026), *Tokens-per-Parameter Coverage Is Critical for Robust LLM Scaling Law Extrapolation*.** It proves ill-conditioning and practical unidentifiability of Chinchilla-form coefficients under collinear designs, with closed-form design thresholds. It overlaps directly with §5.3 (non-identified $\hat E$ on a four-size sweep) and with the design law of §5.4.
- **The general observation.** That extrapolation near an asymptote turns small loss errors into large compute errors is widely understood, and course notes routinely flag the irreducible-loss regime as "unreliable for extrapolation".

I did not find the specific closed form $C^\dagger=(G/kE)^{1/\gamma}$ stated elsewhere. My judgement is that the *formalisation* is new but its *content* is a modest step beyond folklore.

## 5. Status of round-2 issues

| round-2 issue | status |
|---|---|
| W1 novelty / significance | Partly addressed by re-scoping. The new centre is clean but elementary (see below). |
| W2 unanchored $\sigma_b$; power vs $K$; confounding | Resolved. The confounding is stated, anchors are added, Table 6 extends my experiment, and the 120×2 discrepancy is reported honestly. |
| W3 unrealistic detection design | Resolved. The forecast design is analysed in closed form and checked by Monte Carlo, and the ladder design is added. |
| W4 mechanism comparison by construction / confounded | Resolved. It is withdrawn and replaced by Corollary 2, with no novelty claimed for data-doubling. |
| W5 "next growth point" | Partly addressed. It is now a measurement statement (a 2× lever moves the log-loss by 0.0033). It is still not an answer to *where* growth comes from. |
| W6 extrapolated Table 7 and calendar | Resolved (moved to the appendix with caveats; the extrapolation caveat is stated). |
| Minor: 71× vs 75×, Huber $\delta_H$, fitted-null power, abstract wording, README, post hoc breakpoints | All resolved. |
| Missing Xu et al. and arXiv:2610.37842 | Resolved (cited and discussed; SoftQ not implemented, which is stated). |

The authors have been exemplary in responsiveness and honesty for three rounds.

## 6. Strengths

1. **A clean, correct, reusable quantity.** "Report $P_{\min}$ or the certification bound alongside the residual" is an actionable recommendation. Theorem 1(iii) gives practitioners a one-line way to see how far a sweep can audit.
2. **The nonparametric certification bound** (Table 3) avoids the Gaussian approximation. It is the most convincing single number in the paper.
3. **Honest validation.** The Monte Carlo study reports where the closed form fails (a plug-in $\sigma_b$ from 12 budgets is anti-conservative), rather than only where it works.
4. **Excellent reproducibility.** The outputs I reran are byte-identical, and every number is tagged.
5. **The design law and ladder** turn a negative result into concrete targets: $\mathrm{sd}(\ln\hat E)\approx10^{-3}$, or per-run noise near $10^{-4}$.

## 7. Weaknesses

### Major

1. **The Gadre et al. analysis uses a weak baseline, and its headline is misleading.**
   - The abstract says Chinchilla-form fits "miss the held-out 6.9B runs by up to 8%", and §5.3 concludes that "this suite … cannot resolve compute penalties smaller than several times". But Gadre et al.'s own fitted law predicts the 6.9B, $M=20$ run to **0.7% relative error** (and the 1.4B, 900B-token run to 0.7%). Their headline numbers are for C4-eval loss, with RedPajama training for the 1.4B run. That is not identical to the paper's in-distribution evaluations, but their Fig. 5 reports small errors across all three training sets. The paper never reports this.
   - The paper's default five-parameter fit is poorly specified. Its *in-sample* residual SD is 2.9% (C4), 4.4% (RedPajama) and 2.4% (RefinedWeb), and it falls to about 1.0–1.2% once the $M<1$ runs are dropped (Exp. 19, spec S1/S2). The bootstrap gives $\mathrm{sd}(\ln\hat E)$ of 4–16, which means $\hat E$ is unidentified.
   - The large compute-equivalent errors and the "reach is zero" conclusion are therefore properties of *the authors' chosen fit*, not of "the suite" or of practice.
   - Fix: compute the compute-equivalent error of Gadre et al.'s *own* published forecasts (their fits are in the repository). At 0.7% with $\rho\approx0.2$ and $\gamma\approx0.1$–$0.17$, this is plausibly $\hat P\approx1.2$–$1.4$, which would reverse the rhetorical thrust of §5.3. Then report the Chinchilla-form result as a sensitivity analysis.
   - The abstract and §1 Contribution 2 must be reworded either way.

2. **The ladder test is not "E-free" in any useful sense. It trades knowledge of $E$ for knowledge of $\gamma$ under recipe transfer.**
   - The null hypothesis of Proposition 4 is that the frontier recipe's local exponent equals the *sweep's* $\hat\gamma$. The paper's $\mathrm{sd}_\gamma=0.0073$ is pure sampling error from a digitised 2022 sweep.
   - Published exponents vary across recipes, data and parameterisations by far more than 0.012, which is the ladder's resolution floor (see Porian et al. 2024 and Pearce & Song 2024, both cited, and the Gadre fits in this paper, which give $\gamma=0.09$–$0.17$).
   - Exponent differences between the sweep recipe and the frontier recipe are therefore indistinguishable from a "slowdown". The ladder detects "local exponent ≠ borrowed exponent", which is close to the three-point/Aitken-style difference estimate of a local exponent and is not new as a statistic.
   - The constant-penalty invariance is real, but it does not protect against $C$-dependent recipe effects, which are exactly the "growth levers" the paper wants to measure.
   - The Monte Carlo validates the delta method under the model that generated the data. It does not test robustness to a $\gamma$ mismatch.
   - Fix: add a size-under-$\gamma$-mismatch experiment, for example a true frontier $\gamma$ shifted by ±0.005, 0.01 or 0.02. Restate P3 and the "decisive test" claim conditionally on $\gamma$ transfer, or estimate $\gamma$ from the ladder's own lower rungs, which changes the design (more rungs).

3. **Significance relative to the research question remains limited.**
   - "Public loss data cannot answer whether frontier scaling has slowed" is true largely because *no frontier loss data are public*, and the paper analyses none. The ceiling computed from a digitised 2022 sweep that ends at $10^{21}$ FLOP says little about what labs with internal sweeps can or cannot see. The paper concedes this: a lab with $\mathrm{sd}(\ln\hat E)\approx10^{-3}$ "can audit far beyond today's frontier".
   - The headline numbers (13–40×) rest entirely on Epoch's digitisation and a five-run exclusion rule. Restoring the five runs moves the ceiling by up to 3 orders of magnitude (to 116–450× in Table 3). The abstract gives only the favourable 240-run range.
   - The "next growth point" half is answered only as a measurement statement ("2× lever = 0.0033 log-loss; use matched contrasts"). The theorem itself does not distinguish among the candidate levers.
   - Together with an elementary core theorem and the overlap with Ho et al. (2024) and arXiv:2605.08541, this places the contribution at the level of a careful TMLR or workshop paper rather than a NeurIPS main-track one.

4. **The frontier anchor is stale, and the argument should be updated.**
   - The paper's key rhetorical juxtaposition, "the ceiling $1.3$–$7.6\times10^{26}$ sits on top of the largest known runs (4.6–5e26)", uses Epoch figures that were overtaken in September–October 2026. Multiple sources that cite Epoch's database as of 13 November 2026 list GPT-6 Astra at about 9.4e26 FLOP, and the paper claims its references were checked in November 2026.
   - The update *strengthens* the paper's point (the frontier is now above the 50%-power ceiling for every 240-run variant). But the text, the abstract ("spans the largest known training runs") and Table 3's reading must be corrected and properly cited.
   - Grok 4's 5e26 is marked speculative by Epoch and should be cited to the page that carries it.

### Minor

- **Abstract vocabulary.** The abstract mixes "certify" in the MDE sense (Theorem 1, 50% power) with the confidence-bound sense (nonparametric bound). Reserve "certify" for the latter, or rename $C_{\rm cert}$ (for example "resolvable effective compute").
- **Exp. 14 Monte Carlo.** Most of the 180 test cells are saturated at power 1.00, so "median absolute difference 0.003" overstates the evidence. Report the agreement over the non-saturated cells (power in 0.1–0.9) separately. The MC also never enters the high-$s$ regime ($\mathrm{sd}(\ln\hat E)\sim0.015$–$0.02$) that the public-data claims use.
- **The Chinchilla $\sigma_b$ anchor ($3.9\times10^{-4}$) is weak.** Binning by compute pushes the size-direction misfit at fixed $C$ into the "within" component; §5.6 attributes 73% of residual variance to smooth structure, yet the between-bin SD is tiny. The fitted five-parameter surface also absorbs part of any per-budget offset. This anchor should not be the basis for the "few $10^{-4}$ for a fixed recipe" statement without a caveat. The Gadre anchors measure hyperparameter-choice gaps, not seed or offset noise.
- **Figures.** Figures 8 and 9 are generated but never referenced in the text.
- **Exp. 20 typo.** The `break_to_penalty` key 0.0892 is $\gamma/2$. Fine, but say so.
- **Inconsistent years.** Gadre et al. appears as 2024 in the text and 2025 in the reference list. Add TMLR 2024 for Pearce & Song.
- **Theorem 1 Gaussian test.** It assumes the same $s$ under the null and the alternative. With penalties near the floor ($\hat P$ "floor" cases), the log-loss is not approximately Gaussian. The nonparametric bound handles this; say explicitly that Table 2 and $C^\dagger$ inherit the approximation.
- **Exp. 13 sensitivity.** Adding $10^{-3}$ frontier noise moves $C_H$ from 7.07e26 to 6.99e26. This is a nice demonstration; also give the corresponding $C^\dagger$.
- **Exp. 17.** The Exp. 17 sample sizes (100–150 replicates; 40 for the fitted-null cells) are small. The Wilson intervals are reported for some cells but not for Table 6.

## 8. Questions for the authors

1. What compute-equivalent error do Gadre et al.'s own forecasts imply? Does §5.3's conclusion survive?
2. What is the size of the ladder test when the frontier recipe's $\gamma$ differs from the sweep's by 0.005–0.02?
3. How do the Table 3 conclusions change with the September 2026 frontier anchor (about 9.4e26)?
4. Can Theorem 1 be applied to Ho et al.'s (2024) compute-equivalent estimates, as an external check of P1?

## 9. Scores

| criterion | score (1–10) |
|---|---|
| Novelty | 4 |
| Rigor | 7 |
| Correctness | 7 |
| Significance | 4 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **5.5 (weak reject / borderline for NeurIPS main; acceptable at TMLR after revision)** |

## 10. Decision

**Major revision.** The re-scoped paper is correct, honest and exceptionally reproducible, and every round-2 issue has been addressed. Every number I checked matches the code outputs. The remaining problems are of a different kind:

- the §5.3 headline compares against a straw fit and omits the original authors' 0.7% forecast;
- the "$E$-free" ladder silently relies on transferring $\gamma$ across recipes;
- the frontier anchor is out of date;
- the core theorem is an elementary reparametrisation with uncited close prior work (Ho et al. 2024; arXiv:2605.08541).

Fixing Major 1 and Major 2 is necessary for any venue. Without a substantively new empirical or theoretical result, the significance ceiling is a TMLR-level contribution.

---
*Addendum (final rerun check).*

- `exp15_gadre.json` from my rerun is byte-identical to the shipped file.
- Exp. 19 takes about 27 min and was still running when this review was submitted. I did not get a regenerated `exp19_gadre_spec.json` to compare.
- I checked every Exp. 19 number in the paper (Table 4 specification ranges, the $\hat E$ ranges, and $\mathrm{sd}(\ln\hat E)>4$) against the shipped JSON, and they match.
- Exp. 17 was not rerun (see §2).
