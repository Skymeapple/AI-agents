import Mathlib

/-!
# Statements: the *abc* conjecture and the consequences derived from it

This file contains only definitions. Nothing here is proved or assumed.
It is the one file a reviewer must read to know what the rest of the
project claims.

`radical` and `ABC` are copied verbatim from google-deepmind/formal-conjectures,
`FormalConjectures/Wikipedia/ABC.lean` at commit
8f887c20fab71e8d11e27b45393c615fafe8b678 (Apache-2.0), so that results proved
here apply to that statement unchanged (see `Tests.lean`, section "cross-check").
-/

namespace ABCChain

/-- The radical of `n`: the product of the distinct primes dividing `n`
(with `radical 0 = 1`). -/
def radical (n : ℕ) : ℕ := n.primeFactors.prod id

/-- **The *abc* conjecture** (Masser–Oesterlé), finite-exceptions form:
for every `ε > 0` only finitely many triples of pairwise coprime positive
integers with `a + b = c` satisfy `c > rad(abc)^(1+ε)`. -/
def ABC : Prop :=
  ∀ ε : ℝ, 0 < ε →
    {(a, b, c) : ℕ × ℕ × ℕ | 0 < a ∧ 0 < b ∧ 0 < c ∧ ({a, b, c} : Set ℕ).Pairwise Nat.Coprime ∧
      a + b = c ∧ (radical (a * b * c) : ℝ) ^ (1 + ε) < c}.Finite

/-- **The *abc* conjecture**, constant form: for every `ε > 0` there is `K`
with `c < K · rad(abc)^(1+ε)` for every coprime triple with `a + b = c`. -/
def ABCConst : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → 0 < c →
    ({a, b, c} : Set ℕ).Pairwise Nat.Coprime → a + b = c →
      (c : ℝ) < K * (radical (a * b * c) : ℝ) ^ (1 + ε)

/-- The same inequality for one fixed `ε` and one fixed constant `K`:
the input of the effective Fermat bound `ABCChain.flt_of_abc_at_one`. -/
def ABCAt (ε K : ℝ) : Prop :=
  ∀ a b c : ℕ, 0 < a → 0 < b → 0 < c →
    ({a, b, c} : Set ℕ).Pairwise Nat.Coprime → a + b = c →
      (c : ℝ) < K * (radical (a * b * c) : ℝ) ^ (1 + ε)

/-- Fermat's Last Theorem holds for every sufficiently large exponent.
(`FermatLastTheoremFor n` is Mathlib's: `aⁿ + bⁿ ≠ cⁿ` for nonzero naturals.) -/
def FLTEventually : Prop := ∀ᶠ n in Filter.atTop, FermatLastTheoremFor n

/-- Solutions `(a, b, c, m, n, k)` of `a^m + b^n = c^k` with `a, b, c` positive
and pairwise coprime, `m, n, k` positive and `1/m + 1/n + 1/k < 1`. -/
def FermatCatalanSolutions : Set (ℕ × ℕ × ℕ × ℕ × ℕ × ℕ) :=
  {(a, b, c, m, n, k) : ℕ × ℕ × ℕ × ℕ × ℕ × ℕ |
    0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < m ∧ 0 < n ∧ 0 < k ∧
    a.Coprime b ∧ b.Coprime c ∧ a.Coprime c ∧
    a ^ m + b ^ n = c ^ k ∧ (1 / m + 1 / n + 1 / k : ℝ) < 1}

/-- **Fermat–Catalan conjecture**: only finitely many distinct values
`(a^m, b^n, c^k)` arise from `FermatCatalanSolutions`. (The exponents
cannot be bounded: `1 + 2³ = 3²` gives `1^m + 2³ = 3²` for every `m ≥ 7`.) -/
def FermatCatalan : Prop :=
  ((fun s : ℕ × ℕ × ℕ × ℕ × ℕ × ℕ => (s.1 ^ s.2.2.2.1, s.2.1 ^ s.2.2.2.2.1, s.2.2.1 ^ s.2.2.2.2.2))
    '' FermatCatalanSolutions).Finite

end ABCChain
