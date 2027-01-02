import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Topology.Semicontinuity.Basic
import Mathlib.Topology.Instances.EReal.Lemmas

/-! # The Fenchel–Moreau theorem

Functions take values in the extended reals. A function is convex if its epigraph, as a subset of `E × ℝ`,
is convex; for functions without the value `-∞` this is the usual inequality. -/

open Set

namespace Thousand.FenchelMoreau

variable {E : Type*} [TopologicalSpace E] [AddCommGroup E] [Module ℝ E]

/-- The Legendre–Fenchel conjugate `f* (φ) = sup_x (φ x - f x)` on the topological dual. -/
noncomputable def conjugate (f : E → EReal) (φ : StrongDual ℝ E) : EReal :=
  ⨆ x, ((φ x : ℝ) : EReal) - f x

/-- The biconjugate `f** (x) = sup_φ (φ x - f* (φ))`. -/
noncomputable def biconjugate (f : E → EReal) (x : E) : EReal :=
  ⨆ φ : StrongDual ℝ E, ((φ x : ℝ) : EReal) - conjugate f φ

/-- The epigraph, a subset of `E × ℝ`. -/
def epigraph (f : E → EReal) : Set (E × ℝ) := {p | f p.1 ≤ (p.2 : EReal)}

/-- A function is proper if it never takes the value `-∞` and is not identically `+∞`. -/
def IsProper (f : E → EReal) : Prop := (∀ x, f x ≠ ⊥) ∧ ∃ x, f x ≠ ⊤

lemma conjugate_le_iff (f : E → EReal) (φ : StrongDual ℝ E) (c : ℝ) :
    conjugate f φ ≤ c ↔ ∀ x, ((φ x - c : ℝ) : EReal) ≤ f x := by
  rw [conjugate, iSup_le_iff]
  refine forall_congr' fun x => ?_
  induction f x with
  | bot =>
    simp only [EReal.coe_sub_bot, top_le_iff, EReal.coe_ne_top, le_bot_iff, EReal.coe_ne_bot]
  | top => simp
  | coe y => norm_cast; constructor <;> intro h <;> linarith

lemma biconjugate_le (f : E → EReal) (x : E) : biconjugate f x ≤ f x := by
  refine iSup_le fun φ => ?_
  have h : ((φ x : ℝ) : EReal) - f x ≤ conjugate f φ := le_iSup (fun x => ((φ x : ℝ) : EReal) - f x) x
  refine (EReal.sub_le_sub le_rfl h).trans ?_
  induction f x with
  | bot => simp
  | top => simp
  | coe y => norm_cast; linarith

/-- An affine minorant of `f` is a minorant of the biconjugate. -/
lemma le_biconjugate {f : E → EReal} {φ : StrongDual ℝ E} {c : ℝ}
    (h : ∀ x, ((φ x - c : ℝ) : EReal) ≤ f x) (x : E) : ((φ x - c : ℝ) : EReal) ≤ biconjugate f x := by
  refine le_trans ?_ (le_iSup (fun φ : StrongDual ℝ E => ((φ x : ℝ) : EReal) - conjugate f φ) φ)
  rw [EReal.coe_sub]
  exact EReal.sub_le_sub le_rfl ((conjugate_le_iff f φ c).2 h)

lemma lowerSemicontinuous_biconjugate (f : E → EReal) : LowerSemicontinuous (biconjugate f) := by
  refine lowerSemicontinuous_iSup fun φ => Continuous.lowerSemicontinuous ?_
  induction conjugate f φ with
  | bot => simpa using continuous_const
  | top => simpa using continuous_const
  | coe c =>
    simp only [← EReal.coe_sub]
    exact continuous_coe_real_ereal.comp (φ.continuous.sub continuous_const)

lemma convex_epigraph_biconjugate (f : E → EReal) : Convex ℝ (epigraph (biconjugate f)) := by
  have : epigraph (biconjugate f) = ⋂ φ : StrongDual ℝ E, {p | ((φ p.1 : ℝ) : EReal) - conjugate f φ ≤ p.2} := by
    ext p; simp [epigraph, biconjugate]
  rw [this]
  refine convex_iInter fun φ => ?_
  induction conjugate f φ with
  | bot => simp [convex_empty]
  | top => simp [convex_univ]
  | coe c =>
    intro p hp q hq s t hs ht hst
    simp only [mem_setOf_eq] at hp hq ⊢
    norm_cast at hp hq ⊢
    simp only [Prod.fst_add, Prod.smul_fst, Prod.snd_add, Prod.smul_snd, map_add, map_smul, smul_eq_mul]
    have h1 : c = s * c + t * c := by rw [← add_mul, hst, one_mul]
    nlinarith [mul_le_mul_of_nonneg_left hp hs, mul_le_mul_of_nonneg_left hq ht]

variable [IsTopologicalAddGroup E] [ContinuousSMul ℝ E] [LocallyConvexSpace ℝ E]

/-- Separation of a point below the graph from the epigraph. -/
lemma exists_separation {f : E → EReal} (hc : Convex ℝ (epigraph f)) (hl : LowerSemicontinuous f)
    (hne : ∃ x, f x ≠ ⊤) {x₀ : E} {a : ℝ} (ha : (a : EReal) < f x₀) :
    ∃ (u : StrongDual ℝ E) (β s : ℝ), 0 ≤ β ∧ u x₀ + β * a < s ∧
      ∀ x (r : ℝ), f x ≤ r → s < u x + β * r := by
  have hcl : IsClosed (epigraph f) :=
    (lowerSemicontinuous_iff_isClosed_epigraph.1 hl).preimage
      (continuous_id.prodMap continuous_coe_real_ereal)
  obtain ⟨L, s, h1, h2⟩ := geometric_hahn_banach_point_closed hc hcl
    (show (x₀, a) ∉ epigraph f from not_le.2 ha)
  have hL : ∀ x (r : ℝ), L (x, r) = L.comp (ContinuousLinearMap.inl ℝ E ℝ) x + L (0, 1) * r := by
    intro x r
    have : ((x, r) : E × ℝ) = (x, 0) + r • (0, 1) := by simp
    rw [this, map_add, map_smul, smul_eq_mul, mul_comm]; rfl
  refine ⟨L.comp (ContinuousLinearMap.inl ℝ E ℝ), L (0, 1), s, ?_, by rw [← hL]; exact h1,
    fun x r hr => by rw [← hL]; exact h2 (x, r) hr⟩
  by_contra hneg
  push Not at hneg
  obtain ⟨x, hx⟩ := hne
  obtain ⟨r, hr⟩ : ∃ r : ℝ, f x ≤ r := by
    induction h : f x with
    | bot => exact ⟨0, bot_le⟩
    | top => exact absurd h hx
    | coe y => exact ⟨y, le_rfl⟩
  set u := L.comp (ContinuousLinearMap.inl ℝ E ℝ)
  have h3 := h2 (x, max r ((s - u x) / L (0, 1)))
    (hr.trans (EReal.coe_le_coe_iff.2 (le_max_left _ _)))
  rw [hL] at h3
  have h4 := mul_le_mul_of_nonpos_left (le_max_right r ((s - u x) / L (0, 1))) hneg.le
  rw [mul_div_cancel₀ _ hneg.ne] at h4
  linarith

/-- A proper convex lower semicontinuous function is the supremum of its affine minorants. -/
lemma exists_affine_minorant {f : E → EReal} (hp : IsProper f) (hc : Convex ℝ (epigraph f))
    (hl : LowerSemicontinuous f) {x₀ : E} {a : ℝ} (ha : (a : EReal) < f x₀) :
    ∃ (φ : StrongDual ℝ E) (c : ℝ), (∀ x, ((φ x - c : ℝ) : EReal) ≤ f x) ∧ a < φ x₀ - c := by
  -- the case of a separating functional that is not vertical
  have key : ∀ (x₀ : E) (a : ℝ) (u : StrongDual ℝ E) (β s : ℝ), 0 < β → u x₀ + β * a < s →
      (∀ x (r : ℝ), f x ≤ r → s < u x + β * r) →
      ∃ (φ : StrongDual ℝ E) (c : ℝ), (∀ x, ((φ x - c : ℝ) : EReal) ≤ f x) ∧ a < φ x₀ - c := by
    intro x₀ a u β s hβ h1 h2
    refine ⟨-(β⁻¹ • u), -(β⁻¹ * s), fun x => ?_, ?_⟩
    · induction h : f x with
      | bot => exact absurd h (hp.1 x)
      | top => exact le_top
      | coe y =>
        have := h2 x y h.le
        rw [EReal.coe_le_coe_iff]
        simp only [neg_apply, smul_apply, smul_eq_mul]
        have h3 : β⁻¹ * s < β⁻¹ * (u x + β * y) := mul_lt_mul_of_pos_left this (inv_pos.2 hβ)
        rw [mul_add, inv_mul_cancel_left₀ hβ.ne'] at h3
        linarith
    · have h3 : β⁻¹ * (u x₀ + β * a) < β⁻¹ * s := mul_lt_mul_of_pos_left h1 (inv_pos.2 hβ)
      rw [mul_add, inv_mul_cancel_left₀ hβ.ne'] at h3
      simp only [neg_apply, smul_apply, smul_eq_mul]
      linarith
  obtain ⟨u, β, s, hβ, h1, h2⟩ := exists_separation hc hl hp.2 ha
  rcases hβ.lt_or_eq with hβ | rfl
  · exact key x₀ a u β s hβ h1 h2
  -- vertical hyperplane: first find any affine minorant, then tilt it
  obtain ⟨x₁, hx₁⟩ := hp.2
  obtain ⟨y₁, hy₁⟩ : ∃ y : ℝ, f x₁ = y := by
    induction h : f x₁ with
    | bot => exact absurd h (hp.1 x₁)
    | top => exact absurd h hx₁
    | coe y => exact ⟨y, rfl⟩
  obtain ⟨v, γ, t, hγ, h3, h4⟩ := exists_separation hc hl hp.2 (x₀ := x₁) (a := y₁ - 1) (by
    rw [hy₁, EReal.coe_lt_coe_iff]; linarith)
  have hγ : 0 < γ := by
    refine hγ.lt_of_ne fun h0 => ?_
    have := h4 x₁ y₁ hy₁.le
    rw [← h0] at h3 this
    linarith
  obtain ⟨ψ, d, hψ, -⟩ := key x₁ (y₁ - 1) v γ t hγ h3 h4
  simp only [zero_mul, add_zero] at h1 h2
  obtain ⟨n, hn⟩ := exists_nat_gt ((a - (ψ x₀ - d)) / (s - u x₀))
  rw [div_lt_iff₀ (by linarith)] at hn
  refine ⟨ψ - (n : ℝ) • u, d - n * s, fun x => ?_, ?_⟩
  · induction h : f x with
    | bot => exact absurd h (hp.1 x)
    | top => exact le_top
    | coe y =>
      have h5 := h2 x y h.le
      have h6 := hψ x
      rw [h, EReal.coe_le_coe_iff] at h6
      rw [EReal.coe_le_coe_iff]
      simp only [sub_apply, smul_apply, smul_eq_mul]
      nlinarith [mul_nonneg n.cast_nonneg (sub_nonneg.2 h5.le)]
  · simp only [sub_apply, smul_apply, smul_eq_mul]
    linarith

/-- The biconjugate of a proper convex lower semicontinuous function is the function itself. -/
theorem biconjugate_eq {f : E → EReal} (hp : IsProper f) (hc : Convex ℝ (epigraph f))
    (hl : LowerSemicontinuous f) : biconjugate f = f := by
  funext x
  refine le_antisymm (biconjugate_le f x) (le_of_forall_lt fun b hb => ?_)
  obtain ⟨a, hba, ha⟩ := EReal.lt_iff_exists_real_btwn.1 hb
  obtain ⟨φ, c, h1, h2⟩ := exists_affine_minorant hp hc hl ha
  exact hba.trans ((EReal.coe_lt_coe_iff.2 h2).trans_le (le_biconjugate h1 x))

/-- Q5443005, **Fenchel–Moreau theorem**: let `E` be a real locally convex space and `f` a function on `E`
with values in `[-∞, ∞]`. Then `f` equals its biconjugate `f**` if and only if `f` is proper, convex and
lower semicontinuous, or `f` is identically `+∞`, or `f` is identically `-∞`. -/
theorem fenchel_moreau (f : E → EReal) :
    biconjugate f = f ↔
      (IsProper f ∧ Convex ℝ (epigraph f) ∧ LowerSemicontinuous f) ∨ f = ⊤ ∨ f = ⊥ := by
  constructor
  · intro h
    by_cases htop : f = ⊤
    · exact .inr (.inl htop)
    by_cases hbot : ∃ x, f x = ⊥
    · obtain ⟨x, hx⟩ := hbot
      have h1 : ∀ φ : StrongDual ℝ E, conjugate f φ = ⊤ := fun φ =>
        top_le_iff.1 (le_iSup_of_le x (by simp [hx]))
      refine .inr (.inr ?_)
      rw [← h]
      funext y
      simp [biconjugate, h1]
    · push Not at hbot
      have hne : ∃ x, f x ≠ ⊤ := by
        by_contra hall
        push Not at hall
        exact htop (funext hall)
      refine .inl ⟨⟨hbot, hne⟩, ?_, ?_⟩
      · rw [← h]; exact convex_epigraph_biconjugate f
      · rw [← h]; exact lowerSemicontinuous_biconjugate f
  · rintro (⟨hp, hc, hl⟩ | rfl | rfl)
    · exact biconjugate_eq hp hc hl
    · funext x
      have h1 : conjugate (⊤ : E → EReal) 0 = ⊥ := by simp [conjugate]
      exact top_le_iff.1 (le_iSup_of_le 0 (by simp [h1]))
    · funext x
      exact le_bot_iff.1 (biconjugate_le _ x)

end Thousand.FenchelMoreau
