import Thousand.Geometry2Tangent
import Mathlib.Analysis.Convex.Radon
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Convex.Caratheodory
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Coeff
import Mathlib.Analysis.Convex.StdSimplex

/-! # Sets of points: the theorems of Kirchberger and Erdős–Anning -/

namespace Thousand.PointSets

open Module Finset

section kirchberger

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- `f` and `c` separate `U` and `W` strictly: the hyperplane `f = c` has `U` on one side and `W` on the other side. -/
def StrictlySeparates (f : E →L[ℝ] ℝ) (c : ℝ) (U W : Set E) : Prop := (∀ x ∈ U, f x < c) ∧ ∀ x ∈ W, c < f x

/-- The convex hull of a compact set of a finite-dimensional space is compact (Carathéodory). -/
theorem compact_hull {U : Set E} (hU : IsCompact U) : IsCompact (convexHull ℝ U) := by
  have key : convexHull ℝ U = ⋃ n ∈ Finset.range (finrank ℝ E + 2),
      (fun q : (Fin n → ℝ) × (Fin n → E) => ∑ i, q.1 i • q.2 i) ''
        (stdSimplex ℝ (Fin n) ×ˢ Set.univ.pi fun _ => U) := by
    apply Set.Subset.antisymm
    · intro x hx
      obtain ⟨ι, hι, z, w, hz, hi, hw, hw1, hx⟩ := eq_pos_convex_span_of_mem_convexHull hx
      let e := Fintype.equivFin ι
      have hc := hi.card_le_finrank_succ
      have hc2 : finrank ℝ (vectorSpan ℝ (Set.range z)) ≤ finrank ℝ E := Submodule.finrank_le _
      simp only [Set.mem_iUnion]
      refine ⟨Fintype.card ι, Finset.mem_range.2 (by omega), (w ∘ e.symm, z ∘ e.symm), ⟨⟨fun i => (hw _).le, ?_⟩, ?_⟩, ?_⟩
      · rw [← hw1]; exact Equiv.sum_comp e.symm w
      · exact fun i _ => hz ⟨_, rfl⟩
      · rw [← hx]; exact Equiv.sum_comp e.symm (fun i => w i • z i)
    · refine Set.iUnion₂_subset fun n _ => ?_
      rintro _ ⟨⟨w, z⟩, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      exact (convex_convexHull ℝ U).sum_mem (fun i _ => h1 i) h2 fun i _ => subset_convexHull ℝ U (h3 i trivial)
  rw [key]
  refine (Finset.finite_toSet _).isCompact_biUnion fun n _ => ?_
  exact ((isCompact_stdSimplex ℝ (Fin n)).prod (isCompact_univ_pi fun _ => hU)).image (by fun_prop)

open Classical in
/-- The finite case, by Helly's theorem in the space of affine functions. -/
theorem finite_case {U W : Set E}
    (h : ∀ T : Finset E, ↑T ⊆ U ∪ W → #T ≤ finrank ℝ E + 2 → ∃ f c, StrictlySeparates f c (↑T ∩ U) (↑T ∩ W))
    (T : Finset E) (hT : ↑T ⊆ U ∪ W) : ∃ f c, StrictlySeparates f c (↑T ∩ U) (↑T ∩ W) := by
  let F : E → Set ((E →L[ℝ] ℝ) × ℝ) := fun p => {g | (p ∈ U → g.1 p < g.2) ∧ (p ∈ W → g.2 < g.1 p)}
  have hconv : ∀ p ∈ T, Convex ℝ (F p) := by
    rintro p - ⟨f, c⟩ hf ⟨g, d⟩ hg a b ha hb hab
    have pos : 0 < a ∨ 0 < b := by by_contra hcon; push Not at hcon; linarith
    refine ⟨fun hp => ?_, fun hp => ?_⟩
    · have h1 : f p < c := hf.1 hp
      have h2 : g p < d := hg.1 hp
      change a * f p + b * g p < a * c + b * d
      rcases pos with h | h
      · exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left h1 h) (mul_le_mul_of_nonneg_left h2.le hb)
      · exact add_lt_add_of_le_of_lt (mul_le_mul_of_nonneg_left h1.le ha) (mul_lt_mul_of_pos_left h2 h)
    · have h1 : c < f p := hf.2 hp
      have h2 : d < g p := hg.2 hp
      change a * c + b * d < a * f p + b * g p
      rcases pos with h | h
      · exact add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left h1 h) (mul_le_mul_of_nonneg_left h2.le hb)
      · exact add_lt_add_of_le_of_lt (mul_le_mul_of_nonneg_left h1.le ha) (mul_lt_mul_of_pos_left h2 h)
  have hdim : finrank ℝ ((E →L[ℝ] ℝ) × ℝ) = finrank ℝ E + 1 := by
    rw [finrank_prod, finrank_self, ← (LinearMap.toContinuousLinearMap (𝕜 := ℝ) (E := E) (F' := ℝ)).finrank_eq,
      finrank_linearMap, finrank_self, mul_one]
  obtain ⟨⟨f, c⟩, hfc⟩ := Convex.helly_theorem' (𝕜 := ℝ) hconv (by
    intro I hI hcard
    rw [hdim] at hcard
    obtain ⟨f, c, h1, h2⟩ := h I ((coe_subset.2 hI).trans hT) hcard
    refine ⟨(f, c), ?_⟩
    simp only [Set.mem_iInter]
    exact fun p hp => ⟨fun hU => h1 p ⟨hp, hU⟩, fun hW => h2 p ⟨hp, hW⟩⟩)
  simp only [Set.mem_iInter] at hfc
  exact ⟨f, c, fun x hx => (hfc x hx.1).1 hx.2, fun x hx => (hfc x hx.1).2 hx.2⟩

/-- Q31838822, **Kirchberger's theorem**: two compact sets `U`, `W` in a real space of dimension `d` can be strictly
separated by a hyperplane iff for every set `T` of at most `d + 2` points of `U ∪ W` the sets `T ∩ U` and `T ∩ W` can be
strictly separated by a hyperplane. -/
theorem kirchberger {U W : Set E} (hU : IsCompact U) (hW : IsCompact W) :
    (∃ f c, StrictlySeparates f c U W) ↔
      ∀ T : Finset E, ↑T ⊆ U ∪ W → #T ≤ finrank ℝ E + 2 → ∃ f c, StrictlySeparates f c (↑T ∩ U) (↑T ∩ W) := by
  classical
  constructor
  · rintro ⟨f, c, h1, h2⟩ T - -
    exact ⟨f, c, fun x hx => h1 x hx.2, fun x hx => h2 x hx.2⟩
  intro h
  have hdisj : Disjoint (convexHull ℝ U) (convexHull ℝ W) := by
    rw [Set.disjoint_left]
    intro x hx hx'
    rw [convexHull_eq_union] at hx hx'
    simp only [Set.mem_iUnion] at hx hx'
    obtain ⟨T₁, hT₁, -, hx⟩ := hx
    obtain ⟨T₂, hT₂, -, hx'⟩ := hx'
    obtain ⟨f, c, h1, h2⟩ := finite_case h (T₁ ∪ T₂) (by
      rw [coe_union]; exact Set.union_subset_union hT₁ hT₂)
    have k1 : convexHull ℝ (T₁ : Set E) ⊆ {y | f y < c} :=
      convexHull_min (fun y hy => h1 y ⟨by simp [mem_coe.1 hy], hT₁ hy⟩) (convex_halfSpace_lt f.isLinear c)
    have k2 : convexHull ℝ (T₂ : Set E) ⊆ {y | c < f y} :=
      convexHull_min (fun y hy => h2 y ⟨by simp [mem_coe.1 hy], hT₂ hy⟩) (convex_halfSpace_gt f.isLinear c)
    have l1 : f x < c := k1 hx
    have l2 : c < f x := k2 hx'
    exact lt_asymm l1 l2
  obtain ⟨f, u, v, h1, h2, h3⟩ := geometric_hahn_banach_compact_closed (convex_convexHull ℝ U) (compact_hull hU)
    (convex_convexHull ℝ W) (compact_hull hW).isClosed hdisj
  exact ⟨f, u, fun x hx => h1 x (subset_convexHull ℝ U hx), fun x hx => h2.trans (h3 x (subset_convexHull ℝ W hx))⟩

end kirchberger

section anning

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

local notation "⟪" x ", " y "⟫" => inner ℝ x y

theorem finite_roots {a b c : ℝ} (h : ¬ (a = 0 ∧ c = 0)) : {r : ℝ | a * r ^ 2 + b * r + c = 0}.Finite := by
  let p : Polynomial ℝ := Polynomial.C a * Polynomial.X ^ 2 + Polynomial.C b * Polynomial.X + Polynomial.C c
  have hp : p ≠ 0 := by
    intro h0
    apply h
    have h1 := congrArg (fun q : Polynomial ℝ => q.coeff 2) h0
    have h2 := congrArg (fun q : Polynomial ℝ => q.coeff 0) h0
    simp [p, Polynomial.coeff_X, Polynomial.coeff_C] at h1 h2
    exact ⟨h1, h2⟩
  refine (Polynomial.finite_setOf_isRoot hp).subset fun r hr => ?_
  simpa [p, Polynomial.IsRoot] using hr

/-- Q3526982, **Erdős–Anning theorem**: an infinite set of points of the plane whose mutual distances are all integers
lies on a line. -/
theorem erdos_anning [Fact (finrank ℝ V = 2)] {S : Set P} (hS : S.Infinite)
    (hd : ∀ x ∈ S, ∀ y ∈ S, ∃ n : ℤ, dist x y = n) : Collinear ℝ S := by
  by_contra hcol
  obtain ⟨A, hA⟩ := hS.nonempty
  obtain ⟨B, hB, C, hC, hG⟩ : ∃ B ∈ S, ∃ C ∈ S,
      ⟪B -ᵥ A, B -ᵥ A⟫ * ⟪C -ᵥ A, C -ᵥ A⟫ - ⟪B -ᵥ A, C -ᵥ A⟫ ^ 2 ≠ 0 := by
    by_contra hcon
    push Not at hcon
    obtain ⟨B, hB, hBA⟩ : ∃ B ∈ S, B ≠ A := by
      by_contra h; push Not at h
      exact hS ((Set.finite_singleton A).subset fun x hx => h x hx)
    apply hcol
    rw [collinear_iff_of_mem hA]
    refine ⟨B -ᵥ A, fun C hC => ?_⟩
    have hg := hcon B hB C hC
    have haa : ⟪B -ᵥ A, B -ᵥ A⟫ ≠ 0 := by rw [Ne, inner_self_eq_zero]; exact vsub_ne_zero.2 hBA
    have hab : ⟪B -ᵥ A, B -ᵥ A⟫ • (C -ᵥ A) = ⟪B -ᵥ A, C -ᵥ A⟫ • (B -ᵥ A) := by
      rw [← sub_eq_zero, ← inner_self_eq_zero (𝕜 := ℝ)]
      simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, RCLike.conj_to_real,
        real_inner_comm (B -ᵥ A) (C -ᵥ A)]
      linear_combination ⟪B -ᵥ A, B -ᵥ A⟫ * hg
    refine ⟨⟪B -ᵥ A, C -ᵥ A⟫ / ⟪B -ᵥ A, B -ᵥ A⟫, ?_⟩
    rw [eq_vadd_iff_vsub_eq, div_eq_inv_mul, ← smul_smul, ← hab, smul_smul, inv_mul_cancel₀ haa, one_smul]
  set b := B -ᵥ A with hb
  set c := C -ᵥ A with hc
  apply hS
  let φ : P → ℝ × ℝ := fun p => (dist p A - dist p B, dist p A - dist p C)
  refine Set.Finite.of_finite_fibers φ ?_ ?_
  · have hbd : ∀ X ∈ S, {t : ℝ | ∃ p ∈ S, t = dist p A - dist p X}.Finite := by
      intro X hX
      refine ((Set.finite_Icc (-⌈dist A X⌉) ⌈dist A X⌉).image (Int.cast : ℤ → ℝ)).subset ?_
      rintro t ⟨p, hp, rfl⟩
      obtain ⟨m, hm⟩ := hd p hp A hA
      obtain ⟨n, hn⟩ := hd p hp X hX
      refine ⟨m - n, ?_, by rw [hm, hn]; push_cast; ring⟩
      have h1 : |dist p A - dist p X| ≤ dist A X := by rw [dist_comm p, dist_comm p]; exact abs_dist_sub_le _ _ _
      have h2 := (abs_le.1 (h1.trans (Int.le_ceil (dist A X))))
      rw [hm, hn] at h2
      exact ⟨by exact_mod_cast h2.1, by exact_mod_cast h2.2⟩
    refine ((hbd B hB).prod (hbd C hC)).subset ?_
    rintro _ ⟨p, hp, rfl⟩
    exact ⟨⟨p, hp, rfl⟩, ⟨p, hp, rfl⟩⟩
  rintro ⟨k, l⟩ -
  -- on a fibre, the distance to `A` is a root of a fixed polynomial and determines the point
  have hin : ∀ p ∈ S ∩ φ ⁻¹' {(k, l)}, 2 * ⟪p -ᵥ A, b⟫ = ⟪b, b⟫ + 2 * k * dist p A - k ^ 2 ∧
      2 * ⟪p -ᵥ A, c⟫ = ⟪c, c⟫ + 2 * l * dist p A - l ^ 2 ∧ ⟪p -ᵥ A, p -ᵥ A⟫ = dist p A ^ 2 := by
    rintro p ⟨-, hp⟩
    have h1 : dist p A - dist p B = k := congrArg Prod.fst hp
    have h2 : dist p A - dist p C = l := congrArg Prod.snd hp
    have h3 : ∀ X : P, dist p X ^ 2 = dist p A ^ 2 - 2 * ⟪p -ᵥ A, X -ᵥ A⟫ + ⟪X -ᵥ A, X -ᵥ A⟫ := by
      intro X
      rw [dist_eq_norm_vsub V, dist_eq_norm_vsub V p A, ← vsub_sub_vsub_cancel_right p X A, norm_sub_sq_real,
        real_inner_self_eq_norm_sq]
    have h4 := h3 B
    have h5 := h3 C
    rw [show dist p B = dist p A - k by linarith] at h4
    rw [show dist p C = dist p A - l by linarith] at h5
    refine ⟨by linarith, by linarith, ?_⟩
    rw [real_inner_self_eq_norm_sq, ← dist_eq_norm_vsub]
  refine Set.Finite.of_finite_image (f := fun p => dist p A) ?_ ?_
  · set β := (⟪b, b⟫ - k ^ 2) / 2 with hβ
    set γ := (⟪c, c⟫ - l ^ 2) / 2 with hγ
    refine (finite_roots (a := ⟪b, b⟫ * ⟪c, c⟫ - ⟪b, c⟫ ^ 2 - (⟪c, c⟫ * k ^ 2 - 2 * ⟪b, c⟫ * k * l + ⟪b, b⟫ * l ^ 2))
      (b := -2 * (⟪c, c⟫ * k * β - ⟪b, c⟫ * (k * γ + l * β) + ⟪b, b⟫ * l * γ))
      (c := -(⟪c, c⟫ * β ^ 2 - 2 * ⟪b, c⟫ * β * γ + ⟪b, b⟫ * γ ^ 2)) ?_).subset ?_
    · rintro ⟨h1, h2⟩
      have hbpos : 0 < ⟪b, b⟫ := by
        refine lt_of_le_of_ne real_inner_self_nonneg fun h => hG ?_
        have : b = 0 := inner_self_eq_zero.1 h.symm
        rw [this]; simp
      have hGpos : 0 < ⟪b, b⟫ * ⟪c, c⟫ - ⟪b, c⟫ ^ 2 := by
        refine lt_of_le_of_ne ?_ hG.symm
        have := real_inner_mul_inner_self_le b c; linarith [sq ⟪b, c⟫]
      have h3 : (⟪b, b⟫ * γ - ⟪b, c⟫ * β) ^ 2 + (⟪b, b⟫ * ⟪c, c⟫ - ⟪b, c⟫ ^ 2) * β ^ 2 = 0 := by
        linear_combination (-⟪b, b⟫) * h2
      have h4 : β = 0 := by
        have : (⟪b, b⟫ * ⟪c, c⟫ - ⟪b, c⟫ ^ 2) * β ^ 2 = 0 :=
          le_antisymm (by nlinarith [sq_nonneg (⟪b, b⟫ * γ - ⟪b, c⟫ * β)]) (by positivity)
        exact pow_eq_zero_iff two_ne_zero |>.1 ((mul_eq_zero.1 this).resolve_left hG)
      rw [h4] at h3
      have h5 : γ = 0 := by
        have : ⟪b, b⟫ * γ = 0 := by nlinarith [sq_nonneg (⟪b, b⟫ * γ)]
        exact (mul_eq_zero.1 this).resolve_left hbpos.ne'
      have e1 : k ^ 2 = ⟪b, b⟫ := by linarith
      have e2 : l ^ 2 = ⟪c, c⟫ := by linarith
      have h6 : (k * l - ⟪b, c⟫) ^ 2 = 0 := by
        rw [← e1, ← e2] at h1; linear_combination -h1
      have h7 : ⟪b, c⟫ = k * l := by nlinarith
      rw [← e1, ← e2, h7] at hGpos
      nlinarith
    · rintro _ ⟨p, hp, rfl⟩
      obtain ⟨h1, h2, h3⟩ := hin p hp
      have hg := TangentCircles.gram3 (p -ᵥ A) b c
      rw [h3, show ⟪p -ᵥ A, b⟫ = k * dist p A + β by rw [hβ]; linarith,
        show ⟪p -ᵥ A, c⟫ = l * dist p A + γ by rw [hγ]; linarith] at hg
      change _ * dist p A ^ 2 + _ * dist p A + _ = 0
      linear_combination hg
  · intro p hp q hq hpq
    obtain ⟨h1, h2, -⟩ := hin p hp
    obtain ⟨h3, h4, -⟩ := hin q hq
    change dist p A = dist q A at hpq
    have e : ∀ z : V, ⟪p -ᵥ q, z⟫ = ⟪p -ᵥ A, z⟫ - ⟪q -ᵥ A, z⟫ := fun z => by
      rw [← inner_sub_left, vsub_sub_vsub_cancel_right]
    have hg := TangentCircles.gram3 (p -ᵥ q) b c
    rw [hpq] at h1 h2
    rw [show ⟪p -ᵥ q, b⟫ = 0 by rw [e]; linarith, show ⟪p -ᵥ q, c⟫ = 0 by rw [e]; linarith] at hg
    have : ⟪p -ᵥ q, p -ᵥ q⟫ * (⟪b, b⟫ * ⟪c, c⟫ - ⟪b, c⟫ ^ 2) = 0 := by linear_combination hg
    exact vsub_eq_zero_iff_eq.1 (inner_self_eq_zero.1 ((mul_eq_zero.1 this).resolve_right hG))

end anning

end Thousand.PointSets
