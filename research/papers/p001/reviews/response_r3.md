# Response to Round-3 Review (p001)

We thank the reviewer for a third reproduction-level review. The reviewer reran Exps. 13–20 and checked every number against the outputs, and found two substantive problems we had missed: the Gadre baseline and $\gamma$ transfer in the ladder. We agree with all four major points. Answering them changed the paper's centre of gravity.

**New title:** *How Much Slowdown Can a Loss Curve Hide? Test-Free Limits on Auditing Pretraining Scaling, and a Ladder That Avoids Them.*

New experiments: Exps. 21–25 and Fig. 11. Code is in `code/`, outputs are in `results/`, and the run script is `results/run_logs/run_all_r3.sh` (about 10 minutes on 4 cores). A rerun of Exp. 21 reproduces its log output identically. Exp. 22 was interrupted once by a time limit and restarted; the Chinchilla rows that the first run completed are identical in the second.

## 0. Diagnosis and the new contribution

**Why revision 2 was not a strong accept.** We agree with the reviewer's diagnosis, and we add one point of our own. Novelty and significance were capped by three things:

1. The core theorem was a known-variance $z$-test in new units. An expert could reasonably reply, "a better analysis would see more".
2. The one real-forecast application used a straw fit.
3. The ladder that was supposed to escape the ceiling quietly assumed $\gamma$ transfers across recipes.

Patching each of these would leave the paper at "careful TMLR".

**What would make an expert say "I did not know that, and it matters"?** We see two answers, and this revision delivers both.

- **(A) The ceiling is not a property of any test. It is a property of the data (Theorem 2, §3.3).** For Gaussian sweep noise and a frontier run measured *without* error, we prove a two-point Neyman–Pearson bound: no test of any kind, whether forecast check, likelihood ratio or Bayesian comparison, has power above $\Phi(d-z_{1-a})$. Here $d$ is the Mahalanobis distance on the sweep between two laws that agree exactly on the frontier run. The bound is exact and nonlinear, and it stays valid for any larger model class. Locally it equals Theorem 1 at the Cramér–Rao $s$, so the forecast check is locally minimax optimal. This directly answers the "elementary $z$-test" criticism.
  - *Computed on the public data (Exp. 22, Table 3b):* under assumptions that all favour detection (correct form, true noise, noiseless frontier), no analysis of the 240 Chinchilla runs has even odds of detecting a 7.7× penalty at $5\times10^{26}$ FLOP or a 9.7× penalty at $9.4\times10^{26}$.
  - The same design with noise $10^{-3}$ would resolve 1.47×. This locates the binding constraint precisely: the information in public sweeps, not the forecast-check method and not frontier measurement.
- **(B) A ladder that borrows neither $E$ nor $\gamma$ (Proposition 5, §3.4; Exp. 23).** Four one-recipe rungs at $C_0,\dots,10^3C_0$ give $V=\ln g_1+\ln g_3-2\ln g_2$, which is exactly zero under any saturating power law: any $E$, any $\gamma$, any constant penalty.
  - Its size stays at 0.047–0.053 under exponent mismatches of ±0.02, where the three-rung test's size reaches 0.61–0.71.
  - At $5\times10^{26}$ with per-run noise $10^{-4}$, it resolves a within-ladder exponent loss of 0.006, against 0.017 for the three-rung test. It costs 1.11 times the top run.
  - We do not claim the statistic is new (it is an Aitken-type second difference). What we add is its invariance statement in this setting, its closed-form resolution, and the explicit trade: it tests "is the exponent falling within a recipe", not "is the frontier exponent below the 2022 sweep's". The second question is not identified without assuming $\gamma$ transfers.

There is also a scale-amplification result that came out of fixing Major 1 (§5.3). Gadre et al.'s 0.7% forecasts are worth about 1.2× in compute at the 6.9B scale ($\rho\approx0.25$–$0.34$). The *same* 0.7% relative error is worth 4.0–4.6× at $5\times10^{26}$–$9.4\times10^{26}$ on the Chinchilla law, by Lemma 1 alone. "Accurate in loss" and "accurate in compute" separate as $\rho$ falls.

We do not call this a breakthrough. Theorem 2 is an application of a classical method (Neyman–Pearson; Le Cam; Tsybakov §2.3), and we say so. What is new is the impossibility statement in compute units for scaling-law audits, computed exactly on public data, together with the $\gamma$-free ladder.

---

## Major issues

### Major 1. The Gadre et al. analysis used a weak baseline, and its headline was misleading

**Agreed. Fixed by using their law and protocol (Exp. 21), and the headline is rewritten.**

- **Method.** We implemented their Eq. (4), $L=E+(aM^{\eta}+bM^{-\eta})C^{-\eta}$. We verified the form, the $\alpha=\beta$ assumption and the fitting set from the paper. We fitted by Levenberg–Marquardt non-linear least squares on *their* Table-1 fitting set (0.011–0.411B at $M=20$ plus 0.011B at $M=320$), evaluated on C4 eval for all three training sets as in their Fig. 5.
- **Reproduction.** We reproduce their headline. The RedPajama 1.4B ($M=640$) forecast is off by +0.71% and the 6.9B by +0.73%, against their reported 0.7%.
- **In compute units (Table 4).** Those two runs did 1.2–1.25× *better* than forecast ($\hat P=0.82$, 0.80). Every RedPajama and RefinedWeb held-out run lies within a factor 1.56. The exception is the C4-trained 6.9B run, which misses by 4.3% ($\hat P=2.8$). Like all 6.9B runs it used a 10× smaller learning rate and 10× larger weight decay than the fitting runs.
- **Where the reviewer's estimate stands.** The reviewer predicted $\hat P\approx1.2$–$1.4$ for a 0.7% error; Exp. 21 gives 0.81–1.23 for ±0.7% at the 6.9B targets. The reviewer is right that this reverses the thrust of revision 2's §5.3, and we withdraw that headline. The Chinchilla-form fits (Exps. 15, 19) are retained only as a sensitivity analysis.
- **What survives, and is now stated precisely.**
  1. *Information limit of the protocol (Theorem 2 on their five-run design; Exp. 22).* At noise $2.6\times10^{-3}$, the in-sample residual SD of their C4 and RedPajama Table-1 fits, no level-5% test has power above 50% against a 6.9B penalty anywhere in about $[0.45,1.86]$. At noise $10^{-3}$ the band is $[0.75,1.29]$. Accurate forecasts over 2.5 decades from five runs are therefore consistent with about ±1.8× compute.
  2. *Scale amplification.* As above, the compute value of a fixed loss accuracy degrades as $\rho$ falls.
- **Abstract and §1.** Both are rewritten accordingly. "Miss by up to 8%" and "reach is zero" no longer appear as findings.

### Major 2. The ladder test is not "$E$-free" in any useful sense; it trades $E$ for $\gamma$ transfer

**Agreed. Quantified, restated, and a $\gamma$-free design added (Exp. 23).**

- **Size of the three-rung test under exponent mismatch.** This is the requested experiment, with closed form and Monte Carlo (20,000 replicates) agreeing within 0.01. With no break and a frontier exponent smaller than the sweep's by 0.005, 0.01 or 0.02, the size is 0.12–0.14, 0.25–0.29 and 0.61–0.71 at $\sigma=10^{-4}$, and 0.08–0.09, 0.11–0.14 and 0.21–0.28 at $\sigma=3\times10^{-4}$. A larger frontier exponent makes the test conservative. The reviewer's concern is therefore confirmed quantitatively. Proposition 4 is restated as a test of "no break *and* $\gamma$ transfers", and the word "decisive" is removed.
- **Following the reviewer's second suggestion** ("estimate $\gamma$ from the ladder's own lower rungs, which changes the design"): the four-rung test of Proposition 5 does exactly this, implicitly, through $g_1g_3=g_2^2$. The table below gives its resolution.

  | $\sigma$ | $C_{\rm top}=10^{26}$ | $5\times10^{26}$ | $10^{27}$ |
  |---|---|---|---|
  | $3\times10^{-5}$ | 0.0014 | 0.0018 | 0.0021 |
  | $10^{-4}$ | 0.0046 | 0.0060 | 0.0068 |
  | $3\times10^{-4}$ | 0.014 | 0.018 | 0.021 |

  These are $\delta_{\min}$ at 50% power (Table 6 also gives 80%). Removing the $\mathrm{sd}_\gamma$ floor makes it 2–9× more sensitive than the three-rung test against a break over the same top two decades.
- **Robustness of the four-rung test.** Its size is 0.047–0.053 for any $\Delta\gamma\in[-0.02,0.02]$ and 0.049–0.050 under a constant penalty $P=5$. Per-rung recipe offsets of $10^{-3}$ still inflate it, to 0.31–0.44, so a shared recipe remains essential, and the Limitations section says so.
- **The trade.** The paper states the trade explicitly. The four-rung test detects a *change* of exponent inside the ladder. Whether the frontier recipe's exponent is below a historical sweep's is not identified without assuming transfer.
- **Prediction P3** is restated in terms of $g_1g_3=g_2^2$.

### Major 3. Significance relative to the research question

**Partly agreed. Addressed by Theorem 2 and by reframing.**

- *"True largely because no frontier loss data are public."* Theorem 2 sharpens what *is* true. Given the best public sweep, even a frontier loss measured exactly would not resolve penalties below 7.7–9.7× at today's frontier, under assumptions favourable to detection. The bound is about the information in public sweeps, so it holds whatever frontier data are released, as long as the reference law comes from those sweeps.
  - We also state the converse plainly (Table 3b). A sweep of the same design with noise $10^{-3}$ would resolve about 1.5×, so labs with clean internal sweeps are not bound by our public-data numbers.
  - This makes the paper's claim precise: the public debate is underdetermined by public evidence, by a computable factor.
- *"Headline numbers rest on a five-run exclusion rule; the abstract gave only the favourable range."* Agreed. The abstract now gives the 245-run ceilings ($4.4\times10^{23}$–$2.1\times10^{25}$). §5.2 says which conclusion depends on the exclusion rule and which does not: "the ceiling is near the frontier" depends on it; "the ceiling is at or below the frontier" does not. Theorem 2's numbers are for the 240-run design.
- *"Next growth point" is only a measurement statement.* Agreed, and we do not pretend otherwise. The contribution here is a measurement result: by Theorem 2, comparing frontier loss with a law cannot rank compute-multiplier levers *by any analysis* of public sweeps. Matched contrasts and four-rung ladders can. The Limitations section states that we do not determine which lever wins.
- *Overlap with Ho et al. (2024) and Kricheli et al. (2026; arXiv:2605.08541).* Both are now cited and discussed (§2).
  - Kricheli et al. prove ill-conditioning of $(A,B,\alpha,\beta)$ under collinear tokens-per-parameter designs. Our results concern $E$ and its compute-equivalent consequences, and Theorem 2 holds for any design. The two are complementary, and Gadre et al.'s Table-1 set lies mostly on one tokens-per-parameter ray (four of its five runs are at $M=20$), which is consistent with both.
  - Ho et al. use the same compute-equivalent currency, but for estimating progress rather than for bounding detectability. Our results imply that such estimates lose precision as $\rho\to0$, which is consistent with their wide intervals. We say explicitly that we did not re-analyse their data (Question 4).

### Major 4. The frontier anchor is stale

**Agreed. Updated and correctly cited.**

- We verified the entry in Epoch AI's *Notable AI Models* dataset itself (the `notable_ai_models.csv` row, retrieved via a search index because our sandbox cannot reach epoch.ai directly). GPT-6 Astra is listed at 9.4e26 FLOP, confidence "Likely", estimated from at least 100,000 GB200s over about 90 days at 25% FP8 utilisation, with a CI of about [5e26, 2e27]. Several secondary sources dated November 2026 report the same figure, and that Grok 4's 5e26 is marked "Speculative".
- The reference is now to the dataset, not to the 1e25 data-insight page.
- As the reviewer anticipated, the update strengthens the conclusion. $9.4\times10^{26}$ lies above every 240-run 50%-power ceiling ($1.3$–$7.6\times10^{26}$). The text "the ceiling spans the largest known runs" is replaced and the change is recorded. All frontier-anchored results are also reported at $9.4\times10^{26}$: Theorem 2 (9.7×), the high-noise Monte Carlo, and the compute value of 0.7% (4.6×).

## Minor issues

| issue | response |
|---|---|
| "Certify" used in two senses | Fixed. $C_{\rm cert}$ is renamed $C_{\rm res}$ ("resolvable effective compute"), and "certify" is reserved for the bootstrap confidence bound (§3.2). |
| Exp. 14 agreement inflated by saturated cells; no high-$s$ regime | Fixed. There are 150 power cells (the "180" in revision 2 counted the 30 size cells as well). On non-saturated cells (power 0.1–0.9): independent noise, 15 cells, median 0.006, maximum 0.05; $\sigma_b=10^{-3}$, 26 cells, median 0.085, maximum 0.12 (Exp. 24). **New Exp. 25** covers the high-$s$ regime on the actual 240-run design at noise $7.5\times10^{-3}$, with 1,000 replicates. The Huber fit is about 1.2× less efficient than Cramér–Rao (forecast SD 0.0087 vs 0.0072). A test using the Cramér–Rao $s$ has size 0.107. With the estimator's own $s$, the size is 0.062 and the power at $P=5,20,50$ matches the closed form within 0.03. |
| Chinchilla $\sigma_b$ anchor weak | Agreed, with the caveat stated in §5.4 in the reviewer's terms (size-direction misfit pushed into the within-bin component; the fitted surface absorbs offsets; the Gadre anchors measure hyperparameter gaps). We no longer use it to support "a few $10^{-4}$ for a fixed recipe". |
| Figures 8 and 9 unreferenced | Fixed (§5.2, §5.4). Fig. 11 is new. |
| Exp. 20 `break_to_penalty` 0.0892 | Stated to be $\gamma/2$ (§3.1). |
| Year inconsistencies | Gadre et al. is 2025 (ICLR 2025) throughout. Pearce & Song is TMLR 2024 (verified). |
| Gaussian approximation of Theorem 1 near the floor | Stated (§3.2): Table 2 and $C^\dagger$ inherit it, and the bootstrap bound and Theorem 2 do not. |
| Exp. 13: also give $C^\dagger$ with frontier noise $10^{-3}$ | $C^\dagger$ moves from $1.27\times10^{26}$ to $1.26\times10^{26}$ (Exp. 24; §5.2). |
| Exp. 17 small samples; no Wilson intervals for Table 6 | The in-sweep power-vs-$K$ results now carry 95% Wilson intervals (§5.4): for example 0.43 $[0.34,0.53]$ at 48×5 and 0.20 $[0.13,0.29]$ at 120×2. We did not enlarge Exp. 17 (46 min); the intervals make its precision explicit. |

## Questions

1. **Compute-equivalent error of Gadre et al.'s own forecasts.** $\hat P$ = 0.80 (RedPajama 6.9B), 1.56 (RefinedWeb 6.9B) and 2.79 (C4 6.9B, which has a recipe change); 0.82 and 1.00 for the over-trained 1.4B runs. The old §5.3 conclusion does not survive and is withdrawn. It is replaced by the Theorem 2 band (about ±1.8× at noise $2.6\times10^{-3}$) and the scale-amplification result.
2. **Size of the ladder test under a $\gamma$ mismatch of 0.005–0.02.** At $\sigma=10^{-4}$: 0.12–0.14, 0.25–0.29 and 0.61–0.71 for $\Delta\gamma=-0.005$, $-0.01$ and $-0.02$. A $\gamma$-free four-rung alternative is now given.
3. **The September 2026 anchor.** At $9.4\times10^{26}$ the frontier lies above every 240-run 50%-power bootstrap ceiling. No test can resolve penalties below 9.7× there (Theorem 2, iid $7.5\times10^{-3}$), and a run near $10^{27}$ landing on the forecast certifies only $1.7$–$5.6\times10^{25}$ FLOP (Table 3).
4. **Theorem 1 applied to Ho et al.'s estimates.** Not done. Their model is a time-augmented scaling law fitted to about 200 heterogeneous published perplexities. Applying our bound would need their full covariance and a reconstruction of their design, which we could not do reliably here. We discuss the qualitative consistency (§2, §6) and list this as a limitation, without claiming it as evidence for P1.

## What we did not do

- We did not run Exp. 17 at larger sample sizes.
- We did not implement SoftQ (Xu et al., 2026).
- We did not re-analyse Ho et al. (2024).
- We did not train any model, so P1–P4 remain predictions.
- Theorem 2 is proved for Gaussian noise with known covariance. A distribution-free version is open (Limitations).

## Integrity notes

Every new number is in `results/exp21_*`–`exp25_*`, `results/exp22_lecam.json` or `results/fig11_minimax_ladders.png`. New references were verified by web search in December 2026: Ho et al. (2024); Kricheli et al. (2026; NeurIPS 2026, arXiv:2605.08541); Epoch AI's Notable AI Models dataset (GPT-6 Astra row); Neyman & Pearson (1933); Le Cam (1973); Tsybakov (2009); Pearce & Song (TMLR 2024); and Gadre et al.'s Eq. (4), fitting set and 0.7% figures, from the ICLR 2025 proceedings PDF and the arXiv HTML. arXiv.org and epoch.ai could not be fetched directly from our sandbox, so these checks went through a search and extraction service.
