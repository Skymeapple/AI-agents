# abc ⇒ downstream consequences, and the Corollary 3.12 dispute, in Lean 4

Two libraries share one Lake project. `ABCChain` formalises abc ⇒ FLT and
Fermat–Catalan. `Cor312` formalises the real-number skeleton of IUT III,
Corollary 3.12 and the Scholze–Stix objection (see the section below).

**This does not formalise Mochizuki's inter-universal Teichmüller (IUT) theory,
and it does not prove the abc conjecture.** It takes abc as a *hypothesis* and
machine-checks the classical chain of consequences that IUT, if correct, would
deliver. The step "IUT ⇒ abc" (IUTch IV, Thm 1.10 / Cor. 2.3 via IUTch III,
Cor. 3.12) is not formalised here. Its key step, Corollary 3.12, is what
Scholze and Stix dispute (2018). `Cor312` formalises only its real-number skeleton.

- **Proved (no `sorry`, no `axiom`, no `native_decide`; only `propext`,
  `Classical.choice`, `Quot.sound`):**

  | Theorem | Statement |
  |---|---|
  | `abc_iff_abcConst` | the finite-exceptions and constant-`K_ε` forms of abc are equivalent |
  | `fltEventually_of_abc` | abc ⇒ Fermat's Last Theorem for every sufficiently large exponent |
  | `flt_of_abcAt` | effective form: an abc constant `K` for `ε = 1` gives FLT for every `n ≥ 6` with `K ≤ 2^(n-6)` |
  | `fermatCatalan_of_abc` | abc ⇒ Fermat–Catalan: finitely many `(a^m, b^n, c^k)` with `a^m + b^n = c^k`, coprime, `1/m+1/n+1/k < 1` |
  | `Tests.abc_eps_zero_false` | abc with `ε = 0` is false (infinitely many exceptions `1 + (9^(2^k) − 1) = 9^(2^k)`), so `ε > 0` is needed |

- **Cross-check.** `radical` and `ABC` are copied verbatim from
  google-deepmind/formal-conjectures (`FormalConjectures/Wikipedia/ABC.lean`, commit
  `8f887c20fab71e8d11e27b45393c615fafe8b678`); `Tests.abc_iff_FC` is `Iff.rfl`.
  That repository leaves `ABC.fermatLastTheoremFor_eventually_of_abc` as `sorry`.
  `Tests.FC_fermatLastTheoremFor_eventually_of_abc` proves it from the same
  hypothesis.

## Files

| File | Content |
|---|---|
| `ABCChain/Statement.lean` | definitions only: `radical`, `ABC`, `ABCConst`, `ABCAt`, `FLTEventually`, `FermatCatalan`. The one file to review. |
| `ABCChain/Radical.lean` | `rad n ≤ n`, `rad(xy) ≤ rad x · rad y`, `rad(x^k) = rad x` |
| `ABCChain/Equiv.lean` | the two forms of abc |
| `ABCChain/FLT.lean` | reduction to `gcd(a, b) = 1`, then `cⁿ < K c⁶` |
| `ABCChain/FermatCatalan.lean` | `ε = 1/84`, using `1/m+1/n+1/k < 1 ⇒ ≤ 41/42` |
| `ABCChain/Tests.lean` | small values, non-vacuity, exponent boundary, `ε = 0` counterexample, cross-check |
| `Cor312/Statement.lean` | definitions only for the Corollary 3.12 skeleton |
| `Cor312/Skeleton.lean` | the proofs in the table below |
| `Cor312/Multiradial.lean` | the container model of the multiradial step |
| `Cor312/Reconstruction.lean` | the algorithmic-reconstruction interface and its consequences |
| `Cor312/Tests.lean` | numeric checks and satisfiability of both hypotheses |
| `Audit.lean` | `#print axioms` for the main theorems of both libraries |

## Design choices

- Fermat–Catalan counts distinct triples `(a^m, b^n, c^k)`, not solutions.
  The exponents cannot be bounded, because `1^m + 2^3 = 3^2` works for every `m ≥ 7`.
- Fermat–Catalan uses explicit `a.Coprime b ∧ b.Coprime c ∧ a.Coprime c`. `ABC`
  keeps formal-conjectures' `({a, b, c} : Set ℕ).Pairwise Nat.Coprime`, which for
  `a = b` adds no condition between them. This is harmless: `a = b`, `gcd(a, c) = 1`
  and `2a = c` force `a = 1`.
- The effective bound `flt_of_abcAt` is parametric in `K`. No numeric abc
  constant is asserted. In particular, the explicit constants claimed in the IUT
  literature (Mochizuki–Fesenko–Hoshi–Minamide–Porowski 2022) are not used.
- The Fermat–Catalan proof follows `fermat_catalan.variants.of_abc` in
  formal-conjectures (Apache-2.0), adapted to these definitions. The `grind` step there
  is replaced by an explicit 343-case split.

## `Cor312`: Corollary 3.12 and the Scholze–Stix objection

**What this is.** Corollary 3.12 claims `−|log(q)| ≤ −|log(Θ)|`, a comparison of
real numbers. Scholze and Stix (*Why abc is still a conjecture*, 2018) reduce their
objection to statements about real numbers too: formulas (1.4)–(1.6), and the
identifications of copies of ℝ in §2.1.8–§2.2. `Cor312` formalises exactly that
layer and proves what follows from each side's hypotheses.

**What this is not.** It does not formalise Hodge theatres, the Θ-link,
multiradial representations, (Ind1)–(Ind3) or holomorphic hulls, so it does not
formalise Corollary 3.12 itself. It cannot decide the dispute: the
disagreement is over which hypothesis below describes IUT correctly, and
that question lies outside this model.

| Theorem (`Cor312/Skeleton.lean`) | Statement |
|---|---|
| `logTheta_sq`, `logTheta_one` | the closed forms in Scholze–Stix (1.5) and (1.6) are correct: `(ℓ⋆+1)/2·(d − D/6)` and `(ℓ⋆+1)/2·d − D/(2ℓ)` |
| `cor312_sq_iff_heightBound` | with the `j²` factors, Corollary 3.12 ⇔ `(D/6)(1 − 12/(ℓ(ℓ+1))) ≤ d + 2C/(ℓ⋆+1)`, which is the height bound behind abc |
| `heightBound_of_multiradial` | Mochizuki's route: a set of admissible values containing `−|log(q)|` and bounded by the `j²` formula gives the bound |
| `cor312_one_iff`, `no_heightBound_of_cor312_one` | without the `j²` factors the inequality is `0 ≤ (ℓ⋆+1)/2·d + C`, in which `D` does not appear, so no height bound follows ("empty inequality") |
| `gap_ge`, `cor312_sq_of_blur` | recovering the `j²` version from the `w = 1` version needs a blur of at least `(ℓ⋆)²/3·|log(q)|`; with that much blur the inequality holds for every `D` ("a factor of at least O(ℓ²) rendering the inequality useless") |
| `strictMono_linear_eq_posScaling` | isomorphisms of ordered 1-dimensional ℝ-vector spaces on ℝ are the positive scalings |
| `scaling_forced` | reading the `j`-th Θ-degree `j²·deg(q)` forces the identification to be `j²` times the `q`-side one |
| `not_consistent_and_reads` | for `ℓ⋆ ≥ 2`, no family of identifications is both consistent and reads the Θ-degree |
| `dichotomy` | consistent identifications ⇒ the empty inequality; identifications that read the Θ-degree ⇒ the height bound, and those identifications are inconsistent |

**Where the dispute sits, in these terms.**
- *Scholze–Stix:* `Consistent` must hold, because the copies of ℝ are canonically
  isomorphic. By `dichotomy`, Corollary 3.12 is then empty, and the `j²` reading is
  incompatible with it.
- *Mochizuki:* `Consistent` must fail, because the copies must be kept distinct. The
  comparison goes through `MultiradialComparison` instead.
- Lean confirms that `MultiradialComparison` for every curve gives the height bound,
  and that it is satisfiable for any single curve. Whether IUT establishes
  `−|log(q)| ∈ S` is the unproved step. The container model below analyses that
  step, and the reconstruction section formalises its interface. The
reconstruction mechanism itself is not formalised. The LANA report
  (July 2026, eq. (9-1)) proposes a formulation of this step.

### The multiradial step (`Cor312/Multiradial.lean`)

This is a finer model of `MultiradialComparison`, following Step (xi) of the proof
of Corollary 3.12:

- **Container:** a product of one-dimensional log-shells indexed by the labels `j`.
- **Regions:** boxes given by log-radii; log-volume is the average log-radius.
- **Ind1/Ind2:** unit multiplication, label by label.
- **Ind3:** enlarging log-radii by `c`.
- **Pilot regions:** the Θ-pilot has radius `j·d − j²·|log q|` at label `j`; the
  `q`-pilot has `−|log q|` at every label.
- **Transport:** moving regions between Hodge theatres shifts log-radii by `s`.
  It preserves volume iff `Σ s = 0`; `s = 0` is the consistent identification.
- **Disputed step:** `QPilotInHull`, the claim that the `q`-pilot region lies in the
  hull of the Θ-pilot's possible images.

| Theorem | Statement |
|---|---|
| `unitAct_image_box` | Ind1/Ind2 map each box onto itself |
| `hull_mem`, `subset_hull`, `hull_least`, `logVol_hull` | the hull is the box `ρΘ + c + s`, with log-volume `−|log Θ| + avg c + avg s` |
| `multiradialComparison_of_hull`, `heightBound_of_hull` | a volume-preserving transport with the `q`-pilot in the hull ⇒ `MultiradialComparison` ⇒ height bound |
| `exists_transport_iff` | such a transport **exists iff Corollary 3.12 already holds**: volume bookkeeping adds nothing, so the containment must come from how the transport is built |
| `not_qPilotInHull_of_large` | for fixed `c`, `s` and `d` (the consistent `s = 0` included), the `q`-pilot leaves the hull once `deg(q_E)` is large; that is, containment at fixed data is itself a height bound (see the caveat below) |
| `qPilotInHull_literal`, `logVol_literal`, `literal_not_volPreserving` | applying the Θ-link literally (Θ-region ↦ `q`-region) always gives containment, but it shifts volume by exactly `−|log q| − (−|log Θ|) − avg c`, so the comparison becomes `−|log q| ≤ −|log q|`; it is not volume-preserving whenever Corollary 3.12 is strict |

**Reading.** In this model, the multiradial step is not a structural fact
that yields Corollary 3.12: it is equivalent to Corollary 3.12.

*Caveat on `not_qPilotInHull_of_large`.* It fixes `d` and lets `deg(q_E)` grow. For
real curves, a family with fixed `d(P)` and unbounded height would itself
contradict abc. So the theorem only says that containment at fixed data is a
height bound. It is **not** evidence against IUT. (An earlier version of this
README stated it as "no transport fixed independently of the height achieves
it", which overstated it.) Mochizuki's position is that the
multiradial algorithm builds a transport with the needed containment by
anabelian and Kummer-theoretic reconstruction. That mechanism is exactly what
the model omits, so the model cannot refute the position. What the model does show:
- The containment requirement is genuinely stronger label by label than on average.
  In `Tests.lean`, at `ℓ = 5, d = 1, deg(q_E) = 10`, the consistent identification
  fails, while a volume-preserving transport still exists.
- At `deg(q_E) = 11` no volume-preserving transport with containment exists.

### The reconstruction step (`Cor312/Reconstruction.lean`)

The mathematical content of the anabelian and Kummer-theoretic reconstruction is
**not** formalised. Mathlib has no local class field theory, tempered fundamental
groups or étale theta functions. What is formalised is the one property the rest of
the argument uses: a reconstruction *algorithm* computes its output from the
isomorphism class of the coric data. Here the coric data are the `F^{⊩×μ}`-prime
strips, which the Θ-link shares between the two Hodge theatres, and the Θ-link
forgets the concrete degrees of the pilots. Coric data are an arbitrary type with a
setoid of isomorphisms.

| Theorem | Statement |
|---|---|
| `algorithm_link` | an algorithm gives equal outputs on the two sides of a Θ-link |
| `concreteDeg_not_reconstructible`, `thetaDeg_not_reconstructible` | no algorithm reads off both concrete pilot degrees, `j²·|log q|` on the Θ-side and `|log q|` on the `q`-side, for `j ≥ 2` (the interface form of `not_consistent_and_reads`) |
| `reconstructed_eq` | enlargement `c` and transport `s` produced by algorithms agree on all curves with isomorphic coric data |
| `reconstructed_containment_bound` | for such `c`, `s`, containment gives `3·|log q| ≤ 2·d + B` with `B` depending only on the coric class |
| `reconstructed_heightBound` | with a volume-preserving reconstructed transport, containment gives the height bound with error `avg c`, uniformly over the coric class |

**Reading.** An algorithmic reconstruction with the containment property amounts to
a Szpiro-type bound whose constant depends only on the coric data. That is the
*shape* of the claimed result, neither a proof nor a refutation of it. The test
file shows that the impossibility of reading off both degrees rests entirely on
`IsAlgorithm`: a function that also looks at non-coric data can read both. Where the
theory goes beyond this interface is exactly what remains unformalised: which
data are coric, and how the Θ-pilot region is recovered up to (Ind1)–(Ind3).

**Modelling choices to check.**
- Scholze–Stix's `≈` is modelled as equality plus an explicit error `C`.
- The per-place terms are summed first; formula (1.5) is linear in them.
- The abstract pilot is a single nonzero real `γ`, because the Θ-link identifies the
  abstract Θ-pilot with the abstract `q`-pilot.
- `Tests.lean` checks the following:
  - (1.5) by direct computation at `ℓ = 5`;
  - the bound is a real constraint: `deg(q_E) = 10` passes and `11` fails at `ℓ = 5, d = 1`;
  - `ℓ = 3` is degenerate;
  - at `ℓ⋆ = 1` the two readings coincide;
  - both hypotheses are satisfiable.

## Build

Lean `v4.38.0-rc2`, Mathlib `5114430d31361098c595a776c4ee455de8373e09`
(pinned in `lean-toolchain`, `lakefile.toml`, `lake-manifest.json`).

```bash
lake exe cache get
lake build
lake env lean Audit.lean
```

If elan cannot reach `release.lean-lang.org`, download
`lean-4.38.0-rc2-linux.tar.zst` from the `leanprover/lean4` GitHub release and
register it with `elan toolchain link leanprover/lean4:v4.38.0-rc2 <dir>`.

## What would remain for "IUT ⇒ these results"

1. A formal statement of IUTch III Cor. 3.12 and IUTch IV Thm 1.10. This needs
   Frobenioids, Hodge theatres, the étale theta function and mono-anabelian
   reconstruction, none of which are in Mathlib.
2. The step Cor. 3.12 ⇒ Szpiro-type inequality ⇒ abc over number fields, then
   its specialisation to ℚ in the form of `ABC` here.
3. A resolution of the Scholze–Stix objection, which concerns step 1 itself.
