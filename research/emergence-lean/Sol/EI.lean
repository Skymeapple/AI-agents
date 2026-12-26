import Sol.Enum

namespace Emergence

open Finset

variable {n : ℕ}

/-- `Σ_b D_b ln D_b`. -/
noncomputable def slog (f p : Fin n → Fin n) : ℝ :=
  ∑ b, (indeg f p b : ℝ) * Real.log (indeg f p b)

/-- `Π_b D_b ^ (D_b · e)`, with `0 ^ 0 = 1`. -/
def natProd (f p : Fin n → Fin n) (e : ℕ) : ℕ :=
  ∏ b, indeg f p b ^ (indeg f p b * e)

theorem natProd_pos (f p : Fin n → Fin n) (e : ℕ) : 0 < natProd f p e := by
  unfold natProd
  apply Finset.prod_pos
  intro b _
  rcases Nat.eq_zero_or_pos (indeg f p b) with h | h
  · simp [h]
  · positivity

theorem log_natProd (f p : Fin n → Fin n) (e : ℕ) :
    Real.log (natProd f p e) = e * slog f p := by
  unfold natProd slog
  rw [Nat.cast_prod, Real.log_prod]
  · rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro b _
    rw [Nat.cast_pow, Real.log_pow]
    push_cast; ring
  · intro b _
    rcases Nat.eq_zero_or_pos (indeg f p b) with h | h
    · simp [h]
    · positivity

theorem EI_eq (f p : Fin n → Fin n) :
    EI f p = (Real.log #(blocks p) - slog f p / #(blocks p)) / Real.log 2 := by
  unfold EI slog Real.logb
  have : ∑ b, (indeg f p b : ℝ) * (Real.log (indeg f p b) / Real.log 2) =
      (∑ b, (indeg f p b : ℝ) * Real.log (indeg f p b)) / Real.log 2 := by
    rw [Finset.sum_div]; apply Finset.sum_congr rfl; intro b _; ring
  rw [this]
  ring

theorem blocks_id : #(blocks (id : Fin n → Fin n)) = n := by
  simp [blocks]

theorem blocks_id' : #(blocks (id : Fin n → Fin n)) = n := blocks_id

/-- The comparison of two EI values is a comparison of two natural numbers. -/
theorem EI_lt_iff (f p : Fin n → Fin n) (hn : 0 < n) :
    EI f id < EI f p ↔
      n ^ (n * #(blocks p)) * natProd f p n < #(blocks p) ^ (n * #(blocks p)) * natProd f id #(blocks p) := by
  have hk : 0 < #(blocks p) := by
    unfold blocks
    exact Finset.card_pos.mpr ⟨p ⟨0, hn⟩, by simp⟩
  set k := #(blocks p) with hkdef
  have hL : 0 < Real.log 2 := by have := Real.log_two_gt_d9; linarith
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hkR : (0 : ℝ) < k := by exact_mod_cast hk
  have hP1 := natProd_pos f p n
  have hP2 := natProd_pos f id k
  have hP1' : (0 : ℝ) < natProd f p n := by exact_mod_cast hP1
  have hP2' : (0 : ℝ) < natProd f id k := by exact_mod_cast hP2
  have hnat : (n ^ (n * k) * natProd f p n < k ^ (n * k) * natProd f id k) ↔
      (n * k) * Real.log n + n * slog f p < (n * k) * Real.log k + k * slog f id := by
    rw [← Nat.cast_lt (α := ℝ)]
    push_cast
    rw [← Real.log_lt_log_iff (by positivity) (by positivity),
      Real.log_mul (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity),
      Real.log_pow, Real.log_pow, log_natProd, log_natProd]
    push_cast
    rfl
  have key : (Real.log k - slog f p / k) / Real.log 2 - (Real.log n - slog f id / n) / Real.log 2 =
      ((n * k * Real.log k + k * slog f id) - (n * k * Real.log n + n * slog f p)) /
        (n * k * Real.log 2) := by
    field_simp
    ring
  rw [hnat, EI_eq, EI_eq, blocks_id, ← sub_pos, key, div_pos_iff_of_pos_right (by positivity),
    sub_pos]

instance (f p : Fin n → Fin n) : Decidable (Exact f p) := by unfold Exact; infer_instance

/-- The integer inequality equivalent to `EI f id < EI f p`. -/
def EIGain (f p : Fin n → Fin n) : Prop :=
  n ^ (n * #(blocks p)) * natProd f p n < #(blocks p) ^ (n * #(blocks p)) * natProd f id #(blocks p)

instance (f p : Fin n → Fin n) : Decidable (EIGain f p) := by unfold EIGain; infer_instance

/-- Decidable form of `EIEmergent`, enumerating labellings as digits. -/
def EIEmergentNat (n : ℕ) [NeZero n] (f : Fin n → Fin n) : Prop :=
  ∃ j ∈ range (n ^ n), Exact f (dec n j) ∧ EIGain f (dec n j)

instance (n : ℕ) [NeZero n] (f : Fin n → Fin n) : Decidable (EIEmergentNat n f) := by
  unfold EIEmergentNat; infer_instance

theorem eiEmergent_iff (n : ℕ) [NeZero n] (f : Fin n → Fin n) :
    EIEmergent f ↔ EIEmergentNat n f := by
  unfold EIEmergent EIEmergentNat
  rw [exists_map_iff]
  simp only [EI_lt_iff f _ (NeZero.pos n), EIGain]

theorem count_EI (n : ℕ) [NeZero n] :
    count n EIEmergent = ∑ i ∈ range (n ^ n), if EIEmergentNat n (dec n i) then 1 else 0 := by
  classical
  rw [← card_filter_map]
  unfold count
  congr 1
  ext f
  simp [eiEmergent_iff]

theorem eiCount3 : count 3 EIEmergent = 12 := by
  rw [count_EI]; decide +kernel

end Emergence
