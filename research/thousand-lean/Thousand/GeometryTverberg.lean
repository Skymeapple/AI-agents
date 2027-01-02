import Mathlib.Analysis.Convex.Caratheodory
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.Minimal
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Tactic

/-! # Tverberg's theorem

Proof by K. S. Sarkaria's reduction to the colourful Carathéodory theorem of I. Bárány, which is proved first. -/

namespace Thousand.Tverberg

open Finset Module
open scoped RealInnerProductSpace

/-- The point `z` of smallest norm of a convex set: the set is in the half space `⟪z, w⟫ ≥ ⟪z, z⟫`. -/
theorem inner_of_min {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H] {K : Set H} (hK : Convex ℝ K) {z : H}
    (hz : z ∈ K) (hmin : ∀ w ∈ K, ‖z‖ ≤ ‖w‖) : ∀ w ∈ K, ⟪z, z⟫ ≤ ⟪z, w⟫ := by
  have : Nonempty K := ⟨⟨z, hz⟩⟩
  have h1 : ‖(0 : H) - z‖ = ⨅ w : K, ‖(0 : H) - w‖ := by
    refine le_antisymm (le_ciInf fun w => by simpa using hmin w w.2) ?_
    exact ciInf_le (f := fun w : K => ‖(0 : H) - w‖) ⟨0, by rintro _ ⟨w, rfl⟩; exact norm_nonneg _⟩ ⟨z, hz⟩
  intro w hw
  have h2 := (norm_eq_iInf_iff_real_inner_le_zero hK hz).1 h1 w hw
  rw [zero_sub, inner_neg_left, inner_sub_right] at h2
  linarith

/-- Affinely independent points in a hyperplane that does not contain 0 are linearly independent. -/
theorem linearIndependent_of_hyperplane {E ι : Type*} [AddCommGroup E] [Module ℝ E] {y : ι → E}
    (hy : AffineIndependent ℝ y) (φ : E →ₗ[ℝ] ℝ) {c : ℝ} (hc : c ≠ 0) (h : ∀ i, φ (y i) = c) :
    LinearIndependent ℝ y := by
  rw [linearIndependent_iff']
  intro s g hg i hi
  refine (affineIndependent_iff.1 hy) s g ?_ hg i hi
  have h1 := congrArg φ hg
  simp only [map_sum, map_smul, h, smul_eq_mul, map_zero, ← sum_mul] at h1
  exact (mul_eq_zero.1 h1).resolve_right hc

/-- **Colourful Carathéodory theorem** (I. Bárány) in a Euclidean space, for finite colour classes. -/
theorem colourful_euclidean {n : ℕ} {ι κ : Type*} [Fintype ι] [Finite κ] (hι : n < Fintype.card ι)
    (c : ι → κ → EuclideanSpace ℝ (Fin n)) (h0 : ∀ i, 0 ∈ convexHull ℝ (Set.range (c i))) :
    ∃ f : ι → κ, 0 ∈ convexHull ℝ (Set.range fun i => c i (f i)) := by
  classical
  have hκ : ∀ i : ι, Nonempty κ := fun i => by
    by_contra h
    rw [not_nonempty_iff] at h
    have := h0 i
    rw [Set.range_eq_empty, convexHull_empty] at this
    exact this
  obtain ⟨i₀⟩ : Nonempty ι := Fintype.card_pos_iff.1 (by omega)
  let K : (ι → κ) → Set (EuclideanSpace ℝ (Fin n)) := fun f => convexHull ℝ (Set.range fun i => c i (f i))
  have hcomp : IsCompact (⋃ f, K f) := isCompact_iUnion fun f => (Set.finite_range _).isCompact_convexHull ℝ
  obtain ⟨f₀⟩ : Nonempty (ι → κ) := ⟨fun i => (hκ i).some⟩
  have hne : (⋃ f, K f).Nonempty :=
    ⟨c i₀ (f₀ i₀), Set.mem_iUnion.2 ⟨f₀, subset_convexHull ℝ _ ⟨i₀, rfl⟩⟩⟩
  obtain ⟨z, hz, hmin⟩ := hcomp.exists_isMinOn hne continuous_norm.continuousOn
  have hmin' : ∀ f, ∀ w ∈ K f, ‖z‖ ≤ ‖w‖ := fun f w hw => hmin (Set.mem_iUnion.2 ⟨f, hw⟩)
  obtain ⟨f, hf⟩ := Set.mem_iUnion.1 hz
  refine ⟨f, ?_⟩
  by_cases hz0 : z = 0
  · rw [← hz0]; exact hf
  exfalso
  have hzz : 0 < ⟪z, z⟫ := real_inner_self_pos.2 hz0
  have hhalf := inner_of_min (convex_convexHull ℝ _) hf (hmin' f)
  obtain ⟨ι', _, y, w, hy, hyi, hw, hw1, hwz⟩ := eq_pos_convex_span_of_mem_convexHull hf
  -- all points used for `z` are on the hyperplane
  have hon : ∀ a, ⟪z, y a⟫ = ⟪z, z⟫ := by
    have h1 : ∀ a, 0 ≤ w a * (⟪z, y a⟫ - ⟪z, z⟫) := fun a =>
      mul_nonneg (hw a).le (sub_nonneg.2 (hhalf _ (subset_convexHull ℝ _ (hy ⟨a, rfl⟩))))
    have h2 : ∑ a, w a * (⟪z, y a⟫ - ⟪z, z⟫) = 0 := by
      have h3 : ⟪z, ∑ a, w a • y a⟫ = ⟪z, z⟫ := by rw [hwz]
      rw [inner_sum] at h3
      simp only [real_inner_smul_right] at h3
      simp only [mul_sub, sum_sub_distrib, ← sum_mul, hw1, h3]
      ring
    intro a
    have h4 := (sum_eq_zero_iff_of_nonneg fun a _ => h1 a).1 h2 a (mem_univ a)
    have := (mul_eq_zero.1 h4).resolve_left (hw a).ne'
    linarith
  have hli : LinearIndependent ℝ y :=
    linearIndependent_of_hyperplane hyi (innerₛₗ ℝ z) hzz.ne' fun a => by simpa using hon a
  have hcard : Fintype.card ι' ≤ n := by simpa using hli.fintype_card_le_finrank
  choose g hg using fun a => hy ⟨a, rfl⟩
  obtain ⟨i, hi⟩ : ∃ i, ∀ a, g a ≠ i := by
    by_contra hcon
    push Not at hcon
    exact absurd (Fintype.card_le_of_surjective g hcon) (by omega)
  -- a point of colour `i` on the other side
  obtain ⟨k, hk⟩ : ∃ k, ⟪z, c i k⟫ ≤ 0 := by
    by_contra hcon
    push Not at hcon
    have hsub : convexHull ℝ (Set.range (c i)) ⊆ {x | 0 < ⟪z, x⟫} := by
      refine convexHull_min ?_ ?_
      · rintro _ ⟨k, rfl⟩; exact hcon k
      · intro a ha b hb s t hs ht hst
        simp only [Set.mem_ofPred_eq, inner_add_right, real_inner_smul_right] at ha hb ⊢
        rcases hs.eq_or_lt with rfl | hs
        · have : t = 1 := by linarith
          subst this; linarith
        · have := mul_pos hs ha
          have := mul_nonneg ht hb.le
          linarith
    have := hsub (h0 i)
    simp at this
  have hz' : z ∈ K (Function.update f i k) := by
    rw [← hwz]
    refine (convex_convexHull ℝ _).sum_mem (fun a _ => (hw a).le) hw1 fun a _ => subset_convexHull ℝ _ ⟨g a, ?_⟩
    have := hg a
    simp only [Function.update_of_ne (hi a)]
    exact this
  have h5 := inner_of_min (convex_convexHull ℝ _) hz' (hmin' _) (c i k)
    (subset_convexHull ℝ _ ⟨i, by simp⟩)
  linarith

/-- **Colourful Carathéodory theorem** in a real vector space of finite dimension, for finite colour classes. -/
theorem colourful {E : Type*} [AddCommGroup E] [Module ℝ E] [FiniteDimensional ℝ E] {ι κ : Type*} [Fintype ι]
    [Finite κ] (hι : finrank ℝ E < Fintype.card ι) (c : ι → κ → E) (h0 : ∀ i, 0 ∈ convexHull ℝ (Set.range (c i))) :
    ∃ f : ι → κ, 0 ∈ convexHull ℝ (Set.range fun i => c i (f i)) := by
  let e : E ≃ₗ[ℝ] EuclideanSpace ℝ (Fin (finrank ℝ E)) := LinearEquiv.ofFinrankEq _ _ (by simp)
  obtain ⟨f, hf⟩ := colourful_euclidean hι (fun i k => e (c i k)) fun i => by
    have h1 : e 0 ∈ e.toLinearMap '' convexHull ℝ (Set.range (c i)) := ⟨0, h0 i, rfl⟩
    rw [LinearMap.image_convexHull, ← Set.range_comp, map_zero] at h1
    exact h1
  refine ⟨f, ?_⟩
  have h1 : e.symm 0 ∈ e.symm.toLinearMap '' convexHull ℝ (Set.range fun i => e (c i (f i))) := ⟨0, hf, rfl⟩
  rw [LinearMap.image_convexHull, ← Set.range_comp, map_zero] at h1
  convert h1 using 3
  ext i
  simp

theorem exists_weights {E ι : Type*} [AddCommGroup E] [Module ℝ E] [Fintype ι] (y : ι → E) {z : E}
    (hz : z ∈ convexHull ℝ (Set.range y)) : ∃ w : ι → ℝ, (∀ i, 0 ≤ w i) ∧ ∑ i, w i = 1 ∧ ∑ i, w i • y i = z := by
  classical
  have h1 : convexHull ℝ (Set.range y) ⊆ Fintype.linearCombination ℝ y '' stdSimplex ℝ ι := by
    refine convexHull_min ?_ ((convex_stdSimplex ℝ ι).linear_image _)
    rintro _ ⟨i, rfl⟩
    exact ⟨Pi.single i 1, single_mem_stdSimplex ℝ i, by simp⟩
  obtain ⟨w, ⟨hw0, hw1⟩, hw⟩ := h1 hz
  exact ⟨w, hw0, hw1, by rw [← hw, Fintype.linearCombination_apply]⟩

/-- Sarkaria's tensors: `y ⊗ v_c`, where `v_1, …, v_s` is the standard basis and `v_0 = -(v_1 + … + v_s)`. -/
def tens {F : Type*} [AddCommGroup F] {s : ℕ} (c : Fin (s + 1)) (y : F) : Fin s → F :=
  fun j => (if c = j.succ then y else 0) - if c = 0 then y else 0

/-- Q7857350, **Tverberg's theorem**: in a real vector space `E` of dimension `d`, any `(d+1)(r-1)+1` points (or more;
repetitions are allowed) can be divided into `r` classes whose convex hulls have a common point `z`. The partition is
the map `f` from the indices to the classes; no class is empty, since `z` is in its convex hull. -/
theorem tverberg {E : Type*} [AddCommGroup E] [Module ℝ E] [FiniteDimensional ℝ E] {ι : Type*} [Fintype ι] {r : ℕ}
    (hr : 1 ≤ r) (x : ι → E) (hι : (finrank ℝ E + 1) * (r - 1) + 1 ≤ Fintype.card ι) :
    ∃ (f : ι → Fin r) (z : E), ∀ j, z ∈ convexHull ℝ (x '' {i | f i = j}) := by
  classical
  obtain ⟨s, rfl⟩ : ∃ s, r = s + 1 := ⟨r - 1, by omega⟩
  have hdim : finrank ℝ (Fin s → E × ℝ) < Fintype.card ι := by
    rw [finrank_pi_fintype]
    simp only [finrank_prod, finrank_self, sum_const, card_univ, Fintype.card_fin, smul_eq_mul]
    rw [mul_comm]
    exact hι
  obtain ⟨f, hf⟩ := colourful hdim (fun i c => tens c ((x i, 1) : E × ℝ)) fun i => by
    have h1 : ∑ c : Fin (s + 1), (1 / (s + 1) : ℝ) • tens c ((x i, 1) : E × ℝ) = 0 := by
      rw [← smul_sum]
      convert smul_zero _
      ext1 j
      rw [Finset.sum_apply]
      simp [tens, sum_sub_distrib]
    rw [← h1]
    refine (convex_convexHull ℝ _).sum_mem (fun _ _ => by positivity) ?_ fun c _ => subset_convexHull ℝ _ ⟨c, rfl⟩
    simp
    field_simp
  obtain ⟨w, hw0, hw1, hw⟩ := exists_weights _ hf
  -- the partial sums agree
  let A : Fin (s + 1) → E × ℝ := fun c => ∑ i with f i = c, w i • ((x i, 1) : E × ℝ)
  have hA : ∀ j : Fin s, A j.succ = A 0 := by
    intro j
    have h1 := congrFun hw j
    rw [Finset.sum_apply] at h1
    simp only [Pi.smul_apply, tens, smul_sub, sum_sub_distrib, Pi.zero_apply, smul_ite, smul_zero] at h1
    simp only [A, sum_filter]
    exact sub_eq_zero.1 h1
  have hA' : ∀ c, A c = A 0 := fun c => Fin.cases rfl hA c
  have hsnd : ∀ c, ∑ i with f i = c, w i = (A 0).2 := by
    intro c
    rw [← hA' c]; simp [A, Prod.snd_sum]
  have hfst : ∀ c, ∑ i with f i = c, w i • x i = (A 0).1 := by
    intro c
    rw [← hA' c]; simp [A, Prod.fst_sum]
  have htot : (s + 1 : ℝ) * (A 0).2 = 1 := by
    refine Eq.trans ?_ hw1
    rw [← sum_fiberwise (s := univ) (g := f) (f := w)]
    simp only [hsnd]
    rw [sum_const, card_univ, Fintype.card_fin, nsmul_eq_mul]
    push_cast
    rfl
  have hpos : 0 < (A 0).2 := by
    by_contra hneg
    have : (s + 1 : ℝ) * (A 0).2 ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by positivity) (not_lt.1 hneg)
    linarith
  refine ⟨f, (A 0).2⁻¹ • (A 0).1, fun c => ?_⟩
  have h1 := (convex_convexHull ℝ (x '' {i | f i = c})).centerMass_mem (t := univ.filter fun i => f i = c) (w := w)
    (z := x) (fun i _ => hw0 i) (by rw [hsnd]; exact hpos)
    fun i hi => subset_convexHull ℝ _ ⟨i, (mem_filter.1 hi).2, rfl⟩
  rwa [centerMass, hsnd, hfst] at h1

end Thousand.Tverberg
