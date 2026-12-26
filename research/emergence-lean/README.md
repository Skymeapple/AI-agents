# emergence-lean

Lean 4 statements, and where possible proofs, of the mathematical claims in the
document "人类知识的大问题图谱" (sections "深度试跑", "补充：单次实现的随机映射"
and "EM-04 第 1 轮"). The claims concern three "causal emergence" measures applied
to a uniformly random map on `n` states.

Lean 4.37.1, Mathlib v4.37.1 (pinned in `lake-manifest.json`).

## Result

| # | Claim in the document | Lean name | Status |
|---|---|---|---|
| 1 | Singular-value "clear emergence" fraction is exactly `1 − n!/nⁿ` | `clearCount` | Proved, all `n` |
| 2 | Normalised measure reaches full score on exactly `1 − 1/n − n!/nⁿ` of maps | `normCount` | Kernel-checked `n = 2…6`; for all `n` reduced to Cayley's formula (`normCount_of_cayley`), which is not in Mathlib and not proved here |
| 3 | EI emergence table, `n = 3…7`: 12, 120, 1680, 33750, 590226 | `eiTable` | Kernel-checked `n = 3, 4`; `n = 5, 6, 7` reproduced by `bruteforce.py` only, not in Lean |
| 4 | EI emergence fraction tends to 1 | `eiLimit` | Stated, not proved |
| 5 | `3 log₂ 3 − 2 > log₂ e + 0.827` | `numeric` | Proved |
| 6 | `Λ(f) = Π_cycles (1 + (−r)^L)` | `lamIdentity` | Kernel-checked for `n ≤ 3` at 7 values of `r`; equal as polynomials for `n ≤ 6` in `bruteforce.py`; general proof not done |
| 7 | E1: two-block macro EI equals micro EI | `e1` | Proved, all `m ≥ 1`, `0 ≤ ε ≤ 1` |
| 8 | E2: CE 2.0 gain is `(1 − h(ε/2))(1 − 1/log₂ n)` | `e2` | Proved |
| 9 | E2: the gain is positive for every `ε < 1` | `e2Pos` | Proved for `m ≥ 2`; false as written at `n = 2` |

No claim was refuted. Two needed a hypothesis the document leaves implicit:

- Claim 2 is false at `n = 1` (the right side is `−1`). It is stated for `n ≥ 2`.
- Claim 9 is false at `n = 2` (`m = 1`): the gain is `0`, because `log₂ 2 = 1`.
  It is stated for `m ≥ 2`. `Tests.lean` proves the gain is `0` at `m = 1`.

Not formalised: the "两难" argument, the "at least about 95% at `n = 100`" figure, the
"at least about 56% of states" estimate, the AUC table and the contiguity claim.
They are asymptotic or simulation results whose statements in the document are not
precise enough to write down without choosing definitions the document does not give.

The rest of the document (the 89-row map of open questions) is not mathematics and
is not formalised. Four of the named problems already have Lean statements elsewhere:
the Riemann hypothesis in Mathlib (`RiemannHypothesis`), and RH, P vs NP,
Navier–Stokes and BSD in google-deepmind/formal-conjectures
(`FormalConjectures/Millennium/`, commit `685248b`). The document's reports that
some of these were settled in 2026 were not checked here.

## What the statements say

A system is `f : Fin n → Fin n`. A coarse-graining is a labelling
`p : Fin n → Fin n`; states with the same label form a block.

- `Exact f p`: states in one block are sent into one block.
- `indeg f p b`: number of blocks sent to block `b`. `indeg f id` is the ordinary
  in-degree.
- `EI f p = log₂ k − (1/k) Σ_b D_b log₂ D_b`, with `k` the number of blocks.
- `eff f p = EI f p / log₂ k`.
- `EIEmergent f`: some exact `p` has `EI f id < EI f p`.
- `NormEmergent f`: `eff f id < 1` and some exact `p` has `eff f p = 1`.
- `ClearEmergent f`: the 0/1 transition matrix has rank `< n`.
- `count n P`: number of maps on `n` states satisfying `P`. Fractions in the
  document are `count n P / nⁿ`.

Choices made where the document is silent:

1. A coarse-graining may be any labelling, including the trivial ones. The identity
   labelling never counts as emergence because the inequality is strict; the
   one-block labelling has `EI = 0`.
2. `eff` with one block is `0/0`, which Lean evaluates to `0`. So the one-block
   labelling never reaches score 1, matching the document's exception class.
3. "Clear emergence" is read as rank deficiency of the transition matrix. The
   document says the fraction follows "directly from the definition"; this is the
   reading under which it does.
4. `Λ` is the "unconstrained" likelihood ratio: each colouring has weight `2⁻ⁿ` and
   the opposite colour class is treated as having `n/2` states.
   `Tests.lean` (`lam_factor`) shows the factor `1 − r σ_x σ_{f x}` equals the
   document's `ε + 2r·[colours differ]` with `ε = 1 − r`.
5. A cycle is represented by its least point (`IsCycleRep`), and its length is the
   number of points on the forward orbit (`orbitLen`).
6. The noisy chain lives on `Bool × Fin m`, so `n = 2m`.

All of these were checked against the document's own numbers: with these
definitions `bruteforce.py` reproduces the EI table for `n = 3…7` and the
normalised formula for `n = 2…7`.

## Files

- `Defs.lean`: definitions and the nine statements as `Prop`s. This and
  `Challenge.lean` are the files to audit.
- `Challenge.lean`: each statement as a theorem with `sorry`.
- `Solution.lean`: the five proved statements under the same names, and the partial
  results. Proofs are in `Sol/`.
- `Tests.lean`: positive and negative instances, boundary cases, and consistency
  between definitions (`EIs_indicator`: the kernel EI of a 0/1 matrix is the
  deterministic EI; `microK_lumps`: the macro chain is the lumping of the micro chain).
- `Audit.lean`: `#print axioms` for every result.
- `gen_chunks.py`: writes `Sol/Ei4*` and `Sol/Norm6*`.
- `bruteforce.py`: independent enumeration in Python with exact integers. It shares
  no code with the Lean side.
- `comparator.json`: configuration for leanprover/comparator.

## How the finite checks work

`EI f id < EI f p` is a comparison of real logarithms. `EI_lt_iff` proves it
equivalent to an inequality between natural numbers,

    n^(nk) · Π_b D_b^(D_b·n)  <  k^(nk) · Π_y d_y^(d_y·k),

so the kernel can decide it. Maps are enumerated as the base-`n` digits of
`i < nⁿ` (`Sol/Enum.lean`). `NormEmergent` is proved equivalent to "`f` is not a
bijection and `f^[n]` is not constant" (`normEmergent_iff`), which is cheap to decide.

All finite checks use `decide +kernel`, not `native_decide`. The kernel ran out of
memory (15 GB) on `n = 4` in one piece, so the range of codes is cut into chunks,
one module per chunk. `gen_chunks.py` supplies each chunk's count; Lean recomputes
it, so a wrong count fails the build. Row `n = 5` of the EI table would take hours
this way and was not attempted.

## Build

    lake exe cache get
    lake build
    lake env lean Audit.lean
    python3 bruteforce.py 7

After the Mathlib cache is fetched, `lake build` takes about 3 minutes on 4 cores.
Every result in `Audit.lean` depends only on `propext`, `Classical.choice` and
`Quot.sound`; the theorems in `Challenge.lean` show `sorryAx`.

## Acceptance

Comparator was not run: it needs `landrun` and a matching `lean4export`, which were
not installed. The fallback used is `Audit.lean` plus the fact that `Solution.lean`
states each theorem with the `Prop` defined in `Defs.lean`, the same term
`Challenge.lean` uses.

## Open items for a prover

1. `CayleyStatement` (`Sol/Norm.lean`): the number of maps on `n` points whose
   `n`-th iterate is constant is `n^(n−1)`. This closes claim 2.
2. `LamStatement`. A route: expand the product over subsets `A`, note that the
   average over colourings kills every `A` except unions of whole cycles, and
   factor the remaining sum over cycles.
3. `EILimitStatement`. The document's argument: a state with three sources, two of
   them leaves, gives an exact coarse-graining that raises EI once `n` is large,
   and a random map has order `n` such states.
4. Rows `n = 5, 6, 7` of `EITableStatement` in the kernel. The present checker
   tries every labelling; enumerating set partitions instead would cut the work.
