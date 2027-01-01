import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Topology.UrysohnsLemma
import Mathlib.Analysis.Normed.Operator.LinearIsometry
import Mathlib.Analysis.InnerProductSpace.Basic

/-! # The Banach–Stone theorem -/

open Set Topology

namespace Thousand.BanachStone

variable {𝕜 X Y : Type*} [RCLike 𝕜] [TopologicalSpace X] [CompactSpace X] [T2Space X]
  [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]

/-- The functions of norm at most one taking the value one at `x`. -/
def Peak (x : X) : Set C(X, 𝕜) := {f | ‖f‖ ≤ 1 ∧ f x = 1}

/-- If a convex combination of two numbers of modulus at most one has modulus one, the numbers agree. -/
lemma eq_of_norm_mid {a b : 𝕜} (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) (h : 2 ≤ ‖a + b‖) : a = b ∧ ‖a‖ = 1 := by
  have h1 : ‖a + b‖ ≤ ‖a‖ + ‖b‖ := norm_add_le _ _
  have ha' : ‖a‖ = 1 := by linarith
  have hb' : ‖b‖ = 1 := by linarith
  refine ⟨?_, ha'⟩
  have h2 := parallelogram_law_with_norm 𝕜 a b
  rw [ha', hb'] at h2
  have h3 : ‖a - b‖ = 0 := by nlinarith [norm_nonneg (a - b), norm_nonneg (a + b)]
  exact sub_eq_zero.1 (norm_eq_zero.1 h3)

lemma norm_attained [Nonempty Y] (g : C(Y, 𝕜)) : ∃ y, ‖g y‖ = ‖g‖ := by
  obtain ⟨y, -, hy⟩ := isCompact_univ.exists_isMaxOn univ_nonempty g.continuous.norm.continuousOn
  refine ⟨y, le_antisymm (g.norm_coe_le_norm y) ?_⟩
  exact (ContinuousMap.norm_le _ (norm_nonneg _)).2 fun z => hy (mem_univ z)

/-- For each `x` there is a point `y` at which `T f` is determined by `f x`. -/
lemma exists_point (T : C(X, 𝕜) ≃ₗᵢ[𝕜] C(Y, 𝕜)) (x : X) :
    ∃ y, ‖T 1 y‖ = 1 ∧ ∀ f, T f y = T 1 y * f x := by
  classical
  have hone : (1 : C(X, 𝕜)) ∈ Peak (𝕜 := 𝕜) x :=
    ⟨(ContinuousMap.norm_le _ zero_le_one).2 fun _ => by simp, rfl⟩
  have hY : Nonempty Y := by
    by_contra hY
    rw [not_nonempty_iff] at hY
    have h1 : T 1 = 0 := by ext y; exact hY.elim y
    have h2 : (1 : C(X, 𝕜)) = 0 := T.map_eq_zero_iff.1 h1
    have : (1 : 𝕜) = 0 := congrArg (fun f : C(X, 𝕜) => f x) h2
    exact one_ne_zero this
  -- a common point for the peak functions
  let Z : Peak (𝕜 := 𝕜) x → Set Y := fun f => {y | 2 ≤ ‖T f y + T 1 y‖}
  obtain ⟨y, hy⟩ : (⋂ f, Z f).Nonempty := by
    refine CompactSpace.iInter_nonempty (fun f => isClosed_le continuous_const
      (((T f).continuous.add (T 1).continuous).norm)) fun s => ?_
    -- the average of finitely many peak functions
    let n : ℝ := s.card + 1
    have hn : 0 < n := by positivity
    let F : C(X, 𝕜) := (∑ f ∈ s, (f : C(X, 𝕜))) + 1
    obtain ⟨y, hy⟩ := norm_attained (T F)
    have hF : n ≤ ‖T F y‖ := by
      rw [hy, T.norm_map]
      have h1 : F x = (n : 𝕜) := by
        change ((∑ f ∈ s, (f : C(X, 𝕜))) + 1 : C(X, 𝕜)) x = _
        rw [ContinuousMap.add_apply, ContinuousMap.sum_apply, Finset.sum_congr rfl fun f _ => f.2.2]
        simp [n]
      calc n = ‖F x‖ := by rw [h1, RCLike.norm_ofReal, abs_of_pos hn]
        _ ≤ _ := F.norm_coe_le_norm x
    refine ⟨y, mem_iInter₂.2 fun f hf => ?_⟩
    have hle : ∀ f : Peak (𝕜 := 𝕜) x, ‖T f y‖ ≤ 1 := fun f =>
      ((T f).norm_coe_le_norm y).trans ((T.norm_map _).trans_le f.2.1)
    have h2 : T F y = (∑ g ∈ s.erase f, T g y) + (T f y + T 1 y) := by
      have : T F = ∑ f ∈ s, T f + T 1 := by rw [map_add, map_sum]
      rw [this, ContinuousMap.add_apply, ContinuousMap.sum_apply, ← Finset.sum_erase_add _ _ hf, add_assoc]
    have h3 : ‖∑ g ∈ s.erase f, T g y‖ ≤ s.card - 1 := by
      refine (norm_sum_le_of_le _ fun g _ => hle g).trans ?_
      rw [Finset.sum_const, Finset.card_erase_of_mem hf, nsmul_eq_mul, mul_one,
        Nat.cast_sub (Finset.card_pos.2 ⟨f, hf⟩)]
      simp
    have h4 := norm_add_le (∑ g ∈ s.erase f, T g y) (T f y + T 1 y)
    rw [← h2] at h4
    change 2 ≤ ‖T f y + T 1 y‖
    simp only [n] at hF
    linarith
  rw [mem_iInter] at hy
  have hT1 : ‖T 1 y‖ ≤ 1 := ((T 1).norm_coe_le_norm y).trans ((T.norm_map _).trans_le hone.1)
  have hpk : ∀ f ∈ Peak (𝕜 := 𝕜) x, T f y = T 1 y := fun f hf =>
    (eq_of_norm_mid (((T f).norm_coe_le_norm y).trans ((T.norm_map _).trans_le hf.1)) hT1 (hy ⟨f, hf⟩)).1
  have hnorm : ‖T 1 y‖ = 1 := (eq_of_norm_mid hT1 hT1 (hy ⟨1, hone⟩)).2
  -- functions vanishing at `x`
  have hzero : ∀ h : C(X, 𝕜), ‖h‖ ≤ 1 → h x = 0 → T h y = 0 := fun h hh hx => by
    let p : C(X, 𝕜) := ⟨fun z => ((1 - ‖h z‖ : ℝ) : 𝕜), by fun_prop⟩
    have hz : ∀ z, ‖h z‖ ≤ 1 := fun z => (h.norm_coe_le_norm z).trans hh
    have hp : ∀ z, ‖p z‖ = 1 - ‖h z‖ := fun z => by
      change ‖((1 - ‖h z‖ : ℝ) : 𝕜)‖ = _
      rw [RCLike.norm_ofReal, abs_of_nonneg (sub_nonneg.2 (hz z))]
    have hpx : p x = 1 := by change ((1 - ‖h x‖ : ℝ) : 𝕜) = 1; simp [hx]
    have h1 := hpk p ⟨(ContinuousMap.norm_le _ zero_le_one).2 fun z => by
      rw [hp]; linarith [norm_nonneg (h z)], hpx⟩
    have h2 := hpk (p + h) ⟨(ContinuousMap.norm_le _ zero_le_one).2 fun z =>
      (norm_add_le _ _).trans (by rw [hp]; linarith), by rw [ContinuousMap.add_apply, hpx, hx, add_zero]⟩
    rw [map_add, ContinuousMap.add_apply, h1] at h2
    exact add_eq_left.1 h2
  refine ⟨y, hnorm, fun f => ?_⟩
  let h : C(X, 𝕜) := f - f x • 1
  have hhx : h x = 0 := by simp [h]
  have h1 : T h y = 0 := by
    let c : ℝ := (1 + ‖h‖)⁻¹
    have hc : 0 < c := by positivity
    have h2 := hzero ((c : 𝕜) • h) (by
      rw [norm_smul, RCLike.norm_ofReal, abs_of_pos hc, inv_mul_le_iff₀ (by positivity)]; linarith)
      (by rw [ContinuousMap.smul_apply, hhx, smul_zero])
    rw [map_smul, ContinuousMap.smul_apply, smul_eq_mul] at h2
    exact (mul_eq_zero.1 h2).resolve_left (RCLike.ofReal_ne_zero.2 hc.ne')
  have h3 : T f = T h + f x • T 1 := by rw [← map_smul, ← map_add]; simp [h]
  rw [h3, ContinuousMap.add_apply, h1, zero_add, ContinuousMap.smul_apply, smul_eq_mul, mul_comm]

/-- Urysohn functions with values in `𝕜`. -/
lemma exists_urysohn {C : Set X} (hC : IsClosed C) {x : X} (hx : x ∉ C) :
    ∃ f : C(X, 𝕜), (∀ z ∈ C, f z = 0) ∧ f x = 1 := by
  obtain ⟨f, h0, h1, -⟩ := exists_continuous_zero_one_of_isClosed hC isClosed_singleton
    (disjoint_singleton_right.2 hx)
  exact ⟨⟨fun z => (f z : 𝕜), by fun_prop⟩, fun z hz => by simpa using h0 hz, by simpa using h1 rfl⟩

/-- Q4853767, **Banach–Stone theorem**: let `X`, `Y` be compact Hausdorff spaces and `T` a surjective linear
isometry from `C(X)` to `C(Y)` (real or complex functions, supremum norm). Then there are a homeomorphism
`φ : Y → X` and a continuous function `g` on `Y` with `|g y| = 1` for all `y`, such that
`(T f) y = g y * f (φ y)` for all `f` and `y`. -/
theorem banach_stone (T : C(X, 𝕜) ≃ₗᵢ[𝕜] C(Y, 𝕜)) :
    ∃ (φ : Y ≃ₜ X) (g : C(Y, 𝕜)), (∀ y, ‖g y‖ = 1) ∧ ∀ f y, T f y = g y * f (φ y) := by
  have hφ : ∀ y, ∃ x, ‖T 1 y‖ = 1 ∧ ∀ f, T f y = T 1 y * f x := fun y => by
    obtain ⟨x, h1, h2⟩ := exists_point T.symm y
    have h3 : ∀ f, T f y * T.symm 1 x = f x := fun f => by
      have := h2 (T f); rw [T.symm_apply_apply] at this; rw [this, mul_comm]
    have h4 : T 1 y * T.symm 1 x = 1 := h3 1
    have h5 : ‖T 1 y‖ = 1 := by
      have := congrArg norm h4; rwa [norm_mul, h1, mul_one, norm_one] at this
    exact ⟨x, h5, fun f => by rw [← h3 f, mul_left_comm, h4, mul_one]⟩
  choose φ hg hφ using hφ
  have hne : ∀ y, T 1 y ≠ 0 := fun y h => by have := hg y; rw [h, norm_zero] at this; exact zero_ne_one this
  have hcont : Continuous φ := by
    refine continuous_iff_isClosed.2 fun C hC => ?_
    have : φ ⁻¹' C = ⋂ f : {f : C(X, 𝕜) // ∀ z ∈ C, f z = 0}, {y | T f y = 0} := by
      ext y
      rw [mem_preimage, mem_iInter]
      constructor
      · intro hy f; change T f y = 0; rw [hφ, f.2 _ hy, mul_zero]
      · intro hy
        by_contra hx
        obtain ⟨f, h0, h1⟩ := exists_urysohn (𝕜 := 𝕜) hC hx
        have h2 : T f y = 0 := hy ⟨f, h0⟩
        rw [hφ, h1, mul_one] at h2; exact hne y h2
    rw [this]
    exact isClosed_iInter fun f => isClosed_eq (T f).continuous continuous_const
  have hinj : Function.Injective φ := fun y z h => by
    by_contra hyz
    obtain ⟨f, h0, h1⟩ := exists_urysohn (𝕜 := 𝕜) (isClosed_singleton (x := z)) (x := y) hyz
    obtain ⟨F, rfl⟩ := T.surjective f
    have h2 := h0 z rfl
    rw [hφ] at h1 h2
    have h3 := (mul_eq_zero.1 h2).resolve_left (hne z)
    rw [h, h3, mul_zero] at h1; exact zero_ne_one h1
  have hsurj : Function.Surjective φ := fun x => by
    obtain ⟨y, -, h2⟩ := exists_point T x
    refine ⟨y, ?_⟩
    by_contra hx
    obtain ⟨f, h0, h1⟩ := exists_urysohn (𝕜 := 𝕜) (isClosed_singleton (x := x)) (x := φ y) hx
    have h3 := hφ y f
    rw [h2, h0 x rfl, h1, mul_zero, mul_one] at h3; exact hne y h3.symm
  exact ⟨hcont.homeoOfEquivCompactToT2 (f := Equiv.ofBijective φ ⟨hinj, hsurj⟩), T 1, hg, fun f y => hφ y f⟩

end Thousand.BanachStone
