import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Independence.CharacteristicFunction
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.TaylorExpansion
import Mathlib.Topology.Instances.RealVectorSpace
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Tactic

/-! # Maxwell's theorem on rotation invariant distributions -/

namespace Thousand.MaxwellLaw

open MeasureTheory ProbabilityTheory Finset Module RealInnerProductSpace

/-- In dimension at least two, a rotation takes `x` to every vector of the same norm. -/
theorem exists_rotation {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E] (hd : 2 ≤ finrank ℝ E) {x y : E} (h : ‖x‖ = ‖y‖) :
    ∃ R : E ≃ₗᵢ[ℝ] E, LinearMap.det (R.toLinearEquiv : E →ₗ[ℝ] E) = 1 ∧ R x = y := by
  by_cases hxy : x = y
  · exact ⟨LinearIsometryEquiv.refl ℝ E, LinearMap.det_id, hxy⟩
  have hdet : ∀ v : E, v ≠ 0 → LinearMap.det (((ℝ ∙ v)ᗮ).reflection.toLinearEquiv : E →ₗ[ℝ] E) = -1 := by
    intro v hv
    have := ((ℝ ∙ v)ᗮ).det_reflection
    rw [Submodule.orthogonal_orthogonal, finrank_span_singleton hv, pow_one] at this
    exact this
  obtain ⟨w, hw, hw0⟩ : ∃ w ∈ (ℝ ∙ y)ᗮ, w ≠ 0 := by
    refine Submodule.exists_mem_ne_zero_of_ne_bot fun hb => ?_
    have h1 := (ℝ ∙ y).finrank_add_finrank_orthogonal
    rw [hb, finrank_bot] at h1
    have := finrank_span_le_card (R := ℝ) ({y} : Set E)
    simp at this; omega
  refine ⟨((ℝ ∙ (x - y))ᗮ).reflection.trans ((ℝ ∙ w)ᗮ).reflection, ?_, ?_⟩
  · have e : (((((ℝ ∙ (x - y))ᗮ).reflection.trans ((ℝ ∙ w)ᗮ).reflection).toLinearEquiv : E ≃ₗ[ℝ] E) : E →ₗ[ℝ] E) =
        (((ℝ ∙ w)ᗮ).reflection.toLinearEquiv : E →ₗ[ℝ] E) ∘ₗ (((ℝ ∙ (x - y))ᗮ).reflection.toLinearEquiv : E →ₗ[ℝ] E) := rfl
    rw [e, LinearMap.det_comp, hdet _ hw0, hdet _ (sub_ne_zero.2 hxy)]; norm_num
  · rw [LinearIsometryEquiv.trans_apply, Submodule.reflection_sub h]
    refine Submodule.reflection_mem_subspace_eq_self ?_
    rw [Submodule.mem_orthogonal_singleton_iff_inner_right] at hw ⊢
    rw [real_inner_comm]; exact hw

/-- A continuous function with `h (x + y) = h x * h y` for `x, y ≥ 0`, with `h 0 = 1` and `h ≤ 1`, is an exponential function. -/
theorem exp_of_mul {h : ℝ → ℝ} (hc : Continuous h) (h0 : h 0 = 1) (h1 : ∀ x, h x ≤ 1) (hm : ∀ x y, 0 ≤ x → 0 ≤ y → h (x + y) = h x * h y) :
    ∃ c : ℝ, 0 ≤ c ∧ ∀ x, 0 ≤ x → h x = Real.exp (-c * x) := by
  have hpos : ∀ x, 0 ≤ x → 0 < h x := by
    intro x hx
    have nn : ∀ x, 0 ≤ x → 0 ≤ h x := fun x hx => by
      have := hm (x / 2) (x / 2) (by positivity) (by positivity); rw [add_halves] at this; rw [this]; exact mul_self_nonneg _
    refine lt_of_le_of_ne (nn x hx) fun hz => ?_
    have h2 : ∀ n : ℕ, h (x * (1 / 2) ^ n) = 0 := by
      intro n
      induction n with
      | zero => simpa using hz.symm
      | succ n ih =>
        have := hm (x * (1 / 2) ^ (n + 1)) (x * (1 / 2) ^ (n + 1)) (by positivity) (by positivity)
        rw [show x * (1 / 2) ^ (n + 1) + x * (1 / 2) ^ (n + 1) = x * (1 / 2) ^ n by ring, ih] at this
        exact mul_self_eq_zero.1 this.symm
    have h3 : Filter.Tendsto (fun n : ℕ => h (x * (1 / 2) ^ n)) Filter.atTop (nhds (h (x * 0))) :=
      (hc.tendsto _).comp ((tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)).const_mul x)
    simp_rw [h2, mul_zero, h0] at h3
    exact zero_ne_one (tendsto_nhds_unique tendsto_const_nhds h3)
  let L : ℝ → ℝ := fun x => Real.log (h (max x 0))
  have hL : ∀ x y, 0 ≤ x → 0 ≤ y → L (x + y) = L x + L y := fun x y hx hy => by
    simp only [L]; rw [max_eq_left hx, max_eq_left hy, max_eq_left (add_nonneg hx hy), hm x y hx hy, Real.log_mul (hpos x hx).ne' (hpos y hy).ne']
  have hLc : Continuous L := (hc.comp (by fun_prop)).log fun x => (hpos _ (le_max_right _ _)).ne'
  let A : ℝ →+ ℝ := AddMonoidHom.mk' (fun x => L (max x 0) - L (max (-x) 0)) fun x y => by
    have e : max (x + y) 0 + (max (-x) 0 + max (-y) 0) = max (-(x + y)) 0 + (max x 0 + max y 0) := by
      have k : ∀ z : ℝ, max z 0 = max (-z) 0 + z := fun z => by rcases le_total z 0 with h | h <;> simp [h]
      rw [k (x + y), k x, k y]; ring
    have := congrArg L e
    rw [hL _ _ (le_max_right _ _) (by positivity), hL _ _ (le_max_right _ _) (le_max_right _ _), hL _ _ (le_max_right _ _) (by positivity), hL _ _ (le_max_right _ _) (le_max_right _ _)] at this
    linarith
  have hA : Continuous A := by
    change Continuous fun x => L (max x 0) - L (max (-x) 0); fun_prop
  refine ⟨-A 1, ?_, fun x hx => ?_⟩
  · change 0 ≤ -(L (max 1 0) - L (max (-1) 0))
    have : L 0 = 0 := by simp [L, h0]
    have h2 : L 1 ≤ 0 := Real.log_nonpos (hpos _ (le_max_right _ _)).le (h1 _)
    norm_num [this]; exact h2
  · have h2 := map_real_smul A hA x 1
    rw [smul_eq_mul, mul_one, smul_eq_mul] at h2
    have h3 : A x = Real.log (h x) := by
      change L (max x 0) - L (max (-x) 0) = _
      rw [max_eq_left hx, max_eq_right (neg_nonpos.2 hx)]; simp [L, h0, hx]
    rw [neg_neg, mul_comm, ← h2, h3, Real.exp_log (hpos x hx)]

variable {Ω ι : Type*} [MeasurableSpace Ω] [Fintype ι]

/-- Q6796056, **Maxwell's theorem** (Herschel–Maxwell): let `X` be a random vector in `ℝⁿ`, `n ≥ 2`, whose distribution does not change under rotations (isometries with the determinant 1), and whose components are independent. Then all the components have the same normal
distribution with the mean 0 (the variance `v` can be 0, then `X = 0` almost surely). -/
theorem maxwell {P : Measure Ω} [IsProbabilityMeasure P] {X : ι → Ω → ℝ} (hX : ∀ i, AEMeasurable (X i) P) (hn : 2 ≤ Fintype.card ι) (hind : iIndepFun X P)
    (hrot : ∀ R : EuclideanSpace ℝ ι ≃ₗᵢ[ℝ] EuclideanSpace ℝ ι, LinearMap.det (R.toLinearEquiv : EuclideanSpace ℝ ι →ₗ[ℝ] EuclideanSpace ℝ ι) = 1 →
      (P.map fun ω => WithLp.toLp 2 (X · ω)).map R = P.map fun ω => WithLp.toLp 2 (X · ω)) :
    ∃ v : NNReal, ∀ i, P.map (X i) = gaussianReal 0 v := by
  classical
  haveI : ∀ i, IsProbabilityMeasure (P.map (X i)) := fun i => (Measure.isProbabilityMeasure_map_iff (hX i)).2 inferInstance
  set ν := P.map fun ω => WithLp.toLp 2 (X · ω) with hν
  have hφ : ∀ t : EuclideanSpace ℝ ι, charFun ν t = ∏ i, charFun (P.map (X i)) (t i) := (iIndepFun_iff_charFun_pi hX).1 hind
  have hR : ∀ x y : EuclideanSpace ℝ ι, ‖x‖ = ‖y‖ → charFun ν x = charFun ν y := by
    intro x y hxy
    obtain ⟨R, hR1, hR2⟩ := exists_rotation (by simpa using hn) hxy.symm
    conv_lhs => rw [← hrot R hR1]
    rw [charFun_apply, charFun_apply, integral_map R.continuous.measurable.aemeasurable (by fun_prop)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z => ?_)
    simp only []
    rw [← hR2, LinearIsometryEquiv.inner_map_map]
  let f : ι → ℝ → ℂ := fun i => charFun (P.map (X i))
  have f0 : ∀ i, f i 0 = 1 := fun i => by simp [f]
  have s1 : ∀ i a, charFun ν (EuclideanSpace.single i a) = f i a := by
    intro i a
    rw [hφ, prod_eq_single i (fun j _ hj => by simpa [hj] using f0 j) (fun h => absurd (mem_univ _) h)]; simp [f]
  have s2 : ∀ i j, i ≠ j → ∀ a b, charFun ν (EuclideanSpace.single i a + EuclideanSpace.single j b) = f i a * f j b := by
    intro i j hij a b
    rw [hφ, ← mul_prod_erase _ _ (mem_univ i), ← mul_prod_erase _ _ (mem_erase.2 ⟨hij.symm, mem_univ j⟩), prod_eq_one fun k hk => ?_]
    · simp [f, hij, hij.symm]
    · simp only [mem_erase] at hk
      simpa [hk.1, hk.2.1] using f0 k
  haveI : Nontrivial ι := Fintype.one_lt_card_iff_nontrivial.1 (by omega)
  obtain ⟨i, j, hij⟩ := exists_pair_ne ι
  have same : ∀ k a, f k a = f i a := fun k a => by rw [← s1, ← s1]; exact hR _ _ (by simp)
  have even : ∀ a, f i (-a) = f i a := fun a => by rw [← s1, ← s1]; exact hR _ _ (by simp)
  have real : ∀ a, ((f i a).re : ℂ) = f i a := fun a => by
    rw [← Complex.conj_eq_iff_re, ← charFun_neg]; exact even a
  have mul : ∀ a b, f i (Real.sqrt (a ^ 2 + b ^ 2)) = f i a * f i b := by
    intro a b
    rw [← s1, ← same j b, ← s2 i j hij]
    refine hR _ _ ?_
    have h1 : ‖(EuclideanSpace.single i a + EuclideanSpace.single j b : EuclideanSpace ℝ ι)‖ ^ 2 = a ^ 2 + b ^ 2 := by
      rw [norm_add_sq_real]; simp [EuclideanSpace.inner_single_left, hij]
    rw [← h1, Real.sqrt_sq (norm_nonneg _)]; simp
  have hfc : Continuous (f i) := continuous_charFun
  obtain ⟨c, hc0, hc⟩ := exp_of_mul (h := fun x => (f i (Real.sqrt x)).re) (Complex.continuous_re.comp (hfc.comp Real.continuous_sqrt)) (by simp [f0])
    (fun x => (Complex.re_le_norm _).trans (norm_charFun_le_one _)) (fun x y hx hy => by
      have := mul (Real.sqrt x) (Real.sqrt y)
      rw [Real.sq_sqrt hx, Real.sq_sqrt hy] at this
      rw [this, ← real (Real.sqrt x), ← real (Real.sqrt y), ← Complex.ofReal_mul, Complex.ofReal_re]; simp)
  have hc2 : 0 ≤ 2 * c := by positivity
  obtain ⟨v, hv⟩ : ∃ v : NNReal, (v : ℝ) = 2 * c := ⟨⟨2 * c, hc2⟩, rfl⟩
  refine ⟨v, fun k => Measure.ext_of_charFun (funext fun t => ?_)⟩
  change f k t = _
  have h1 := hc (t ^ 2) (sq_nonneg t)
  beta_reduce at h1
  have h2 : f i t = f i |t| := by rcases abs_choice t with h | h <;> rw [h]; exact (even t).symm
  rw [same, h2, ← real, ← Real.sqrt_sq_eq_abs, h1, charFun_gaussianReal]
  have hv' : ((v : ℝ) : ℂ) = 2 * c := by rw [hv, Complex.ofReal_mul, Complex.ofReal_ofNat]
  rw [hv', Complex.ofReal_exp]; congr 1
  push_cast; ring

end Thousand.MaxwellLaw
