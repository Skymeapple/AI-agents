import Mathlib.Analysis.Normed.Module.DoubleDual
import Mathlib.Analysis.Normed.Module.WeakDual
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.LocallyConvex.WeakDual
import Mathlib.Analysis.Convex.Uniform
import Mathlib.Analysis.Normed.Operator.NormedSpace

/-! # The theorems of Goldstine and Milman–Pettis -/

open Set Metric NormedSpace Topology

namespace Thousand.Reflexive

variable {𝕜 X : Type*} [RCLike 𝕜] [NormedAddCommGroup X] [NormedSpace 𝕜 X]

/-- A functional whose real part is at most `u` on the unit ball has norm at most `u`. -/
lemma norm_le_of_re_le {φ : StrongDual 𝕜 X} {u : ℝ}
    (h : ∀ x ∈ closedBall (0 : X) 1, RCLike.re (φ x) ≤ u) : ‖φ‖ ≤ u := by
  have hu : 0 ≤ u := by simpa using h 0 (by simp)
  have h1 : ∀ x ∈ closedBall (0 : X) 1, ‖φ x‖ ≤ u := by
    intro x hx
    obtain ⟨c, hc, hcx⟩ := RCLike.exists_norm_eq_mul_self (φ x)
    have h2 : c • x ∈ closedBall (0 : X) 1 := by
      rw [mem_closedBall_zero_iff] at hx ⊢
      rw [norm_smul, hc, one_mul]; exact hx
    have h3 := h _ h2
    rwa [map_smul, smul_eq_mul, ← hcx, RCLike.ofReal_re] at h3
  letI : NormedSpace ℝ X := NormedSpace.restrictScalars ℝ 𝕜 X
  exact ContinuousLinearMap.opNorm_le_of_unit_norm hu fun x hx => h1 x (by simp [hx])

/-- Continuous functionals on a dual with the weak-* topology are evaluations. -/
lemma exists_eval {Y : Type*} [NormedAddCommGroup Y] [NormedSpace 𝕜 Y]
    (f : StrongDual 𝕜 (WeakDual 𝕜 Y)) : ∃ y : Y, ∀ ξ : WeakDual 𝕜 Y, f ξ = ξ y := by
  obtain ⟨y, hy⟩ := LinearMap.IsCompatibleDual.toStrongDual_surjective (WeakDual.pairing 𝕜 Y) f
  exact ⟨y, fun ξ => by rw [← hy]; rfl⟩

/-- A linear isometry from a complete space is surjective if unit vectors are limits of values. -/
lemma surjective_of_approx [CompleteSpace X] {Z : Type*} [NormedAddCommGroup Z] [NormedSpace 𝕜 Z]
    (T : X →ₗᵢ[𝕜] Z) (h : ∀ z : Z, ‖z‖ = 1 → ∀ ε > 0, ∃ x, ‖z - T x‖ < ε) :
    Function.Surjective T := by
  have hcl : IsClosed (range T) := T.isometry.isClosedEmbedding.isClosed_range
  intro z
  rcases eq_or_ne z 0 with rfl | h0
  · exact ⟨0, map_zero _⟩
  have hn : (‖z‖ : 𝕜) ≠ 0 := by simpa using h0
  have h1 : (‖z‖ : 𝕜)⁻¹ • z ∈ closure (range T) := by
    rw [Metric.mem_closure_iff]
    intro ε hε
    obtain ⟨x, hx⟩ := h ((‖z‖ : 𝕜)⁻¹ • z) (by rw [norm_smul]; simp [h0]) ε hε
    exact ⟨_, ⟨x, rfl⟩, by rwa [dist_eq_norm]⟩
  rw [hcl.closure_eq] at h1
  obtain ⟨x, hx⟩ := h1
  exact ⟨(‖z‖ : 𝕜) • x, by rw [map_smul, hx, smul_smul, mul_inv_cancel₀ hn, one_smul]⟩

/-- Q3088644, **Goldstine theorem**: the image of the closed unit ball of a normed space `X` (over `ℝ`
or `ℂ`) in the bidual is weak-* dense in the closed unit ball of the bidual; precisely, its weak-*
closure is that ball. -/
theorem goldstine :
    closure (inclusionInDoubleDualWeak 𝕜 X '' (toWeakSpace 𝕜 X '' closedBall (0 : X) 1)) =
      WeakDual.toStrongDual ⁻¹' closedBall (0 : StrongDual 𝕜 (StrongDual 𝕜 X)) 1 := by
  letI : NormedSpace ℝ X := NormedSpace.restrictScalars ℝ 𝕜 X
  apply Subset.antisymm
  · refine closure_minimal ?_ (WeakDual.isClosed_closedBall _ _)
    rintro _ ⟨_, ⟨x, hx, rfl⟩, rfl⟩
    rw [mem_closedBall_zero_iff] at hx
    have h : ‖inclusionInDoubleDual 𝕜 X x‖ ≤ 1 := (double_dual_bound 𝕜 X x).trans hx
    exact (mem_closedBall_zero_iff (E := StrongDual 𝕜 (StrongDual 𝕜 X))).2 h
  · intro ξ hξ
    by_contra hno
    set S := inclusionInDoubleDualWeak 𝕜 X '' (toWeakSpace 𝕜 X '' closedBall (0 : X) 1)
    have hconv : Convex ℝ S := by
      have : IsLinearMap ℝ (fun x : X => inclusionInDoubleDualWeak 𝕜 X (toWeakSpace 𝕜 X x)) :=
        ⟨fun x y => by simp, fun c x => by
          refine ContinuousLinearMap.ext fun φ => ?_
          change φ (c • x) = c • φ x
          rw [RCLike.real_smul_eq_coe_smul (K := 𝕜), map_smul, RCLike.real_smul_eq_coe_smul (K := 𝕜)]⟩
      have h := (convex_closedBall (0 : X) 1).is_linear_image this
      rwa [← image_image (inclusionInDoubleDualWeak 𝕜 X) (toWeakSpace 𝕜 X)] at h
    haveI : LocallyConvexSpace ℝ (WeakDual 𝕜 (StrongDual 𝕜 X)) :=
      (WeakDual.withSeminorms 𝕜 (StrongDual 𝕜 X)).toLocallyConvexSpace
    obtain ⟨f, u, hf, hfξ⟩ := RCLike.geometric_hahn_banach_closed_point (𝕜 := 𝕜) hconv.closure
      isClosed_closure hno
    obtain ⟨φ, hφ⟩ := exists_eval f
    simp only [hφ] at hf hfξ
    have h1 : ‖φ‖ ≤ u := norm_le_of_re_le fun x hx =>
      (hf _ (subset_closure ⟨_, ⟨x, hx, rfl⟩, rfl⟩)).le
    have h2 : ‖WeakDual.toStrongDual ξ‖ ≤ 1 :=
      (mem_closedBall_zero_iff (E := StrongDual 𝕜 (StrongDual 𝕜 X))).1 hξ
    have h3 : RCLike.re (ξ φ) ≤ 1 * ‖φ‖ :=
      (RCLike.re_le_norm _).trans ((WeakDual.toStrongDual ξ).le_of_opNorm_le h2 φ)
    have h4 : u < RCLike.re (ξ φ) := hfξ
    linarith

/-- Q6860180, **Milman–Pettis theorem**: a uniformly convex Banach space (over `ℝ` or `ℂ`) is
reflexive, that is, the canonical map into the bidual is surjective. -/
theorem milman_pettis [UniformConvexSpace X] [CompleteSpace X] :
    Function.Surjective (inclusionInDoubleDual 𝕜 X) := by
  letI : NormedSpace ℝ X := NormedSpace.restrictScalars ℝ 𝕜 X
  let T : X →ₗᵢ[𝕜] StrongDual 𝕜 (StrongDual 𝕜 X) := inclusionInDoubleDualLi (E := X) 𝕜
  refine @surjective_of_approx 𝕜 X _ _ _ _ (StrongDual 𝕜 (StrongDual 𝕜 X)) _ _ T fun ξ hξ ε hε => ?_
  obtain ⟨δ, hδ, hconv⟩ :=
    exists_forall_closed_ball_dist_add_le_two_sub X (half_pos hε)
  -- a functional at which `ξ` almost attains its norm
  obtain ⟨φ, hφ1, hφ⟩ : ∃ φ : StrongDual 𝕜 X, ‖φ‖ ≤ 1 ∧ 1 - δ / 2 < RCLike.re (ξ φ) := by
    by_contra hno
    push Not at hno
    have := norm_le_of_re_le (φ := ξ) (u := 1 - δ / 2) fun φ h => hno φ (by simpa using h)
    linarith
  set B := inclusionInDoubleDualWeak 𝕜 X '' (toWeakSpace 𝕜 X '' closedBall (0 : X) 1) with hB
  set V : Set (WeakDual 𝕜 (StrongDual 𝕜 X)) := {η | 1 - δ / 2 < RCLike.re (η φ)}
  have hV : IsOpen V :=
    isOpen_lt continuous_const (RCLike.continuous_re.comp (WeakDual.eval_continuous φ))
  have hmem : StrongDual.toWeakDual ξ ∈ closure (B ∩ V) := by
    refine hV.closure_inter ⟨?_, hφ⟩
    rw [hB, goldstine]
    exact (mem_closedBall_zero_iff (E := StrongDual 𝕜 (StrongDual 𝕜 X))).2 hξ.le
  obtain ⟨_, ⟨_, ⟨x, hx, rfl⟩, rfl⟩, hxV⟩ := closure_nonempty_iff.1 ⟨_, hmem⟩
  refine ⟨x, ?_⟩
  have hsub : B ∩ V ⊆ WeakDual.toStrongDual ⁻¹' closedBall (inclusionInDoubleDual 𝕜 X x) (ε / 2) := by
    rintro _ ⟨⟨_, ⟨y, hy, rfl⟩, rfl⟩, hyV⟩
    have h1 : ‖y - x‖ < ε / 2 := by
      by_contra hge
      have h2 := hconv (by simpa using hy) (by simpa using hx) (not_lt.1 hge)
      have h3 : 1 - δ / 2 < RCLike.re (φ x) := hxV
      have h4 : 1 - δ / 2 < RCLike.re (φ y) := hyV
      have h5 : RCLike.re (φ (y + x)) ≤ 1 * ‖y + x‖ :=
        (RCLike.re_le_norm _).trans (φ.le_of_opNorm_le hφ1 _)
      rw [map_add, map_add] at h5
      linarith
    have h6 := (double_dual_bound 𝕜 X (y - x)).trans h1.le
    rw [map_sub] at h6
    exact (mem_closedBall_iff_norm (E := StrongDual 𝕜 (StrongDual 𝕜 X))).2 h6
  have h7 : ‖ξ - inclusionInDoubleDual 𝕜 X x‖ ≤ ε / 2 :=
    (mem_closedBall_iff_norm (E := StrongDual 𝕜 (StrongDual 𝕜 X))).1
      (closure_minimal hsub (WeakDual.isClosed_closedBall _ _) hmem)
  exact h7.trans_lt (half_lt_self hε)

end Thousand.Reflexive
