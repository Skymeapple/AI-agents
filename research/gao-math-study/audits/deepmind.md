# Google DeepMind AI-produced mathematics: audit (REDUNDANT / ORIGINAL / GAP)

Scope: local clones under `<clone>/` (abbreviated `src/`).
Abbreviations: APN = `src/google-deepmind_alphaproof-nexus-results`, FC = `src/formal-conjectures`,
SH = `src/superhuman`, PY = `src/erdosproblems/data/problems.yaml`.
Nothing was built in Lean here; "Lean = yes" means a sorry-free file is published, not that I compiled it.
Statements marked *unchecked* were not verified against the literature.

Classification used:
- **REDUNDANT**: already in the literature, or duplicated by another lab/human before or independently.
- **ORIGINAL**: no prior solution found by the authors or by me; note whether the *method* is new.
- **GAP**: claimed but not fully established (sorry, mismatch between informal and formal statement,
  status inconsistency), or open sub-questions left.

---------------------------------------------------------------------------------------------------

## 0. Headline findings

1. **AlphaProof Nexus (APN) Erdős set = 9 Lean files, all sorry/axiom/native_decide-free.** Only one
   file (152) proves the main problem as stated in FC. The rest prove parts or variants:
   12(i), 12(ii) (parts; 12(iii) still open, PY status of #12 is `open`), 26 Tenenbaum variant,
   125 lower-density variant, 138 difference variant (main #138 was proved by OpenAI, not APN),
   741 "parts.i" file actually proves FC's `exact_density` variant (see GAP below), 741(ii), 846 main.
2. **Statement mismatch, Erdős 741(i).** `APNOutputs/ErdosProblems/erdos_741.parts.i.lean:1486-1491`
   proves `answer(False) ↔ ∀ A, HasPosDensity (A+A) → ∃ A₁ A₂ …` (natural density exists and is
   positive), which is FC's `erdos_741.variants.exact_density` (FC `741.lean:73`). FC's
   `erdos_741.parts.i` (FC `741.lean:46`) is the *upper*-density version with answer **yes**. The
   repository's natural-language PDF `erdos741i.pdf` proves the upper-density "yes" version, so the
   PDF and the Lean file of the same name prove **different (opposite-answer) statements**. The upper-
   density Lean proof is linked from FC (commit 9d49204 L228) but is not in the APN repo. PY lists
   #741 as `solved` since 2025-08-31, i.e. before APN, and the Lean construction is named `SandorA`
   (`erdos_741.parts.i.lean:96`), suggesting a formalization of a known (Sándor) construction
   (*unchecked*).
3. **Most APN Erdős proofs are short constructions / tricks**: 138-difference is a 10-line greedy
   argument (W(k+1) ≥ W(k)+k); 846 is an edge-to-point map + infinite Ramsey; 741(ii) is a
   "forbidden zone with one oasis" basis; 12(i)/(ii) and 26 are CRT block constructions combined with
   3-AP-free (base-3 / Behrend) sets. The most genuinely new argument is **#152** (a local
   4-window counting identity plus a Sidon "quadruple transfer" between A−A and A+A giving
   f(n) ≥ (n²−100n−16)/16, which also settles the quadratic variant) and, to a lesser degree, **#125**
   (self-similarity of digit sets plus Dirichlet approximation 4^m ≈ 3^k forcing density decay).
4. **Aletheia Erdős case study (arXiv 2601.22401) is mostly REDUNDANT by the authors' own audit:**
   of 700 "open" problems, 13 meaningful results; **9 of 13 already in the literature**
   (independent rediscovery: 397, 659, 935, 1089; literature identification: 333, 591, 705, 992, 1105),
   4 novel (652, 1051 full; 654, 1040 partial). The authors: "none of the four individually rises
   to the level of a research paper"; 652 is "immediate reduction" to literature; only 1051 is
   "slightly non-trivial". 68.5% of 200 graded candidates were fundamentally flawed; 50 of 63
   technically correct answers addressed a mis-reading of the problem. Erdős-75 answered via
   Lambie-Hanson [LH20] but the listed formulation was itself flawed (Appendix A).
5. **AlphaEvolve numeric records are partly superseded.** The local problem repository records later
   improvements for B.1 (C₁ ≤ 1.5053 → 1.5032 GGTW Dec 2025 → 1.5029 Yuksekgonul et al. Jan 2026),
   B.2 (0.8962 → 0.901564 Boyer–Li), B.4 (0.3216 → 0.3102 Cohn–de Laat–Gonçalves, unpublished),
   B.5 (0.380924 → 0.380876 Yuksekgonul et al.), B.6 (sum–difference exponent; Gerbicz, Fan Zheng),
   circle packing sum-of-radii (Berthold, Deza). GitHub issue #9 ("14 of 35 improved") **could not be
   read** in this session (API 403; read-only access to that repo's issues is not enabled), so the
   full list of 14 is unchecked. `status.json` is stale: problems 2 and 5 are still tagged
   `world_record` although their own page comments list better bounds.
6. **Cross-lab overlap**: Erdős 138 main (W(k)^{1/k}→∞) is OpenAI's result 160 (Lean
   `lean/OAI/Combinatorics/ProgressionColoring/Main.lean`); APN only has the (much easier) difference
   variant, and FC notes that variant was "solved separately in arxiv/2605.22763". Erdős–Hajnal for
   paths (Cogentic/DeepMind) was first done by Tung Nguyen (human, arXiv 2610.24887), acknowledged in
   the DeepMind README. Erdős-333 and 397 were also obtained by GPT-5.2 Pro (397 with Aristotle);
   397 is a 2012 China TST problem. No overlap found with Anthropic's `formal-math` or FLT repos.

---------------------------------------------------------------------------------------------------

## 1. AlphaProof Nexus (APN)

Repo layout: `APNOutputs/{ErdosProblems(9), OEIS(38), AICollaborator(13), StacksProject(11)}` = 71
`.lean` files, Lean toolchain v4.27 with `formal_conjectures` as dependency (`lakefile.toml`).
Each file has the statement/definitions outside `-- EVOLVE-BLOCK-START … END` and the proof inside;
in the Erdős files the defining notions sit before the evolve block (e.g. `erdos_12.parts.i.lean`
IsGood at line 48, block starts line 88), so the agent could not redefine the target notions.

### 1.1 Integrity grep (all 71 files)

| Folder | files | lines | `sorry` | `admit` (tactic) | `axiom` decl | `native_decide` | `decide` tokens |
|---|---|---|---|---|---|---|---|
| ErdosProblems | 9 | 7 986 | 0 | 0 | 0 | 0 | 60 |
| OEIS | 38 | 14 302 | 0 | 0 | 0 | 0 | 146 |
| AICollaborator | 13 | 13 532 | **128** | 0 (7 hits are the word "admit" in a docstring, `hilbert_functions_*.lean:206`) | 0 | **7** | 138 |
| StacksProject | 11 | 9 037 | 0 | 0 | 0 | 0 | 0 |

- All 128 `sorry` are in two QuantumOptics files: `MonochromaticQuantumGraph.lean` (55 decls, 49
  with sorry; only 6 proved: `eqSystem4_has_solution_d2/d3`, `eqSystem6_has_solution_d2` and their
  `_nat` checks, lines 223-306) and `35.lean` (138 decls, 23 with sorry — all are open benchmark
  statements `ame_*_open`, `oqp_35`, or literature facts left unproved such as
  `ame_4_2_not_exists`, `ame_4_6_exists`, lines 717-809, 2147-2191).
- All 7 `native_decide` are in `MonochromaticQuantumGraph.lean` (lines 225, 263, 302 etc.), used as
  "sanity check over ℕ".
- `decide` in Erdős files is for small numerals (per file: 12i 23, 12ii 10, 125 3, 138 1, 152 4,
  26 1, 741i 12, 741ii 0, 846 6). The AME(11,5) proof in `35.lean:970`
  (`check_all_subsets_complement_eq_true := by decide`) is a genuine kernel computation.
- Every file sets `maxHeartbeats 0` then `maxHeartbeats 200000` in the header.

### 1.2 Erdős problems (one row per file)

| File (target line) | Exact Lean statement proved | Main or variant | PY status (date) | FC main statement differs? | Key proof idea (from PDF) | Trick vs new method | Class |
|---|---|---|---|---|---|---|---|
| `erdos_12.parts.i.lean:1228-1229` | `answer(True) ↔ ∃ (A : Set ℕ), IsGood A ∧ (0 : ℝ) < Filter.atTop.liminf (fun N => (A ∩ Icc 1 N).ncard / (N : ℝ).sqrt)` | Part (i) of 3 | `open` (2025-08-31; #12 has open part iii) | Same as FC `12.lean:62`; FC links the DeepMind proof. Part (iii) `12.lean:87` (Σ1/a < ∞?) still `research open` | Blocks B_i = {P_i + V_i f(y)} with f = base-2→base-3 reading (3-AP-free), P_i chosen by CRT (≡0 mod F_i, ≡1 mod earlier primes); cross-block triples killed mod F_i, same-block forced to 2a=b+c; block sizes ≈ √P_{i+1} | Standard ingredients (CRT + Salem–Spencer-type set), clever assembly | ORIGINAL (partial; literature check *unchecked*) |
| `erdos_12.parts.ii.lean:762-763` | `answer(False) ↔ ∃ c > (0 : ℝ), ∀ (A : Set ℕ), IsGood A → {N : ℕ \| (A ∩ Icc 1 N).ncard < (N : ℝ) ^ (1 - c)}.Infinite` | Part (ii) | as above | Same as FC `12.lean:78` | Same CRT block scheme with Behrend sphere sets in base 2m+1 to get |A∩[1,N]| ≥ N^{1−ε} | Same as (i) + Behrend | ORIGINAL (partial) |
| `erdos_26.variants.tenenbaum.lean:1053-1054` | `answer(False) ↔ ∀ᵉ (A : ℕ → ℕ), StrictMono A → IsThick A → (∀ ε > (0 : ℝ), ∃ k, IsWeaklyBehrend (A · + k) ε)` | Variant (Tenenbaum's weaker question) | `disproved (Lean)` (2025-12-28; main #26 disproved earlier, Alexeev/Aristotle formalization) | Main FC `26.lean:99` (∃k, IsBehrend) differs; Tenenbaum variant (`26.lean:123`) has weaker conclusion, so its disproof is *stronger* than the main disproof | CRT-built blocks R_m + xP_m with R_m ≡ −j mod q_j, each block contributing 0.1–0.2 to Σ1/a; three regimes in k; upper density of multiples < 3/4 (PDF proves upper-density bound, stronger than Lean's lower-density) | Modification of Ruzsa's counterexample (PDF says so) | ORIGINAL (variant; method derivative) |
| `erdos_125.variants.positive_lower_density.lean:342-347` | `answer(False) ↔ 0 < (A + B).lowerDensity`, A = base-3 {0,1}-digit numbers, B = base-4 {0,1}-digit numbers | Variant (literature reading of "positive density") | `disproved (Lean)` (2026-03-30) | FC main `125.lean:67` is `¬ (A + B).HasPosDensity`; the APN variant (lower density = 0) implies it | Digit truncation x = 3^k(a_top+b_top) + c with small remainder when 4^m ≈ 3^k (Dirichlet, log4/log3 irrational) ⇒ density at scale M·N₀ ≤ 0.99·density at N₀; iterate | Short but non-obvious self-similarity argument | ORIGINAL |
| `erdos_138.variants.difference.lean:906-911` | `answer(True) ↔ atTop.Tendsto (fun k => (W (k + 1) - W k)) atTop` (W = 2-colour van der Waerden number, ℕ subtraction) | Variant | #138 `open (Lean)`; main linked to OpenAI Lean proof | FC main `138.lean:99` is W(k)^{1/k} → ∞ (OpenAI). Other variants: `quotient` (`138.lean:122`) still open; `dvd_two_pow` (`138.lean:154`) by Campos–Fox–Schildkraut (ChatGPT) / Atlas | Greedy extension of a k-AP-free colouring of [1,W(k)−1] by k more points; a double block would give a point coloured both colours (M+1−d_R d_B) | **Short trick** (one paragraph) | ORIGINAL as formal record, but FC says also "solved separately in arxiv/2605.22763"; likely folklore-level (*unchecked*) → REDUNDANT risk |
| `erdos_152.lean:505-510` | `answer(True) ↔ Tendsto f atTop atTop`, f n = min over Sidon A, |A| = n, of #isolated points of A+A | **Main problem** | `proved (Lean)` (2026-08-23) | Same as FC `152.lean:54`; FC `152.lean:65` (f n ≫ n²) also credited to DeepMind; this repo contains only the main file | Three local inequalities on 4-point windows (I+2N₁ = |X|+V₂; 4N₁+N₃ ≤ 3|X|+2N₂; 2N₂ ≤ N₃+2V₂+2I), plus Sidon quadruple transfer N_k(D) ≈ N_k(S); telescoping gives 16 I(S)+100n ≥ 8|S|−3|D| ≥ n² | **Genuinely new combinatorial method** (sharp quadratic bound, not a construction) | ORIGINAL (strongest APN result) |
| `erdos_741.parts.i.lean:1486-1491` | `answer(False) ↔ ∀ A : Set ℕ, HasPosDensity (A + A) → ∃ A₁ A₂, A = A₁ ∪ A₂ ∧ Disjoint A₁ A₂ ∧ HasPosDensity (A₁ + A₁) ∧ HasPosDensity (A₂ + A₂)` | **Variant (`exact_density`), not FC's parts.i** | `solved (Lean)` since 2025-08-31 (pre-APN) | FC parts.i (`741.lean:46`) uses `upperDensity` with answer True; FC `exact_density` (`741.lean:73`) matches this file | Lean: explicit set `SandorA = B ∪ ⋃[4^{3^k}, 10·4^{3^k})` (lines 79-96) with A+A = ℕ. PDF `erdos741i.pdf` instead proves the upper-density "yes" by alternating block partition | Construction apparently from literature (Sándor) | **GAP** (file/PDF mismatch) + likely REDUNDANT (*unchecked*) |
| `erdos_741.parts.ii.lean:634-635` | `answer(True) ↔ ∃ A : Set ℕ, IsAddBasisOfOrder (A ∪ {0}) 2 ∧ ∀ A₁ A₂, A = A₁ ∪ A₂ → Disjoint A₁ A₂ → ¬(IsSyndetic (A₁ + A₁) ∧ IsSyndetic (A₂ + A₂))` | Part (ii) | as above | Same as FC `741.lean:88` | Forbidden zones Z_k ≈ [5.5P_k, 11P_k+k] containing one "oasis" x_k = 10P_k; sums in [11P_k, 11P_k+k] need x_k, so the other part has a gap of length k | Short construction | ORIGINAL? (#741 already `solved` in PY before APN; which part was solved earlier is *unchecked*) |
| `erdos_846.lean:909-914` | `answer(False) ↔ ∀ᵉ (A : Set ℝ²) (ε > 0), A.Infinite → NonTrilinearFor A ε → WeaklyNonTrilinear A` | **Main problem** | `disproved (Lean)` (2026-02-25) | Same as FC `846.lean:58` (definitions identical) | Map edge {x_i,x_j} of K_∞ to (x_i+x_j, x_i²+x_ix_j+x_j²); three points collinear ⇔ edges form a triangle (slope a+b+c); every n-edge graph has a bipartite (triangle-free) subgraph with n/2 edges ⇒ ε=1/2; infinite Ramsey gives a monochromatic triangle | **Elegant short trick** | ORIGINAL (novelty vs literature *unchecked*) |

Other observations:
- `erdos_problems_attempted.txt` (353 lines, 239 distinct problems) does **not** list 5 of the 9
  solved targets (`erdos_12.parts.i`, `erdos_12.parts.ii`, `erdos_26.variants.tenenbaum`,
  `erdos_152`, `erdos_846`), while 125/138/741 targets are listed. The attempted-set denominator is
  therefore unclear.
- FC docstrings credit "the DeepMind prover agent" in `12.lean`, `26.lean`, `138.lean`, `152.lean`,
  `741.lean`, and also `978.lean` (`erdos_978.variants.allow_fixed_divisors`, disproof) which has no
  file in the APN repo.

### 1.3 OEIS set (38 files, all sorry-free)

These are auto-generated "conjectures" from OEIS comments (statement formalised by DeepMind;
mapping in FC `auto_oeis` branch, not available locally). Novelty against literature is *unchecked*
for every row; most are elementary identities, recurrences or divisibility facts typical of OEIS
"conjectured" comments. Classification: ORIGINAL-as-proof (conjecture-level), low significance.

| File | OEIS | What is proved (target `theorem target_theorem_0`) | Level |
|---|---|---|---|
| A224515_conjecture_existence | A224515 | ∀n ∃k, k² XOR (k+1)² = (2n+1)² | elementary bit identity |
| A309132_conjecture_carmichael | A309132 | n composite ∧ a(n) squarefree ↔ n Carmichael | Korselt-type characterization |
| A382590_…_eventually_periodic | A382590 | k-th prime factor of a(n) eventually periodic (k ≥ 2) | elementary (proved with period 1: factor is 2) |
| a091669_conjecture_primitive_root | A091669 | n ∣ a(n−1)+2^{n−2} ⇒ n prime and 2 primitive root mod n | number theory, moderate |
| a325046_odd_terms_at_k_times_k_plus_1 | A325046 | a(N) odd ⇒ N = k(k+1) | parity of g.f. coefficients (involution) |
| oeis_103311_conjecture_0 | A103311 | |a(n)| is a Fibonacci number | linear recurrence |
| oeis_108_conjecture_2 | A000108 | distinct (j,k) give distinct fractional parts of Σ1/C_i | moderate |
| oeis_113254_conjecture_0 | A113254 | a(2n+1) is a square | recurrence identity |
| oeis_175386_conjecture_0 | A175386 | a(n) ≠ 1 for n>1 | Lucas-number argument |
| oeis_194806_conjecture_0 | A194806 | a(n)/π(n) bounded | analytic, moderate |
| oeis_227582_conjecture_0 | A227582 | closed form via harmonic numbers and γ | analytic identity |
| oeis_228143_conjecture_1 | A228143 | Hankel-det g.f. A(x/3) is an 8th power of an integer series | algebraic, moderate |
| oeis_243106_conjecture_0 | A243106 | digits of Σ±b^k in {0,1,b−2,b−1} | elementary |
| oeis_248802_conjecture_0 / _4 | A248802 | a(10n+2) = 67; a(58n+26)=1399 under non-coverage | covering congruences |
| oeis_256012_conjecture_0 | A256012 | a(n) > 0 for n > 23 | additive basis, finite check + induction |
| oeis_267581_conjecture_0 | A267581 | Rule 167 centre-column recurrence | cellular automaton |
| oeis_271591_conjecture_0 | A271591 | run lengths of 2nd bit of tribonacci ∈ {4,5}/{3,4} | Diophantine/growth-rate |
| oeis_278070_conjecture_0 | A278070 | a(n+k) ≡ a(n) mod k | congruence |
| oeis_282779_conjecture_0 | A282779 | period of k^p mod n = n/p if p²∣n else n | elementary |
| oeis_289411_conjecture_0 | A289411 | symmetry a(m_k−i) = a(m_k+i) | digit-sum symmetry |
| oeis_2897_conjecture_0 | A002897 | binom(2n,n)³ = coeff of x^n y^n z^n in a polynomial | constant-term identity |
| oeis_306424_conjecture_0 | A306424 | 43 is the last term | finiteness (full classification) |
| oeis_307865_conjecture_0 | A307865 | absolute Euler pseudoprime ⇒ a(n) = 0 | elementary |
| oeis_323557_conjecture_0 | A323557 | a(m) odd ⇒ m = n(n+1) | parity |
| oeis_340737_conjecture_0 | A340737/8 | ratios → e | analytic |
| oeis_341254_conjecture_0 | A341254 | 1/4 < n r² − a(n) < 3 | Beatty-type |
| oeis_363347_conjecture_2 | A363347 | every prime ≡ ±1 mod 10 occurs | continued fractions, moderate |
| oeis_372761_conjecture_2 | A372761 | every odd prime ≠3,5 occurs exactly once | moderate |
| oeis_51293_conjecture_0 | A051293 | 6-term asymptotic expansion of a(n) | analytic, NL proof `NaturalLanguageProofs/OEIS/oeis_51293.pdf` |
| oeis_62567_conjecture_0 | A062567 | a(3^n) = 10^{3^{n−2}}−1 iff n ∈ {2,3,4} | number theory |
| oeis_A028859_conjecture_1 | A028859 | combinatorial interpretation (sequence count) | bijective |
| oeis_A258667_conjecture_0 | A258667 | asymptotic equivalence (ménage variant) | analytic |
| oeis_a211417_conjecture_specific | A211417 | (30n−1) ∣ (30n)!n!/((15n)!(10n)!(6n)!) | factorial-ratio divisibility |
| oeis_a237271_conjecture_2 | A237271 | a(n) = number of 2-dense sublists of divisors | combinatorial identity |
| oeis_a300997_finite_difference_is_one_or_two | A300997 | a(n+1) − a(n) ∈ {1,2} | moderate (1119 lines) |
| oeis_a363102_conjecture_1 | A363102 | a(n) is 1 or prime | continued fractions |
| oeis_a368692_conjecture_integrality | A368692 | integrality of a factorial ratio | Landau criterion-type |

### 1.4 AICollaborator set (13 files)

| File | Main theorem (line) | Claim | Lean | Class / comment |
|---|---|---|---|---|
| AdditiveCombinatorics/57.lean | `green_57` (1120), `green_57.variants.z3` (1101), `z3_functional` (1071) | Ben Green open problem 57: Φ(G) ≠ Φ'(G) for G = ℤ/3 (support functional a=(−1,−3,3) separates: Φ' ≤ 183095/30000 < witness in Φ) | yes (0 sorry) | **ORIGINAL** (answers an open problem negatively; small-group counterexample). Inconsistency: `green_57` is still tagged `@[category research open]` at line 1119 though proved |
| AlgebraicGeometry/hilbert_functions_1..8 (no 6) | `P1`…`P8` | Pure O-sequences: P1 a specific example; P2 type-1 formula/unimodal/log-concave; P3 first-half log-concavity in codim 3; P4 codim-3 type-2 unimodal; **P5 codim-3 type-2 log-concave** (stated open >10 years in `hilbert.pdf`); P7 eventual non-log-concavity threshold for r ≥ 3; P8 least threshold (immediate from P7 by well-ordering, `hilbert_functions_8.lean:216`) | yes | P5 ORIGINAL (per authors); P1, P2, P8 trivial/known; P3, P4, P7 relation to Boij–Migliore–Miró-Roig–Nagel–Zanello memoir *unchecked* (P4 likely known → REDUNDANT risk). P6 (codim ≥ 5 type-2 unimodal) defined but not proved → GAP |
| Graphs/GraphConjecture2.lean | `conjecture2` (704) | WOWII (Graffiti.pc) Conjecture 2: Ls(G) ≥ 2(l(G) − 1) for connected G | yes | ORIGINAL? (status of Graffiti conjecture 2 in literature *unchecked*) |
| Graphs/bipartite_graph_reconstruction_conjecture_2.lean | `Conjecture2` (1069) | Bipartite deck (edge-incidence deletion) reconstruction for 2-connected, non-regular, pairwise-distinct vertex types | yes | ORIGINAL but weak (strong hypotheses; "weak bipartite reconstruction", `graph_reconstruction.pdf`) |
| Optimization/LastIterateConvergence.lean | `last_iterate_convergence` (491) | Anchored SimGD with p = 1/2 (boundary case of Thm 3 in arXiv:1905.10899) achieves O(1/T) | yes | ORIGINAL (boundary-case extension) |
| QuantumOptics/35.lean | `ame_11_5_open` (~2150) | AME(11,5) exists: graph state from circulant ℤ₅ matrix, row `[0,0,0,1,2,2,2,2,1,0,0]` (line 821), rank condition checked by `decide` | yes for this theorem; 23 sorry elsewhere (open cases + unproved literature facts) | ORIGINAL claim (resolves one open entry of the AME table; vs Huber–Wyderka table *unchecked*) |
| QuantumOptics/MonochromaticQuantumGraph.lean | 55 decls | Equation systems for monochromatic quantum graphs (Krenn) | **partial: 6 proved, 49 sorry, 7 native_decide** | GAP (mostly a statement file) |

NL proofs present: `NaturalLanguageProofs/AICollaborator/{hilbert.pdf, graph_reconstruction.pdf}`.

### 1.5 StacksProject set (11 files, 0 sorry)

All are textbook results from the Stacks Project (geometrically irreducible / reduced algebras,
normal rings, separability), re-proved in Lean with locally introduced definitions
(e.g. `IsSeparableExtensionSP`, `NormalDomain`, `GeometricallyIrreducibleAlgebra`):
`GeometricallyIrreducibleAlgebra.of_directed_colimit` (L825), `.transitive` (L376),
`geometrically_irreducible_tfae` (L1196), `minimalPrimes_bijection_of_geometricallyIrreducibleAlgebra`
(L507), `unique_minimal_prime_of_tensor_product_of_separably_closed` (L753),
`isGeometricallyReduced_iff_of_separable_algebraic` (L1048), `isReduced_tensorProduct_of_separable`
(L383), `isReduced_tensorProduct_of_separablyGenerated` (L760), `NormalDomain.powerSeries` (L382),
`normalRing_characterization` (L1029), `exists_isPurelyInseparable_isSeparablyGenerated_of_essFiniteType`
(L1588). Class: **REDUNDANT as mathematics, valuable as formalization** (fidelity of the local
definitions to Stacks/Mathlib *unchecked*).

---------------------------------------------------------------------------------------------------

## 2. Natural-language proofs: key idea per Erdős problem

(Read with `pdftotext`; text cached in `work/pdftxt/`.)

| Problem | Key idea | Assessment |
|---|---|---|
| 12(i) | CRT-separated blocks P_i + V_i·f(y), f = binary digits read in base 3 (3-AP-free); divisibility across blocks impossible mod F_i; within a block multiplier must be 2 ⇒ 3-AP | combination of classical tools; clean |
| 12(ii) | Same skeleton with Behrend sphere sets in base 2m+1, block dimension V_k = (k+10)^4 | same, density N^{1−ε} |
| 26 (Tenenbaum) | CRT residues R_m ≡ −j (mod q_j) so shifts A+k share prime q_j; block harmonic mass 0.1–0.2; three regimes of k | modification of Ruzsa's counterexample (stated in PDF) |
| 125 | x = 3^k(a_top + b_top) + c with c small when |4^m − 3^k| ≪ 3^k; density contracts by ≤ 0.99 per scale; Dirichlet approximation | short, genuinely nice |
| 138 (diff) | greedy colouring extension; two blocked k-APs with steps ≤ k−1 meet at M+1−d_R d_B | one-paragraph trick |
| 152 | local window identities + Sidon quadruple counting relating N_k(A−A) and N_k(A+A) | **new method**, gives quadratic bound |
| 741(i) PDF | alternating dyadic-like block partition; sumset bound |(A+A)∩[1,N]| ≤ |(A₁+A₁)∩[1,N]| + (K+1)|A∩[1,N]| | standard; **proves a different statement than the Lean file** |
| 741(ii) | forbidden zones with a single oasis element force one part's sumset to miss an interval of length k | short construction |
| 846 | edges → points on a conic-like map; collinear ⇔ triangle; bipartite subgraph; infinite Ramsey | elegant trick |

---------------------------------------------------------------------------------------------------

## 3. Aletheia (SH `aletheia/`)

README (`SH/aletheia/README.md`): "2 outputs, one in Erdos problems and one in LeeSeo26, are not from
Aletheia" — in `Erdos/Erdos.tex:124` the second Erdős-75 answer is from an "internal proprietary
agent"; in `LeeSeo26/LeeSeo26.tex` the response is labelled "Gemini 3" ("for illustration purposes
only"). `Erdos.tex:62-63`: "NOTE THAT MANY CONTAIN MINOR INACCURACIES."

| Subfolder | Claim | New? | Authors' caveats / evidence | Class |
|---|---|---|---|---|
| BKKKZ26 | Erdős-1051: if liminf a_n^{1/2^n} > 1 then Σ1/(a_n a_{n+1}) irrational; generalised in arXiv 2601.21442 | yes (per 2601.22401) | Ablation-run output used because original run's key step ("standard comparison theorems") was disputed 4–1 by graders (2601.22401 fn. 3); idea = tail + Mahler's criterion, classical | ORIGINAL (minor novelty, "Level 1"/"Level 2" generalisation) |
| Erdos | 13 problems (75, 333, 397, 591, 652, 654, 659, 705, 935, 992, 1040, 1051, 1089, 1105) | 4 novel | see §3.1 | mostly REDUNDANT |
| F26 | Eigenweights for arithmetic Hirzebruch proportionality, GL_n minuscule case, closed form; arXiv 2601.23245 "fully generated by AI" | yes | Aletheia paper §3.1: resolves questions left open in FYZ26; Deep Think ablation failed all 3 prompts | ORIGINAL (publishable level, unrefereed) |
| FYZ26 | Initial eigenweight computation (S_2 × S_{n−2} case) | no — "answer was already known to Feng–Yun–Zhang"; AI proof replaced the authors' proof | Aletheia paper §3.1 | REDUNDANT result, new proof |
| ACGKMP | N(X,C) ≤ (2k−1)(⌊log₂(2kC+1)⌋+2) dyadic intervals via Siegel's lemma gap principle; input to robust-MDP paper arXiv 2601.23229 | bound improvement | Pagano and colleagues had a weaker Siegel-lemma bound first; Aletheia's bound sharper (paper §3.4) | ORIGINAL (improved bound) |
| LeeSeo26 | inequality for multivariate independence polynomials | — | shown output is Gemini 3, "illustration only"; Aletheia's contribution was a roadmap; humans wrote proof | collaboration; not autonomous |
| FirstProof | answers for FirstProof problems 2, 5, 7, 8, 9, 10 (agents A/B, "f" variants) | — | no grading in folder; correctness *unchecked* here | GAP (unverified) |
| HodgeBundle | Hodge bundle on M_g (g ≥ 2) has no non-trivial sub-bundles (trace of involutions + (ℤ/2)² covers); arXiv 2603.19052 | claimed new | no caveat in folder | ORIGINAL (claimed; *unchecked*) |
| Kirby | Kirby list 5.16: stable tame isomorphism of free DGAs undecidable (reduction from group triviality) | claimed new | "queried in parallel"; README also: problem 3.39b "reduces immediately" to Chen–Lodha (arXiv 2510.26073) | 5.16 ORIGINAL (claimed); 3.39b REDUNDANT |

### 3.1 Erdős case study (arXiv 2601.22401 v3, read from arXiv PDF)

Pipeline: 700 open problems → 212 flagged by Aletheia's verifier → 200 graded: 137 (68.5%)
fundamentally flawed, 63 technically correct, of which only 13 (6.5%) "meaningfully correct"; 50
correct-but-vacuous (mis-interpreted statements); 12 ambiguous. Number of "novel autonomous"
solutions fell from 9 to 4 after literature checks.

| Problem | Category (Table 1) | Detail | PY status now | Class |
|---|---|---|---|---|
| 652 | Autonomous resolution | "solved by immediate reduction to results from the existing literature"; also obtained independently by others | proved (Lean, via FC) | ORIGINAL (trivial) |
| 1051 | Autonomous resolution | the only one judged "slightly non-trivial"; generalized in BKKKZ26 | proved (Lean) | ORIGINAL |
| 654 | Partial AI solution | one of several questions; elementary counterexample (Remark 3.1) | open | ORIGINAL (partial) / GAP (rest open) |
| 1040 | Partial AI solution | first question answered | open | ORIGINAL (partial) / GAP |
| 397 | Independent rediscovery | variant of China TST 2012 Day 1 P3; also found by GPT-5.2 Pro + Aristotle | disproved (Lean) | REDUNDANT |
| 659 | Independent rediscovery | in literature; also found by others | proved (Lean) | REDUNDANT |
| 935 | Independent rediscovery (re-classified, Addendum 4.1) | same construction as van Doorn's 20 Nov 2025 comment on Erdős-367 | open (Lean) | REDUNDANT |
| 1089 | Independent rediscovery | offhand remark in Bannai–Bannai 1981 | solved (Lean) | REDUNDANT |
| 333 | Literature identification | already solved; GPT-5.2 Pro "solution" also redundant | disproved (Lean) | REDUNDANT |
| 591 | Literature identification | Darby / Schipperus (Remark 5.2) | proved | REDUNDANT |
| 705 | Literature identification | O'Donnell 1999/2000 (Remark 5.3) | disproved (Lean) | REDUNDANT |
| 992 | Literature identification | Berkes–Philipp 1994 (Remark 5.4) | disproved | REDUNDANT |
| 1105 | Literature identification | Montellano-Ballesteros–Neumann-Lara (Remark 5.5) | proved (Lean) | REDUNDANT |
| 75 | Appendix A | Aletheia: reduction to Lambie-Hanson 2020; strengthened version (internal agent) already in [EHS82]; listed formulation itself flawed | open | REDUNDANT + GAP (statement) |

Note: the Aletheia overview paper (`SH/aletheia/Aletheia.pdf`, text line ~367) lists "Erdős-652,
654, 935, 1040, 1051" as autonomous, i.e. it predates the 935 re-classification in 2601.22401 v3.

### 3.2 Other superhuman items

- `cohen_lenstra/`: average 5-torsion of imaginary quadratic class groups = 2 (Cohen–Lenstra
  prediction), second moment of 3-torsion bounded; Lean tarballs (not unpacked here; README claims
  only standard axioms; the 3-torsion Lean covers imaginary quadratic only, real case outside Lean
  scope; the 5-torsion corollary proves a "rescaled limit rather than the classical … bijection").
  ORIGINAL (claimed major), Lean partial → GAP for the parts outside Lean scope.
- `FutureMath/Erdos-Hajnal/`: Erdős–Hajnal for all paths P_k and co-paths and further families
  (Cogentic, Gemini 4). README: Tung H. Nguyen resolved P_k first (arXiv 2610.24887); DeepMind's
  P_k run came after contact with Nguyen. Lean: `Proof.lean` has 0 `sorry` (the single hit is in a
  comment, line 34), `Problem.lean` has 8 (challenge statements), comparator with standard axioms.
  P_k: REDUNDANT (human priority); further families (brooms, spiders, small trees…): ORIGINAL (claimed).

---------------------------------------------------------------------------------------------------

## 4. AlphaEvolve

Sources: `src/alphaevolve_results/mathematical_results.ipynb` (2025 white paper results: 16 tensor
decompositions + B.1–B.13), `src/alphaevolve_repository_of_problems` (67 problems; `status.json`:
19 world_record, 4 former_record, 8 worse_than_record, 12 matched_optimal).

| Item | AlphaEvolve value | Prior SOTA (as stated) | Later status (local evidence) | Class |
|---|---|---|---|---|
| Tensor ranks: ⟨2,4,5⟩ 32, ⟨2,4,7⟩ 45, ⟨2,4,8⟩ 51, ⟨2,5,6⟩ 47, ⟨3,3,3⟩ 23 (over ℤ), ⟨3,4,6⟩ 54, ⟨3,4,7⟩ 63, ⟨3,4,8⟩ 74, ⟨3,5,6⟩ 68, ⟨3,5,7⟩ 80, ⟨4,4,4⟩ 48 (over ½ℂ), ⟨4,4,5⟩ 61, ⟨4,4,7⟩ 85, ⟨4,4,8⟩ 96, ⟨4,5,6⟩ 90, ⟨5,5,5⟩ 93 | as listed | see paper | later improvements to some (e.g. ⟨4,4,4⟩ over other rings) not recorded locally — *unchecked* | construction; ORIGINAL at time |
| B.1 autocorrelation C₁ upper | 1.5053 | 1.5098 (Matolcsi–Vinuesa) | 1.5032 (GGTW, 20 Dec 2025), 1.5029 (Yuksekgonul et al., Jan 2026) — problem 2 page | superseded |
| B.2 C₂ lower | 0.8962 | 0.88922 | 0.901564 Boyer–Li ("Nov 2024 / 10 Aug 2025") — problem 3 `former_record` | superseded (possibly not SOTA even at publication, dating ambiguous) |
| B.3 C₃ upper | 1.4557 | 1.4581 | problem 4 `world_record` | ORIGINAL (incremental) |
| B.4 uncertainty C₄ upper | 0.3521 / 0.3216 | 0.3523 / 0.3284 | 0.3102 Cohn–de Laat–Gonçalves (unpublished 2025) — problem 11 `worse_than_record` | superseded |
| B.5 Erdős minimum overlap upper | 0.380924 | 0.380927 (Haugland) | 0.380876 Yuksekgonul et al. Jan 2026 (problem 5 page; status.json still says world_record) | superseded |
| B.6 sums/differences C₆ lower | 1.1479, 1.1584 | 1.14465 | Gerbicz; Fan Zheng improvements (problem 44 `former_record`) | superseded |
| B.7 hexagons in hexagon n=11,12 | 3.931, 3.942 | 3.943, 4.0 | *unchecked* | incremental |
| B.8 max/min distance ratio (16 pts 2D; 14 pts 3D) | √12.889266, √4.165850 | √12.89, √4.168 | problem 50 `world_record` | incremental |
| B.9 Heilbronn triangles n=11 | > 0.0365 | 0.036 | likely problem 48 or 49 (`world_record`; mapping not verified) | incremental |
| B.10 Heilbronn convex n=13,14 | 0.0309, 0.0278 | 0.0306, 0.0277 | likely problem 48 (`world_record`; mapping not verified) | incremental |
| B.11 kissing number d=11 | 593 | 592 (Ganzhinov) | problem 8 `world_record`; page notes newer AI-assisted constructions in medium dimensions | ORIGINAL (incremental) |
| B.12 circles in square sum radii n=26,32 | 2.635, 2.937 | 2.634, 2.936 | "slight improvements … by Timo Berthold and by Arnaud Deza" (problem 36 `former_record`) | superseded |
| B.13 circles in rectangle perimeter 4, n=21 | 2.365 | 2.364 | *unchecked* | incremental |

GitHub issue #9 (community audit "14 of 35 later improved") could not be fetched (HTTP 403 for this
repo via `gh api` and `api.github.com`; `add_repo` granted git-read only). The 6 superseded items
above are what local files confirm; the remaining ~8 are unchecked.

AlphaEvolve values are numeric constructions with bounds, not proofs of optimality; none has Lean.
Classification: each record = ORIGINAL construction at the time, but a large share is **REDUNDANT
by now** (superseded), and the bounds are GAPs in the sense that matching lower/upper bounds remain
open (e.g. C₁ ∈ [1.2748, 1.5029]; C₅ ∈ [0.379005, 0.380876]).

---------------------------------------------------------------------------------------------------

## 5. Overlaps with OpenAI / Anthropic

| Topic | DeepMind | OpenAI | Anthropic | Relation |
|---|---|---|---|---|
| Erdős 138 (van der Waerden) | APN: difference variant only (`erdos_138.variants.difference.lean:906`) | Result 160 "Superexponential van der Waerden numbers", W_r(k) > k^{ck⌊log₂ r⌋}; Lean `lean/OAI/Combinatorics/ProgressionColoring/Main.lean` linked by FC `138.lean:97-99` and PY | — | same problem, different statements; OpenAI solved the $500 main question; APN variant is a short lemma (also "solved separately in arxiv/2605.22763" per FC `138.lean:142`) |
| Erdős 138 dvd_two_pow | — | Campos–Fox–Schildkraut with ChatGPT (FC `138.lean:139-154`) | — | not DeepMind |
| Erdős 333, 397 | Aletheia: literature identification / rediscovery | GPT-5.2 Pro (333 redundant; 397 with Aristotle) | — | duplicated by both labs, both redundant with literature |
| Erdős distinct distances | Aletheia 654 (partial), 659 (rediscovery) | Results 166, 167 (higher-dim and pinned distinct distances) | — | same area, different problems |
| Erdős–Hajnal (P_k) | Cogentic (FutureMath) | none found in CONTENTS.md | none | duplicated by human (Nguyen) |
| Anthropic `formal-math` (zeta23, 3sum-apsp, eth, vp-vnp, lattices, isp-hilbert-spaces), FLT | none | — | — | no overlap found |

---------------------------------------------------------------------------------------------------

## 6. Gaps / open sub-questions left (for follow-up)

1. Erdős 12(iii) (Σ_{a∈A}1/a < ∞ for good A) — FC `12.lean:87`, open.
2. Erdős 138 quotient variant W(k+1)/W(k) → ∞ — FC `138.lean:122`, open.
3. Erdős 125 other density cases: positive upper density, zero density, zero-lower/positive-upper
   (FC `125.lean:90,99,108`) open.
4. Erdős 741 lower-density version (FC `741.lean:57`) open; APN repo lacks the Lean file for the
   upper-density part (i) that its PDF proves.
5. Erdős 654, 1040 remaining parts; Erdős 75 intended formulation.
6. Hilbert functions P6 (codim ≥ 5 type-2 unimodality) unproved.
7. AME(n,d) table entries left `sorry` in `35.lean` (e.g. AME(7,6), (8,4), (11,6), …).
8. MonochromaticQuantumGraph: 49 of 55 statements unproved.
9. Green 57 file metadata says `research open` although proved — needs status fix.
10. All AlphaEvolve bounds: optimal constants unknown.
11. FirstProof / HodgeBundle / Kirby answers: no independent grading in the repo.
