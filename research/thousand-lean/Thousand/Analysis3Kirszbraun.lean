import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Topology.MetricSpace.Lipschitz
import Mathlib.Order.Zorn
import Mathlib.Analysis.InnerProductSpace.Calculus

/-! # The Kirszbraun theorem -/

open Filter Topology Set
open scoped RealInnerProductSpace NNReal

namespace Thousand.Kirszbraun

variable {H₁ H₂ : Type*} [NormedAddCommGroup H₁] [InnerProductSpace ℝ H₁] [NormedAddCommGroup H₂] [InnerProductSpace ℝ H₂]

/-- The identity for the variance of a weighted family of points. -/
lemma variance {ι H : Type*} [Fintype ι] [NormedAddCommGroup H] [InnerProductSpace ℝ H] {p : ι → ℝ} (hp : ∑ i, p i = 1)
    (x : ι → H) (z : H) :
    ∑ i, p i * ‖z - x i‖ ^ 2 = ‖z - ∑ i, p i • x i‖ ^ 2 + (∑ i, ∑ j, p i * p j * ‖x i - x j‖ ^ 2) / 2 := by
  set a := ∑ i, p i • x i with ha
  have h1 : ∀ w : H, ∑ i, p i * ⟪w, x i⟫ = ⟪w, a⟫ := fun w => by
    rw [ha, inner_sum]; simp only [inner_smul_right]
  have h2 : ∑ i, p i * ‖z - x i‖ ^ 2 = ‖z‖ ^ 2 - 2 * ⟪z, a⟫ + ∑ i, p i * ‖x i‖ ^ 2 := by
    have : ∀ i, p i * ‖z - x i‖ ^ 2 = p i * ‖z‖ ^ 2 - 2 * (p i * ⟪z, x i⟫) + p i * ‖x i‖ ^ 2 := fun i => by
      rw [norm_sub_sq_real]; ring
    simp only [this, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum, hp, h1, one_mul]
  have h3 : ∑ i, ∑ j, p i * p j * ‖x i - x j‖ ^ 2 = 2 * ∑ i, p i * ‖x i‖ ^ 2 - 2 * ‖a‖ ^ 2 := by
    have e : ∀ i, ∑ j, p i * p j * ‖x i - x j‖ ^ 2 =
        p i * ‖x i‖ ^ 2 - 2 * (p i * ⟪a, x i⟫) + p i * ∑ j, p j * ‖x j‖ ^ 2 := fun i => by
      have : ∀ j, p i * p j * ‖x i - x j‖ ^ 2 =
          p j * (p i * ‖x i‖ ^ 2) - 2 * (p i * (p j * ⟪x i, x j⟫)) + p i * (p j * ‖x j‖ ^ 2) := fun j => by
        rw [norm_sub_sq_real]; ring
      simp only [this, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum, hp, h1,
        one_mul, real_inner_comm a]
    simp only [e, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum, hp, h1, one_mul,
      real_inner_self_eq_norm_sq]
    ring
  rw [h2, h3, norm_sub_sq_real]; ring

/-- The finite case of the ball intersection property, with an arbitrarily small loss. -/
lemma finite_case {ι : Type*} [Fintype ι] (x : ι → H₁) (y : ι → H₂) (h : ∀ i j, ‖y i - y j‖ ≤ ‖x i - x j‖) (z : H₁)
    {ε : ℝ} (hε : 0 < ε) : ∃ w : H₂, ∀ i, ‖w - y i‖ ^ 2 ≤ ‖z - x i‖ ^ 2 + ε := by
  classical
  by_contra hcon
  push Not at hcon
  -- the convex set of vectors that dominate `‖w - y i‖² - ‖z - x i‖²` for some `w`
  let S : Set (ι → ℝ) := {v | ∃ w : H₂, ∀ i, ‖w - y i‖ ^ 2 - ‖z - x i‖ ^ 2 < v i}
  have hS : Convex ℝ S := by
    rintro v ⟨w, hw⟩ v' ⟨w', hw'⟩ a b ha hb hab
    refine ⟨a • w + b • w', fun i => ?_⟩
    have h1 : ‖a • w + b • w' - y i‖ ^ 2 ≤ a * ‖w - y i‖ ^ 2 + b * ‖w' - y i‖ ^ 2 := by
      have e : a • w + b • w' - y i = a • (w - y i) + b • (w' - y i) := by
        rw [smul_sub, smul_sub, sub_add_sub_comm, ← add_smul, hab, one_smul]
      have h2 : ‖a • (w - y i) + b • (w' - y i)‖ ≤ a * ‖w - y i‖ + b * ‖w' - y i‖ := by
        refine (norm_add_le _ _).trans (le_of_eq ?_)
        rw [norm_smul, norm_smul, Real.norm_of_nonneg ha, Real.norm_of_nonneg hb]
      rw [e]
      have h3 := pow_le_pow_left₀ (norm_nonneg _) h2 2
      have hb' : b = 1 - a := by linarith
      subst hb'
      nlinarith [mul_nonneg ha hb, sq_nonneg (‖w - y i‖ - ‖w' - y i‖), mul_nonneg (mul_nonneg ha hb) (sq_nonneg (‖w - y i‖ - ‖w' - y i‖))]
    have h3 : a * (‖w - y i‖ ^ 2 - ‖z - x i‖ ^ 2) + b * (‖w' - y i‖ ^ 2 - ‖z - x i‖ ^ 2) < a * v i + b * v' i := by
      rcases ha.eq_or_lt with rfl | ha'
      · have : b = 1 := by linarith
        subst this; simpa using hw' i
      · exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left (hw i) ha') (mul_le_mul_of_nonneg_left (hw' i).le hb)
    have hz : ‖z - x i‖ ^ 2 = a * ‖z - x i‖ ^ 2 + b * ‖z - x i‖ ^ 2 := by rw [← add_mul, hab, one_mul]
    change _ < a * v i + b * v' i
    linarith
  have hSo : IsOpen S := by
    have : S = ⋃ w : H₂, ⋂ i, {v : ι → ℝ | ‖w - y i‖ ^ 2 - ‖z - x i‖ ^ 2 < v i} := by ext; simp [S]
    rw [this]
    exact isOpen_iUnion fun w => isOpen_iInter_of_finite fun i => isOpen_lt continuous_const (continuous_apply i)
  have hnot : (fun _ => ε : ι → ℝ) ∉ S := by
    rintro ⟨w, hw⟩
    obtain ⟨i, hi⟩ := hcon w
    linarith [hw i]
  obtain ⟨F, hF⟩ := geometric_hahn_banach_point_open hS hSo hnot
  set p : ι → ℝ := fun i => F (Pi.single i 1) with hp
  have hFv : ∀ v : ι → ℝ, F v = ∑ i, p i * v i := by
    intro v
    conv_lhs => rw [pi_eq_sum_univ' v]
    rw [map_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [map_smul, smul_eq_mul, mul_comm]
  -- a point of `S` from which one can go up in every coordinate
  let v₀ : ι → ℝ := fun i => ‖(0 : H₂) - y i‖ ^ 2 - ‖z - x i‖ ^ 2 + 1
  have hp0 : ∀ i, 0 ≤ p i := by
    intro i
    by_contra hneg
    push Not at hneg
    obtain ⟨t, ht, ht'⟩ : ∃ t : ℝ, 0 ≤ t ∧ F v₀ + t * p i < F fun _ => ε := by
      refine ⟨max 0 ((F v₀ - F (fun _ => ε) + 1) / -p i), le_max_left _ _, ?_⟩
      have h1 := le_max_right 0 ((F v₀ - F (fun _ => ε) + 1) / -p i)
      rw [div_le_iff₀ (by linarith)] at h1
      linarith
    have h2 : v₀ + t • Pi.single i 1 ∈ S := ⟨0, fun j => by
      have : 0 ≤ t * (Pi.single i 1 : ι → ℝ) j := mul_nonneg ht (by by_cases h : j = i <;> simp [Pi.single_apply, h])
      change _ < (‖(0 : H₂) - y j‖ ^ 2 - ‖z - x j‖ ^ 2 + 1) + t * (Pi.single i 1 : ι → ℝ) j
      linarith⟩
    have h3 := hF _ h2
    rw [map_add, map_smul, smul_eq_mul] at h3
    exact absurd h3 (not_lt.2 ht'.le)
  have hpsum : 0 < ∑ i, p i := by
    refine lt_of_le_of_ne (Finset.sum_nonneg fun i _ => hp0 i) fun h0 => ?_
    have h1 : ∀ i, p i = 0 := fun i => (Finset.sum_eq_zero_iff_of_nonneg fun i _ => hp0 i).1 h0.symm i (Finset.mem_univ i)
    have h2 := hF v₀ ⟨0, fun i => by change _ < _ + _; linarith⟩
    rw [hFv, hFv] at h2
    simp [h1] at h2
  set c := ∑ i, p i with hc
  set q : ι → ℝ := fun i => p i / c with hq
  have hq0 : ∀ i, 0 ≤ q i := fun i => div_nonneg (hp0 i) hpsum.le
  have hq1 : ∑ i, q i = 1 := by rw [← Finset.sum_div, div_self hpsum.ne']
  -- test with the weighted mean of the points `y i`
  have hle : ∀ η : ℝ, 0 < η → ε < ∑ i, q i * (‖(∑ j, q j • y j) - y i‖ ^ 2 - ‖z - x i‖ ^ 2) + η := by
    intro η hη
    have h1 := hF (fun i => ‖(∑ j, q j • y j) - y i‖ ^ 2 - ‖z - x i‖ ^ 2 + η) ⟨_, fun i => by linarith⟩
    rw [hFv, hFv, ← Finset.sum_mul] at h1
    have h2 : ∀ i, p i = c * q i := fun i => by rw [hq]; field_simp
    have h3 : ∑ i, p i * (‖(∑ j, q j • y j) - y i‖ ^ 2 - ‖z - x i‖ ^ 2 + η) =
        c * (∑ i, q i * (‖(∑ j, q j • y j) - y i‖ ^ 2 - ‖z - x i‖ ^ 2) + η) := by
      have h4 : η = ∑ i, q i * η := by rw [← Finset.sum_mul, hq1, one_mul]
      conv_rhs => rw [h4, ← Finset.sum_add_distrib, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [h2 i]; ring
    rw [h3, ← hc] at h1
    exact lt_of_mul_lt_mul_left h1 hpsum.le
  have h1 := hle ε hε
  have h2 : ∑ i, q i * (‖(∑ j, q j • y j) - y i‖ ^ 2 - ‖z - x i‖ ^ 2) ≤ 0 := by
    simp only [mul_sub, Finset.sum_sub_distrib]
    rw [variance hq1, variance hq1, sub_self, norm_zero]
    have h3 : ∑ i, ∑ j, q i * q j * ‖y i - y j‖ ^ 2 ≤ ∑ i, ∑ j, q i * q j * ‖x i - x j‖ ^ 2 :=
      Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ =>
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) (h i j) 2) (mul_nonneg (hq0 i) (hq0 j))
    nlinarith [sq_nonneg ‖z - ∑ i, q i • x i‖]
  linarith

/-- Intersection of balls, for arbitrary families, by weak compactness. -/
lemma exists_point [CompleteSpace H₂] {ι : Type*} (x : ι → H₁) (y : ι → H₂) (h : ∀ i j, ‖y i - y j‖ ≤ ‖x i - x j‖)
    (z : H₁) : ∃ w : H₂, ∀ i, ‖w - y i‖ ≤ ‖z - x i‖ := by
  classical
  rcases isEmpty_or_nonempty ι with hι | ⟨⟨i₀⟩⟩
  · exact ⟨0, fun i => hι.elim i⟩
  let e : H₂ ≃ₗᵢ⋆[ℝ] StrongDual ℝ H₂ := InnerProductSpace.toDual ℝ H₂
  let B : ι × ℕ → Set (WeakDual ℝ H₂) := fun p =>
    WeakDual.toStrongDual ⁻¹' Metric.closedBall (e (y p.1)) (√(‖z - x p.1‖ ^ 2 + 1 / ((p.2 : ℝ) + 1)))
  have hBc : ∀ p, IsCompact (B p) := fun p => WeakDual.isCompact_closedBall _ _
  have hmem : ∀ (w : H₂) p, StrongDual.toWeakDual (e w) ∈ B p ↔ ‖w - y p.1‖ ^ 2 ≤ ‖z - x p.1‖ ^ 2 + 1 / ((p.2 : ℝ) + 1) := by
    intro w p
    have : StrongDual.toWeakDual (e w) ∈ B p ↔
      dist (e w) (e (y p.1)) ≤ √(‖z - x p.1‖ ^ 2 + 1 / ((p.2 : ℝ) + 1)) := Iff.rfl
    rw [this, e.dist_map, dist_eq_norm, Real.le_sqrt (norm_nonneg _) (by positivity)]
  obtain ⟨φ, hφ⟩ : (⋂ p, B p).Nonempty := by
    have h1 := (hBc (i₀, 0)).inter_iInter_nonempty B (fun p => (hBc p).isClosed) fun u => by
      obtain ⟨w, hw⟩ := finite_case (fun i : (insert ((i₀, 0) : ι × ℕ) u : Finset (ι × ℕ)) => x i.1.1) (fun i => y i.1.1)
        (fun i j => h _ _) z (ε := (insert ((i₀, 0) : ι × ℕ) u : Finset (ι × ℕ)).inf' ⟨_, Finset.mem_insert_self _ _⟩
          fun p => 1 / ((p.2 : ℝ) + 1)) ((Finset.lt_inf'_iff _).2 fun p _ => by positivity)
      have h2 : ∀ p ∈ (insert ((i₀, 0) : ι × ℕ) u : Finset (ι × ℕ)), StrongDual.toWeakDual (e w) ∈ B p := fun p hp =>
        (hmem w p).2 ((hw ⟨p, hp⟩).trans (add_le_add le_rfl (Finset.inf'_le _ hp)))
      exact ⟨_, h2 _ (Finset.mem_insert_self _ _), mem_iInter₂.2 fun p hp => h2 p (Finset.mem_insert_of_mem hp)⟩
    exact h1.mono inter_subset_right
  obtain ⟨w, hw⟩ := e.surjective (WeakDual.toStrongDual φ)
  refine ⟨w, fun i => ?_⟩
  have h1 : ∀ n : ℕ, ‖w - y i‖ ^ 2 ≤ ‖z - x i‖ ^ 2 + 1 / ((n : ℝ) + 1) := fun n => by
    refine (hmem w (i, n)).1 ?_
    rw [hw]; exact mem_iInter.1 hφ (i, n)
  have h2 : ‖w - y i‖ ^ 2 ≤ ‖z - x i‖ ^ 2 := by
    refine ge_of_tendsto' (f := fun n : ℕ => ‖z - x i‖ ^ 2 + 1 / ((n : ℝ) + 1)) (x := atTop) ?_ h1
    simpa using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_add (‖z - x i‖ ^ 2)
  exact le_of_sq_le_sq h2 (norm_nonneg _)

/-- Q4454954, **Kirszbraun theorem**: let `U` be a subset of a real Hilbert space `H₁`, `H₂` a real Hilbert space and
`f : U → H₂` a Lipschitz map. Then there is a map `F : H₁ → H₂` that extends `f` and has the same Lipschitz constant. -/
theorem kirszbraun [CompleteSpace H₂] {U : Set H₁} {f : H₁ → H₂} {K : ℝ≥0} (hf : LipschitzOnWith K f U) :
    ∃ F : H₁ → H₂, LipschitzWith K F ∧ EqOn F f U := by
  -- a maximal graph of a Lipschitz map
  let P : Set (Set (H₁ × H₂)) := {G | ∀ p ∈ G, ∀ q ∈ G, ‖p.2 - q.2‖ ≤ K * ‖p.1 - q.1‖}
  obtain ⟨G, hG, hGm⟩ := zorn_subset_nonempty P (fun c hc hch _ => ⟨⋃₀ c, fun p hp q hq => by
      obtain ⟨s, hs, hps⟩ := hp
      obtain ⟨t, ht, hqt⟩ := hq
      rcases hch.total hs ht with h | h
      · exact hc ht p (h hps) q hqt
      · exact hc hs p hps q (h hqt), fun s hs => subset_sUnion_of_mem hs⟩)
    ((fun x => (x, f x)) '' U) (by
      rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩
      have := hf.dist_le_mul x hx y hy
      rwa [dist_eq_norm, dist_eq_norm] at this)
  have hGP : G ∈ P := hGm.prop
  have hex : ∀ z : H₁, ∃ w, (z, w) ∈ G := by
    intro z
    obtain ⟨w, hw⟩ := exists_point (fun p : G => (K : ℝ) • p.1.1) (fun p : G => p.1.2) (fun p q => by
      rw [← smul_sub, norm_smul, Real.norm_of_nonneg K.coe_nonneg]; exact hGP _ p.2 _ q.2) ((K : ℝ) • z)
    have hw' : ∀ p ∈ G, ‖w - p.2‖ ≤ K * ‖z - p.1‖ := fun p hp => by
      have := hw ⟨p, hp⟩
      rwa [← smul_sub, norm_smul, Real.norm_of_nonneg K.coe_nonneg] at this
    refine ⟨w, hGm.le_of_ge (y := insert (z, w) G) ?_ (subset_insert _ _) (mem_insert _ _)⟩
    rintro p (rfl | hp) q (rfl | hq)
    · simp
    · exact hw' q hq
    · rw [norm_sub_rev, norm_sub_rev p.1]; exact hw' p hp
    · exact hGP p hp q hq
  choose F hF using hex
  refine ⟨F, LipschitzWith.of_dist_le_mul fun x y => ?_, fun x hx => ?_⟩
  · rw [dist_eq_norm, dist_eq_norm]; exact hGP _ (hF x) _ (hF y)
  · have h1 := hGP _ (hF x) _ (hG ⟨x, hx, rfl⟩)
    simp only [sub_self, norm_zero, mul_zero] at h1
    exact sub_eq_zero.1 (norm_le_zero_iff.1 h1)

end Thousand.Kirszbraun
