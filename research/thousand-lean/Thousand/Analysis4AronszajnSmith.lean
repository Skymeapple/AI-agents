import Mathlib.Analysis.Normed.Operator.Compact.FredholmAlternative
import Mathlib.Analysis.Normed.Operator.Compact.FiniteDimension
import Mathlib.Analysis.Normed.Algebra.GelfandFormula
import Mathlib.LinearAlgebra.Eigenspace.Triangularizable

/-! # The Aronszajn-Smith theorem

Invariant subspaces of compact operators, with the proof of Hilden and Lomonosov. -/

set_option autoImplicit false

open Filter Topology Metric Module Set
open scoped ENNReal NNReal

namespace Thousand.AronszajnSmith

variable {X : Type*} [NormedAddCommGroup X] [NormedSpace ℂ X] [CompleteSpace X]

/-- If the spectrum of `K` is contained in `{0}`, the norms of `(c K)ⁿ` tend to zero, for every `c`. -/
theorem tendsto_pow_zero [Nontrivial X] {K : X →L[ℂ] X} (h : ∀ μ ∈ spectrum ℂ K, μ = 0) (c : ℝ) :
    Tendsto (fun n : ℕ => c ^ n * ‖K ^ n‖) atTop (𝓝 0) := by
  have h0 : spectralRadius ℂ K = 0 := by
    rw [spectralRadius]
    simp only [ENNReal.iSup_eq_zero]
    intro μ hμ
    rw [quasispectrum_eq_spectrum_union_zero] at hμ
    have : μ = 0 := hμ.elim (h μ) id
    rw [this]; simp
  have hg := spectrum.pow_norm_pow_one_div_tendsto_nhds_spectralRadius K
  rw [h0] at hg
  have h2 : 0 < (2 * (|c| + 1))⁻¹ := by positivity
  have h3 : ∀ᶠ n : ℕ in atTop, ENNReal.ofReal (‖K ^ n‖ ^ (1 / n : ℝ)) < ENNReal.ofReal (2 * (|c| + 1))⁻¹ :=
    hg.eventually (gt_mem_nhds (ENNReal.ofReal_pos.2 h2))
  refine squeeze_zero_norm' ?_ (tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num))
  filter_upwards [h3, eventually_gt_atTop 0] with n hn hn0
  have hn1 : ‖K ^ n‖ ^ (1 / n : ℝ) < (2 * (|c| + 1))⁻¹ := (ENNReal.ofReal_lt_ofReal_iff h2).1 hn
  have hn2 : ‖K ^ n‖ ≤ (2 * (|c| + 1))⁻¹ ^ n := by
    have := pow_le_pow_left₀ (by positivity) hn1.le n
    rwa [one_div, Real.rpow_inv_natCast_pow (norm_nonneg _) hn0.ne'] at this
  rw [norm_mul, norm_pow, norm_norm, Real.norm_eq_abs]
  calc |c| ^ n * ‖K ^ n‖ ≤ (|c| + 1) ^ n * (2 * (|c| + 1))⁻¹ ^ n := by gcongr; linarith
    _ = (1 / 2) ^ n := by rw [← mul_pow]; congr 1; field_simp

/-- For a compact operator `K ≠ 0` whose only possible spectral value is `0` there is a nontrivial closed subspace invariant under all the
operators that commute with `K`. -/
theorem exists_hyperinvariant_of_quasinilpotent [Nontrivial X] {K : X →L[ℂ] X} (hK : IsCompactOperator K) (hK0 : K ≠ 0)
    (h : ∀ μ ∈ spectrum ℂ K, μ = 0) :
    ∃ M : Submodule ℂ X, IsClosed (M : Set X) ∧ M ≠ ⊥ ∧ M ≠ ⊤ ∧ ∀ T : X →L[ℂ] X, Commute T K → ∀ x ∈ M, T x ∈ M := by
  by_contra hno
  push Not at hno
  -- every orbit of the commutant is dense
  have hdense : ∀ y ≠ 0, ∀ U : Set X, IsOpen U → U.Nonempty → ∃ T : X →L[ℂ] X, Commute T K ∧ T y ∈ U := by
    intro y hy U hU hUn
    let M₀ : Submodule ℂ X :=
      { carrier := {z | ∃ T : X →L[ℂ] X, Commute T K ∧ T y = z}
        add_mem' := by rintro _ _ ⟨S, hS, rfl⟩ ⟨T, hT, rfl⟩; exact ⟨S + T, hS.add_left hT, rfl⟩
        zero_mem' := ⟨0, Commute.zero_left K, rfl⟩
        smul_mem' := by rintro c _ ⟨S, hS, rfl⟩; exact ⟨c • S, hS.smul_left c, rfl⟩ }
    have hinv : ∀ T : X →L[ℂ] X, Commute T K → ∀ x ∈ M₀.topologicalClosure, T x ∈ M₀.topologicalClosure := by
      intro T hT x hx
      refine map_mem_closure T.continuous hx ?_
      rintro _ ⟨S, hS, rfl⟩; exact ⟨T * S, hT.mul_left hS, rfl⟩
    have hbot : M₀.topologicalClosure ≠ ⊥ := fun hb => hy (by
      have : y ∈ M₀.topologicalClosure := M₀.le_topologicalClosure ⟨1, Commute.one_left K, rfl⟩
      rwa [hb, Submodule.mem_bot] at this)
    have htop : M₀.topologicalClosure = ⊤ := by
      by_contra ht
      obtain ⟨T, hT, x, hx, hx'⟩ := hno _ M₀.isClosed_topologicalClosure hbot ht
      exact hx' (hinv T hT x hx)
    obtain ⟨u, hu⟩ := hUn
    have hu' : u ∈ closure (M₀ : Set X) := by
      have : u ∈ M₀.topologicalClosure := htop ▸ Submodule.mem_top
      exact this
    obtain ⟨z, hz, T, hT, rfl⟩ := mem_closure_iff.1 hu' U hU hu
    exact ⟨T, hT, hz⟩
  -- a ball that does not contain `0`, and whose image under `K` stays away from `0`
  obtain ⟨x₁, hx₁⟩ : ∃ x, K x ≠ 0 := by
    by_contra hh; push Not at hh; exact hK0 (ContinuousLinearMap.ext hh)
  have hKp : 0 < ‖K‖ := norm_pos_iff.2 hK0
  set x₀ : X := ((2 * ‖K‖ / ‖K x₁‖ : ℝ) : ℂ) • x₁
  have hKx₀ : ‖K x₀‖ = 2 * ‖K‖ := by
    have : ‖K x₁‖ ≠ 0 := norm_ne_zero_iff.2 hx₁
    rw [map_smul, norm_smul, Complex.norm_real, Real.norm_of_nonneg (by positivity)]; field_simp
  have hfar : ∀ x ∈ closedBall x₀ 1, ‖K‖ ≤ ‖K x‖ := by
    intro x hx
    have h1 : ‖K x₀ - K x‖ ≤ ‖K‖ := by
      rw [← map_sub]
      refine (K.le_opNorm _).trans (mul_le_of_le_one_right hKp.le ?_)
      rwa [norm_sub_rev, ← dist_eq_norm]
    have h2 := norm_sub_norm_le (K x₀) (K x)
    linarith
  have hcpt : IsCompact (closure (K '' closedBall x₀ 1)) := hK.isCompact_closure_image_of_bounded isBounded_closedBall
  have hne : ∀ y ∈ closure (K '' closedBall x₀ 1), y ≠ 0 := by
    intro y hy h0
    have : closure (K '' closedBall x₀ 1) ⊆ {y | ‖K‖ ≤ ‖y‖} :=
      closure_minimal (by rintro _ ⟨x, hx, rfl⟩; exact hfar x hx) (isClosed_le continuous_const continuous_norm)
    have := this hy
    rw [mem_setOf_eq, h0, norm_zero] at this; linarith
  choose! T hTc hTb using fun y (hy : y ∈ closure (K '' closedBall x₀ 1)) => hdense y (hne y hy) (ball x₀ 1) isOpen_ball ⟨x₀, mem_ball_self one_pos⟩
  obtain ⟨s, hcov⟩ := hcpt.elim_nhds_subcover' (fun y _ => (T y) ⁻¹' ball x₀ 1)
    fun y hy => (isOpen_ball.preimage (T y).continuous).mem_nhds (hTb y hy)
  set C := ∑ y ∈ s, ‖T y‖
  have hC0 : 0 ≤ C := Finset.sum_nonneg fun _ _ => norm_nonneg _
  have hstep : ∀ n : ℕ, ∃ S : X →L[ℂ] X, Commute S K ∧ ‖S‖ ≤ C ^ n ∧ S ((K ^ n) x₀) ∈ closedBall x₀ 1 := by
    intro n
    induction n with
    | zero => exact ⟨1, Commute.one_left K, by simpa using ContinuousLinearMap.norm_id_le, by simp⟩
    | succ n ih =>
      obtain ⟨S, hS, hSn, hSx⟩ := ih
      have hm : K (S ((K ^ n) x₀)) ∈ closure (K '' closedBall x₀ 1) := subset_closure (mem_image_of_mem _ hSx)
      obtain ⟨y, hys, hy⟩ := mem_iUnion₂.1 (show _ ∈ ⋃ x ∈ s, ⇑(T ↑x) ⁻¹' ball x₀ 1 from hcov hm)
      refine ⟨T y * S, (hTc y y.2).mul_left hS, ?_, ?_⟩
      · rw [pow_succ']
        refine (norm_mul_le _ _).trans (mul_le_mul ?_ hSn (norm_nonneg _) hC0)
        exact Finset.single_le_sum (f := fun y : closure (K '' closedBall x₀ 1) => ‖T y‖) (fun _ _ => norm_nonneg _) hys
      · have e : (T y * S) ((K ^ (n + 1)) x₀) = T y (K (S ((K ^ n) x₀))) := by
          have h1 : S (K ((K ^ n) x₀)) = K (S ((K ^ n) x₀)) := congrArg (fun L : X →L[ℂ] X => L ((K ^ n) x₀)) hS.eq
          rw [pow_succ']
          change T y (S (K ((K ^ n) x₀))) = _
          rw [h1]
        rw [e]; exact ball_subset_closedBall hy
  have hlim := (tendsto_pow_zero h C).mul_const ‖x₀‖
  rw [zero_mul] at hlim
  have h1 : ∀ n : ℕ, 1 ≤ C ^ n * ‖K ^ n‖ * ‖x₀‖ := by
    intro n
    obtain ⟨S, -, hSn, hSx⟩ := hstep n
    have h2 : ‖S ((K ^ n) x₀)‖ ≤ C ^ n * ‖K ^ n‖ * ‖x₀‖ := by
      refine (S.le_opNorm _).trans ?_
      rw [mul_assoc]
      exact mul_le_mul hSn ((K ^ n).le_opNorm _) (norm_nonneg _) (pow_nonneg hC0 _)
    have h3 := hfar _ hSx
    have h4 := K.le_opNorm (S ((K ^ n) x₀))
    have h5 : 1 ≤ ‖S ((K ^ n) x₀)‖ := by
      by_contra hlt; push Not at hlt
      nlinarith
    linarith
  exact absurd (ge_of_tendsto' hlim h1) (by norm_num)

/-- Lomonosov's strengthening for infinite-dimensional spaces: a compact operator `K ≠ 0` has a nontrivial closed hyperinvariant subspace, that is, one
invariant under all the bounded operators that commute with `K`. -/
theorem exists_hyperinvariant (hX : ¬ FiniteDimensional ℂ X) {K : X →L[ℂ] X} (hK : IsCompactOperator K) (hK0 : K ≠ 0) :
    ∃ M : Submodule ℂ X, IsClosed (M : Set X) ∧ M ≠ ⊥ ∧ M ≠ ⊤ ∧ ∀ T : X →L[ℂ] X, Commute T K → ∀ x ∈ M, T x ∈ M := by
  haveI : Nontrivial X := by
    by_contra h; rw [not_nontrivial_iff_subsingleton] at h; exact hX inferInstance
  by_cases h : ∀ μ ∈ spectrum ℂ K, μ = 0
  · exact exists_hyperinvariant_of_quasinilpotent hK hK0 h
  push Not at h
  obtain ⟨μ, hμ, hμ0⟩ := h
  have he := (hK.hasEigenvalue_iff_mem_spectrum hμ0).2 hμ
  refine ⟨End.eigenspace (K : X →ₗ[ℂ] X) μ, ?_, he, fun ht => hX ?_, fun T hT x hx => ?_⟩
  · have : (End.eigenspace (K : X →ₗ[ℂ] X) μ : Set X) = {x | K x = μ • x} := by ext x; simp [End.mem_eigenspace_iff]
    rw [this]; exact isClosed_eq K.continuous (continuous_const_smul μ)
  · have hid : ∀ x, K x = μ • x := fun x => End.mem_eigenspace_iff.1 (ht ▸ Submodule.mem_top : x ∈ End.eigenspace (K : X →ₗ[ℂ] X) μ)
    refine FiniteDimensional.of_isCompactOperator_id (𝕜 := ℂ) ?_
    have := hK.smul μ⁻¹
    convert this using 1
    ext x; simp [hid, smul_smul, hμ0]
  · rw [End.mem_eigenspace_iff] at hx ⊢
    have h1 : T (K x) = K (T x) := congrArg (fun L : X →L[ℂ] X => L x) hT.eq
    change K (T x) = μ • T x
    rw [← h1, show K x = μ • x from hx, map_smul]

/-- Q6059532, **Aronszajn-Smith theorem**: a compact operator on a complex Banach space of dimension at least `2` has an invariant closed subspace
other than `0` and the whole space. -/
theorem aronszajn_smith (hX : 1 < Module.rank ℂ X) {K : X →L[ℂ] X} (hK : IsCompactOperator K) :
    ∃ M : Submodule ℂ X, IsClosed (M : Set X) ∧ M ≠ ⊥ ∧ M ≠ ⊤ ∧ ∀ x ∈ M, K x ∈ M := by
  -- a line is never the whole space
  have hline : ∀ v ≠ (0 : X), (∃ μ : ℂ, K v = μ • v) → ∃ M : Submodule ℂ X, IsClosed (M : Set X) ∧ M ≠ ⊥ ∧ M ≠ ⊤ ∧ ∀ x ∈ M, K x ∈ M := by
    rintro v hv ⟨μ, hμ⟩
    refine ⟨ℂ ∙ v, Submodule.closed_of_finiteDimensional _, fun h => hv (Submodule.span_singleton_eq_bot.1 h), fun h => ?_, fun x hx => ?_⟩
    · have h1 : Module.rank ℂ (⊤ : Submodule ℂ X) ≤ 1 := by rw [← h]; exact rank_span_le _ |>.trans (by simp)
      rw [rank_top] at h1; exact not_lt.2 h1 hX
    · obtain ⟨c, rfl⟩ := Submodule.mem_span_singleton.1 hx
      rw [map_smul, hμ]; exact Submodule.smul_mem _ _ (Submodule.smul_mem _ _ (Submodule.mem_span_singleton_self v))
  haveI : Nontrivial X := by
    by_contra h; rw [not_nontrivial_iff_subsingleton] at h
    rw [rank_subsingleton'] at hX; exact absurd hX (by simp)
  by_cases hf : FiniteDimensional ℂ X
  · obtain ⟨μ, hμ⟩ := End.exists_eigenvalue (K : X →ₗ[ℂ] X)
    obtain ⟨v, hv⟩ := hμ.exists_hasEigenvector
    exact hline v hv.2 ⟨μ, hv.apply_eq_smul⟩
  by_cases hK0 : K = 0
  · obtain ⟨v, hv⟩ := exists_ne (0 : X)
    exact hline v hv ⟨0, by simp [hK0]⟩
  · obtain ⟨M, h1, h2, h3, h4⟩ := exists_hyperinvariant hf hK hK0
    exact ⟨M, h1, h2, h3, h4 K (Commute.refl K)⟩

end Thousand.AronszajnSmith
