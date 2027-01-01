import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Normed.Ring.Units
import Mathlib.Analysis.Normed.Operator.Banach
import Mathlib.Analysis.SpecificLimits.Basic

/-! # Kantorovich's theorem on Newton's method -/

open Filter Topology Set Metric

namespace Thousand.Kantorovich

variable {X Y : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X] [NormedAddCommGroup Y] [NormedSpace ℝ Y]

/-- Taylor estimate for a map whose derivative is `M`-Lipschitz on a convex set. -/
lemma taylor {F : X → Y} {F' : X → X →L[ℝ] Y} {B : Set X} (hB : Convex ℝ B) {M : ℝ}
    (hF : ∀ x ∈ B, HasFDerivWithinAt F (F' x) B x) (hL : ∀ x ∈ B, ∀ y ∈ B, ‖F' x - F' y‖ ≤ M * ‖x - y‖)
    {x y : X} (hx : x ∈ B) (hy : y ∈ B) : ‖F y - F x - F' x (y - x)‖ ≤ M / 2 * ‖y - x‖ ^ 2 := by
  let c : ℝ → X := fun t => x + t • (y - x)
  have hc : ∀ t ∈ Icc (0 : ℝ) 1, c t ∈ B := fun t ht => hB.add_smul_sub_mem hx hy ht
  have hcd : ∀ t, HasDerivAt c (y - x) t := fun t => by
    have := ((hasDerivAt_id t).smul_const (y - x)).const_add x
    rw [one_smul] at this; exact this
  let g : ℝ → Y := fun t => F (c t) - F x - t • F' x (y - x)
  have hg : ∀ t ∈ Icc (0 : ℝ) 1, HasDerivWithinAt g (F' (c t) (y - x) - F' x (y - x)) (Icc 0 1) t :=
    fun t ht => by
      have h1 := (hF _ (hc t ht)).comp_hasDerivWithinAt t (hcd t).hasDerivWithinAt hc
      have h2 := (h1.sub_const (F x)).sub ((hasDerivWithinAt_id t _).smul_const (F' x (y - x)))
      rw [one_smul] at h2; exact h2
  have h1 := image_norm_le_of_norm_deriv_right_le_deriv_boundary (f := g) (a := 0) (b := 1)
    (f' := fun t => F' (c t) (y - x) - F' x (y - x))
    (B := fun t => M / 2 * ‖y - x‖ ^ 2 * t ^ 2) (B' := fun t => M * ‖y - x‖ ^ 2 * t)
    (fun t ht => (hg t ht).continuousWithinAt)
    (fun t ht => (hg t (Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin
      (mem_of_superset (Icc_mem_nhdsGE ht.2) (Icc_subset_Icc_left ht.1)))
    (by simp [g, c])
    (fun t => by
      have := (hasDerivAt_id t |>.pow 2).const_mul (M / 2 * ‖y - x‖ ^ 2)
      refine this.congr_deriv ?_
      simp; ring)
    (fun t ht => by
      have h3 := hL _ (hc t (Ico_subset_Icc_self ht)) x hx
      change ‖(F' (c t) - F' x) (y - x)‖ ≤ _
      calc ‖(F' (c t) - F' x) (y - x)‖ ≤ ‖F' (c t) - F' x‖ * ‖y - x‖ := ContinuousLinearMap.le_opNorm _ _
        _ ≤ M * ‖c t - x‖ * ‖y - x‖ := by gcongr
        _ = M * ‖y - x‖ ^ 2 * t := by
            simp only [c, add_sub_cancel_left, norm_smul, Real.norm_eq_abs, abs_of_nonneg ht.1]; ring)
    (right_mem_Icc.2 zero_le_one)
  simpa [g, c] using h1

/-- An operator close to an invertible one is invertible. -/
lemma exists_inverse [CompleteSpace X] (A : X ≃L[ℝ] Y) (B : X →L[ℝ] Y) {b d : ℝ}
    (hb : ‖(A.symm : Y →L[ℝ] X)‖ ≤ b) (hd : ‖B - A‖ ≤ d) (hbd : b * d ≤ 1 / 2) :
    ∃ B' : X ≃L[ℝ] Y, (B' : X →L[ℝ] Y) = B ∧ ‖(B'.symm : Y →L[ℝ] X)‖ ≤ 2 * b := by
  have hb0 : 0 ≤ b := (norm_nonneg _).trans hb
  let t : X →L[ℝ] X := (A.symm : Y →L[ℝ] X).comp ((A : X →L[ℝ] Y) - B)
  have ht : ‖t‖ ≤ 1 / 2 := by
    refine (ContinuousLinearMap.opNorm_comp_le _ _).trans ((mul_le_mul hb ?_ (norm_nonneg _) hb0).trans hbd)
    rw [norm_sub_rev]; exact hd
  let U := Units.oneSub t (ht.trans_lt (by norm_num))
  let B' : X ≃L[ℝ] Y := (ContinuousLinearEquiv.unitsEquiv ℝ X U).trans A
  have hB' : ∀ x, B' x = B x := fun x => by
    change A (x - A.symm (A x - B x)) = B x
    rw [map_sub, A.apply_symm_apply, sub_sub_cancel]
  refine ⟨B', ContinuousLinearMap.ext hB', ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun y => ?_⟩
  obtain ⟨x, rfl⟩ := B'.surjective y
  change ‖B'.symm (B' x)‖ ≤ _
  rw [B'.symm_apply_apply, hB']
  have h1 : x = A.symm (B x) + t x := by
    change x = A.symm (B x) + A.symm (A x - B x)
    rw [← map_add, add_sub_cancel, A.symm_apply_apply]
  have h2 : ‖x‖ ≤ b * ‖B x‖ + 1 / 2 * ‖x‖ := by
    calc ‖x‖ = ‖A.symm (B x) + t x‖ := by rw [← h1]
      _ ≤ ‖A.symm (B x)‖ + ‖t x‖ := norm_add_le _ _
      _ ≤ _ := add_le_add ((A.symm : Y →L[ℝ] X).le_of_opNorm_le hb _) (t.le_of_opNorm_le ht _)
  linarith

/-- Newton's sequence `x_{n+1} = x_n - F'(x_n)⁻¹ F(x_n)` (Mathlib's `inverse` is `0` for operators that are not
invertible; the theorem shows that this case does not occur). -/
noncomputable def newton (F : X → Y) (F' : X → X →L[ℝ] Y) (x₀ : X) : ℕ → X
  | 0 => x₀
  | n + 1 => newton F F' x₀ n - (F' (newton F F' x₀ n)).inverse (F (newton F F' x₀ n))

/-- Q2226698, **Kantorovich theorem**: let `F : X → Y` be a map between real Banach spaces, `x₀` a point at
which the derivative `F' x₀` is invertible, `x₁ = x₀ - F'(x₀)⁻¹ F(x₀)` the first Newton step, of length
`η = ‖x₁ - x₀‖`, and `B` the closed ball with centre `x₁` and radius `η`. Assume that `F` is differentiable on
`B` with derivative `F'`, that `F'` is `M`-Lipschitz on `B` and that `M ‖F'(x₀)⁻¹‖ η ≤ 1/2`. Then all
derivatives at the points of the Newton sequence are invertible, the sequence stays in `B` and converges to
a point `x`, with `‖x_n - x‖ ≤ 2 η / 2^n`, and `x` is the only zero of `F` in `B`. -/
theorem kantorovich [CompleteSpace X] [CompleteSpace Y] {F : X → Y} {F' : X → X →L[ℝ] Y} {x₀ : X} {M : ℝ}
    (A : X ≃L[ℝ] Y) (hA : (A : X →L[ℝ] Y) = F' x₀) {B : Set X}
    (hB : B = closedBall (newton F F' x₀ 1) ‖newton F F' x₀ 1 - x₀‖)
    (hF : ∀ x ∈ B, HasFDerivWithinAt F (F' x) B x) (hL : ∀ x ∈ B, ∀ y ∈ B, ‖F' x - F' y‖ ≤ M * ‖x - y‖)
    (hM : M * ‖(A.symm : Y →L[ℝ] X)‖ * ‖newton F F' x₀ 1 - x₀‖ ≤ 1 / 2) :
    (∀ n, (F' (newton F F' x₀ n)).IsInvertible ∧ newton F F' x₀ n ∈ B) ∧
    ∃ x ∈ B, Tendsto (newton F F' x₀) atTop (𝓝 x) ∧
      (∀ n, ‖newton F F' x₀ n - x‖ ≤ 2 * ‖newton F F' x₀ 1 - x₀‖ / 2 ^ n) ∧
      F x = 0 ∧ ∀ y ∈ B, F y = 0 → y = x := by
  obtain ⟨u, hu⟩ : ∃ u, u = newton F F' x₀ := ⟨_, rfl⟩
  have hu0 : u 0 = x₀ := by rw [hu]; rfl
  have hus : ∀ n, u (n + 1) = u n - (F' (u n)).inverse (F (u n)) := fun n => by rw [hu]; rfl
  rw [← hu] at hB hM ⊢
  obtain ⟨η, hη⟩ : ∃ η, η = ‖u 1 - x₀‖ := ⟨_, rfl⟩
  obtain ⟨β, hβ⟩ : ∃ β, β = ‖(A.symm : Y →L[ℝ] X)‖ := ⟨_, rfl⟩
  rw [← hη] at hB hM ⊢
  rw [← hβ] at hM
  have hη0 : 0 ≤ η := hη ▸ norm_nonneg _
  have hβ0 : 0 ≤ β := hβ ▸ norm_nonneg _
  have hconv : Convex ℝ B := hB ▸ convex_closedBall _ _
  have hx0B : x₀ ∈ B := by rw [hB, mem_closedBall, dist_comm, dist_eq_norm, ← hη]
  -- `M` may be taken nonnegative
  wlog hM0 : 0 ≤ M generalizing M
  · exact this (M := 0) (fun x hx y hy => (hL x hx y hy).trans
      (mul_le_mul_of_nonneg_right (not_le.1 hM0).le (norm_nonneg _))) (by norm_num) le_rfl
  have hstep : ∀ n (A' : X ≃L[ℝ] Y), (A' : X →L[ℝ] Y) = F' (u n) → u (n + 1) = u n - A'.symm (F (u n)) :=
    fun n A' h => by rw [hus, ← h, ContinuousLinearMap.inverse_equiv]; rfl
  have key : ∀ n, u n ∈ B ∧ ‖u (n + 1) - u n‖ ≤ η / 2 ^ n ∧ closedBall (u (n + 1)) (η / 2 ^ n) ⊆ B ∧
      ∃ A' : X ≃L[ℝ] Y, (A' : X →L[ℝ] Y) = F' (u n) ∧ ‖(A'.symm : Y →L[ℝ] X)‖ ≤ 2 ^ n * β := by
    intro n
    induction n with
    | zero =>
      refine ⟨hu0 ▸ hx0B, ?_, ?_, A, by rw [hu0, hA], by simp [hβ]⟩
      · rw [hu0, hη]; simp
      · simp [hB]
    | succ n ih =>
      obtain ⟨h1, h2, h3, A₁, hA₁, hn₁⟩ := ih
      have hpow : (0 : ℝ) < 2 ^ n := by positivity
      have hr : 0 ≤ η / 2 ^ n := by positivity
      have h1' : u (n + 1) ∈ B := h3 (mem_closedBall_self hr)
      have hd : ‖F' (u (n + 1)) - A₁‖ ≤ M * (η / 2 ^ n) := by
        rw [hA₁]; exact (hL _ h1' _ h1).trans (by gcongr)
      have hbd : 2 ^ n * β * (M * (η / 2 ^ n)) ≤ 1 / 2 := by
        rw [show 2 ^ n * β * (M * (η / 2 ^ n)) = M * β * η by field_simp]; exact hM
      obtain ⟨A₂, hA₂, hn₂⟩ := exists_inverse A₁ _ hn₁ hd hbd
      have hn₂ : ‖(A₂.symm : Y →L[ℝ] X)‖ ≤ 2 ^ (n + 1) * β := hn₂.trans_eq (by ring)
      have hF1 : ‖F (u (n + 1))‖ ≤ M / 2 * (η / 2 ^ n) ^ 2 := by
        have h4 := taylor hconv hF hL h1 h1'
        have h5 : F' (u n) (u (n + 1) - u n) = -F (u n) := by
          rw [hstep n A₁ hA₁, ← hA₁, sub_sub_cancel_left, map_neg]
          exact congrArg Neg.neg (A₁.apply_symm_apply _)
        rw [h5, sub_neg_eq_add, sub_add_cancel] at h4
        exact h4.trans (by gcongr)
      have h4 : ‖u (n + 1 + 1) - u (n + 1)‖ ≤ η / 2 ^ (n + 1) := by
        rw [hstep _ A₂ hA₂, sub_sub_cancel_left, norm_neg]
        calc ‖A₂.symm (F (u (n + 1)))‖ ≤ 2 ^ (n + 1) * β * ‖F (u (n + 1))‖ :=
              (A₂.symm : Y →L[ℝ] X).le_of_opNorm_le hn₂ _
          _ ≤ 2 ^ (n + 1) * β * (M / 2 * (η / 2 ^ n) ^ 2) := by gcongr
          _ = M * β * η * (η / 2 ^ n) := by rw [pow_succ]; field_simp
          _ ≤ 1 / 2 * (η / 2 ^ n) := by gcongr
          _ = _ := by rw [pow_succ]; field_simp
      refine ⟨h1', h4, fun y hy => h3 ?_, A₂, hA₂, hn₂⟩
      rw [mem_closedBall, dist_eq_norm] at hy ⊢
      have h5 : η / 2 ^ n = η / 2 ^ (n + 1) + η / 2 ^ (n + 1) := by rw [pow_succ]; field_simp; norm_num
      calc ‖y - u (n + 1)‖ ≤ ‖y - u (n + 1 + 1)‖ + ‖u (n + 1 + 1) - u (n + 1)‖ :=
            norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ ≤ _ := by rw [h5]; exact add_le_add hy h4
  have hdist : ∀ n, dist (u n) (u (n + 1)) ≤ 2 * η / 2 / 2 ^ n := fun n => by
    rw [dist_comm, dist_eq_norm]; exact (key n).2.1.trans_eq (by ring)
  obtain ⟨x, hx⟩ := cauchySeq_tendsto_of_complete (cauchySeq_of_le_geometric_two hdist)
  have hBc : IsClosed B := hB ▸ isClosed_closedBall
  have hxB : x ∈ B := hBc.mem_of_tendsto hx (Eventually.of_forall fun n => (key n).1)
  have hlim : Tendsto (fun n : ℕ => η / 2 ^ n) atTop (𝓝 0) := by
    have := (tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)).const_mul η
    simpa [div_eq_mul_inv] using this
  have hFx : F x = 0 := by
    have h1 : Tendsto (fun n => F (u (n + 1))) atTop (𝓝 (F x)) := by
      have h2 : Tendsto (fun n => u (n + 1)) atTop (𝓝[B] x) :=
        tendsto_nhdsWithin_iff.2 ⟨hx.comp (tendsto_add_atTop_nat 1), Eventually.of_forall fun n => (key _).1⟩
      exact (hF x hxB).continuousWithinAt.tendsto.comp h2
    refine tendsto_nhds_unique h1 (squeeze_zero_norm (a := fun n : ℕ => M / 2 * (η / 2 ^ n) ^ 2) (fun n => ?_)
      (by simpa using (hlim.pow 2).const_mul (M / 2)))
    obtain ⟨A₁, hA₁, -⟩ := (key n).2.2.2
    have h4 := taylor hconv hF hL (key n).1 (key (n + 1)).1
    have h5 : F' (u n) (u (n + 1) - u n) = -F (u n) := by
      rw [hstep n A₁ hA₁, ← hA₁, sub_sub_cancel_left, map_neg]
      exact congrArg Neg.neg (A₁.apply_symm_apply _)
    rw [h5, sub_neg_eq_add, sub_add_cancel] at h4
    have := (key n).2.1
    exact h4.trans (by gcongr)
  refine ⟨fun n => ⟨?_, (key n).1⟩, x, hxB, hx, fun n => ?_, hFx, fun y hy hFy => ?_⟩
  · obtain ⟨A₁, hA₁, -⟩ := (key n).2.2.2; exact ⟨A₁, hA₁⟩
  · rw [← dist_eq_norm]; exact dist_le_of_le_geometric_two_of_tendsto hdist hx n
  · have hy' : ∀ n, ‖y - u (n + 1)‖ ≤ η / 2 ^ n := by
      intro n
      induction n with
      | zero => rw [hB, mem_closedBall, dist_eq_norm] at hy; simpa using hy
      | succ n ih =>
        obtain ⟨A₂, hA₂, hn₂⟩ := (key (n + 1)).2.2.2
        have h4 := taylor hconv hF hL (key (n + 1)).1 hy
        have h5 : y - u (n + 1 + 1) = -A₂.symm (F y - F (u (n + 1)) - F' (u (n + 1)) (y - u (n + 1))) := by
          rw [hstep _ A₂ hA₂, ← hA₂, map_sub, map_sub, hFy, map_zero]
          change _ = -(0 - _ - A₂.symm (A₂ _))
          rw [A₂.symm_apply_apply]; abel
        rw [h5, norm_neg]
        calc _ ≤ 2 ^ (n + 1) * β * _ := (A₂.symm : Y →L[ℝ] X).le_of_opNorm_le hn₂ _
          _ ≤ 2 ^ (n + 1) * β * (M / 2 * (η / 2 ^ n) ^ 2) := by gcongr; exact h4.trans (by gcongr)
          _ = M * β * η * (η / 2 ^ n) := by rw [pow_succ]; field_simp
          _ ≤ 1 / 2 * (η / 2 ^ n) := by gcongr
          _ = _ := by rw [pow_succ]; field_simp
    have h1 : Tendsto (fun n => u (n + 1)) atTop (𝓝 y) := by
      rw [tendsto_iff_norm_sub_tendsto_zero]
      exact squeeze_zero (fun n => norm_nonneg _) (fun n => by rw [norm_sub_rev]; exact hy' n) hlim
    exact tendsto_nhds_unique h1 (hx.comp (tendsto_add_atTop_nat 1))

end Thousand.Kantorovich
