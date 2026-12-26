import Sol.Numeric
import Sol.Noisy
import Sol.Clear
import Sol.Ei4
import Sol.Norm6
import Sol.Lam

/-!
# Solution

Statements of `Defs.lean` that are fully proved carry the same name as in
`Challenge.lean`. Partial results on the remaining ones follow.
-/

namespace Emergence

/-! ## Proved -/

theorem clearCount : ClearCountStatement := clearCount_proof
theorem numeric : NumericStatement := numeric_proof
theorem e1 : E1Statement := e1_proof
theorem e2 : E2Statement := e2_proof
theorem e2Pos : E2PosStatement := e2Pos_proof

/-! ## Partial -/

/-- The first two rows of the EI table, checked by the kernel. -/
theorem eiTable_3_4 : count 3 EIEmergent = 12 ∧ count 4 EIEmergent = 120 :=
  ⟨eiCount3, eiCount4⟩

/-- The formula `1 − 1/n − n!/nⁿ` for `n = 2 … 6`, checked by the kernel. -/
theorem normCountUpTo_6 : NormCountUpTo 6 := by
  intro n h2 h6
  rcases Nat.lt_or_ge n 6 with h | h
  · exact normCountUpTo_5 n h2 (by omega)
  · obtain rfl : n = 6 := by omega
    rw [normCount6]; decide

/-- For every `n`, the formula follows from Cayley's formula. -/
theorem normCount_of_cayley' : CayleyStatement → NormCountStatement := normCount_of_cayley

/-- The likelihood-ratio identity for `n ≤ 3` at seven values of `r`. -/
theorem lamIdentity_samples_3 (n : ℕ) (hn : n ≤ 3) (f : Fin n → Fin n) :
    ∀ r ∈ lamSamples, lam f r = cycleProd f r := by
  interval_cases n
  · intro r _; simp [lam, cycleProd]
  · exact lam_samples 1 lamSamples_1 f
  · exact lam_samples 2 lamSamples_2 f
  · exact lam_samples 3 lamSamples_3 f

end Emergence
