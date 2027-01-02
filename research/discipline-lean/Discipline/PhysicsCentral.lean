import Mathlib

/-! # Central forces: angular momentum and the law of areas -/

namespace Discipline.Central

open Set Matrix MeasureTheory

/-- A function with zero derivative on an open interval is constant there. -/
theorem const_on {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] {J : Set ℝ} (hJ : IsOpen J)
    (hc : J.OrdConnected) {f : ℝ → F} (h : ∀ t ∈ J, HasDerivAt f 0 t) {t t' : ℝ} (ht : t ∈ J)
    (ht' : t' ∈ J) : f t = f t' :=
  hJ.is_const_of_deriv_eq_zero hc.isPreconnected
    (fun t ht => (h t ht).differentiableAt.differentiableWithinAt) (fun t ht => (h t ht).deriv) ht ht'

/-- A motion `r` with velocity `v` and acceleration `a` on the time interval `J` under a central force:
at each time the acceleration is a multiple of the position vector. -/
structure Motion {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] (J : Set ℝ) (r v a : ℝ → F) :
    Prop where
  isOpen : IsOpen J
  conn : J.OrdConnected
  velocity : ∀ t ∈ J, HasDerivAt r (v t) t
  acceleration : ∀ t ∈ J, HasDerivAt v (a t) t
  central : ∀ t ∈ J, ∃ c : ℝ, a t = c • r t

section Space

theorem hasDerivAt_cross {f g : ℝ → Fin 3 → ℝ} {f' g' : Fin 3 → ℝ} {t : ℝ} (hf : HasDerivAt f f' t)
    (hg : HasDerivAt g g' t) :
    HasDerivAt (fun t => f t ⨯₃ g t) (f' ⨯₃ g t + f t ⨯₃ g') t := by
  rw [hasDerivAt_pi] at hf hg ⊢
  intro i
  simp only [cross_apply]
  fin_cases i
  · exact (((hf 1).fun_mul (hg 2)).fun_sub ((hf 2).fun_mul (hg 1))).congr_deriv (by simp; ring)
  · exact (((hf 2).fun_mul (hg 0)).fun_sub ((hf 0).fun_mul (hg 2))).congr_deriv (by simp; ring)
  · exact (((hf 0).fun_mul (hg 1)).fun_sub ((hf 1).fun_mul (hg 0))).congr_deriv (by simp; ring)

variable {J : Set ℝ} {r v a : ℝ → Fin 3 → ℝ}

/-- Entry 1, **conservation of angular momentum**: for a motion in space under a central force the angular
momentum (per unit mass) `r × v` is constant. -/
theorem angular_momentum (h : Motion J r v a) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    r t ⨯₃ v t = r t' ⨯₃ v t' := by
  refine const_on h.isOpen h.conn (f := fun t => r t ⨯₃ v t) (fun t ht => ?_) ht ht'
  obtain ⟨c, hc⟩ := h.central t ht
  refine (hasDerivAt_cross (h.velocity t ht) (h.acceleration t ht)).congr_deriv ?_
  rw [hc, cross_self, map_smul, cross_self]; simp

/-- Entry 1, the motion stays in the plane through the centre orthogonal to the angular momentum. -/
theorem planar (h : Motion J r v a) {t t₀ : ℝ} (ht : t ∈ J) (ht₀ : t₀ ∈ J) :
    (r t₀ ⨯₃ v t₀) ⬝ᵥ r t = 0 := by
  rw [angular_momentum h ht₀ ht, dotProduct_comm, dot_self_cross]

/-- Area swept in space by the radius vector between the times `s` and `t` (counted with multiplicity):
the integral of the area `½ |r × v| dt` of the infinitesimal triangles. -/
noncomputable def sweptArea (r v : ℝ → Fin 3 → ℝ) (s t : ℝ) : ℝ :=
  ∫ u in s..t, 1 / 2 * √((r u ⨯₃ v u) ⬝ᵥ (r u ⨯₃ v u))

/-- Entry 1, **Kepler's second law** in space: the area swept between `s` and `t` is `½ |r × v| (t - s)`;
so equal areas are swept in equal times. -/
theorem equal_areas (h : Motion J r v a) {s t t₀ : ℝ} (hs : s ∈ J) (ht : t ∈ J) (ht₀ : t₀ ∈ J) :
    sweptArea r v s t = 1 / 2 * √((r t₀ ⨯₃ v t₀) ⬝ᵥ (r t₀ ⨯₃ v t₀)) * (t - s) := by
  rw [sweptArea, intervalIntegral.integral_congr (g := fun _ =>
    1 / 2 * √((r t₀ ⨯₃ v t₀) ⬝ᵥ (r t₀ ⨯₃ v t₀))) fun u hu => by
      simp only [angular_momentum h (h.conn.uIcc_subset hs ht hu) ht₀]]
  rw [intervalIntegral.integral_const, smul_eq_mul, mul_comm]

end Space

section Plane

variable {J : Set ℝ} {r v a : ℝ → ℝ × ℝ}

/-- Angular momentum (per unit mass) of a plane motion: `x y' - y x'`. -/
def angMom (r v : ℝ × ℝ) : ℝ := r.1 * v.2 - r.2 * v.1

/-- Entry 1, conservation of angular momentum for a plane motion. -/
theorem angMom_const (h : Motion J r v a) {t t' : ℝ} (ht : t ∈ J) (ht' : t' ∈ J) :
    angMom (r t) (v t) = angMom (r t') (v t') := by
  refine const_on h.isOpen h.conn (f := fun t => angMom (r t) (v t)) (fun t ht => ?_) ht ht'
  obtain ⟨c, hc⟩ := h.central t ht
  have hr := h.velocity t ht
  have hv := h.acceleration t ht
  rw [hc] at hv
  have fst' : ∀ {f : ℝ → ℝ × ℝ} {f' : ℝ × ℝ}, HasDerivAt f f' t → HasDerivAt (fun t => (f t).1) f'.1 t :=
    fun h => (ContinuousLinearMap.fst ℝ ℝ ℝ).hasFDerivAt.comp_hasDerivAt t h
  have snd' : ∀ {f : ℝ → ℝ × ℝ} {f' : ℝ × ℝ}, HasDerivAt f f' t → HasDerivAt (fun t => (f t).2) f'.2 t :=
    fun h => (ContinuousLinearMap.snd ℝ ℝ ℝ).hasFDerivAt.comp_hasDerivAt t h
  refine (((fst' hr).fun_mul (snd' hv)).fun_sub ((snd' hr).fun_mul (fst' hv))).congr_deriv ?_
  simp only [Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; ring

/-- The sector swept by the radius vector between the times `s` and `t`: the points `k r(u)` with
`0 < k < 1` and `s < u < t`. -/
def sector (r : ℝ → ℝ × ℝ) (s t : ℝ) : Set (ℝ × ℝ) :=
  (fun p : ℝ × ℝ => p.1 • r p.2) '' (Ioo 0 1 ×ˢ Ioo s t)

/-- Square of the distance to the centre. -/
def distSq (x : ℝ × ℝ) : ℝ := x.1 ^ 2 + x.2 ^ 2

/-- The signed angle by which the radius vector turns between the times `s` and `t`: the integral of
`θ' = (x y' - y x') / (x² + y²)`. That it is the polar angle is `polar`. -/
noncomputable def turnedAngle (r v : ℝ → ℝ × ℝ) (s t : ℝ) : ℝ :=
  ∫ u in s..t, angMom (r u) (v u) / distSq (r u)

theorem hasDerivAt_fst {f : ℝ → ℝ × ℝ} {f' : ℝ × ℝ} {t : ℝ} (h : HasDerivAt f f' t) :
    HasDerivAt (fun t => (f t).1) f'.1 t :=
  (ContinuousLinearMap.fst ℝ ℝ ℝ).hasFDerivAt.comp_hasDerivAt t h

theorem hasDerivAt_snd {f : ℝ → ℝ × ℝ} {f' : ℝ × ℝ} {t : ℝ} (h : HasDerivAt f f' t) :
    HasDerivAt (fun t => (f t).2) f'.2 t :=
  (ContinuousLinearMap.snd ℝ ℝ ℝ).hasFDerivAt.comp_hasDerivAt t h

theorem continuousOn_angle {r v : ℝ → ℝ × ℝ} (hr : ContinuousOn r J) (hv : ContinuousOn v J)
    (h0 : ∀ u ∈ J, distSq (r u) ≠ 0) : ContinuousOn (fun u => angMom (r u) (v u) / distSq (r u)) J := by
  have r1 : ContinuousOn (fun u => (r u).1) J := continuous_fst.comp_continuousOn hr
  have r2 : ContinuousOn (fun u => (r u).2) J := continuous_snd.comp_continuousOn hr
  have v1 : ContinuousOn (fun u => (v u).1) J := continuous_fst.comp_continuousOn hv
  have v2 : ContinuousOn (fun u => (v u).2) J := continuous_snd.comp_continuousOn hv
  exact ((r1.mul v2).sub (r2.mul v1)).div ((r1.pow 2).add (r2.pow 2)) h0

theorem distSq_pos {x y : ℝ × ℝ} (h : angMom x y ≠ 0) : 0 < distSq x := by
  have h0 : 0 ≤ distSq x := by rw [distSq]; positivity
  refine lt_of_le_of_ne h0 fun h1 => h ?_
  rw [distSq] at h1
  have e1 : x.1 = 0 := by nlinarith [sq_nonneg x.1, sq_nonneg x.2]
  have e2 : x.2 = 0 := by nlinarith [sq_nonneg x.1, sq_nonneg x.2]
  simp [angMom, e1, e2]

theorem Motion.continuousOn_angle (h : Motion J r v a) {s : ℝ} (hs : s ∈ J)
    (hL : angMom (r s) (v s) ≠ 0) : ContinuousOn (fun u => angMom (r u) (v u) / distSq (r u)) J :=
  Central.continuousOn_angle (fun u hu => (h.velocity u hu).continuousAt.continuousWithinAt)
    (fun u hu => (h.acceleration u hu).continuousAt.continuousWithinAt) fun u hu =>
      (distSq_pos (y := v u) (by rwa [angMom_const h hu hs])).ne'

/-- With nonzero angular momentum the angle turned since the time `s` has the derivative
`(x y' - y x') / (x² + y²)`. -/
theorem hasDerivAt_turnedAngle (h : Motion J r v a) {s t : ℝ} (hs : s ∈ J) (ht : t ∈ J)
    (hL : angMom (r s) (v s) ≠ 0) :
    HasDerivAt (turnedAngle r v s) (angMom (r t) (v t) / distSq (r t)) t := by
  have hc := h.continuousOn_angle hs hL
  exact intervalIntegral.integral_hasDerivAt_right
    (hc.mono (h.conn.uIcc_subset hs ht)).intervalIntegrable
    (hc.stronglyMeasurableAtFilter h.isOpen t ht) (hc.continuousAt (h.isOpen.mem_nhds ht))

/-- The radius vector turns by `turnedAngle`: the direction of `r(t)` is the direction of `r(s)` rotated by
the angle `θ`, that is `r(t) / |r(t)| = (cos θ x - sin θ y, sin θ x + cos θ y)` for `(x, y) = r(s) / |r(s)|`. -/
theorem polar (h : Motion J r v a) {s t : ℝ} (hs : s ∈ J) (ht : t ∈ J) (hL : angMom (r s) (v s) ≠ 0) :
    (r t).1 / √(distSq (r t)) = Real.cos (turnedAngle r v s t) * ((r s).1 / √(distSq (r s))) -
        Real.sin (turnedAngle r v s t) * ((r s).2 / √(distSq (r s))) ∧
      (r t).2 / √(distSq (r t)) = Real.sin (turnedAngle r v s t) * ((r s).1 / √(distSq (r s))) +
        Real.cos (turnedAngle r v s t) * ((r s).2 / √(distSq (r s))) := by
  have hpos : ∀ u ∈ J, 0 < distSq (r u) := fun u hu =>
    distSq_pos (y := v u) (by rwa [angMom_const h hu hs])
  have hX : ∀ u ∈ J, HasDerivAt (fun u => (r u).1 / √(distSq (r u)))
      (-(angMom (r u) (v u) / distSq (r u)) * ((r u).2 / √(distSq (r u)))) u := fun u hu => by
    have h1 := hasDerivAt_fst (h.velocity u hu)
    have h2 := hasDerivAt_snd (h.velocity u hu)
    have hρ := hpos u hu
    have h3 : HasDerivAt (fun u => √(distSq (r u))) _ u :=
      ((h1.fun_pow 2).fun_add (h2.fun_pow 2)).sqrt hρ.ne'
    have hq : 0 < √(distSq (r u)) := Real.sqrt_pos.2 hρ
    have hq2 : √(distSq (r u)) ^ 2 = (r u).1 ^ 2 + (r u).2 ^ 2 := Real.sq_sqrt hρ.le
    have hq3 : distSq (r u) = √(distSq (r u)) ^ 2 := (Real.sq_sqrt hρ.le).symm
    refine (h1.fun_div h3 hq.ne').congr_deriv ?_
    change _ / √(distSq (r u)) ^ 2 = _
    rw [show distSq (r u) = (r u).1 ^ 2 + (r u).2 ^ 2 from rfl] at *
    generalize √((r u).1 ^ 2 + (r u).2 ^ 2) = q at *
    rw [hq3, angMom]; field_simp; push_cast
    linear_combination 2 * (v u).1 * hq2
  have hY : ∀ u ∈ J, HasDerivAt (fun u => (r u).2 / √(distSq (r u)))
      (angMom (r u) (v u) / distSq (r u) * ((r u).1 / √(distSq (r u)))) u := fun u hu => by
    have h1 := hasDerivAt_fst (h.velocity u hu)
    have h2 := hasDerivAt_snd (h.velocity u hu)
    have hρ := hpos u hu
    have h3 : HasDerivAt (fun u => √(distSq (r u))) _ u :=
      ((h1.fun_pow 2).fun_add (h2.fun_pow 2)).sqrt hρ.ne'
    have hq : 0 < √(distSq (r u)) := Real.sqrt_pos.2 hρ
    have hq2 : √(distSq (r u)) ^ 2 = (r u).1 ^ 2 + (r u).2 ^ 2 := Real.sq_sqrt hρ.le
    have hq3 : distSq (r u) = √(distSq (r u)) ^ 2 := (Real.sq_sqrt hρ.le).symm
    refine (h2.fun_div h3 hq.ne').congr_deriv ?_
    change _ / √(distSq (r u)) ^ 2 = _
    rw [show distSq (r u) = (r u).1 ^ 2 + (r u).2 ^ 2 from rfl] at *
    generalize √((r u).1 ^ 2 + (r u).2 ^ 2) = q at *
    rw [hq3, angMom]; field_simp; push_cast
    linear_combination 2 * (v u).2 * hq2
  have h0 : turnedAngle r v s s = 0 := by simp [turnedAngle]
  -- rotating the direction back gives two constants
  have hA := const_on h.isOpen h.conn (f := fun u => Real.cos (turnedAngle r v s u) *
      ((r u).1 / √(distSq (r u))) + Real.sin (turnedAngle r v s u) * ((r u).2 / √(distSq (r u))))
    (fun u hu => by
      have hθ := hasDerivAt_turnedAngle h hs hu hL
      exact ((hθ.cos.fun_mul (hX u hu)).fun_add (hθ.sin.fun_mul (hY u hu))).congr_deriv (by ring)) ht hs
  have hB := const_on h.isOpen h.conn (f := fun u => Real.cos (turnedAngle r v s u) *
      ((r u).2 / √(distSq (r u))) - Real.sin (turnedAngle r v s u) * ((r u).1 / √(distSq (r u))))
    (fun u hu => by
      have hθ := hasDerivAt_turnedAngle h hs hu hL
      exact ((hθ.cos.fun_mul (hY u hu)).fun_sub (hθ.sin.fun_mul (hX u hu))).congr_deriv (by ring)) ht hs
  simp only [h0, Real.cos_zero, Real.sin_zero, one_mul, zero_mul, add_zero, sub_zero] at hA hB
  have hcs := Real.sin_sq_add_cos_sq (turnedAngle r v s t)
  constructor
  · rw [← hA, ← hB]; linear_combination -((r t).1 / √(distSq (r t))) * hcs
  · rw [← hA, ← hB]; linear_combination -((r t).2 / √(distSq (r t))) * hcs

/-- With nonzero angular momentum the radius vector sweeps no point twice as long as it turns by at most
one full turn. -/
theorem injOn_sweep (h : Motion J r v a) {s t : ℝ} (hst : s ≤ t) (hs : s ∈ J) (ht : t ∈ J)
    (hL : angMom (r s) (v s) ≠ 0) (hang : |turnedAngle r v s t| ≤ 2 * Real.pi) :
    InjOn (fun p : ℝ × ℝ => p.1 • r p.2) (Ioo 0 1 ×ˢ Ioo s t) := by
  obtain ⟨θ, hθ⟩ : ∃ θ, θ = turnedAngle r v s := ⟨_, rfl⟩
  obtain ⟨L, hLd⟩ : ∃ L, L = angMom (r s) (v s) := ⟨_, rfl⟩
  have hsub : Icc s t ⊆ J := h.conn.out hs ht
  have hpos : ∀ u ∈ J, 0 < distSq (r u) := fun u hu =>
    distSq_pos (y := v u) (by rwa [angMom_const h hu hs])
  have hd : ∀ u ∈ Icc s t, HasDerivAt θ (L / distSq (r u)) u := fun u hu => by
    rw [hθ, hLd, ← angMom_const h (hsub hu) hs]
    exact hasDerivAt_turnedAngle h hs (hsub hu) hL
  -- `L θ` increases
  have hmono : StrictMonoOn (fun u => L * θ u) (Icc s t) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc s t)
      (fun u hu => ((hd u hu).const_mul L).continuousAt.continuousWithinAt) fun u hu => ?_
    have hu := interior_subset hu
    rw [((hd u hu).const_mul L).deriv]
    have h1 := hpos u (hsub hu)
    have h2 : 0 < L ^ 2 := by rw [hLd]; positivity
    have : L * (L / distSq (r u)) = L ^ 2 / distSq (r u) := by ring
    rw [this]; positivity
  have h0 : θ s = 0 := by simp [hθ, turnedAngle]
  have hclose : ∀ u ∈ Ioo s t, ∀ u' ∈ Ioo s t, |θ u - θ u'| < 2 * Real.pi := fun u hu u' hu' => by
    have hL0 : 0 < |L| := by rw [hLd]; exact abs_pos.2 hL
    have m1 := hmono (left_mem_Icc.2 hst) (Ioo_subset_Icc_self hu) hu.1
    have m2 := hmono (Ioo_subset_Icc_self hu) (right_mem_Icc.2 hst) hu.2
    have m3 := hmono (left_mem_Icc.2 hst) (Ioo_subset_Icc_self hu') hu'.1
    have m4 := hmono (Ioo_subset_Icc_self hu') (right_mem_Icc.2 hst) hu'.2
    simp only [h0, mul_zero] at m1 m2 m3 m4
    have h1 : |L| * |θ u - θ u'| < |L| * |θ t| := by
      rw [← abs_mul, ← abs_mul, mul_sub]
      exact (abs_lt.2 ⟨by linarith, by linarith⟩).trans_le (le_abs_self _)
    rw [hθ] at h1 ⊢
    exact (lt_of_mul_lt_mul_left h1 hL0.le).trans_le hang
  rintro ⟨k, u⟩ ⟨⟨hk, -⟩, hu⟩ ⟨k', u'⟩ ⟨⟨hk', -⟩, hu'⟩ heq
  simp only at hk hk' hu hu' heq
  have hρ := hpos u (hsub (Ioo_subset_Icc_self hu))
  have hρ' := hpos u' (hsub (Ioo_subset_Icc_self hu'))
  have e1 : k * (r u).1 = k' * (r u').1 := by simpa using congrArg Prod.fst heq
  have e2 : k * (r u).2 = k' * (r u').2 := by simpa using congrArg Prod.snd heq
  have hq := Real.sqrt_pos.2 hρ
  have hq' := Real.sqrt_pos.2 hρ'
  have hq2 := Real.sq_sqrt hρ.le
  have hq2' := Real.sq_sqrt hρ'.le
  have e3 : k * √(distSq (r u)) = k' * √(distSq (r u')) := by
    refine (sq_eq_sq₀ (by positivity) (by positivity)).1 ?_
    rw [mul_pow, mul_pow, hq2, hq2', distSq, distSq]
    linear_combination (k * (r u).1 + k' * (r u').1) * e1 + (k * (r u).2 + k' * (r u').2) * e2
  obtain ⟨p1, p2⟩ := polar h hs (hsub (Ioo_subset_Icc_self hu)) hL
  obtain ⟨p1', p2'⟩ := polar h hs (hsub (Ioo_subset_Icc_self hu')) hL
  have d1 : (r u).1 / √(distSq (r u)) = (r u').1 / √(distSq (r u')) := by
    rw [div_eq_div_iff hq.ne' hq'.ne']
    refine mul_left_cancel₀ (mul_pos hk hk').ne' ?_
    linear_combination (k' * √(distSq (r u'))) * e1 - (k' * (r u').1) * e3
  have d2 : (r u).2 / √(distSq (r u)) = (r u').2 / √(distSq (r u')) := by
    rw [div_eq_div_iff hq.ne' hq'.ne']
    refine mul_left_cancel₀ (mul_pos hk hk').ne' ?_
    linear_combination (k' * √(distSq (r u'))) * e2 - (k' * (r u').2) * e3
  have hunit : ∀ w ∈ J, ((r w).1 / √(distSq (r w))) ^ 2 + ((r w).2 / √(distSq (r w))) ^ 2 = 1 :=
    fun w hw => by
      have := hpos w hw
      rw [div_pow, div_pow, Real.sq_sqrt this.le, ← add_div]; exact div_self this.ne'
  have hcos : Real.cos (θ u - θ u') = 1 := by
    have n1 := hunit s hs
    have n2 : (r u).1 / √(distSq (r u)) * ((r u').1 / √(distSq (r u'))) +
        (r u).2 / √(distSq (r u)) * ((r u').2 / √(distSq (r u'))) = 1 := by
      rw [← d1, ← d2, ← pow_two, ← pow_two]; exact hunit u (hsub (Ioo_subset_Icc_self hu))
    rw [p1, p2, p1', p2'] at n2
    rw [Real.cos_sub, hθ]
    linear_combination n2 - (Real.cos (turnedAngle r v s u) * Real.cos (turnedAngle r v s u') +
      Real.sin (turnedAngle r v s u) * Real.sin (turnedAngle r v s u')) * n1
  obtain ⟨b1, b2⟩ := abs_lt.1 (hclose u hu u' hu')
  have h1 := (Real.cos_eq_one_iff_of_lt_of_lt (by linarith) b2).1 hcos
  have huu : u = u' := hmono.injOn (Ioo_subset_Icc_self hu) (Ioo_subset_Icc_self hu')
    (by simp only [sub_eq_zero.1 h1])
  subst huu
  rw [mul_right_cancel₀ hq.ne' e3]

/-- The derivative of `(k, u) ↦ k r(u)`. -/
noncomputable def sweepDeriv (r v : ℝ → ℝ × ℝ) (p : ℝ × ℝ) : ℝ × ℝ →L[ℝ] ℝ × ℝ :=
  (ContinuousLinearMap.fst ℝ ℝ ℝ).smulRight (r p.2) +
    (ContinuousLinearMap.snd ℝ ℝ ℝ).smulRight (p.1 • v p.2)

theorem hasFDerivAt_sweep (h : Motion J r v a) {p : ℝ × ℝ} (hp : p.2 ∈ J) :
    HasFDerivAt (fun p : ℝ × ℝ => p.1 • r p.2) (sweepDeriv r v p) p := by
  have h1 : HasFDerivAt (fun p : ℝ × ℝ => r p.2)
      ((ContinuousLinearMap.snd ℝ ℝ ℝ).smulRight (v p.2)) p := by
    have := (h.velocity p.2 hp).hasFDerivAt.comp p (hasFDerivAt_snd (𝕜 := ℝ) (p := p))
    refine this.congr_fderiv ?_
    ext <;> simp
  refine ((hasFDerivAt_fst (𝕜 := ℝ) (p := p)).fun_smul h1).congr_fderiv ?_
  ext <;> simp [sweepDeriv]

theorem det_sweepDeriv (p : ℝ × ℝ) : (sweepDeriv r v p).det = p.1 * angMom (r p.2) (v p.2) := by
  rw [ContinuousLinearMap.det, ← LinearMap.det_toMatrix (Module.Basis.finTwoProd ℝ), det_fin_two]
  simp [LinearMap.toMatrix_apply, sweepDeriv, angMom]; ring

/-- The area of the swept sector if no point is swept twice. -/
theorem area_sector_of_injOn (h : Motion J r v a) {s t t₀ : ℝ} (hst : s ≤ t) (hs : s ∈ J) (ht : t ∈ J)
    (ht₀ : t₀ ∈ J) (hinj : InjOn (fun p : ℝ × ℝ => p.1 • r p.2) (Ioo 0 1 ×ˢ Ioo s t)) :
    volume (sector r s t) = ENNReal.ofReal (1 / 2 * |angMom (r t₀) (v t₀)| * (t - s)) := by
  set L := angMom (r t₀) (v t₀) with hL
  set S : Set (ℝ × ℝ) := Ioo 0 1 ×ˢ Ioo s t with hS
  have hSm : MeasurableSet S := measurableSet_Ioo.prod measurableSet_Ioo
  have hJ : ∀ p ∈ S, p.2 ∈ J := fun p hp => h.conn.out hs ht (Ioo_subset_Icc_self hp.2)
  have hdet : ∀ p ∈ S, |(sweepDeriv r v p).det| = p.1 * |L| := fun p hp => by
    rw [det_sweepDeriv, angMom_const h (hJ p hp) ht₀, abs_mul, abs_of_pos hp.1.1]
  rw [sector, ← lintegral_abs_det_fderiv_eq_addHaar_image volume hSm
      (fun p hp => (hasFDerivAt_sweep h (hJ p hp)).hasFDerivWithinAt) hinj,
    setLIntegral_congr_fun hSm fun p hp => by rw [hdet p hp]]
  have hint : IntegrableOn (fun p : ℝ × ℝ => p.1 * |L|) S := by
    refine (Continuous.integrableOn_Icc (a := ((0 : ℝ), s)) (b := (1, t)) (by fun_prop)).mono_set ?_
    rw [← Icc_prod_Icc]
    exact prod_mono Ioo_subset_Icc_self Ioo_subset_Icc_self
  rw [← ofReal_integral_eq_lintegral_ofReal hint
    ((ae_restrict_iff' hSm).2 (.of_forall fun p hp => mul_nonneg hp.1.1.le (abs_nonneg _)))]
  congr 1
  rw [hS, Measure.volume_eq_prod, setIntegral_prod_mul (fun k : ℝ => k) fun _ => |L|,
    ← integral_Ioc_eq_integral_Ioo, ← integral_Ioc_eq_integral_Ioo,
    ← intervalIntegral.integral_of_le zero_le_one, ← intervalIntegral.integral_of_le hst]
  simp; ring

/-- Entry 1, **Kepler's second law** in the plane, with the true area (Lebesgue measure) of the swept
sector: as long as the radius vector turns by at most one full turn, the sector swept between the times
`s ≤ t` has the area `½ |x y' - y x'| (t - s)`, where `x y' - y x'` is the constant angular momentum. For
angular momentum `0` the motion is radial (on a line as long as it does not meet the centre), and the area is `0`. -/
theorem area_sector (h : Motion J r v a) {s t t₀ : ℝ} (hst : s ≤ t) (hs : s ∈ J) (ht : t ∈ J)
    (ht₀ : t₀ ∈ J) (hang : |turnedAngle r v s t| ≤ 2 * Real.pi) :
    volume (sector r s t) = ENNReal.ofReal (1 / 2 * |angMom (r t₀) (v t₀)| * (t - s)) := by
  by_cases hL : angMom (r s) (v s) = 0
  · have hJ : ∀ p ∈ Ioo (0 : ℝ) 1 ×ˢ Ioo s t, p.2 ∈ J := fun p hp =>
      h.conn.out hs ht (Ioo_subset_Icc_self hp.2)
    rw [← angMom_const h hs ht₀, hL, sector, addHaar_image_eq_zero_of_det_fderivWithin_eq_zero volume
      (fun p hp => (hasFDerivAt_sweep h (hJ p hp)).hasFDerivWithinAt) fun p hp => by
        rw [det_sweepDeriv, angMom_const h (hJ p hp) hs, hL, mul_zero]]
    simp
  · exact area_sector_of_injOn h hst hs ht ht₀ (injOn_sweep h hst hs ht hL hang)

/-- Entry 1, **equal areas in equal times** for the true areas of the swept sectors, for time intervals in
which the radius vector turns by at most one full turn. -/
theorem equal_areas_plane (h : Motion J r v a) {s t s' t' : ℝ} (hst : s ≤ t) (hs : s ∈ J) (ht : t ∈ J)
    (hst' : s' ≤ t') (hs' : s' ∈ J) (ht' : t' ∈ J) (he : t - s = t' - s')
    (hang : |turnedAngle r v s t| ≤ 2 * Real.pi) (hang' : |turnedAngle r v s' t'| ≤ 2 * Real.pi) :
    volume (sector r s t) = volume (sector r s' t') := by
  rw [area_sector h hst hs ht hs hang, area_sector h hst' hs' ht' hs hang', he]

/-- Entry 1, the law of areas near every time, with no condition on the angle: each time `t₀` of the motion
has a neighbourhood such that the sector swept in any time interval inside it has the area
`½ |x y' - y x'| (t - s)`. -/
theorem area_sector_near (h : Motion J r v a) {t₀ : ℝ} (ht₀ : t₀ ∈ J) :
    ∃ δ > 0, ∀ s t, t₀ - δ < s → s ≤ t → t < t₀ + δ → s ∈ J ∧ t ∈ J ∧
      volume (sector r s t) = ENNReal.ofReal (1 / 2 * |angMom (r t₀) (v t₀)| * (t - s)) := by
  obtain ⟨δ₁, hδ₁, hball⟩ := Metric.isOpen_iff.1 h.isOpen t₀ ht₀
  have hmem : ∀ s, t₀ - δ₁ < s → s < t₀ + δ₁ → s ∈ J := fun s h1 h2 => hball (by
    rw [Metric.mem_ball, Real.dist_eq, abs_lt]; constructor <;> linarith)
  by_cases hL : angMom (r t₀) (v t₀) = 0
  · refine ⟨δ₁, hδ₁, fun s t h1 h2 h3 => ?_⟩
    have hs := hmem s h1 (by linarith)
    have ht := hmem t (by linarith) h3
    refine ⟨hs, ht, area_sector h h2 hs ht ht₀ ?_⟩
    have : turnedAngle r v s t = 0 := by
      rw [turnedAngle, intervalIntegral.integral_congr (g := fun _ => 0) fun u hu => by
        simp only [angMom_const h (h.conn.uIcc_subset hs ht hu) ht₀, hL, zero_div]]
      simp
    rw [this, abs_zero]; positivity
  · have hc := (hasDerivAt_turnedAngle h ht₀ ht₀ hL).continuousAt
    obtain ⟨δ₂, hδ₂, hclose⟩ := Metric.continuousAt_iff.1 hc Real.pi Real.pi_pos
    have h0 : turnedAngle r v t₀ t₀ = 0 := by simp [turnedAngle]
    refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, fun s t h1 h2 h3 => ?_⟩
    have m1 := min_le_left δ₁ δ₂
    have m2 := min_le_right δ₁ δ₂
    have hs := hmem s (by linarith) (by linarith)
    have ht := hmem t (by linarith) (by linarith)
    refine ⟨hs, ht, area_sector h h2 hs ht ht₀ ?_⟩
    have a1 := hclose (x := s) (by rw [Real.dist_eq, abs_lt]; constructor <;> linarith)
    have a2 := hclose (x := t) (by rw [Real.dist_eq, abs_lt]; constructor <;> linarith)
    rw [h0, dist_zero_right, Real.norm_eq_abs, abs_lt] at a1 a2
    have hint : ∀ u ∈ J, IntervalIntegrable (fun u => angMom (r u) (v u) / distSq (r u)) volume t₀ u :=
      fun u hu => ((h.continuousOn_angle ht₀ hL).mono (h.conn.uIcc_subset ht₀ hu)).intervalIntegrable
    have hadd : turnedAngle r v s t = turnedAngle r v t₀ t - turnedAngle r v t₀ s :=
      (intervalIntegral.integral_interval_sub_left (hint t ht) (hint s hs)).symm
    rw [hadd, abs_le]; constructor <;> linarith

/-- The model is satisfiable with nonzero angular momentum: free motion on a line that misses the centre.
Radial motion, with angular momentum `0`, is included as well. -/
example : Motion univ (fun t => ((1, t) : ℝ × ℝ)) (fun _ => (0, 1)) (fun _ => 0) ∧
    angMom (1, 0) (0, 1) = 1 ∧
    Motion univ (fun t => ((t, 0) : ℝ × ℝ)) (fun _ => (1, 0)) (fun _ => 0) :=
  ⟨⟨isOpen_univ, ordConnected_univ, fun t _ => (hasDerivAt_const t _).prodMk (hasDerivAt_id t),
    fun t _ => hasDerivAt_const t _, fun t _ => ⟨0, by simp⟩⟩, by simp [angMom],
    ⟨isOpen_univ, ordConnected_univ, fun t _ => (hasDerivAt_id t).prodMk (hasDerivAt_const t _),
    fun t _ => hasDerivAt_const t _, fun t _ => ⟨0, by simp⟩⟩⟩

end Plane

end Discipline.Central
