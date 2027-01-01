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

/-- Entry 1, **Kepler's second law** in the plane, with the true area (Lebesgue measure) of the swept
sector: as long as no point is swept twice, the sector swept between the times `s < t` has the area
`½ |x y' - y x'| (t - s)`, where `x y' - y x'` is the constant angular momentum. -/
theorem area_sector (h : Motion J r v a) {s t t₀ : ℝ} (hst : s ≤ t) (hs : s ∈ J) (ht : t ∈ J)
    (ht₀ : t₀ ∈ J) (hinj : InjOn (fun p : ℝ × ℝ => p.1 • r p.2) (Ioo 0 1 ×ˢ Ioo s t)) :
    volume (sector r s t) = ENNReal.ofReal (1 / 2 * |angMom (r t₀) (v t₀)| * (t - s)) := by
  set L := angMom (r t₀) (v t₀) with hL
  set S : Set (ℝ × ℝ) := Ioo 0 1 ×ˢ Ioo s t with hS
  have hSm : MeasurableSet S := measurableSet_Ioo.prod measurableSet_Ioo
  have hJ : ∀ p ∈ S, p.2 ∈ J := fun p hp => h.conn.out hs ht (Ioo_subset_Icc_self hp.2)
  let f' : ℝ × ℝ → ℝ × ℝ →L[ℝ] ℝ × ℝ := fun p =>
    (ContinuousLinearMap.fst ℝ ℝ ℝ).smulRight (r p.2) +
      (ContinuousLinearMap.snd ℝ ℝ ℝ).smulRight (p.1 • v p.2)
  have hf' : ∀ p ∈ S, HasFDerivWithinAt (fun p : ℝ × ℝ => p.1 • r p.2) (f' p) S p := fun p hp => by
    have h1 : HasFDerivAt (fun p : ℝ × ℝ => r p.2)
        ((ContinuousLinearMap.snd ℝ ℝ ℝ).smulRight (v p.2)) p := by
      have := (h.velocity p.2 (hJ p hp)).hasFDerivAt.comp p (hasFDerivAt_snd (𝕜 := ℝ) (p := p))
      refine this.congr_fderiv ?_
      ext <;> simp
    have h2 := (hasFDerivAt_fst (𝕜 := ℝ) (p := p)).fun_smul h1
    refine (h2.congr_fderiv ?_).hasFDerivWithinAt
    ext <;> simp [f']
  have hdet : ∀ p ∈ S, |(f' p).det| = p.1 * |L| := fun p hp => by
    have h1 : (f' p).det = p.1 * angMom (r p.2) (v p.2) := by
      rw [ContinuousLinearMap.det, ← LinearMap.det_toMatrix (Module.Basis.finTwoProd ℝ), det_fin_two]
      simp [LinearMap.toMatrix_apply, f', angMom]; ring
    rw [h1, angMom_const h (hJ p hp) ht₀, abs_mul, abs_of_pos hp.1.1]
  rw [sector, ← lintegral_abs_det_fderiv_eq_addHaar_image volume hSm hf' hinj,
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

/-- Entry 1, **equal areas in equal times** for the true areas of the swept sectors. -/
theorem equal_areas_plane (h : Motion J r v a) {s t s' t' : ℝ} (hst : s ≤ t) (hs : s ∈ J) (ht : t ∈ J)
    (hst' : s' ≤ t') (hs' : s' ∈ J) (ht' : t' ∈ J) (he : t - s = t' - s')
    (hinj : InjOn (fun p : ℝ × ℝ => p.1 • r p.2) (Ioo 0 1 ×ˢ Ioo s t))
    (hinj' : InjOn (fun p : ℝ × ℝ => p.1 • r p.2) (Ioo 0 1 ×ˢ Ioo s' t')) :
    volume (sector r s t) = volume (sector r s' t') := by
  rw [area_sector h hst hs ht hs hinj, area_sector h hst' hs' ht' hs hinj', he]

/-- The assumptions of `area_sector` can be met: free motion on a line that misses the centre. -/
example : Motion univ (fun t => ((1, t) : ℝ × ℝ)) (fun _ => (0, 1)) (fun _ => 0) ∧
    ∀ s t, InjOn (fun p : ℝ × ℝ => p.1 • ((1, p.2) : ℝ × ℝ)) (Ioo 0 1 ×ˢ Ioo s t) := by
  refine ⟨⟨isOpen_univ, ordConnected_univ, fun t _ => (hasDerivAt_const t _).prodMk (hasDerivAt_id t),
    fun t _ => hasDerivAt_const t _, fun t _ => ⟨0, by simp⟩⟩, fun s t p hp q hq hpq => ?_⟩
  simp only [Prod.smul_mk, smul_eq_mul, mul_one, Prod.mk.injEq] at hpq
  exact Prod.ext hpq.1 (mul_left_cancel₀ hp.1.1.ne' (by rw [hpq.2, hpq.1]))

end Plane

end Discipline.Central
