# Anthropic's published machine-checked mathematics — audit

Scope: `anthropics/formal-math` (6 projects) + `anthropics/fermats-last-theorem`, compared against
`openai/math` (382 families) and `openai/ten-proofs`.

Paths below are relative to `<clone>/`.

**What I did and did not verify.** All `sorry`/`axiom`/`native_decide`/`implemented_by`/`extern`/`unsafe`/
`partial def` counts below are my own `grep` over the checked-out trees. I did **not** build any Lean project
(explicitly out of scope), did not run Comparator or nanoda, and did not verify any mathematical content of
the papers. So every "proved" below means "the repository contains Lean text that, if it compiles with the
declared pins, proves this", not "I saw the kernel accept it". Where I say a statement is faithful, that is my
reading of the Lean source, not a machine check.

---

## 0. Summary classification table

| Project | Headline | Math author | Lean hygiene | Classification |
|---|---|---|---|---|
| `zeta23` | ≥2/3 of ζ zeros simple & on the line; ≥5/6 distinct; same for Dirichlet L | **Alpöge–Furman** (human, arXiv:2608.13637) | clean | **REDUNDANT** as discovery (not Claude's math; Thm A also subsumed by OpenAI's claimed RH, family 384) + **ORIGINAL** as formalization artifact (B, C, D not implied by RH) |
| `3sum-apsp` | 3SUM in O(n^1.9992), APSP/(min,+) in O(n^2.99942) on a word RAM | **Alman–Vassilevska Williams** (human, arXiv:2610.06783) | clean | **REDUNDANT** as discovery; **ORIGINAL** formalization; **GAP** for the paper items explicitly not proved (real-RAM/Las-Vegas results, Thm 33, §5.1) |
| `eth` | ETH is false: #k-SAT in 2^{O(min{km/√log m, k²n log log n/√log n})} | **Claude** (Oct 16, 2026) | clean | **REDUNDANT (concurrent duplicate)** — OpenAI family 378 claims the same refutation, released Oct 25–26 2026; Anthropic's own paper says so. Also **ORIGINAL** in method and strictly more faithful in statement (it formalizes "ETH is false" itself) |
| `vp-vnp` | VP ≠ VNP over every field; HC/perm need > m^{c(log m)^{1/3}} gates | **Claude** | clean | **REDUNDANT** — OpenAI family 379 formalizes a *stronger* statement (VF⊊VBP⊊VP⊊VNP) and claims a *stronger* bound; **ORIGINAL** in that the explicit quasi-polynomial bound is formalized here and not there. Striking method convergence (both use "prices" on tensors) |
| `lattices` | Quasi-poly quantum algorithms for integral/module lattices; new worst-case→average-case reductions | **Claude** | 10 `unsafe` / 4 `implemented_by` / 290 `partial def`, all in meta/extraction code, none in the proof cone | **ORIGINAL** (no OpenAI counterpart found); **GAP** in the ML-KEM/ML-DSA framing (thresholds n ≥ 2^29, not n = 256) and in items listed in `docs/departures.md` |
| `isp-hilbert-spaces` | A bounded operator on ℓ² with no non-trivial closed invariant subspace | **Claude** | clean | **ORIGINAL** and, if correct, **strictly stronger** than OpenAI family 293 (invariant vs *hyper*invariant). The single highest-value item in the set |
| `fermats-last-theorem` | FLT, full machine-checked proof | Frey/Serre/Ribet/Wiles/Taylor–Wiles + ICL-FLT + flt-regular Lean, assembled by AI agents | 1 `sorry` (the Comparator challenge, by design); 0 axioms, 0 `native_decide`/`unsafe`/`partial def`/`#eval` across 60,478 files | **REDUNDANT** as mathematics (classical); **ORIGINAL** as the first complete machine-checked FLT; **GAP** in the strength of the named classical ingredients (see §7) |

---

## 1. `zeta23`

### 1.1 Claim and authorship

Trusted statement surface: `anthropics_formal-math/zeta23/Challenge.lean` (231 lines, imports Mathlib only;
definition layer inlined from `ChallengeDeps.lean`). 17 theorems. Key one:

```lean
-- Challenge.lean:142
theorem two_thirds_simple_on_critical_line :
    ∀ ε > 0, ∃ T₀ : ℝ, ∀ T ≥ T₀, (2 / 3 - ε) * (Ncount T (2 * T) : ℝ) ≤ N0simple T (2 * T)
```
with (`Challenge.lean:68,76,80`)
`Ncount T₁ T₂ := ∑ᶠ ρ ∈ zerosIn T₁ T₂, zeroMult ρ`, `N0star := (zerosIn ∩ {re = 1/2}).ncard`,
`N0simple := (zerosIn ∩ {re = 1/2} ∩ {zeroMult = 1}).ncard`, all built from Mathlib's `riemannZeta`
and `analyticOrderAt`. Also `five_sixths_distinct` (`Challenge.lean:152`), the Montgomery–Taylor-window
forms with `cMT` (`Challenge.lean:119,163–186`) and six Dirichlet analogues (`Challenge.lean:191–230`).

**Math authored by humans**: Levent Alpöge and Ralph Furman (arXiv:2608.13637). The README is explicit:
"all Lean code in this repository … was written by Claude (Anthropic); the paper's authors … wrote the
mathematics being formalized, directed the formalization and reviewed its outputs, and wrote no Lean by hand"
(`zeta23/README.md`, "Provenance and attribution"). `formalization.yaml:166–173` records Ralph Furman as having
read `Challenge.lean` and confirmed it matches the paper.

### 1.2 Method

No paper PDF ships with this project, so the method description comes from the README's module map. §3 of the
paper is a linear-algebra core: Sylvester's law of inertia, von Neumann's trace inequality, and a **rank–trace
inequality** ("Lemma R") that converts a mollified second-moment certificate into a lower bound on the number of
*distinct* and *simple* zeros, rather than the classical Cauchy–Schwarz count. Applying it with parameter
c = 2 yields the simplicity constant and with c = 3 the distinctness constant 5/6; the Cauchy–Schwarz forms it
replaces give only 1/2 and 3/4 (`zeta23/README.md`, "What is proved"). The analytic inputs — Weil's explicit
formula, Riemann–von Mangoldt, Γ′/Γ on vertical lines, Chebyshev–Mertens, the Montgomery–Vaughan generalized
Hilbert inequality — are all reproved in the repository. **Key new idea: the rank–trace certificate**, which the
repository also proves *tight* (`Zeta23.ZeroSide.TightMult.lemmaR_tight`, `Zeta23/ZeroSide/TightMult.lean`).

### 1.3 Lean status (measured)

- Lean `v4.33.0-rc2`; Mathlib `51e6992efd06126df61a496bebf8f49482a4e129` (tag v4.33.0-rc2).
- 326 `.lean` files, 103,032 lines (102,542 outside challenge files).
- `sorry` outside challenge files: **0 real occurrences** (4 grep hits, all in prose comments:
  `Zeta23/FromPNTPlus/Mertens.lean:31,32`, `Zeta23/FromPNTPlus/StrongPNTPrefix.lean:4`,
  `scripts/PrintAxioms.lean:10`).
- `axiom ` outside challenge files: **0 real** (4 hits: two are documentation, two are
  `Zeta23/FromPNTPlus/Tactic/AdditiveCombination.lean:183–184` — `axiom qc : ℚ`, `axiom hqc : qc = 2*qc`
  **inside a docstring code block** demonstrating the tactic, verified by reading lines 175–195; they are not
  declarations in the proof cone).
- `native_decide`: 0 (1 hit is the comment at `Zeta23/PairCeiling/NumericCert.lean:23` saying *no*
  `native_decide` is used). `implemented_by`/`unsafe`: 0. `extern`: 0 real (1 doc hit). `partial def`: 1, in a
  tactic elaborator (`FromPNTPlus/Tactic/AdditiveCombination.lean:65`) — meta code, not in any proof term.
- No DEVIATIONS file; divergences are listed in `formalization.yaml:153–164` and README "Reading notes".

### 1.4 Statement-fidelity risks

1. **`Ncount` uses `∑ᶠ`** (`Challenge.lean:68`). Mathlib's `finsum` of a function with infinite support is `0`.
   If the zero set in a window were infinite, `Ncount = 0` and every headline inequality would become
   `0 ≤ (a cardinal)`, i.e. vacuous. The repository is candid about this ("that the window contains finitely many
   zeros is proved on the solution side, not assumed", `ChallengeDeps.lean:52–53`). Since finiteness is a true
   classical fact, this is not a real weakness, but the *trusted file alone* does not exclude the degenerate
   reading — a reader must either know the classical fact or trust the untrusted side. Same remark for `ncard`,
   but there it goes the safe way (an infinite set gives `ncard = 0`, making the claim harder).
2. **Directions are the strong ones.** Left-hand sides count *with* multiplicity, right-hand sides count
   *distinct* points. Correct and non-trivial.
3. **`zeroMult` via `analyticOrderAt … |>.toNat`** maps `⊤ ↦ 0`, so "ζ identically zero near ρ" and "ρ not a
   zero" both give 0. Harmless here; noted in the docstring.
4. **Windows are `T₁ < Im ρ ≤ T₂` with positive ordinates only**, as in the paper (not `|Im ρ|`).
5. **ε-form of liminf** is correct and in fact slightly stronger than liminf (uniform `T₀`).
6. Theorem C's constant 5/6 is derived by a different route than the paper's text (c = 3 rank–trace vs the
   paper's Prop 4.5(iii) with c = 2) — a proof-route, not statement, difference.
7. The `PairCeiling` ("bandwidth-one ceiling") results carry a **displayed hypothesis `EnclOK`**: 256 integer
   enclosures of a form factor obtained *outside Lean* by interval arithmetic from a certificate that is only
   "available from the authors" (`README.md`, bullet 2 of "Also included"). These are not in any Comparator
   configuration. This is a genuine **GAP**, but it concerns only the optimality remark, not Theorems A–E.

### 1.5 Overlap with OpenAI

- **Family 384** (`openai_math/lean/ComparatorChallenges/ExtendedRiemannHypothesis.lean:58`) states
  `theorem riemannHypothesis : RiemannHypothesis` (Mathlib's `RiemannHypothesis`) and, at lines 81–85,
  GRH for primitive Dirichlet characters. If that is sound, it **strictly subsumes** zeta23's Theorem A
  (2/3 on the line) and the Dirichlet analogue of A: RH gives 100 %.
- RH does **not** imply simplicity or distinctness, so zeta23 Theorems B (2/3 simple), C (5/6 distinct), D and
  their Dirichlet forms are **not** subsumed by OpenAI 384.
- **Family 003** (zero-free half-plane Re s > 7/8, `QuasiRiemannHypothesis.lean`) is strictly weaker than both.
- No OpenAI family found claiming a proportion of *simple* zeta zeros. The two labs' claims are logically
  consistent (no contradiction detected).

### 1.6 Classification

**REDUNDANT** as a discovery (the mathematics is Alpöge–Furman's, and the on-the-line half is subsumed by
OpenAI's claimed RH) **+ ORIGINAL** as formal artifact: the simplicity/distinctness constants have no
counterpart in `openai_math`, and the analytic inputs (Weil explicit formula, Montgomery–Vaughan) are
first-of-kind Mathlib-level developments. **Minor GAP**: the `PairCeiling` optimality theorems depend on an
unpublished numerical certificate.

---

## 2. `3sum-apsp`

### 2.1 Claim and authorship

Trusted statement surface: `anthropics_formal-math/3sum-apsp/EndStatement.lean` — 139 lines, **imports nothing
at all** (not even Mathlib). Five claims. The 3SUM one:

```lean
-- EndStatement.lean:89
def ThreeSum : Problem where
  Instance n := Fin n → Int
  input x := List.ofFn x
  yes x := ∃ i j k, i ≠ j ∧ j ≠ k ∧ i ≠ k ∧ x i + x j + x k = 0
-- EndStatement.lean:95
def Theorem_22_3SUM : Prop := ThreeSum.SolvedInTime 1.9992
```
and (`EndStatement.lean:67`)
```lean
def Problem.SolvedInTime (Q : Problem) (r : Rat) : Prop :=
  ∀ κ : Nat, ∃ (P : List Instr) (b : Nat) (T : Nat → Nat), BigO T r ∧
    ∀ (n : Nat) (x : Q.Instance n), (∀ a ∈ Q.input x, a.natAbs ≤ n ^ κ) → ∀ W ≥ b * (Nat.log2 n + 1),
      Q.SolvedBy x P W (T n)
```
Also `Theorem_19` (Exact Triangle, O(n^{3−0.0017}), line 85), `Theorem_22_MinPlus` (2.99942, line 106),
`Theorem_22_APSP` (line 125), `Corollary_39_ZeroWeight` (line 136).

**Math authored by humans**: Josh Alman and Virginia Vassilevska Williams, arXiv:2610.06783v1
(`3sum-apsp/README.md`, first line). No paper PDF in the repository.

### 2.2 Method

From the README and `docs/`: the paper reduces 3SUM, (min,+)-product and APSP to **Exact Triangle in sparse
lopsided graphs**, and attacks that with a data structure (Theorems 5 and 30, Corollary 26) built on an
encoding of strings as base-b numbers with slice-as-segment layout; the key new idea is the *lopsided sparse
triangle* machinery that lets one amortise a small polynomial saving (ε_T = 0.0017) across all three problems.
The formalization adds a layer the paper does not have: a small imperative language and a verified **compiler**
down to the word RAM (`docs/MACHINE.md`, Parts 2–3), so that "exists a program" claims are discharged
constructively rather than by appeal to standard simulation.

### 2.3 Lean status (measured)

- Lean `v4.33.1`; Mathlib `v4.33.1` (`0df444a360eaa60ab8c11dca51a86af692955474`).
- 434 `.lean` files, 102,310 lines (101,962 outside `Challenge/`).
- `sorry` outside `Challenge/`: **0**. `axiom ` outside `Challenge/`: **0 real** (1 hit is prose in
  `scripts/PrintAxioms.lean:9`). `native_decide`, `implemented_by`, `extern`, `unsafe`, `partial def`: **0**.
- 137 `sorry` hits inside `Challenge/` — by design (one per compared statement, plus the two topic files).
- No DEVIATIONS file; departures are in `README.md` ("What is not proved") and `docs/REMARKS.md`, and NOTE
  paragraphs inside `PaperStatements.lean`.

### 2.4 Statement-fidelity: is the machine reasonable?

Checked `EndStatement.lean:16–70` line by line. The machine is a **word RAM with 9 instruction kinds**
(`one`, `add`, `sub`, `mul`, `load`, `store`, `bltz`, `accept`, `reject`), words of `W` bits, memory indexed by
`Int`, indirect addressing through `load`/`store`, conditional branch on a negative word, and **no division, no
shift, no bitwise operation, and no constant except 1** (`EndStatement.lean:15`). That is *weaker* than the
textbook word RAM in operations, so the upper bounds are *stronger* than advertised, not weaker.

The model is generous in four ways that the repository itself lists (`docs/MACHINE.md:61–74`): (3) the whole
memory is zero-initialised and space is not charged, so a directly-addressed table is free to set up; (4) cells
named in the program text need not be word-addressable; (5) the word-size slope `b` is chosen after κ;
(6) "the inputs of phases and the queries arrive at no cost". (3) and (6) are the ones a skeptic should weigh:
free zero-initialised memory removes the usual constant-factor lazy-initialisation cost, and free query arrival
matters for the data-structure statements. The README argues none changes an exponent; I did not verify that.

Other checks:
- `BigO T r := ∃ K, ∀ n ≥ 2, T n ^ r.den ≤ K * n ^ r.num.toNat` (`EndStatement.lean:50`) correctly encodes
  `T(n) = O(n^r)` for rational `r` without real exponentiation. For r = 1.9992 = 2499/1250 it reads
  `T(n)^1250 ≤ K n^2499`. Sound.
- Correctness is demanded on **every** instance of **every** size with entries bounded by `n^κ`, and at
  **every** word size `W ≥ b(⌊log₂ n⌋+1)` — uniform, not just at one convenient `W`. Good.
- `Problem.SolvedBy` (line 61) requires the machine to *halt* within `t` steps with the right verdict and the
  output in the cells immediately after the input. For APSP the promise (no negative cycle) is carried in the
  instance subtype (line 117), matching the paper.
- The repository proves three "the definition cannot be met for free" lemmas, including
  `not_endStatement_solvedInTime_threeSum` (no `r < 1` works, because the input cannot even be read)
  — a sanity check against a vacuous model (`docs/MACHINE.md:205–207`).
- **Not vacuous, not weaker than advertised.** My judgement: `EndStatement.lean` is the most carefully
  engineered trusted statement file of the seven projects.

### 2.5 What is not proved (explicit GAPs)

From `README.md`, "What is not proved": the real-input and Las-Vegas results (Theorem 35, half of Theorem 2,
Corollary 38, Lemma 37) have **no running-time statement for any machine**; Theorem 33 is **assumed as a
hypothesis**; exponents of matrix multiplication (ω, α, μ) are **not defined**, so Corollary 40 is stated for
arbitrary reals subject only to named lower bounds; the hardness hypotheses the paper "refutes" are not defined
at all, only running times are stated; Theorems 17 and 21 have no program-level statement; three "conditional
lemmas" are implications between running-time claims for an arbitrary meaning of "solved in time T" and are not
compared by Comparator. Also: constants are unoptimised and for Theorem 22 **no explicit constant exists**; the
programs of Corollaries 31/32 contain numerals "proved to exist but not computed", so their text length,
constant C and word-size slope are known only to exist (`docs/MACHINE.md:406–414`).

### 2.6 Overlap with OpenAI

No OpenAI family claiming subquadratic 3SUM or subcubic APSP was found in `CONTENTS.md`. Adjacent-but-different:
OpenAI family 379's "matrix multiplication exponent is 9/4" would interact with the ω-dependent parts of the
Alman–VW paper, but those are exactly the parts Anthropic did **not** formalize. No overlap, no contradiction.

### 2.7 Classification

**REDUNDANT** as discovery (human-authored paper) **+ ORIGINAL** as formalization (the verified compiler to a
word RAM is, as far as I can tell, new) **+ GAP** for the clearly enumerated unformalized items above.

---

## 3. `eth` — ETH is false

### 3.1 Claim and authorship

Statement file `anthropics_formal-math/eth/MainResults.lean` (182 lines, imports Mathlib only, definitions only);
`Challenge.lean` restates the two as theorems with `sorry`.

```lean
-- Challenge.lean:12
theorem MainResults.ethIsFalse : MainResults.ETHIsFalse := by sorry
-- Challenge.lean:16
theorem MainResults.mainTheorem : MainResults.MainTheorem := by sorry
```
with
```lean
-- MainResults.lean:107
noncomputable def s (k : ℕ) : ℝ≥0∞ := ⨅ (δ : ℝ≥0) (_ : InTime k δ), (δ : ℝ≥0∞)
-- MainResults.lean:117,122
def ETH : Prop := 0 < s 3
def ETHIsFalse : Prop := ¬ ETH
-- MainResults.lean:177
def MainTheorem : Prop :=
  ∃ (M : TM2ComputableAux Bool Bool) (C : ℕ), (∀ i, Finite (M.tm.Γ i)) ∧
    ∀ (k n : ℕ) (φ : CNF n), 1 ≤ k → IsKCNF k φ → 2 ≤ φ.length → 4 ≤ n → AllOccur φ →
      CountsWithin M k φ (timeMin C k φ.length n)
```

**Math authored by Claude**: "The core algorithm was found on October 16 by an internal Claude research model
with 14M output tokens and no human input" (`paper.pdf`, "Provenance"). Paper dated October 26, 2026.
Same paragraph: "Independently and concurrently, an internal model at OpenAI claims to have proven a similar
result [Ope26]."

### 3.2 Method (from paper.pdf §2)

Counting satisfying assignments is written as a tensor-network / sum-of-products `Z = Σ_z Π_a W_a(z_a)
Π_{a,b} Ψ_{a,b}(z_a,z_b)` over a graph whose nodes are clauses and whose edges carry one bit per shared
variable (eq. (2), p. 5). Two operations are available: **merging** nodes (grouping factors; `Z` unchanged) and
**cutting** (exchanging the order of summation at the cost of `2^c` where `c` is the number of bits an edge
"costs", eq. (3)). The algorithm recursively partitions the graph into K pieces and merges each, and the crux is
an **edge-rewriting step** that replaces a pair of edges between two parts by a single hyperedge, lowering the
crossing-bit count. This yields the rate recursion `e(9K^16) ≤ 0.9·e(K) + O(1/K)`, which drives the exponent to
`o(n)`. The condensed form the README gives for AI rederivation names the mechanism: nodes on a grid, the two
diagonals of each rectangle form a swap, `SWAP = I − 2·singlet` per bit, grouping by the number of singlets
gives `λ+1` operators with (row rank)·(column rank) ≤ `12^λ`, then merge rows or columns, whichever is cheaper,
into K balanced classes. **Key new idea: a low-rank decomposition of the consistency (swap) tensor that makes a
constant-factor compression of crossing bits available at every scale, iterated by the rate recursion.**
The bound in `n` additionally uses count-preserving sparsification (Appendix C).

### 3.3 Lean status (measured)

- Lean `v4.33.1`; Mathlib `0df444a360…` (v4.33.1).
- 1,052 `.lean` files, **152,420 lines** (152,403 outside `Challenge.lean`).
- `sorry` outside `Challenge.lean`: **0**. `axiom`: **0 real** (1 doc hit). `native_decide`, `implemented_by`,
  `extern`, `unsafe`, `partial def`: **0**.
- No DEVIATIONS file, but `proof/PaperIndex.lean` (2,848 lines) is the equivalent: it aliases every numbered
  paper statement to its Lean counterpart and records differences. The substantive ones I read:
  - `PaperIndex.lean:205–215`: five route differences on the Main Theorem — (1) alternating two algorithms costs
    a constant *power* with input length added, where the paper has a constant factor; (2) an extra step turning
    query-access algorithms into table-given algorithms with a unary time budget, "the paper has no such step";
    (3) the Appendix-B pieces meet the time clause by writing `2^{cλ}` symbols and then working in one step, so
    "for operations on words the printed c follows only with a larger constant"; (4) a different induction for
    Theorem A(b); (5) a cut-at-1 replacement in the computed number.
  - `PaperIndex.lean:337–342`: **Theorem 2 is formalized only in decision form** — "the paper's Theorem 2 counts
    the satisfying assignments, and this statement says only that for every δ > 0 a machine decides
    satisfiability within c·2^{δn} steps, which is weaker… No Lean statement states the printed, counting
    sentence on its own". (The *Main Theorem* does state counting, so this is a presentational gap, not a hole.)
  - `PaperIndex.lean:1424`: for the NSETH corollary, "that this matches nondeterministic time is not proved in
    Lean" — the verifier form is asserted to correspond to nondeterministic time only informally.

### 3.4 Statement-fidelity: is the computational model reasonable?

- The machine is **Mathlib's `Turing.FinTM2`** — a deterministic multi-stack machine — with the *extra*
  hypothesis `∀ i, Finite (M.tm.Γ i)` forcing every stack alphabet finite, which Mathlib does not require
  (`MainResults.lean:32–34`). Good: the obvious cheat (infinite alphabet) is closed.
- One step = one block of a bounded number of stack operations (`MainResults.lean:27–29`). Multi-stack machines
  are at most polynomially faster than single-tape TMs and are simulated by a RAM with O(1) overhead; since the
  claimed bound is `2^{o(n)}`, polynomial overhead is irrelevant. **The model is sound for refuting ETH.**
- `InTime k δ` (line 100) demands **one** machine and **one** constant `c` that work for *every* `n`, and
  `DecidesKSat` (line 92) demands correctness on *every* k-CNF with *any* number of clauses, with the time bound
  in `n` alone. That is the strong form; the clause-count-free bound is harder for the algorithm, i.e. the
  refutation is stronger than needed.
- `IsKCNF` (line 69) requires `φ.Nodup` (no repeated clause). Without it no bound in `n` alone can hold, and the
  docstring says exactly that. Faithful to the paper, which treats a formula as a set of clauses.
- The encoding `encClauses` (line 85) writes `n` in **unary**, so input length ≥ n; this prevents a
  "read-the-input-is-already-too-slow" artefact and is explained in the head comment.
- `ETH` is stated as `0 < s 3` with `s` an `ℝ≥0∞`-valued infimum (line 107). `ETHIsFalse = ¬ ETH` therefore
  says `s₃ = 0`. The head comment (lines 36–43) explains why `s₃` for machines-here bounds `s₃` for algorithms
  in the usual sense, so the negation refutes the textbook ETH. **That bridging argument is prose, not Lean** —
  it is the one place where a reader must accept an unformalized step. It is standard.
- `MainTheorem`'s thresholds (`1 ≤ k`, `2 ≤ clauses`, `4 ≤ n`) are the least values at which `log m ≥ 1` and
  `log log n ≥ 1`, i.e. they are not hiding a weak "for sufficiently large" reading; one `C` serves all of them
  (lines 162–176). `timeMin` rounds the exponential **down** (`⌊·⌋₊`, line 153), which is the hard direction.
- No vacuity found. The quantifier order (one machine and one `C` before `k`) is **stronger than** OpenAI's
  (below).

### 3.5 Overlap with OpenAI (same theorem — direct Lean comparison)

OpenAI family 378, `openai_math/lean/ComparatorChallenges/SubexponentialSAT.lean:194`:

```lean
theorem exact_count_and_sat (k : ℕ) (hk : 2 ≤ k) :
    ∃ (machine : Computation.PrimitiveMachine) (countTape answerTape : Fin machine.tapeCount)
      (C A S : ℝ) (d e : ℕ), 0 < C ∧ … ∧
      ∀ (n : ℕ) (F : SAT.CNF (Fin n)), SAT.WidthAtMost k F → ∃ (time : ℕ) (final : LocatedCfg machine), …
          (time : ℝ) ≤ runtimeBound C A d (Encoding.formulaBitLength F) n ∧ … visitedSpace … ≤ S * (L+1)^e
```
with `runtimeScale n = n·(log log (n+16))² / √(log (n+16))` (`SubexponentialSAT.lean:159`).

Comparison:

| | Anthropic `eth` | OpenAI 378 |
|---|---|---|
| Machine | Mathlib `Turing.FinTM2`, all stack alphabets finite | bespoke multitape `PrimitiveMachine` (`SubexponentialSAT.lean:92`) |
| Uniformity in k | **one machine for all k**, k part of the input | `∃ machine` **inside** `∀ k` — a different machine per width |
| Time | `2^{C·min{km/√log m, k²n·log log n/√log n}}` | `C(L+1)^d·2^{A·n(log log n)²/√log n}`, `A` may depend on k |
| log log power | **1** | **2** |
| Space | not stated | **polynomial space bound, at every execution prefix** |
| "ETH is false" as a Lean proposition | **yes** (`ETHIsFalse`, with `s₃` defined) | not in the challenge file; the refutation is drawn in prose (`lean/docs/378.md`) |

So: the two results are the same theorem up to constants; Anthropic is stronger in k-uniformity, in the
`log log` power and in formalizing the refutation of ETH itself; OpenAI is stronger in also bounding space.
Timing: Claude found it Oct 16, paper Oct 26; OpenAI released Oct 25–26 (`openai_math/history.md:132`, which
also notes a review group led by Impagliazzo, Paturi and R. Williams). Genuinely concurrent and independent;
Anthropic's paper says so itself.

### 3.6 Classification

**REDUNDANT (concurrent duplicate of OpenAI 378)** on the headline, **ORIGINAL** in method (the swap-tensor
low-rank decomposition and the `e(9K^16) ≤ 0.9e(K)+O(1/K)` rate recursion are not OpenAI's route as far as the
abstracts show) and **best-in-class in statement fidelity** (it is the only one of the two that formalizes
"ETH is false"). Minor **GAP**: the machine-to-standard-algorithm bridge and the NSETH/nondeterministic-time
correspondence are prose only.

---

## 4. `vp-vnp` — VP ≠ VNP over every field

### 4.1 Claim and authorship

Statement file `anthropics_formal-math/vp-vnp/Statement.lean` (98 lines, Mathlib only).

```lean
-- Statement.lean:39
def Beyond (c : ℝ) (m s : ℕ) : Prop := (m : ℝ) ^ (c * Real.logb 2 m ^ (1 / 3 : ℝ)) < s
-- Statement.lean:44
def MainTheorem : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ p : ℕ, ∃ m₀ : ℕ, ∀ (F : Type u) [Field F] [CharP F p], ∀ m ≥ m₀, ∀ s : ℕ,
    (Computes (hc F m) s → Beyond c m s) ∧ (p ≠ 2 → Computes (perm F m) s → Beyond c m s)
-- Statement.lean:93
def Separation : Prop := ∀ (F : Type u) [Field F], VP F ⊂ VNP F
-- Statement.lean:96
def SeparationClosure : Prop := ∀ (F : Type u) [Field F], ¬ VNP F ⊆ VPBar F
```
`Challenge.lean:17–31` states `mainTheorem`, `mainTheoremApprox`, `separation`, `separationClosure` and
`permanent_over_real`.

**Math authored by Claude.** README: "The result was discovered by an internal research Claude model… Both were
written by AI models, and **no human mathematician has checked the proof**."

### 4.2 Method (from paper.pdf §2)

The proof runs a **dichotomy over the field** (`thm_alt`, Theorem 2.2): define a *spectral point* on a finite
set V of "parties" as a multiplicative, sub-additive-under-restriction functional φ on V-tensors with φ(1)=1
(after Strassen's asymptotic spectrum), and a *price* as a pointwise limit of `c·d_φ`, where `d_φ` is the
pseudometric with `φ(⟨q⟩_{uv}) = q^{d_φ(u,v)}`. Prices have **non-positive curvature** (`thm_cn`), so the
squared diagonals of a quadrilateral are at most its squared sides. Either (*flat case*) every finite Euclidean
configuration is realised as a price, or (*contracting case*) on `Mat_μ(F₂)` every price falls short of a
Euclidean rectangle by a fixed factor. In the flat case a lower bound is proved for the complete-graph state sum
`f_{k,ℓ}` by comparing lengths (`prop_flat_rate`, log L ≥ ℓk^{3/2}/16); in the contracting case a Poincaré
inequality gives "laws", then trees, then a cutting theorem, which produces an *accelerator* at one scale, from
which accelerators at all larger scales follow and a **diagonalization** refutes their existence (`thm_noacc`).
The permanent enters exactly twice, both times via an explicit form of Valiant's completeness theorem
(`lem_fkl_perm`, `lem_circuit`), since both `f_{k,ℓ}` and the universal-automaton polynomial Φ are clause sums.
**Key new ideas: (i) spectral points/prices as a metric geometry on the asymptotic spectrum, (ii) the
flat/contracting dichotomy, (iii) the accelerator diagonalization.** The paper notes its spectral points are
non-constructive (Zorn's lemma, `prop_gauge`) and that the argument uses neither representation theory nor
orbit closures, so it sidesteps GCT barriers; it also discusses rank-method, natural-proofs and relativization
barriers (§1.2).

### 4.3 Lean status (measured)

- Lean `v4.33.1`; Mathlib `0df444a360…`.
- 324 `.lean` files, 72,932 lines (72,899 outside `Challenge.lean`).
- `sorry`, `axiom`, `native_decide`, `implemented_by`, `extern`, `unsafe`, `partial def` outside
  `Challenge.lean`: **all 0**. Six `sorry` hits inside `Challenge.lean` (5 theorems + the docstring).
- No DEVIATIONS file; the paper's Appendix Q / Table 3 is said to list Lean counterparts and differences.
- `Solution.lean` (55 lines) derives each statement from `Paper.thm_allfields`, `Paper.cor_allclasses`,
  `Paper.thm_approx`, `Paper.thm_main`, with an explicit bridge `toNc`/`ofNc` between the statement's `Family`
  and the development's `Nc.Family` (`Solution.lean:20–23`) — worth noting because that bridge is where a
  statement/development mismatch could hide; it is a pure record-repacking and looks sound.

### 4.4 Statement-fidelity

- **Circuit model** (`Statement.lean:23`): `Computes f s` ≔ a straight-line program of length `s` in which each
  entry is a variable, **an arbitrary constant from the field**, or the sum/product of two **earlier** entries,
  with `f` among the first `s`. This is the standard *general* arithmetic circuit: no depth restriction, no
  degree restriction, no restriction on constants or cancellation. Variables and constants are counted as gates
  (the paper notes this changes size by at most a factor 3). Subtraction is absent but is simulable over a field
  via the constant −1 at cost O(1), so this is not a weakening in the superpolynomial regime.
- **Direction check**: `Computes f s` is monotone in `s`, and `MainTheorem` demands `Beyond c m s` for *every*
  `s` with `Computes (hc F m) s`, hence for the minimum — i.e. "minimum circuit size > m^{c(log m)^{1/3}}".
  Correct direction, not vacuous.
- **`Beyond` parses as intended**: `Real.logb 2 m ^ (1/3 : ℝ)` is `(log₂ m)^{1/3}`, so the exponent is
  `c·(log₂ m)^{1/3}` — superpolynomial. (If it had parsed as `logb 2 (m^{1/3})` the bound would be
  `m^{(c/3)log₂ m}`, i.e. *stronger*; so the reading cannot be a hidden weakening either way.)
- **Quantifier order is strong**: one absolute `c` before everything; `m₀` depends only on the characteristic
  `p`, not on the field. For `p` neither 0 nor prime the inner statement is vacuous (no such field), and
  `Solution.lean:29–31` handles exactly that case — so the `∀ p : ℕ` is not hiding content.
- **VP/VNP** (`Statement.lean:76–90`) bound #variables, total degree and circuit size by `n^a + a`, and VNP is
  Valiant's `f n = Σ_{e ∈ Bool^{r n}} g n (x,e)` with `g ∈ VP`. This is the textbook definition. `Separation`
  uses `⊂` = strict subset, so it also asserts `VP ⊆ VNP` (which needs proof and is presumably in the
  development). `VPBar` uses approximating circuits over `LaurentSeries F` (`Approximates`,
  `Statement.lean:53`), matching the paper's border-complexity definition (Def 1.3).
- **Honest scope**: the abstract and `Statement.lean` are clear that this says nothing about Boolean circuits
  or P vs NP, and that in characteristic 2 the permanent is the determinant so the claim is restricted to HC.
- No fidelity problem found. The *risk here is not the statement, it is correctness*: the README states plainly
  that no human has checked the proof, so the entire warrant rests on Lean + Comparator + nanoda, which I did
  not run.

### 4.5 Overlap with OpenAI (direct Lean comparison)

OpenAI family 379 covers the same ground and more:

- `openai_math/lean/ComparatorChallenges/ArithmeticHierarchy.lean:209`
  ```lean
  theorem strict_inclusions (F : Type*) [Field F] :
      VF F ⊂ VBP F ∧ VBP F ⊂ VP F ∧ VP F ⊂ VNP F := by sorry
  ```
- `openai_math/lean/ComparatorChallenges/VPVNP.lean:51`
  ```lean
  theorem vp_ne_vnp (F : Type u) [Field F] :
      (Valiant.Project.IsVP : Valiant.Project.Family F (fun n => Fin n × Bool) → Prop) ≠
        Valiant.Project.IsVNP := by sorry
  ```
  with `Computes` (`VPVNP.lean:13`) allowing gates `+`, `−`, `*` and free variables/scalars, and
  `PolynomiallyBounded f := ∃ A d N, ∀ n ≥ N, f n ≤ A n^d` — essentially identical to Anthropic's definitions.

Verdict on overlap:

- **Same theorem, OpenAI's is stronger**: `VP ⊂ VNP` over every field is in both, machine-checked in both;
  OpenAI additionally formalizes `VF ⊊ VBP ⊊ VP`.
- **Quantitative bound: Anthropic's Lean is stronger, OpenAI's paper is stronger.** `lean/docs/379.md` says
  Lean proves only "for every exponent `C` and characteristic `q` … Hamiltonian cycle requires more than `N^C`
  gates", and that "the paper's stronger `exp(c(log N)²/(log log N)²)` lower bound … **remains unformalized**",
  as does the grid family's `n^{Ω((log n)^{1/12})}`. Anthropic *does* formalize the explicit
  `m^{c(log m)^{1/3}} = exp(c(log m)^{4/3})`. But `exp(c(log N)²/(log log N)²)` ≫ `exp(c(log N)^{4/3})`, so
  OpenAI's *claimed* bound beats Anthropic's *proved* one.
- **Border/approximate**: both have it (Anthropic `SeparationClosure` and `MainTheoremApprox`; OpenAI
  "degree-component border circuits" for the grid family).
- **Method convergence is the striking finding**: Anthropic's "spectral points / prices / `d_φ`" and OpenAI's
  "Euclidean tensor prices … a bit shared by two sites costs exactly their distance … the cost of a bit shared
  among finitely many sites is the normalized mean width of their convex hull" (`CONTENTS.md:9179`) are the
  same construction — a metric geometry on Strassen's asymptotic spectrum — reached independently. Anthropic's
  paper cites OpenAI's determinantal work `[OAI26]` but not family 379 (which post-dates it: OpenAI obtained
  VP≠VNP on Nov 6, released Nov 23–24, 2026; `openai_math/history.md:106,117`).
- **`openai/ten-proofs`, `Permanent.lean`**: `permanent_rational_formula_lower_bound` /
  `permanent_divisionFree_formula_logarithmic_lower_bound` (file tail) give `n⁴/(128 log₂ n)` for
  **formulas** (and rational formulas) over ℂ. Anthropic's superpolynomial **general circuit** bound subsumes
  this asymptotically (formulas ⊆ circuits), though OpenAI's holds from `n ≥ 32` with explicit constants.
- **`PermanentCubic.lean` / family 108**: `Ω(m³)` border *determinantal* complexity. Different measure;
  Anthropic's paper cites it as `[OAI26]` and notes its own Theorem 1.4 implies the Mulmuley–Sohoni border
  statement that GCT aims at — "this consequence is the one numbered statement of this paper that is not
  formalized in Lean" (paper §1.2) — an explicit, self-declared **GAP**.

### 4.6 Classification

**REDUNDANT** (OpenAI family 379 formalizes a superset of the class separations, and claims a stronger
quantitative bound) **+ ORIGINAL** (the explicit quasi-polynomial circuit bound is machine-checked here and
not there; the flat/contracting dichotomy and accelerator diagonalization are a distinct route) **+ GAP**
(the Mulmuley–Sohoni corollary is explicitly unformalized; no human has checked the mathematics).

---

## 5. `lattices` — four papers

### 5.1 Claims and authorship

Four Claude-authored papers (`lattices/papers/01…04`, all dated November 2026, author line "Anthropic"),
132 main statements in `PaperDefs/`, 190 further statements in `PaperDetails/`, 63 machine-consistency theorems
in `Challenge/Machine.lean`. Representative statement (`PaperDefs/P01/Cases.lean:494`):

```lean
def ModuleLWETheorem : Prop :=
  ∃ program : QuantumProgram, ∃ c : ℕ, ∀ rank ≥ (1 : ℕ),
    ∀ᶠ n : ℕ in largePowersOfTwo, ∀ noise ≥ 1, ∀ q ∈ Set.Icc (11 * rank * noise ^ 2 * n) (2 ^ n),
      ForAllButFraction (2 ^ (-(n : ℝ) / (240 * rank))) fun A : Fin rank → Fin rank → Fin n → Fin q =>
        program.SolvesEveryInstance (moduleLWE A noise) (told := [n, rank, rank])
          (time := 2 ^ (c * rank ^ 8 * n.log2 ^ 2))
```
and `RotationTheorem` (line 440), `UnitVectorsFromGramTheorem` (449), `ModuleSISTheorem` (461),
`AllRanksTheorem` (475), `MLKEMLike.KeyRecoveryInFamiliesTheorem` (511),
`MLKEMLike.MessageRecoveryInFamiliesTheorem` (523), `MLDSALike.KeyRecoveryInFamiliesTheorem` (540).

Paper 1: quasi-polynomial quantum algorithms for integral and module lattices (Gaussian sampling on duals at
widths down to O(√m); orthonormal bases of rotations of ℤ^m; orthogonal decomposition; ideal-SVP within
polynomial factors; for module lattices of polylogarithmic rank over power-of-two cyclotomics, SVP/SIVP/CVP
within a linear factor, random search Module-LWE, and the densest rank-one NTRU submodule).
Paper 2: approximate search SVP reduces classically to SIS and SIVP and quantumly to LWE and GapSVP, extending
Ajtai's and Regev's worst-case→average-case reductions **below the smoothing parameter**.
Paper 3: a **converse of the dual attack** and a quantum equivalence of SIVP and LWE at small noise rates.
Paper 4: public-key encryption from GapSVP within Õ(n) classically, via an adaptive reduction to decision LWE
in dimension kn with exponential modulus (k = 1 is Peikert / Peikert–Regev–Stephens-Davidowitz).

### 5.2 Method

Paper 1's main tool is a discrete-Gaussian sampler on the dual of any integral lattice built from **class
states** and a hidden-subgroup computation for isometries acting trivially on `J♯/2J` (Part 1, §§2–4), plus
**canonical filtrations by slope** (Harder–Narasimhan-style) for module lattices over power-of-two cyclotomic
rings (Part 2, §10). Papers 2–3 push Regev's quantum step and the smoothing filtration below the smoothing
parameter; paper 4 is an adaptive classical reduction with an exponential modulus.
**Key new idea: Gaussian sampling at width O(√m) on duals of arbitrary integral lattices, from which the
rest follows.** (I read abstracts and contents only, not the bodies.)

### 5.3 Lean status (measured)

- Lean `v4.34.1`; Mathlib `d13f23b723b8a846827a245b89c10fc7d3f11612`.
- **4,328 `.lean` files, 894,633 lines** — by far the largest project (892,806 lines outside `Challenge/`).
- `sorry` outside `Challenge/`: **0**. `axiom ` outside `Challenge/`: **0 real** (1 hit, prose in
  `scripts/PrintAxioms.lean:9`). `native_decide`: **0**. 385 `sorry` hits inside `Challenge/` — by design.
- **`unsafe` 10, `implemented_by` 4, `partial def` 290.** I inspected these: they are confined to the
  meta/extraction layer — `proof/QL/Extract/Memo.lean:35–76` (`memoImpl`, `rememberImpl`, `leafNumberImpl`,
  each paired with a pure `@[implemented_by]` definition whose logical content is the identity:
  `def memo … v := v ()`, `def leafNumber t := t.size`) and `proof/QL/Host/Oblivious/Load.lean:30–33`
  (`Key.address` via `ptrAddrUnsafe`, with `Key.place _ := 0` as the pure meaning). The README states that
  `proof/CryptoMeta/`, `proof/QLMeta/` are compiled to native code and **untrusted**. These affect evaluation
  speed, not proof terms, provided no compared theorem's proof depends on evaluating them — consistent with
  `proof/QL/Extract/Closed.lean`, a `#named` check that named programs and constants reach no axiom or opaque
  constant outside Lean's own libraries. I could not verify the dependency claim without building.
- Departures file: `docs/departures.md` (44 lines). **Every deviation, summarized:**
  - *All papers.* (a) **Time is counted in machine steps**, while paper 1 counts bit operations and gates, so
    explicit exponents are restated for steps. (b) `PaperDefs/` only says a program with the printed properties
    *exists*; that an explicit program follows the printed algorithm is a separate claim in
    `proof/QLStatement/`, and it means only that the program "records the printed values and makes the printed
    calls and random choices, in order" — the work between those events is unconstrained. (c) **Cited
    subroutines are replaced by the authors' own** (Hermite normal forms, polynomial roots, sampling from random
    bits); the reverse Minkowski theorem of [RSD24] is obtained by the proof of [LRR26] instead. (d) Gate set is
    X, H, S, T, CNOT, Toffoli; circuits a program writes out are over the printed or any standard set.
    (e) **Real numbers are replaced by rationals or finitely many digits**; programs are told their input length
    and sometimes a rank or bound. (f) Each statement carries its own constants where the text shares one, and
    "sufficiently large" is instantiated with explicit, sometimes very large, values.
  - *Paper 1.* The (Sampler) hypothesis of Part 2 is discharged. In Corollary 9.9 and Theorem D(b) the verifier
    is "some sound polynomial-time verifier", with `…_detailed` forms tying it to Theorem A. Advice-conditional
    bounds (1.5, 30.6, 38.4, 38.5) are stated for **every** admissible advice string. `P01/Cases.lean` uses
    simplified success probability 2/3 and **supplies thresholds the paper leaves unnamed** (n ≥ 2^29 or 2^30
    for the ML-KEM/ML-DSA-like families). The two Ducas–van Woerden conjectures are read as "time 2^Θ(n) is
    needed".
  - *Paper 2.* The equivalence after Corollary 9.1 is split into its two directions, and suitable m, q are only
    said to exist. A quantum algorithm is a classical program that has circuits run (§19.1); the form on the
    quantum machine is relegated to `PaperDetails/`.
  - *Paper 3.* Theorem A and Corollary 5.2 carry **an extra polylogarithmic factor** on the machine, and the
    coherent calls are counted for a second program that writes the circuits. In Theorems B, 20.1 and the other
    Part-2 quantum reductions the time is that of the circuit-writing program with a call counting as one step
    (machine-level forms in `…_detailed`). The LWE solvers in 19.4 and 20.1(b),(c) are programs rather than
    circuits. Reductions as in Definition 21.1 are deterministic.
  - *Paper 4.* The time `(n (ln n)^k)^{O(1)}` of Theorem 1.2 is written as a power of `n⌈log₂ n⌉^k` and the
    program is **told that number**. The `Õ(·)` and `n^{1+1/k+o(1)}` of the abstract are replaced by the
    explicit factors of 1.2–1.4. Remark 7.17 keeps Bost's question as a hypothesis, as printed.
  - *The machine.* `Challenge/Machine.lean` ties oracle-free programs to Turing machines and uniform circuits
    **up to polynomial factors**; classical oracle programs are tied in `proof/QL/Consistency/`. **Quantum
    programs with oracles, paper 1's oracle programs, and expected time are defined on this machine only** — no
    consistency theorem relates them to a standard model. This is the most substantive machine-model gap.
  - *Not formalized.* Remark 25.20 of paper 1 (open questions) and Remark 6.4 of paper 4 (a heuristic);
    proof outlines and literature comparisons.

### 5.4 Statement-fidelity

- `SolvesEveryInstance` (`P01/Cases.lean:98`) demands success probability ≥ 2/3 on **every** instance, with the
  program told only the listed numbers; `SolvesAllInstancesButFraction` (line 101) and `ForAllButFraction`
  (line 89) make the "all but a fraction" quantifiers explicit and countable. These look right.
- `largePowersOfTwo := Filter.atTop.map (2 ^ ·)` (line 86) and `∀ᶠ n in largePowersOfTwo` correctly render
  "for all `n = 2^a` with `a` large enough".
- **The headline risk is the ML-KEM/ML-DSA framing.** `MLKEMLike.KeyRecoveryInFamiliesTheorem` applies only for
  `n ≥ 2^29` (and 2^30 for messages and for ML-DSA), where the deployed standards use n = 256. The quantified
  object is "schemes *like* ML-KEM" — a parameter family extrapolated to large degree, not the standard. The
  README says so plainly ("not practical for the parameter sets of ML-KEM and ML-DSA"), and `docs/departures.md`
  records that these thresholds are the formalizers' own. A reader who stops at the project title would badly
  over-read these statements; I class this as a **presentation GAP**, not a false statement.
- The time bounds are quasi-polynomial in `n` only for **fixed rank** (`2^{c·rank⁸·log₂²n}`), consistent with
  the "polylogarithmic rank" scope in the abstract.
- The `AllRanksTheorem` form (line 475) quantifies over an abstract `Seed` type and sampler `χ` with
  `x.Admissible`/`x.IsSampler` hypotheses defined elsewhere in `PaperDefs/` — I did not chase those definitions,
  so I cannot vouch that the admissibility predicate is non-vacuous. **Unchecked.**

### 5.5 Overlap with OpenAI

- `openai/ten-proofs/GapCVP.lean:130398` `theorem gapCVP400IsNPHard : IsNPHardPromise gapCVP400Promise`
  (plus `binaryNearestCodewordIsNPHard`, `binarySyndromeDecodingIsNPHard`, `finitePNormGapCVPIsNPHard`) is a
  **hardness** result at a constant factor 400; Anthropic's lattices project is about **algorithms and
  reductions** for structured lattices and large approximation factors. Different direction, no logical
  conflict (constant-factor CVP hardness is compatible with quasi-polynomial quantum algorithms for
  polylog-rank module lattices and with polynomial-factor reductions).
- `openai_math/lean/ComparatorChallenges/SingleLatticeCovering.lean` concerns lattice coverings — unrelated.
- No OpenAI family claiming quasi-polynomial quantum algorithms for lattice problems, nor the dual-attack
  converse, was found in `CONTENTS.md`.

### 5.6 Classification

**ORIGINAL** (no cross-lab duplicate found; the largest formal development of the seven) **+ GAP**
(the ML-KEM/ML-DSA framing is asymptotic-only; quantum-with-oracle programs and expected time have no
consistency theorem against a standard model; cited subroutines are substituted; `lattices` is also the one
project **not** submitted to Palomar and verified in CI only by a manual run — see the repository README).

---

## 6. `isp-hilbert-spaces` — the invariant subspace problem on ℓ²

### 6.1 Claim and authorship

```lean
-- Statement.lean:17
abbrev L2 : Type := ↥(lp (fun _ : ℕ => ℂ) 2)
-- Statement.lean:21
def OnL2 : Prop := ∃ T : L2 →L[ℂ] L2, ∀ M : Submodule ℂ L2,
    IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤
-- Statement.lean:27
def ISP : Prop := ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
  [TopologicalSpace.SeparableSpace H], ¬ FiniteDimensional ℂ H → ∀ T : H →L[ℂ] H,
  ∃ M : Submodule ℂ H, IsClosed (M : Set H) ∧ M ≠ ⊥ ∧ M ≠ ⊤ ∧ ∀ x ∈ M, T x ∈ M
```
`Challenge.lean:15,18,21` state `onL2 : OnL2`, `not_ISP : ¬ ISP`, `hilbert_space_form : HilbertSpaceForm`.

**Math authored by Claude**: "discovered by an internal Claude research model… also written by an internal
Claude research model. Anthropic researchers read and confirmed the paper's argument and worked with Claude to
improve the presentation" (README). This is the only Claude-discovered item in the set with a stated human
mathematical review.

### 6.2 Method (from paper.pdf §§2–5)

A *block* is a finite-dimensional space `K` with a nilpotent `t` (`t^d = 0`) and a cyclic vector. `K_{n+1}` is an
orthogonal sum of `D` copies of `K_n`, and `T_{n+1}` is a small perturbation of `t ⊗ 1`. **Lemma 3.1
(multipliers)** supplies `D ≥ 2d+1` and complex `u_0 = −1`, `u_{D−1} = 1`, `|u_j| ≤ τ` otherwise, with
`∏(1 − u_j z) ≡ 1 (mod z^d)`, obtained by truncating `(1 − z²)^{−1/ν}` and factoring. **Lemma 3.2** is the
inductive step and delivers two properties: **(b) Reach** — from any `v` with a non-negligible slot-0 component
to any `w` with a non-negligible slot-(D−1) component there is `A ∈ S²ℂ[S]` with `Re⟨Av, w⟩ ≥ μ` — and
**(c) Split** — the compression `G` of such an `A` is within `γ` of `½((V⁺)*A₊V⁺ + (V⁻)*A₋V⁻)`. The operator `T`
is the norm limit of the extensions `T̂_n`, and a non-trivial closed invariant subspace is refuted in three steps
(**Fibers**, **Splitting**, **Limit**) by a contradiction `μ/4 ≤ 2δ_N → 0`. **Key new idea: the Reach/Split
pair — a quantitative transitivity at every level of a self-similar tower, averaged over slots so that the
constants `μ_n` do not degrade faster than the perturbations `τ_n`.**

### 6.3 Lean status (measured)

- Lean `v4.34.1`; Mathlib `d13f23b723…` (tag v4.34.1).
- **16 `.lean` files, 3,753 lines** — the smallest project by two orders of magnitude relative to its claim.
- `sorry`, `axiom`, `native_decide`, `implemented_by`, `extern`, `unsafe`, `partial def` outside
  `Challenge.lean`: **all 0**. Four `sorry` hits in `Challenge.lean` (3 theorems + docstring).
- **`DEVIATIONS.md` is present and is the most thorough such file in the repository.** Every deviation,
  summarized:
  - **R1 (Lemma 3.1).** Follows the paper, but the threshold for ν uses `N'τ^{−2N'}` with `N' = ⌊(d−1)/2⌋`
    rather than the paper's `dτ^{−d}` (a *smaller*, i.e. better, bound exploiting the even powers), and the
    resulting `D` is not the paper's `ν(d−1)+2d+1`; neither enters the statement. The argument needs `τ ≤ 1`
    while the Lean statement allows any `τ > 0`, so it runs with `min(τ,1)`; `d = 0` is allowed and trivial.
  - **R2 (Lemma 3.2 up to (a)).** Follows the paper. Two §2 facts (`ran t^k = ker t^{d−k}`, and (B)
    `ℂ[t]v = ran t^k`) are **not stated anywhere**; only the consumed forms `IsBlock.reach` and
    `IsBlock.finrank_eq` exist. The paper's `S^{i+dj}[e]_0 = ε^j g_ij` is an internal step, not a conclusion.
  - **R3 (Lemma 3.2(b)).** Same content; `μ` is produced by a **finite subcover** of an increasing family of
    open sets rather than as the minimum of the paper's continuous `φ`. Conclusion is the paper's verbatim.
  - **R4 (Lemma 3.2(c)).** Follows the paper, constants included; the algebra is done with a general complex
    shift weight `η`, `‖η‖ ≤ τ`, specialized to `η = τ` in `lemma2`.
  - **R5 (Fibers).** The paper's two Chebyshev steps ("at most a quarter of the s are bad", "at least half are
    good") are **folded into one pointwise inequality**
    `Re⟨A_s V^s v, V^s w⟩ ≥ μ(1 − 16‖V^s v − a‖² − 16‖V^s w − b‖²)` which is then averaged. Same estimate, same
    constants. Stated at base level `b = n−1` with the anchors `a0, b0` as hypotheses.
  - **R6 (Splitting / Limit).** Splitting follows the paper, but `C` is *defined* by the recursion and the
    averaging formula `⟨Cv,w⟩ = E_s⟨A_s V^s v, V^s w⟩` is *proved*, rather than conversely. In the Limit step
    the displayed inequality comes out with **`2δ_N` where the paper has `δ_N`**, because `Â` is not built and
    the term is bounded through `‖q(T)‖ ≤ 1 + γ_{N+1} ≤ 2`. Declared "harmless… but not the paper's constant".
  - **R7.** Seven smaller route differences (triangular induction for `span_lift_yOp`; `S^d = εy` obtained
    before `S^Q = 0`; `IsBlock.reach` proved via Bézout rather than a chain of ranges; `L(t)` by coordinates
    rather than compactness and only required `≥ 1`; a phase rotation in 3.2(b); and several norm *equalities*
    of the paper proved only as the *inequalities* the argument uses, including `dim K_{m+1} ≥ 3 dim K_m`
    weakened to `dim K_n < dim K_{n+1}`).
  - **F1.** The paper identifies the completion of `⋃K_m` with ℓ² and builds `Â` as an isometric homomorphism
    `B(K_n) → B(ℓ²)`. **Lean builds neither**: the argument runs for any complete `H` with isometries
    `J_n : K_n → H` from nested orthonormal bases, and `T` is the **strong** limit of `J_m T_m J_m*`; the uses of
    `Â` are replaced by two explicit estimates. `H` is then taken to be `lp (fun _ : ℕ => ℂ) 2`.
  - **F2.** The Fibers/Splitting/Limit argument is written against an abstract record `Tower` whose fields are
    exactly what the construction delivers, with Split carried as a **bilinear-form** bound and converted back.
    `Minimal/Construction.lean` builds such a record from `lemma2`.
  - **F3.** Explicit bookkeeping: `τ_{n+1} = min(τ_n/2, 2^{−n−3}μmin_n/(24L_n))` rather than the paper's two
    constraints; (2) proved in finite form.
  - **F4.** Hypotheses weakened / conclusions added: Lemma 3.1 for every `d ≥ 0` and `τ > 0`; `IsBlock` phrased
    as "cyclic vector with annihilator `(z^d)`"; `CoeffBound` asserts neither uniqueness of `p_A` nor
    `deg p_A < d − 2`; `lemma2` additionally records the block size `dD`; in 3.2(c) the hypotheses are the
    established properties of `S` rather than "the `S` of the lemma"; several lemmas carry a
    `[FiniteDimensional ℂ K]` section hypothesis that the mathematics does not need.
  - **F5.** "Nothing extra is claimed. The Theorem is the paper's."
  None of these weakens the headline statement; the only numerical loss is R6's `2δ_N`, which cancels in the
  limit.

### 6.4 Statement-fidelity — is the operator on a genuine ℓ²?

- **Yes.** `L2` is `↥(lp (fun _ : ℕ => ℂ) 2)` — Mathlib's honest `ℓ²(ℕ, ℂ)` — and `T : L2 →L[ℂ] L2` is a
  *bounded* linear map (continuous linear map bundle), not merely linear or densely defined.
- The invariance condition is over **all** `M : Submodule ℂ L2` that are **topologically closed**
  (`IsClosed (M : Set L2)`) with `∀ x ∈ M, T x ∈ M`, concluding `M = ⊥ ∨ M = ⊤`. That is exactly the invariant
  subspace problem. No hypothesis on `T` (not "quasinilpotent", not "contraction") appears in the statement, so
  nothing narrows it.
- **No vacuity**: `⊥` and `⊤` are the only excluded subspaces, and ℓ² is infinite-dimensional, so the claim has
  content. `¬ ISP` and `HilbertSpaceForm` (`Statement.lean:32`) are strictly weaker consequences of `OnL2`
  (`ISP` is quantified over `H : Type`, i.e. `Type 0`, which suffices to refute it).
- The paper's `T` is a contraction (`‖T‖ ≤ 1`) and a norm limit of extensions of nilpotents, but neither fact is
  in the Lean statement; nor is quasinilpotence (which the construction suggests). That is a *missed
  strengthening*, not a fidelity problem.
- One structural caution: `OnL2` is proved via the abstract `Tower` record (F2) and an abstract ambient `H`
  (F1). If the record's field list were weaker than what the construction can deliver the proof would fail at
  `Construction.lean`, which the README says proves every field; so the abstraction does not create a hole — but
  a reader checking "what is proved" must read `Statement.lean` only (38 lines), which is the point.

### 6.5 Overlap with OpenAI family 293

`openai_math/lean/ComparatorChallenges/HyperinvariantSubspaces.lean:38`:
```lean
theorem main_theorem (hInf : ¬FiniteDimensional ℂ H) : FullClaim (H := H)
-- FullClaim (line 28): ∃ T ≠ 0, quasinilpotent (‖T^n‖^{1/n} → 0), TransitiveCommutant T,
--                      commutant T ≠ ⊤, and commutant T SOT-closed
-- TransitiveCommutant (line 20): ∀ closed K, (∀ A, A*T = T*A → ∀ x ∈ K, A x ∈ K) → K = ⊥ ∨ K = ⊤
```
This is the **hyper**invariant subspace problem: `K` must be invariant under *every* operator commuting with `T`.

**Logical comparison.** A hyperinvariant subspace is in particular `T`-invariant (since `T` commutes with
itself), so "no non-trivial closed `T`-invariant subspace" **implies** "no non-trivial closed hyperinvariant
subspace". Therefore **Anthropic's `OnL2` is strictly stronger than OpenAI's conclusion** on the subspace
question, and solves the older, more famous problem (OpenAI 293's own text says "On Hilbert space the problem
has remained open" only of the hyperinvariant version; Anthropic's paper says the same of the invariant one).
OpenAI's result carries extra *structure* Anthropic's does not state (quasinilpotence, a proper SOT-closed
transitive commutant, and the type-II₁-factor invariant-projection counterexamples), and is stated for **every**
separable infinite-dimensional `H` rather than for ℓ² (a distinction without a difference mathematically, since
all such spaces are unitarily equivalent, but Anthropic's `HilbertSpaceForm` is only existential over `H`).
The two claims are consistent; if both hold, Anthropic's is the headline.

### 6.6 Classification

**ORIGINAL**, and the highest-value item audited: a Claude-discovered solution to a named open problem, with the
smallest trusted statement (38 lines), the cleanest hygiene (zero `sorry`/axiom/unsafe outside the challenge),
the only full DEVIATIONS file, and a conclusion strictly stronger than the nearest OpenAI result. Residual risk
is entirely in whether the proof is correct, which rests on Lean + Comparator + nanoda; I did not run them, and
the README's human review covers "the paper's argument", not the Lean.

---

## 7. `anthropics/fermats-last-theorem`

### 7.1 Claim and hygiene (measured)

`Theorems/Thm_fermat_last_theorem.lean`:
```lean
theorem fermat_last_theorem (n : ℕ) (hn : 3 ≤ n) (a b c : ℕ)
    (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) : a ^ n + b ^ n ≠ c ^ n
```
Comparator challenge `verification/comparator/Challenge.lean` restates it binder-for-binder as
`FLT_for_comparator` plus `FLT_mathlib_for_comparator : FermatLastTheorem`, both `sorry`.

My measurements over the tree excluding `html/`: **60,478 `.lean` files, 13,499,380 lines**; files containing
`sorry`: **1** (`verification/comparator/Challenge.lean`, by design); files containing `axiom `,
`native_decide`, `implemented_by`, `extern`, `unsafe`, `partial def`, `#eval`: **0 each**. Lean 4.33.1,
Mathlib `v4.33.0`. The README reports a from-scratch build of all 60,475 modules, a Comparator verdict
"Your solution is okay!", and nanoda 0.4.13 accepting 1,052,234 declarations (with four self-written patches
that "add progress output" and "speed up definitional-equality search", claimed not to alter typing rules — I
did not inspect the patches). `ATTRIBUTION.md` credits 106 files derived from the Imperial College London FLT
project and flt-regular, with per-file extents, plus 23 files reproducing Mathlib text.

### 7.2 `PROOF-PATH.md` — exact strength of the classical results (the item specifically asked for)

The final section, "Exact strength of the named steps", states:

- **Mazur.** *Proved*: irreducibility of `E_P[p]` for **Frey curves** — p ≥ 17 by the Eisenstein quotient,
  p ≤ 13 by Kummer's theorem or descent, **not** by modular curves. *Not proved*: Mazur's theorems on rational
  isogenies or on torsion of **general** curves.
- **Langlands–Tunnell.** *Proved*: the **octahedral case only**, with explicit lift, for surjective `ρ̄₃` with
  cyclotomic determinant, delivered first as a weight-one form and then as weight-2 residual modularity with
  level conditions. *Not proved*: automorphy of general odd two-dimensional representations with soluble image.
- **Modularity lifting.** *Proved*: exactly two **level-conditioned** statements for semistable `W` at p = 3 and
  p ∈ {3,5}. *Not proved*: versions without the level conditions, for non-semistable curves, or for other p.
- **Wiles.** *Proved*: every **semistable integral Weierstrass model** with Δ ≠ 0 is modular **in the
  `a_ℓ`-matching sense** (`a_ℓ` matches a normalised weight-2 eigenform on some Γ₀(N) at good primes). The
  hypothesis is on a *chosen integral equation*. *Nothing* is said about non-semistable curves, modular
  parametrisations, or L-functions.
- **Ribet.** *Proved*: level lowering for the **Frey** representation at squarefree conductor-supported levels,
  **as a congruence of traces** (not an isomorphism of representations). *Not proved*: Ribet's theorem for a
  general modular mod-p representation.
- **"Irreducible"** means `F_p`-irreducibility of `E[p]`; absolute irreducibility, where lifting needs it, is
  derived inside the tree.

Two further notes from the body of `PROOF-PATH.md` worth recording: the `ModularRepOfLevel` step
"re-derives modularity itself, so the `IsModular` hypothesis above is **formally unused**" (step 5) — i.e. the
dependency graph is not quite the textbook one; and levels 1 and 2 are closed by
`ModularForm.S2_Gamma0_one_eq_zero` and a from-Mathlib-alone proof that `S₂(Γ₀(2)) = 0` (step 6).

### 7.3 Classification

**REDUNDANT** as mathematics (Wiles 1995); **ORIGINAL** as artifact — the first complete machine-checked FLT,
and one that does *not* simply import the Imperial College project's unfinished chain but proves the needed
special cases outright; **GAP** in the sense most relevant to a cross-lab audit: the named classical theorems
are proved **only in the Frey-curve-specific, level-conditioned, semistable, trace-congruence strength** listed
above. Anyone citing this repository as "Mazur's theorem is formalized" or "Langlands–Tunnell is formalized"
would be wrong; the repository says so itself, which is to its credit.

---

## 8. Cross-cutting observations

1. **Two of the six formal-math projects formalize human mathematics** (`zeta23`: Alpöge–Furman;
   `3sum-apsp`: Alman–Vassilevska Williams). Four are Claude discoveries (`eth`, `vp-vnp`, `lattices`,
   `isp-hilbert-spaces`). Only `isp-hilbert-spaces` records human mathematical review of a Claude discovery;
   `vp-vnp` explicitly records the opposite ("no human mathematician has checked the proof").
2. **Hygiene is uniformly excellent.** Across all seven repositories I found **zero** real `sorry` or `axiom`
   declarations outside the designated challenge files, **zero** `native_decide`, and the only
   `unsafe`/`implemented_by`/`partial def` are in `lattices`'s untrusted meta/extraction layer and in one
   `zeta23` tactic. The trusted statement surfaces are small and import Mathlib only (or, in `3sum-apsp`,
   nothing at all).
3. **The real risk in this corpus is not Lean hygiene but statement scope**, and the projects differ sharply in
   how loudly they say so: `isp-hilbert-spaces` (DEVIATIONS.md), `lattices` (docs/departures.md), `3sum-apsp`
   (README "What is not proved" + docs/REMARKS.md) and `eth` (proof/PaperIndex.lean) are exemplary;
   `vp-vnp` has no deviations file in the repository at all (it defers to Appendix Q of the paper), which is
   the weakest documentation attached to the boldest unreviewed claim.
4. **Method convergence between the two labs on tensor "prices" is the most scientifically interesting finding**
   and deserves follow-up: Anthropic's `vp-vnp` spectral points/prices and OpenAI's family-379 Euclidean tensor
   prices are the same object, reached independently within weeks, and both labs' strongest complexity results
   (VP vs VNP, matrix multiplication, sunflowers, transcendence in OpenAI's later families) hang off it.
5. One caveat I note but did not pursue, since it is OpenAI's: family 379's claim that "the exponent of square
   matrix multiplication is 9/4 over every field" is accompanied by "The upper bound was known", which does not
   match the published record (ω ≤ 2.371…), so either the model is non-standard or the remark is wrong. It does
   not bear on Anthropic's claims, but it does bear on how much weight a cross-lab study should put on
   `CONTENTS.md` prose versus the Lean statements.
