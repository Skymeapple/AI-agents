# Review (Round 2): "The Public Writes a Shortlist: Certification Limits and Authorship in Public-Input AI Constitutions"

Reviewer role: independent area-chair-level reviewer. Target venue: FAccT 2027. I did not write this paper. I read the round-1 review and the authors' response, but the judgement below is my own.

## 1. Summary

The revision reframes the paper around one question: which seats of a public-input constitution do the public's votes *statistically determine*? Each seat is treated as a top-k ranking claim.

**Methods.**
- Participant-bootstrap rank-confidence sets (Mogstad et al., 2024), in marginal and simultaneous versions, classify each statement as certified-in, certified-out or uncertified.
- A lenient companion measure, bootstrap stability, splits statements into stable-in, contested and stable-out.

**Theory.** Theorem 1 gives:
- a two-point Le Cam lower bound on the per-statement certification band, of width (1−α−β)·√(2q(1−q)/m);
- a Hoeffding/union-bound achievability result, of width 4√(log(2M/α)/(2m)).

From these it argues that certification depends on headcount n only through votes per statement m.

**Empirical claims.**
- *CCAI.* No seat of a 58-statement constitution is certified. 15 statements are stable-in, 111 are contested and 149 are stable-out. About 34 seats lie beyond any valid procedure at 80% power.
- *Exposure law.* Across 18 processes, contested statements per seat track m (t = −4.31), not n.
- *Designer channel.* 89% of designer disagreements fall on contested statements.
- *Planning and routing.* A planning simulation, and a routing simulation in which rank-aware routing roughly doubles certified seats while cutoff-proximity routing produces false certifications.
- *Carried over from round 1, now deterministic.* The exposure-capture finding and the opinion-group misalignment finding.

## 2. Verification performed

**Full rerun.** I copied `code/` to a scratch directory with an empty `results/`, set `OMP_NUM_THREADS=1`, and ran the pipeline in README order: `run_ccai.py` (B=40, BS=25, NSEED=50), `run_ccai_addendum.py`, `run_opendata.py` (B=20), `run_certify.py` (BB=1000), `certify_robust.py`, `run_exposure_rules.py` and `run_routing_sim.py`. I used scikit-learn 1.9.1 and numpy 2.5.3.

**What matched.**
- Byte-identical to the shipped outputs:
  - `ccai_results.json` (only `runtime_sec` differs);
  - `ccai_addendum.json`;
  - `ccai_realignment_by_seed.csv`;
  - both design-audit CSVs;
  - `certify_ccai_statements.csv`, `certify_opendata.csv`, `certify_planning.csv`, `certify_ccai_by_design.csv`;
  - `certify_robust.json`;
  - `exposure_rules.json`;
  - `routing_sim.csv`;
  - `opendata_decomposition.csv`.
- Array-identical: every `.npy` (bootstrap inclusion, realigned groups, multiverse Jaccard, all 17 openData inclusion arrays).
- `certify_ccai.json` matches in every field.
- `opendata_stats.py` and `opendata_ratio_exposure.py` read only these inputs, which I regenerated identically. I checked the shipped `opendata_stats.json`, `opendata_ratio_ci.csv` and `opendata_ratio_exposure.json` against the paper's text. The full `opendata_stats.py` sub-multiverse step was still running when this review was written. It is seeded and its inputs are identical.

**Paper numbers checked against outputs (all match).**
- Table 1, every cell.
- Mean viewers 174 vs 110 for stable-in vs contested.
- k-curve: 0/1/3 stable-in at k = 10/20/30; 38 and 85 at k = 100/150.
- Threshold mode: 181→39, 188→43, 210→110.
- Theorem 1 counts: 34 with empirical-Bayes rates, 30 with raw rates; q = 0.887.
- Beta-binomial fit: α̂ = 8.31, β̂ = 2.19.
- 89.4% / 4.0% / 6.6%, and 84.2% over all 79 designs.
- 136 / 103 / 10 / 7.
- Per-design stable seats: 11.0 (3–23), 16.7 (8–21), 36.3 (28–41).
- Table 2.
- OLS t = −4.31 / 1.13, R² = 0.58.
- Spearman −0.57 / −0.07; partial −0.60 / 0.23; ρ = 0.79 for certified share.
- M ∝ n^0.68 and m ∝ n^0.40.
- Robustness table: −3.32, −3.62, −2.20, −1.41.
- Ratio statistics: ρ = 0.89 and 0.59; t = 5.4 and 4.9; sample-swap ρ = −0.66 and −0.23; Wilcoxon p = 0.49 and 0.004; 8 above / 3 below; range 0.80–1.54; sub-multiverse range 0.79–1.87.
- Planning table, all six rows.
- Routing table, every cell.
- Exposure-capture medians 3.09 / 3.19 / 1.09 / 0.99 / 2.01, and p = 6×10⁻⁵.
- Integrity ranges: ARI 0.83–0.96 and −0.005 to −0.003; 175–182; 16–28; 0.86–0.92; 0.71–0.76.

**Round-1 fatal issues.**
- F1 (non-deterministic PCA): resolved.
- F2 (unreleased statistics script): resolved.

**Figures.** Figures 2 and 3 are consistent with the CSVs. One labelling issue in Figure 3 is noted in m3 below.

**Reproducibility is now exemplary.** I found no unbacked or mismatched number.

## 3. Additional analyses I ran

These change how some claims should be read.

**(a) The cutoff-proximity "false certifications" are a zero-variance bootstrap artefact, not "adaptive concentration."**
- I re-ran the cutoff-proximity arm and logged every certified-in statement.
- In all 12 runs (1×, 4× and 8× budgets), *every* certified-in statement, true or false, had exactly 30 votes, all of them "agree" (p̂ = 1.0). The true rates of the falsely certified ones were 0.78–0.88.
- The cause: the parametric bootstrap `Binomial(m, p̂)/m` has zero variance at p̂ = 1. The statement's pairwise SEs then come only from its comparators, and it is "significantly" above them.
- The cutoff arm starves far-from-cutoff statements at the 30-vote floor, so such statements survive. Rank-aware routing sends votes to them, so they do not.

So the paper's explanation (Sec. 6.5: "statements far from the cutoff keep wide intervals, and adaptive concentration makes the naive bootstrap overconfident") misdescribes the mechanism. The lesson that "stability alone is not a safe success metric" is not what this experiment shows.

**(b) The same degeneracy occurs in the real-data certification.** Rerunning the openData certification with diagnostics:
- in `scoop-hivemind.affordable-housing`, both certified-in statements have p̂ = 1.0 and bootstrap SD 0, and one of them has only **13 viewers**;
- in `scoop-hivemind.biodiversity`, the single certified-in statement also has p̂ = 1.0 and SD 0.

So 3 of the openData certifications are boundary artefacts. They feed into the "share certified-in, ρ = 0.79 with m" statistic and into "most conversations certify 0–2 seats." The CCAI headline (0 certified) is unaffected, because its top rate is 0.976.

**(c) The exposure law rests on its two extreme points.**

| Variant | t for log m | Spearman ρ(contested/seat, m) |
|---|---|---|
| Drop CCAI and `march-on` together | −1.42 | −0.39 (p = 0.13) |
| All 18, HC3 robust SEs | −3.04 | |

- The paper reports dropping each of these points separately (t = −3.62 and −2.20), but never both.
- With both dropped, the relationship is not significant.
- `march-on` has leverage 0.65 and Cook's D 0.71.
- CCAI is simultaneously the lowest-m point, the highest-agreement point (78.9%) and the highest contested-per-seat point (1.91).
- Figure 2's right panel shows this visually: apart from these two corners, the cloud is flat.

**(d) The "89% of designer disagreement is contested" figure has no baseline and is close to tautological.**
- Contested statements are by construction those near the av|seen cutoff. They occupy ranks 13–149, and 93% of statements ranked 20–120 are contested. Among ranks 30–100, 98.6% are.
- Any perturbation that reshuffles statements near the cutoff, including a different consensus score, will place nearly all of its disagreements in the contested band.
- The paper's comparison base, "the contested band holds 40% of the statements", is the wrong null.
- The shipped per-design version of the same statistic (`ccai_designer_disagreement_on_unstable_share`) is **1.00**, which illustrates the point.

## 4. Reference spot-check (web search)

| Reference | Result |
|---|---|
| Mogstad, Romano, Shaikh & Wilhelm (2024), *REStud* 91(1):476–518, doi 10.1093/restud/rdad006 (new) | Verified. Content as described: marginal and simultaneous rank confidence sets, applied to mobility and PISA. A minor nuance: the PISA rankings hold up fairly well, while several mobility claims do not. "Several widely reported rankings of US neighbourhoods are not statistically supported" is a fair summary. |
| Kalyanakrishnan, Tewari, Auer & Stone (2012), ICML, 655–662 (new) | Verified. LUCB, Explore-m, PAC subset selection. |
| Blair, de Raaij, Procaccia, Rubin-Toles, Shah, Si & Wang (2026), "The Structure of Bridging", EC '26 (new) | Verified. Author PDF at cs.toronto.edu; the paper is cited as EC '26 in arXiv:2608.16869. It argues that bridging metrics should account for a richer set of partitions than a fixed one, which is consistent with the paper's description. I could not confirm the "robust under sparse votes" detail from the snippets. |
| Revel, Milli, Lu, Watson-Daniels & Nickel (2025), ICML, PMLR 267:51583–51613 (new) | Verified. A JR constraint on comment ranking, tested on Remesh. |
| Gelauff (2026), arXiv:2608.28368 (new) | Verified. Arxiv listing, author's site and dblp all confirm it: 119 Polis conversations, with developer, convener and participant as shaping parties. One relevant detail the paper does not mention: Gelauff reports that *seeds* draw more disagreement (29.4% of votes) than participant statements (17.0%). This bears on the exposure-capture discussion. |
| Findeis et al. (2025), "Inverse Constitutional AI", ICLR 2025 | Verified. |
| Halpern, Kehne, Procaccia, Tucker-Foltz & Wüthrich (2023), AAAI | Verified. A journal version now exists (*Theory and Decision* 100(1), 2026). |

No fabricated or misdescribed references were found.

**Missing related work.**
- Halpern, Hossain & Tucker-Foltz, "Computing Voting Rules with Elicited Incomplete Votes" (EC 2024). It studies query complexity for determining voting-rule outcomes from incomplete votes, which is directly relevant to Theorem 1 and the routing section.
- De, Gelauff, Goel, Milli, Procaccia & Siu, "Question the Questions: Auditing Representation in Online Deliberative Processes" (WWW 2026). It audits representation in deliberative question selection.
- The fixed-confidence top-k / combinatorial pure-exploration lower-bound literature beyond LUCB, for example Chen et al., Kaufmann et al. These have Le Cam / KL-style lower bounds that subsume Theorem 1(i).

## 5. Novelty

- **Applying rank inference to a public-input AI constitution is new**, as far as I can find. I found no prior work bootstrapping or certifying Polis consensus statements. The framing "the public writes a shortlist" is crisp and useful for FAccT.
- **Theorem 1 is textbook.**
  - Part (i) is a standard two-point lower bound.
  - Part (ii) is a Hoeffding/union bound.
  - The "exposure, not headcount" conclusion is built into a model in which n does not appear.

  The authors say this candidly (Remark 1), which I appreciate. But the paper still headlines it as "an exposure law" (Contribution 2, the abstract and the conclusion's "proved").
- **The empirical test of the law is the genuinely new part, and it is fragile** (Section 3c).
- **The integrity and exposure-capture findings** carry over from round 1. They are now more carefully done.

## 6. Proof check

**Theorem 1(i).** Correct.
- p′ differs from p only at s, with p′_s = q_s − ε, so at least k statements lie strictly above s and s ∉ T_k(p′).
- TV between m_s-fold Bernoulli products ≤ √(m_s·KL/2) by Pinsker.
- KL ≤ χ² = (p−p′)²/(p′(1−p′)).
- Letting ε → 0 gives the bound.
- The inversion to (1−α−β)·√(2q(1−q)/m) is correct.
- Remark 2 could note that the bound also holds under cross-statement dependence: choose an alternative that changes only s's marginal and keeps the conditional law of the other votes, and the joint TV equals the marginal TV.

**Theorem 1(ii).** Correct.
- Two-sided Hoeffding with ε_j gives a per-statement failure probability of α/M, and the union bound gives α.
- Exceeding M−k others strictly places s in T_k under any tie-breaking.
- The converse uses the M−k statements at or below p_(k+1), all distinct from s. This is correct.

**Corollary 1.** It is heuristic as stated.
- "(1+o(1))" has no stated asymptotic regime. It needs the band to shrink, δ → 0, while Mδ → ∞, and q_s → q uniformly.
- The claim that the upper and lower bounds have "matching order" is true in m only.
- At CCAI's values the two are far apart. The lower-bound band is about 0.037. The Hoeffding band is 4ε, with ε = √(log(11000)/162) ≈ 0.24, so about 0.96, which is vacuous.
- So "matching" says nothing about what is achievable at realistic scales. The paper should say this.

**Arithmetic.**
- 10^(−0.16) = 0.69, so "about 31%" is correct.
- But the cross-process fit gives m ∝ n^0.40, not n^0.32 = n^(1−γ). The budget model of Corollary 1 does not fit the paper's own data well, presumably because votes per participant also vary. Say so.

**Application to CCAI (Sec. 6.2).**
- "The bound allows at most about 24" is a misreading. Theorem 1 says the other 34 seats have power below 80%. It does not say that at most 24 can be certified: low-power seats are still certified with some probability.
- The 34 is a plug-in estimate that depends on the empirical-Bayes truth, and it is reported without uncertainty. A bootstrap or posterior interval over the truth is easy to add.

**Propositions 2, A1 and A2.** Unchanged from round 1, and correct with the caveats already noted. The caveats are now stated.

## 7. Statistics: uncertainty, baselines, ablations

**Strengths.**
- B = 1,000 participant bootstraps.
- Monte-Carlo CIs on ratios.
- A composition sensitivity analysis for the multiverse.
- 50-seed integrity ranges.
- Null tests reported alongside significant ones, for example the consensus-family Wilcoxon p = 0.49.

This responds well to round 1.

**Weaknesses.**
1. **The "0 certified" headline reflects the procedure as much as the votes.** Mogstad marginal intervals require s to be significantly above all M−k = 217 lower statements, using a two-sided max-|t| critical value (about 3.6). Theorem 1 shows a large gap between this and what could be possible.
   - A more powerful but still valid test of the specific claim "s ∈ top-k" should be reported. Examples: a step-down (Romano–Wolf) version, Mogstad et al.'s τ-best / top-k sets, or testing s only against the (k+1)-th-ranked candidates with a multiplicity correction.
   - Without that, readers cannot separate "votes do not determine" from "this procedure cannot see it." Stable-in (15) brackets the answer from the lenient side, but there is a wide no-man's-land in between.
2. **Inferential target.** Participant resampling targets a superpopulation: "would a new sample of U.S. adults pick this?" A legitimacy claim of the form "these participants chose this" is about the realized electorate. For that target, the relevant uncertainty is the *missing-vote* design: each participant saw about 35 of 275 statements. These are different estimands with different normative force. The limitations paragraph touches on this, but the abstract and Section 7.1 treat sampling non-determination as non-authorship by the public. At minimum, add a conditional-on-participants analysis, for example resampling or imputing the unseen votes, and discuss which target supports which legitimacy claim.
3. **Boundary degeneracy** (Section 3a–b). The bootstrap must be regularized at p̂ ∈ {0, 1}: use Wilson or Agresti–Coull SEs, a pseudocount, or a minimum-variance floor. Then rerun the openData certification and the routing study.
4. **Exposure law** (Section 3c). Report the drop-both result, HC3 or leave-one-out inference, and a model that includes agreement share and k/M. Downgrade "confirmed" to "consistent with, driven by two extreme processes." Including k/M leaves t ≈ −3.7, so that particular confound is fine.
5. **No baseline for the 89% claim** (Section 3d). Compare with the contested share of statements in the same rank window, or of sample-swap disagreements, or of disagreements from random score perturbations of matched magnitude. Without that, "the designer acts in the contested band" restates what "contested" means.
6. **Small simulations without intervals.**
   - The planning simulation has 3 replicates and the routing simulation 4, and neither reports intervals. My computed SDs (7.5 ± 1.7 vs 3.25 ± 0.5 at 4×; 19.5 ± 3.0 vs 10.5 ± 0.6 at 8×) support "roughly doubles."
   - But "no false certifications" over 4 runs is weak evidence of validity under adaptivity, as the paper partly acknowledges.

## 8. Strengths

1. A sharp, well-motivated reframing. Certification is the right question to ask about a legitimacy claim, and the shortlist metaphor is apt.
2. Complete, deterministic reproducibility, which is rare. Every number I checked regenerated exactly from public data.
3. Honest reporting of null and fragile results: the consensus Wilcoxon, the drop-`march-on`-plus-disagreement null, the composition sensitivity, and the limitations.
4. A thorough response to round 1. Every fatal and major item was addressed, including the M5 exposure-normalization test, which is a useful result in its own right: normalization cannot deliver exposure-neutrality and JR together.
5. Practical, actionable recommendations: the certification statement and the planning table.

## 9. Weaknesses

### Major

- **M1. Routing mechanism misdescribed; boundary artefact in the certification procedure** (Section 3a–b).
  - All cutoff-arm certifications, true and false, are 30/30-agree statements with zero bootstrap variance.
  - The same artefact certifies 3 openData statements, one seen by 13 people.
  - The "methodological lesson" in Section 6.5 and the abstract's contrast between the two routing rules have to be rewritten after fixing the variance floor.
- **M2. The exposure law is fragile, but it is presented as "confirmed"** (conclusion, abstract, Contribution 4).
  - Dropping CCAI and `march-on` together gives t = −1.42 and ρ = −0.39 (p = 0.13).
  - CCAI confounds low exposure with very high agreement.
  - Proposition P1 in Section 7.3 is a good, honest move. The present data are consistent with it but do not establish it.
- **M3. The "89% of designer disagreement is contested" figure lacks a null** and is largely implied by the definition of the contested band (Section 3d). The abstract headline built on it needs a baseline or should be removed.
- **M4. The certification procedure is conservative, and no more powerful valid alternative is tried.** "Votes certify none of the 58 seats" is procedure-relative. Theorem 1's 34 shows that the gap is large but does not close it. Add at least one more powerful valid top-k test.
- **M5. Estimand.** Superpopulation non-determination is equated with non-authorship. Add a conditional-on-participants (missing-vote) analysis or substantially qualify Section 7.1. This is the paper's central normative bridge, so it matters for a FAccT audience.

### Minor

- m1. "The bound allows at most about 24" misreads Theorem 1(i). Also give an interval for the plug-in 34.
- m2. Corollary 1 has no asymptotic regime. Note that the upper and lower bounds differ by a factor of about 25 at CCAI scale, so "matching" is asymptotic only.
- m3. Figure 3's left legend reads "Thm 1 upper bound on certifiable". It is 58 minus the number of low-power seats, which is not an upper bound.
- m4. The fitted m ∝ n^0.40 is inconsistent with the 1−γ = 0.32 implied by the budget model. Comment on this.
- m5. "Some designs override the votes" (Sec. 6.3) is loaded language. Consensus designs use the votes differently, through a different score, rather than overriding them. Stable-in is defined under av|seen.
- m6. Cite Halpern, Hossain & Tucker-Foltz (EC 2024), De et al. (WWW 2026) and the fixed-confidence top-k lower-bound literature. Mention Gelauff's finding that seeds draw more disagreement, in Section 6.6.
- m7. The k = clip(0.2M, 10, 58) rule makes k/M range from 0.06 to 0.23 across processes. State this, and report the k/M-controlled fit (t ≈ −3.7 by my computation).
- m8. The README says `opendata_stats.py` dominates runtime. It took more than 20 minutes single-threaded on my machine. Give per-script timings.

## 10. Does the conclusion follow?

**Follows:**
- On CCAI, the votes do not determine most seats under participant resampling, even by lenient stability (15 of 58).
- Exclusion is much easier than selection.
- Exposure is a key lever.
- The released group labels look misaligned.
- Count-based proportional rules convert exposure into seed share.

**Over-reaches:**
- "proved that the answer is governed by per-statement exposure rather than headcount", which is a model assumption;
- "confirmed that prediction across 18 public deliberations", which depends on two points;
- "the designer's discretion operates almost entirely within the contested band", which has no baseline;
- the routing lesson, which rests on a misattributed mechanism.

## 11. Scores

| Criterion | Score (1–10) |
|---|---|
| Novelty | 6 |
| Rigor | 5 |
| Correctness | 6 |
| Significance | 6 |
| Clarity | 8 |
| Reproducibility | 9 |
| **Overall** | **6** |

## 12. Decision

**Major revision**, borderline. The paper has improved a great deal. It is fully reproducible, and the certification framing is a real and useful contribution for FAccT. But three headline claims need fixing or toning down:
- the exposure law: report the drop-both result and soften the language;
- the "89%" figure: add a baseline;
- the routing lesson: fix the zero-variance artefact and rerun.

The certification analysis also needs a more powerful valid procedure and an explicit discussion of the estimand.

None of this requires new data. If these points are addressed, and the claims stay as strong as the corrected evidence supports, I would expect to support acceptance (7).
