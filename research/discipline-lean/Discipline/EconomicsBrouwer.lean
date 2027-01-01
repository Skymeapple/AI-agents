import Mathlib

/-! # Brouwer's fixed point theorem

Needed for the existence of competitive equilibria (70). The proof is the analytic one of Milnor and
Rogers: if `r` were a smooth retraction of the ball to the sphere, the volume of the image of the ball
under `x ↦ x + t (r x - x)` would be a polynomial in `t`, constant for small `t`, but zero at `t = 1`. -/

namespace Discipline.Brouwer

open Set Metric MeasureTheory Filter Topology Polynomial

/-! ## Interpolation of the determinant -/

section Det

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]

/-- `t ↦ det (1 + t A)` is a polynomial of degree at most `dim V`, so its value at `1` is a fixed linear
combination of its values at small `t`. -/
theorem det_interp (v : ℕ → ℝ) (hv : Function.Injective v) :
    ∃ w : ℕ → ℝ, ∀ A : V →L[ℝ] V, (1 + A).det =
      ∑ i ∈ Finset.range (Module.finrank ℝ V + 1), w i * (1 + v i • A).det := by
  set s := Finset.range (Module.finrank ℝ V + 1)
  refine ⟨fun i => (Lagrange.basis s v i).eval 1, fun A => ?_⟩
  let b := Module.finBasis ℝ V
  let M := LinearMap.toMatrix b b (A : V →ₗ[ℝ] V)
  let p : ℝ[X] := Matrix.det ((X : ℝ[X]) • M.map C + (1 : Matrix _ _ ℝ).map C)
  have hp : ∀ t : ℝ, p.eval t = (1 + t • A).det := fun t => by
    have h1 : p.eval t = (1 + t • M).det := by
      rw [← coe_evalRingHom, RingHom.map_det]
      congr 1
      ext i j
      by_cases h : i = j <;> simp [h, Matrix.one_apply] <;> ring
    rw [h1]
    change _ = LinearMap.det ((1 + t • A : V →L[ℝ] V) : V →ₗ[ℝ] V)
    rw [← LinearMap.det_toMatrix b]
    congr 1
    have : ((1 + t • A : V →L[ℝ] V) : V →ₗ[ℝ] V) = LinearMap.id + t • (A : V →ₗ[ℝ] V) := rfl
    rw [this, map_add, map_smul, LinearMap.toMatrix_id]
  have hdeg : p.degree < s.card := by
    have h1 := Polynomial.natDegree_det_X_add_C_le M 1
    rw [Fintype.card_fin] at h1
    refine lt_of_le_of_lt (degree_le_natDegree) ?_
    rw [Finset.card_range]
    exact_mod_cast Nat.lt_succ_of_le h1
  have h1 := congrArg (Polynomial.eval 1) (Lagrange.eq_interpolate (hv.injOn (s := (s : Set ℕ))) hdeg)
  rw [hp, one_smul, Lagrange.interpolate_apply, eval_finsetSum] at h1
  rw [h1]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [eval_mul, eval_C, hp, mul_comm]

/-- `det (1 + t A) > 0` if `‖t A‖ ≤ 1/2`. -/
theorem det_pos {A : V →L[ℝ] V} {t : ℝ} (ht : 0 ≤ t) (h : t * ‖A‖ ≤ 1 / 2) : 0 < (1 + t • A).det := by
  have hne : ∀ s ∈ Icc 0 t, (1 + s • A).det ≠ 0 := by
    intro s hs h0
    have h1 := LinearMap.bot_lt_ker_of_det_eq_zero (f := ((1 + s • A : V →L[ℝ] V) : V →ₗ[ℝ] V)) h0
    obtain ⟨x, hx, hx0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h1.ne'
    have h2 : x + s • A x = 0 := hx
    have h3 : ‖x‖ = s * ‖A x‖ := by
      rw [eq_neg_of_add_eq_zero_left h2, norm_neg, norm_smul, Real.norm_of_nonneg hs.1]
      rw [← eq_neg_of_add_eq_zero_left h2]
    have h4 := A.le_opNorm x
    have h5 := norm_pos_iff.2 hx0
    nlinarith [mul_le_mul_of_nonneg_left h4 hs.1, mul_le_mul_of_nonneg_right hs.2 (norm_nonneg A),
      norm_nonneg A]
  have hc : ContinuousOn (fun s : ℝ => (1 + s • A).det) (Icc 0 t) :=
    (ContinuousLinearMap.continuous_det.comp (by fun_prop)).continuousOn
  by_contra hcon
  obtain ⟨s, hs, hs0⟩ := intermediate_value_Icc' ht hc
    (show (0 : ℝ) ∈ Icc _ _ from ⟨not_lt.1 hcon, by simp [ContinuousLinearMap.det]⟩)
  exact hne s hs hs0

end Det

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

local notation "⟪" x ", " y "⟫" => inner ℝ x y

/-! ## The nearest point of a convex set -/

theorem exists_proj {K : Set E} (hne : K.Nonempty) (hK : IsClosed K) (hc : Convex ℝ K) :
    ∃ P : E → E, (∀ x, P x ∈ K) ∧ (∀ x ∈ K, P x = x) ∧ LipschitzWith 1 P ∧
      ∀ x, ∀ w ∈ K, ⟪x - P x, w - P x⟫ ≤ 0 := by
  choose P hP hP' using exists_norm_eq_iInf_of_complete_convex hne hK.isComplete hc
  have hin : ∀ x, ∀ w ∈ K, ⟪x - P x, w - P x⟫ ≤ 0 := fun x =>
    (norm_eq_iInf_iff_real_inner_le_zero hc (hP x)).1 (hP' x)
  refine ⟨P, hP, fun x hx => ?_, LipschitzWith.of_dist_le_mul fun x y => ?_, hin⟩
  · have := hin x x hx
    rw [real_inner_self_eq_norm_sq] at this
    have h1 : ‖x - P x‖ = 0 := pow_eq_zero_iff two_ne_zero |>.1 (le_antisymm this (sq_nonneg _))
    exact (sub_eq_zero.1 (norm_eq_zero.1 h1)).symm
  · rw [NNReal.coe_one, one_mul, dist_eq_norm, dist_eq_norm]
    have h1 := hin x (P y) (hP y)
    have h2 := hin y (P x) (hP x)
    have h3 : ‖P x - P y‖ ^ 2 ≤ ⟪x - y, P x - P y⟫ := by
      rw [← real_inner_self_eq_norm_sq]
      have e : ⟪P x - P y, P x - P y⟫ =
          ⟪x - y, P x - P y⟫ + ⟪x - P x, P y - P x⟫ + ⟪y - P y, P x - P y⟫ := by
        simp only [inner_sub_left, inner_sub_right]; ring
      linarith
    have h4 := real_inner_le_norm (x - y) (P x - P y)
    rcases (norm_nonneg (P x - P y)).eq_or_lt with h | h
    · rw [← h]; exact norm_nonneg _
    · nlinarith

/-! ## There is no smooth retraction of the ball onto the sphere -/

theorem no_retraction {r : E → E} {U : Set E} (hU : IsOpen U) (hBU : closedBall (0 : E) 1 ⊆ U)
    (hr : ContDiffOn ℝ 1 r U) (hS : ∀ x, ‖x‖ = 1 → r x = x)
    (hr1 : ∀ x ∈ closedBall (0 : E) 1, ‖r x‖ = 1) : False := by
  letI : MeasurableSpace E := borel E
  haveI : BorelSpace E := ⟨rfl⟩
  set B := closedBall (0 : E) 1 with hB
  have hBc : IsCompact B := isCompact_closedBall _ _
  let g : E → E := fun x => r x - x
  have hrd : ∀ x ∈ U, DifferentiableAt ℝ r x := fun x hx =>
    (hr.contDiffAt (hU.mem_nhds hx)).differentiableAt one_ne_zero
  let A : E → E →L[ℝ] E := fun x => fderiv ℝ r x - 1
  have hgA : ∀ x ∈ U, HasFDerivAt g (A x) x := fun x hx => (hrd x hx).hasFDerivAt.sub (hasFDerivAt_id x)
  have hAc : ContinuousOn A B :=
    ((hr.continuousOn_fderiv_of_isOpen hU le_rfl).mono hBU).sub continuousOn_const
  obtain ⟨L₀, hL₀⟩ := hBc.exists_bound_of_continuousOn hAc
  set L : NNReal := ⟨max L₀ 0, le_max_right _ _⟩ with hLdef
  have hL : ∀ x ∈ B, ‖A x‖ ≤ L := fun x hx => (hL₀ x hx).trans (le_max_left _ _)
  have hgL : LipschitzOnWith L g B :=
    (convex_closedBall (0 : E) 1).lipschitzOnWith_of_nnnorm_hasFDerivWithin_le
      (fun x hx => (hgA x (hBU hx)).hasFDerivWithinAt) fun x hx => hL x hx
  obtain ⟨P, hP1, hP2, hP3, hP4⟩ := exists_proj (K := B) ⟨0, by simp [hB]⟩ isClosed_closedBall
    (convex_closedBall _ _)
  have hPout : ∀ x ∉ B, ‖P x‖ = 1 := by
    intro x hx
    by_contra hne
    have hlt : ‖P x‖ < 1 := lt_of_le_of_ne (by simpa [hB] using hP1 x) hne
    have hxP : x - P x ≠ 0 := fun h => hx (by rw [sub_eq_zero.1 h]; exact hP1 x)
    have hn := norm_pos_iff.2 hxP
    set s := (1 - ‖P x‖) / ‖x - P x‖
    have hs : 0 < s := div_pos (by linarith) hn
    have hw : P x + s • (x - P x) ∈ B := by
      rw [hB, mem_closedBall_zero_iff]
      refine (norm_add_le _ _).trans ?_
      rw [norm_smul, Real.norm_of_nonneg hs.le, div_mul_cancel₀ _ hn.ne']; linarith
    have := hP4 x _ hw
    rw [add_sub_cancel_left, inner_smul_right, real_inner_self_eq_norm_sq] at this
    nlinarith [mul_pos hs (pow_pos hn 2)]
  have hgP : LipschitzWith L (g ∘ P) := by
    have := (lipschitzOnWith_univ.2 hP3)
    have h2 := hgL.comp this fun x _ => hP1 x
    rw [mul_one] at h2
    exact lipschitzOnWith_univ.1 h2
  have hgout : ∀ x ∉ B, g (P x) = 0 := fun x hx => by
    simp only [g]; rw [hS _ (hPout x hx), sub_self]
  -- the volume of the ball for small `t`
  have hvol : ∀ t : ℝ, 0 < t → t ≤ 1 → t * L ≤ 1 / 2 →
      ∫ x in B, (1 + t • A x).det = volume.real B := by
    intro t ht ht1 htL
    let f : E → E := fun x => x + t • g x
    have hLn : (0 : ℝ) ≤ L := L.2
    have hinj : InjOn f B := by
      intro x hx y hy hxy
      have h1 : x - y = t • (g y - g x) := by
        have : x + t • g x = y + t • g y := hxy
        rw [smul_sub, sub_eq_sub_iff_add_eq_add, this, add_comm]
      have h2 := hgL.dist_le_mul y hy x hx
      rw [dist_eq_norm, dist_eq_norm, norm_sub_rev y x] at h2
      have h3 : ‖x - y‖ = t * ‖g y - g x‖ := by
        conv_lhs => rw [h1]
        rw [norm_smul, Real.norm_of_nonneg ht.le]
      have h4 : ‖x - y‖ = 0 := by nlinarith [norm_nonneg (x - y), mul_le_mul_of_nonneg_left h2 ht.le]
      exact sub_eq_zero.1 (norm_eq_zero.1 h4)
    have himg : f '' B = B := by
      refine Subset.antisymm ?_ fun y hy => ?_
      · rintro _ ⟨x, hx, rfl⟩
        have h1 : f x = (1 - t) • x + t • r x := by simp only [f, g]; module
        rw [h1]
        exact convex_closedBall (0 : E) 1 hx (by simp [hB, hr1 x hx]) (by linarith) ht.le (by ring)
      · have hcon : ContractingWith (1 / 2) fun x => y - t • g (P x) := by
          refine ⟨by rw [← NNReal.coe_lt_coe]; norm_num, LipschitzWith.of_dist_le_mul fun a b => ?_⟩
          rw [dist_sub_left, dist_smul₀, Real.norm_of_nonneg ht.le]
          have h1 := hgP.dist_le_mul a b
          have h2 : t * dist (g (P a)) (g (P b)) ≤ t * (L * dist a b) :=
            mul_le_mul_of_nonneg_left h1 ht.le
          push_cast
          nlinarith [mul_le_mul_of_nonneg_right htL (dist_nonneg (x := a) (y := b))]
        have hfix : y - t • g (P (hcon.fixedPoint _)) = hcon.fixedPoint _ := hcon.fixedPoint_isFixedPt
        set x := hcon.fixedPoint _
        by_cases hx : x ∈ B
        · refine ⟨x, hx, ?_⟩
          rw [hP2 x hx] at hfix
          change x + t • g x = y
          rw [← hfix]
          conv_lhs => rw [hfix]
          exact sub_eq_iff_eq_add.1 hfix |>.symm
        · rw [hgout x hx, smul_zero, sub_zero] at hfix
          exact absurd (hfix ▸ hy) hx
    have hder : ∀ x ∈ B, HasFDerivWithinAt f (1 + t • A x) B x := fun x hx =>
      ((hasFDerivAt_id x).add ((hgA x (hBU hx)).const_smul t)).hasFDerivWithinAt
    have h1 := integral_image_eq_integral_abs_det_fderiv_smul volume
      (isClosed_closedBall (x := (0 : E)) (ε := 1)).measurableSet hder hinj fun _ => (1 : ℝ)
    rw [← hB, himg] at h1
    have h2 : ∫ x in B, |(1 + t • A x).det| • (1 : ℝ) = ∫ x in B, (1 + t • A x).det := by
      refine setIntegral_congr_fun isClosed_closedBall.measurableSet fun x hx => ?_
      have := det_pos (A := A x) ht.le ((mul_le_mul_of_nonneg_left (hL x hx) ht.le).trans htL)
      simp only [smul_eq_mul, mul_one]
      exact abs_of_pos this
    rw [← h2, ← h1, setIntegral_const, smul_eq_mul, mul_one]
  -- interpolate
  have hLn : (0 : ℝ) ≤ L := L.2
  set ε : ℝ := 1 / (2 * (L + 1)) with hε
  have hε0 : 0 < ε := by positivity
  let v : ℕ → ℝ := fun i => ε / (i + 1)
  have hv : Function.Injective v := fun i j h => by
    have hi : (i : ℝ) + 1 ≠ 0 := by positivity
    have hj : (j : ℝ) + 1 ≠ 0 := by positivity
    have : ε / (i + 1) = ε / (j + 1) := h
    rw [div_eq_div_iff hi hj] at this
    have := mul_left_cancel₀ hε0.ne' this
    exact_mod_cast (add_right_cancel this).symm
  obtain ⟨w, hw⟩ := det_interp (V := E) v hv
  have hv0 : ∀ i, 0 < v i := fun i => by positivity
  have hvL : ∀ i, v i * L ≤ 1 / 2 := fun i => by
    have h1 : v i ≤ ε := div_le_self hε0.le (by linarith [(Nat.cast_nonneg i : (0 : ℝ) ≤ i)])
    have h2 : ε * (L + 1) = 1 / 2 := by rw [hε]; field_simp
    nlinarith
  have hw1 : ∑ i ∈ Finset.range (Module.finrank ℝ E + 1), w i = 1 := by
    have hd : (1 : E →L[ℝ] E).det = 1 := LinearMap.det_id
    have := hw 0
    simp only [smul_zero, add_zero, hd, mul_one] at this
    exact this.symm
  have hv1 : ∀ i, v i ≤ 1 := fun i => by
    have h1 : v i ≤ ε := div_le_self hε0.le (by linarith [(Nat.cast_nonneg i : (0 : ℝ) ≤ i)])
    have h2 : ε ≤ 1 := by rw [hε, div_le_one (by positivity)]; linarith
    exact h1.trans h2
  have hint : ∀ i, IntegrableOn (fun x => (1 + v i • A x).det) B := fun i =>
    (ContinuousLinearMap.continuous_det.comp_continuousOn
      (continuousOn_const.add (hAc.const_smul (v i)))).integrableOn_compact hBc
  have hI : ∫ x in B, (1 + A x).det = volume.real B := by
    rw [integral_congr_ae (.of_forall fun x => hw (A x)), integral_finsetSum _ fun i _ => (hint i).const_mul _]
    simp_rw [integral_const_mul, hvol _ (hv0 _) (hv1 _) (hvL _)]
    rw [← Finset.sum_mul, hw1, one_mul]
  -- but the determinant of the derivative of `r` vanishes
  have hzero : ∫ x in B, (1 + A x).det = 0 := by
    have hball : EqOn (fun x => (1 + A x).det) (fun _ => 0) (ball (0 : E) 1) := by
      intro x hx
      have hxB : x ∈ B := ball_subset_closedBall hx
      have hA : 1 + A x = fderiv ℝ r x := add_sub_cancel _ _
      change (1 + A x).det = 0
      rw [hA]
      by_contra hne
      have hsurj : Function.Surjective (fderiv ℝ r x : E →ₗ[ℝ] E) := by
        rw [← LinearMap.injective_iff_surjective, ← LinearMap.ker_eq_bot]
        by_contra hk
        exact hne (LinearMap.det_eq_zero_iff_ker_ne_bot.2 hk)
      obtain ⟨y, hy⟩ := hsurj (r x)
      have hd := (hrd x (hBU hxB)).hasFDerivAt
      have h1 := hd.inner ℝ hd
      have h2 : HasFDerivAt (fun y => ⟪r y, r y⟫) (0 : E →L[ℝ] ℝ) x := by
        refine (hasFDerivAt_const (1 : ℝ) x).congr_of_eventuallyEq ?_
        filter_upwards [isOpen_ball.mem_nhds hx] with y hy
        rw [real_inner_self_eq_norm_sq, hr1 y (ball_subset_closedBall hy), one_pow]
      have h3 := congrArg (fun T : E →L[ℝ] ℝ => T y) (h1.unique h2)
      have hy' : fderiv ℝ r x y = r x := hy
      simp [fderivInnerCLM_apply, hy', real_inner_self_eq_norm_sq, hr1 x hxB] at h3
    have hall : EqOn (fun x => (1 + A x).det) (fun _ => 0) B :=
      hball.of_subset_closure (ContinuousLinearMap.continuous_det.comp_continuousOn
        (continuousOn_const.add hAc)) continuousOn_const ball_subset_closedBall
        (closure_ball (0 : E) one_ne_zero).ge
    rw [setIntegral_congr_fun isClosed_closedBall.measurableSet hall, integral_zero]
  rw [hzero] at hI
  have : 0 < volume.real B := by
    rw [measureReal_def]
    exact ENNReal.toReal_pos (measure_closedBall_pos volume _ one_pos).ne' hBc.measure_lt_top.ne
  exact this.ne hI

/-! ## Brouwer's theorem -/

/-- A smooth map of the ball to itself has a fixed point. -/
theorem brouwer_smooth {f : E → E} (hf : ContDiff ℝ 1 f)
    (hm : MapsTo f (closedBall 0 1) (closedBall 0 1)) : ∃ x ∈ closedBall (0 : E) 1, f x = x := by
  by_contra hno
  push Not at hno
  -- `r x` is the point where the ray from `f x` through `x` leaves the ball
  let a : E → ℝ := fun x => ‖x - f x‖ ^ 2
  let b : E → ℝ := fun x => ⟪x, x - f x⟫
  let D : E → ℝ := fun x => b x ^ 2 - a x * (‖x‖ ^ 2 - 1)
  let τ : E → ℝ := fun x => (-b x + √(D x)) / a x
  let U : Set E := {x | a x ≠ 0 ∧ D x ≠ 0}
  have ha : ContDiff ℝ 1 a := (contDiff_id.sub hf).norm_sq ℝ
  have hb : ContDiff ℝ 1 b := contDiff_id.inner ℝ (contDiff_id.sub hf)
  have hD : ContDiff ℝ 1 D :=
    (hb.pow 2).sub (ha.mul ((contDiff_id.norm_sq ℝ).sub contDiff_const))
  have hUo : IsOpen U := (isOpen_ne.preimage ha.continuous).inter (isOpen_ne.preimage hD.continuous)
  have hapos : ∀ x ∈ closedBall (0 : E) 1, 0 < a x := fun x hx =>
    pow_pos (norm_pos_iff.2 (sub_ne_zero.2 (hno x hx).symm)) 2
  -- on the sphere `x - f x` points outwards
  have hbS : ∀ x, ‖x‖ = 1 → 0 < b x := by
    intro x hx
    have hxB : x ∈ closedBall (0 : E) 1 := by simp [hx]
    have hfx : ‖f x‖ ≤ 1 := by simpa using hm hxB
    have h1 := hapos x hxB
    have h2 : a x = ‖x‖ ^ 2 - 2 * ⟪x, f x⟫ + ‖f x‖ ^ 2 := norm_sub_sq_real x (f x)
    have h3 : b x = ‖x‖ ^ 2 - ⟪x, f x⟫ := by
      simp only [b]; rw [inner_sub_right, real_inner_self_eq_norm_sq]
    rw [hx] at h2 h3
    nlinarith [norm_nonneg (f x)]
  have hDpos : ∀ x ∈ closedBall (0 : E) 1, 0 < D x := by
    intro x hx
    have hx1 : ‖x‖ ≤ 1 := by simpa using hx
    have h1 := hapos x hx
    rcases hx1.eq_or_lt with h | h
    · have := hbS x h
      simp only [D, h]; nlinarith [pow_pos this 2]
    · have h2 : ‖x‖ ^ 2 < 1 := by nlinarith [norm_nonneg x]
      simp only [D]; nlinarith [sq_nonneg (b x), mul_pos h1 (sub_pos.2 h2)]
  have hr : ContDiffOn ℝ 1 (fun x => x + τ x • (x - f x)) U := by
    have hsq : ContDiffOn ℝ 1 (fun x => √(D x)) U := fun x hx =>
      (hD.contDiffAt.sqrt hx.2).contDiffWithinAt
    exact contDiffOn_id.add (((hb.contDiffOn.neg.add hsq).div ha.contDiffOn fun x hx => hx.1).smul
      (contDiff_id.sub hf).contDiffOn)
  refine no_retraction hUo (fun x hx => ⟨(hapos x hx).ne', (hDpos x hx).ne'⟩) hr ?_ ?_
  · intro x hx
    have h1 := hbS x hx
    have h2 : D x = b x ^ 2 := by simp [D, hx]
    simp [τ, h2, Real.sqrt_sq h1.le]
  · intro x hx
    have h1 := hapos x hx
    have h2 : a x * τ x = -b x + √(D x) := mul_div_cancel₀ _ h1.ne'
    have h3 := Real.sq_sqrt (hDpos x hx).le
    have h4 : ‖x + τ x • (x - f x)‖ ^ 2 = ‖x‖ ^ 2 + 2 * (τ x * b x) + τ x ^ 2 * a x := by
      rw [norm_add_sq_real, inner_smul_right, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
    have h5 : a x * (‖x + τ x • (x - f x)‖ ^ 2 - 1) = 0 := by
      have e : D x = b x ^ 2 - a x * (‖x‖ ^ 2 - 1) := rfl
      rw [h4]
      have h6 : (a x * τ x + b x) ^ 2 = D x := by
        rw [h2, neg_add_eq_sub, sub_add_cancel, h3]
      linear_combination h6 + e
    have h6 := (mul_eq_zero.1 h5).resolve_left h1.ne'
    have h7 : ‖x + τ x • (x - f x)‖ ^ 2 = 1 := by linarith
    exact (pow_eq_one_iff_of_nonneg (norm_nonneg _) two_ne_zero).1 h7

/-- A continuous map into the ball has a fixed point. -/
theorem brouwer_ball {f : E → E} (hf : Continuous f) (hm : ∀ x, ‖f x‖ ≤ 1) : ∃ x, f x = x := by
  obtain ⟨x, hx, hmin⟩ := (isCompact_closedBall (0 : E) 1).exists_isMinOn
    ⟨0, by simp⟩ (f := fun x => ‖f x - x‖) (by fun_prop)
  refine ⟨x, ?_⟩
  by_contra hne
  have hδ : 0 < ‖f x - x‖ := norm_pos_iff.2 (sub_ne_zero.2 hne)
  set ε := ‖f x - x‖ / 3 with hε
  have hε0 : 0 < ε := by positivity
  obtain ⟨g, hg, hgf, -⟩ := hf.exists_contDiff_approx 1 (continuous_const (y := ε)) fun _ => hε0
  have hgn : ∀ y, ‖g y‖ ≤ 1 + ε := fun y => by
    have h1 := hgf y
    rw [dist_eq_norm] at h1
    have h2 := norm_add_le (g y - f y) (f y)
    rw [sub_add_cancel] at h2
    linarith [hm y]
  have h1ε : 0 < 1 + ε := by linarith
  obtain ⟨y, hy, hfix⟩ := brouwer_smooth (f := fun y => (1 + ε)⁻¹ • g y) (hg.const_smul _)
    fun y _ => by
      rw [mem_closedBall_zero_iff, norm_smul, Real.norm_of_nonneg (inv_pos.2 h1ε).le,
        inv_mul_le_iff₀ h1ε, mul_one]
      exact hgn y
  have h2 : g y = (1 + ε) • y := by
    conv_rhs => rw [← hfix]
    rw [smul_inv_smul₀ h1ε.ne']
  have h3 : ‖f y - y‖ ≤ 2 * ε := by
    have h4 : f y - y = (f y - g y) + ε • y := by rw [h2]; module
    have h5 := hgf y
    rw [dist_comm, dist_eq_norm] at h5
    have h6 : ‖ε • y‖ ≤ ε := by
      rw [norm_smul, Real.norm_of_nonneg hε0.le]
      exact mul_le_of_le_one_right hε0.le (by simpa using hy)
    rw [h4]
    exact (norm_add_le _ _).trans (by linarith)
  have h4 : ‖f x - x‖ ≤ ‖f y - y‖ := hmin hy
  linarith

theorem brouwer_inner {K : Set E} (hK : IsCompact K) (hc : Convex ℝ K) (hne : K.Nonempty) {f : E → E}
    (hf : ContinuousOn f K) (hm : MapsTo f K K) : ∃ x ∈ K, f x = x := by
  obtain ⟨P, hP1, hP2, hP3, -⟩ := exists_proj hne hK.isClosed hc
  obtain ⟨R, hR⟩ := hK.isBounded.exists_norm_le
  set ρ := max R 1
  have hρ : 0 < ρ := lt_max_of_lt_right one_pos
  have hcont : Continuous fun x => ρ⁻¹ • f (P (ρ • x)) := by
    refine Continuous.const_smul ?_ _
    exact hf.comp_continuous (hP3.continuous.comp (continuous_const_smul ρ)) fun x => hP1 _
  obtain ⟨x, hx⟩ := brouwer_ball hcont fun x => by
    rw [norm_smul, Real.norm_of_nonneg (inv_pos.2 hρ).le, inv_mul_le_iff₀ hρ, mul_one]
    exact (hR _ (hm (hP1 _))).trans (le_max_left _ _)
  have h1 : f (P (ρ • x)) = ρ • x := by
    conv_rhs => rw [← hx]
    rw [smul_inv_smul₀ hρ.ne']
  have h2 : ρ • x ∈ K := h1 ▸ hm (hP1 _)
  exact ⟨ρ • x, h2, by rw [hP2 _ h2] at h1; exact h1⟩

/-- **Brouwer's fixed point theorem**: a continuous map of a nonempty compact convex subset of a
finite-dimensional real normed space to itself has a fixed point. -/
theorem brouwer {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
    {K : Set V} (hK : IsCompact K) (hc : Convex ℝ K) (hne : K.Nonempty) {f : V → V}
    (hf : ContinuousOn f K) (hm : MapsTo f K K) : ∃ x ∈ K, f x = x := by
  let e : V ≃L[ℝ] EuclideanSpace ℝ (Fin (Module.finrank ℝ V)) := toEuclidean
  have he : ∀ y ∈ e '' K, e.symm y ∈ K := by rintro _ ⟨x, hx, rfl⟩; simpa using hx
  obtain ⟨y, hy, hfix⟩ := brouwer_inner (K := e '' K) (f := fun y => e (f (e.symm y)))
    (hK.image e.continuous) (hc.is_linear_image e.toLinearEquiv.toLinearMap.isLinear) (hne.image _)
    (e.continuous.comp_continuousOn (hf.comp e.symm.continuous.continuousOn he))
    fun y hy => ⟨_, hm (he y hy), rfl⟩
  exact ⟨e.symm y, he y hy, by
    conv_rhs => rw [← hfix]
    simp⟩

/-! ## Kakutani's theorem -/

theorem kakutani_inner {K : Set E} (hK : IsCompact K) (hc : Convex ℝ K) (hne : K.Nonempty)
    {F : E → Set E} (hFne : ∀ x ∈ K, (F x).Nonempty) (hFK : ∀ x ∈ K, F x ⊆ K)
    (hFc : ∀ x ∈ K, Convex ℝ (F x)) (hcl : IsClosed {z : E × E | z.1 ∈ K ∧ z.2 ∈ F z.1}) :
    ∃ x ∈ K, x ∈ F x := by
  by_contra hno
  push Not at hno
  haveI : CompactSpace K := isCompact_iff_compactSpace.1 hK
  have hgr : IsCompact {z : E × E | z.1 ∈ K ∧ z.2 ∈ F z.1} :=
    (hK.prod hK).of_isClosed_subset hcl fun z hz => ⟨hz.1, hFK _ hz.1 hz.2⟩
  -- a continuous field of directions separating `x` from `F x`
  obtain ⟨g, hg⟩ := exists_continuous_forall_mem_convex_of_local_const (X := K)
    (t := fun x => {v : E | ∀ y ∈ F x, ⟪v, (x : E)⟫ < ⟪v, y⟫})
    (fun x v hv w hw a b ha hb hab y hy => by
      have h1 := hv y hy
      have h2 := hw y hy
      simp only [inner_add_left, real_inner_smul_left]
      rcases ha.eq_or_lt with h | h
      · have hb1 : b = 1 := by linarith
        subst hb1; rw [← h]; linarith
      · nlinarith [mul_lt_mul_of_pos_left h1 h, mul_le_mul_of_nonneg_left h2.le hb])
    (fun x => by
      have hxc : IsClosed (F x) := by
        have := hcl.preimage (f := fun y : E => ((x : E), y)) (by fun_prop)
        convert this using 1
        ext y; simp [x.2]
      obtain ⟨Q, hQ1, -, -, hQ4⟩ := exists_proj (hFne x x.2) hxc (hFc x x.2)
      refine ⟨Q x - x, ?_⟩
      have hS : IsCompact ({z : E × E | z.1 ∈ K ∧ z.2 ∈ F z.1} ∩
          {z | ⟪Q x - x, z.2⟫ ≤ ⟪Q x - x, z.1⟫}) :=
        hgr.inter_right (isClosed_le (by fun_prop) (by fun_prop))
      have hS2 := (hS.image continuous_fst).isClosed
      have hxS : (x : E) ∉ Prod.fst '' ({z : E × E | z.1 ∈ K ∧ z.2 ∈ F z.1} ∩
          {z | ⟪Q x - x, z.2⟫ ≤ ⟪Q x - x, z.1⟫}) := by
        rintro ⟨⟨a, y⟩, ⟨⟨-, hy⟩, hle⟩, hax⟩
        simp only at hax hy
        subst hax
        have h1 := hQ4 x y hy
        have h2 : (0 : ℝ) < ⟪Q x - x, Q x - x⟫ :=
          real_inner_self_pos.2 (sub_ne_zero.2 fun h => hno x x.2 (by
            have := hQ1 x
            rwa [h] at this))
        have h3 : ⟪Q x - x, y⟫ ≤ ⟪Q x - x, (x : E)⟫ := hle
        simp only [inner_sub_left, inner_sub_right] at h1 h2 h3
        linarith [real_inner_comm (x : E) (Q x)]
      filter_upwards [continuous_subtype_val.continuousAt.preimage_mem_nhds
        (hS2.isOpen_compl.mem_nhds hxS)] with a ha y hy
      by_contra hcon
      exact ha ⟨((a : E), y), ⟨⟨a.2, hy⟩, not_lt.1 hcon⟩, rfl⟩)
  obtain ⟨P, hP1, hP2, hP3, hP4⟩ := exists_proj hne hK.isClosed hc
  have hPK : Continuous fun x : E => (⟨P x, hP1 x⟩ : K) := hP3.continuous.subtype_mk _
  obtain ⟨x, hx, hfix⟩ := brouwer_inner hK hc hne
    (f := fun x => P (P x + g ⟨P x, hP1 x⟩))
    (hP3.continuous.comp (hP3.continuous.add (g.continuous.comp hPK))).continuousOn
    fun x _ => hP1 _
  have hx' : (⟨P x, hP1 x⟩ : K) = ⟨x, hx⟩ := Subtype.ext (hP2 x hx)
  simp only [hx', hP2 x hx] at hfix
  obtain ⟨y, hy⟩ := hFne x hx
  have h1 := hP4 (x + g ⟨x, hx⟩) y (hFK x hx hy)
  rw [hfix, add_sub_cancel_left, inner_sub_right] at h1
  have h2 : ⟪g ⟨x, hx⟩, x⟫ < ⟪g ⟨x, hx⟩, y⟫ := hg ⟨x, hx⟩ y hy
  linarith

/-- **Kakutani's fixed point theorem**: a correspondence with closed graph and nonempty convex values
from a nonempty compact convex subset of a finite-dimensional real normed space to itself has a fixed
point. -/
theorem kakutani {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
    {K : Set V} (hK : IsCompact K) (hc : Convex ℝ K) (hne : K.Nonempty)
    {F : V → Set V} (hFne : ∀ x ∈ K, (F x).Nonempty) (hFK : ∀ x ∈ K, F x ⊆ K)
    (hFc : ∀ x ∈ K, Convex ℝ (F x)) (hcl : IsClosed {z : V × V | z.1 ∈ K ∧ z.2 ∈ F z.1}) :
    ∃ x ∈ K, x ∈ F x := by
  let e : V ≃L[ℝ] EuclideanSpace ℝ (Fin (Module.finrank ℝ V)) := toEuclidean
  have hl : IsLinearMap ℝ e.symm := e.symm.toLinearEquiv.toLinearMap.isLinear
  have hKe : e '' K = e.symm ⁻¹' K := e.toEquiv.image_eq_preimage_symm K
  obtain ⟨y, hy, hfix⟩ := kakutani_inner (K := e.symm ⁻¹' K) (F := fun y => e.symm ⁻¹' F (e.symm y))
    (hKe ▸ hK.image e.continuous) (hc.is_linear_preimage hl)
    (hKe ▸ hne.image _) (fun y hy => (hFne _ hy).preimage e.symm.surjective)
    (fun y hy => preimage_mono (hFK _ hy)) (fun y hy => (hFc _ hy).is_linear_preimage hl)
    (hcl.preimage (f := fun z : EuclideanSpace ℝ _ × EuclideanSpace ℝ _ => (e.symm z.1, e.symm z.2))
      (by fun_prop))
  exact ⟨e.symm y, hy, hfix⟩

end Discipline.Brouwer
