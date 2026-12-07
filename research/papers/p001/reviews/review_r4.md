# Review (Round 4): "How Much Slowdown Can a Loss Curve Hide? Test-Free Limits on Auditing Pretraining Scaling, and a Ladder That Avoids Them"

Reviewer role: independent area-chair-level reviewer. I did not write the paper. Research question: 预训练的扩展定律是否正在放缓？下一个增长点在哪里？

Date of review: 2026-12-06. Version reviewed: `paper.md` ("Revision 3"), with `reviews/response_r3.md`.

## 1. Summary

The paper treats any departure from a fitted pretraining law as a *compute penalty* $P$: the run at $C$ reaches the loss that the law assigns to $C/P$. It has four parts.

- **Theorem 1 (from revision 2).** This is the minimum detectable penalty of a forecast check, $P_{\min}=[1+(e^{zs}-1)/\rho]^{1/\gamma}$. It comes with an "audit ceiling" $C^\dagger$ on resolvable effective compute and the floor $s\ge\mathrm{sd}(\ln\hat E)$.
- **Theorem 2 (new).** This is a Gaussian two-point (Neyman–Pearson / Le Cam) bound. If two laws agree exactly on the frontier run, no level-$a$ test has power above $\Phi(d-z_{1-a})$, where $d$ is their Mahalanobis distance on the sweep. The bound is computed exactly (nonlinear, SLSQP) on the 240 public Chinchilla runs. The headline is that no test has power above 50% against penalties below 7.7× at $5\times10^{26}$ FLOP or 9.7× at $9.4\times10^{26}$ FLOP.
- **Gadre et al. with their own law (new).** The authors fit Eq. (4) of Gadre et al. on their five-run protocol and reproduce the 0.7% forecasts. They convert these to compute ($\hat P=0.80$ and $1.56$ for the 6.9B runs). They also show that a fixed 0.7% error is worth about 1.26× at $5.7\times10^{21}$ FLOP and 4.6× at $9.4\times10^{26}$ on the Chinchilla law.
- **Ladders (new).** The three-rung, borrowed-$\gamma$ test of revision 2 is shown to be badly oversized under exponent mismatch. A four-rung statistic $V=\ln g_1+\ln g_3-2\ln g_2$ is invariant to $E$, $\gamma$ and a constant penalty, and the paper gives its resolution.

The answer to the research question is this: public loss data cannot settle whether frontier pretraining has slowed; the "next growth points" are compute multipliers that matched contrasts can rank but law comparisons cannot; and a one-recipe four-rung ladder could test exponent decline.

## 2. Reproduction

I copied `code/` and `data/` to a scratch directory, kept the shipped Exp. 1/13/14/16/17/18 outputs that the new scripts read, and reran the full revision-3 pipeline: Exps. 21, 22, 23, 24 and 25, plus `fig11_minimax_and_ladders.py`. I used single-thread BLAS and 4 processes, and the run took about 8 minutes.

| output | comparison with shipped file |
|---|---|
| `exp21_gadre_own_law.json`, `exp21_log.txt` | byte-identical |
| `exp22_lecam.json` | byte-identical (log identical up to line order and timings, since it is multiprocess) |
| `exp23_ladder_gamma_transfer.json`, `exp23_log.txt` | byte-identical |
| `exp24_numbers.json` | byte-identical |
| `exp25_highs_mc.json` | byte-identical (log differs only in wall-clock seconds) |
| `fig11_minimax_ladders.png` | byte-identical |

**Numbers checked against the outputs.** All of these match to the stated rounding.

- **Table 3b.** Every cell of all four noise rows, including the bracketed Theorem 1 values at the Cramér–Rao $s$ and the $\mathrm{sd}_{\rm CR}(\ln\hat E)$ column (0.0095, 0.0095, 0.0038, 0.0013). The resolvable effective compute is $6.5\times10^{25}$, $9.7\times10^{25}$ and $2.3\times10^{27}$. The linearisation statements also check out: within 3% up to $10^{24}$; 12.6% and 14% smaller at $5\times10^{26}$ and $9.4\times10^{26}$; 442 against 652 at $10^{30}$.
- **Table 4.** Every relative error, $\hat\rho$, $\hat P$ and ±0.7% equivalent. The Gadre undetectable bands are $[0.487,1.77]$, $[0.449,1.86]$ and $[0.456,1.84]$ at $2.6\times10^{-3}$; $[0.75,1.29]$ at $10^{-3}$; and $[0.89,1.12]$ for all small runs.
- **§5.3(3).** $\rho$ is 0.164, 0.0251 and 0.0225, giving 1.26×, 3.96× and 4.56×.
- **§5.1, Exp. 25.** $\mathrm{sd}(\ln\hat E)$ is 0.0114 against 0.0095, and the forecast SD is 0.0087 against 0.0072. The sizes are 0.107 and 0.062. The powers are 0.254/0.679/0.905 against 0.247/0.651/0.894, and 0.225/0.574/0.829 against 0.210/0.552/0.812, so they agree within 0.03.
- **Exp. 24.** The non-saturated cells are 15 (median 0.006, max 0.05) and 26 (median 0.085, max 0.12). $C^\dagger$ is $1.27\to1.26\times10^{26}$. The Wilson intervals in §5.4 match.
- **§5.5 and Table 6.** Three-rung sizes under mismatch: 0.124–0.137, 0.250–0.292 and 0.606–0.702 at $\sigma=10^{-4}$; 0.077–0.086, 0.113–0.137 and 0.209–0.281 at $3\times10^{-4}$. Every $\delta_{\min}$ in Table 6 matches. The closed form agrees with Monte Carlo (0.556 against 0.553), the 2–9× ratio holds, and the constant-penalty size is 0.049–0.050.

There are two small discrepancies.
- The rung-offset size is reported as "0.31–0.44", but the JSON gives 0.312–0.432, so it should be 0.31–0.43.
- The four-rung size is reported as "0.047–0.053", but the Monte Carlo range is 0.048–0.052. The reported range is a harmless envelope, but it should be stated exactly.

**Verdict on reproducibility.** Every number I checked has code or a source behind it, and the figure is reproduced byte for byte. This remains exemplary.

## 3. Proofs and derivations, checked line by line

- **Lemma 1 and Theorem 1.** These are unchanged and were verified in round 3. I rechecked (ii) and (v) and they are correct.
- **Theorem 2.**
  - The setting has $y\sim\mathcal N(\mu(\theta),\Sigma)$ and $x\sim\mathcal N(\ln L^*_\theta(C/P),\sigma_f^2)$, independent of $y$. The constraint $\ln L^*_{\theta_1}(C/P_1)=\ln L^*_{\theta_0}(C)$ makes the law of $x$ identical under $(\theta_0,1)$ and $(\theta_1,P_1)$, so the likelihood ratio depends on $y$ alone.
  - For two Gaussians with a common covariance, the Neyman–Pearson test is linear in $y$ and has power $\Phi(d-z_{1-a})$. A level-$a$ test of the composite null has level $\le a$ at $\theta_0$, so its power at $(\theta_1,P_1)$ is no larger.
  - Minimising over admissible $\theta_1$ gives the tightest such bound. Any feasible $\theta_1$ gives a *valid* bound, so a non-global SLSQP optimum makes the reported $P_{\rm any}$ conservative, not wrong.
  - **Correct.** It is a textbook two-point argument.
- **Local form.** Minimising $\Delta\theta^\top I\Delta\theta$ subject to the linear constraint $\nabla\ln L^*(C/P)^\top\Delta\theta=-\ln(1+\rho(P^\gamma-1))$ gives $d=|\ln(1+\rho(P^\gamma-1))|/s_{\rm CR}(C/P)$. This is correct. The claim that an efficient forecast check attains this power against the least-favourable $\theta_1$ is correct to first order: the residual mean is $\ln(1+\rho(P^\gamma-1))$ and its SD is $s_{\rm CR}$. "Locally minimax" should be read in the LAN sense, and the paper should say so.
- **What Theorem 2 says, and what it does not say.** The bound limits power *at the least-favourable alternative* $\theta_1$. It is a minimax statement: no test detects penalty $P$ uniformly over the law class. It does not say that every alternative with penalty $P$ is undetectable. The abstract's "no analysis of these runs can detect … a penalty below 7.7×" omits this qualifier (see Major 1).
- **Larger model classes.** The remark is correct: enlarging the null class only makes the level constraint harder.
- **Proposition 5.**
  - (a) The gaps are $g_i\propto C_i^{-\gamma'}$, so $g_1g_3=g_2^2$. Correct.
  - (b) With $R_2$ the reducible loss at rung 2, the gaps are $g_1=R_2(1-r)/r$, $g_2=R_2(1-r')$ and $g_3=R_2r'(1-r')$, so $V=\ln[r'(1-r)/(r(1-r'))]>0$. Correct. The condition $\delta<\gamma$ is unnecessary for the sign, but harmless.
  - (c) The partial derivatives are correct, and $dL=L\,d\varepsilon$ gives the stated variance.
  - Independent check: at $C_{\rm top}=5\times10^{26}$ and $\sigma=10^{-4}$, I get $\mathrm{sd}(V)\approx0.025$ and $V\approx6.8\delta$. That gives $\delta_{50}\approx0.006$, matching Table 6.

There are no mathematical errors. Theorem 2 adds rigour over revision 2, but it is a direct application of a standard Gaussian two-point bound. Its novelty lies in the application and the computation, not the technique, and the paper says so.

## 4. References (spot-checked by web search, prioritising those added since round 3)

| reference | result |
|---|---|
| Kricheli et al. (2026), arXiv:2605.08541, NeurIPS 2026 | Exists. NeurIPS 2026 acceptance is confirmed by the authors' repository. The description (collinear TPP designs, ill-conditioning, closed-form diversity threshold) is accurate. |
| Ho et al. (2024), *Algorithmic progress in language models*, NeurIPS 2024, arXiv:2403.05812 | Exists. **Version mismatch.** "7.2× (95% CI 3.3–45.7×)" is the arXiv-version figure. The NeurIPS 2024 proceedings PDF reports **9.6× [90% CI 4.3×, 34.5×]** for the transformer. The paper cites NeurIPS but quotes the arXiv number. This is minor, since the qualitative point (wide uncertainty) holds in both versions, but it should be fixed. |
| Epoch AI, *Notable AI Models*: GPT-6 Astra $9.4\times10^{26}$ ("Likely", about $5\times10^{26}$–$2\times10^{27}$); Grok 4 $5\times10^{26}$ ("Speculative") | Consistent with several secondary sources citing Epoch's database as of Oct–Nov 2026, including the derivation (≥100k GB200, about 90 days) and a downward revision from 1e27 in October. I could not open epoch.ai itself, so this is confirmed only via secondary sources. |
| Gadre et al. (2025), ICLR 2025, arXiv:2403.08540 | Exists. 0.7% relative error for 1.4B/M=640 (RedPajama training, C4 eval) and for 6.9B/M=20 is confirmed in the ICLR PDF. Eq. (4) and the Table-1 fitting protocol are described correctly. |
| Lu (2026), arXiv:2603.28507 | Exists. The description is accurate. |
| Le Cam (1973), Ann. Statist. 1, 38–53 | Correct. |
| Qin, Hamidieh & Alvarez-Melis (2026), arXiv:2607.25271 | Exists. Correct. |
| Bryant & Liu (2026), arXiv:2605.09189 | Exists. Correct. |
| Lovelace et al. (2026), arXiv:2605.01640 | Exists. It appeared at COLM 2026 (per the authors' repository); the venue could be added. |

No reference is nonexistent or misdescribed in substance. One quoted figure, from Ho et al., comes from a different version than the one cited.

**Novelty search.** I searched for information-theoretic or minimax limits on scaling-law extrapolation, identifiability of the irreducible loss, and $E$-free exponent tests.
- Kricheli et al. (2026) is the closest formal work. It addresses conditioning of $(A,B,\alpha,\beta)$, not compute-equivalent detectability of $E$-driven penalties, and the paper discusses it fairly.
- Choshen et al. (2025) document empirical instability.
- Course material routinely flags the near-asymptote regime as unreliable for extrapolation.
- I found no prior statement of a two-point bound in compute units for scaling-law audits.
- The three-gap ratio test is classical, and the paper does not claim it.

My judgement is that the contribution is a careful, correct *synthesis*. A known estimation-theory tool is applied to a timely question and computed exactly on public data. It is a moderate step beyond common knowledge, not a conceptual advance.

## 5. Status of round-3 issues

| round-3 issue | status |
|---|---|
| Major 1: weak Gadre baseline | **Resolved.** Their own law and protocol are used, the 0.7% is reproduced, and the old headline is withdrawn. |
| Major 2: ladder borrows $\gamma$ | **Resolved as stated.** The size under mismatch is quantified, and a $\gamma$-free four-rung test is added with its trade-off stated. (A new robustness concern is raised below.) |
| Major 3: significance | **Partly addressed.** Theorem 2 makes "it's the data, not the test" precise. However, the headline now over-reaches in a new way (Major 1 below). |
| Major 4: stale frontier anchor | **Resolved.** The anchor is updated and cited to the dataset. |
| Minor: "certify" in two senses | Resolved ($C_{\rm res}$ is introduced, and "certify" is reserved for the bootstrap bound). |
| Minor: Exp. 14 saturated cells; no high-$s$ Monte Carlo | Resolved (Exp. 24 non-saturated subset; new Exp. 25). |
| Minor: weak Chinchilla $\sigma_b$ anchor | Resolved (caveated, no longer load-bearing). |
| Minor: unreferenced figures, the γ/2 key, years, Gaussian caveat, $C^\dagger$ with frontier noise, Wilson intervals | All resolved. |

## 6. Strengths

1. **A real answer to "a better analysis would see more".** Theorem 2 is correct, cleanly stated, holds for any larger model class, and is computed exactly on public data. The agreement between the exact bound and the linearised Cramér–Rao version (Table 3b) is informative.
2. **An honest Gadre analysis.** It reproduces the original authors' headline and then makes the scale-amplification point. That point, that a fixed relative loss error is worth $(1+\epsilon/\rho)^{1/\gamma}$ in compute, is simple but useful to practitioners.
3. **The ladder section is genuinely self-critical.** It quantifies how the previous revision's test fails and replaces it with an invariant statistic, stating precisely what that statistic can and cannot answer.
4. **High-noise Monte Carlo on the real design (Exp. 25).** It shows the closed form is accurate when $s$ is the estimator's true SD, and it reports the Huber inefficiency rather than hiding it.
5. **Exemplary reproducibility and provenance.** Every revision-3 output reproduces byte for byte.

## 7. Weaknesses

### Major

1. **The Theorem 2 headline is described as "most favourable to detection", but on these data it is not. The "8–10×, whatever the analysis" answer is conditional on treating misfit as noise.**
   - The abstract, §1, §5.2 and §6 say the 7.7×/9.7× bounds hold "in the setting most favourable to detection (correct form, Gaussian iid noise of known size $7.5\times10^{-3}$, frontier loss known exactly)". The true $\Sigma$ and the noiseless frontier are indeed favourable. The noise *level* is not.
   - The paper's own Appendix B shows that about 73% of the residual variance of the 240 runs is smooth structure the five-parameter form does not capture, and that the form is rejected ($p=1/301$).
   - Treating 7.5e-3 of mostly deterministic misfit (plus digitisation error) as iid noise *inflates* $\Sigma$. That makes detection *harder* than it would be for an analyst with a richer class that models the structure.
   - If only about 27% of the variance were noise, the noise SD would be about $3.9\times10^{-3}$. That sits between the paper's $3\times10^{-3}$ row (2.6× at $5\times10^{26}$) and the $7.5\times10^{-3}$ row (7.7×). Whether a richer class, with more parameters, would recover that information is open. The point is that the bound is not established "whatever the analysis".
   - The "correct functional form" premise contradicts Appendix B on the very same data.
   - The Limitations section concedes that "the $7.7$–$9.7\times$ bands describe these data under the assumption that misfit behaves like noise". That caveat contradicts the abstract's framing, and the abstract and §6 ("information-theoretically invisible … whatever the analysis"; "the reason is not methodological") must be brought into line with it.
   - The defensible statement is a range. Depending on how much of the public residual is noise, the information limit at $5\times10^{26}$ is roughly 2.6–7.7×. It is about 1.4× for a sweep of the same design with $10^{-3}$ noise.
   - Separately, Theorem 2 is a minimax (least-favourable-alternative) bound. Phrases such as "no analysis can detect a penalty below 7.7×" should read "no test can detect penalties below 7.7× uniformly over the law class" or equivalent.

2. **The four-rung ladder's invariance is fragile to scale-dependent allocation, and its feasibility is contradicted by the paper's own noise anchors.**
   - Proposition 5 assumes exactly compute-optimal rungs, or more generally a pure $E+G'C^{-\gamma'}$ along the ladder. I checked this on the paper's own refit law (`results/exp1_fit.json`).
     - With a *fixed* tokens-per-parameter ratio (M = 20, 100 or 1000), the null holds to within $|V|\approx10^{-4}$. That is negligible against $\mathrm{sd}(V)\approx0.025$.
     - With an over-training ratio that drifts across the ladder, as is common when frontier runs are over-trained relative to their ablations, the null breaks:

       | ratio drifts from M = 20 to | $V$ | size at $\sigma=10^{-4}$ | size at $\sigma=3\times10^{-4}$ |
       |---|---|---|---|
       | 100 | 0.011 | 0.12 | 0.07 |
       | 200 | 0.022 | 0.21 | 0.09 |
       | 600 | 0.044 | 0.46 | 0.13 |

       These sizes are from my calculation with the paper's delta-method variance, at $C_{\rm top}=5\times10^{26}$.
     - An over-trained *top rung only* drives $V$ strongly negative ($-0.12$ for 5×), which would mask a genuine slowdown.
   - The test also assumes the per-run $\sigma$ is *known*, but one run per rung gives no internal estimate.
   - Its size is 0.31–0.43 under independent per-rung offsets of $10^{-3}$. The paper's own anchors for recipe and hyperparameter sensitivity are larger still: a warm-up gap of $2.4\times10^{-3}$ and a head-count SD of $8.1\times10^{-3}$.
   - So "a one-recipe four-rung ladder at per-run noise near $10^{-4}$ would settle the exponent question" is conditional on (i) a constant over-training ratio or exact compute-optimality at every rung, (ii) per-rung recipe deviations about 10× below the paper's own anchors, and (iii) replicate seeds to estimate $\sigma$.
   - These conditions belong in Proposition 5's statement and in the abstract and conclusion, together with a size table under allocation drift. The fixed-M result is good news worth reporting.

3. **Significance for the research question remains bounded.**
   - The impossibility result concerns what a *public, digitised 2022 sweep ending near $10^{21}$ FLOP* can say about today's frontier. Since no frontier loss data are public, "public evidence cannot settle it" is close to the premise. The paper's own Table 3b shows that a clean internal sweep (noise $10^{-3}$) would resolve about 1.5×, so labs are not bound by the headline.
   - The "next growth point" half is answered only as a measurement prescription (matched contrasts, ladders). The paper does not identify or rank candidate levers, and it says so.
   - Given an elementary core (Theorem 1), a standard-technique Theorem 2 and a classical statistic, the paper is a careful and useful methods note. It is not yet a top-venue contribution. It would be stronger if it applied the machinery to a dataset that reaches nearer the frontier, for example Ho et al.'s compute-equivalent estimates (the authors decline this), or a published multi-scale ladder.

### Minor

- **Ho et al. figures.** Quote the NeurIPS version (9.6×, 90% CI 4.3–34.5×) or cite the arXiv version explicitly.
- **Noise level for the Gadre band.** The value $2.6\times10^{-3}$ is the in-sample SD of a four-parameter fit to five points: one residual degree of freedom, computed with ddof = 0 (`res_in.std()`). The ddof-corrected value is about $5.8\times10^{-3}$. The "±1.8×" band therefore rests on an essentially unidentified noise level. State this, and add the band at the corrected value.
- **Exp. 25, "own $s$".** The "estimator's own $s$" is the Monte Carlo SD across replicates, an oracle that a real analyst does not have. Say so. The feasible test (plug-in Cramér–Rao $s$) has size 0.107.
- **Abstract wording.** The abstract says "no test … can rule out penalties of 1.8×". Theorem 2 is about *detecting* penalties, not ruling them out; reword.
- **Small numeric statements.** Change the rung-offset size from 0.31–0.44 to 0.31–0.43. Report the four-rung Monte Carlo size as 0.048–0.052, or say that 0.047–0.053 is an envelope.
- **"Locally minimax".** Qualify it as first-order (LAN), since the exact bound departs by 12–32% at the noise level used for the headline.
- **SLSQP optimum.** Note in §4 that a non-global SLSQP optimum makes $P_{\rm any}$ conservative, so the bound stays valid even if the optimiser misses the global minimum.
- **C4 6.9B explanation.** The recipe-change explanation (learning rate and weight decay) applies to all three 6.9B runs, yet only C4 misses by 4.3%. The explanation is therefore incomplete; say so.
- **Lovelace et al.** Add the venue (COLM 2026).

## 8. Questions for the authors

1. How does Table 3b change if the sweep noise is set to the non-smooth fraction of the residual, for example by fitting a richer class (a broken power law, or a spline in $\log C$ on top of the Chinchilla form) and using its residual SD?
2. What is the four-rung size when the over-training ratio drifts across rungs, or when only the top rung is over-trained? Can $V$ be generalised to non-compute-optimal ladders, for example by fixing $M$ by design?
3. Is there any public multi-scale, one-recipe ladder (for example from open model families) on which $V$ could be computed as a demonstration?

## 9. Scores

| criterion | score (1–10) |
|---|---|
| Novelty | 5 |
| Rigor | 7 |
| Correctness | 7 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **6 (borderline; a solid TMLR paper, below the bar for NeurIPS main as it stands)** |

## 10. Decision

**Minor revision (for TMLR-level acceptance); borderline for NeurIPS main.**

This is a substantive improvement over round 3. Every round-3 major issue is addressed, Theorem 2 is correct and directly answers the "it's just a z-test" objection, and every revision-3 number and figure reproduces byte for byte.

What remains is mainly calibration of claims:
- **Theorem 2 headline.** It is not "most favourable to detection" on these data, because the noise level is mostly misfit that the paper itself identifies. It is also a minimax statement and should be worded as one.
- **Four-rung ladder.** Its invariance does not survive scale-dependent allocation or realistic recipe deviations, and this should be quantified and stated.

Neither issue requires new theory. With those corrections, the paper is a correct, honest and useful methods contribution. Its novelty and significance ceiling is moderate.
