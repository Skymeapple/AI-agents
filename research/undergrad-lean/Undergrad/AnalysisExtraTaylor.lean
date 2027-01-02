import Mathlib
import Undergrad.AnalysisGeometry

/-!
# Taylor-Young from differentiability at a point (entry 76), semidefinite Hessians (entry 91)
-/

open Filter Topology Set Metric Asymptotics

namespace Undergrad.TaylorYoungMultivar

open scoped Nat

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F]

/-- The function `t ↦ D^j f (x + t h) (h, ..., h)` has derivative `D^(j+1) f (x + t h) (h, ..., h)`. -/
theorem hasDerivAt_line {f : E → F} {x h : E} {j : ℕ} {t : ℝ}
    (hd : DifferentiableAt ℝ (iteratedFDeriv ℝ j f) (x + t • h)) :
    HasDerivAt (fun t : ℝ ↦ iteratedFDeriv ℝ j f (x + t • h) fun _ ↦ h)
      (iteratedFDeriv ℝ (j + 1) f (x + t • h) fun _ ↦ h) t := by
  have h1 : HasDerivAt (fun t : ℝ ↦ x + t • h) h t := by
    simpa using ((hasDerivAt_id t).smul_const h).const_add x
  have h2 := hd.hasFDerivAt.comp_hasDerivAt t h1
  have h3 := (ContinuousMultilinearMap.apply ℝ (fun _ : Fin j ↦ E) F
    fun _ ↦ h).hasFDerivAt.comp_hasDerivAt t h2
  exact h3

/-- Entry 76. **Taylor-Young formula in several variables**, for a function which is `n + 1` times
differentiable at `x` only: `f, Df, ..., D^(n-1) f` are differentiable near `x` and `D^n f` is differentiable
at `x`. Then `f (x + h) = ∑_{k ≤ n + 1} (1/k!) D^k f(x)(h, ..., h) + o(‖h‖^(n + 1))` as `h → 0`. -/
theorem taylor_isLittleO_of_differentiableAt {f : E → F} {x : E} {n : ℕ}
    (hd : ∀ k < n, ∀ᶠ y in 𝓝 x, DifferentiableAt ℝ (iteratedFDeriv ℝ k f) y)
    (hn : DifferentiableAt ℝ (iteratedFDeriv ℝ n f) x) :
    (fun h ↦ f (x + h) - ∑ k ∈ Finset.range (n + 2),
      (k ! : ℝ)⁻¹ • iteratedFDeriv ℝ k f x fun _ ↦ h) =o[𝓝 0] fun h ↦ ‖h‖ ^ (n + 1) := by
  rw [isLittleO_iff]
  intro c hc
  have h1 := isLittleO_iff.1 (hasFDerivAt_iff_isLittleO.1 hn.hasFDerivAt) hc
  have hd' : ∀ᶠ y in 𝓝 x, ∀ k ∈ Finset.range n, DifferentiableAt ℝ (iteratedFDeriv ℝ k f) y :=
    (Finset.eventually_all _).2 fun k hk ↦ hd k (Finset.mem_range.1 hk)
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1 (h1.and hd')
  filter_upwards [ball_mem_nhds 0 hδ] with h hh
  rw [mem_ball_zero_iff] at hh
  have hmem : ∀ t ∈ Icc (0 : ℝ) 1, x + t • h ∈ ball x δ := fun t ht ↦ by
    rw [mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_of_nonneg ht.1]
    exact (mul_le_of_le_one_left (norm_nonneg _) ht.2).trans_lt hh
  let G : ℕ → F := fun k ↦ iteratedFDeriv ℝ k f x fun _ ↦ h
  have key : ∀ e j : ℕ, j + e = n → ∀ t ∈ Icc (0 : ℝ) 1,
      ‖(iteratedFDeriv ℝ j f (x + t • h) fun _ ↦ h) -
        ∑ k ∈ Finset.range (e + 2), (t ^ k * (k ! : ℝ)⁻¹) • G (j + k)‖ ≤ c * ‖h‖ ^ (n + 1) := by
    intro e
    induction e with
    | zero =>
      intro j hj t ht
      obtain rfl : j = n := by omega
      have h2 := (hball _ (hmem t ht)).1
      rw [add_sub_cancel_left] at h2
      have h3 := ContinuousMultilinearMap.le_opNorm (iteratedFDeriv ℝ j f (x + t • h) -
        iteratedFDeriv ℝ j f x - fderiv ℝ (iteratedFDeriv ℝ j f) x (t • h)) fun _ ↦ h
      rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin] at h3
      have h4 : ‖t • h‖ ≤ ‖h‖ := by
        rw [norm_smul, Real.norm_of_nonneg ht.1]
        exact mul_le_of_le_one_left (norm_nonneg _) ht.2
      have h5 : (iteratedFDeriv ℝ j f (x + t • h) fun _ ↦ h) -
          ∑ k ∈ Finset.range (0 + 2), (t ^ k * (k ! : ℝ)⁻¹) • G (j + k) =
          (iteratedFDeriv ℝ j f (x + t • h) - iteratedFDeriv ℝ j f x -
            fderiv ℝ (iteratedFDeriv ℝ j f) x (t • h)) fun _ ↦ h := by
        have h6 : G (j + 1) = fderiv ℝ (iteratedFDeriv ℝ j f) x h fun _ ↦ h := rfl
        have h7 : G (j + 0) = iteratedFDeriv ℝ j f x fun _ ↦ h := rfl
        simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, h6, h7, map_smul]
        simp [sub_sub]
      rw [h5]
      calc _ ≤ _ := h3
        _ ≤ (c * ‖h‖) * ‖h‖ ^ j := by
          gcongr; exact h2.trans (by gcongr)
        _ = _ := by ring
    | succ e ih =>
      intro j hj t ht
      let R : ℝ → F := fun t ↦ (iteratedFDeriv ℝ j f (x + t • h) fun _ ↦ h) -
        ∑ k ∈ Finset.range (e + 1 + 2), (t ^ k * (k ! : ℝ)⁻¹) • G (j + k)
      have hR : ∀ s ∈ Icc (0 : ℝ) 1, HasDerivWithinAt R
          ((iteratedFDeriv ℝ (j + 1) f (x + s • h) fun _ ↦ h) -
            ∑ k ∈ Finset.range (e + 2), (s ^ k * (k ! : ℝ)⁻¹) • G (j + 1 + k)) (Icc 0 1) s := by
        intro s hs
        have h2 := hasDerivAt_line ((hball _ (hmem s hs)).2 j (Finset.mem_range.2 (by omega)))
        have h3 : ∀ k ∈ Finset.range (e + 1 + 2), HasDerivAt
            (fun s : ℝ ↦ (s ^ k * (k ! : ℝ)⁻¹) • G (j + k))
            ((k * s ^ (k - 1) * (k ! : ℝ)⁻¹) • G (j + k)) s := fun k _ ↦
          ((hasDerivAt_pow k s).mul_const _).smul_const _
        refine ((h2.fun_sub (HasDerivAt.fun_sum h3)).congr_deriv ?_).hasDerivWithinAt
        congr 1
        rw [Finset.sum_range_succ']
        simp only [Nat.cast_zero, zero_mul, zero_smul, add_zero]
        refine Finset.sum_congr rfl fun k _ ↦ ?_
        rw [show j + 1 + k = j + (k + 1) by omega, Nat.factorial_succ, Nat.add_sub_cancel]
        congr 1
        push_cast
        field_simp
      have h4 := (convex_Icc (0 : ℝ) 1).norm_image_sub_le_of_norm_hasDerivWithin_le hR
        (fun s hs ↦ ih (j + 1) (by omega) s hs) (left_mem_Icc.2 zero_le_one) ht
      have h5 : R 0 = 0 := by
        simp only [R]
        rw [Finset.sum_range_succ']
        simp [G]
      rw [h5, sub_zero, sub_zero, Real.norm_of_nonneg ht.1] at h4
      exact h4.trans (mul_le_of_le_one_right (by positivity) ht.2)
  have h2 := key n 0 (zero_add n) 1 (by simp)
  rw [Real.norm_of_nonneg (by positivity : 0 ≤ ‖h‖ ^ (n + 1))]
  simpa [G] using h2

end Undergrad.TaylorYoungMultivar

namespace Undergrad.TangentPlane

/-- Entry 91, necessary condition. If near `(a, f a)` the graph of `f` lies above its tangent plane (in the
large sense), then the second differential of `f` at `a` is positive semidefinite. -/
theorem hessian_nonneg_of_above {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : E → ℝ} {a : E}
    (hf : ContDiffAt ℝ 2 f a) (h : ∀ᶠ y in 𝓝 a, f a + fderiv ℝ f a (y - a) ≤ f y) (v : E) :
    0 ≤ fderiv ℝ (fderiv ℝ f) a v v := by
  by_contra! hv
  exact frequently_below hf hv ((h.filter_mono nhdsWithin_le_nhds).mono fun y hy ↦ not_lt.2 hy)

/-- Entry 91, necessary condition. If near `(a, f a)` the graph of `f` lies below its tangent plane, then the
second differential of `f` at `a` is negative semidefinite. -/
theorem hessian_nonpos_of_below {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : E → ℝ} {a : E}
    (hf : ContDiffAt ℝ 2 f a) (h : ∀ᶠ y in 𝓝 a, f y ≤ f a + fderiv ℝ f a (y - a)) (v : E) :
    fderiv ℝ (fderiv ℝ f) a v v ≤ 0 := by
  by_contra! hv
  exact frequently_above hf hv ((h.filter_mono nhdsWithin_le_nhds).mono fun y hy ↦ not_lt.2 hy)

/-- The functions `x² + s y⁴` on `ℝ²`. -/
def quartic (s : ℝ) (p : ℝ × ℝ) : ℝ := p.1 ^ 2 + s * p.2 ^ 4

theorem contDiff_quartic (s : ℝ) : ContDiff ℝ 2 (quartic s) := by unfold quartic; fun_prop

theorem fderiv_quartic (s : ℝ) : fderiv ℝ (quartic s) = fun p ↦
    (2 * p.1) • ContinuousLinearMap.fst ℝ ℝ ℝ + (4 * s * p.2 ^ 3) • ContinuousLinearMap.snd ℝ ℝ ℝ := by
  ext1 p
  have h1 : HasFDerivAt (fun p : ℝ × ℝ ↦ p.1) (ContinuousLinearMap.fst ℝ ℝ ℝ) p := hasFDerivAt_fst
  have h2 : HasFDerivAt (fun p : ℝ × ℝ ↦ p.2) (ContinuousLinearMap.snd ℝ ℝ ℝ) p := hasFDerivAt_snd
  refine (((h1.pow 2).add ((h2.pow 4).const_mul s)).congr_fderiv ?_).fderiv
  ext <;> simp
  all_goals ring

/-- At the origin the second differential of `x² + s y⁴` is `(v, w) ↦ 2 v₁ w₁`, for every `s`. -/
theorem hessian_quartic (s : ℝ) (v w : ℝ × ℝ) :
    fderiv ℝ (fderiv ℝ (quartic s)) 0 v w = 2 * v.1 * w.1 := by
  have h1 : HasFDerivAt (fun p : ℝ × ℝ ↦ p.1) (ContinuousLinearMap.fst ℝ ℝ ℝ) 0 := hasFDerivAt_fst
  have h2 : HasFDerivAt (fun p : ℝ × ℝ ↦ p.2) (ContinuousLinearMap.snd ℝ ℝ ℝ) 0 := hasFDerivAt_snd
  have h3 := ((h1.const_mul 2).smul_const (ContinuousLinearMap.fst ℝ ℝ ℝ)).add
    (((h2.pow 3).const_mul (4 * s)).smul_const (ContinuousLinearMap.snd ℝ ℝ ℝ))
  rw [fderiv_quartic]
  refine (congrArg (fun L ↦ L v w) h3.fderiv).trans ?_
  simp

/-- Entry 91. **The semidefinite case is undecided.** The functions `x² + y⁴` and `x² - y⁴` have at the origin
the same value `0`, the same tangent plane `z = 0` and the same second differential, which is positive
semidefinite and nonzero. The graph of the first one is strictly above the tangent plane except at the point
of contact; the graph of the second one has points strictly above and points strictly below it arbitrarily
close to the point of contact. -/
theorem semidefinite_undecided :
    (∀ s, ContDiff ℝ 2 (quartic s) ∧ quartic s 0 = 0 ∧ fderiv ℝ (quartic s) 0 = 0 ∧
      ∀ v w : ℝ × ℝ, fderiv ℝ (fderiv ℝ (quartic s)) 0 v w = 2 * v.1 * w.1) ∧
    (∀ p ≠ 0, 0 < quartic 1 p) ∧
    (∃ᶠ p in 𝓝[≠] 0, 0 < quartic (-1) p) ∧ ∃ᶠ p in 𝓝[≠] 0, quartic (-1) p < 0 := by
  have hl : ∀ u : ℝ × ℝ, u ≠ 0 → Tendsto (fun t : ℝ ↦ t • u) (𝓝[≠] 0) (𝓝[≠] 0) := fun u hu ↦ by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have : ContinuousAt (fun t : ℝ ↦ t • u) 0 := by fun_prop
      have h2 : Tendsto (fun t : ℝ ↦ t • u) (𝓝 0) (𝓝 0) := by simpa [ContinuousAt] using this
      exact h2.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with t ht
      exact smul_ne_zero ht hu
  refine ⟨fun s ↦ ⟨contDiff_quartic s, by simp [quartic], by rw [fderiv_quartic]; simp,
    hessian_quartic s⟩, fun p hp ↦ ?_, ?_, ?_⟩
  · have : p.1 ≠ 0 ∨ p.2 ≠ 0 := by
      by_contra! h
      exact hp (Prod.ext h.1 h.2)
    unfold quartic
    rcases this with h | h <;> positivity
  · refine (hl (1, 0) (by simp)).frequently (Eventually.frequently ?_)
    filter_upwards [self_mem_nhdsWithin] with t ht
    have ht : t ≠ 0 := ht
    simp only [quartic, Prod.smul_mk, smul_eq_mul, mul_one, mul_zero]
    have : 0 < t ^ 2 := by positivity
    simpa using this
  · refine (hl (0, 1) (by simp)).frequently (Eventually.frequently ?_)
    filter_upwards [self_mem_nhdsWithin] with t ht
    have ht : t ≠ 0 := ht
    simp only [quartic, Prod.smul_mk, smul_eq_mul, mul_one, mul_zero]
    have : 0 < t ^ 4 := by positivity
    simpa using this

end Undergrad.TangentPlane
