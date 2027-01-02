import Mathlib.LinearAlgebra.Projectivization.Collinear
import Mathlib.LinearAlgebra.Projectivization.Constructions
import Mathlib.LinearAlgebra.CrossProduct
import Mathlib.LinearAlgebra.QuadraticForm.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Tactic

/-! # Desargues, Pappus and Pascal in projective space

Points are elements of Mathlib's `ℙ K V`, collinearity is Mathlib's `Projectivization.IsCollinear`. "`P` is on the
line `XY`" (for `X ≠ Y`) is written `IsCollinear {P, X, Y}`; two lines `XY` and `ZW` are different iff
`¬ IsCollinear {X, Y, Z, W}`. -/

namespace Thousand.GeometryProjective

open Projectivization Module
open scoped LinearAlgebra.Projectivization Matrix

section General

variable {K V : Type*} [DivisionRing K] [AddCommGroup V] [Module K V]

theorem isCollinear_iff_rep {S : Set (ℙ K V)} :
    IsCollinear S ↔ ∃ M : Submodule K V, Module.Finite K M ∧ finrank K M ≤ 2 ∧ ∀ x ∈ S, x.rep ∈ M := by
  have hm : ∀ (M : Submodule K V) (x : ℙ K V), x ∈ M.projectivization ↔ x.rep ∈ M := by
    intro M x
    conv_lhs => rw [← x.mk_rep]
    exact Submodule.mk_mem_projectivization_iff M x.rep_ne_zero
  constructor
  · rintro ⟨M, h1, h2, h3⟩
    refine ⟨M.submodule, h1, h2, fun x hx => (hm _ _).1 ?_⟩
    have := h3 hx
    rwa [Subspace.submodule.symm_apply_apply]
  · rintro ⟨M, h1, h2, h3⟩
    refine ⟨M.projectivization, ?_, ?_, fun x hx => (hm _ _).2 (h3 x hx)⟩
    · rwa [Subspace.submodule.apply_symm_apply]
    · rwa [Subspace.submodule.apply_symm_apply]

theorem finrank_pair {x y : V} (h : LinearIndependent K ![x, y]) : finrank K (Submodule.span K {x, y}) = 2 := by
  rw [← Matrix.range_cons_cons_empty x y ![]]
  simp [finrank_span_eq_card h]

theorem span_eq_of {x y : V} (h : LinearIndependent K ![x, y]) {M : Submodule K V} [Module.Finite K M]
    (hM : finrank K M ≤ 2) (hx : x ∈ M) (hy : y ∈ M) : Submodule.span K {x, y} = M :=
  Submodule.eq_of_le_of_finrank_le (Submodule.span_le.2 (by rintro z (rfl | rfl) <;> assumption))
    (by rw [finrank_pair h]; exact hM)

/-- A set that contains `y ≠ z` is collinear iff all its points are combinations of `y` and `z`. -/
theorem isCollinear_iff_span {y z : ℙ K V} (hyz : y ≠ z) {S : Set (ℙ K V)} (hy : y ∈ S) (hz : z ∈ S) :
    IsCollinear S ↔ ∀ x ∈ S, x.rep ∈ Submodule.span K {y.rep, z.rep} := by
  have hli := linearIndependent_pair_iff_ne.2 hyz
  rw [isCollinear_iff_rep]
  constructor
  · rintro ⟨M, h1, h2, h3⟩
    rw [span_eq_of hli h2 (h3 y hy) (h3 z hz)]
    exact h3
  · intro h
    exact ⟨_, Module.Finite.span_of_finite _ (Set.toFinite _), (finrank_pair hli).le, h⟩

theorem isCollinear_triple {x y z : ℙ K V} (hyz : y ≠ z) :
    IsCollinear {x, y, z} ↔ ∃ s t : K, s • y.rep + t • z.rep = x.rep := by
  rw [isCollinear_iff_span hyz (by simp) (by simp), ← Submodule.mem_span_pair]
  constructor
  · intro h; exact h x (by simp)
  · rintro h w (rfl | rfl | rfl)
    · exact h
    · exact Submodule.subset_span (by simp)
    · exact Submodule.subset_span (by simp)

theorem isCollinear_iff_not_li {x y z : ℙ K V} :
    IsCollinear {x, y, z} ↔ ¬ LinearIndependent K ![x.rep, y.rep, z.rep] := by
  have hr : Set.range ![x.rep, y.rep, z.rep] = {x.rep, y.rep, z.rep} := by
    ext w; simp [Set.mem_range, Fin.exists_fin_succ, eq_comm]
    try tauto
  rw [isCollinear_iff_rep]
  constructor
  · rintro ⟨M, h1, h2, h3⟩ h
    have h4 := finrank_span_eq_card h
    have h5 : Submodule.span K (Set.range ![x.rep, y.rep, z.rep]) ≤ M := by
      rw [hr, Submodule.span_le]
      rintro w (rfl | rfl | rfl)
      · exact h3 x (by simp)
      · exact h3 y (by simp)
      · exact h3 z (by simp)
    have := Submodule.finrank_mono h5
    rw [h4, Fintype.card_fin] at this
    omega
  · intro h
    refine ⟨Submodule.span K (Set.range ![x.rep, y.rep, z.rep]),
      Module.Finite.span_of_finite _ (Set.toFinite _), ?_, ?_⟩
    · rw [linearIndependent_iff_card_le_finrank_span, Fintype.card_fin, Set.finrank] at h
      omega
    · rw [hr]
      rintro w (rfl | rfl | rfl) <;> exact Submodule.subset_span (by simp)

/-- Two different lines have at most one common point. -/
theorem meet_unique {A B a b P Q : ℙ K V} (hAB : A ≠ B) (hab : a ≠ b) (hne : ¬ IsCollinear {A, B, a, b})
    (h1 : IsCollinear {P, A, B}) (h2 : IsCollinear {P, a, b}) (h3 : IsCollinear {Q, A, B})
    (h4 : IsCollinear {Q, a, b}) : P = Q := by
  by_contra hPQ
  have hli := linearIndependent_pair_iff_ne.2 hPQ
  have key : ∀ {X Y : ℙ K V}, X ≠ Y → IsCollinear {P, X, Y} → IsCollinear {Q, X, Y} →
      Submodule.span K {P.rep, Q.rep} = Submodule.span K {X.rep, Y.rep} := by
    intro X Y hXY hP hQ
    have hXY' := linearIndependent_pair_iff_ne.2 hXY
    haveI : Module.Finite K (Submodule.span K {X.rep, Y.rep}) := Module.Finite.span_of_finite _ (Set.toFinite _)
    exact span_eq_of hli (finrank_pair hXY').le
      ((isCollinear_iff_span hXY (by simp) (by simp)).1 hP P (by simp))
      ((isCollinear_iff_span hXY (by simp) (by simp)).1 hQ Q (by simp))
  have e := (key hAB h1 h3).symm.trans (key hab h2 h4)
  refine hne ((isCollinear_iff_span hAB (by simp) (by simp)).2 ?_)
  rintro w (rfl | rfl | rfl | rfl)
  · exact Submodule.subset_span (by simp)
  · exact Submodule.subset_span (by simp)
  · rw [e]; exact Submodule.subset_span (by simp)
  · rw [e]; exact Submodule.subset_span (by simp)

theorem ne_of_not_collinear {A B C : ℙ K V} (h : ¬ IsCollinear {A, B, C}) : A ≠ B ∧ B ≠ C ∧ C ≠ A := by
  refine ⟨?_, ?_, ?_⟩ <;> rintro rfl <;> apply h
  · simpa using isCollinear_pair A C
  · simpa using isCollinear_pair A B
  · rw [Set.insert_eq_of_mem (by simp)]; exact isCollinear_pair B C

/-- The vector form of one step of Desargues's theorem. -/
theorem desargues_step {A B a b P O : ℙ K V} {α α' β β' : K} (hAB : A ≠ B) (hab : a ≠ b)
    (hne : ¬ IsCollinear {A, B, a, b}) (h1 : IsCollinear {P, A, B}) (h2 : IsCollinear {P, a, b})
    (hα : α • A.rep + α' • a.rep = O.rep) (hβ : β • B.rep + β' • b.rep = O.rep) :
    ∃ s : K, s ≠ 0 ∧ s • P.rep = α • A.rep - β • B.rep := by
  have e : α • A.rep - β • B.rep = β' • b.rep - α' • a.rep := by
    rw [sub_eq_sub_iff_add_eq_add, hα, add_comm, hβ]
  have hv : α • A.rep - β • B.rep ≠ 0 := by
    intro h0
    have g1 := LinearIndependent.pair_iff.1 (linearIndependent_pair_iff_ne.2 hAB) α (-β)
      (by rw [neg_smul, ← sub_eq_add_neg, h0])
    have g2 := LinearIndependent.pair_iff.1 (linearIndependent_pair_iff_ne.2 hab) (-α') β'
      (by rw [neg_smul, neg_add_eq_sub, ← e, h0])
    rw [g1.1, neg_eq_zero.1 g2.1, zero_smul, zero_smul, add_zero] at hα
    exact O.rep_ne_zero hα.symm
  obtain ⟨u, hu⟩ := exists_smul_eq_mk_rep K _ hv
  have hX : P = mk K _ hv := by
    refine meet_unique hAB hab hne h1 h2 ((isCollinear_triple hAB).2 ⟨u * α, -(u * β), ?_⟩)
      ((isCollinear_triple hab).2 ⟨-(u * α'), u * β', ?_⟩)
    · rw [← hu, Units.smul_def, smul_sub, neg_smul, mul_smul, mul_smul, sub_eq_add_neg]
    · rw [← hu, e, Units.smul_def, smul_sub, neg_smul, mul_smul, mul_smul, neg_add_eq_sub]
  refine ⟨(u⁻¹ : Kˣ), (u⁻¹).ne_zero, ?_⟩
  rw [hX, ← hu, ← Units.smul_def, inv_smul_smul]

theorem isCollinear_of_sum {P Q R : ℙ K V} {s t u : K} (hs : s ≠ 0)
    (h : s • P.rep + t • Q.rep + u • R.rep = 0) : IsCollinear {P, Q, R} := by
  rw [isCollinear_iff_not_li]
  intro hli
  have := Fintype.linearIndependent_iff.1 hli ![s, t, u] (by simpa [Fin.sum_univ_three] using h) 0
  exact hs (by simpa using this)

/-- Q841893, **Desargues's theorem**, in a projective space of any dimension over a division ring: if two triangles
`ABC` and `abc` are in perspective from a point `O` (the lines `Aa, Bb, Cc` pass through `O`), then they are in
perspective from a line: the intersections `P = AB ∩ ab`, `Q = BC ∩ bc`, `R = CA ∩ ca` of corresponding sides are
collinear. Corresponding sides are assumed to be on different lines, so that the intersections are defined. -/
theorem desargues {A B C a b c O P Q R : ℙ K V} (hT : ¬ IsCollinear {A, B, C}) (hT' : ¬ IsCollinear {a, b, c})
    (hAB : ¬ IsCollinear {A, B, a, b}) (hBC : ¬ IsCollinear {B, C, b, c}) (hCA : ¬ IsCollinear {C, A, c, a})
    (hA : IsCollinear {O, A, a}) (hB : IsCollinear {O, B, b}) (hC : IsCollinear {O, C, c})
    (hP : IsCollinear {P, A, B}) (hP' : IsCollinear {P, a, b}) (hQ : IsCollinear {Q, B, C})
    (hQ' : IsCollinear {Q, b, c}) (hR : IsCollinear {R, C, A}) (hR' : IsCollinear {R, c, a}) :
    IsCollinear {P, Q, R} := by
  obtain ⟨nAB, nBC, nCA⟩ := ne_of_not_collinear hT
  obtain ⟨nab, nbc, nca⟩ := ne_of_not_collinear hT'
  have trip : ∀ X Y : ℙ K V, IsCollinear {X, X, Y} ∧ IsCollinear {Y, X, Y} := fun X Y => by
    refine ⟨by simpa using isCollinear_pair X Y, ?_⟩
    rw [Set.insert_eq_of_mem (by simp)]; exact isCollinear_pair X Y
  by_cases hAa : A = a
  · subst hAa
    have e1 : P = A := meet_unique nAB nab hAB hP hP' (trip _ _).1 (trip _ _).1
    have e2 : R = A := meet_unique nCA nca hCA hR hR' (trip _ _).2 (trip _ _).2
    rw [e1, e2, Set.insert_eq_of_mem (by simp)]; exact isCollinear_pair Q A
  by_cases hBb : B = b
  · subst hBb
    have e1 : P = B := meet_unique nAB nab hAB hP hP' (trip _ _).2 (trip _ _).2
    have e2 : Q = B := meet_unique nBC nbc hBC hQ hQ' (trip _ _).1 (trip _ _).1
    rw [e1, e2, Set.insert_eq_of_mem (by simp)]; exact isCollinear_pair B R
  by_cases hCc : C = c
  · subst hCc
    have e1 : Q = C := meet_unique nBC nbc hBC hQ hQ' (trip _ _).2 (trip _ _).2
    have e2 : R = C := meet_unique nCA nca hCA hR hR' (trip _ _).1 (trip _ _).1
    rw [e1, e2, Set.pair_eq_singleton]; exact isCollinear_pair P C
  obtain ⟨α, α', hα⟩ := (isCollinear_triple hAa).1 hA
  obtain ⟨β, β', hβ⟩ := (isCollinear_triple hBb).1 hB
  obtain ⟨γ, γ', hγ⟩ := (isCollinear_triple hCc).1 hC
  obtain ⟨s, hs, hs'⟩ := desargues_step nAB nab hAB hP hP' hα hβ
  obtain ⟨t, -, ht'⟩ := desargues_step nBC nbc hBC hQ hQ' hβ hγ
  obtain ⟨u, -, hu'⟩ := desargues_step nCA nca hCA hR hR' hγ hα
  refine isCollinear_of_sum hs (t := t) (u := u) ?_
  rw [hs', ht', hu']; abel

/-- Q841893, converse of **Desargues's theorem** (the dual theorem when the space is a plane): if the corresponding
sides of two triangles meet in three collinear points `P, Q, R`, then the lines `Aa, Bb, Cc` pass through a common
point. -/
theorem desargues_converse {A B C a b c P Q R : ℙ K V} (hT : ¬ IsCollinear {A, B, C}) (hT' : ¬ IsCollinear {a, b, c})
    (hAa : A ≠ a) (hBb : B ≠ b) (hCc : C ≠ c)
    (hP : IsCollinear {P, A, B}) (hP' : IsCollinear {P, a, b}) (hQ : IsCollinear {Q, B, C})
    (hQ' : IsCollinear {Q, b, c}) (hR : IsCollinear {R, C, A}) (hR' : IsCollinear {R, c, a})
    (hPQR : IsCollinear {P, Q, R}) :
    ∃ O : ℙ K V, IsCollinear {O, A, a} ∧ IsCollinear {O, B, b} ∧ IsCollinear {O, C, c} := by
  obtain ⟨nAB, nBC, nCA⟩ := ne_of_not_collinear hT
  obtain ⟨nab, nbc, nca⟩ := ne_of_not_collinear hT'
  obtain ⟨p1, p2, hp⟩ := (isCollinear_triple nAB).1 hP
  obtain ⟨p3, p4, hp'⟩ := (isCollinear_triple nab).1 hP'
  obtain ⟨q1, q2, hq⟩ := (isCollinear_triple nBC).1 hQ
  obtain ⟨q3, q4, hq'⟩ := (isCollinear_triple nbc).1 hQ'
  obtain ⟨r1, r2, hr⟩ := (isCollinear_triple nCA).1 hR
  obtain ⟨r3, r4, hr'⟩ := (isCollinear_triple nca).1 hR'
  rw [isCollinear_iff_not_li] at hT hT' hPQR
  rw [not_not] at hT hT'
  rw [Fintype.not_linearIndependent_iff] at hPQR
  obtain ⟨g, hg, hg0⟩ := hPQR
  have hg' : g 0 • P.rep + g 1 • Q.rep + g 2 • R.rep = 0 := by simpa [Fin.sum_univ_three] using hg
  have coeff : ∀ {X Y Z : ℙ K V} {x1 x2 y1 y2 z1 z2 : K}, LinearIndependent K ![X.rep, Y.rep, Z.rep] →
      x1 • X.rep + x2 • Y.rep = P.rep → y1 • Y.rep + y2 • Z.rep = Q.rep → z1 • Z.rep + z2 • X.rep = R.rep →
      g 0 * x1 + g 2 * z2 = 0 ∧ g 0 * x2 + g 1 * y1 = 0 ∧ g 1 * y2 + g 2 * z1 = 0 := by
    intro X Y Z x1 x2 y1 y2 z1 z2 hli e1 e2 e3
    have := Fintype.linearIndependent_iff.1 hli ![g 0 * x1 + g 2 * z2, g 0 * x2 + g 1 * y1, g 1 * y2 + g 2 * z1] (by
      rw [← hg', ← e1, ← e2, ← e3]
      simp only [Fin.sum_univ_three, Matrix.cons_val, add_smul, mul_smul, smul_add]; abel)
    exact ⟨this 0, this 1, this 2⟩
  obtain ⟨c1, c2, c3⟩ := coeff hT hp hq hr
  obtain ⟨d1, d2, d3⟩ := coeff hT' hp' hq' hr'
  -- the common point
  have e1 : (g 0 * p1) • A.rep - (g 0 * p3) • a.rep = (g 1 * q1) • B.rep - (g 1 * q3) • b.rep := by
    have h1 : g 0 • P.rep = g 0 • P.rep := rfl
    nth_rw 1 [← hp] at h1
    rw [← hp', smul_add, smul_add, ← mul_smul, ← mul_smul, ← mul_smul, ← mul_smul, eq_neg_of_add_eq_zero_left c2,
      eq_neg_of_add_eq_zero_left d2, neg_smul, neg_smul] at h1
    rw [sub_eq_sub_iff_add_eq_add]
    rw [← sub_eq_add_neg, ← sub_eq_add_neg, sub_eq_sub_iff_add_eq_add] at h1
    rw [h1, add_comm]
  have e2 : (g 1 * q1) • B.rep - (g 1 * q3) • b.rep = (g 2 * r1) • C.rep - (g 2 * r3) • c.rep := by
    have h1 : g 1 • Q.rep = g 1 • Q.rep := rfl
    nth_rw 1 [← hq] at h1
    rw [← hq', smul_add, smul_add, ← mul_smul, ← mul_smul, ← mul_smul, ← mul_smul, eq_neg_of_add_eq_zero_left c3,
      eq_neg_of_add_eq_zero_left d3, neg_smul, neg_smul] at h1
    rw [sub_eq_sub_iff_add_eq_add]
    rw [← sub_eq_add_neg, ← sub_eq_add_neg, sub_eq_sub_iff_add_eq_add] at h1
    rw [h1, add_comm]
  have hv : (g 0 * p1) • A.rep - (g 0 * p3) • a.rep ≠ 0 := by
    intro h0
    have z : ∀ {X Y : ℙ K V} {x y : K}, X ≠ Y → x • X.rep - y • Y.rep = 0 → x = 0 := by
      intro X Y x y hXY h
      exact (LinearIndependent.pair_iff.1 (linearIndependent_pair_iff_ne.2 hXY) x (-y)
        (by rw [neg_smul, ← sub_eq_add_neg, h])).1
    have z1 := z hAa h0
    have z2 := z hBb (e1 ▸ h0)
    have z3 := z hCc (e2 ▸ e1 ▸ h0)
    rw [z2, add_zero] at c2
    rw [z3, add_zero] at c3
    rw [z1, zero_add] at c1
    obtain ⟨i, hi⟩ := hg0
    have n1 : g 0 • P.rep = 0 := by rw [← hp, smul_add, ← mul_smul, ← mul_smul, z1, c2]; simp
    have n2 : g 1 • Q.rep = 0 := by rw [← hq, smul_add, ← mul_smul, ← mul_smul, z2, c3]; simp
    have n3 : g 2 • R.rep = 0 := by rw [← hr, smul_add, ← mul_smul, ← mul_smul, z3, c1]; simp
    fin_cases i
    · exact hi ((smul_eq_zero.1 n1).resolve_right P.rep_ne_zero)
    · exact hi ((smul_eq_zero.1 n2).resolve_right Q.rep_ne_zero)
    · exact hi ((smul_eq_zero.1 n3).resolve_right R.rep_ne_zero)
  obtain ⟨u, hu⟩ := exists_smul_eq_mk_rep K _ hv
  have fin : ∀ {X Y : ℙ K V} {x y : K}, X ≠ Y → x • X.rep - y • Y.rep = (g 0 * p1) • A.rep - (g 0 * p3) • a.rep →
      IsCollinear {mk K _ hv, X, Y} := by
    intro X Y x y hXY h
    refine (isCollinear_triple hXY).2 ⟨u * x, -(u * y), ?_⟩
    rw [← hu, ← h, Units.smul_def, smul_sub, neg_smul, mul_smul, mul_smul, sub_eq_add_neg]
  exact ⟨mk K _ hv, fin hAa rfl, fin hBb e1.symm, fin hCc (e1.trans e2).symm⟩

end General

section Plane

variable {K : Type*} [Field K]

/-- The bracket `[u v w]`, i.e. the determinant with rows `u, v, w`. -/
def br (u v w : Fin 3 → K) : K :=
  u 0 * (v 1 * w 2 - v 2 * w 1) + u 1 * (v 2 * w 0 - v 0 * w 2) + u 2 * (v 0 * w 1 - v 1 * w 0)

theorem br_eq_det (u v w : Fin 3 → K) : br u v w = Matrix.det (Matrix.of ![u, v, w]) := by
  rw [Matrix.det_fin_three]; simp [br]; ring

theorem br_eq_dot (u v w : Fin 3 → K) : br u v w = (u ⨯₃ v) ⬝ᵥ w := by
  simp only [br, cross_apply, Matrix.vec3_dotProduct, Matrix.cons_val]; ring

theorem isCollinear_iff_br {x y z : ℙ K (Fin 3 → K)} : IsCollinear {x, y, z} ↔ br x.rep y.rep z.rep = 0 := by
  rw [isCollinear_iff_not_li, br_eq_det, not_iff_comm, ← ne_eq, ← isUnit_iff_ne_zero, ← Matrix.isUnit_iff_isUnit_det]
  exact (Matrix.linearIndependent_rows_iff_isUnit (A := Matrix.of ![x.rep, y.rep, z.rep])).symm

theorem cross_ne {x y : ℙ K (Fin 3 → K)} (h : x ≠ y) : x.rep ⨯₃ y.rep ≠ 0 :=
  crossProduct_ne_zero_iff_linearIndependent.2 (linearIndependent_pair_iff_ne.2 h)

/-- The intersection of two different lines is given by a double cross product. -/
theorem meet_eq {x y z w P : ℙ K (Fin 3 → K)} (hxy : x ≠ y) (hzw : z ≠ w) (hne : ¬ IsCollinear {x, y, z, w})
    (h1 : IsCollinear {P, x, y}) (h2 : IsCollinear {P, z, w}) :
    ∃ s : K, P.rep = s • ((x.rep ⨯₃ y.rep) ⨯₃ (z.rep ⨯₃ w.rep)) := by
  have hN : (x.rep ⨯₃ y.rep) ⨯₃ (z.rep ⨯₃ w.rep) ≠ 0 := by
    intro h0
    apply hne
    rw [cross_cross_eq_smul_sub_smul'] at h0
    have hc : ∀ X : ℙ K (Fin 3 → K), IsCollinear {x, y, X} → X.rep ∈ Submodule.span K {x.rep, y.rep} := fun X hX =>
      (isCollinear_iff_span hxy (by simp) (by simp)).1 hX X (by simp)
    have h3 := LinearIndependent.pair_iff.1 (linearIndependent_pair_iff_ne.2 hzw) ((x.rep ⨯₃ y.rep) ⬝ᵥ w.rep)
      (-(z.rep ⬝ᵥ (x.rep ⨯₃ y.rep))) (by rw [neg_smul, ← sub_eq_add_neg]; exact h0)
    refine (isCollinear_iff_span hxy (by simp) (by simp)).2 ?_
    rintro X (rfl | rfl | rfl | rfl)
    · exact Submodule.subset_span (by simp)
    · exact Submodule.subset_span (by simp)
    · exact hc _ (isCollinear_iff_br.2 (by rw [br_eq_dot, dotProduct_comm]; exact neg_eq_zero.1 h3.2))
    · exact hc _ (isCollinear_iff_br.2 (by rw [br_eq_dot]; exact h3.1))
  have rot : ∀ {X Y : ℙ K (Fin 3 → K)}, IsCollinear {P, X, Y} → (X.rep ⨯₃ Y.rep) ⬝ᵥ P.rep = 0 := by
    intro X Y h
    rw [isCollinear_iff_br] at h
    rw [← br_eq_dot, ← h]; simp only [br]; ring
  have h3 : ((x.rep ⨯₃ y.rep) ⨯₃ (z.rep ⨯₃ w.rep)) ⨯₃ P.rep = 0 := by
    rw [cross_cross_eq_smul_sub_smul, rot h1, rot h2, zero_smul, zero_smul, sub_zero]
  by_contra hcon
  push Not at hcon
  refine crossProduct_ne_zero_iff_linearIndependent.2 ((LinearIndependent.pair_iff' hN).2 fun a ha => ?_) h3
  exact hcon a ha.symm

/-- The bracket identity behind the theorems of Pascal and Pappus. -/
theorem pascal_identity (p₁ p₂ p₃ p₄ p₅ p₆ : Fin 3 → K) :
    br ((p₁ ⨯₃ p₂) ⨯₃ (p₄ ⨯₃ p₅)) ((p₂ ⨯₃ p₃) ⨯₃ (p₅ ⨯₃ p₆)) ((p₃ ⨯₃ p₄) ⨯₃ (p₆ ⨯₃ p₁)) =
      br p₁ p₂ p₄ * br p₁ p₃ p₅ * br p₂ p₃ p₆ * br p₄ p₅ p₆
        - br p₁ p₂ p₃ * br p₁ p₄ p₅ * br p₂ p₄ p₆ * br p₃ p₅ p₆ := by
  simp only [br, cross_apply, Matrix.cons_val]
  ring

theorem br_smul (r s t : K) (u v w : Fin 3 → K) : br (r • u) (s • v) (t • w) = r * s * t * br u v w := by
  simp only [br, Pi.smul_apply, smul_eq_mul]; ring

/-- Q851166, **Pappus's hexagon theorem**, in the projective plane over a field: let `A, B, C` be collinear and
`a, b, c` be collinear. Then the intersections `P = Ab ∩ aB`, `Q = Ac ∩ aC`, `R = Bc ∩ bC` are collinear. For each
intersection the two lines are assumed to be defined and different. -/
theorem pappus {A B C a b c P Q R : ℙ K (Fin 3 → K)} (h : IsCollinear {A, B, C}) (h' : IsCollinear {a, b, c})
    (nAb : A ≠ b) (naB : a ≠ B) (nAc : A ≠ c) (naC : a ≠ C) (nBc : B ≠ c) (nbC : b ≠ C)
    (hP : ¬ IsCollinear {A, b, a, B}) (hQ : ¬ IsCollinear {A, c, a, C}) (hR : ¬ IsCollinear {B, c, b, C})
    (hP1 : IsCollinear {P, A, b}) (hP2 : IsCollinear {P, a, B}) (hQ1 : IsCollinear {Q, A, c})
    (hQ2 : IsCollinear {Q, a, C}) (hR1 : IsCollinear {R, B, c}) (hR2 : IsCollinear {R, b, C}) :
    IsCollinear {P, Q, R} := by
  obtain ⟨s, hs⟩ := meet_eq nAb naB hP hP1 hP2
  obtain ⟨t, ht⟩ := meet_eq nAc naC hQ hQ1 hQ2
  obtain ⟨u, hu⟩ := meet_eq nBc nbC hR hR1 hR2
  rw [isCollinear_iff_br] at h h' ⊢
  -- the hexagon `A b C a B c`
  have key := pascal_identity A.rep b.rep C.rep a.rep B.rep c.rep
  have e1 : (b.rep ⨯₃ C.rep) ⨯₃ (B.rep ⨯₃ c.rep) = (-1 : K) • ((B.rep ⨯₃ c.rep) ⨯₃ (b.rep ⨯₃ C.rep)) := by
    rw [← cross_anticomm, neg_one_smul]
  have e2 : (C.rep ⨯₃ a.rep) ⨯₃ (c.rep ⨯₃ A.rep) = (-1 : K) • ((A.rep ⨯₃ c.rep) ⨯₃ (a.rep ⨯₃ C.rep)) := by
    rw [← cross_anticomm a.rep C.rep, ← cross_anticomm A.rep c.rep, LinearMap.map_neg₂, map_neg, neg_neg,
      ← cross_anticomm, neg_one_smul]
  have e3 : br A.rep C.rep B.rep = 0 := by rw [← neg_eq_zero, ← h]; simp only [br]; ring
  have e4 : br b.rep a.rep c.rep = 0 := by rw [← neg_eq_zero, ← h']; simp only [br]; ring
  rw [e3, e4, e1, e2, ← one_smul K ((A.rep ⨯₃ b.rep) ⨯₃ (a.rep ⨯₃ B.rep)), br_smul] at key
  rw [hs, ht, hu, br_smul]
  have e5 : ∀ x y z : Fin 3 → K, br x y z = - br x z y := fun x y z => by simp only [br]; ring
  rw [e5]
  linear_combination (-s * t * u) * key

/-- The conic `q = 0` contains no line. For a quadratic form in three variables this says that `q` has no linear
factor, i.e. that the conic is not degenerate. -/
def NoLine (q : QuadraticForm K (Fin 3 → K)) : Prop :=
  ∀ X Y : ℙ K (Fin 3 → K), X ≠ Y → ∃ Z, IsCollinear {Z, X, Y} ∧ q Z.rep ≠ 0

theorem quad_comb (q : QuadraticForm K (Fin 3 → K)) (u v : Fin 3 → K) (a b : K) :
    q (a • u + b • v) = a ^ 2 * q u + b ^ 2 * q v + a * b * QuadraticMap.polar q u v := by
  rw [QuadraticMap.map_add q, QuadraticMap.map_smul, QuadraticMap.map_smul, QuadraticMap.polar_smul_left,
    QuadraticMap.polar_smul_right]
  simp only [smul_eq_mul]; ring

/-- Three different points of a nondegenerate conic are not collinear. -/
theorem not_collinear_of_conic {q : QuadraticForm K (Fin 3 → K)} (hq : NoLine q) {x y z : ℙ K (Fin 3 → K)}
    (hxy : x ≠ y) (hxz : x ≠ z) (hyz : y ≠ z) (hx : q x.rep = 0) (hy : q y.rep = 0) (hz : q z.rep = 0) :
    ¬ IsCollinear {x, y, z} := by
  intro h
  obtain ⟨s, t, hst⟩ := (isCollinear_triple hyz).1 h
  have z0 : ∀ {u v : ℙ K (Fin 3 → K)} {s : K}, s • u.rep = v.rep → v = u := by
    intro u v s h
    rw [← v.mk_rep, ← u.mk_rep, mk_eq_mk_iff']; exact ⟨s, h⟩
  have hs : s ≠ 0 := by rintro rfl; exact hxz (z0 (s := t) (by simpa using hst))
  have ht : t ≠ 0 := by rintro rfl; exact hxy (z0 (s := s) (by simpa using hst))
  have h1 := quad_comb q y.rep z.rep s t
  rw [hst, hx, hy, hz] at h1
  have hp : QuadraticMap.polar q y.rep z.rep = 0 := by
    have : s * t * QuadraticMap.polar q y.rep z.rep = 0 := by linear_combination -h1
    exact (mul_eq_zero.1 this).resolve_left (mul_ne_zero hs ht)
  obtain ⟨Z, hZ, hZ'⟩ := hq y z hyz
  obtain ⟨a, b, hab⟩ := (isCollinear_triple hyz).1 hZ
  apply hZ'
  rw [← hab, quad_comb, hy, hz, hp]; ring

/-- Six points of a conic satisfy the bracket condition, provided the first three are a basis. -/
theorem conic_condition {q : QuadraticForm K (Fin 3 → K)} (hq : NoLine q) {p₁ p₂ p₃ p₄ p₅ p₆ : Fin 3 → K}
    (h123 : br p₁ p₂ p₃ ≠ 0) (h1 : q p₁ = 0) (h2 : q p₂ = 0) (h3 : q p₃ = 0) (h4 : q p₄ = 0) (h5 : q p₅ = 0)
    (h6 : q p₆ = 0) :
    br p₁ p₂ p₄ * br p₁ p₃ p₅ * br p₂ p₃ p₆ * br p₄ p₅ p₆
        - br p₁ p₂ p₃ * br p₁ p₄ p₅ * br p₂ p₄ p₆ * br p₃ p₅ p₆ = 0 := by
  have coord : ∀ v : Fin 3 → K, ∃ x y z : K, v = x • p₁ + y • p₂ + z • p₃ := by
    intro v
    refine ⟨br v p₂ p₃ / br p₁ p₂ p₃, br p₁ v p₃ / br p₁ p₂ p₃, br p₁ p₂ v / br p₁ p₂ p₃, ?_⟩
    have : br p₁ p₂ p₃ • v = br v p₂ p₃ • p₁ + br p₁ v p₃ • p₂ + br p₁ p₂ v • p₃ := by
      ext i; fin_cases i <;> simp [br] <;> ring
    rw [div_eq_inv_mul, div_eq_inv_mul, div_eq_inv_mul, mul_smul, mul_smul, mul_smul, ← smul_add, ← smul_add, ← this,
      inv_smul_smul₀ h123]
  obtain ⟨α, hα⟩ : ∃ a, a = QuadraticMap.polar q p₂ p₃ := ⟨_, rfl⟩
  obtain ⟨β, hβ⟩ : ∃ a, a = QuadraticMap.polar q p₁ p₃ := ⟨_, rfl⟩
  obtain ⟨γ, hγ⟩ : ∃ a, a = QuadraticMap.polar q p₁ p₂ := ⟨_, rfl⟩
  have hqv : ∀ x y z : K, q (x • p₁ + y • p₂ + z • p₃) = y * z * α + x * z * β + x * y * γ := by
    intro x y z
    rw [QuadraticMap.map_add q, quad_comb, h1, h2, QuadraticMap.map_smul, h3, QuadraticMap.polar_add_left,
      QuadraticMap.polar_smul_left, QuadraticMap.polar_smul_left, QuadraticMap.polar_smul_right,
      QuadraticMap.polar_smul_right, ← hα, ← hβ, ← hγ]
    simp only [smul_eq_mul]; ring
  obtain ⟨x₄, y₄, z₄, rfl⟩ := coord p₄
  obtain ⟨x₅, y₅, z₅, rfl⟩ := coord p₅
  obtain ⟨x₆, y₆, z₆, rfl⟩ := coord p₆
  rw [hqv] at h4 h5 h6
  -- the determinant of the Veronese coordinates
  obtain ⟨E, hE⟩ : ∃ E, E = y₄ * z₄ * (x₅ * z₅ * (x₆ * y₆) - x₅ * y₅ * (x₆ * z₆))
      - x₄ * z₄ * (y₅ * z₅ * (x₆ * y₆) - x₅ * y₅ * (y₆ * z₆))
      + x₄ * y₄ * (y₅ * z₅ * (x₆ * z₆) - x₅ * z₅ * (y₆ * z₆)) := ⟨_, rfl⟩
  have hE0 : E = 0 := by
    by_contra hne
    have a1 : E * α = 0 := by
      rw [hE]; linear_combination (x₅ * z₅ * (x₆ * y₆) - x₅ * y₅ * (x₆ * z₆)) * h4
        - (x₄ * z₄ * (x₆ * y₆) - x₄ * y₄ * (x₆ * z₆)) * h5 + (x₄ * z₄ * (x₅ * y₅) - x₄ * y₄ * (x₅ * z₅)) * h6
    have a2 : E * β = 0 := by
      rw [hE]; linear_combination -(y₅ * z₅ * (x₆ * y₆) - x₅ * y₅ * (y₆ * z₆)) * h4
        + (y₄ * z₄ * (x₆ * y₆) - x₄ * y₄ * (y₆ * z₆)) * h5 - (y₄ * z₄ * (x₅ * y₅) - x₄ * y₄ * (y₅ * z₅)) * h6
    have a3 : E * γ = 0 := by
      rw [hE]; linear_combination (y₅ * z₅ * (x₆ * z₆) - x₅ * z₅ * (y₆ * z₆)) * h4
        - (y₄ * z₄ * (x₆ * z₆) - x₄ * z₄ * (y₆ * z₆)) * h5 + (y₄ * z₄ * (x₅ * z₅) - x₄ * z₄ * (y₅ * z₅)) * h6
    have b1 := (mul_eq_zero.1 a1).resolve_left hne
    have b2 := (mul_eq_zero.1 a2).resolve_left hne
    have b3 := (mul_eq_zero.1 a3).resolve_left hne
    have hli : LinearIndependent K ![![1, 0, 0], (![0, 1, 0] : Fin 3 → K)] := by
      rw [LinearIndependent.pair_iff]; intro s t h
      exact ⟨by simpa using congrFun h 0, by simpa using congrFun h 1⟩
    have n1 : (![1, 0, 0] : Fin 3 → K) ≠ 0 := by simpa using hli.ne_zero 0
    have n2 : (![0, 1, 0] : Fin 3 → K) ≠ 0 := by simpa using hli.ne_zero 1
    obtain ⟨Z, -, hZ⟩ := hq (mk K _ n1) (mk K _ n2) ((independent_pair_iff_ne _ _).1
      ((independent_mk_iff_LinearIndependent n1 n2).2 hli))
    obtain ⟨x, y, z, hxyz⟩ := coord Z.rep
    apply hZ
    rw [hxyz, hqv, b1, b2, b3]; ring
  have hfac : br p₁ p₂ (x₄ • p₁ + y₄ • p₂ + z₄ • p₃) * br p₁ p₃ (x₅ • p₁ + y₅ • p₂ + z₅ • p₃)
        * br p₂ p₃ (x₆ • p₁ + y₆ • p₂ + z₆ • p₃)
        * br (x₄ • p₁ + y₄ • p₂ + z₄ • p₃) (x₅ • p₁ + y₅ • p₂ + z₅ • p₃) (x₆ • p₁ + y₆ • p₂ + z₆ • p₃)
        - br p₁ p₂ p₃ * br p₁ (x₄ • p₁ + y₄ • p₂ + z₄ • p₃) (x₅ • p₁ + y₅ • p₂ + z₅ • p₃)
          * br p₂ (x₄ • p₁ + y₄ • p₂ + z₄ • p₃) (x₆ • p₁ + y₆ • p₂ + z₆ • p₃)
          * br p₃ (x₅ • p₁ + y₅ • p₂ + z₅ • p₃) (x₆ • p₁ + y₆ • p₂ + z₆ • p₃)
      = br p₁ p₂ p₃ ^ 4 * (z₄ * (-y₅) * x₆ * (x₄ * (y₅ * z₆ - z₅ * y₆) + y₄ * (z₅ * x₆ - x₅ * z₆)
          + z₄ * (x₅ * y₆ - y₅ * x₆)) - (y₄ * z₅ - z₄ * y₅) * (z₄ * x₆ - x₄ * z₆) * (x₅ * y₆ - y₅ * x₆)) := by
    have m1 : ∀ x y z : K, br p₁ p₂ (x • p₁ + y • p₂ + z • p₃) = z * br p₁ p₂ p₃ := by
      intro x y z; simp only [br, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
    have m2 : ∀ x y z : K, br p₁ p₃ (x • p₁ + y • p₂ + z • p₃) = -y * br p₁ p₂ p₃ := by
      intro x y z; simp only [br, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
    have m3 : ∀ x y z : K, br p₂ p₃ (x • p₁ + y • p₂ + z • p₃) = x * br p₁ p₂ p₃ := by
      intro x y z; simp only [br, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
    have m0 : ∀ x y z x' y' z' x'' y'' z'' : K, br (x • p₁ + y • p₂ + z • p₃) (x' • p₁ + y' • p₂ + z' • p₃)
        (x'' • p₁ + y'' • p₂ + z'' • p₃) = (x * (y' * z'' - z' * y'') + y * (z' * x'' - x' * z'')
          + z * (x' * y'' - y' * x'')) * br p₁ p₂ p₃ := by
      intro x y z x' y' z' x'' y'' z''; simp only [br, Pi.add_apply, Pi.smul_apply, smul_eq_mul]; ring
    have m4 : ∀ x' y' z' x'' y'' z'' : K, br p₁ (x' • p₁ + y' • p₂ + z' • p₃)
        (x'' • p₁ + y'' • p₂ + z'' • p₃) = (y' * z'' - z' * y'') * br p₁ p₂ p₃ := by
      intro x' y' z' x'' y'' z''; have := m0 1 0 0 x' y' z' x'' y'' z''; simpa using this
    have m5 : ∀ x' y' z' x'' y'' z'' : K, br p₂ (x' • p₁ + y' • p₂ + z' • p₃)
        (x'' • p₁ + y'' • p₂ + z'' • p₃) = (z' * x'' - x' * z'') * br p₁ p₂ p₃ := by
      intro x' y' z' x'' y'' z''; have := m0 0 1 0 x' y' z' x'' y'' z''; simpa using this
    have m6 : ∀ x' y' z' x'' y'' z'' : K, br p₃ (x' • p₁ + y' • p₂ + z' • p₃)
        (x'' • p₁ + y'' • p₂ + z'' • p₃) = (x' * y'' - y' * x'') * br p₁ p₂ p₃ := by
      intro x' y' z' x'' y'' z''; have := m0 0 0 1 x' y' z' x'' y'' z''; simpa using this
    rw [m1, m2, m3, m0, m4, m5, m6]; ring
  rw [hfac]
  rw [hE] at hE0
  first
    | linear_combination br p₁ p₂ p₃ ^ 4 * hE0
    | linear_combination -br p₁ p₂ p₃ ^ 4 * hE0

/-- Q899002, **Pascal's theorem**, in the projective plane over a field: let `p 0, …, p 5` be six different points of
a nondegenerate conic `q = 0` (a conic that contains no line). Then the three intersections `P, Q, R` of opposite
sides of the hexagon `p 0 p 1 p 2 p 3 p 4 p 5` are collinear. -/
theorem pascal {q : QuadraticForm K (Fin 3 → K)} (hq : NoLine q) {p : Fin 6 → ℙ K (Fin 3 → K)}
    (hp : Function.Injective p) (hc : ∀ i, q (p i).rep = 0) {P Q R : ℙ K (Fin 3 → K)}
    (hP1 : IsCollinear {P, p 0, p 1}) (hP2 : IsCollinear {P, p 3, p 4})
    (hQ1 : IsCollinear {Q, p 1, p 2}) (hQ2 : IsCollinear {Q, p 4, p 5})
    (hR1 : IsCollinear {R, p 2, p 3}) (hR2 : IsCollinear {R, p 5, p 0}) : IsCollinear {P, Q, R} := by
  have nc : ∀ i j k, i ≠ j → i ≠ k → j ≠ k → ¬ IsCollinear {p i, p j, p k} := fun i j k h1 h2 h3 =>
    not_collinear_of_conic hq (hp.ne h1) (hp.ne h2) (hp.ne h3) (hc i) (hc j) (hc k)
  have nl : ∀ i j k l, i ≠ j → i ≠ k → j ≠ k → ¬ IsCollinear {p i, p j, p k, p l} := fun i j k l h1 h2 h3 h =>
    nc i j k h1 h2 h3 (isCollinear_subset _ _ (by
      intro x hx; simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx ⊢; tauto) h)
  obtain ⟨s, hs⟩ := meet_eq (hp.ne (by decide)) (hp.ne (by decide))
    (nl 0 1 3 4 (by decide) (by decide) (by decide)) hP1 hP2
  obtain ⟨t, ht⟩ := meet_eq (hp.ne (by decide)) (hp.ne (by decide))
    (nl 1 2 4 5 (by decide) (by decide) (by decide)) hQ1 hQ2
  obtain ⟨u, hu⟩ := meet_eq (hp.ne (by decide)) (hp.ne (by decide))
    (nl 2 3 5 0 (by decide) (by decide) (by decide)) hR1 hR2
  have h123 : br (p 0).rep (p 1).rep (p 2).rep ≠ 0 := fun h =>
    nc 0 1 2 (by decide) (by decide) (by decide) (isCollinear_iff_br.2 h)
  rw [isCollinear_iff_br, hs, ht, hu, br_smul, pascal_identity,
    conic_condition hq h123 (hc 0) (hc 1) (hc 2) (hc 3) (hc 4) (hc 5), mul_zero]

/-- A quadratic form in three variables with nondegenerate polar form (an invertible symmetric matrix, when `2 ≠ 0`)
satisfies `NoLine`. -/
theorem noLine_of_nondegenerate {q : QuadraticForm K (Fin 3 → K)}
    (hnd : ∀ v, (∀ w, QuadraticMap.polar q v w = 0) → v = 0) : NoLine q := by
  intro X Y hXY
  by_contra hcon
  push Not at hcon
  have hz : ∀ v ∈ Submodule.span K {X.rep, Y.rep}, q v = 0 := by
    intro v hv
    by_cases h0 : v = 0
    · rw [h0, QuadraticMap.map_zero]
    obtain ⟨u, hu⟩ := exists_smul_eq_mk_rep K v h0
    have h1 := hcon (mk K v h0) ((isCollinear_triple hXY).2 (Submodule.mem_span_pair.1
      (by rw [← hu]; exact Submodule.smul_mem _ (u : K) hv)))
    rw [← hu, Units.smul_def, QuadraticMap.map_smul, smul_eq_mul] at h1
    exact (mul_eq_zero.1 h1).resolve_left (mul_ne_zero u.ne_zero u.ne_zero)
  have mX : X.rep ∈ Submodule.span K {X.rep, Y.rep} := Submodule.subset_span (by simp)
  have mY : Y.rep ∈ Submodule.span K {X.rep, Y.rep} := Submodule.subset_span (by simp)
  have hpol : ∀ v ∈ Submodule.span K {X.rep, Y.rep}, ∀ w ∈ Submodule.span K {X.rep, Y.rep},
      QuadraticMap.polar q v w = 0 := by
    intro v hv w hw
    rw [QuadraticMap.polar, hz _ (add_mem hv hw), hz _ hv, hz _ hw]; ring
  -- a vector outside the plane spanned by `X` and `Y`
  obtain ⟨w, hw⟩ : ∃ w, br X.rep Y.rep w ≠ 0 := by
    by_contra h
    push Not at h
    exact cross_ne hXY (dotProduct_eq_zero _ (fun w => by rw [← br_eq_dot]; exact h w))
  have dec : ∀ v : Fin 3 → K, ∃ m ∈ Submodule.span K {X.rep, Y.rep}, ∃ z : K, v = m + z • w := by
    intro v
    refine ⟨(br X.rep Y.rep w)⁻¹ • (br v Y.rep w • X.rep + br X.rep v w • Y.rep), Submodule.smul_mem _ _
      (Submodule.mem_span_pair.2 ⟨_, _, rfl⟩), (br X.rep Y.rep w)⁻¹ * br X.rep Y.rep v, ?_⟩
    rw [mul_smul, ← smul_add, eq_inv_smul_iff₀ hw]
    ext i; fin_cases i <;> simp [br] <;> ring
  have rad : ∀ v ∈ Submodule.span K {X.rep, Y.rep}, QuadraticMap.polar q v w = 0 → v = 0 := by
    intro v hv h
    refine hnd v fun x => ?_
    obtain ⟨m, hm, z, rfl⟩ := dec x
    rw [QuadraticMap.polar_add_right, QuadraticMap.polar_smul_right, h, hpol v hv m hm]; simp
  have hli := LinearIndependent.pair_iff.1 (linearIndependent_pair_iff_ne.2 hXY)
  have h1 := rad (QuadraticMap.polar q Y.rep w • X.rep + (-QuadraticMap.polar q X.rep w) • Y.rep)
    (Submodule.mem_span_pair.2 ⟨_, _, rfl⟩) (by
      rw [QuadraticMap.polar_add_left, QuadraticMap.polar_smul_left, QuadraticMap.polar_smul_left]
      simp only [smul_eq_mul]; ring)
  exact X.rep_ne_zero (rad _ mX (neg_eq_zero.1 (hli _ _ h1).2))

/-- The conic `x y + y z + z x = 0` is nondegenerate if `2 ≠ 0`, so the hypotheses of `pascal` can be satisfied. -/
theorem exists_noLine (h2 : (2 : K) ≠ 0) : ∃ q : QuadraticForm K (Fin 3 → K), NoLine q ∧
    q ![1, 0, 0] = 0 ∧ q ![0, 1, 0] = 0 ∧ q ![0, 0, 1] = 0 := by
  let pr : Fin 3 → (Fin 3 → K) →ₗ[K] K := fun i => LinearMap.proj i
  refine ⟨QuadraticMap.linMulLin (pr 0) (pr 1) + QuadraticMap.linMulLin (pr 1) (pr 2)
    + QuadraticMap.linMulLin (pr 2) (pr 0), noLine_of_nondegenerate fun v hv => ?_, ?_, ?_, ?_⟩
  · have e0 := hv ![1, 0, 0]
    have e1 := hv ![0, 1, 0]
    have e2 := hv ![0, 0, 1]
    simp [QuadraticMap.polar, pr, Matrix.vecHead, Matrix.vecTail] at e0 e1 e2
    have g0 : v 1 + v 2 = 0 := by linear_combination e0
    have g1 : v 0 + v 2 = 0 := by linear_combination e1
    have g2 : v 0 + v 1 = 0 := by linear_combination e2
    have k0 : v 0 = 0 := (mul_eq_zero.1 (show 2 * v 0 = 0 by linear_combination g1 + g2 - g0)).resolve_left h2
    have k1 : v 1 = 0 := by linear_combination g2 - k0
    have k2 : v 2 = 0 := by linear_combination g1 - k0
    ext i; fin_cases i <;> simp [k0, k1, k2]
  all_goals simp [pr]

end Plane

end Thousand.GeometryProjective
