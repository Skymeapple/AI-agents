import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.Calculus.MeanValue

/-! # Kachurovskii's theorem -/

open Filter Topology Set

namespace Thousand.Kachurovskii

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

lemma segment_mem {K : Set V} (hK : Convex ℝ K) {x y : V} (hx : x ∈ K) (hy : y ∈ K) {t : ℝ} (ht : t ∈ Icc (0 : ℝ) 1) :
    x + t • (y - x) ∈ K := hK.add_smul_sub_mem hx hy ht

lemma hasDeriv_line {K : Set V} (hK : Convex ℝ K) {f : V → ℝ} {f' : V → V →L[ℝ] ℝ}
    (hf : ∀ x ∈ K, HasFDerivWithinAt f (f' x) K x) {x y : V} (hx : x ∈ K) (hy : y ∈ K) {t : ℝ} (ht : t ∈ Icc (0 : ℝ) 1) :
    HasDerivWithinAt (fun t : ℝ => f (x + t • (y - x))) (f' (x + t • (y - x)) (y - x)) (Icc 0 1) t := by
  have h1 : HasDerivWithinAt (fun t : ℝ => x + t • (y - x)) (y - x) (Icc 0 1) t := by
    have := ((hasDerivWithinAt_id t (Icc (0 : ℝ) 1)).smul_const (y - x)).const_add x
    rw [one_smul] at this; exact this
  exact (hf _ (segment_mem hK hx hy ht)).comp_hasDerivWithinAt t h1 fun s hs => segment_mem hK hx hy hs

/-- Q6344729, **Kachurovskii's theorem**: let `K` be a convex subset of a real normed space and let `f : K → ℝ` be
differentiable, with derivative `f' x` at `x` (relative to `K`). Then the following are equivalent: `f` is convex on `K`;
`f' x (y - x) ≤ f y - f x` for all `x, y` in `K`; the derivative is a monotone operator, that is,
`(f' x - f' y) (x - y) ≥ 0` for all `x, y` in `K`. -/
theorem kachurovskii {K : Set V} (hK : Convex ℝ K) {f : V → ℝ} {f' : V → V →L[ℝ] ℝ}
    (hf : ∀ x ∈ K, HasFDerivWithinAt f (f' x) K x) :
    [ConvexOn ℝ K f, ∀ x ∈ K, ∀ y ∈ K, f' x (y - x) ≤ f y - f x,
      ∀ x ∈ K, ∀ y ∈ K, 0 ≤ (f' x - f' y) (x - y)].TFAE := by
  tfae_have 1 → 2 := by
    intro hc x hx y hy
    have h1 := hasDeriv_line hK hf hx hy (t := 0) (by simp)
    rw [zero_smul, add_zero] at h1
    have h2 := (hasDerivWithinAt_iff_tendsto_slope' (by simp)).1
      (h1.mono (Ioc_subset_Icc_self : Ioc (0 : ℝ) 1 ⊆ _))
    haveI : (𝓝[Ioc (0 : ℝ) 1] 0).NeBot := by
      rw [nhdsWithin_Ioc_eq_nhdsGT one_pos]; infer_instance
    refine le_of_tendsto h2 ?_
    filter_upwards [self_mem_nhdsWithin] with t ht
    have h3 := hc.2 hx hy (sub_nonneg.2 ht.2) ht.1.le (by ring)
    rw [show (1 - t) • x + t • y = x + t • (y - x) by module, smul_eq_mul, smul_eq_mul] at h3
    rw [slope_def_field, sub_zero, zero_smul, add_zero, div_le_iff₀ ht.1]
    linarith
  tfae_have 2 → 3 := by
    intro h x hx y hy
    have h1 := h x hx y hy
    have h2 := h y hy x hx
    have h3 : f' x (y - x) = - f' x (x - y) := by rw [← map_neg, neg_sub]
    change 0 ≤ f' x (x - y) - f' y (x - y)
    linarith
  tfae_have 3 → 1 := by
    intro h
    refine ⟨hK, fun x hx y hy a b ha hb hab => ?_⟩
    set g : ℝ → ℝ := fun t => f (x + t • (y - x)) with hg
    have hd : ∀ t ∈ Icc (0 : ℝ) 1, HasDerivWithinAt g (f' (x + t • (y - x)) (y - x)) (Icc 0 1) t := fun t ht =>
      hasDeriv_line hK hf hx hy ht
    have hd' : ∀ t ∈ Ioo (0 : ℝ) 1, HasDerivAt g (f' (x + t • (y - x)) (y - x)) t := fun t ht =>
      (hd t (Ioo_subset_Icc_self ht)).hasDerivAt (Icc_mem_nhds ht.1 ht.2)
    have hconv : ConvexOn ℝ (Icc (0 : ℝ) 1) g := by
      refine MonotoneOn.convexOn_of_deriv (convex_Icc 0 1) (fun t ht => (hd t ht).continuousWithinAt) ?_ ?_
      · rw [interior_Icc]; exact fun t ht => (hd' t ht).differentiableAt.differentiableWithinAt
      · rw [interior_Icc]
        intro s hs t ht hst
        rw [(hd' s hs).deriv, (hd' t ht).deriv]
        rcases hst.eq_or_lt with rfl | hlt
        · exact le_rfl
        have h1 := h _ (segment_mem hK hx hy (Ioo_subset_Icc_self ht)) _ (segment_mem hK hx hy (Ioo_subset_Icc_self hs))
        rw [show x + t • (y - x) - (x + s • (y - x)) = (t - s) • (y - x) by module, map_smul, smul_eq_mul] at h1
        have h2 := nonneg_of_mul_nonneg_right h1 (sub_pos.2 hlt)
        change 0 ≤ f' (x + t • (y - x)) (y - x) - f' (x + s • (y - x)) (y - x) at h2
        linarith
    have h1 := hconv.2 (left_mem_Icc.2 zero_le_one) (right_mem_Icc.2 zero_le_one) ha hb hab
    simp only [hg, smul_eq_mul, mul_zero, mul_one, zero_add, zero_smul, add_zero, one_smul, add_sub_cancel] at h1
    rw [show a • x + b • y = x + b • (y - x) by rw [eq_sub_of_add_eq hab]; module]
    exact h1
  tfae_finish

end Thousand.Kachurovskii
