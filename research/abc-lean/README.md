# abc ⇒ downstream consequences, formalised in Lean 4

**This does not formalise Mochizuki's inter-universal Teichmüller (IUT) theory,
and it does not prove the abc conjecture.** It takes abc as a *hypothesis* and
machine-checks the classical chain of consequences that IUT, if correct, would
deliver. The step "IUT ⇒ abc" (IUTch IV, Thm 1.10 / Cor. 2.3 via IUTch III,
Cor. 3.12) is not formalised here. Its key step, Corollary 3.12, is what
Scholze and Stix dispute (2018), and no formal statement of it exists.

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
| `Audit.lean` | `#print axioms` for the main theorems |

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
