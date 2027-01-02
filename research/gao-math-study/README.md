# AI-produced mathematics from Google DeepMind, Anthropic and OpenAI: a cross-lab audit

Snapshot: 2026-12-28. Scope: every mathematics release the three labs publish on GitHub
(list below). Questions asked of each claimed result:

1. Is it **redundant**: already in the literature, superseded, or duplicated by another lab
   or inside the same collection?
2. Is it **original**: a new result, and is the *method* new?
3. Is it a **gap**: claimed but not established, because it lacks a formal proof, was
   withdrawn or repaired, is only partly formalised, or has a Lean statement weaker than or
   different from the headline?

The study also analyses the methods that look like real advances, adds new Lean-verified
results built on them, and records what we rebuilt ourselves. [SYSTEM.md](SYSTEM.md) compares
how the three labs produce and check mathematics and proposes one integrated system: a
verification ledger with acceptance tests, a pipeline and a research loop, with a runnable
reference implementation in this folder.

Everything here is an audit of public artefacts. Nothing in this directory certifies that any
of the lab results is correct; where we say "verified" we name exactly what was checked.

## Sources audited

| Lab | Repository | Commit | Contents |
|---|---|---|---|
| OpenAI | [openai/math](https://github.com/openai/math) | `0364b3e06d1c` (2026-12-26) | 764 manuscripts in 382 result families; Lean library (`lean/OAI`, 310 Comparator main results) |
| OpenAI | [openai/ten-proofs](https://github.com/openai/ten-proofs) | `94bc0feb6a9f` (2026-08-01) | 10 results, all formalised |
| Anthropic | [anthropics/formal-math](https://github.com/anthropics/formal-math) | `6bb031d7ecd6` (2026-12-02) | 6 Lean projects (zeta23, 3sum-apsp, eth, vp-vnp, lattices, isp-hilbert-spaces) |
| Anthropic | [anthropics/fermats-last-theorem](https://github.com/anthropics/fermats-last-theorem) | `6e837e753555` (2026-09-24) | Lean proof of FLT |
| DeepMind | [google-deepmind/alphaproof-nexus-results](https://github.com/google-deepmind/alphaproof-nexus-results) | `0647711a7118` (2026-06-05) | 71 Lean files: 9 Erdős, 38 OEIS, 13 AI-collaborator, 11 Stacks Project |
| DeepMind | [google-deepmind/superhuman](https://github.com/google-deepmind/superhuman) | `40c1a885f5c9` (2026-12-12) | Aletheia outputs, FutureMath, Cohen–Lenstra |
| DeepMind | [alphaevolve_results](https://github.com/google-deepmind/alphaevolve_results), [alphaevolve_repository_of_problems](https://github.com/google-deepmind/alphaevolve_repository_of_problems), [alphaevolve](https://github.com/google-deepmind/alphaevolve) | `4226acbf237f`, `8f447457957d`, `c42694909d50` | numeric constructions and bounds |
| Reference | [google-deepmind/formal-conjectures](https://github.com/google-deepmind/formal-conjectures) | `017f9f77ee75` | Lean statements of open problems (status and `formal_proof` links) |
| Reference | [teorth/erdosproblems](https://github.com/teorth/erdosproblems) | `9c0906409649` | status of all 1221 Erdős problems |

Method: each repository was cloned and read file by file. Four reading passes ran in
parallel (OpenAI corpus, DeepMind, Anthropic, external reception). Their full reports, with
file:line citations, are in [`audits/`](audits/); the row-level classifications are in
[`catalog/`](catalog/). In those reports `<clone>/` stands for a local clone of the named
repository. We spot-checked the strongest claims in them against the source (noted below
where it matters).

## 1. Classification

### Summary

| Lab | Items | ORIGINAL | REDUNDANT | GAP |
|---|---|---|---|---|
| OpenAI `math` | 382 families | 175 | 7 | 200 |
| OpenAI `ten-proofs` | 10 | 10 (3 overlap with `math` families) | — | — |
| Anthropic | 7 projects | 4 with an original element | 4 with a redundant element | 4 with a gap |
| DeepMind | 58 items | 33 | 21 | 4 |

The Anthropic row overlaps because projects carry several labels; see the table below. For
OpenAI, ORIGINAL means fully Lean-covered with no duplicate or repair found. **Novelty against the
literature was spot-checked, not established**, for all 175. The OpenAI GAPs split as: 120 with no
Lean at all, 69 where Lean covers only part of the family or only a supporting lemma, 9 with proof
repairs or narrowed statements, and 2 where the Lean statement is weaker than the headline.

### Redundant

*Already known (rediscoveries).*
- DeepMind's Aletheia Erdős study ([arXiv:2601.22401](https://arxiv.org/abs/2601.22401)) is the
  clearest evidence. Of 13 problems with meaningful output, 9 were already in the literature:
  - rediscovered independently: #397, #659, #935, #1089;
  - already solved in print: #333, #591, #705, #992, #1105.
  - The authors say the problems were open through "obscurity rather than difficulty".
- Erdős #333 and #397 were also produced by an OpenAI model, so the same known results were
  duplicated by both labs.
- AlphaProof Nexus's 11 Stacks Project files are textbook results: redundant as mathematics,
  useful as formalisation.
- Anthropic's FLT, `zeta23` (Alpöge–Furman) and `3sum-apsp` (Alman–Vassilevska Williams)
  formalise human mathematics. They are original as artefacts, not as mathematics.
- 6 of AlphaEvolve's numeric records are superseded in the problems repository itself (B.1, B.2,
  B.4, B.5, B.6, B.12). A community issue claims 14 of 35, but we could not read it (GitHub API
  403).

*Duplicated across labs.*

| Topic | OpenAI | Anthropic | DeepMind | Relation |
|---|---|---|---|---|
| ETH is false | family 378 (public 2026-10-26) | `eth/` (public hours later; both report discovery around 2026-10-16) | — | Concurrent, independent methods: OpenAI uses interpolation, Anthropic contracts tensor networks. Anthropic's Lean statement is the more faithful one: one machine for all k, and it states "ETH is false" itself. |
| VP ≠ VNP | family 379 (internal 2026-11-06, public 2026-11-23) | `vp-vnp/` (public first, 2026-11-23) | — | Near-duplicate, including the idea of tensor "prices" on Strassen's asymptotic spectrum. OpenAI also formalises VF ⊊ VBP ⊊ VP. Anthropic holds the strongest *machine-checked* explicit bound, m^{c(log m)^{1/3}}, because OpenAI's stronger bound is unformalised. |
| Invariant subspaces | family 293 (hyperinvariant subspaces: commutant transitive) | `isp-hilbert-spaces/` (operator on ℓ² with no nontrivial closed invariant subspace) | — | Not comparable as stated (proved in §3.4). Anthropic's is stronger on the subspace question; OpenAI's also requires quasinilpotence, which Anthropic's statement does not assert. The first pass of this audit said "strictly implies"; that was wrong. |
| Riemann zeta | 003 (quasi-RH), 384 (ERH) | `zeta23/` (≥ 2/3 of zeros simple and on the line); Alpöge with Claude on 383/384 | — | OpenAI's own `history.md` credits Alpöge's 2026-12-07 announcement as earlier. |
| Erdős #138 | family 160, main question, Lean-linked | — | APN: difference variant only | Same problem: OpenAI settled the main question, APN a short variant. |

*Superseded inside one collection.* OpenAI families 003 → 384, 002 → 387, and 107, 109, 130 → 379.

### Original (results whose method is new)

These are the claims whose method we judge new after reading the proofs or papers. Being
original does not make them correct: most have not been refereed.

| Result | Lab | Lean | Why the method is new |
|---|---|---|---|
| R(3;k) superexponential, Erdős #183 | OpenAI ten-proofs | yes, 0 sorry, rebuilt by us | Recursive *palette* colourings. Vertex blocks carry t-subsets of a colour palette; a cross edge gets a colour in the symmetric difference of the two palettes; a probabilistically "saturated" matrix guarantees coordinate coverings. It is not a Cayley/Schur-type colouring, which is why it escapes the classical c^k barrier. |
| Erdős #146, #180 (compactness and degeneracy conjectures false) | OpenAI ten-proofs | yes, rebuilt by us | explicit counterexample families |
| Erdős #152 | DeepMind APN | yes, 0 sorry | Local counting identities plus a Sidon comparison between A−A and A+A, giving f(n) ≥ (n² − 100n − 16)/16. The DeepMind pass rated this the one genuinely new APN method. |
| Erdős #125, lower density | DeepMind APN | yes, rebuilt by us | Multiscale self-similarity. Choose k, m with 4^m ≈ 3^k by Diophantine approximation; high parts of a + b form an element of A + B again; low parts fill ≤ 5/6 of each block. **We generalise this below (§3).** |
| Invariant subspace problem, negative | Anthropic | yes; rebuilt by us, 38-line trusted statement read in full | an operator construction on ℓ² (paper in repo; not yet refereed) |
| ETH refuted | Anthropic and OpenAI | yes | Subexponential #k-SAT by tensor-network contraction (Anthropic) or interpolation (OpenAI). The constants are astronomically large ([arXiv:2611.00517](https://arxiv.org/abs/2611.00517)). |
| VP ≠ VNP | Anthropic and OpenAI | yes | tensor "prices" on the asymptotic spectrum |
| ω ≤ 9/4 | OpenAI 107/379 | yes | independently re-derived over every field ([arXiv:2611.09716](https://arxiv.org/abs/2611.09716), [arXiv:2610.18914](https://arxiv.org/abs/2610.18914)); the matching lower bound ω ≥ 9/4 is not independently checked |

### Gaps

*Withdrawn or repaired.*
- OpenAI withdrew three Hodge/K3 papers on 2026-10-06/07. A sign error in "Algebraicity of Weil
  classes on split abelian eightfolds" invalidated it and two papers that depended on it.
- 14 manuscripts were repaired on 2026-10-07, in Kähler MMP and abundance, Lipschitz heights,
  Ashkin–Teller, taming and Navier–Stokes. None of the repaired proofs has Lean.

*Lean statement weaker than the headline.* We read each of these challenge files ourselves.
- **266**: the headline claims exactly 3 mutually unbiased bases in dimension 6; the Lean challenge
  `MUBSix.lean:56-59` proves only `Attainable n → n ≤ 5`.
- **197**: the headline is a *torsion-free* group algebra that is not directly finite. Both Lean
  challenges allow torsion; `KaplanskyFinitelyPresented.lean` even requires odd-prime torsion.
  This still refutes Kaplansky's direct-finiteness conjecture (stated for all groups) in
  characteristic 2, but the torsion-free strengthening is not machine-checked.
- **380**: strongly polynomial LP for real coefficients (Smale's 9th problem); Lean covers
  rational inputs only.
- **387**: BSD for abelian varieties rests on about 95 home-made definitions.
- **032**: Hodge for CM abelian varieties uses a vendored statement library of about 52k lines.

*Unformalised headlines.* 120 OpenAI families have no Lean at all. Coverage is lowest in
algebraic geometry (25%) and topology (21%).

*Not yet read by humans.* Erdős #3, #138, #184, #371, #431, #952, #968, #970 and #1150 carry
openai/math Lean proofs, but the Erdős database still lists them "open (Lean): not yet digested by
a human reader".

*Mismatches between Lean files and papers.*
- APN `erdos_741.parts.i.lean` proves formal-conjectures' *exact-density* variant (answer: no),
  while `erdos741i.pdf` proves the upper-density `parts.i` (answer: yes). The upper-density Lean
  proof is not in the repository.
- 5 of the 9 solved APN targets are missing from `erdos_problems_attempted.txt`.

*Model-of-computation trust.* ETH, 3SUM/APSP, VP ≠ VNP, L = RL, UGC and the lattice results are
stated over machine or circuit models that each repository defines itself. Comparator checks that
the proof matches the statement, but no tool checks that the statement matches the textbook model.
Anthropic's READMEs say this explicitly.

*Asymptotic-only results.* ETH beats brute force only once log₂(n + m) > 10⁹
([arXiv:2611.00517](https://arxiv.org/abs/2611.00517)). We prove in Lean that OpenAI's explicit
Erdős #183 bound is below 1 for every k ≤ 10⁵¹ (§3.2).

*Open problems adjacent to the original methods* (well-posed, Lean statements exist in
formal-conjectures):
- **Erdős #125, upper density** (`125.lean:90-108`). Upper density of A + B is still open. It is
  essentially whether the Cantor-set sum K₃ + λK₄ has positive Lebesgue measure for the λ the scales
  realise. Marstrand gives positive measure for almost every λ, because the dimensions sum to
  1.13 > 1, but not for the specific λ needed. A preprint (Zenodo 24704535) gives
  #((A+B) ∩ [0,N)) ≥ N·exp(−C log N / log log N), which is still short of positive upper density.
- **Erdős #483 (Schur numbers)**: is S(k) < c^k? It is not touched by the #183 result, because
  palette colourings are not sum-free partitions. Whether palette colourings can be made
  translation-invariant is the natural next question.
- **Erdős #12(iii), #138 quotient, #741 lower density**: open after the APN partial results.
- **Erdős #125 for three or more summand sets**: settled for lower density in §3.3 (any finite
  number of summands, Σ dᵢ/(pᵢ − 1) < 1).

## 2. Analysis of the original methods

**Palette recursion (OpenAI, Erdős #183).**
- Classical lower bounds for R(3;k) multiply sum-free colourings (Schur, Abbott–Hanson, Exoo,
  Fredricksen–Sweet) and so stay exponential.
- The ten-proofs construction (`MulticolorTriangleRamsey.lean`, 3053 lines) instead:
  - builds a recursive family of colourings whose vertex blocks are labelled by palettes
    (t-subsets of [N]);
  - colours cross edges by a colour in the symmetric difference of the two palettes, so a
    monochromatic triangle across blocks would need three pairwise palette disagreements, which
    `no_three_pairwise_palette_disagreements` rules out;
  - uses a counting argument (`exists_saturated_matrix`) for the coordinate coverings the recursion
    needs.
- Each stage multiplies the vertex count by more than it multiplies the colour count. That gives
  log R(3;k) ≥ (1/3 − ε) k log k, against the trivial upper bound (1 + ε) k log k.
- The innovation is to give up arithmetic (Cayley) structure; that is also why it says nothing
  about Schur numbers (#483).

**Multiscale alignment (DeepMind, Erdős #125).**
- The point is that a non-self-similar sum A + B *becomes* self-similar at scales where two
  unrelated radices nearly coincide. The proof needs only:
  - a bound on the low part at each scale;
  - closure of the digit sets under removing low digits;
  - p^k ≈ q^m.
- It never uses irrationality of log 4 / log 3. §3.1 makes this precise and proves the general
  version.

**Spectral tensor "prices" (Anthropic and OpenAI, VP ≠ VNP)** and **tensor-network contraction
for #SAT (Anthropic, ETH)** were found independently by both labs within weeks. That is the
strongest evidence in the corpus that these methods are natural next steps rather than artefacts
of one system. See [`audits/anthropic.md`](audits/anthropic.md) and
[`audits/openai.md`](audits/openai.md).

## 3. New results (Lean 4, machine-checked here)

Lean project: [`lean/`](lean/) (Lean 4.32.0, Mathlib v4.32.0). `lake build` succeeds.
[`GAOStudy/AxiomCheck.lean`](lean/GAOStudy/AxiomCheck.lean) makes the build fail unless every main
theorem depends on exactly `[propext, Classical.choice, Quot.sound]`. There is no `sorry`, `axiom`
or `native_decide` in the project.

### 3.1 Generalised Erdős #125: lower density of digit-restricted sums

[`DigitSumDensity.lean`](lean/GAOStudy/DigitSumDensity.lean), theorem
`lowerDensity_digitSet_add_eq_zero`:

> Let p, q ≥ 2 be any bases and D, E any digit sets whose digits are at most d and e. If
> d/(p−1) + e/(q−1) < 1, then {a + b : all base-p digits of a are in D, all base-q digits of b are
> in E} has lower density 0.

- The density notions copy `Set.partialDensity` and `Set.lowerDensity` from formal-conjectures,
  specialised to ℕ.
- Erdős #125 (APN's result) is the instance `erdos_125_lowerDensity` (p = 3, q = 4,
  D = E = {0,1}, θ = 5/6).
- New instances in which the dimension count gives nothing:
  - `base3_base7_lowerDensity`: {0,1} in base 3 plus {0,1,2} in base 7; dimensions
    0.631 + 0.565 ≈ 1.20 > 1, θ = 5/6.
  - `base3_base5_lowerDensity`: dimensions 0.631 + 0.431 > 1, θ = 3/4.

What is new compared with APN:
- no multiplicative-independence hypothesis, because the alignment lemma
  `exists_aligned_powers` is Dirichlet's theorem and works for every real log q / log p;
- arbitrary bases and digit sets, with the sharp structural parameter θ = Σ dᵢ/(pᵢ − 1);
- the explicit rate: at scales N ≥ 2ⁿ the density can be pushed to ((1 + θ)/2)ⁿ
  (`density_iter`).

The proof is about 450 lines and written independently of APN's golfed proof. We searched for prior
statements of this generalisation and found none (the closest is the Zenodo preprint above, which
treats lower bounds). We claim it is new only in that sense, and it is a modest generalisation of an
existing method.

### 3.2 How far the explicit Erdős #183 bound is from being informative

[`Ramsey183Explicit.lean`](lean/GAOStudy/Ramsey183Explicit.lean), `explicitBound_lt_one`: for every
2 ≤ k ≤ 10⁵¹, ((1/(6e³⁸))·k^{1/3}/log k)^k < 1. So OpenAI's explicit inequality
`erdos_problem_183_explicit` is weaker than the trivial R(3;k) ≥ 1 throughout that range. It is a
purely asymptotic theorem, and improving its constant is an open, well-posed follow-up.

### 3.3 Any finite number of summands

[`DigitSumDensityMulti.lean`](lean/GAOStudy/DigitSumDensityMulti.lean), theorem
`lowerDensity_sum_digitSet_eq_zero`:

> Let p₀, …, pₙ₋₁ ≥ 2 be any bases and Dᵢ digit sets with largest digit at most dᵢ. If
> Σ dᵢ/(pᵢ − 1) < 1, the set of all sums a₀ + ⋯ + aₙ₋₁, where aᵢ has all base-pᵢ digits in Dᵢ,
> has lower density 0.

How the two-set proof was generalised:
- **`Covers S P c s`** abstracts the one property the argument uses: every x ∈ S is y·P + r with
  y ∈ S and 0 ≤ r ≤ c + s·y. Digit sets have it at every scale P ≤ pᵏ (`covers_digitSet`), it
  is closed under + (`Covers.add`), so it passes to finite sums (`covers_sum`). The counting step
  `cnt_le_of_covers` works for any covered set.
- **Simultaneous alignment.** `exists_simultaneous_aligned` gives arbitrarily large P with
  P ≤ pᵢ^{kᵢ} ≤ (1 + η)P for all i at once. It is proved from a simultaneous Dirichlet theorem
  (`exists_common_near_multiple`), shown here by pigeonhole on boxes in [0,1)ⁿ. Mathlib has only
  the one-number version, which is what limited §3.1 to two bases.
- **Instances**: `base456_lowerDensity` (digits {0,1} in bases 4, 5, 6; θ = 47/60) and
  `base4567_lowerDensity` (bases 4, 5, 6, 7; θ = 19/20). In the second, the Hausdorff dimensions
  log 2/log p sum to about 1.67, far above 1, yet the four-fold sum set has lower density 0.

### 3.4 Anthropic's ISP and OpenAI family 293: a formal comparison

[`ISPBridge.lean`](lean/GAOStudy/ISPBridge.lean) copies both labs' statements word for word:
Anthropic's `OnL2` (`isp-hilbert-spaces/Statement.lean`) and OpenAI's `FullClaim`
(`ComparatorChallenges/HyperinvariantSubspaces.lean`). It then proves:
- `commutant_isClosed_sot`: the commutant of *every* operator is closed in the strong operator
  topology, so that conjunct of `FullClaim` carries no information;
- `onL2_bridge`: `OnL2` gives an operator on ℓ² meeting every other conjunct of `FullClaim`
  except quasinilpotence (T ≠ 0, transitive commutant, commutant ≠ everything);
- `fullClaim_of_quasinilpotent`: a quasinilpotent operator with no nontrivial closed invariant
  subspace gives `FullClaim` on ℓ².

So neither published statement implies the other, and the single missing piece is
quasinilpotence of Anthropic's operator.

### 3.5 Is Anthropic's operator quasinilpotent? A route to OpenAI 293

[`QuasinilpotentLimit.lean`](lean/GAOStudy/QuasinilpotentLimit.lean) proves, in any normed ring
with ‖1‖ = 1:
- `norm_add_pow_sub_pow_le`: ‖(a + b)^d − a^d‖ ≤ (‖a‖ + ‖b‖)^d − ‖a‖^d;
- `tendsto_norm_pow_root_zero_of_nilpotent_approx`: if for every η > 0 some N with N^d = 0 and
  ‖N‖ ≤ 1 has ‖T − N‖ ≤ 1 and 2^d‖T − N‖ ≤ η^d, then ‖Tⁿ‖^{1/n} → 0;
- `fullClaim_of_noInvariant_of_nilpotent_approx`: combined with §3.4, such a T on ℓ² with no
  nontrivial closed invariant subspace satisfies OpenAI's `FullClaim`.

How this applies to Anthropic's paper (§3 of `paper.tex`):
- T is the norm limit of T̂ₙ, with T̂ₙ^{dim Kₙ} = 0 (each Tₙ is a block and A ↦ Â is a unital
  homomorphism), ‖T̂ₙ‖ ≤ 1 and ‖T − T̂ₙ‖ ≤ 2τₙ₊₁.
- The construction bounds τₙ₊₁ only from above (τₙ₊₁ ≤ τₙ/2 and 24Lₙτₙ₊₁ ≤ 2^{−n−3}·min μᵢ), and
  its Lemma 2 holds for every τ > 0 with ‖t‖ + τ ≤ 1.
- So the extra choice τₙ₊₁ ≤ 2^{−(n+1)·dim Kₙ − 1} is admissible. It gives 2^d·‖T − T̂ₙ‖ ≤ (2^{−n})^d
  with d = dim Kₙ, so T is quasinilpotent.

If Anthropic's result is right, the modified operator would therefore:
- prove OpenAI family 293's `FullClaim` on ℓ²;
- answer the invariant subspace problem for *quasinilpotent* operators on Hilbert space, a
  well-known special case. Read's quasinilpotent counterexample (J. London Math. Soc., 1997) lives
  on ℓ¹.

**This is not new.** Mathur and Gupta,
[arXiv:2612.12033](https://arxiv.org/abs/2612.12033) (December 2026), already claim a quasinilpotent
operator with no nontrivial closed invariant subspace on Lᵖ for every 1 < p < ∞, ℓ² included. They
adapt Anthropic's step lemma and say the main theorem is Lean-verified. We have read only the
abstract. What this section adds is:
- a much shorter route on ℓ² (one extra parameter choice plus an elementary spectral-radius
  lemma);
- the formal link, now proved: [`ISPLpBridge.lean`](lean/GAOStudy/ISPLpBridge.lean) copies their
  `Statement.OnL2` word for word and proves `openai293_of_ispLp : OnL2 → FullClaim` on ℓ².
  Comparator accepts it under both kernels (`lean/comparator-isplp.json`).

  So OpenAI family 293 now follows from a published Lean statement, Mathur–Gupta's, rather than
  from a paper argument.
- their proof, rebuilt and checked here. `DaidipyaMathur/ISP-LP` at commit `ac770d0` builds from
  a clean checkout at Lean 4.35.0 with Mathlib v4.35.0 (9065 jobs). Their `comparator.json` was
  run with Comparator v4.35.0, first as published (Lean kernel) and then with `enable_nanoda`
  (nanoda + Lean). Both runs accept all 8 theorems, `Solution.onL2` among them
  (`verification/comparator_runs.csv`, items `external:isp-lp`).

  Their challenge's `L2`, `IsQuasinilpotent` and `OnL2` match the copies in `ISPLpBridge.lean`
  character for character. So **OpenAI 293 is closed end to end**, with one seam: their proof was
  checked against Mathlib v4.35.0 and the bridge against v4.32.0. The definitions involved (`lp`,
  continuous linear maps, `Submodule`) are the same text in both; no single check spans both
  versions.

**What is machine-checked:** the three Lean theorems above. **What is not:** that the modified
construction still goes through. That is our reading of the paper. Anthropic's Lean development
builds T differently, as a strong limit of TₙPₙ (its `DEVIATIONS.md`), so it has not been checked
against that code. This is the top item of the research queue in SYSTEM.md §7.

### 3.6 Erdős #183: OpenAI's statement equals the formal-conjectures statement

formal-conjectures (`ErdosProblems/183.lean`) marks #183 solved, citing ten-proofs, but the two
repositories define R(3;k) separately. [`Erdos183Bridge.lean`](lean/GAOStudy/Erdos183Bridge.lean)
copies both definitions and proves:
- they are the same function (`multicolourTriangleRamsey_eq`, by `rfl`);
- so the registry's `erdos_183` is OpenAI's (`erdos_183_iff`);
- and OpenAI's explicit theorem gives the registry's `explicit_lower_bound` (`fc_of_oai_explicit`).

It is a small example of the cross-repository bridges SYSTEM.md asks for.

### 3.7 Registry bridges: OpenAI's statements imply formal-conjectures'

formal-conjectures (commit `017f9f7`, 2026-12-28) cites `openai/math` in 56 files. 27 of them
link a Lean proof module, covering 36 statements, and `verification/registry_worklist.csv` lists
every one with its status: 29 bridged, the rest below. The other 29 files cite only a preprint,
a documentation page or, for KLS, OpenAI's model-definitions file (`OAI/Analysis/KLS/Model.lean`). For each entry
bridged here:
- both sides' definitions are copied word for word;
- a Lean proof shows that OpenAI's challenge statement implies the registry's statement;
- Comparator accepts that proof under both the nanoda and the Lean kernel.

A theorem whose type is the registry's statement is stated with that statement as its type.

**Erdős problems**

| Erdős | OpenAI challenge (family) | Registry status | Bridge theorem | OpenAI's own proof checked here |
|---|---|---|---|---|
| #3, Erdős–Turán | `ErdosReciprocal` (159) | solved, citing OpenAI | `fc_erdos_3_of_oai` | no (1.1M-line closure) |
| #20, sunflower conjecture | `Sunflower` (379) | **open** | `fc_erdos_20_of_oai` | no (0.9M lines) |
| #138, van der Waerden growth | `QuantitativeVanDerWaerden` (160) | solved, citing OpenAI | `fc_erdos_138_of_oai` | **yes** |
| #184, Erdős–Gallai cycle decomposition | `CycleDecomposition` (181) | solved, citing OpenAI | `fc_erdos_184_of_oai` | **yes** |
| #304, short Egyptian fractions `N(b) = O(log log b)` | `ShortEgyptianFractions` (025) | solved, citing OpenAI | `fc_erdos_304_upper_bound_of_oai` | **yes** |
| #431, Ostmann's inverse Goldbach | `OstmannPrimes` (013) | solved, citing OpenAI | `fc_erdos_431_of_oai` (both statements) | no (0.36M lines) |
| #508, Hadwiger–Nelson `χ(ℝ²) ≥ 6` | `EuclideanFiveColor` (158) | solved, citing OpenAI | `fc_hadwiger_nelson_at_least_six_of_oai` | not run (disk) |
| #952, Gaussian moat | `GaussianMoat` (028) | solved, citing OpenAI | `fc_erdos_952_of_oai` | **yes** |
| #968, ratios pₙ/n | `PrimeGaps` (026) | solved, citing OpenAI | `fc_erdos_968_of_oai` | **yes** |
| #970, Jacobsthal's function | `Jacobsthal`, `JacobsthalImproved` (021) | solved, citing OpenAI | `fc_erdos_970_of_oai`, `…_iterated_log_of_oai` | no (0.15M lines) |
| #978, power-free polynomial values | `PowerFreeValues` (020) | solved, citing OpenAI | `fc_erdos_978_ii_of_oai`, `fc_erdos_978_iii_of_oai` | not run (disk) |
| #1150, Littlewood polynomials | `AsymptoticallyMinimalLittlewood` (076) | solved, citing OpenAI | `fc_erdos_1150_of_oai` | **yes** (and `LittlewoodFiniteFlatness`) |

"Yes" means OpenAI's own proof of its challenge passed Comparator here, under nanoda and the
Lean kernel. Each such problem therefore has a complete, machine-checked chain from axioms to the
registry's own statement. The six closed end to end are **#138, #184, #304, #952, #968 and #1150**.

**Other registry entries**

| Registry entry | OpenAI challenge (family) | Bridge theorem | Notes |
|---|---|---|---|
| strong sensitivity conjecture | `SensitivitySeparation` (132) | `fc_strong_sensitivity_of_oai` | the definitions differ: OpenAI's blocks must be nonempty. They are proved equal, because empty blocks never flip `f`. **OpenAI's own proof also accepted here, so closed end to end.** |
| Zariski cancellation (two statements) | `ComplexCancellation` (047) | `fc_zariski_of_oai`, `fc_false_complex_four_of_oai` | the registry's `B` is universe-polymorphic, so the bridge lifts `A` with `ULift`. **OpenAI's own proof also accepted here, so closed end to end.** |
| circulant Hadamard conjecture | `CirculantHadamard` (179) | `fc_circulant_hadamard_of_oai` | the circulant conventions differ by a transpose |
| Sidorenko's conjecture | `SidorenkoCounterexample` (161) | `fc_sidorenko_of_oai` | `H` is bipartite with 66 edges; homomorphisms `K₂ → G` are the darts of `G`. **OpenAI's own proof also accepted here (nanoda + Lean), so this is closed end to end.** |
| Kaplansky zero-divisor conjecture (two statements) | `TorsionFreeZeroDivisors` (196) | `fc_zero_divisor_of_oai`, `fc_counter_zero_divisor_of_oai` | |
| Green's problem 94 (both statements) | `DyadicAvoidance` (084) | `fc_green_94_of_oai`, `fc_green_94_outer_measure_of_oai` | |
| Gottschalk surjunctivity (two statements) | `OddKaplansky` (197) | `fc_gottschalk_of_oai`, `fc_counter_gottschalk_of_oai` | **fills a gap the registry records** (see below) |
| Borsuk's conjecture (two statements) | `BorsukNine` (156) | `fc_borsuk_of_oai`, `fc_borsuk_not_nine_of_oai` | dimension 9, through an explicit isometric embedding into `ℝ⁹` |
| Auslander–Reiten conjecture | `AuslanderReiten` (199) | `fc_auslander_reiten_of_oai` | |
| mutually unbiased bases in `ℂ⁶`, `μ(6) ≤ 5` | `MUBSix` (266) | `fc_mub_upper_five_of_oai` | the registry's bases are unitary matrices; their columns form OpenAI's orthonormal bases |
| smooth Poincaré, dimension 4 | `SmoothPoincare` (381) | `fc_smooth_dimension_four_of_oai` | the two definitions are the same text |

One quirk of elaboration, seen in #304: an expression such as `∑ n ∈ s, (n : ℚ)⁻¹` with
`s : Finset ℕ` sums over the image of `s` in `ℚ`. OpenAI's `ns.map (fun n => 1 / (n : ℚ))` maps
over `ns` lifted to `List ℚ` in the same way. The casts are injective, so the meaning is
unchanged, but the bridge proof has to unfold both.

Results the registry does not have:
- **Gottschalk.** The registry's own docstring says: "That the map is continuous and
  shift-equivariant, as `IsSurjunctive` requires, is not part of the linked proof."
  `continuous_cellular` and `equivariant_cellular` prove both facts for OpenAI's convolution map.
  So the counterexample now meets the registry's definition in full.
- **Erdős #138.** The registry states `monoAP_guarantee_set_nonempty` (finite van der Waerden) but
  gives no proof. `fc_monoAP_guarantee_set_nonempty` proves it, for any number of colours and any
  length, from Mathlib's Hales–Jewett theorem. The registry's `W(k)` is an `sInf` that is `0` when no
  `N` works, so the #138 bridge needs this fact.
- **Erdős #20.** The registry still lists the sunflower conjecture as open. OpenAI's challenge
  statement implies exactly the registry's statement.

Entries not bridged here, and why (all from `verification/registry_worklist.csv`):
- **No Comparator challenge** behind the linked file: #3's linked module (the challenge
  `ErdosReciprocal` is used instead), #970's (`Jacobsthal` is used instead), Hadwiger–Nelson
  `≤ 7`, and Catalan's constant irrational.
- **#371** (largest prime factors): both sides use `Nat.maxPrimeFac`, which this project's Mathlib
  (v4.32) lacks.
- **Brennan's conjecture.** The registry's `integralMeansSpectrum` is a real-valued `limsup`, which
  takes junk values when unbounded, normalised by `|log(1-r)|`. OpenAI's is an `EReal` `limsup` of
  the mean divided by `2π`. Equating them needs a boundedness argument that is not attempted here.
- **Not attempted:**
  - #416 (totient): the statement is a large renewal-theory construction.
  - Green #42: needs Schwartz decay bounds and a Fourier rescaling into the registry's own `fHat`.

Files: `lean/GAOStudy/*Bridge.lean`. Each has a Comparator challenge
(`lean/GAOChallenge*.lean`) and a config (`lean/comparator-*.json`).

## 4. What we rebuilt in Lean (verification log)

Toolchains were taken from the official GitHub release assets, and Mathlib from the community
cache. Builds ran on 4 CPU cores.

| Artefact | Toolchain | What we ran | Result |
|---|---|---|---|
| This study's `lean/` (§3) | Lean 4.32.0, Mathlib v4.32.0 | `lake build`, `#guard_msgs` axiom checks; Comparator (Lean kernel + nanoda) against [`GAOChallenge.lean`](lean/GAOChallenge.lean), [`GAOChallenge183.lean`](lean/GAOChallenge183.lean) and one `GAOChallenge*.lean` per bridge | builds; all 46 axiom guards in `AxiomCheck.lean` pass (each main theorem uses exactly `[propext, Classical.choice, Quot.sound]`); Comparator accepts all 25 configs; a perturbed statement is rejected (negative control) |
| DeepMind APN, all 9 Erdős files (#12 i/ii, #26, #125, #138, #152, #741 i/ii, #846) | Lean 4.27.0, formal-conjectures `7862bf6a` | `lake env lean` on each file with `#print axioms <ns>.target_theorem_0` appended | 9/9 compile with 0 errors; each `target_theorem_0` uses exactly the 3 standard axioms ([log](verification/apn_erdos_axioms.txt)) |
| Anthropic `isp-hilbert-spaces` | Lean 4.34.1, Mathlib v4.34.1 | `lake build` (8941 jobs, 40 min); `#print axioms` on `Solution.onL2`, `Solution.not_ISP`, `Solution.hilbert_space_form` | builds; `Solution.not_ISP : ¬ Statement.ISP` uses only the 3 standard axioms; the 38-line `Statement.lean` uses Mathlib's ℓ² and was read in full ([log](verification/isp_axioms.txt)) |
| OpenAI `ten-proofs` | Lean 4.32.0, Mathlib v4.32.0 | `lake build All`, then `#print axioms` on the 12 declarations in `formalization.yaml` | `Build completed successfully (8666 jobs)`; all 12 main declarations use exactly the 3 standard axioms ([log](verification/tenproofs_axioms.txt)). GapCVP, MetricCodes and QuantumParallelRepetition were first OOM-killed (exit 137) in a parallel run and then built one at a time. |

**Comparator runs** (the official acceptance check: statement match, axiom whitelist, kernel
replay). They used Comparator with landrun and, where the config enables it, the nanoda kernel.
Record: [`verification/comparator_runs.csv`](verification/comparator_runs.csv), excerpts in
[`verification/comparator_runs.txt`](verification/comparator_runs.txt).

| Artefact | Configs run | Result |
|---|---|---|
| OpenAI `ten-proofs`, all 10 results | 12 of 12 (`ComparatorChallenges/*.json`, nanoda on) | 12 accepted by both nanoda and the Lean kernel |
| Anthropic `isp-hilbert-spaces` | `comparator.json` (nanoda on) | accepted by both kernels |
| OpenAI `openai/math`, sample | 61 of 473 challenge configs: first as OpenAI published them (one of the 61 enables nanoda), then rerun with `enable_nanoda` switched on | 61 accepted by the Lean kernel in the first run; all 61 accepted by both nanoda and the Lean kernel in the rerun; 0 rejected |
| OpenAI `openai/math`, registry-linked proofs | 9 further challenges whose results formal-conjectures links (`CycleDecomposition`, `GaussianMoat`, `PrimeGaps`, `QuantitativeVanDerWaerden`, `AsymptoticallyMinimalLittlewood`, `LittlewoodFiniteFlatness`, `SidorenkoCounterexample`, `Brennan`, `ShortEgyptianFractions`), nanoda on | 9 accepted by both kernels |
| Mathur–Gupta `ISP-LP` (`ac770d0`), not a G/A/O lab | their `comparator.json`: as published (Lean kernel), and with `enable_nanoda` | 8 of 8 theorems accepted in both runs (Lean 4.35.0, Mathlib v4.35.0, Comparator v4.35.0) |
| This study | 25 configs: the two original ones (`comparator.json`, `-erdos183`), the ISP–Lᵖ bridge, and 22 registry bridges (§3.7); plus one negative control | all 25 accepted by both kernels; the perturbed statement is rejected |

The `openai/math` sample is the 61 challenges with the smallest proof closures that need only
Mathlib, so it is cheap to check, not representative. They were built in a minimal project pinned
to OpenAI's Mathlib commit (`d13f23b`) with only the needed OAI modules (1,323) copied in.
Among them are Seymour's second-neighbourhood conjecture (173), the Abhyankar–Sathaye
counterexample (049) and Crouzeix-type results (325). Their trusted statements were also read in
full (SYSTEM.md, `verification/fidelity_reviews.csv`). Two workarounds were needed: a `landrun`
argument wrapper (SYSTEM.md §5), and running as root without `systemd-run`, which is weaker than
Comparator's recommended setup.

What we did **not** rebuild, and why:
- `openai/math` as a whole: about 256k Lean files and 45M lines, impractical here. We checked
  the 61-challenge sample above instead.
- Anthropic FLT: 60,475 modules.
- Anthropic `eth`, `vp-vnp`, `lattices`, `zeta23` and `3sum-apsp`: each 70k–900k lines on a
  separate Mathlib.
- The audit greps (no `sorry`, `axiom` or `native_decide` in the libraries) are file reads, not
  builds. Independent Comparator runs on the other extraordinary claims are still the most valuable
  next step: RH/ERH 384, BSD 386/387, abc 383, ETH, VP ≠ VNP.

## 5. Conclusions

1. **The three labs publish different kinds of objects.**
   - OpenAI publishes volume: 382 families. Two thirds have some Lean coverage, and about half
     are fully formalised.
   - Anthropic publishes few, heavily formalised projects. Three are Claude's own mathematics
     (ETH, VP ≠ VNP, ISP), one more is Claude's (lattices), and three formalise human mathematics.
   - DeepMind publishes many small, fully formal results (APN) plus informal agent output
     (Aletheia) and numeric records (AlphaEvolve).
2. **Redundancy is concentrated in two places.**
   - Erdős problems, where AI "solutions" are often rediscoveries: 9 of 13 in DeepMind's own
     study.
   - Same-month duplicates between OpenAI and Anthropic: ETH, VP ≠ VNP, zeta zeros. The
     invariant-subspace pair looked like one, but the two statements are not comparable as
     written (§3.4).
3. **The real trust gap is not `sorry`.** No library we grepped contains `sorry`, `axiom` or
   `native_decide` outside the challenge files. The gap is:
   - statements that are weaker than the headline (OpenAI 197, 266, 380);
   - self-defined models of computation, and large bespoke definition libraries (032, 387);
   - results nobody outside the lab has rebuilt or refereed.
4. **Where we checked, the proofs held.** Everything we rebuilt compiled, and the axiom checks
   matched the claims. Comparator accepted every config we ran: 12 ten-proofs configs, Anthropic's
   ISP, and the 61 `openai/math` challenges sampled (§4).
5. **Original methods carry over.** DeepMind's multiscale alignment yields a strictly more general
   theorem for any number of summands (§3.1, §3.3). The palette method's main open frontier is
   Schur numbers (#483), where it does not apply directly.
6. **Statements need bridges, not just proofs.** Comparing two labs' statements formally showed
   three things. A claimed implication was false (§3.4). One conjunct of a published statement is
   vacuous (§3.4). And a registry statement matches the proved one exactly (§3.6). The route from
   Anthropic's construction to OpenAI 293 (§3.5) was found this way. It turned out to have been
   reached already by Mathur–Gupta, which the novelty check caught.
7. **An integrated system.** [SYSTEM.md](SYSTEM.md) proposes one: DeepMind-style registered
   statements, Anthropic-style small trusted surfaces checked by two kernels, and OpenAI-style
   per-result Comparator configs, joined by a V0–V6 ledger
   ([`catalog/ledger.csv`](catalog/ledger.csv)) and a gap queue.

## Limitations

- **Classifications are based on reading, not refereeing.** "ORIGINAL" means no duplicate or
  prior source was found by us or by the cited literature, not that the result is correct.
- **External reception came partly from search snippets.** Quanta, Tao's blog and
  erdosproblems.com were not reachable from this environment. [`audits/reception.md`](audits/reception.md)
  marks each claim as primary or secondary.
- **GitHub issue trackers of the audited repositories could not be read** (API 403), so community
  error reports filed only as issues are not reflected.
