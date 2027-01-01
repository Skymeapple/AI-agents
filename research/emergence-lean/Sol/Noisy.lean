import Defs

namespace Emergence

open Finset

/-- Common closed form of both EI values. -/
noncomputable def gEI (ε : ℝ) : ℝ :=
  ε / 2 * Real.logb 2 ε + (1 - ε / 2) * Real.logb 2 (2 - ε)

theorem EIs_macroK (ε : ℝ) : EIs (macroK ε) = gEI ε := by
  have hcol : ∀ b, (∑ z, macroK ε z b) = 1 := by
    intro b; cases b <;> simp [macroK] <;> ring
  have e1 : ε / 2 / (1 / 2) = ε := by ring
  have e2 : (ε / 2 + (1 - ε)) / (1 / 2) = 2 - ε := by ring
  unfold EIs
  simp only [hcol, Fintype.card_bool, Nat.cast_ofNat]
  simp only [Fintype.sum_bool, macroK, gEI, ne_eq, not_true_eq_false, ite_false,
    Bool.true_eq_false, Bool.false_eq_true, not_false_eq_true, ite_true, add_zero, e1, e2]
  ring

theorem microK_eq (m : ℕ) (ε : ℝ) (hm : 1 ≤ m) (x y : Bool × Fin m) :
    microK m ε x y = if x.1 ≠ y.1 then (2 - ε) / (2 * m) else ε / (2 * m) := by
  have : (m : ℝ) ≠ 0 := by positivity
  unfold microK
  split_ifs
  · field_simp; ring
  · ring

theorem EIs_microK (m : ℕ) (ε : ℝ) (hm : 1 ≤ m) : EIs (microK m ε) = gEI ε := by
  have hm0 : (m : ℝ) ≠ 0 := by positivity
  have hcard : (Fintype.card (Bool × Fin m) : ℝ) = 2 * m := by simp
  have hcol : ∀ y, (∑ z, microK m ε z y) = 1 := by
    intro y
    simp only [microK_eq m ε hm, Fintype.sum_prod_type, Fintype.sum_bool]
    rcases y with ⟨b, j⟩
    cases b <;> simp <;> field_simp <;> ring
  have hterm : ∀ x y : Bool × Fin m,
      microK m ε x y * Real.logb 2 (microK m ε x y / (1 / (2 * m))) =
        if x.1 ≠ y.1 then (2 - ε) / (2 * m) * Real.logb 2 (2 - ε)
        else ε / (2 * m) * Real.logb 2 ε := by
    intro x y
    rw [microK_eq m ε hm]
    split_ifs
    · congr 2; field_simp
    · congr 2; field_simp
  unfold EIs
  simp only [hcol, hcard, hterm, Fintype.sum_prod_type, Fintype.sum_bool, gEI]
  simp
  field_simp
  ring

theorem e1_proof : E1Statement := by
  intro m ε hm _ _
  rw [EIs_macroK, EIs_microK m ε hm]

theorem gEI_eq (ε : ℝ) (h0 : 0 ≤ ε) (h1 : ε ≤ 1) : gEI ε = 1 - h2 (ε / 2) := by
  have hl : Real.log 2 ≠ 0 := by have := Real.log_two_gt_d9; linarith
  unfold gEI h2 Real.binEntropy Real.logb
  rcases h0.eq_or_lt with rfl | hpos
  · norm_num
  · have ha : Real.log (ε / 2) = Real.log ε - Real.log 2 := Real.log_div hpos.ne' (by norm_num)
    have hb : Real.log (1 - ε / 2) = Real.log (2 - ε) - Real.log 2 := by
      rw [← Real.log_div (by linarith) (by norm_num)]; congr 1; ring
    rw [Real.log_inv, Real.log_inv, ha, hb]
    field_simp
    ring

theorem effS_macroK (ε : ℝ) : effS (macroK ε) = gEI ε := by
  unfold effS; rw [EIs_macroK]; simp

theorem effS_microK (m : ℕ) (ε : ℝ) (hm : 1 ≤ m) :
    effS (microK m ε) = gEI ε / Real.logb 2 (2 * m) := by
  unfold effS; rw [EIs_microK m ε hm]; simp

theorem e2_proof : E2Statement := by
  intro m ε hm h0 h1
  rw [effS_macroK, effS_microK m ε hm, ← gEI_eq ε h0 h1]
  ring

theorem e2Pos_proof : E2PosStatement := by
  intro m ε hm h0 h1
  rw [e2_proof m ε (by omega) h0 h1.le]
  have hl : 0 < Real.log 2 := by have := Real.log_two_gt_d9; linarith
  have hlog : 1 < Real.logb 2 (2 * m) := by
    rw [Real.lt_logb_iff_rpow_lt (by norm_num) (by positivity)]
    have : (2 : ℝ) ≤ m := by exact_mod_cast hm
    norm_num; linarith
  have hent : h2 (ε / 2) < 1 := by
    unfold h2
    rw [div_lt_one hl, Real.binEntropy_lt_log_two]
    intro h; linarith
  apply mul_pos (by linarith)
  have : 1 / Real.logb 2 (2 * m) < 1 := by
    rw [div_lt_one (by linarith)]; exact hlog
  linarith

end Emergence
