# Review, round 4: "Twice Is Free, Beyond Is Logarithmic: Pass@k Extrapolation as a Good–Toulmin Problem"

Reviewer role: independent area chair / senior reviewer. I read all earlier reviews and responses but formed my own judgement.
Recommendation: **major revision (weak reject for a NeurIPS main track as it stands)**. Overall score: **5/10**.

## 1. Summary

The paper asks how far a fixed-depth evaluation (n rollouts on each of M tasks) can extrapolate pass@k without assumptions on the law F of per-task success probabilities. The r3 version reframes the paper around three new results.

- **Theorem 6 (Poisson limit).** As n → ∞ at fixed s = k/n, finite-n Pratt lower bounds and Hoeffding-certified linear intervals converge to their counterparts in a Poisson-mixture problem: estimate 1 − E_G e^{−sλ}. The paper says this "proves the scale collapse".
- **Proposition 7 (free zone).** For s ≤ 2 in the limit, and s < 2 at finite n with an explicit bias b_n(k), the statistic 1 − (1 − s)^X gives an assumption-free interval at rate M^{−1/2}. For s > 2 it proves an achievable exponent 1/(2 + 1.763s). It also computes rigorous Poisson-limit brackets for M up to 10¹⁰, whose local slopes are close to 1/s. From this it conjectures R*_P = M^{−min{1/2, 1/s}+o(1)}.
- **Empirics.** A grader false-positive sensitivity analysis of the BoN jailbreaking conclusions, and a free-zone test on MATH/Pythia and BoN (1,535 cells, all covered).

Theorem 5 (k* = Θ(n·min{log M, n})) and the r2 finite-n bracket are kept and repositioned.

The revision is honest and careful, and every number I checked reproduces exactly. My main concern is novelty. The paper's own new framing ("a Good–Toulmin problem") is accurate, and for that reason much of what is new in r3 is already in the unseen-species literature. In particular, Orlitsky, Suresh & Wu (2016) treat the **Bernoulli-product (incidence) model**, which is the pass@k sampling model exactly. The paper cites that work only for the abundance setting. Section 6 gives the details.

## 2. Reproduction

I copied `code/`, `data/` and `results/` to a scratch directory and reran every script that is new or changed in r3, with OMP_NUM_THREADS=1 on 4 cores.

| Script | Runtime | Result |
|---|---|---|
| `exp_poisson.py` | 1 min 51 s | `poisson_bounds.csv` (99 × 11) and `poisson_exponents.csv` (44 × 7) **identical** to the stored files (max relative difference 0). |
| `fig_elbow.py` | seconds | `poisson_horizon.csv` **identical**. Figure 4 is consistent with the CSVs. |
| `exp_elbow_data.py` | 2 min 46 s | `elbow_data.csv` byte-identical; `elbow_data_summary.csv` identical. |
| `exp_bon_fp.py` | < 1 min | `bon_fp_sensitivity.csv` identical. |

Checks of the text against these outputs:

- **Exponent table (§5.4).** All 16 slopes match `poisson_exponents.csv` (window 10⁸–10¹⁰) to the stated precision. Example: s = 3 gives lower slope 0.3636 and upper slope 0.3245. The s = 16 window drift (0.090, 0.085, 0.080, 0.076) is correct.
- **Bracket ratio.** 2.02–5.42, median 2.85 (text: 2.0–5.4, median 2.9). Correct.
- **Table 2, n → ∞ column.** All 8 entries match `poisson_horizon.csv`. Example: δ = 0.02, M = 10¹⁰ gives 7.205/11.28.
- **Per-decade growth and end ratios.** 0.9n per decade (achieved) and 1.3n (impossible); ratios 1.675 at M = 10⁶ and 1.565–1.613 from 10⁷ to 10¹⁰. Correct.
- **Scale-collapse regularity.** The "within 0.4 (0.2 at δ = 0.02)" claim holds on Table 2.
- **Free zone.** Coverage 1400/1400 (MATH) and 135/135 (BoN), which I recomputed from the cell file. The largest ratio |err|/half-width is 0.94. MAEs 0.027/0.023/0.052 (MATH) and 0.018/0.012/0.035 (BoN) are correct, as are median half-widths 0.18/0.16 and BB beyond-2n MAEs 0.041/0.072 (MATH) and 0.034/0.069 (BoN).
- **"Half-width ≈ 0.021 at M = 10⁴, s = 1.5, n ≥ 64".** 1.5·√(ln 40/(2·10⁴)) + 0.0015 = 0.022. Correct.
- **Free zone "M ≥ 1.8 × 10⁴".** 4 ln 40/(2·0.02²) = 18,444. Correct.
- **Grader sensitivity (§6.2).** Every number matches the CSV:
  - RR +0.19 [−0.21, +0.57]; Opus +0.01; Llama-3-8B +0.03 [+0.005, +0.05]; Pro [−0.40, +0.009].
  - Power-law upper limits all < 0, e.g. RR −0.33 [−0.40, −0.27] and Flash −0.49 [−0.58, −0.41].
  - Break-even q: 3.1–11.3 × 10⁻⁵ (Opus to GPT-4o-mini), Cygnet 0.86 × 10⁻⁵, RR 5.7 × 10⁻⁵.
  - Implied rates: Cygnet 0.38·0.050/6000 ≈ 3.2 × 10⁻⁶; RR −ln(1 − 0.43·0.80)/10⁴ ≈ 4.2 × 10⁻⁵. Both correct.
- **Bias table, Proposition 7(ii).** Consistent with closed forms once one notes that k = round(sn). For example, the n = 16 "s = 1.9" column is really s = 30/16 = 1.875, and 0.875¹⁶ = 0.118 (see m3).

**No unbacked or mismatched results.** One quoted heuristic contradicts the paper's own computed table (M3). It is not a code/text mismatch, but it is a substantive inconsistency.

## 3. Status of round-3 issues

| Round-3 issue | Status |
|---|---|
| M1: min{log M, n} known (TKV/VKVK); incidence extrapolation | **Resolved in Section 2 as far as it goes.** The W1-Lipschitz argument for why TKV/VKVK give only k ≲ δn is correct and useful. But the new framing opens a larger gap (my M1 below). |
| M2: over-reading local bound / BoN outcomes | **Resolved.** The §6.5 wording is now accurate. |
| M3: grader false positives | **Resolved well.** The worst-case allocation is sensible, the per-attempt model is correctly derived (P(T_obs > k) = P(T_true > k)(1−q)^k), and the conclusions are scoped correctly. I verified the Table 11 rates in Hughes et al. Hughes et al. also say that false positives were "reclassified after manual human grading" and that extra stopping criteria (their §B.1) reduce early termination on false positives. So the public logs may already be partly cleaned; the worst-case framing remains appropriate. |
| M4: "sharp constants"; bracket divergence; collapse claim | **Mostly resolved.** "Sharp" is gone and the Poisson horizon bracket is stable (1.57–1.68). But the "proved collapse" claim is now over-stated in a new way (my M2). |
| M5: significance for the TTC question | **Not resolved.** There are still no reasoning-model, code or long-CoT data. |
| m1–m8 | Resolved (stale `SV_bound`, Cygnet in the abstract, explicit thresholds, BC bootstrap, cost caveat, rounding term, author note, R_lo caveat). |
| Ye (2026) numerical comparison | Still not done. The response's argument (Ye's optimality concerns M → ∞, this paper concerns finite M) is reasonable. |

## 4. Proof check

**Theorem 6(a). Correct as a one-sided statement.**
- Barbour–Hall gives d_TV(Bin(n, p), Poi(np)) ≤ (1 − e^{−np})p ≤ p. I verified the Barbour & Hall (1984) statement. Since G is on [0, Λ] with Λ ≤ n, the min in G^{(n)} is inactive and p ≤ Λ/n.
- Mixing is linear, so the M-fold product TV moves by at most MΛ/n at each endpoint. This gives the 2MΛ/n coverage slack, and the same slack works with the Hellinger-based TV bound used in the computation.
- Δθ moves by ≤ 2ζ_n, and the factor ½ gives −ζ_n.
- This yields liminf_n R*(n, ⌊sn⌋, M) ≥ R_lo^P(s, M) and nothing more.

**Theorem 6(b). Correct.**
- On p ≤ n^{−2/3}: |n ln(1 − pu) + npu| ≤ np²u² ≤ 4n^{−1/3} for large n. Together with |e^a − e^b| ≤ |a − b| on (−∞, 0], this gives uniform convergence of each term.
- On p > n^{−2/3}: |1 − pu|^n ≤ max(e^{−un^{1/3}}, (u − 1)^n) → 0 for every fixed u ∈ (0, 2), and the Poisson counterpart at λ = np ≥ n^{1/3} also → 0. So b_n → b_P.
- R_h on {0, …, n} is at most its range on ℕ.
- Conclusion: limsup R* ≤ inf_h(b_P + R_h·κ) = R_up^P.

**Theorem 6(c) and the abstract over-claim** (major issue M2 below).

**Proposition 7(i). Correct.**
- E(1 − u)^Y = e^{−uλ} is the probability generating function.
- For 1 < s ≤ 2, (1 − s)^Y ∈ [−(s − 1), 1], so the range is s and the half-width is max(1, s)κ. The two-point c/√M lower bound is standard.

**Proposition 7(ii). Correct.**
- E_p(1 − s)^X = (1 − ps)^n, and Z ∈ [0, s].
- The code's Lipschitz slack (n·s + k on a grid of 2 × 10⁶ points) is valid for s < 2, since max|1 − ps| = 1.
- Exactly at s = 2 the finite-n bias is 1 (p = 1), as stated.

**Proposition 7(iii). Correct.**
- u_j = js/q ≤ 2 with q = ⌈sL/2⌉, and w^j = e^{−u_jλ}. The bias is ≤ 2e^{−L²/q} ≈ 2e^{−2L/s}, and the range is ≤ 2S.
- Balancing e^{−2L/s} = (3+2√2)^L M^{−1/2} gives L = ln M/(4/s + 2 ln(3+2√2)) and error M^{−1/(2 + 1.763s)}. I re-derived this.
- Contribution 2 in §1 writes 1.77s; §5.4 writes 1.763s. Harmless but inconsistent.

**Poisson form of Theorem 5(b). Correct.** Pushing the moment-matching pair onto λ ∈ [0, μL²/s] and expanding e^{−λ}λ^y gives TV ≤ Σ_{m>L}(2μL²/s)^m/m!. This is the same bound as the binomial one after C(n, m)(2a)^m ≤ (2an)^m/m!.

**Theorem 5.** Unchanged. I agree with the r3 line-by-line check.

## 5. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Barbour & Hall (1984), Math. Proc. Camb. Phil. Soc. 95:473–480 (new) | Exists; volume and pages correct. Theorem 1 gives d_TV ≤ (1 − e^{−λ})Σp_i²/λ, which implies the ≤ p bound used. Correctly described. |
| Polyanskiy & Wu, arXiv:1902.05616; "Part I in Ann. Statist. 54(1), 2026" (new) | Exists. AoS 54(1):1–24 (Feb 2026), "Dualizing Le Cam's method for functional estimation I: General theory", confirmed in the IMS issue listing. The Fisher's-species rate Θ̃(n^{−min{1/(r+1), 1/2}}) and the "elbow effect" are stated in the arXiv abstract. Correctly described. Note that the species application is in Part II, so the AoS parenthetical should say that Part I contains only the general theory. |
| Vinayak, Kong, Valiant & Kakade (2019), ICML, PMLR 97, arXiv:1902.04553 (new) | Exists. Binomial(t, p_i) model, phase transition at t ≍ log N, W1 rates 1/t and 1/√(t log N). Correctly described. |
| Raghunathan, Valiant & Zou (2017), ICML (new) | Exists (PMLR 70). Multi-population Good–Toulmin. Correctly described. |
| Colwell et al. (2012), J. Plant Ecol. 5(1):3–21 (new) | Exists; authors and pages correct. |
| Chao et al. (2014), Ecol. Monogr. 84(1):45–67 (new) | Exists; authors and pages correct. The "extrapolate ≤ 2–3× the reference sample" advice is the standard recommendation of this literature. |
| Hughes et al. (2024), App. E.1, Table 11 (newly used) | Verified. Text-modality false-positive rates: Circuit Breaking 43%, Opus 3%, Sonnet 2%, Cygnet 38%, GPT-4o 1%, 4o-mini 1%, Flash 3%, Pro 5%, Llama3 8B 6%. All exactly as quoted. |
| Orlitsky, Suresh & Wu (2016) | Exists. **Under-described**: the arXiv version (1511.07428) states that the guarantees "apply to all four standard sampling models … multinomial, Poisson, hypergeometric, and **Bernoulli product**". Its abstract also states the Good–Toulmin "population twice as large" result (see M1). |
| Kazdan et al. (2025), arXiv:2510.05197 | Exists. The author order on the arXiv PDF is Kazdan, Sullivan, Schaeffer, Allouah, Yu, Levi, Koyejo; the paper lists Sullivan fourth. Minor. |

No nonexistent or fabricated references. One reference (OSW 2016) is materially under-described in a way that affects the novelty claim. Massart (1990) and Selman et al. (1994) are in the reference list but are not cited in the body.

## 6. Novelty and prior work

**M1 (major). The new results are, to a large extent, the Good–Toulmin / Fisher-species results in their incidence (Bernoulli-product) form, and the paper does not acknowledge that this form exists.**

- *The model is the same.* With tasks as "species" and the n rollouts as sampling units, task i is "detected" in a rollout with probability p_i. That is Orlitsky–Suresh–Wu's Bernoulli-product model.
- *The quantity is the same.* With Φ_x the number of tasks with X = x, the paper's estimator is M⁻¹Σ_i [1 − (1−s)^{X_i}] = (1 − Φ_0/M) − M⁻¹Σ_{x≥1}(−t)^x Φ_x with t = s − 1. This is literally (observed fraction) + Û^GT(t)/M, the Good–Toulmin estimator, and pass@((1+t)n) − pass@n = E[U(t)]/M exactly.
- *"Twice is free" is already published for this model.* OSW's abstract says Good and Toulmin's estimator "predicts U for all t ≤ 1, thereby showing that the number of species can be estimated for a population twice as large as that observed". OSW prove guarantees for t up to ∝ log n in all four sampling models, including Bernoulli-product.
- *Consequences for the claims.*
  - The paper's headline (title, abstract, Proposition 7(i)–(ii)) is therefore a re-derivation of a known fact in the same sampling model, with an explicit finite-n bias bound.
  - The "Θ(log M) horizon" is likewise OSW's t ∝ log n.
  - The paper's Section 2 says the Poisson-limit problem is "a known-population-size relative" of Fisher's problem and cites OSW only for smoothed GT in the abundance setting. That is not an accurate account of the overlap.
- *The conjecture may already follow from known results.* Via the identity above, the upper half of the elbow conjecture (exponent ≥ 1/s, up to logs) looks like a direct corollary of the Polyanskiy–Wu Fisher-species upper bound with r = s − 1. One normalisation step is needed: PW normalise by sample size, here by M, and these coincide when E λ is bounded. The lower half may need care because M is known, but the PW χ²-modulus construction is the obvious route. The paper treats the min{1/2, 1/s} exponent as an open conjecture supported by computation, and it does not try the reduction. I would expect a referee in the species-estimation community to say the conjecture is essentially known.
- *What remains new.*
  - The explicit finite-n bias table.
  - Theorem 6's one-sided transfer from binomial to Poisson.
  - The computed constants and horizons, which are useful to practitioners.
  - The W1-Lipschitz observation about TKV/VKVK.
  - The empirical work, especially the BoN analysis and its false-positive sensitivity.

  This is a modest theoretical contribution for a main-track theory + methodology paper.
- *Concurrent work.* A search turned up "Extrapolation Is an Assumption: Sharp Limits for Pass@k Forecasting" (Zenodo DOI 10.5281/zenodo.21698610; GitHub `andotheror/passk-forecasting-limits`; 2026). It proves the 2E_{b,k} identified-diameter theorem, uses Newman–Rivlin for a k ≍ b² transition, extends to finite task sets via a Hellinger modulus and to capped adaptive policies, and evaluates smoothed Good–Toulmin as a pass@k baseline on 22 public response banks. It explicitly identifies pass@k with Colwell et al.'s (2004) incidence accumulation curve and OSW's Bernoulli-product estimators.
  - I could not establish its exact date, so I do not treat it as prior art.
  - It overlaps heavily with Sections 4–5.1 and with the Good–Toulmin framing, and should be cited and discussed.
  - Colwell et al. (2004), the incidence-based accumulation paper, is also the more precise ecology citation for the identical functional.

## 7. Other major issues

**M2. "Theorem 6 proves the scale collapse" overstates what is proved.**
- What Theorem 6 gives is a sandwich in the limit: liminf R* ≥ R_lo^P and limsup R* ≤ R_up^P. The two ends differ by a factor of 2.0–5.4. This does **not** show that R*(n, ⌊sn⌋, M) converges to a function of (s, M), so "the minimax half-width depends on (n, k) asymptotically only through s" (Abstract, §1) is not proved.
- It also does not show that the *computed finite-n* bracket ends converge to the Poisson ends, as (c) and the abstract ("every lower bound and every certified linear interval … converges") say.
  - The finite-n R_lo is a sup over all binomial pairs. Theorem 6(a) only shows it is asymptotically ≥ R_lo^P.
  - The finite-n R_up uses general h ∈ ℝ^{n+1} (Chernoff). Theorem 6(b) only covers the (1 − u)^y family.
- The observed "approach from above" is therefore not implied by the theorem, as the Limitations section half-admits.
- A real collapse theorem would need R*(n, ⌊sn⌋, M) → R*_P(s, M), for example via Le Cam deficiency between the binomial and Poisson mixture experiments, with care at p near 1.
- Please restate the claims as "asymptotically sandwiched between two functions of (s, M)", or prove the stronger statement.

**M3. The "practical reading" contradicts the paper's own computed horizons.**
- §5.4 says each extra multiple of n beyond 2n "multiplies the number of tasks needed by 1/δ", "a factor of 50 per extra n at ±0.02". §1 says the horizon is "of order log M/log(1/δ)", i.e. ≈ 0.59n per decade at δ = 0.02.
- The paper's own Poisson horizon table gives 0.9n (achieved) to 1.3n (impossible) per decade. That is a factor of about **13** (achieved: 3.64 → 7.21 over 10⁶–10¹⁰) or about **6** (impossible: 6.09 → 11.28) per extra n, not 50.
- The heuristic ignores the s-dependent constant in R ≈ C(s)M^{−1/s}.
- This number is the paper's main practitioner take-away and should be replaced by the computed figure.

**M4. The exponent evidence is weaker than presented, and partly limited by the discretisation.**
- *Upper bound.* R_up^P uses a fixed basis of 31 exponents u_j ∈ {0, 0.065, …, 1.95}. At large s and M the certified upper bound is bias-dominated:
  - s = 16, M = 10¹⁰: bias 0.082 of 0.096;
  - s = 12: 0.052 of 0.062;
  - s = 8: 0.021 of 0.027.

  With a fixed degree the bias floor eventually stops R_up from decaying. So the downward drift of the upper slopes, which is the stated evidence that s ≥ 6 slopes "decrease toward 1/s", may be an artefact of the basis.
- *Both slopes still drift at 10¹⁰, even for small s.* For s ≤ 4 the upper slopes have already crossed below 1/s: s = 2.5 gives 0.402 → 0.366 against 1/s = 0.400, and s = 3 gives 0.346 → 0.325 against 0.333.
- *The bracket widens with M.* For s = 2.5–6 the bracket ratio increases with M (s = 2.5: 3.1 → 5.4 from 10⁴ to 10¹⁰).
- *What this means.* The data at M ≤ 10¹⁰ do not pin the exponent to 1/s. They are consistent with 1/s, but they do not discriminate it from neighbouring values.
- *Suggested remedy.* Report the sensitivity of the slopes to JDEG/UMAX and to the λ-grid. Better, attempt the PW reduction (M1), which would make the computations a check rather than the evidence.

**M5. The elbow is not tested on data.** §6.4 shows that the s < 2 estimator is valid and that parametric errors are larger at s = 4 and 16 than at s < 2. Nothing is evaluated in 2 < s < 4, and there is no assumption-free estimator beyond 2n to compare. Parametric errors growing with extrapolation distance is expected and says nothing specific about s = 2.
- The 100% coverage is uninformative: median half-widths are 0.16–0.18 at M ≈ 150, which the paper concedes.
- For BoN at s = 1 the "truth" 1{T ≤ n} is a deterministic function of the same data, so the estimator's error there is 0 by construction (MAE_GT = 0.000 in the per-s output). For 1 < s < 2 the truth is partly determined by the data. These cells should be excluded or flagged.
- The empirical support for the "elbow" is therefore the Poisson computation alone.

**M6. Significance for the research question (unchanged from r3).**
- The paper answers "how far can a fixed-depth evaluation certify?". It does not directly answer "how much more can TTC give?".
- The only frontier evidence is BoN jailbreaking with a classifier grader. There are still no reasoning models, code or long-CoT data.
- The practical recommendation ("free up to 2n, then log") restates the incidence-extrapolation rule of thumb, as the paper itself notes.

## 8. Minor issues

- **m1.** Contribution 2 says 1/(2 + 1.77s); §5.4 says 1/(2 + 1.763s).
- **m2.** Polyanskiy–Wu: the AoS Part I contains only the general theory. The species rates are in Part II (arXiv 2019/2023). Adjust the parenthetical.
- **m3.** The Proposition 7(ii) table's "s = 1.9" column uses k = round(1.9n). For n = 16 that is s = 1.875 (bias 0.118); at s = 1.9 exactly the bias would be 0.9¹⁶ ≈ 0.185. State the realised s or use exact k/n.
- **m4.** Kazdan et al. author order (Sullivan is second on the arXiv PDF). Massart (1990) and Selman et al. (1994) are listed but not cited in the text.
- **m5.** `exp_elbow_data.py` prints a per-s "cover" column with values such as 0.0036, apparently from a groupby mean on an object-dtype column. The CSV summary is correct (1.0); only the console table is wrong. Fix it to avoid confusion.
- **m6.** §5.3: "R_lo(n)/R_lo^P is never below 1 at M ≤ 10⁶" is presented as support for Theorem 6. It is an observation outside the theorem (see M2).
- **m7.** The "MAE 0.027 vs 0.023" comparison: the MATH truth is the 10,000-sample estimate, which includes the subset's own samples. This is minor at n ≤ 128, but say so.

## 9. Questions for the authors

1. Can Proposition 7 and the Θ(log M) horizon be derived directly from Orlitsky–Suresh–Wu's Bernoulli-product results, via pass@((1+t)n) − pass@n = E U(t)/M? If not, what exactly prevents it?
2. Does the PW Fisher-species upper bound with r = s − 1 give the upper half of the conjecture after normalising by M? What changes for the lower bound when M (the number of species) is known?
3. How do the s ≥ 6 upper slopes change if JDEG is doubled or UMAX is raised toward 2?
4. Can Theorem 6 be strengthened to R* → R*_P, for example via Le Cam deficiency on laws with bounded λ plus a separate argument for p near 1?
5. How does this work relate to "Extrapolation Is an Assumption: Sharp Limits for Pass@k Forecasting" (Zenodo 10.5281/zenodo.21698610)?

## 10. Scores

| Criterion | Score |
|---|---|
| Novelty | 4 |
| Rigor | 6 |
| Correctness | 7 |
| Significance | 5 |
| Clarity | 7 |
| Reproducibility | 9 |
| **Overall** | **5** |

**Decision: major revision (weak reject for the main track).**

What is good:
- The work is careful and honest, and the numerics reproduce exactly.
- The BoN false-positive analysis settles the r3 concern well.
- The proofs I checked are correct.

Why the score is 5 and not higher:
1. The r3 reframing as a Good–Toulmin problem is apt, but it shows that the new headline results are largely known in the identical (Bernoulli-product) model. That model is not acknowledged, and the central conjecture may follow from Polyanskiy–Wu.
2. Theorem 6 is advertised as proving a collapse of the minimax risk, but it proves only a one-sided transfer for each bracket end.
3. The main practitioner heuristic ("50× tasks per extra n") contradicts the paper's own computed table by a factor of 4–8.

**Single most valuable change.** Engage with OSW's Bernoulli-product results and Polyanskiy–Wu head-on. Either derive Proposition 7 and the elbow rate from them, and then state honestly that the contribution is the pass@k translation, the finite-n constants and the empirics, or show precisely what they do not cover. Correct the scope of Theorem 6 and the practical reading at the same time.
