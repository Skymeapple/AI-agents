import Mathlib.Geometry.Euclidean.Sphere.Tangent
import Mathlib.Geometry.Euclidean.Sphere.Ptolemy
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Tactic

/-! # Tangent circles: the theorems of Monge, Casey and Descartes -/

namespace Thousand.TangentCircles

open EuclideanGeometry Module

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

local notation "⟪" x ", " y "⟫" => inner ℝ x y

/-- Three vectors of a plane have Gram determinant 0. -/
theorem gram3 [hd : Fact (finrank ℝ V = 2)] (u v w : V) :
    ⟪u, u⟫ * (⟪v, v⟫ * ⟪w, w⟫ - ⟪v, w⟫ ^ 2) - ⟪u, v⟫ * (⟪u, v⟫ * ⟪w, w⟫ - ⟪v, w⟫ * ⟪u, w⟫) +
      ⟪u, w⟫ * (⟪u, v⟫ * ⟪v, w⟫ - ⟪v, v⟫ * ⟪u, w⟫) = 0 := by
  have : FiniteDimensional ℝ V := .of_finrank_pos (by rw [hd.out]; norm_num)
  let e := ((stdOrthonormalBasis ℝ V).reindex (finCongr hd.out)).repr
  simp only [← e.inner_map_map]
  simp only [PiLp.inner_apply, Fin.sum_univ_two, RCLike.inner_apply, conj_trivial]
  ring

/-- The radii of two circles to the points of contact of a common external tangent are parallel, in the same
direction. -/
theorem ext_tangent {s₁ s₂ : Sphere P} {ℓ : AffineSubspace ℝ P} {p₁ p₂ : P} (h₁ : 0 < s₁.radius) (h₂ : 0 < s₂.radius)
    (hℓ : ℓ ∈ s₁.commonExtTangents s₂) (t₁ : s₁.IsTangentAt p₁ ℓ) (t₂ : s₂.IsTangentAt p₂ ℓ) :
    s₁.radius • (p₂ -ᵥ s₂.center) = s₂.radius • (p₁ -ᵥ s₁.center) := by
  obtain ⟨⟨⟨q₁, hq₁, e₁⟩, ⟨q₂, hq₂, e₂⟩⟩, hext⟩ := hℓ
  have t₁' : s₁.IsTangentAt q₁ ℓ := by rw [← e₁]; exact Sphere.isTangentAt_orthRadius_iff_mem.2 hq₁
  have t₂' : s₂.IsTangentAt q₂ ℓ := by rw [← e₂]; exact Sphere.isTangentAt_orthRadius_iff_mem.2 hq₂
  obtain rfl := t₁.eq_of_isTangentAt t₁'
  obtain rfl := t₂.eq_of_isTangentAt t₂'
  have n₁ : ‖p₁ -ᵥ s₁.center‖ = s₁.radius := by rw [← dist_eq_norm_vsub]; exact hq₁
  have n₂ : ‖p₂ -ᵥ s₂.center‖ = s₂.radius := by rw [← dist_eq_norm_vsub]; exact hq₂
  have hdir : (Submodule.span ℝ {p₁ -ᵥ s₁.center})ᗮ = (Submodule.span ℝ {p₂ -ᵥ s₂.center})ᗮ := by
    rw [← Sphere.direction_orthRadius, ← Sphere.direction_orthRadius, e₁, e₂]
  rw [Submodule.orthogonalComplement_eq_orthogonalComplement] at hdir
  have hmem : p₂ -ᵥ s₂.center ∈ Submodule.span ℝ {p₁ -ᵥ s₁.center} := by
    rw [hdir]; exact Submodule.mem_span_singleton_self _
  obtain ⟨μ, hμ⟩ := Submodule.mem_span_singleton.1 hmem
  have hμ' : |μ| * s₁.radius = s₂.radius := by rw [← n₁, ← n₂, ← hμ, norm_smul, Real.norm_eq_abs]
  have hop : ⟪p₁ -ᵥ s₁.center, p₂ -ᵥ p₁⟫ = 0 := t₁.inner_right_eq_zero_of_mem t₂.mem_space
  rcases le_or_gt 0 μ with h0 | h0
  · rw [abs_of_nonneg h0] at hμ'
    rw [← hμ, ← hμ', smul_smul, mul_comm]
  · exfalso
    rw [abs_of_neg h0] at hμ'
    have hc : s₁.center ≠ s₂.center := by
      intro hc
      have e : p₂ -ᵥ p₁ = (μ - 1) • (p₁ -ᵥ s₁.center) := by
        rw [← vsub_sub_vsub_cancel_right p₂ p₁ s₁.center]; nth_rw 1 [hc]; rw [← hμ]; module
      rw [e, inner_smul_right, real_inner_self_eq_norm_sq, n₁] at hop
      have : 0 < s₁.radius ^ 2 := by positivity
      nlinarith
    set t := s₁.radius / (s₁.radius + s₂.radius) with ht
    have ht0 : 0 < t := by positivity
    have ht1 : t < 1 := by rw [ht, div_lt_one (by positivity)]; linarith
    refine hext (AffineMap.lineMap s₁.center s₂.center t) ?_ (sbtw_lineMap_iff.2 ⟨hc, ht0, ht1⟩)
    rw [← e₁, Sphere.mem_orthRadius_iff_inner_right]
    have e : (AffineMap.lineMap s₁.center s₂.center t : P) -ᵥ p₁ =
        (t - 1 - t * μ) • (p₁ -ᵥ s₁.center) + t • (p₂ -ᵥ p₁) := by
      rw [AffineMap.lineMap_apply, vadd_vsub_assoc, ← vsub_add_vsub_cancel s₂.center p₂ s₁.center,
        ← vsub_add_vsub_cancel p₂ p₁ s₁.center, ← neg_vsub_eq_vsub_rev p₂ s₂.center, ← hμ,
        ← neg_vsub_eq_vsub_rev p₁ s₁.center]
      module
    rw [e, inner_add_right, inner_smul_right, inner_smul_right, hop, mul_zero, add_zero]
    have : t - 1 - t * μ = 0 := by rw [ht]; field_simp; linarith
    rw [this, zero_mul]

/-- Length of a common external tangent: `t` is the distance between the points of contact. -/
def IsExtTangentLength (s₁ s₂ : Sphere P) (t : ℝ) : Prop :=
  ∃ ℓ ∈ s₁.commonExtTangents s₂, ∃ p₁ p₂, s₁.IsTangentAt p₁ ℓ ∧ s₂.IsTangentAt p₂ ℓ ∧ t = dist p₁ p₂

theorem IsExtTangentLength.sq {s₁ s₂ : Sphere P} {t : ℝ} (h₁ : 0 < s₁.radius) (h₂ : 0 < s₂.radius)
    (h : IsExtTangentLength s₁ s₂ t) :
    0 ≤ t ∧ t ^ 2 = dist s₁.center s₂.center ^ 2 - (s₁.radius - s₂.radius) ^ 2 := by
  obtain ⟨ℓ, hℓ, p₁, p₂, t₁, t₂, rfl⟩ := h
  refine ⟨dist_nonneg, ?_⟩
  have h3 := ext_tangent h₁ h₂ hℓ t₁ t₂
  have hop : ⟪p₁ -ᵥ s₁.center, p₂ -ᵥ p₁⟫ = 0 := t₁.inner_right_eq_zero_of_mem t₂.mem_space
  have n₁ : ‖p₁ -ᵥ s₁.center‖ = s₁.radius := by rw [← dist_eq_norm_vsub]; exact t₁.mem_sphere
  have h4 : p₂ -ᵥ s₂.center = (s₂.radius / s₁.radius) • (p₁ -ᵥ s₁.center) := by
    rw [div_eq_inv_mul, ← smul_smul, ← h3, smul_smul, inv_mul_cancel₀ h₁.ne', one_smul]
  have e : s₂.center -ᵥ s₁.center = ((s₁.radius - s₂.radius) / s₁.radius) • (p₁ -ᵥ s₁.center) + (p₂ -ᵥ p₁) := by
    have e1 : s₂.center -ᵥ s₁.center = (p₂ -ᵥ p₁) + (p₁ -ᵥ s₁.center) - (p₂ -ᵥ s₂.center) := by
      rw [vsub_add_vsub_cancel, vsub_sub_vsub_cancel_left]
    rw [e1, h4, sub_div, div_self h₁.ne']; module
  rw [dist_comm s₁.center, dist_eq_norm_vsub V s₂.center, e, norm_add_sq_real, inner_smul_left, hop, norm_smul, n₁,
    dist_comm p₁, dist_eq_norm_vsub V p₂]
  simp only [Real.norm_eq_abs, mul_pow, sq_abs]
  field_simp
  simp

/-- The intersection point of two common external tangents is the external centre of similitude. -/
theorem similitude [Fact (finrank ℝ V = 2)] {s₁ s₂ : Sphere P} (h₁ : 0 < s₁.radius) (h₂ : 0 < s₂.radius)
    {ℓ ℓ' : AffineSubspace ℝ P} (hℓ : ℓ ∈ s₁.commonExtTangents s₂) (hℓ' : ℓ' ∈ s₁.commonExtTangents s₂) (hne : ℓ ≠ ℓ')
    {X : P} (hX : X ∈ ℓ) (hX' : X ∈ ℓ') :
    s₂.radius • (s₁.center -ᵥ X) = s₁.radius • (s₂.center -ᵥ X) := by
  have key : ∀ m ∈ s₁.commonExtTangents s₂, X ∈ m → ∃ a : V, a ≠ 0 ∧ (∀ x, x ∈ m ↔ ⟪a, x -ᵥ X⟫ = 0) ∧
      ⟪a, s₂.radius • (s₁.center -ᵥ X) - s₁.radius • (s₂.center -ᵥ X)⟫ = 0 := by
    intro m hm hXm
    obtain ⟨⟨⟨p₁, hp₁, e₁⟩, ⟨p₂, hp₂, e₂⟩⟩, -⟩ := id hm
    have t₁ : s₁.IsTangentAt p₁ m := by rw [← e₁]; exact Sphere.isTangentAt_orthRadius_iff_mem.2 hp₁
    have t₂ : s₂.IsTangentAt p₂ m := by rw [← e₂]; exact Sphere.isTangentAt_orthRadius_iff_mem.2 hp₂
    have h3 := ext_tangent h₁ h₂ hm t₁ t₂
    have i1 := t₁.inner_right_eq_zero_of_mem hXm
    have i2 := t₁.inner_right_eq_zero_of_mem t₂.mem_space
    refine ⟨p₁ -ᵥ s₁.center, ?_, ?_, ?_⟩
    · intro h
      have n₁ : ‖p₁ -ᵥ s₁.center‖ = s₁.radius := by rw [← dist_eq_norm_vsub]; exact hp₁
      rw [h, norm_zero] at n₁; linarith
    · intro x
      rw [← e₁, Sphere.mem_orthRadius_iff_inner_right, ← vsub_sub_vsub_cancel_right x X p₁, inner_sub_right, i1, sub_zero]
    · have : s₂.radius • (s₁.center -ᵥ X) - s₁.radius • (s₂.center -ᵥ X) =
          (s₁.radius - s₂.radius) • (X -ᵥ p₁) - s₁.radius • (p₂ -ᵥ p₁) := by
        have q1 : s₁.center -ᵥ X = -(p₁ -ᵥ s₁.center) - (X -ᵥ p₁) := by
          rw [neg_vsub_eq_vsub_rev, ← vsub_sub_vsub_cancel_right s₁.center X p₁]
        have q2 : s₂.center -ᵥ X = -(p₂ -ᵥ s₂.center) + (p₂ -ᵥ p₁) - (X -ᵥ p₁) := by
          rw [neg_vsub_eq_vsub_rev, vsub_add_vsub_cancel, vsub_sub_vsub_cancel_right]
        rw [q1, q2]
        linear_combination (norm := module) h3
      rw [this, inner_sub_right, inner_smul_right, inner_smul_right, i1, i2]; ring
  obtain ⟨a, ha0, ha, haw⟩ := key ℓ hℓ hX
  obtain ⟨b, hb0, hb, hbw⟩ := key ℓ' hℓ' hX'
  set w := s₂.radius • (s₁.center -ᵥ X) - s₁.radius • (s₂.center -ᵥ X) with hw
  rw [← sub_eq_zero, ← hw]
  by_contra hw0
  have hg := gram3 w a b
  rw [real_inner_comm a w, real_inner_comm b w, haw, hbw] at hg
  have hww : ⟪w, w⟫ ≠ 0 := by rwa [Ne, inner_self_eq_zero]
  have hg' : ⟪a, a⟫ * ⟪b, b⟫ - ⟪a, b⟫ ^ 2 = 0 := by
    have : ⟪w, w⟫ * (⟪a, a⟫ * ⟪b, b⟫ - ⟪a, b⟫ ^ 2) = 0 := by linear_combination hg
    exact (mul_eq_zero.1 this).resolve_left hww
  have hab : ⟪a, a⟫ • b = ⟪a, b⟫ • a := by
    rw [← sub_eq_zero, ← inner_self_eq_zero (𝕜 := ℝ)]
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, RCLike.conj_to_real,
      real_inner_comm a b]
    linear_combination ⟪a, a⟫ * hg'
  have haa : ⟪a, a⟫ ≠ 0 := by rwa [Ne, inner_self_eq_zero]
  have hab0 : ⟪a, b⟫ ≠ 0 := by
    intro h; rw [h, zero_smul, smul_eq_zero] at hab; exact hab.elim haa hb0
  apply hne
  ext x
  rw [ha, hb]
  have : ⟪a, a⟫ * ⟪b, x -ᵥ X⟫ = ⟪a, b⟫ * ⟪a, x -ᵥ X⟫ := by
    have := congrArg (fun v => ⟪v, x -ᵥ X⟫) hab
    simpa [inner_smul_left] using this
  constructor
  · intro h; rw [h, mul_zero] at this; exact (mul_eq_zero.1 this).resolve_left haa
  · intro h; rw [h, mul_zero] at this; exact (mul_eq_zero.1 this.symm).resolve_left hab0

/-- Q2981012, **Monge's theorem**: for three different circles in a plane, let `X₁₂`, `X₂₃`, `X₃₁` be the intersection
points of the two common external tangents of each pair. Then the three points are collinear. -/
theorem monge [Fact (finrank ℝ V = 2)] {s₁ s₂ s₃ : Sphere P} (h₁ : 0 < s₁.radius) (h₂ : 0 < s₂.radius)
    (h₃ : 0 < s₃.radius) (h₁₂ : s₁ ≠ s₂) (h₂₃ : s₂ ≠ s₃) (h₃₁ : s₃ ≠ s₁)
    {ℓ₁₂ ℓ₁₂' ℓ₂₃ ℓ₂₃' ℓ₃₁ ℓ₃₁' : AffineSubspace ℝ P} {X₁₂ X₂₃ X₃₁ : P}
    (a : ℓ₁₂ ∈ s₁.commonExtTangents s₂) (a' : ℓ₁₂' ∈ s₁.commonExtTangents s₂) (ha : ℓ₁₂ ≠ ℓ₁₂')
    (b : ℓ₂₃ ∈ s₂.commonExtTangents s₃) (b' : ℓ₂₃' ∈ s₂.commonExtTangents s₃) (hb : ℓ₂₃ ≠ ℓ₂₃')
    (c : ℓ₃₁ ∈ s₃.commonExtTangents s₁) (c' : ℓ₃₁' ∈ s₃.commonExtTangents s₁) (hc : ℓ₃₁ ≠ ℓ₃₁')
    (hX : X₁₂ ∈ ℓ₁₂) (hX' : X₁₂ ∈ ℓ₁₂') (hY : X₂₃ ∈ ℓ₂₃) (hY' : X₂₃ ∈ ℓ₂₃') (hZ : X₃₁ ∈ ℓ₃₁) (hZ' : X₃₁ ∈ ℓ₃₁') :
    Collinear ℝ {X₁₂, X₂₃, X₃₁} := by
  have rne : ∀ {s t : Sphere P} {X : P}, 0 < s.radius → s ≠ t →
      t.radius • (s.center -ᵥ X) = s.radius • (t.center -ᵥ X) → s.radius ≠ t.radius := by
    intro s t X hs hst h hr
    rw [← hr] at h
    exact hst (Sphere.ext (vsub_left_cancel (smul_right_injective V hs.ne' h)) hr)
  have x := similitude h₁ h₂ a a' ha hX hX'
  have y := similitude h₂ h₃ b b' hb hY hY'
  have z := similitude h₃ h₁ c c' hc hZ hZ'
  have rx := rne h₁ h₁₂ x
  have ry := rne h₂ h₂₃ y
  have rz := rne h₃ h₃₁ z
  set p := s₁.radius
  set q := s₂.radius
  set r := s₃.radius
  rw [collinear_iff_of_mem (p₀ := X₁₂) (by simp)]
  have rel : (p * (q - r)) • (X₂₃ -ᵥ X₁₂) + (q * (r - p)) • (X₃₁ -ᵥ X₁₂) = 0 := by
    have v : ∀ A B C : P, A -ᵥ B = (A -ᵥ C) - (B -ᵥ C) := fun A B C => (vsub_sub_vsub_cancel_right A B C).symm
    rw [v s₂.center X₂₃ X₁₂, v s₃.center X₂₃ X₁₂] at y
    rw [v s₃.center X₃₁ X₁₂, v s₁.center X₃₁ X₁₂] at z
    linear_combination (norm := module) r • x + p • y + q • z
  have hq : q * (r - p) ≠ 0 := mul_ne_zero h₂.ne' (sub_ne_zero.2 rz)
  refine ⟨X₂₃ -ᵥ X₁₂, ?_⟩
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, forall_eq_or_imp, forall_eq]
  refine ⟨⟨0, by simp⟩, ⟨1, by simp⟩, ⟨-(p * (q - r)) / (q * (r - p)), ?_⟩⟩
  rw [eq_vadd_iff_vsub_eq]
  apply smul_right_injective V hq
  simp only [smul_smul]
  rw [mul_div_cancel₀ _ hq, neg_smul]
  exact eq_neg_of_add_eq_zero_right rel

/-! ### Casey's theorem -/

theorem int_tangent {S s : Sphere P} {K : P} (hr : s.radius < S.radius) (hr0 : 0 < s.radius)
    (h : s.IsIntTangentAt S K) :
    s.center -ᵥ S.center = ((S.radius - s.radius) / S.radius) • (K -ᵥ S.center) ∧ ‖K -ᵥ S.center‖ = S.radius := by
  have hn : ‖K -ᵥ S.center‖ = S.radius := by rw [← dist_eq_norm_vsub]; exact h.mem_right
  refine ⟨?_, hn⟩
  obtain ⟨t, ⟨t0, t1⟩, ht⟩ := h.wbtw
  have h1 : dist K s.center = s.radius := h.mem_left
  have h2 : s.center -ᵥ S.center = t • (K -ᵥ S.center) := by rw [← ht, AffineMap.lineMap_vsub_left]
  rw [dist_eq_norm_vsub V, ← vsub_sub_vsub_cancel_right K s.center S.center, h2,
    show (K -ᵥ S.center) - t • (K -ᵥ S.center) = (1 - t) • (K -ᵥ S.center) by module, norm_smul, hn,
    Real.norm_of_nonneg (by linarith)] at h1
  rw [h2]; congr 1
  have : S.radius ≠ 0 := by linarith
  field_simp; linarith

/-- Length of the common external tangent of two circles inside a circle. -/
theorem casey_length {S s₁ s₂ : Sphere P} {K₁ K₂ : P} {t : ℝ} (h₁ : 0 < s₁.radius) (h₂ : 0 < s₂.radius)
    (h₁' : s₁.radius < S.radius) (h₂' : s₂.radius < S.radius)
    (k₁ : s₁.IsIntTangentAt S K₁) (k₂ : s₂.IsIntTangentAt S K₂) (ht : IsExtTangentLength s₁ s₂ t) :
    t = √((S.radius - s₁.radius) / S.radius) * √((S.radius - s₂.radius) / S.radius) * dist K₁ K₂ := by
  obtain ⟨t0, ht⟩ := ht.sq h₁ h₂
  obtain ⟨e₁, n₁⟩ := int_tangent h₁' h₁ k₁
  obtain ⟨e₂, n₂⟩ := int_tangent h₂' h₂ k₂
  have hR : 0 < S.radius := by linarith
  have a₁ : 0 ≤ (S.radius - s₁.radius) / S.radius := div_nonneg (by linarith) hR.le
  have a₂ : 0 ≤ (S.radius - s₂.radius) / S.radius := div_nonneg (by linarith) hR.le
  refine (sq_eq_sq₀ t0 (by positivity)).1 ?_
  rw [mul_pow, mul_pow, Real.sq_sqrt a₁, Real.sq_sqrt a₂, ht, dist_eq_norm_vsub V, dist_eq_norm_vsub V K₁,
    ← vsub_sub_vsub_cancel_right s₁.center s₂.center S.center, ← vsub_sub_vsub_cancel_right K₁ K₂ S.center, e₁, e₂,
    norm_sub_sq_real, norm_sub_sq_real, inner_smul_left, inner_smul_right, norm_smul, norm_smul, n₁, n₂]
  simp only [Real.norm_eq_abs, mul_pow, sq_abs, RCLike.conj_to_real]
  field_simp
  ring

/-- Q1370316, **Casey's theorem**: let four circles lie inside a circle `S` and touch it from inside at the points
`K₁, K₂, K₃, K₄`, in this cyclic order (the chords `K₁ K₃` and `K₂ K₄` meet in a point `p` inside). If `tᵢⱼ` is the
length of a common external tangent of the circles `i` and `j`, then `t₁₂ t₃₄ + t₂₃ t₁₄ = t₁₃ t₂₄`. -/
theorem casey {S s₁ s₂ s₃ s₄ : Sphere P} {K₁ K₂ K₃ K₄ p : P} {t₁₂ t₂₃ t₃₄ t₁₄ t₁₃ t₂₄ : ℝ}
    (h₁ : 0 < s₁.radius) (h₂ : 0 < s₂.radius) (h₃ : 0 < s₃.radius) (h₄ : 0 < s₄.radius)
    (h₁' : s₁.radius < S.radius) (h₂' : s₂.radius < S.radius) (h₃' : s₃.radius < S.radius)
    (h₄' : s₄.radius < S.radius)
    (k₁ : s₁.IsIntTangentAt S K₁) (k₂ : s₂.IsIntTangentAt S K₂) (k₃ : s₃.IsIntTangentAt S K₃)
    (k₄ : s₄.IsIntTangentAt S K₄) (hp : ∠ K₁ p K₃ = Real.pi) (hp' : ∠ K₂ p K₄ = Real.pi)
    (e₁₂ : IsExtTangentLength s₁ s₂ t₁₂) (e₂₃ : IsExtTangentLength s₂ s₃ t₂₃) (e₃₄ : IsExtTangentLength s₃ s₄ t₃₄)
    (e₁₄ : IsExtTangentLength s₁ s₄ t₁₄) (e₁₃ : IsExtTangentLength s₁ s₃ t₁₃) (e₂₄ : IsExtTangentLength s₂ s₄ t₂₄) :
    t₁₂ * t₃₄ + t₂₃ * t₁₄ = t₁₃ * t₂₄ := by
  have hc : Cospherical ({K₁, K₂, K₃, K₄} : Set P) := by
    refine ⟨S.center, S.radius, ?_⟩
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff, forall_eq_or_imp, forall_eq]
    exact ⟨k₁.mem_right, k₂.mem_right, k₃.mem_right, k₄.mem_right⟩
  have := mul_dist_add_mul_dist_eq_mul_dist_of_cospherical hc hp hp'
  rw [casey_length h₁ h₂ h₁' h₂' k₁ k₂ e₁₂, casey_length h₂ h₃ h₂' h₃' k₂ k₃ e₂₃, casey_length h₃ h₄ h₃' h₄' k₃ k₄ e₃₄,
    casey_length h₁ h₄ h₁' h₄' k₁ k₄ e₁₄, casey_length h₁ h₃ h₁' h₃' k₁ k₃ e₁₃, casey_length h₂ h₄ h₂' h₄' k₂ k₄ e₂₄,
    ← sub_eq_zero]
  rw [← sub_eq_zero, dist_comm K₄ K₁] at this
  linear_combination √((S.radius - s₁.radius) / S.radius) * √((S.radius - s₂.radius) / S.radius) *
    √((S.radius - s₃.radius) / S.radius) * √((S.radius - s₄.radius) / S.radius) * this

/-! ### Descartes's theorem -/

/-- The algebraic form: four points of a plane with distances `|ρᵢ + ρⱼ|` (`ρᵢ` the radius with a sign). -/
theorem descartes_signed [Fact (finrank ℝ V = 2)] {z : Fin 4 → P} {ρ : Fin 4 → ℝ} (h0 : ∀ i, ρ i ≠ 0)
    (h : ∀ i j, i ≠ j → dist (z i) (z j) ^ 2 = (ρ i + ρ j) ^ 2) :
    (∑ i, 1 / ρ i) ^ 2 = 2 * ∑ i, (1 / ρ i) ^ 2 := by
  have hg := gram3 (z 1 -ᵥ z 0) (z 2 -ᵥ z 0) (z 3 -ᵥ z 0)
  have hi : ∀ i j, i ≠ j → i ≠ 0 → j ≠ 0 → ⟪z i -ᵥ z 0, z j -ᵥ z 0⟫ =
      ((ρ 0 + ρ i) ^ 2 + (ρ 0 + ρ j) ^ 2 - (ρ i + ρ j) ^ 2) / 2 := by
    intro i j hij hi hj
    rw [← h 0 i hi.symm, ← h 0 j hj.symm, ← h i j hij, dist_comm (z 0), dist_comm (z 0), dist_eq_norm_vsub V,
      dist_eq_norm_vsub V, dist_eq_norm_vsub V, ← vsub_sub_vsub_cancel_right (z i) (z j) (z 0), norm_sub_sq_real]
    ring
  have hs : ∀ i, i ≠ 0 → ⟪z i -ᵥ z 0, z i -ᵥ z 0⟫ = (ρ 0 + ρ i) ^ 2 := by
    intro i hi; rw [← h 0 i hi.symm, dist_comm, dist_eq_norm_vsub V, real_inner_self_eq_norm_sq]
  rw [hs 1 (by decide), hs 2 (by decide), hs 3 (by decide), hi 1 2 (by decide) (by decide) (by decide),
    hi 1 3 (by decide) (by decide) (by decide), hi 2 3 (by decide) (by decide) (by decide)] at hg
  simp only [Fin.sum_univ_four]
  have a0 := h0 0
  have a1 := h0 1
  have a2 := h0 2
  have a3 := h0 3
  field_simp
  linear_combination hg / 4

/-- Q1196538, **Descartes's theorem** for four circles of a plane, each two of which touch externally: the curvatures
`kᵢ = 1 / rᵢ` satisfy `(k₀ + k₁ + k₂ + k₃)² = 2 (k₀² + k₁² + k₂² + k₃²)`. -/
theorem descartes [Fact (finrank ℝ V = 2)] {S : Fin 4 → Sphere P} (hr : ∀ i, 0 < (S i).radius)
    (h : ∀ i j, i ≠ j → (S i).IsExtTangent (S j)) :
    (∑ i, 1 / (S i).radius) ^ 2 = 2 * ∑ i, (1 / (S i).radius) ^ 2 :=
  descartes_signed (z := fun i => (S i).center) (fun i => (hr i).ne') fun i j hij => by rw [(h i j hij).dist_center]

/-- Q1196538, **Descartes's theorem** when the circle `S 0` contains the other three circles and touches them from
outside (the other three touch each other externally): the curvature of `S 0` is counted negative. -/
theorem descartes_enclosing [Fact (finrank ℝ V = 2)] {S : Fin 4 → Sphere P} (hr : ∀ i, 0 < (S i).radius)
    (h₀ : ∀ i, i ≠ 0 → (S i).IsIntTangent (S 0)) (h : ∀ i j, i ≠ 0 → j ≠ 0 → i ≠ j → (S i).IsExtTangent (S j)) :
    (-1 / (S 0).radius + 1 / (S 1).radius + 1 / (S 2).radius + 1 / (S 3).radius) ^ 2 =
      2 * ((1 / (S 0).radius) ^ 2 + (1 / (S 1).radius) ^ 2 + (1 / (S 2).radius) ^ 2 + (1 / (S 3).radius) ^ 2) := by
  have := descartes_signed (z := fun i => (S i).center) (ρ := fun i => if i = 0 then -(S 0).radius else (S i).radius)
    (fun i => by
      split_ifs
      · exact neg_ne_zero.2 (hr 0).ne'
      · exact (hr i).ne')
    (fun i j hij => by
      split_ifs with h1 h2 h2
      · exact absurd (h1.trans h2.symm) hij
      · subst h1; rw [dist_comm, (h₀ j h2).dist_center]; ring
      · subst h2; rw [(h₀ i h1).dist_center]; ring
      · rw [(h i j h1 h2 hij).dist_center])
  simp only [Fin.sum_univ_four, if_true, show (1 : Fin 4) ≠ 0 by decide, show (2 : Fin 4) ≠ 0 by decide,
    show (3 : Fin 4) ≠ 0 by decide, if_false] at this
  rw [show (1 : ℝ) / -(S 0).radius = -1 / (S 0).radius by rw [div_neg, neg_div]] at this
  rw [this]; ring

/-- Q1196538, **Descartes's theorem** when one of the four circles is a line (curvature 0): three circles that touch each
other externally and a common external tangent `ℓ` of each two of them. -/
theorem descartes_line [Fact (finrank ℝ V = 2)] {S : Fin 3 → Sphere P} (hr : ∀ i, 0 < (S i).radius)
    (h : ∀ i j, i ≠ j → (S i).IsExtTangent (S j)) {ℓ : AffineSubspace ℝ P}
    (hℓ : ∀ i j, i ≠ j → ℓ ∈ (S i).commonExtTangents (S j)) :
    (∑ i, 1 / (S i).radius) ^ 2 = 2 * ∑ i, (1 / (S i).radius) ^ 2 := by
  have hT : ∀ i, ∃ p, (S i).IsTangentAt p ℓ := by
    intro i
    obtain ⟨j, hj⟩ := exists_ne i
    exact Sphere.isTangent_of_mem_tangentSet (hℓ i j hj.symm).1.1
  choose p hp using hT
  have hd : ∀ i j, i ≠ j → ‖p i -ᵥ p j‖ ^ 2 = 4 * (S i).radius * (S j).radius := by
    intro i j hij
    have := (IsExtTangentLength.sq (hr i) (hr j) ⟨ℓ, hℓ i j hij, _, _, hp i, hp j, rfl⟩).2
    rw [(h i j hij).dist_center, dist_eq_norm_vsub V] at this
    rw [this]; ring
  set a := p 0 -ᵥ (S 0).center with ha
  have ha0 : ⟪a, a⟫ ≠ 0 := by
    rw [real_inner_self_eq_norm_sq, ← dist_eq_norm_vsub, (hp 0).mem_sphere]; exact pow_ne_zero 2 (hr 0).ne'
  have ho : ∀ i, ⟪p i -ᵥ p 0, a⟫ = 0 := fun i => (hp 0).inner_left_eq_zero_of_mem (hp i).mem_space
  have hg := gram3 (p 1 -ᵥ p 0) (p 2 -ᵥ p 0) a
  rw [ho 1, ho 2] at hg
  have hg' : ⟪p 1 -ᵥ p 0, p 1 -ᵥ p 0⟫ * ⟪p 2 -ᵥ p 0, p 2 -ᵥ p 0⟫ - ⟪p 1 -ᵥ p 0, p 2 -ᵥ p 0⟫ ^ 2 = 0 := by
    have : ⟪a, a⟫ * (⟪p 1 -ᵥ p 0, p 1 -ᵥ p 0⟫ * ⟪p 2 -ᵥ p 0, p 2 -ᵥ p 0⟫ - ⟪p 1 -ᵥ p 0, p 2 -ᵥ p 0⟫ ^ 2) = 0 := by
      linear_combination hg
    exact (mul_eq_zero.1 this).resolve_left ha0
  have h12 := hd 1 2 (by decide)
  rw [← vsub_sub_vsub_cancel_right (p 1) (p 2) (p 0), norm_sub_sq_real, hd 1 0 (by decide), hd 2 0 (by decide)] at h12
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, hd 1 0 (by decide), hd 2 0 (by decide)] at hg'
  have h12' : ⟪p 1 -ᵥ p 0, p 2 -ᵥ p 0⟫ = 2 * (S 1).radius * (S 0).radius + 2 * (S 2).radius * (S 0).radius -
      2 * (S 1).radius * (S 2).radius := by linarith
  rw [h12'] at hg'
  simp only [Fin.sum_univ_three]
  have a0 := (hr 0).ne'
  have a1 := (hr 1).ne'
  have a2 := (hr 2).ne'
  field_simp
  linear_combination hg' / 4

end Thousand.TangentCircles
