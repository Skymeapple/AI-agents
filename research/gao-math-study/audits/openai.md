# OpenAI AI-produced mathematics: audit (openai/math + openai/ten-proofs)

Snapshot audited: `openai/math` at commit `0364b3e06d` (2026-12-26, single shallow commit; catalogue dated December 25, 2026) and `openai/ten-proofs` (local clone). Paths below are relative to `<clone>/openai_math/` (OM) or `<clone>/openai_ten-proofs/` (TP).

**Limits of this audit.**
- **No Lean was built and Comparator was not run.** Every "formalized" verdict means that a scope document, a Comparator challenge and a solution file exist, and that a text grep found no `sorry`, `axiom` or `native_decide`. It does not mean the proof was checked.
- **Novelty against the literature was spot-checked for only a handful of families.** For the rest, ORIGINAL means "no internal or cross-lab duplicate found, and the main statement has Lean coverage". It does not mean the mathematics is verified or new.
- **Tiers and claim types are heuristic.** The script and its rules are in `<scratch>/scripts/classify.py` (parsing is in `parse.py`).

Deliverables:
- `<workdir>/openai_families.csv`: 382 rows, with all requested columns plus `contents_line` and `overview_line`.
- `<workdir>/openai_families_rows.json`: the same data as JSON.
- `<workdir>/challenge_defs_top.txt`: per-challenge count of custom definitions.

---

## 0. What the collection claims (context)

- **Production.** 764 manuscripts in 382 families come from "an unnamed internal OpenAI model", with about 3 h of ChatGPT Pro compute per result and roughly 4,000 problems posed (OM `README.md:3,44`).
  - Exceptions: the RH zero-free-region work and Hodge for CM abelian varieties. The 11/12 zero-free-region write-up was edited by a human (OM `README.md:46`).
  - OpenAI's own caveats: "Some of the unformalized results could have issues" (`README.md:9`), and the manuscripts are "raw research data" (`README.md:13`).
- **Claimed formal coverage.** "~42% top-line results formalized" (`README.md:21`); `history.md:170` gives "300 / 719".
  - `lean/formalization.yaml` lists 310 `main_results`. Each has a file, a declaration and a Comparator config, and all 310 files and declaration names exist (checked by script).
  - 255 families have a `lean/docs/NNN.md` scope file. 254 are linked from `CONTENTS.md`. `docs/386.md` exists but is not linked from the family 386 header.
- **Size and hygiene of the Lean library.** `lean/OAI` has 256,083 `.lean` files and about 45.5 M lines.
  - Grep of `OAI/` for `sorry`: 7 hits, all in comments or docstrings.
  - `axiom` declarations: 0; the 7 matches are docstring prose.
  - `native_decide`, `ofReduceBool`, `implemented_by`, `@[extern]`: 0.
  - `decide +kernel` appears about 1.31 M times. This is kernel reduction, which is sound and adds no axiom.
  - Every Comparator config permits only `propext`, `Classical.choice` and `Quot.sound`.
- **Statement sourcing.** All 473 top-level challenge files import only Mathlib, with 3 exceptions: `CartierChartCompactnessSupport.lean` and `CharacterVarietiesAllSeamsSupport.lean` import `OAI.*` modules, and the Hodge challenge imports a vendored `HodgeConjecture` library (see §2).
- **Cross-lab statement provenance.** 17 challenge files carry the "Copyright … The Formal Conjectures Authors" header, i.e. statements adapted from Google DeepMind's `formal-conjectures` repository. These include `ExtendedRiemannHypothesis.lean`, `BSD.lean`, `ShaFiniteness.lean`, `ShaAV.lean`, `FCStrongBSD.lean`, `ClassicalABC.lean`, `Beal.lean`, `FermatLastTheorem.lean`, `SmoothPoincare.lean`, `AlgebraicIndependenceEPi.lean`, `Schanuel.lean`, `FourExponentials.lean`, `ZagierMZV.lean` and `HodgeConjectureCMAbelianVarieties/Challenge.lean`.

---

## 1. Family table: aggregate counts

### Classification rules (as implemented)

- **REDUNDANT-internal.** The family is superseded by a stronger claim in the same collection:
  - 003 by 384 (GRH/ERH implies the 7/8 half-plane).
  - 002 by 387 (strong BSD for all abelian varieties over number fields).
  - 107 by 379 (ω = 9/4 exactly).
  - 109 by 379 (integer multiplication exponent 1/2+o(1)).
  - 130 by 379 (finite Fourier log exponent 1/2).
- **REDUNDANT-cross-lab.** 383 and 384. OpenAI's own `history.md:73` notes that on 2026-12-07 Levent Alpöge "had used Claude to obtain results on several of the problems treated here (family 383 and family 384)", five days before OpenAI released them (2026-12-12).
- **GAP-revised.** The family contains a manuscript with a substantive proof repair or a narrowed statement (§4).
- **GAP-unformalized.** No Lean scope document exists.
- **GAP-partial.** A Lean doc exists but does not cover every manuscript in the family, or the doc itself says only a supporting or weaker result is formalized. The second case was found by keyword search and manual reading: 027, 152, 194, 222, 227, 237, 260, 261, 266, 301.
- **GAP-fidelity.** The Lean statement is narrower than the headline, or rests on large bespoke definitions (380, 387). 032 also has a fidelity issue but is already GAP-partial.
- **ORIGINAL.** Everything else: Lean doc coverage of all papers in the family, and no duplicate or revision found.

| Classification | Families |
|---|---|
| ORIGINAL (Lean-covered; novelty not independently verified) | 175 |
| GAP-unformalized | 120 |
| GAP-partial | 69 |
| GAP-revised | 9 |
| GAP-fidelity | 2 |
| REDUNDANT-internal | 5 |
| REDUNDANT-cross-lab | 2 |
| **GAP total** | **200** |
| **REDUNDANT total** | **7** |

Formalization status across all 382 families: yes 182, partial 73, no 127. Families with any Lean coverage: 255 (67%).

By headline tier:

| Tier | n | yes | partial | no | ORIGINAL | GAP | REDUNDANT |
|---|---|---|---|---|---|---|---|
| A (famous or major problem) | 76 | 43 | 14 | 19 | 38 | 34 | 4 |
| B (named conjecture) | 122 | 51 | 18 | 53 | 51 | 71 | 0 |
| C (technical) | 184 | 88 | 41 | 55 | 86 | 95 | 3 |

Claim type (heuristic, with a few manual overrides): proof 166, bound 97, disproof/counterexample 76, algorithm 22, other 21.

### By area

Areas come from the `\cataloguesection` headings in `overview.tex`.

| Area | n | Lean yes | partial | no | % any Lean | ORIGINAL | GAP-unf | GAP-part | GAP-rev | GAP-fid | RED-int | RED-xlab |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Theoretical computer science | 43 | 31 | 7 | 5 | 88% | 28 | 5 | 6 | 0 | 1 | 3 | 0 |
| Number theory | 37 | 19 | 4 | 14 | 62% | 15 | 13 | 3 | 1 | 1 | 2 | 2 |
| Combinatorics | 37 | 28 | 5 | 4 | 89% | 28 | 4 | 5 | 0 | 0 | 0 | 0 |
| Algebraic and complex geometry | 36 | 4 | 5 | 27 | **25%** | 4 | 24 | 5 | 3 | 0 | 0 | 0 |
| Probability and statistical mechanics | 29 | 8 | 11 | 10 | 66% | 8 | 8 | 11 | 2 | 0 | 0 | 0 |
| Differential geometry | 29 | 7 | 8 | 14 | 52% | 7 | 13 | 7 | 2 | 0 | 0 | 0 |
| Mathematical physics | 25 | 10 | 7 | 8 | 68% | 10 | 8 | 7 | 0 | 0 | 0 | 0 |
| Operator algebras | 19 | 11 | 4 | 4 | 79% | 11 | 4 | 4 | 0 | 0 | 0 | 0 |
| Topology | 19 | 3 | 1 | 15 | **21%** | 3 | 15 | 1 | 0 | 0 | 0 | 0 |
| Algebra | 18 | 5 | 5 | 8 | 56% | 5 | 8 | 5 | 0 | 0 | 0 | 0 |
| Real and complex analysis | 16 | 8 | 3 | 5 | 69% | 8 | 5 | 3 | 0 | 0 | 0 | 0 |
| Partial differential equations | 16 | 8 | 3 | 5 | 69% | 8 | 5 | 2 | 1 | 0 | 0 | 0 |
| Convex and metric geometry | 15 | 11 | 2 | 2 | 87% | 11 | 2 | 2 | 0 | 0 | 0 | 0 |
| Group theory | 14 | 9 | 3 | 2 | 86% | 9 | 2 | 3 | 0 | 0 | 0 | 0 |
| Dynamical systems and ergodic theory | 12 | 5 | 4 | 3 | 75% | 5 | 3 | 4 | 0 | 0 | 0 | 0 |
| Functional analysis | 11 | 10 | 0 | 1 | 91% | 10 | 1 | 0 | 0 | 0 | 0 | 0 |
| Mathematical logic | 6 | 5 | 1 | 0 | 100% | 5 | 0 | 1 | 0 | 0 | 0 | 0 |
| **Total** | 382 | 182 | 73 | 127 | 67% | 175 | 120 | 69 | 9 | 2 | 5 | 2 |

Formalization is concentrated in TCS, combinatorics and functional analysis. Algebraic geometry and topology are mostly unformalized:
- Algebraic geometry: 27 of 36 families have no Lean, including the whole Kähler MMP/abundance cluster 033/034/036/056/068.
- Topology: 15 of 19 families have no Lean, including Hilbert–Smith 304, disk embedding 305, Kervaire 309 and cosmetic surgery 306.

### Unformalized tier-A headlines (GAP-unformalized or GAP-revised)

| Family | Claim | Status |
|---|---|---|
| 004 | Hilbert's tenth problem over ℚ | GAP-unformalized |
| 034 | Log abundance for Kähler spaces | revised Oct 7 |
| 040 | Bloch's conjecture for surfaces | GAP-unformalized |
| 074 | Kakeya in dimensions 3 and 4 | GAP-unformalized |
| 077 | Fourier restriction | GAP-unformalized |
| 078 | 3D Bochner–Riesz | GAP-unformalized |
| 138 | Subset Sum in 2^{0.49n} | GAP-unformalized |
| 142 | Deterministic polynomial factorization over F_p | GAP-unformalized |
| 193 | Serre intersection multiplicity | GAP-unformalized |
| 202 | Blockwise Alperin weight | GAP-unformalized |
| 216 | BKT universality | GAP-unformalized |
| 268 | Haldane gap | GAP-unformalized |
| 282 | Scale to conformal symmetry in 4D QFT | GAP-unformalized |
| 285 | Baum–Connes and Kadison–Kaplansky | GAP-unformalized |
| 304 | Hilbert–Smith | GAP-unformalized |
| 305 | Wall's conjecture / disk embedding | GAP-unformalized |
| 338 | Yau's uniformization | GAP-unformalized |
| 340 | Nearby Lagrangian | GAP-unformalized |
| 375 | De Giorgi in dimension 8 | GAP-unformalized |
| 386 | Sym-power RH and general-dimension Tate parts | outside the Lean doc scope (`lean/docs/386.md` Scope) |

### Internal overlaps (CSV column `internal_overlap`)

- **BSD cluster:** 002 ⊂ 386 ⊂ 387. 006 is companion to 002 (`overview.tex:` family 002 text cites "result 006").
- **Zeta zero-free regions:** 003 ⊂ 384.
- **Tensor-geometry cluster (379):**
  - 379 supersedes 107 (107 claims ω ≤ 9/4 and ω < 2.371 "over every fixed field"; 379 claims ω = 9/4 over every field), 109 and 130.
  - 108 (permanent border determinantal complexity Ω(n³)) is related to 379 (permanent circuit lower bounds outside characteristic 2).
  - `history.md:106`: the 379 papers "subsume the results of *VP and VNP are different*" (Nov 23 release).
- **378 vs 379:** both complexity papers. 379's Weak-ETH-conditional result is consistent with 378, because Weak ETH as defined in `ComparatorChallenges/MultitapeWeakETH.lean:173` rules out only 2^{O(v^{1-η})}.
- **Kaplansky and soficity:**
  - 196 (zero divisors) and 197 (direct finiteness) both disprove Kaplansky conjectures.
  - 197 also claims a nonsofic group, which overlaps ten-proofs D.
  - 294 (quasitrace) and 285 (Kadison–Kaplansky).
- **Ramsey and progressions:** 159 (Erdős #3) and 160 (Erdős #138, van der Waerden); 170 and 189 (Ramsey numbers).
- **Distinct distances:** 166 and 167.
- **Other clusters:** Kähler MMP 033/034/036/056/068; 232/233 (Lipschitz heights, Ashkin–Teller); 341/342 (Donaldson); 016/383 (Zilber–Pink); 383/385 (abc and Beal; 385 also reproves FLT, which is Wiles's theorem).
- **104:** quasipolynomial parity games are already known (Calude–Jain–Khoussainov–Li–Stephan 2017, from the auditor's knowledge). The mean-payoff and stochastic parts are the new claim.

### Erdős problems (from `erdos_rows.json`)

openai/math Lean proofs are linked as `formal_proof` in `formal-conjectures` for nine problems. All are still "open (Lean)", meaning not yet read by a human.

| Erdős problem | Family | Subject |
|---|---|---|
| #3 | 159 | reciprocal-sum / AP |
| #138 | 160 | van der Waerden |
| #184 | 181 | Erdős–Gallai cycle decomposition |
| #371 | 012 | largest prime factors |
| #431 | 013 | Ostmann |
| #952 | 028 | Gaussian moat |
| #968 | 026 | prime gaps |
| #970 | 021 | Jacobsthal |
| #1150 | 076 | Littlewood polynomials |

Erdős #935 (Palomar entry) uses OpenAI's Lean proof of abc. Erdős #146, #180 and #183 link ten-proofs.

---

## 2. Statement-fidelity sampling (openai/math)

Columns: what the Comparator challenge actually states, the custom (non-Mathlib) definitions in the challenge file, and a verdict. All solution modules named in the JSON configs exist (checked for the 18 configs below). I did not build or run any of them.

| Family / headline | Challenge (file:line) | What the Lean statement says | Custom defs / trust gap | Verdict |
|---|---|---|---|---|
| 378 ETH is false | `lean/ComparatorChallenges/SubexponentialSAT.lean:194` | ∃ one `PrimitiveMachine` per k ≥ 2 (multi-tape, built on Mathlib `Turing.Tape`/`TM0.Stmt`). On the canonical encoding of any width-k CNF over `Fin n`, it halts with the exact count, with time ≤ C(L+1)^d · 2^{A·n(log log n)²/√log n} and polynomially many visited cells. | Machine model, encoding and runtime function defined in-file (~25 defs). Transparent and standard multitape model; n is unary in the input. | **Faithful.** Implies 3-SAT in 2^{o(n)}, i.e. ETH false. The time bound is slightly weaker than the paper's; the doc notes this. |
| 103 L = RL = BPL | `LogspaceEquality.lean:136` | Custom machine: q states, w binary work tapes, h two-way input heads, one fresh coin per step. L/RL/BPL with log-space bound c·⌈log₂(n+2)⌉ on visited work cells. RL/BPL halt on all coins within a polynomial clock; one-sided ½, two-sided ⅔/⅓. | All class definitions are bespoke (~20 defs). Multi-head input does not exceed L. | **Faithful** to the standard definitions. |
| 102 UGC | `UniqueGamesTheorem.lean:231` | For 0 < ε, δ < ½: a Mathlib `Turing.TM2ComputableInPolyTime` reduction from encoded 3SAT to F₂ˢ-translation unique games on simple bipartite graphs, with completeness ≥ 1−ε and soundness ≤ δ. | Bespoke UG and 3SAT encodings; polytime uses Mathlib. | **Faithful, and stronger than UGC** (affine/translation constraints). |
| 107 / 379 ω = 9/4 | `MatrixExponent.lean:107` (square), `:117` (dual α = 1/2), `:128` (rectangular formula) | `formalOmega F 1 1 1 = 9/4` for every field F. Cost model: division-free straight-line programs with + − × gates each costing 1 and free constants; correctness as formal `MvPolynomial` identities; ω is the sInf of admissible exponents. | Straight-line program model defined in-file (~15 defs). | **Faithful** to the algebraic exponent ω. It claims both ω ≤ 9/4 (beating the best published bound of about 2.371, auditor knowledge) and **ω ≥ 9/4, a lower bound > 2**. This is extraordinary and needs independent checking. |
| 032 Hodge, CM abelian varieties | `HodgeConjectureCMAbelianVarieties/Challenge.lean:38`, `CM.lean:41` | X over Spec ℂ, integral, smooth, projective, group object, with `HasComplexMultiplication`: H¹(X;ℚ) ≅ ∏ Kᵢ with Kᵢ CM fields acting diagonally and preserving F¹. Then Hdg^p(X;ℚ) ≤ span of algebraic cycle classes. | **Largest trust gap.** The statement depends on a vendored 257-file, ~52k-line `HodgeConjecture` library (adapted from Paul-Lez/HodgeConjecture and sphere-six-complex; see `NOTICE`) defining singular and de Rham cohomology, the Hodge filtration and cycle classes, none from Mathlib. The CM definition is the challenge's own. History records a "Formalization Fix" for diverging namespaces (`history.md:121-123`). | **Plausible but unverifiable without auditing 52k lines of definitions.** Family is GAP-partial. |
| 384 RH / GRH / ERH | `ExtendedRiemannHypothesis.lean:58`, `:110` | `theorem riemannHypothesis : RiemannHypothesis` uses **Mathlib's own `RiemannHypothesis`**. GRH for primitive Dirichlet characters uses Mathlib `LFunction`. ERH quantifies over all holomorphic continuations of `NumberField.dedekindZeta`. | Only `trivialZeros` and `IsDedekindZeta`, both small and correct. Adapted from formal-conjectures. | **Highest-fidelity statement in the collection.** If Comparator accepts the solution `OAI.NumberTheory.ExtendedRiemannHypothesis.FormalConjectures` (`OAI/NumberTheory/ExtendedRiemannHypothesis/FormalConjectures.lean`, 266 lines, which imports a large development), RH is proved in Lean. **Not rebuilt here.** Also REDUNDANT-cross-lab (Alpöge/Claude, `history.md:73`). |
| 386 BSD rank, E/ℚ | `BSD.lean:56` | ∃ L meromorphic on ℂ that agrees with Mathlib `E.LSeries` on Re s > 3/2, with `meromorphicOrderAt L 1 = Module.finrank ℤ E.Point`. | 1 small def; formal-conjectures statement. | **Faithful** to weak BSD. |
| 387 strong BSD, A/K | `NumberFieldBSD.lean:626` (`IsHasseWeilLFunction` at `:619`) | `Points` is a functor-of-points model of an abelian variety, with bespoke Tate module, Euler factors, Sha, Néron models, periods, heights and `Arithmetic.B`. Claims finite generation, finite Sha, existence of L analytic at 1, `analyticOrderAt L 1 = rank` and leading coefficient = c. | **~95 bespoke defs over 636 lines.** Correctness of the BSD constant depends entirely on these definitions. The L-function condition only requires analyticity near Re s > 1 and at s = 1 (adequate for order and leading term). | **GAP-fidelity (trust gap).** Not checked line by line. |
| 196 Kaplansky zero divisors | `TorsionFreeZeroDivisors.lean:35` | ∃ finitely presented, torsion-free G with a finite 2-dimensional CW K(G,1) and nonzero α, β ∈ F₂[G] with αβ = 0. | Small (torsion-free, classifying space via Mathlib CW complexes). | **Faithful.** |
| 197 Kaplansky direct finiteness | `KaplanskyDirectFiniteness.lean:12`, `KaplanskyFinitelyPresented.lean:7`, `OddKaplansky.lean` | Finite K of characteristic 2 and finitely generated G with ab = 1, ba ≠ 1. The finitely presented version **has an element of odd prime order**. | None significant. | **Fidelity gap.** The headline says "torsion-free … nonsofic" (CONTENTS family 197), but the Lean statements contain torsion and omit nonsoficity (`lean/docs/197.md` admits "nonsofic is outside these statements"). |
| 248 Thompson's F nonamenable | `ThompsonNonamenability.lean:78` | F is the dyadic PL increasing homeomorphisms of [0,1] (slopes 2^k, dyadic knots). Claims a group structure with multiplication = composition, and no positive normalized left-invariant mean on ℓ^∞(F). | About 8 in-file defs, all standard. | **Faithful.** |
| 156 Borsuk fails in dim 9 | `BorsukNine.lean:25` | The set of rank-one projectors uu^T (unit u in ℝ⁴) under the Frobenius metric is compact, lies in trace-one symmetric matrices (a 9-dim affine space), has diameter √2, and cannot be covered by 10 sets of smaller diameter. | Small. | **Faithful.** The conjecture has been known false since 1993; the new claim is dimension 9 (the record low dimension in the auditor's knowledge was 64). |
| 158 Hadwiger–Nelson ≥ 6 | `EuclideanFiveColor.lean:10` | No map ℂ → Fin 5 separates all unit-distance pairs. | None. | **Faithful** (arbitrary colorings). |
| 159 Erdős #3 | `ErdosReciprocal.lean:31` | Every A ⊆ ℕ with non-summable Σ 1/n contains k-APs with d > 0 for every k. | 3 tiny defs. | **Faithful.** The quantitative Szemerédi bound is not formalized (doc). |
| 380 LP / Smale 9 | `LinearProgramming.lean:167` (feasibility), `:170` (optimization) | A fixed RAM program over **ℚ**: field ops, comparisons, address registers. Step count is poly(m+d), with polynomially bounded bit size of stored rationals. | Bespoke RAM (~25 defs). | **GAP-fidelity.** The overview says "arbitrary real coefficients, answering Smale's ninth problem" (`overview.tex:380`), but Lean covers rational inputs only. The doc's Scope says "Rational linear programming". |
| 381 smooth 4D Poincaré false | `SmoothPoincare.lean:42` | `¬ SmoothConjectureFor 4`: some smooth 4-manifold homotopy equivalent to S⁴ is not diffeomorphic to it. | Adapted from Mathlib's `PoincareConjecture` file and formal-conjectures. | **Faithful.** The Lean proof differs from the papers (doc 381). |
| 382 e, π algebraically independent | `AlgebraicIndependenceEPi.lean:31` | Mathlib `AlgebraicIndependent ℚ ![e, π]`. | None. | **Faithful.** |
| 383 abc | `ClassicalABC.lean:46` | Finiteness of coprime triples with rad(abc)^{1+ε} < c, plus K_ε and quality variants. | `radical`, `quality`. | **Faithful.** Also REDUNDANT-cross-lab. |
| 385 Beal | `Beal.lean:26` | A^x + B^y = C^z with x, y, z > 2 and A, B, C ≠ 0 implies gcd > 1. | None. | **Faithful.** The Lean proof differs from the paper (doc 385). |
| 266 N(6) = 3 MUBs | `lean/docs/266.md` Scope | Lean proves only **≤ 5** MUBs in ℂ⁶ plus a cancellation lemma. | — | **Headline not formalized.** It rests on a binary64 C++ computation (history Oct 26). |

### Overall pattern

- **Mathlib-only definitions.** Number-theory headlines (384, 386, 382, 383, 385) and topology/geometry/combinatorics headlines (381, 158, 156, 159, 196, 248) use Mathlib or formal-conjectures definitions: high fidelity.
- **Bespoke definitions.** Complexity results (378, 103, 102, 107/379, 380) define their own models of computation in-file. They are readable and look standard, but each needs a reviewer to check the machine model and the encoding.
- **Main trust gaps:** 032 (52k-line vendored statement library), 387 (~95 bespoke arithmetic-geometry defs), 380 (ℚ vs ℝ), and 197 and 266 (headline stronger than the Lean statement).
- **Definition count per challenge file** (`challenge_defs_top.txt`, 476 files):

  | Custom defs | Files |
  |---|---|
  | 0 | 28 |
  | 1–5 | 91 |
  | 6–20 | 220 |
  | 21–100 | 125 |
  | > 100 | 12 |

  The files with more than 100 defs include EditApproximation (1140 defs, 19k lines), SnakyCertificate (668), ThorpRouting (330), CKSBondiPenrose (225), NavierStokesVelocity (189), CoarseAssembly (187), EffectiveZilberPink (152), EffectiveVojta (138), ThomasonModelStructures (104) and CharacterCriterion (103). These are the least auditable statements.

---

## 3. ten-proofs (TP): fidelity of the 10 challenge sets

**Hygiene.** `formalization.yaml` reports sorry_count 0 and axioms propext/choice/Quot.sound. A grep of the 10 solution files (about 548k lines) found no `sorry`, `axiom` or `native_decide`. All 12 configs set `enable_nanoda: true`. H_GapCVP additionally pins 4 `definition_names`.

| # | Challenge | Lean statement | Custom defs | Verdict | Overlap with openai/math |
|---|---|---|---|---|---|
| 1 | `A_SpherePacking.lean:166` | Sphere packing constant ≤ (√(e/2π) + o(1))^d = 2^{−(0.6044…+o(1))d}. Also the exact asymptotics of the Cohn–Elkies LP value. | Schwartz-function LP and a `SpherePacking` structure (from the Sphere-Packing-Lean project). | Faithful. Improves Kabatiansky–Levenshtein (0.599). | none |
| 2 | `B_BinaryCodes.lean:173`, `B_SphericalCodes.lean:266,275` | Binary code rate < MRRW second bound for all 0 < δ < ½. Strict spherical-code hierarchy. Kissing number ≤ 2^{0.39661n} eventually. | Bespoke rate functionals. The kissing bound uses `(kissingNumber n).toNat`, which would be vacuous if the number were ∞; it is finite, so this is harmless. | Faithful. | none |
| 3 | `C_PermanentFormulaLowerBound.lean:82` | Every division-free formula over ℂ for perm_n (n ≥ 32) has ≥ n⁴/(128 log₂ n) variable leaves. With division: n⁴/(192 log₂ n). | Formula syntax only. | Faithful. | 108 (border determinantal Ω(n³)) and 379 (circuit lower bounds): different complexity measures. |
| 4 | `D_NonSoficGroup.lean:30` | ∃ finitely presented G, ¬Sofic G, with the standard Hamming-approximation definition. | ~4 defs. | Faithful. Resolves the soficity question. | **197** also claims a nonsofic group (not in its Lean statement). |
| 5 | `E_ConnesRigidity.lean:199` | ∃ finitely generated, ICC, property (T) Γ ≇ Λ with normal trace-preserving *-isomorphic group von Neumann algebras. Also an infinite family. | Property (T), group vN algebra and normality defined from scratch (~20 defs). | Faithful but definition-heavy. | 286 (lattice vN rigidity) is the same topic; no claim conflict found. |
| 6 | `F_EhrhartVolumeInequality.lean:65` | A convex body with centroid 0 as its only interior lattice point has vol ≤ (n+1)^n/n!, and this is sharp. | ~8 defs. | Faithful. | none |
| 7 | `G_QuantumParallelRepetition.lean:112` | ∃ universal c: ω*(G^n) ≤ exp(−c(1−v)^13 n / ((1−v) + log(\|A\|\|B\|)·…)), with ω* the sup over finite-dimensional tensor strategies. | Game, density matrix, POVM, strategy. | Faithful (finite-dimensional entangled value). | **277** (threshold repetition, same δ^13/log(\|A\|\|B\|) shape per `lean/docs/277.md`). Strongly overlapping and likely the same method. |
| 8 | `H_GapCVP.lean:153` | GapCVP with gap n^{1/400} is NP-hard under Mathlib `TM2ComputableInPolyTime` reductions. Also nearest codeword, syndrome decoding and ℓ_p. | Encoding defs. The promise problem's `disjoint := by sorry` sits inside a challenge def (`:133`); it is pinned via `definition_names` and must be proved by the solution. | Faithful. | none |
| 9 | `I_MulticolorTriangleRamsey.lean:18` | R(3;k)^{1/k} → ∞ (Erdős #183). Explicit lower bound ((k^{1/3}/log k)/(6e^{38}))^k. log R = Θ(k log k). | `TriangleFree`, `triangleRamseyNumber`. | Faithful. | 170/189/160 (different Ramsey and van der Waerden numbers): related, not duplicate. |
| 10 | `J_CompactnessConjecture.lean:46`, `J_TwoDegenerateGraphs.lean:43` | ¬Erdős–Simonovits compactness (#180); ¬degeneracy conjecture (#146) via a 2-degenerate bipartite H with ex(n,H) ≥ c·n^{3/2+ε}. | Family-extremal defs. | Faithful. | none |

---

## 4. history.md: withdrawals and corrections (confirmed GAPs)

**Withdrawn, Oct 6–7, 2026** (`history.md:146-154`; withdrawal READMEs in `preprints/<dir>/README.md`):
1. *Algebraicity of Weil classes on split abelian eightfolds* (Sep 18).
   - Error: a sign error in the stabilization-trace argument. The count becomes I_new = −2m ≠ 0, so the Eliashberg–Murphy cancellation hypothesis fails (`preprints/Algebraicity-of-Weil-classes-on-split-abelian-eightfolds-September-18-2026/README.md`).
2. *Algebraicity of Kuga–Satake Correspondences for K3 Surfaces* (Oct 3). Depends on paper 1.
3. *The rational Hodge conjecture for products of K3 surfaces* (Oct 4). Depends on paper 1.

All three notices say "does not assert that the mathematical statement is false". The papers were removed from `CONTENTS.md` and have no family number. By topic they belong to the Hodge cluster around family 032; the related surviving Kuga–Satake papers sit in family 032 (`CONTENTS.md:771,798`). That assignment is the auditor's inference.

**Revised Oct 7: 14 manuscripts** (`history.md:156-166`). Matched one-to-one to the `## Version note` sections of the preprint READMEs:
- **Lipschitz heights and Ashkin–Teller (4 manuscripts):**
  - Family 232 (3 papers): annulus circuit proof supplied; boundary-attachment, landing-comparison and multiscale arguments repaired.
  - Family 233: transmission and boundary-collar arguments corrected; excursion convergence replaced by a signed-loop-soup/GMC argument.
- **Kähler MMP and abundance (6 manuscripts):**
  - Family 034 (2 papers): base-presentation and multiplier-ideal arguments supplied; remaining Iitaka-subadditivity and effective-abundance hypotheses made explicit. The family title is itself conditional ("under logarithmic Iitaka subadditivity").
  - Family 036: inputs made explicit.
  - Family 056 (3 papers): contraction induction revised; inputs clarified.
- **Family 342 (*Taming implies compatibility*):** a **corrected statement**. The cone-sum equality is restricted to h_J⁻ = b₂⁺ − 1, and a strict-inclusion example on T⁴ is added.
- **Family 341 (hypersymplectic):** criterion clarified; citation removed.
- **Family 376 (*Incompressible Box Transport*):** torus-projection and common-clock estimates revised.
- **Family 002 (*Exact BSD from low Selmer corank*):** an obsolete citation removed. Not a mathematical gap.
- A further 13 manuscripts got citation-only updates (families 001, 002, 004, 006, 010, 019, 032).

**Corrected Dec 25** (`history.md:20-22`): family 386, *Finiteness of Tate–Shafarevich groups…*, Proposition 18.3 (p. 479). One sentence on the generator count was corrected; the theorem statement is unchanged.

**Other history items:**
- Oct 29 Lean fix to the 032 Comparator namespaces (`history.md:121-123`).
- Oct 26 "Some Comparator configurations were fixed".
- 378 was released early at the request of an Impagliazzo–Paturi–Williams working group (`history.md:132`).
- VP ≠ VNP (Nov 23) was subsumed by 379 (`history.md:106`).

**GAP-revised families (9):** 034, 036, 056, 232, 233, 341, 342, 376, 386. None except 386 has Lean coverage, so none of the 13 repaired proofs from Oct 7 (families 034, 036, 056, 232, 233, 341, 342, 376) is machine-checked. 386 is classified GAP-revised only because of the minor Dec 25 correction, and its rank statement is formalized.

---

## 5. Key conclusions

1. **Most families have some Lean coverage, but only about half are fully covered.** 255 of 382 families (67%) have some Lean coverage, while 200 of 382 are GAPs under the audit's definition. The repository's own "~42% top-line results formalized" figure is consistent with this.
   - Paper-level coverage overstates headline coverage. Several "formalized" families formalize only supporting lemmas: 027, 152, 194, 222, 227, 237, 260, 261, 266, 301.
   - In 197 the Lean statement is weaker than the headline.
2. **For the headline results, the trust question is definitions plus build, not cheating.** No `sorry`, `axiom` or `native_decide` was found in a 45M-line library, Comparator permits only the 3 standard axioms, and most headline challenge statements are short and Mathlib-based (RH uses Mathlib's `RiemannHypothesis` directly). The real exposure is:
   - bespoke definitions (032, 387, and the complexity models);
   - nobody outside OpenAI having independently rebuilt the proofs. I could not rebuild here either.
3. **Formalization coverage is uneven by area.** Algebraic geometry (25%) and topology (21%) are largely unformalized, and the Oct 7 repairs (all in geometry and probability) are unverified.
4. **Cross-lab overlap:**
   - 383 and 384 were concurrently attacked by Claude (Alpöge), per OpenAI's own note.
   - Statements for 17 headline challenges come from DeepMind's `formal-conjectures`.
   - ten-proofs G overlaps strongly with family 277, and ten-proofs D's nonsofic group duplicates a claim of 197.
   - Erdős #3, #138, #184, #371, #431, #952, #968, #970 and #1150 have openai/math Lean proofs linked in formal-conjectures but are not yet human-read.
5. **Extraordinary claims needing independent checking first:** 384 (RH), 386/387 (BSD), 383 (abc), 385 (Beal), 378 (ETH false), 379 (ω = 9/4 including the lower bound, VP ≠ VNP), 102 (UGC), 103 (L = RL = BPL), 381 (exotic S⁴), 382 (Schanuel), 248 (F nonamenable), 196/197 (Kaplansky). Their Lean statements are mostly faithful, so a successful independent Comparator run would be decisive for the formalized parts.
