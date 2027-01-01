import Mathlib.Analysis.Convex.Side
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Tactic

/-! # Betweenness in the plane: Pasch's theorem, the crossbar theorem and Thomsen's theorem -/

namespace Thousand.OrderGeometry

open AffineMap AffineSubspace

/-! ### Pasch -/

section Pasch

variable {R V P : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] [AddCommGroup V] [Module R V] [AddTorsor V P]

/-- Q951327, **Pasch's theorem**: if `b` lies strictly between `a` and `c`, and `c` lies strictly between `b` and `d`, then `b`
and `c` lie strictly between `a` and `d`. -/
theorem pasch {a b c d : P} (h1 : Sbtw R a b c) (h2 : Sbtw R b c d) : Sbtw R a b d ∧ Sbtw R a c d :=
  ⟨h1.trans_expand_left h2, h1.trans_expand_right h2⟩

theorem exists_zero {φ : V →ₗ[R] R} {x y o : P} (h : φ (x -ᵥ o) * φ (y -ᵥ o) < 0) :
    ∃ z, φ (z -ᵥ o) = 0 ∧ Sbtw R x z y := by
  set p := φ (x -ᵥ o) with hp
  set q := φ (y -ᵥ o) with hq
  have hpq : p - q ≠ 0 := by
    intro h0; have : p = q := by linarith
    rw [this] at h; nlinarith [mul_self_nonneg q]
  have hxy : x ≠ y := by rintro rfl; exact hpq (by rw [hp, hq, sub_self])
  have h01 : 0 < p / (p - q) ∧ p / (p - q) < 1 := by
    rcases mul_neg_iff.1 h with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · have : 0 < p - q := by linarith
      exact ⟨div_pos h1 this, (div_lt_one this).2 (by linarith)⟩
    · have : p - q < 0 := by linarith
      exact ⟨div_pos_of_neg_of_neg h1 this, (div_lt_one_of_neg this).2 (by linarith)⟩
  refine ⟨lineMap x y (p / (p - q)), ?_, sbtw_lineMap_iff.2 ⟨hxy, h01⟩⟩
  have e : lineMap x y (p / (p - q)) -ᵥ o = (p / (p - q)) • ((y -ᵥ o) - (x -ᵥ o)) + (x -ᵥ o) := by
    rw [lineMap_apply, vadd_vsub_assoc, vsub_sub_vsub_cancel_right]
  rw [e, map_add, map_smul, map_sub, ← hp, ← hq, smul_eq_mul]
  field_simp; ring

/-- **Pasch's theorem for triangles** (Pasch's postulate in the coordinate plane): in a plane, a line that meets the side `AB` of a
triangle between `A` and `B` and that contains no vertex meets exactly one of the other two sides. -/
theorem pasch_triangle (h2 : Module.finrank R V = 2) {A B C X : P} (l : AffineSubspace R P)
    (hl : Module.finrank R l.direction = 1) (hA : A ∉ l) (hB : B ∉ l) (hC : C ∉ l) (hX : X ∈ l) (hX' : Sbtw R A X B) :
    ((∃ Y ∈ l, Sbtw R B Y C) ∧ ¬ ∃ Y ∈ l, Sbtw R C Y A) ∨ ((∃ Y ∈ l, Sbtw R C Y A) ∧ ¬ ∃ Y ∈ l, Sbtw R B Y C) := by
  have : FiniteDimensional R V := Module.finite_of_finrank_pos (by omega)
  obtain ⟨φ, hφ, hle⟩ := Submodule.exists_le_ker_of_lt_top l.direction (by
    rw [lt_top_iff_ne_top]; rintro h; rw [h, finrank_top] at hl; omega)
  have hker : l.direction = LinearMap.ker φ := by
    refine Submodule.eq_of_le_of_finrank_eq hle ?_
    have h3 := LinearMap.finrank_range_add_finrank_ker φ
    have h4 : LinearMap.range φ = ⊤ := LinearMap.range_eq_top.2 (LinearMap.surjective hφ)
    rw [h4, finrank_top, Module.finrank_self, h2] at h3; omega
  have mem : ∀ Y, Y ∈ l ↔ φ (Y -ᵥ X) = 0 := fun Y => by
    rw [← LinearMap.mem_ker, ← hker, vsub_right_mem_direction_iff_mem hX]
  rw [mem] at hA hB hC
  obtain ⟨⟨t, ht, hX1⟩, hne1, hne2⟩ := hX'
  have t0 : 0 ≤ t := ht.1
  have t1 : t ≤ 1 := ht.2
  have hAB : (1 - t) * φ (A -ᵥ X) + t * φ (B -ᵥ X) = 0 := by
    have e : X -ᵥ X = t • ((B -ᵥ X) - (A -ᵥ X)) + (A -ᵥ X) := by
      nth_rw 1 [← hX1]; rw [lineMap_apply, vadd_vsub_assoc, vsub_sub_vsub_cancel_right]
    have := congrArg φ e
    rw [vsub_self, map_zero, map_add, map_smul, map_sub, smul_eq_mul] at this
    linear_combination -this
  have t0' : 0 < t := lt_of_le_of_ne t0 (by rintro rfl; simp at hAB; exact hA hAB)
  have t1' : t < 1 := lt_of_le_of_ne t1 (by rintro rfl; simp at hAB; exact hB hAB)
  have hneg : ∀ {p q : R}, (1 - t) * p + t * q = 0 → p ≠ 0 → p * q < 0 := by
    intro p q h hp
    have h5 : t * (p * q) = -((1 - t) * (p * p)) := by linear_combination p * h
    have h6 : 0 < (1 - t) * (p * p) := mul_pos (by linarith) (mul_self_pos.2 hp)
    by_contra h7
    have := mul_nonneg t0 (not_lt.1 h7); linarith
  have hab := hneg hAB hA
  have no : ∀ {U W : P}, 0 < φ (U -ᵥ X) * φ (W -ᵥ X) → ¬ ∃ Y ∈ l, Sbtw R U Y W := by
    rintro U W h ⟨Y, hY, ⟨s, hs, hYs⟩, -, -⟩
    rw [mem, ← hYs, lineMap_apply, vadd_vsub_assoc, ← vsub_sub_vsub_cancel_right W U X, map_add, map_smul, map_sub,
      smul_eq_mul] at hY
    have hs0 : 0 ≤ s := hs.1
    have hs1 : s ≤ 1 := hs.2
    have e1 : s * (φ (U -ᵥ X) * φ (W -ᵥ X)) + (1 - s) * (φ (U -ᵥ X) * φ (U -ᵥ X)) = 0 := by
      linear_combination φ (U -ᵥ X) * hY
    have e2 : 0 < φ (U -ᵥ X) * φ (U -ᵥ X) := mul_self_pos.2 (by rintro h0; rw [h0] at h; simp at h)
    rcases hs0.eq_or_lt with h0 | h0
    · rw [← h0] at e1; linarith
    · nlinarith [mul_pos h0 h, mul_nonneg (sub_nonneg.2 hs1) e2.le]
  have yes : ∀ {U W : P}, φ (U -ᵥ X) * φ (W -ᵥ X) < 0 → ∃ Y ∈ l, Sbtw R U Y W := by
    intro U W h
    obtain ⟨Y, hY, h3⟩ := exists_zero h
    exact ⟨Y, (mem Y).2 hY, h3⟩
  rcases lt_or_gt_of_ne (mul_ne_zero hB hC) with h | h
  · refine .inl ⟨yes h, no ?_⟩
    have := mul_pos_of_neg_of_neg hab h
    have h8 : φ (A -ᵥ X) * φ (B -ᵥ X) * (φ (B -ᵥ X) * φ (C -ᵥ X)) =
        (φ (C -ᵥ X) * φ (A -ᵥ X)) * (φ (B -ᵥ X) * φ (B -ᵥ X)) := by ring
    rw [h8] at this
    exact pos_of_mul_pos_left this (mul_self_nonneg _)
  · refine .inr ⟨yes ?_, no h⟩
    have := mul_neg_of_neg_of_pos hab h
    have h8 : φ (A -ᵥ X) * φ (B -ᵥ X) * (φ (B -ᵥ X) * φ (C -ᵥ X)) =
        (φ (C -ᵥ X) * φ (A -ᵥ X)) * (φ (B -ᵥ X) * φ (B -ᵥ X)) := by ring
    rw [h8] at this
    exact neg_of_mul_neg_left this (mul_self_nonneg _)

end Pasch

/-! ### Crossbar -/

section Crossbar

variable {R V P : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] [AddCommGroup V] [Module R V] [AddTorsor V P]

theorem coeff_pos {e f : V} (hli : LinearIndependent R ![e, f]) {A C D B : P} (hB : B -ᵥ A = e) (hC : C -ᵥ A = f) {a b : R}
    (hD : D -ᵥ A = a • e + b • f) (h : (line[R, A, B]).SSameSide C D) : 0 < b := by
  have hA : A ∈ line[R, A, B] := left_mem_affineSpan_pair R A B
  have h1 := (sSameSide_iff_exists_left hA).1 h
  obtain ⟨-, hD', p, hp, hr⟩ := h1
  obtain ⟨s, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hp
  have e1 : D -ᵥ lineMap A B s = (a - s) • e + b • f := by
    rw [lineMap_apply, vsub_vadd_eq_vsub_sub, hD, hB]; module
  rw [hC, e1] at hr
  have hb : b ≠ 0 := by
    rintro rfl
    refine hD' (mem_affineSpan_pair_iff_exists_lineMap_eq.2 ⟨a, ?_⟩)
    rw [lineMap_apply, hB, ← vsub_eq_zero_iff_eq, vadd_vsub_assoc, ← neg_vsub_eq_vsub_rev D A, hD]; simp
  rw [LinearIndependent.pair_iff] at hli
  rcases hr with h0 | h0 | ⟨r, r', hr, hr', h2⟩
  · have := hli 0 1 (by rw [h0]; simp); simp at this
  · exact absurd (hli _ _ h0).2 hb
  · have := (hli (r' * (a - s)) (r' * b - r) (by linear_combination (norm := module) -h2)).2
    have h3 : r' * b = r := by linarith
    exact pos_of_mul_pos_right (by rw [h3]; exact hr) hr'.le

/-- Q5188510, **Crossbar theorem**: in a plane, let `D` be in the interior of the angle `BAC` (on the same side of the line `AB` as
`C`, and on the same side of the line `AC` as `B`). Then the ray from `A` through `D` meets the segment `BC` in a point
strictly between `B` and `C`. -/
theorem crossbar (h2 : Module.finrank R V = 2) {A B C D : P} (h1 : (line[R, A, B]).SSameSide C D)
    (h3 : (line[R, A, C]).SSameSide B D) : ∃ t : R, 0 < t ∧ Sbtw R B (lineMap A D t) C := by
  have hli : LinearIndependent R ![B -ᵥ A, C -ᵥ A] := by
    rw [LinearIndependent.pair_iff]
    intro s t h
    have ht : t = 0 := by
      by_contra ht
      refine h1.left_notMem (mem_affineSpan_pair_iff_exists_lineMap_eq.2 ⟨-s / t, ?_⟩)
      rw [lineMap_apply, ← vsub_eq_zero_iff_eq, vadd_vsub_assoc, ← neg_vsub_eq_vsub_rev C A]
      have : C -ᵥ A = (-s / t) • (B -ᵥ A) := by
        rw [div_eq_inv_mul, mul_smul, eq_inv_smul_iff₀ ht]; linear_combination (norm := module) h
      rw [this]; simp
    subst ht
    rw [zero_smul, add_zero, smul_eq_zero] at h
    refine ⟨h.resolve_right fun h0 => h3.left_notMem ?_, rfl⟩
    rw [vsub_eq_zero_iff_eq.1 h0]; exact left_mem_affineSpan_pair R A C
  have : FiniteDimensional R V := Module.finite_of_finrank_pos (by omega)
  have hspan := hli.span_eq_top_of_card_eq_finrank (by simp [h2])
  have hD : D -ᵥ A ∈ Submodule.span R {B -ᵥ A, C -ᵥ A} := by
    have : Set.range ![B -ᵥ A, C -ᵥ A] = {B -ᵥ A, C -ᵥ A} := by simp [Set.pair_comm]
    rw [← this, hspan]; trivial
  obtain ⟨a, b, hab⟩ := Submodule.mem_span_pair.1 hD
  have hb := coeff_pos hli rfl rfl hab.symm h1
  have ha : 0 < a := by
    refine coeff_pos (e := C -ᵥ A) (f := B -ᵥ A) (a := b) ?_ rfl rfl ?_ h3
    · rw [LinearIndependent.pair_iff] at hli ⊢
      intro s t h
      exact (hli t s (by rw [add_comm]; exact h)).symm
    · rw [← hab, add_comm]
  have hs : 0 < a + b := by positivity
  refine ⟨1 / (a + b), by positivity, ?_⟩
  have hBC : B ≠ C := by rintro rfl; exact h1.left_notMem (right_mem_affineSpan_pair R A B)
  have e : lineMap A D (1 / (a + b)) = lineMap B C (b / (a + b)) := by
    rw [← vsub_left_cancel_iff (p := A), lineMap_apply, lineMap_apply, vadd_vsub, ← hab, vadd_vsub_assoc,
      ← vsub_sub_vsub_cancel_right C B A]
    have e1 : a / (a + b) = 1 - b / (a + b) := by field_simp; ring
    rw [smul_add, smul_smul, smul_smul, one_div_mul_eq_div, one_div_mul_eq_div, e1]; module
  rw [e]
  exact sbtw_lineMap_iff.2 ⟨hBC, by positivity, (div_lt_one hs).2 (by linarith)⟩

end Crossbar

/-! ### Thomsen -/

section Thomsen

variable {K V P : Type*} [Field K] [AddCommGroup V] [Module K V] [AddTorsor V P]

/-- Q19779530, **Thomsen's theorem**: start from a point `P₀` on the side line `BC` of a triangle and go parallel to `AB` to the
line `CA`, from there parallel to `BC` to the line `AB`, from there parallel to `CA` to the line `BC`, and so on. After six steps
the path is back at the starting point. Parallelism of a step is stated as "the step is a multiple of the side". -/
theorem thomsen {A B C P₀ P₁ P₂ P₃ P₄ P₅ P₆ : P} (hT : AffineIndependent K ![A, B, C])
    (h0 : P₀ ∈ line[K, B, C]) (h1 : P₁ ∈ line[K, C, A]) (h2 : P₂ ∈ line[K, A, B]) (h3 : P₃ ∈ line[K, B, C])
    (h4 : P₄ ∈ line[K, C, A]) (h5 : P₅ ∈ line[K, A, B]) (h6 : P₆ ∈ line[K, B, C])
    (s1 : P₁ -ᵥ P₀ ∈ K ∙ (B -ᵥ A)) (s2 : P₂ -ᵥ P₁ ∈ K ∙ (C -ᵥ B)) (s3 : P₃ -ᵥ P₂ ∈ K ∙ (A -ᵥ C))
    (s4 : P₄ -ᵥ P₃ ∈ K ∙ (B -ᵥ A)) (s5 : P₅ -ᵥ P₄ ∈ K ∙ (C -ᵥ B)) (s6 : P₆ -ᵥ P₅ ∈ K ∙ (A -ᵥ C)) : P₆ = P₀ := by
  have hli : ∀ s t : K, s • (B -ᵥ A) + t • (C -ᵥ A) = 0 → s = 0 ∧ t = 0 := by
    have h := (affineIndependent_iff_linearIndependent_vsub K _ (0 : Fin 3)).1 hT
    intro s t hst
    have h' := h.comp (fun i : Fin 2 => (⟨i.succ, Fin.succ_ne_zero i⟩ : {x : Fin 3 // x ≠ 0}))
      (fun i j hij => by simpa using hij)
    have h'' := Fintype.linearIndependent_iff.1 h' ![s, t] (by simpa [Fin.sum_univ_two] using hst)
    exact ⟨h'' 0, h'' 1⟩
  have hCB : C -ᵥ B = (C -ᵥ A) - (B -ᵥ A) := (vsub_sub_vsub_cancel_right _ _ _).symm
  have hAC : A -ᵥ C = -(C -ᵥ A) := (neg_vsub_eq_vsub_rev _ _).symm
  have cBC : ∀ {X : P}, X ∈ line[K, B, C] → ∃ t : K, X -ᵥ A = (1 - t) • (B -ᵥ A) + t • (C -ᵥ A) := by
    intro X hX
    obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hX
    exact ⟨t, by rw [lineMap_apply, vadd_vsub_assoc, hCB]; module⟩
  have cCA : ∀ {X : P}, X ∈ line[K, C, A] → ∃ t : K, X -ᵥ A = t • (C -ᵥ A) := by
    intro X hX
    obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hX
    exact ⟨1 - t, by rw [lineMap_apply, vadd_vsub_assoc, hAC]; module⟩
  have cAB : ∀ {X : P}, X ∈ line[K, A, B] → ∃ t : K, X -ᵥ A = t • (B -ᵥ A) := by
    intro X hX
    obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hX
    exact ⟨t, by rw [lineMap_apply, vadd_vsub_assoc, vsub_self]; module⟩
  obtain ⟨t0, e0⟩ := cBC h0
  obtain ⟨t1, e1⟩ := cCA h1
  obtain ⟨t2, e2⟩ := cAB h2
  obtain ⟨t3, e3⟩ := cBC h3
  obtain ⟨t4, e4⟩ := cCA h4
  obtain ⟨t5, e5⟩ := cAB h5
  obtain ⟨t6, e6⟩ := cBC h6
  obtain ⟨r1, s1⟩ := Submodule.mem_span_singleton.1 s1
  obtain ⟨r2, s2⟩ := Submodule.mem_span_singleton.1 s2
  obtain ⟨r3, s3⟩ := Submodule.mem_span_singleton.1 s3
  obtain ⟨r4, s4⟩ := Submodule.mem_span_singleton.1 s4
  obtain ⟨r5, s5⟩ := Submodule.mem_span_singleton.1 s5
  obtain ⟨r6, s6⟩ := Submodule.mem_span_singleton.1 s6
  rw [← vsub_sub_vsub_cancel_right P₁ P₀ A, e0, e1] at s1
  rw [← vsub_sub_vsub_cancel_right P₂ P₁ A, e2, e1, hCB] at s2
  rw [← vsub_sub_vsub_cancel_right P₃ P₂ A, e3, e2, hAC] at s3
  rw [← vsub_sub_vsub_cancel_right P₄ P₃ A, e4, e3] at s4
  rw [← vsub_sub_vsub_cancel_right P₅ P₄ A, e5, e4, hCB] at s5
  rw [← vsub_sub_vsub_cancel_right P₆ P₅ A, e6, e5, hAC] at s6
  have f1 := hli (r1 + (1 - t0)) (t0 - t1) (by linear_combination (norm := module) s1)
  have f2 := hli (-r2 - t2) (r2 + t1) (by linear_combination (norm := module) s2)
  have f3 := hli (t2 - (1 - t3)) (-r3 - t3) (by linear_combination (norm := module) s3)
  have f4 := hli (r4 + (1 - t3)) (t3 - t4) (by linear_combination (norm := module) s4)
  have f5 := hli (-r5 - t5) (r5 + t4) (by linear_combination (norm := module) s5)
  have f6 := hli (t5 - (1 - t6)) (-r6 - t6) (by linear_combination (norm := module) s6)
  have : t6 = t0 := by
    linear_combination f6.1 + f5.1 + f5.2 + f4.2 - f3.1 - f2.1 - f2.2 - f1.2
  rw [← vsub_left_cancel_iff (p := A), e6, e0, this]

end Thomsen

end Thousand.OrderGeometry
