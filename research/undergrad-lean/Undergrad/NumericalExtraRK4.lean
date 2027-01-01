import Mathlib
import Undergrad.EulerOneStep

/-! # The classical Runge-Kutta method of order four (entry 165) -/

set_option linter.unusedSectionVars false

namespace Undergrad.Euler

open Set Filter Topology Finset Asymptotics

section Method

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Second stage of the classical Runge-Kutta method. -/
noncomputable def rkK2 (v : ℝ → E → E) (t : ℝ) (x : E) (h : ℝ) : E :=
  v (t + h / 2) (x + (h / 2) • v t x)

/-- Third stage. -/
noncomputable def rkK3 (v : ℝ → E → E) (t : ℝ) (x : E) (h : ℝ) : E :=
  v (t + h / 2) (x + (h / 2) • rkK2 v t x h)

/-- Fourth stage. -/
noncomputable def rkK4 (v : ℝ → E → E) (t : ℝ) (x : E) (h : ℝ) : E :=
  v (t + h) (x + h • rkK3 v t x h)

/-- The increment function of the **classical Runge-Kutta method**
`(k₁ + 2 k₂ + 2 k₃ + k₄) / 6`. -/
noncomputable def rk4 (v : ℝ → E → E) (t : ℝ) (x : E) (h : ℝ) : E :=
  (1 / 6 : ℝ) • (v t x + (2 : ℝ) • rkK2 v t x h + (2 : ℝ) • rkK3 v t x h + rkK4 v t x h)

lemma lipschitz_stage {f k : E → E} {K A h H : ℝ} (hK : 0 ≤ K) (hh : 0 ≤ h)
    (hH : h ≤ H) (hf : ∀ x z, ‖f x - f z‖ ≤ K * ‖x - z‖) (hk : ∀ x z, ‖k x - k z‖ ≤ A * ‖x - z‖)
    (x z : E) : ‖f (x + h • k x) - f (z + h • k z)‖ ≤ K * (1 + H * A) * ‖x - z‖ := by
  have h1 : ‖x + h • k x - (z + h • k z)‖ ≤ (1 + H * A) * ‖x - z‖ := by
    have e : x + h • k x - (z + h • k z) = (x - z) + h • (k x - k z) := by module
    rw [e]
    refine (norm_add_le _ _).trans ?_
    rw [norm_smul, Real.norm_of_nonneg hh]
    have : h * ‖k x - k z‖ ≤ H * (A * ‖x - z‖) :=
      mul_le_mul hH (hk x z) (norm_nonneg _) (hh.trans hH)
    linarith
  exact (hf _ _).trans ((mul_le_mul_of_nonneg_left h1 hK).trans_eq (by ring))

/-- The increment function is Lipschitz in space, uniformly for `0 ≤ h ≤ H`. -/
lemma rk4_lipschitz (K : NNReal) {H : ℝ} (hH : 0 ≤ H) : ∃ L : NNReal, ∀ (v : ℝ → E → E) (t h : ℝ),
    0 ≤ h → h ≤ H → LipschitzWith K (v t) → LipschitzWith K (v (t + h / 2)) →
    LipschitzWith K (v (t + h)) → LipschitzWith L fun x => rk4 v t x h := by
  set A₂ : ℝ := K * (1 + H * K) with hA₂
  set A₃ : ℝ := K * (1 + H * A₂) with hA₃
  set A₄ : ℝ := K * (1 + H * A₃) with hA₄
  have hK := K.coe_nonneg
  have h2 : 0 ≤ A₂ := by positivity
  have h3 : 0 ≤ A₃ := by positivity
  have h4 : 0 ≤ A₄ := by positivity
  refine ⟨⟨(K + 2 * A₂ + 2 * A₃ + A₄) / 6, by positivity⟩, fun v t h hh hhH l1 l2 l3 => ?_⟩
  have c1 := fun x z => l1.norm_sub_le x z
  have c2 := lipschitz_stage (H := H) (h := h / 2) hK (by positivity) (by linarith) l2.norm_sub_le c1
  have c3 := lipschitz_stage (H := H) (h := h / 2) hK (by positivity) (by linarith) l2.norm_sub_le c2
  have c4 := lipschitz_stage (H := H) (h := h) hK hh hhH l3.norm_sub_le c3
  refine LipschitzWith.of_dist_le_mul fun x z => ?_
  rw [dist_eq_norm, dist_eq_norm]
  have e : rk4 v t x h - rk4 v t z h = (1 / 6 : ℝ) • ((v t x - v t z) +
      (2 : ℝ) • (rkK2 v t x h - rkK2 v t z h) + (2 : ℝ) • (rkK3 v t x h - rkK3 v t z h) +
      (rkK4 v t x h - rkK4 v t z h)) := by unfold rk4; module
  rw [e, norm_smul]
  have d1 := c1 x z
  have d2 : ‖rkK2 v t x h - rkK2 v t z h‖ ≤ A₂ * ‖x - z‖ := c2 x z
  have d3 : ‖rkK3 v t x h - rkK3 v t z h‖ ≤ A₃ * ‖x - z‖ := c3 x z
  have d4 : ‖rkK4 v t x h - rkK4 v t z h‖ ≤ A₄ * ‖x - z‖ := c4 x z
  have n2 : ‖(2 : ℝ) • (rkK2 v t x h - rkK2 v t z h)‖ = 2 * ‖rkK2 v t x h - rkK2 v t z h‖ := by
    rw [norm_smul]; norm_num
  have n3 : ‖(2 : ℝ) • (rkK3 v t x h - rkK3 v t z h)‖ = 2 * ‖rkK3 v t x h - rkK3 v t z h‖ := by
    rw [norm_smul]; norm_num
  have n := norm_add₃_le (a := v t x - v t z) (b := (2 : ℝ) • (rkK2 v t x h - rkK2 v t z h))
    (c := (2 : ℝ) • (rkK3 v t x h - rkK3 v t z h))
  have n' := norm_add_le ((v t x - v t z) + (2 : ℝ) • (rkK2 v t x h - rkK2 v t z h) +
    (2 : ℝ) • (rkK3 v t x h - rkK3 v t z h)) (rkK4 v t x h - rkK4 v t z h)
  rw [n2, n3] at n
  change _ ≤ (K + 2 * A₂ + 2 * A₃ + A₄) / 6 * ‖x - z‖
  rw [show ‖(1 / 6 : ℝ)‖ = 1 / 6 by norm_num]
  nlinarith

/-! ### Taylor expansions with uniform remainders -/

/-- Taylor's formula for a chain of derivatives `d 0, d 1, …, d n` with `d n` bounded. -/
lemma taylor_chain {t₀ T M : ℝ} (n : ℕ) {d : ℕ → ℝ → E}
    (hd : ∀ i < n, ∀ t ∈ Icc t₀ T, HasDerivWithinAt (d i) (d (i + 1) t) (Icc t₀ T) t)
    (hM : ∀ t ∈ Icc t₀ T, ‖d n t‖ ≤ M) {c : ℝ} (hc : t₀ ≤ c) :
    ∀ s ∈ Icc c T, ‖d 0 s - ∑ i ∈ range n, ((s - c) ^ i / i.factorial) • d i c‖ ≤
      M * (s - c) ^ n / n.factorial := by
  induction n generalizing d with
  | zero => intro s hs; simpa using hM s ⟨hc.trans hs.1, hs.2⟩
  | succ n ih =>
    have h1 := ih (d := fun i => d (i + 1)) (fun i hi => hd (i + 1) (by omega)) hM
    have hsub : Icc c T ⊆ Icc t₀ T := Icc_subset_Icc hc le_rfl
    have hterm : ∀ (i : ℕ) (s : ℝ), HasDerivAt (fun s : ℝ => ((s - c) ^ (i + 1) / (i + 1).factorial) •
        d (i + 1) c) (((s - c) ^ i / i.factorial) • d (i + 1) c) s := fun i s => by
      have h2 := (((hasDerivAt_id s).sub_const c).pow (i + 1)).div_const ((i + 1).factorial : ℝ)
      refine (h2.congr_deriv ?_).smul_const _
      have : (i.factorial : ℝ) ≠ 0 := by positivity
      have : (i : ℝ) + 1 ≠ 0 := by positivity
      simp only [id, Nat.add_sub_cancel, Nat.factorial_succ]; push_cast; field_simp
    have h3 := integrate_bound (F := fun s => d 0 s - d 0 c - ∑ i ∈ range n,
        ((s - c) ^ (i + 1) / (i + 1).factorial) • d (i + 1) c)
      (F' := fun s => d 1 s - ∑ i ∈ range n, ((s - c) ^ i / i.factorial) • d (i + 1) c)
      (A := M / n.factorial) (c := c) (d := T) n (by simp) (fun s hs => by
        have h4 := ((hd 0 (by omega) s (hsub hs)).mono hsub).sub_const (d 0 c)
        have h5 := HasDerivAt.fun_sum (u := range n) fun i _ => hterm i s
        exact h4.sub h5.hasDerivWithinAt)
      (fun s hs => (h1 s hs).trans_eq (by ring))
    intro s hs
    have h4 := h3 s hs
    rw [sum_range_succ', ← sub_sub, sub_right_comm]
    simp only [pow_zero, Nat.factorial_zero, Nat.cast_one, div_one, one_smul]
    refine h4.trans_eq ?_
    rw [Nat.factorial_succ]; push_cast
    have : (n.factorial : ℝ) ≠ 0 := by positivity
    field_simp

/-! ### Calculus of orders in the step -/

/-- `F(c, h)` is of order `h^n`, uniformly for `(c, h)` in `S`. -/
def Ob {G : Type*} [NormedAddCommGroup G] (S : Set (ℝ × ℝ)) (n : ℕ) (F : ℝ × ℝ → G) : Prop :=
  ∃ C : ℝ, 0 ≤ C ∧ ∀ p ∈ S, ‖F p‖ ≤ C * p.2 ^ n

section Ob

variable {S : Set (ℝ × ℝ)} {n m : ℕ} {F G : ℝ × ℝ → E} {H : ℝ}

lemma Ob.congr (hF : Ob S n F) (h : ∀ p ∈ S, G p = F p) : Ob S n G := by
  obtain ⟨C, hC, hb⟩ := hF
  exact ⟨C, hC, fun p hp => by rw [h p hp]; exact hb p hp⟩

lemma Ob.add (hF : Ob S n F) (hG : Ob S n G) :
    Ob S n fun p => F p + G p := by
  obtain ⟨C, hC, hb⟩ := hF
  obtain ⟨D, hD, hd⟩ := hG
  exact ⟨C + D, by positivity, fun p hp => (norm_add_le _ _).trans
    ((add_le_add (hb p hp) (hd p hp)).trans_eq (by ring))⟩

lemma Ob.smul (a : ℝ) (hF : Ob S n F) : Ob S n fun p => a • F p := by
  obtain ⟨C, hC, hb⟩ := hF
  exact ⟨|a| * C, by positivity, fun p hp => by
    rw [norm_smul, mul_assoc]; exact mul_le_mul_of_nonneg_left (hb p hp) (abs_nonneg a)⟩

lemma Ob.pow (hS : ∀ p ∈ S, 0 ≤ p.2) (k : ℕ) (hF : Ob S n F) :
    Ob S (k + n) fun p => p.2 ^ k • F p := by
  obtain ⟨C, hC, hb⟩ := hF
  refine ⟨C, hC, fun p hp => ?_⟩
  have h0 := hS p hp
  rw [norm_smul, Real.norm_of_nonneg (by positivity), pow_add]
  exact (mul_le_mul_of_nonneg_left (hb p hp) (by positivity)).trans_eq (by ring)

lemma Ob.mono (hS : ∀ p ∈ S, 0 ≤ p.2) (hH : ∀ p ∈ S, p.2 ≤ H) (hmn : m ≤ n) (hF : Ob S n F) :
    Ob S m F := by
  obtain ⟨C, hC, hb⟩ := hF
  refine ⟨C * |H| ^ (n - m), by positivity, fun p hp => (hb p hp).trans ?_⟩
  have h0 := hS p hp
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hmn
  rw [Nat.add_sub_cancel_left, pow_add, mul_assoc, mul_comm (|H| ^ k)]
  have : p.2 ^ k ≤ |H| ^ k := pow_le_pow_left₀ h0 ((hH p hp).trans (le_abs_self H)) k
  gcongr

lemma Ob.clm {m : ℕ} (hS : ∀ p ∈ S, 0 ≤ p.2) {J : ℝ × ℝ → E →L[ℝ] E} (hJ : Ob S m J)
    (hF : Ob S n F) : Ob S (m + n) fun p => J p (F p) := by
  obtain ⟨C, hC, hb⟩ := hF
  obtain ⟨B, hB, hj⟩ := hJ
  refine ⟨B * C, by positivity, fun p hp => ?_⟩
  have h0 := hS p hp
  refine ((J p).le_opNorm _).trans ((mul_le_mul (hj p hp) (hb p hp) (norm_nonneg _)
    (by positivity)).trans_eq ?_)
  ring

end Ob

/-! ### The local error -/

lemma contDiffOn_solution {v : ℝ → E → E} {y : ℝ → E} {t₀ T : ℝ} (hT : t₀ < T) {n : ℕ}
    (hv : ContDiff ℝ n fun q : ℝ × E => v q.1 q.2)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t) :
    ContDiffOn ℝ (n + 1 : ℕ) y (Icc t₀ T) := by
  have hU := uniqueDiffOn_Icc hT
  have key : ∀ m ≤ n, ContDiffOn ℝ m y (Icc t₀ T) → ContDiffOn ℝ (m + 1 : ℕ) y (Icc t₀ T) :=
    fun m hm h => by
    push_cast
    refine (contDiffOn_succ_iff_derivWithin hU).2
      ⟨fun t ht => (hy t ht).differentiableWithinAt, by simp, ?_⟩
    have h1 : ContDiffOn ℝ m (fun t => v t (y t)) (Icc t₀ T) :=
      (hv.of_le (by exact_mod_cast hm)).comp_contDiffOn (contDiffOn_id.prodMk h)
    exact h1.congr fun t ht => (hy t ht).derivWithin (hU t ht)
  have h2 : ∀ m ≤ n + 1, ContDiffOn ℝ m y (Icc t₀ T) := fun m => by
    induction m with
    | zero => exact fun _ => contDiffOn_zero.2 fun t ht => (hy t ht).continuousWithinAt
    | succ m ih => exact fun hm => key m (by omega) (ih (by omega))
  exact h2 _ le_rfl

/-- The derivative of the field in space, along the solution. -/
noncomputable def jac (v : ℝ → E → E) (y : ℝ → E) (t : ℝ) : E →L[ℝ] E :=
  (fderiv ℝ (fun q : ℝ × E => v q.1 q.2) (t, y t)).comp (ContinuousLinearMap.inr ℝ ℝ E)

/-- Linearisation along the solution: the remainder for an error of order `h²` is of order `h⁴`, and
the Jacobian is bounded and Lipschitz in time. -/
lemma linearisation [FiniteDimensional ℝ E] {v : ℝ → E → E} {y : ℝ → E} {t₀ T : ℝ}
    (hv : ContDiff ℝ 2 fun q : ℝ × E => v q.1 q.2)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    {S : Set (ℝ × ℝ)} {H : ℝ} (hS : ∀ p ∈ S, 0 ≤ p.2) (hH : ∀ p ∈ S, p.2 ≤ H) :
    (∀ (θ : ℝ × ℝ → ℝ) (F : ℝ × ℝ → E), (∀ p ∈ S, θ p ∈ Icc t₀ T) → Ob S 2 F →
      Ob S 4 fun p => v (θ p) (y (θ p) + F p) - v (θ p) (y (θ p)) - jac v y (θ p) (F p)) ∧
    (∃ B, ∀ t ∈ Icc t₀ T, ‖jac v y t‖ ≤ B) ∧
    ∃ L, 0 ≤ L ∧ ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖jac v y s - jac v y t‖ ≤ L * |s - t| := by
  set V : ℝ × E → E := fun q => v q.1 q.2 with hV
  have hV1 : ContDiff ℝ 1 (fderiv ℝ V) := hv.fderiv_right (by norm_num)
  have hVd : Differentiable ℝ V := hv.differentiable (by simp)
  have hcy : ContinuousOn y (Icc t₀ T) := fun t ht => (hy t ht).continuousWithinAt
  obtain ⟨Y, hY⟩ := isCompact_Icc.exists_bound_of_continuousOn hcy
  obtain ⟨M, hM⟩ := isCompact_Icc.exists_bound_of_continuousOn
    (hv.continuous.comp_continuousOn (continuousOn_id.prodMk hcy))
  have hinr : ∀ A : ℝ × E →L[ℝ] E, ‖A.comp (ContinuousLinearMap.inr ℝ ℝ E)‖ ≤ ‖A‖ := fun A =>
    (A.opNorm_comp_le _).trans (mul_le_of_le_one_right (norm_nonneg _)
      (ContinuousLinearMap.norm_inr_le_one ℝ ℝ E))
  -- a Lipschitz constant of the derivative on a compact convex set
  have hQ : ∀ ρ : ℝ, ∃ L, 0 ≤ L ∧ ∀ a ∈ Icc t₀ T ×ˢ Metric.closedBall (0 : E) ρ,
      ∀ b ∈ Icc t₀ T ×ˢ Metric.closedBall (0 : E) ρ,
      ‖fderiv ℝ V a - fderiv ℝ V b‖ ≤ L * ‖a - b‖ := fun ρ => by
    obtain ⟨L, hL⟩ := (isCompact_Icc.prod (isCompact_closedBall (0 : E) ρ)
      ).exists_bound_of_continuousOn (hV1.continuous_fderiv (by simp)).continuousOn
    refine ⟨max L 0, le_max_right _ _, fun a ha b hb => ?_⟩
    exact ((convex_Icc t₀ T).prod (convex_closedBall (0 : E) ρ)).norm_image_sub_le_of_norm_fderiv_le
      (𝕜 := ℝ) (fun x _ => hV1.differentiable (by simp) x)
      (fun x hx => (hL x hx).trans (le_max_left _ _)) hb ha
  refine ⟨fun θ F hθ hF => ?_, ?_, ?_⟩
  · obtain ⟨C, hC, hb⟩ := hF
    obtain ⟨L, hL0, hL⟩ := hQ (Y + 2 * (C * H ^ 2))
    refine ⟨L * C ^ 2, by positivity, fun p hp => ?_⟩
    have h0 := hS p hp
    have hFb : ‖F p‖ ≤ C * H ^ 2 := (hb p hp).trans (by have := hH p hp; gcongr)
    have hyb := hY _ (hθ p hp)
    have hder : ∀ z : E, HasFDerivAt (v (θ p))
        ((fderiv ℝ V (θ p, z)).comp (ContinuousLinearMap.inr ℝ ℝ E)) z := fun z =>
      (hVd (θ p, z)).hasFDerivAt.comp z (hasFDerivAt_prodMk_right (θ p) z)
    have hin : ∀ z ∈ Metric.closedBall (y (θ p)) ‖F p‖,
        (θ p, z) ∈ Icc t₀ T ×ˢ Metric.closedBall (0 : E) (Y + 2 * (C * H ^ 2)) := fun z hz => by
      refine ⟨hθ p hp, mem_closedBall_zero_iff.2 ?_⟩
      have h1 : ‖z - y (θ p)‖ ≤ ‖F p‖ := by simpa [dist_eq_norm] using hz
      have h2 := norm_add_le (z - y (θ p)) (y (θ p))
      rw [sub_add_cancel] at h2
      have := norm_nonneg (F p)
      linarith
    have hm : y (θ p) ∈ Metric.closedBall (y (θ p)) ‖F p‖ :=
      Metric.mem_closedBall_self (norm_nonneg _)
    have h1 := (convex_closedBall (y (θ p)) ‖F p‖).norm_image_sub_le_of_norm_hasFDerivWithin_le'
      (𝕜 := ℝ) (f := v (θ p)) (φ := jac v y (θ p)) (C := L * ‖F p‖) (x := y (θ p))
      (y := y (θ p) + F p) (fun z _ => (hder z).hasFDerivWithinAt) (fun z hz => by
        have h2 : (fderiv ℝ V (θ p, z)).comp (ContinuousLinearMap.inr ℝ ℝ E) - jac v y (θ p) =
            (fderiv ℝ V (θ p, z) - fderiv ℝ V (θ p, y (θ p))).comp
              (ContinuousLinearMap.inr ℝ ℝ E) := by rw [ContinuousLinearMap.sub_comp]; rfl
        rw [h2]
        refine (hinr _).trans ((hL _ (hin z hz) _ (hin _ hm)).trans ?_)
        refine mul_le_mul_of_nonneg_left ?_ hL0
        have h3 : ‖z - y (θ p)‖ ≤ ‖F p‖ := by simpa [dist_eq_norm] using hz
        simpa [Prod.norm_def] using h3) hm (by simp)
    rw [add_sub_cancel_left] at h1
    refine h1.trans ?_
    have h4 := hb p hp
    calc L * ‖F p‖ * ‖F p‖ ≤ L * (C * p.2 ^ 2) * (C * p.2 ^ 2) := by gcongr
      _ = _ := by ring
  · obtain ⟨B, hB⟩ := isCompact_Icc.exists_bound_of_continuousOn
      (hV1.continuous.comp_continuousOn (continuousOn_id.prodMk hcy))
    exact ⟨B, fun t ht => (hinr _).trans (hB t ht)⟩
  · obtain ⟨L, hL0, hL⟩ := hQ Y
    refine ⟨L * max 1 |M|, by positivity, fun s hs t ht => ?_⟩
    have h2 : jac v y s - jac v y t = (fderiv ℝ V (s, y s) - fderiv ℝ V (t, y t)).comp
        (ContinuousLinearMap.inr ℝ ℝ E) := by rw [ContinuousLinearMap.sub_comp]; rfl
    rw [h2, mul_assoc]
    refine (hinr _).trans ((hL _ ⟨hs, mem_closedBall_zero_iff.2 (hY s hs)⟩ _
      ⟨ht, mem_closedBall_zero_iff.2 (hY t ht)⟩).trans (mul_le_mul_of_nonneg_left ?_ hL0))
    have h3 := (convex_Icc t₀ T).norm_image_sub_le_of_norm_hasDerivWithin_le hy
      (fun x hx => (hM x hx).trans (le_abs_self M)) ht hs
    rw [Prod.norm_def, max_le_iff]
    constructor
    · exact le_mul_of_one_le_left (abs_nonneg _) (le_max_left _ _)
    · exact h3.trans (mul_le_mul_of_nonneg_right (le_max_right _ _) (norm_nonneg _))

/-- Entry 165, **local error of the classical Runge-Kutta method**: for a field of class `C⁴` in
`(t, x)` on a finite-dimensional space, the local error along a solution on `[t₀, T]` is at most
`C h⁵`, with `C` independent of the step and of the step number. -/
theorem rk4_localError [FiniteDimensional ℝ E] {v : ℝ → E → E} {y : ℝ → E} {t₀ T : ℝ}
    (hv : ContDiff ℝ 4 fun q : ℝ × E => v q.1 q.2)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t) :
    ∃ C, 0 ≤ C ∧ ∀ h, 0 ≤ h → ∀ k : ℕ, t₀ + (k + 1) * h ≤ T →
      ‖localError (rk4 v) y t₀ h k‖ ≤ C * h ^ 5 := by
  rcases le_or_gt T t₀ with hT | hT
  · refine ⟨0, le_rfl, fun h hh k hk => ?_⟩
    have : h = 0 := by
      have : 0 ≤ (k : ℝ) * h := by positivity
      nlinarith
    subst this
    simp [localError]
  have hyc := contDiffOn_solution hT (n := 4) (by exact_mod_cast hv) hy
  have hU := uniqueDiffOn_Icc hT
  set d : ℕ → ℝ → E := fun i => iteratedDerivWithin i y (Icc t₀ T) with hd
  have hdd : ∀ i < 5, ∀ t ∈ Icc t₀ T, HasDerivWithinAt (d i) (d (i + 1) t) (Icc t₀ T) t :=
    fun i hi t ht => by
    have h1 := (hyc.differentiableOn_iteratedDerivWithin (m := i) (by exact_mod_cast hi) hU) t ht
    have h2 := h1.hasDerivWithinAt
    rwa [← iteratedDerivWithin_succ] at h2
  have hdb : ∀ i ≤ 5, ∃ M, ∀ t ∈ Icc t₀ T, ‖d i t‖ ≤ M := fun i hi =>
    isCompact_Icc.exists_bound_of_continuousOn
      (hyc.continuousOn_iteratedDerivWithin (by exact_mod_cast hi) hU)
  have hd0 : d 0 = y := iteratedDerivWithin_zero
  have hd1 : ∀ t ∈ Icc t₀ T, d 1 t = v t (y t) := fun t ht => by
    rw [hd]; simp only; rw [iteratedDerivWithin_one]; exact (hy t ht).derivWithin (hU t ht)
  set S : Set (ℝ × ℝ) := {p | t₀ ≤ p.1 ∧ 0 ≤ p.2 ∧ p.1 + p.2 ≤ T} with hSdef
  have hS : ∀ p ∈ S, 0 ≤ p.2 := fun p hp => hp.2.1
  have hH : ∀ p ∈ S, p.2 ≤ T - t₀ := fun p hp => by linarith [hp.1, hp.2.2]
  have i0 : ∀ p ∈ S, p.1 ∈ Icc t₀ T := fun p hp => ⟨hp.1, by linarith [hp.2.1, hp.2.2]⟩
  have im : ∀ p ∈ S, p.1 + p.2 / 2 ∈ Icc t₀ T := fun p hp =>
    ⟨by linarith [hp.1, hp.2.1], by linarith [hp.2.1, hp.2.2]⟩
  have i1 : ∀ p ∈ S, p.1 + p.2 ∈ Icc t₀ T := fun p hp => ⟨by linarith [hp.1, hp.2.1], hp.2.2⟩
  have hmono : ∀ {m n : ℕ} {F : ℝ × ℝ → E}, m ≤ n → Ob S n F → Ob S m F := fun h hF =>
    hF.mono hS hH h
  obtain ⟨hR, ⟨B, hB⟩, ⟨Λ, hΛ0, hΛ⟩⟩ := linearisation (hv.of_le (by norm_num)) hy hS hH
  -- Taylor expansions
  have tay : ∀ (j n : ℕ), j + n ≤ 5 → ∀ (a : ℝ), 0 ≤ a → a ≤ 1 →
      Ob S n fun p => d j (p.1 + a * p.2) -
        ∑ i ∈ range n, ((a * p.2) ^ i / i.factorial) • d (j + i) p.1 := by
    intro j n hjn a ha ha1
    obtain ⟨M, hM⟩ := hdb (j + n) hjn
    refine ⟨|M|, abs_nonneg _, fun p hp => ?_⟩
    have h0 := hS p hp
    have h3 : a * p.2 ≤ p.2 := mul_le_of_le_one_left h0 ha1
    have h1 := taylor_chain n (d := fun i => d (j + i)) (fun i hi => hdd (j + i) (by omega))
      (fun t ht => (hM t ht).trans (le_abs_self M)) hp.1 (p.1 + a * p.2)
      ⟨by nlinarith, by linarith [hp.2.2]⟩
    rw [add_sub_cancel_left] at h1
    refine h1.trans ?_
    have h4 : (1 : ℝ) ≤ n.factorial := by exact_mod_cast n.factorial_pos
    rw [div_le_iff₀ (by positivity)]
    calc |M| * (a * p.2) ^ n ≤ |M| * p.2 ^ n * 1 := by
          rw [mul_one]; gcongr
      _ ≤ _ := by gcongr
  have dO : ∀ i ≤ 5, Ob S 0 fun p => d i p.1 := fun i hi => by
    obtain ⟨M, hM⟩ := hdb i hi
    exact ⟨|M|, abs_nonneg _, fun p hp => by
      simpa using (hM _ (i0 p hp)).trans (le_abs_self M)⟩
  have hJ : Ob S 0 fun p => jac v y (p.1 + p.2 / 2) :=
    ⟨|B|, abs_nonneg _, fun p hp => by simpa using (hB _ (im p hp)).trans (le_abs_self B)⟩
  have hJ1 : Ob S 1 fun p => jac v y (p.1 + p.2) - jac v y (p.1 + p.2 / 2) :=
    ⟨Λ, hΛ0, fun p hp => by
      refine (hΛ _ (i1 p hp) _ (im p hp)).trans ?_
      have h0 := hS p hp
      rw [pow_one, add_sub_add_left_eq_sub, sub_half, abs_of_nonneg (by positivity)]
      gcongr; linarith⟩
  have y1 := (tay 0 5 (by norm_num) 1 (by norm_num) le_rfl)
  have y2 := (tay 0 4 (by norm_num) (1 / 2) (by norm_num) (by norm_num))
  have g1 := (tay 1 4 (by norm_num) 1 (by norm_num) le_rfl)
  have g2 := (tay 1 4 (by norm_num) (1 / 2) (by norm_num) (by norm_num))
  have n2 : ∀ p : ℝ × ℝ, p.1 + 1 / 2 * p.2 = p.1 + p.2 / 2 := fun p => by ring
  simp only [sum_range_succ, range_zero, sum_empty, zero_add, one_mul, hd0, pow_zero, n2,
    Nat.factorial, Nat.cast_one, pow_one, add_zero] at y1 y2 g1 g2
  norm_num at y1 y2 g1 g2
  -- second stage
  set J : ℝ × ℝ → E →L[ℝ] E := fun p => jac v y (p.1 + p.2 / 2) with hJdef
  set e2 : ℝ × ℝ → E := fun p => y p.1 + (p.2 / 2) • d 1 p.1 - y (p.1 + p.2 / 2) with he2
  have E2 : Ob S 4 fun p => e2 p + (p.2 ^ 2 / 8) • d 2 p.1 + (p.2 ^ 3 / 48) • d 3 p.1 :=
    (y2.smul (-1)).congr fun p _ => by simp only [he2]; module
  have h22 : Ob S 2 fun p => p.2 ^ 2 • d 2 p.1 := (dO 2 (by norm_num)).pow hS 2
  have h33 : Ob S 3 fun p => p.2 ^ 3 • d 3 p.1 := (dO 3 (by norm_num)).pow hS 3
  have O2 : Ob S 2 e2 :=
    ((hmono (by norm_num) E2).add ((h22.smul (-1 / 8)).add
      (hmono (by norm_num) (h33.smul (-1 / 48))))).congr fun p _ => by module
  set k2 : ℝ × ℝ → E := fun p => rkK2 v p.1 (y p.1) p.2 with hk2
  have R2 := hR _ e2 im O2
  have R2' : Ob S 4 fun p => k2 p - d 1 (p.1 + p.2 / 2) - J p (e2 p) := R2.congr fun p hp => by
    simp only [hk2, rkK2, he2, hd1 _ (i0 p hp), hd1 _ (im p hp), add_sub_cancel, hJdef]
  -- third stage
  set e3 : ℝ × ℝ → E := fun p => y p.1 + (p.2 / 2) • k2 p - y (p.1 + p.2 / 2) with he3
  have E3 : Ob S 4 fun p => e3 p - (p.2 / 2) • J p (e2 p) - (p.2 ^ 2 / 8) • d 2 p.1 -
      (p.2 ^ 3 / 24) • d 3 p.1 := by
    have a1 := hmono (m := 4) (by norm_num) ((R2'.add g2).pow hS 1)
    have a2 : Ob S 4 fun p => p.2 ^ 4 • d 4 p.1 := (dO 4 (by norm_num)).pow hS 4
    refine ((a1.smul (1 / 2)).add ((a2.smul (1 / 96)).add (y2.smul (-1)))).congr fun p _ => ?_
    simp only [he3]; module
  have hJe2 : Ob S 3 fun p => p.2 ^ 1 • J p (e2 p) := (Ob.clm hS hJ O2).pow hS 1
  have O3 : Ob S 2 e3 :=
    ((hmono (by norm_num) E3).add (((hmono (by norm_num) hJe2).smul (1 / 2)).add
      ((h22.smul (1 / 8)).add (hmono (by norm_num) (h33.smul (1 / 24)))))).congr
      fun p _ => by module
  have O23 : Ob S 3 fun p => e2 p + e3 p :=
    ((hmono (by norm_num) E2).add ((hmono (by norm_num) E3).add ((hJe2.smul (1 / 2)).add
      (h33.smul (1 / 48))))).congr fun p _ => by module
  set k3 : ℝ × ℝ → E := fun p => rkK3 v p.1 (y p.1) p.2 with hk3
  have R3' : Ob S 4 fun p => k3 p - d 1 (p.1 + p.2 / 2) - J p (e3 p) :=
    (hR _ e3 im O3).congr fun p hp => by
      simp only [hk3, rkK3, he3, hk2, hd1 _ (im p hp), add_sub_cancel, hJdef]
  -- fourth stage
  set e4 : ℝ × ℝ → E := fun p => y p.1 + p.2 • k3 p - y (p.1 + p.2) with he4
  have hJe3 : Ob S 3 fun p => p.2 ^ 1 • J p (e3 p) := (Ob.clm hS hJ O3).pow hS 1
  have E4 : Ob S 4 fun p => e4 p - p.2 • J p (e3 p) + (p.2 ^ 3 / 24) • d 3 p.1 := by
    have a1 := hmono (m := 4) (by norm_num) ((R3'.add g2).pow hS 1)
    have a2 : Ob S 4 fun p => p.2 ^ 4 • d 4 p.1 := (dO 4 (by norm_num)).pow hS 4
    refine (a1.add ((a2.smul (1 / 48 - 1 / 24)).add
      ((hmono (by norm_num) y1).smul (-1)))).congr fun p _ => ?_
    simp only [he4]; module
  have O4 : Ob S 3 e4 :=
    ((hmono (by norm_num) E4).add (hJe3.add (h33.smul (-1 / 24)))).congr fun p _ => by module
  set k4 : ℝ × ℝ → E := fun p => rkK4 v p.1 (y p.1) p.2 with hk4
  have R4' : Ob S 4 fun p => k4 p - d 1 (p.1 + p.2) - jac v y (p.1 + p.2) (e4 p) :=
    (hR _ e4 i1 (hmono (by norm_num) O4)).congr fun p hp => by
      simp only [hk4, rkK4, he4, hk3, hd1 _ (i1 p hp), add_sub_cancel]
  have Q := Ob.clm hS hJ1 O4
  -- the combination of the stage errors
  have W : Ob S 4 fun p => (2 : ℝ) • e2 p + (2 : ℝ) • e3 p + e4 p := by
    have a1 : Ob S 4 fun p => p.2 ^ 1 • J p (e2 p + e3 p) := (Ob.clm hS hJ O23).pow hS 1
    refine (a1.add ((E2.smul 2).add ((E3.smul 2).add E4))).congr fun p _ => ?_
    rw [map_add]; module
  have JW := Ob.clm hS hJ W
  have K := (((((JW.add (R2'.smul 2)).add (R3'.smul 2)).add R4').add Q).add
    ((g2.smul 4).add g1)).pow hS 1
  have fin := y1.add (K.smul (-1 / 6))
  obtain ⟨C, hC, hb⟩ := fin
  refine ⟨C, hC, fun h hh k hk => ?_⟩
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  have hp : (t₀ + k * h, h) ∈ S := ⟨by simpa using hkh, hh, by simp only; linarith⟩
  have h1 := hb _ hp
  refine le_trans (le_of_eq ?_) h1
  congr 1
  rw [localError, show t₀ + ((k : ℝ) + 1) * h = t₀ + k * h + h by ring]
  simp only [rk4, ← hd1 _ (i0 _ hp), map_add, map_smul, sub_apply, hk2, hk3, hk4]
  module

/-- Entry 165: the **classical Runge-Kutta method converges with order four**. For a field `v` of
class `C⁴` in `(t, x)`, Lipschitz in `x` uniformly for `t` in `[t₀, T]`, the error at every node in
`[t₀, T]` is at most `C h⁴`, with `C` independent of the step. -/
theorem rk4_order [FiniteDimensional ℝ E] {v : ℝ → E → E} {y : ℝ → E} {t₀ T : ℝ} {K : NNReal}
    (hv : ContDiff ℝ 4 fun q : ℝ × E => v q.1 q.2) (hL : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t) :
    ∃ C, 0 ≤ C ∧ ∀ h, 0 ≤ h → ∀ n : ℕ, t₀ + n * h ≤ T →
      ‖y (t₀ + n * h) - oneStep (rk4 v) t₀ h (y t₀) n‖ ≤ C * h ^ 4 := by
  rcases lt_or_ge T t₀ with hT | hT
  · refine ⟨0, le_rfl, fun h hh n hn => ?_⟩
    have : 0 ≤ (n : ℝ) * h := by positivity
    linarith
  obtain ⟨C, hC, hloc⟩ := rk4_localError hv hy
  obtain ⟨A, hA⟩ := rk4_lipschitz (E := E) K (sub_nonneg.2 hT)
  refine ⟨(T - t₀) * Real.exp (A * (T - t₀)) * C, by
    have := sub_nonneg.2 hT; positivity, fun h hh n hn => ?_⟩
  refine oneStep_order hh hC (fun k hk => ?_) (fun k hk => hloc h hh k hk) hn
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  exact hA v _ h hh (by linarith) (hL _ ⟨by linarith, by linarith⟩)
    (hL _ ⟨by linarith, by linarith⟩) (hL _ ⟨by linarith, by linarith⟩)

/-- Entry 165, the order is not better than four: for `y' = 5t⁴`, `y(0) = 0` (solution `t⁵`), the
classical Runge-Kutta method with step `1/n` has error exactly `-1 / (24 n⁴)` at `t = 1`. -/
theorem rk4_order_sharp {n : ℕ} (hn : 0 < n) :
    (∀ t : ℝ, HasDerivAt (fun t : ℝ => t ^ 5) (5 * t ^ 4) t) ∧
    (1 : ℝ) ^ 5 - oneStep (rk4 fun t _ => 5 * t ^ 4) 0 (1 / (n : ℝ)) (0 : ℝ) n =
      -(1 / (24 * n ^ 4)) := by
  refine ⟨fun t => by simpa using hasDerivAt_pow 5 t, ?_⟩
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  have key : ∀ (h : ℝ) (k : ℕ), oneStep (rk4 fun t _ => 5 * t ^ 4) 0 h (0 : ℝ) k =
      h ^ 5 * (k ^ 5 + k / 24) := by
    intro h k
    induction k with
    | zero => simp [oneStep]
    | succ k ih =>
      rw [oneStep, ih]
      simp only [rk4, rkK4, rkK3, rkK2, smul_eq_mul]
      push_cast; ring
  rw [key]; field_simp; ring

end Method

end Undergrad.Euler
