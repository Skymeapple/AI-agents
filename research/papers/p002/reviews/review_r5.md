# Review, round 5: "Early Stopping Halves the Reach of Pass@k Extrapolation: Sharp Limits for Forecasting Test-Time Compute"

Reviewer role: independent area chair / senior reviewer. I read all four earlier reviews and responses, but the judgement below is my own.
Recommendation: **major revision (borderline; workshop-ready, not yet a main-track accept)**. Overall score: **6/10**.

## 1. Summary

The r4 version accepts the r4 review's diagnosis that the earlier headline results (the "free zone" k ≤ 2n and the log-M horizon) are the Good–Toulmin / Fisher-species results in incidence form. It rebuilds the paper around four items.

- **Theorem 7.** The r3 elbow conjecture, now proved via Polyanskiy–Wu (PW) Lemma 14. It adds an explicit constant-free upper bound (2 ln(2/ε)/M)^{min{1/2,1/s}} via Fenchel–Rockafellar duality.
- **Theorem 8 (new).** In the Poisson limit, the parametric "reach" is 2 for full records (FULL) and 1 for first-success records (FS). The two-stage design TS(a) has reach ≥ max(2a, 2 − a).
- **Proposition 9 (new).** Beyond the reach, the TV modulus is bounded by t^{ω}, with ω a harmonic measure. For FS this gives the achievable exponent (1/π) arcsin(1/s).
- **Evidence.**
  - Computed finite-depth minimax brackets for FULL and FS at D = 32 and 64.
  - A paired "read the same rollouts two ways" comparison on MATH/Pythia and BoN jailbreaking.
  - The r3 empirical material, retained.

The response to r4 is honest and thorough. Most r4 issues are resolved. The new design theorem is a clean, genuinely useful observation with an elementary and (as far as I can check) correct proof. My remaining concerns are about **significance and framing**:

1. The headline compares designs at an equal *cap*, not at equal *cost*.
2. The rigorous finite-M separation at practical precisions is much smaller than the abstract's "9.9×" suggests.
3. "Sharp" in the title is not earned for the new FS result.
4. The real-data effect is modest.

## 2. Reproduction

I copied `code/`, `data/` and `results/` to a scratch directory and reran every script that is new in r4, with OMP_NUM_THREADS=1 on 4 cores.

| Script | Runtime | Result |
|---|---|---|
| `DDEPTH=32 exp_design_reach.py` | 1 min 55 s | `design_reach_bounds_D32.csv` (70 × 12) and `design_reach_exponents_D32.csv` (30 × 8) **identical** to the stored files (max relative difference 0). |
| `DDEPTH=64 exp_design_reach.py` | 3 min 45 s | `design_reach_bounds_D64.csv` and `design_reach_exponents_D64.csv` **identical** (max relative difference 0). |
| `exp_design_data.py` | < 3 min | `design_data.csv` and `design_data_summary.csv` **byte-identical**. |
| `fig_reach.py` | seconds | `design_reach_horizon.csv` **identical**; Figure 4 regenerated. |
| `exp_design_reach.py tv` | 21 s | `design_tvmod.csv` **byte-identical**. |

Checks of the text against the outputs:

- **Table 2 (D = 32 slopes).** All 32 entries match `design_reach_exponents_D32.csv` to 3 decimals. Examples:
  - FS, s = 2: 0.293 / 0.218 / 0.201, R_up slope 0.184.
  - FULL, s = 3: 0.381 / 0.361 / 0.331, R_up slope 0.314.
- **"9.9×" (abstract, §5.5).** At M = 10⁸, s = 2: FS R_lo = 0.003546 and FULL R_up = 0.000357, ratio 9.93. Correct.
- **M = 10⁶, s = 2.** FS R_lo ≥ 0.0089 vs FULL R_up 0.0029. Correct.
- **"FS 1.5× ≈ FULL 3×".** [0.0028, 0.0113] vs [0.0035, 0.0126]. Correct.
- **Tasks for ±0.02 at k = 2D (`design_reach_horizon.csv`).** FULL is achieved at M ≈ 1.88/1.87 × 10⁴ and impossible below 2.08/2.06 × 10³. FS is impossible below 2.39/2.37 × 10⁴ and achieved at 7.6/8.2 × 10⁶. At s = 1.5: 1.04 × 10⁴ (FULL) and 1.19 × 10⁵ (FS). All correct.
- **D = 32 vs D = 64 (stored files).** "Lower-bound slopes within 0.02 in every cell; largest difference 0.018, FULL s = 3." The stored files give a largest difference of **0.0195** (FULL, s = 3, M = 10⁶–10⁸: 0.3305 vs 0.3500). "Within 0.02" holds, but "0.018" is wrong (minor, m1). The FS R_lo values agree to within 0.95% (text: 1%). Correct.
- **Bracket ratios "2.5–6.5 (finite-D designs)".** 2.45–5.82 (D = 32) and 2.45–6.52 (D = 64). Correct.
- **Theorem 7 vs R_up^P.** The bound (2κ)^{min(1,2/s)} over R_up^P ranges from 0.9999998 to 2.81 over the 99 cells, with equality at s = 2. Correct (but see m3 on "as they must").
- **TV-modulus check (`design_tvmod.csv`).**
  - FULL at s ≤ 2 equals t.
  - FULL at s = 3/4 is at 0.44–0.65 of the bound, with decay exponents 0.700–0.713 and 0.548–0.562.
  - FS is at 0.14–0.32 of the bound.
  - All as stated.
- **Design effect (§6.4 table).** Every half-width, MAE and cost entry matches `design_data_summary.csv`.
  - Width ratios: 1.07–1.09 at s = 1.25, 1.11–1.13 at s = 1.5, 1.12–1.15 at s = 2.
  - MAE ratios: 1.31–2.07 at s = 1.5 and 1.43–2.58 at s = 2 (text "1.3–2.6", "1.4–2.6").
  - Coverage is 1.0 everywhere.
- **Free zone (§6.4; `elbow_data_summary.csv`).**
  - Coverage 1400 + 108 = 1,508 cells.
  - MAEs 0.027/0.023/0.052 (MATH) and 0.022/0.014/0.040 (BoN).
  - BB beyond-2n MAE sequences match.
  - Median half-width 0.18.
  - One small overstatement: "PL's errors are about three times larger" is 2.3–2.8× (m2).

**No unbacked or mismatched results that affect any conclusion.** The one numeric slip (0.018 vs 0.0195) is cosmetic.

## 3. Status of round-4 issues

| Round-4 issue | Status |
|---|---|
| M1: overlap with OSW Bernoulli-product / PW Fisher species | **Resolved.** Section 2 now gives the exact Good–Toulmin identity and credits OSW and PW plainly. Proposition 7 is relabelled. Limitations repeats the overlap. This is now an honest account. |
| M2: Theorem 6 over-claim ("proved collapse") | **Resolved.** It is now a sandwich, with an explicit "does not prove" clause. The strengthened (b) for g ∈ c₀ is correct (§4). |
| M3: "50× per extra n" contradicts the computed table | **Resolved.** 1/δ is now stated as a worst-case upper bound, with the computed factors ≈13 and ≈6 per extra n. |
| M4: exponent evidence weak / basis-limited | **Resolved by Theorem 7** for FULL. JDEG/UMAX sensitivity was not run; acceptable now that the exponent is a theorem. |
| M5: elbow not tested on data; BoN s = 1 cells | **Resolved as far as possible.** The 27 tautological cells are excluded. The text now says plainly that point errors show no break at s = 2 and that the elbow is a statement about certification. I accept the rebuttal. |
| M6: significance for the TTC question; no reasoning-model data | **Partly addressed.** The design result is relevant to evaluation practice, but there are still no reasoning/code/long-CoT data (see M4 below). |
| m1–m7 | All resolved: 1.77/1.763 removed with Prop 7(iii); PW parenthetical fixed; realised-s column; Massart/Selman cited; console table fixed; m6, m7 stated. |
| Dewasurendra (2026) | Cited and discussed as prior work. I confirmed its existence, title and author (Semantic Scholar entry; GitHub repo with a 2026-07-30 timestamped first version; author PDF). Its abstract: identified-diameter 2E, Newman–Rivlin k ≍ b², Hellinger finite-task extension, "adaptive policies with a per-task cap". Its Proposition 2 shows that a capped adaptive policy is no more informative than full records *at the identification level*. It does not give the FS reach result, so the paper's characterisation is fair. The paper should cite that Proposition 2 explicitly, since FS is such a policy (m4). |

## 4. Proof check

**Theorem 6(b), extended to g ∈ c₀. Correct.**
- On p ≤ n^{−2/3}, |E_Bin g − E_Poi(np) g| ≤ 2‖g‖_∞·TV ≤ 2‖g‖_∞p (Barbour–Hall).
- |⌊sn⌋ ln(1−p) + snp| ≤ snp²(1 + o(1)) + p gives the stated 2sn^{−1/3} + p.
- On p > n^{−2/3}, the multiplicative Chernoff bound P(X ≤ μ/2) ≤ e^{−μ/8} with μ ≥ n^{1/3} is right. g ∈ c₀ then makes E_Bin g → 0 uniformly, and the target (1−p)^{⌊sn⌋} → 0.
- Since b_P ≥ 0, limsup b_n ≤ b_P follows.

**Theorem 7(a). Correct.**
- *Step 1.* The adjoint of A : c₀ → C₀[0, ∞) maps finite measures to ℓ₁ sequences ΔP. ψ(u) = ‖f − u‖_∞ is continuous everywhere, so Fenchel–Rockafellar has no duality gap. The conjugates give exactly sup{⟨Δ, f⟩ : ‖Δ‖ ≤ 1, ‖ΔP‖₁ ≤ t}.
- *Step 2.* The generating-function identity Σ_y ΔP(y)w^y = φ(w − 1) is correct.
- *The map.* w = 1/z maps {Re z < 0, |z + 1| > 1} onto the strip −1/2 < Re w < 0. (The circle |z + 1| = 1 is the line Re(1/z) = −1/2.)
- *Three lines.* log|φ(1/w)| ≤ −2Re(w)·log t gives t^{2/s} at w = −1/s.
- *Source.* I confirmed in the arXiv text of PW (1902.05616) that Lemma 14 defines exactly this modulus (their eq. (87)) and that its proof uses the three-lines theorem.
- *Wording (m5).* "Attained by a linear estimator" should read "approached by". The infimum over c₀ need not be attained, which is why Step 3 carries η.

**Theorem 7(b). Correct, given PW (89).**
- I confirmed that PW apply (89) with t = n^{−1/2} and s = r + 1 to obtain their Fisher-species lower bound. The use here with t = M^{−1/2} is the same.
- The arithmetic checks: (1 + 1/M)^M − 1 ≤ e − 1, TV ≤ ½√χ² ≤ 0.656, and (1 − 2ε − TV)/2 ≥ 0.12.
- The PW class {∫θ dπ ≤ 1} is contained in the paper's class, so the lower bound transfers.
- A normalisation remark would help: PW's ‖·‖_TV convention may differ from the paper's by a factor of 2. This does not affect rates.

**Theorem 8. Correct. This is the paper's main new result, and I checked it in detail.**
- *"If" parts.*
  - E(1 − s)^Y = e^{−sλ}.
  - P(min(E, 1) ≥ s) = e^{−sλ} for s ≤ 1.
  - For TS: E[1{Y₁ = 0}(1 − u)^{Y₂}] = e^{−aλ}e^{−u(1−a)λ} = e^{−sλ}, with u ≤ 2 ⇔ s ≤ 2 − a. Also (1 − s/a)^{Y₁} is bounded for s ≤ 2a.
  - All correct.
- *Step 1 (rate ⇒ L² representation).*
  - G₁ = (1 + εh)G₀ is a law when ε‖h‖_∞ ≤ 1, which is the stated condition on M.
  - χ²(π₁‖π₀) = ε²‖Kh‖²_{π₀} because π₁/π₀ = 1 + ε·Kh.
  - Δθ = ε⟨f, h⟩ ≥ C/√M.
  - The two-point bound gives √M·R* ≥ 0.12C for all M ≥ M₀(C), hence √M·R* → ∞.
  - Converse: boundedness of Kh ↦ ⟨f, h⟩ on the range of K, extension to the closure, and Riesz give K*g = f + c, G₀-a.e. Continuity in λ then holds for the g's arising here.
  - Correct.
- *Step 2 (growth), FULL.*
  - Gamma(y+1) puts mass ≥ c₀ on [y, y + √(y+1)], so π₀(y) ≥ c(1 + y)^{−3}.
  - Since Σ g²π₀ < ∞ forces g(y)²π₀(y) bounded, |g(y)| ≤ C(1 + y)^{3/2}.
  - Then E_{−R}g = e^{R}Σ g(y)(−R)^y/y! is bounded by C′(1 + R)^{3/2}e^{2R}.
  - This is incompatible with e^{sR} + c for s > 2.
- *Step 2 (growth), FS.*
  - The density of τ on (0, 1) is ∫λe^{−λx}dG₀ ≥ c, so g ∈ L²(0,1) ⊂ L¹.
  - The bound (R‖g‖₁ + |g(1)|)e^{R} is incompatible with e^{sR} for s > 1.
  - Correct.
- *Remark.* At s = 2 (FULL) and s = 1 (FS) the growth bounds do not exclude the identity, consistent with the "if" parts.
- *TS(a).* The paper correctly says that only a lower bound on the reach is proved.

**Proposition 9. Correct.** I re-derived the conformal map.
- z ↦ z² sends the left half-plane to ℂ \ (−∞, 0] (the imaginary axis goes to the negative reals) and the slit [−1, 0) to (0, 1]. So the domain goes to ℂ \ (−∞, 1].
- w ↦ √(w − 1) then gives the right half-plane, with the slit mapped to i[−1, 1] and −s mapped to √(s² − 1).
- The harmonic measure of i[−1, 1] at x > 0 is (2/π)arctan(1/x) = (2/π)arcsin(1/s) at x = √(s² − 1).
- Values: 0.295, 0.232, 1/6, 0.108 at s = 1.25, 1.5, 2, 3. All correct.
- The "K ⊇ [−1, 0]" step uses ΔP([x, 1]) = φ(−x), which is correct.
- The two-constants theorem needs boundedness at ∞, which holds since |φ| ≤ 1 on the closed half-plane.

**Theorem 5 and Proposition 4.** Unchanged; checked in earlier rounds.

## 5. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Colwell, Mao & Chang (2004), *Ecology* 85(10):2717–2727 (new) | Exists (doi 10.1890/03-0557). A binomial-mixture model for incidence-based accumulation; moment-based interpolation; likelihood extrapolation said to be reliable to "doubling or tripling" the sample. Correctly described. |
| Dewasurendra (2026), Zenodo 10.5281/zenodo.21698610 (new) | Exists. Title matches, GitHub `andotheror/passk-forecasting-limits` holds a timestamped 2026-07-30 first version, and the abstract matches the paper's description. Correctly described (see m4 on its Proposition 2). Note that the r4 title subtitle "Sharp Limits for …" now nearly duplicates this prior work's subtitle "Sharp Limits for Pass@k Forecasting" (m6). |
| Polyanskiy & Wu, arXiv:1902.05616, Lemma 14 / eqs. (87)–(89) (newly relied on) | Verified in the arXiv text. Lemma 14 defines δ(s, t) for the Poisson kernel exactly as the paper states, the proof uses three lines (plus Paley–Wiener), and (89) is applied with t = n^{−1/2}, s = r + 1 for the Fisher-species lower bound. Correctly described. |
| Massart (1990), *Ann. Probab.* 18(3):1269–1283 (newly cited) | Exists; tight DKW constant. Correct. |
| Selman, Kautz & Cohen (1994), AAAI-94, 337–343 (newly cited) | Exists; pages 337–343. Correct. |
| Good & Toulmin (1956), *Biometrika* 43(1–2):45–63 (newly central) | Exists; correct volume and pages. Correctly described. |
| Kraus, Vassilevski & Zikatanov (2012), *CMAM* 12(4):448–468 | Exists; correct. |
| Ye (2026), arXiv:2611.21266 | Exists (Kuancheng Ye; v2 17 Nov 2026). Fixed-benchmark binomial mixtures, variance-adaptive LP regions, first-order worst-case optimality of the identification width. Correctly described. |
| Singh & Singh (2026), arXiv:2609.09245 | Exists; non-identification beyond the free moments. Correctly described. |

No nonexistent or misdescribed references. Kazdan et al.'s v2 author order: I could not render the v2 author list (the r4 reviewer reported Sullivan second). Not material.

## 6. Novelty and prior work

**Theorem 8 / Proposition 9 are, as far as I can find, new in this form.**
- I searched pass@k, sequential-sampling and species literatures. I found no statement that early stopping reduces the parametric extrapolation reach from 2 to 1, nor a harmonic-measure exponent for censored-exponential mixtures.
- Dewasurendra's Proposition 2 is related but different. It shows that capped adaptive policies cannot beat the identification limit of full records. It does not show that FS loses the free zone.

**The design question itself is not new, and the paper (and especially the response letter) overstates this.** The response says the species literature lacks the result "because ecologists do not control the sampling protocol". That is not correct.
- The occupancy-modelling literature compares the **"removal design"** with the "standard design". The removal design stops surveying a site after the first detection, which is exactly FS. See MacKenzie & Royle (2005, *J. Appl. Ecol.* 42:1105–1114, "Designing occupancy studies: general advice and allocating survey effort"). They find the removal design most efficient under constant detection but less robust when detection is heterogeneous.
- Heterogeneous detection is precisely the setting here. This is the natural ecological antecedent of Theorem 8, although parametric.
- It should be cited. Theorem 8 can then be presented as a nonparametric, rate-level sharpening of the known "removal designs are fragile under heterogeneity" folklore.
- More broadly, the "only if" argument (a parametric rate forces an L² unbiased representation, then an entire-function growth obstruction) is standard machinery in semiparametric efficiency and unbiased-estimability arguments. It is elementary, which the paper honestly says.

**Net novelty.** One clean new theorem (Theorem 8), a neat corollary-style rate bound (Proposition 9, upper bound only), and an explicit-constant version of PW's elbow (Theorem 7(a)). The rest is now honestly credited to OSW, PW, Colwell et al., Singh & Singh and Dewasurendra. For a NeurIPS theory + methodology paper this is a modest but real contribution.

## 7. Major issues

**M1. The headline compares designs at equal cap, not at equal cost, which weakens the practical message ("record everything you sample").**
- Reach is measured in units of the per-task cap n. But FS(n) costs E[min(T, n)] = Σ_{j<n}(1 − pass@j) per task, not n.
- The fair practical comparison is at matched expected compute. An FS run capped at n′ > n with E[min(T, n′)] = n certifies pass@k for *all* k ≤ n′ directly, with Hoeffding/DKW half-width κ and no extrapolation. FULL(n) gets pass@k only up to 2n, with range s·κ.
- Whenever pass@j rises quickly (many easy tasks), FS capped at 2n costs less than FULL(n) and dominates it on [n, 2n].
- On the paper's own data the saving is only 6–15%, so FULL(n) wins there. But that is a property of these hard benchmarks, not of the design.
- The paper notes the known-K case (Section 6.1) and gives the TS(a) cost formula, but never puts the main comparison on a cost axis.
- **Requested:**
  - a cost-matched version of Theorem 8's message: for a given expected rollout budget per task, which design maximises the certifiable range at rate M^{−1/2}, as a function of the law;
  - a cost-matched version of the §6.4 / Table 2 comparison, e.g. FS at cap n/c vs FULL(n) with c the realised cost fraction.
- Without this, "Early Stopping Halves the Reach" is true but easy to misread as "early stopping is worse per unit compute", which is not shown.

**M2. The rigorous finite-M separation at practical precisions is much smaller than the abstract suggests.**
- The abstract leads with "9.9× at M = 10⁸", which compares an FS *lower* bound with a FULL *upper* bound, and is rigorous. But at the scales evaluators actually face the rigorous separation is small.
- From `design_reach_horizon.csv` at ±0.02, k = 2D: FULL is *achieved* at M ≈ 1.9 × 10⁴, and FS is *provably impossible* only below M ≈ 2.4 × 10⁴. So the proven gap in required tasks is a factor of **≈1.3**.
- The striking FS figure (7.6–8.2 × 10⁶) is an upper bound from one procedure. The FS bracket in M spans a factor of ≈300.
- Likewise at M = 10⁶ the proven ratio is 0.0089/0.0029 ≈ 3, and at benchmark scale it is 12–15% in width.
- The paper reports all these numbers, to its credit. But the abstract and introduction should lead with the rigorous gap at practically relevant (M, δ) and state the FS bracket width, not the most favourable ratio.
- Tightening the FS lower or upper bound at moderate M (e.g. a better FS estimator than the LP-linear one, or a sharper FS lower-bound construction) would substantially strengthen the empirical-theoretical case.

**M3. "Sharp" is not earned for the new result, and the FS tightness claim in the Conclusion is not supported by the paper's own computations.**
- *What is not sharp.*
  - For FS, only an upper bound on the exponent, (1/π)arcsin(1/s), is proved; the paper says this is open.
  - TS(a) has only a lower bound on its reach.
  - Theorem 7(b)'s constants are unspecified.
- *What the computations show.* The Conclusion says "our computations suggest that little better is possible". The paper's own evidence points the other way, or is at best inconclusive.
  - At D = 32 and 64 the FS lower-bound slopes at M = 10⁶–10⁸ are 0.368, 0.280, 0.201, 0.137 (s = 1.25, 1.5, 2, 3). Proposition 9 gives 0.295, 0.232, 0.167, 0.108, so the slopes sit 17–27% above.
  - The paper's TV-modulus LP (`design_tvmod.csv`) decays at roughly t^{0.66}, t^{0.53}, t^{0.41}, t^{0.29} per decade for s = 1.25, 1.5, 2, 3. That corresponds to exponents ≈0.33, 0.27, 0.20, 0.14, close to the lower-bound slopes and *above* Proposition 9's ω/2.
  - Both computations are on finite grids and could drift, so they do not refute Proposition 9's tightness. But they do not support it either.
- **Requested:**
  - drop "Sharp" from the title, or restrict it to the FULL results;
  - rephrase the Conclusion;
  - ideally, attempt a matching FS lower bound (a χ²-modulus construction in the spirit of PW (89) on the segment geometry), or state the gap as a conjecture with the computed values.
- Note also that the subtitle now almost duplicates the prior work's ("Sharp Limits for Pass@k Forecasting").

**M4. Significance for the research question remains limited (carried over from r3/r4).**
- The question is "how much more can test-time compute buy?". The paper's answer is about what fixed-depth evaluations can *certify*.
- The new design result is relevant to practice. But all theorems are Poisson-limit statements, and the real-data effect at M ≈ 150 is 7–15% in certified width. There are still no reasoning-model, code or long-CoT data.
- The authors explain why (no API/GPU/HF access). That is understandable, but a main-track venue will weigh it.
- The single most convincing addition would be one modern repeated-sampling bank (e.g. any public 100+-sample-per-problem reasoning/code release) with the paired FULL/FS comparison and a cost axis.

## 8. Minor issues

- **m1.** §5.5: the largest D = 32/64 lower-slope difference is 0.0195 (FULL, s = 3, M = 10⁶–10⁸), not 0.018. Note also that this FULL slope moves *away* from 1/3 with D (0.331 → 0.350); one sentence on why would help.
- **m2.** §6.4: "PL's errors are about three times larger" is 2.3–2.8×.
- **m3.** §5.3: "So the computations sit inside the theorem, as they must." There is no logical necessity. Both (2κ)^{min(1,2/s)} and R_up^P upper-bound R*_P, and neither need dominate the other. The observation is that a fixed 31-term basis already achieves at least the analytic bound. Rephrase.
- **m4.** Cite Dewasurendra's Proposition 2 (capped adaptive policies are no more informative than full records at the identification level) when introducing FS. It is the closest statement in the pass@k literature.
- **m5.** Theorem 7(a): "attained by a linear estimator" should read "approached arbitrarily closely by". The infimum over c₀ need not be attained.
- **m6.** The title subtitle nearly duplicates Dewasurendra (2026). Choose a distinct subtitle.
- **m7.** The design-effect table (§6.4) gives MAEs over 70 cells (7 models × 10 subsets) with no uncertainty. Report paired bootstrap intervals over problems for the FS − FULL MAE difference. The subsets share problems, so cells are not independent. For BoN the truth shares the first n attempts with the data, as the paper says; MATH is the clean test.
- **m8.** The text still carries revision history ("The r3 version claimed …", "the r3 reviewer showed …", "Revision note (r4)"). Move this to the response letter for a submission version.
- **m9.** The FULL R_up slope at s ≤ 1.5 falls to 0.478 at M = 10⁶–10⁸, apparently because of the Lipschitz-slack floor (NFINE = 2 × 10⁶) rather than the estimator. Say so, so that readers do not read it as rate degradation.
- **m10.** Define "first success" precisely for BoN. Hughes et al. stop at the first successful *batch* of 60. The record is therefore the full-record prefix plus a batch-level first-success index, which is a TS-like design rather than pure FS. The paper says "first-success design with a 60-attempt full-record prefix". Connect this explicitly to TS(a) with a = 60/10,020.

## 9. Questions for the authors

1. At equal *expected* cost per task, for which laws does FULL(n) beat FS(n′)? Is there a cost-normalised version of the reach theorem?
2. Can a χ²-modulus construction on the slit geometry give a matching FS lower bound, so that the exact FS exponent is known?
3. What is the exact reach of TS(a)? Is max(2a, 2 − a) tight, and what is the cost-optimal a?
4. How does the BoN batch-of-60 protocol map to TS(a), and what reach does it have?

## 10. Scores

| Criterion | Score |
|---|---|
| Novelty | 5 |
| Rigor | 7 |
| Correctness | 8 |
| Significance | 5 |
| Clarity | 6 |
| Reproducibility | 9 |
| **Overall** | **6** |

**Decision: major revision (borderline; above r4).**

What is good:
- The r4 overlap issues are now handled with unusual honesty.
- Theorem 7 closes the r3 conjecture with an explicit constant.
- Theorem 8 is a clean and genuinely useful new observation with a correct, short proof.
- Proposition 9's conformal-map computation is correct and elegant.
- Every number I checked reproduces exactly from the code.

Why not higher:
1. The practical message is framed at equal cap rather than equal cost (M1).
2. The rigorous separation at practical precisions is small, and the abstract emphasises the most favourable ratio (M2).
3. "Sharp" is not earned for the new FS result, and the paper's own computations hint that Proposition 9 may not be tight (M3).
4. All theorems are limit statements, and there is still no modern reasoning/code data (M4).

**Single most valuable change.** Put the design comparison on a cost axis, in theory and on data, and lead with the rigorous gap at practical (M, δ).

## 11. Reproduction status

All five new r4 scripts were rerun from a clean copy, and every output matches the stored file exactly. The scripts were `exp_design_reach.py` (D = 32, D = 64, and `tv`), `exp_design_data.py` and `fig_reach.py`. I checked the r3 outputs used in §6.4 (`elbow_data_summary.csv`) against the text but did not rerun them; the r4 reviewer reran them byte-identically.
