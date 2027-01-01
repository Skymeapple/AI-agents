import Thousand.GeometryProjective

/-! # Brianchon's theorem

The dual of Pascal's theorem; the tangent at a point `p` of the conic `q = 0` is the polar line of `p`. -/

namespace Thousand.Brianchon

open Projectivization Module Thousand.GeometryProjective
open scoped LinearAlgebra.Projectivization

variable {K : Type*} [Field K]

/-- `X` lies on the polar line of `p` with respect to the conic `q = 0`; for a point `p` of the conic this is the
tangent at `p`. -/
def OnPolar (q : QuadraticForm K (Fin 3 → K)) (p X : ℙ K (Fin 3 → K)) : Prop := QuadraticMap.polar q p.rep X.rep = 0

/-- The tangent at a point `p` of a nondegenerate conic meets the conic only in `p`. -/
theorem tangent_meets_once {q : QuadraticForm K (Fin 3 → K)} (hq : NoLine q) {p X : ℙ K (Fin 3 → K)}
    (hp : q p.rep = 0) (hX : q X.rep = 0) (h : OnPolar q p X) : X = p := by
  by_contra hne
  obtain ⟨Z, hZ, hZ'⟩ := hq p X (Ne.symm hne)
  obtain ⟨a, b, hab⟩ := (isCollinear_triple (Ne.symm hne)).1 hZ
  apply hZ'
  have h' : QuadraticMap.polar q p.rep X.rep = 0 := h
  rw [← hab, quad_comb, hp, hX, h']; ring

/-- Two linear equations in the plane have a common solution. -/
theorem exists_zero (f g : (Fin 3 → K) →ₗ[K] K) : ∃ X : ℙ K (Fin 3 → K), f X.rep = 0 ∧ g X.rep = 0 := by
  have h : LinearMap.ker (f.prod g) ≠ ⊥ := LinearMap.ker_ne_bot_of_finrank_lt (by simp)
  obtain ⟨x, hx, hx0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h
  obtain ⟨u, hu⟩ := exists_smul_eq_mk_rep K x hx0
  rw [LinearMap.mem_ker, LinearMap.prod_apply, Prod.mk_eq_zero] at hx
  refine ⟨mk K x hx0, ?_, ?_⟩ <;> rw [← hu, Units.smul_def, map_smul]
  · rw [show f x = 0 from hx.1, smul_zero]
  · rw [show g x = 0 from hx.2, smul_zero]

/-- The linear form of the line through two points. -/
def lineForm (x y : Fin 3 → K) : (Fin 3 → K) →ₗ[K] K where
  toFun X := br X x y
  map_add' := by intro a b; simp only [br, Pi.add_apply]; ring
  map_smul' := by intro a b; simp only [br, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring

/-- The polar line of a point is a line (and not the whole plane), if the conic is nondegenerate, has two points, and the
characteristic is not 2. -/
theorem collinear_of_polar (h2 : (2 : K) ≠ 0) {q : QuadraticForm K (Fin 3 → K)} (hq : NoLine q)
    {a b : ℙ K (Fin 3 → K)} (hab : a ≠ b) (ha : q a.rep = 0) (hb : q b.rep = 0) {P X Y Z : ℙ K (Fin 3 → K)}
    (hX : OnPolar q P X) (hY : OnPolar q P Y) (hZ : OnPolar q P Z) : IsCollinear {X, Y, Z} := by
  have hne : LinearMap.ker (QuadraticMap.polarBilin q P.rep) ≠ ⊤ := by
    intro h
    have h0 : ∀ v, QuadraticMap.polar q P.rep v = 0 := fun v => by
      have : v ∈ LinearMap.ker (QuadraticMap.polarBilin q P.rep) := by rw [h]; trivial
      exact this
    have hP : q P.rep = 0 := by
      have := h0 P.rep
      rw [QuadraticMap.polar_self, two_nsmul, ← two_mul] at this
      exact (mul_eq_zero.1 this).resolve_left h2
    exact hab ((tangent_meets_once hq hP ha (h0 _)).trans (tangent_meets_once hq hP hb (h0 _)).symm)
  refine isCollinear_iff_rep.2 ⟨LinearMap.ker (QuadraticMap.polarBilin q P.rep), inferInstance, ?_, ?_⟩
  · have := Submodule.finrank_lt hne
    rw [finrank_fin_fun] at this; omega
  · rintro W (rfl | rfl | rfl)
    · exact hX
    · exact hY
    · exact hZ

/-- Q119450, **Brianchon's theorem**, in the projective plane over a field of characteristic not 2: let a hexagon with
vertices `V 0, …, V 5` be circumscribed about a nondegenerate conic `q = 0`, i.e. its sides are the tangents at six
different points `p 0, …, p 5` of the conic, and `V i` lies on the tangents at `p i` and `p (i + 1)`. Then the three
diagonals `V 0 V 3`, `V 1 V 4`, `V 2 V 5` that join opposite vertices pass through one point `O`. -/
theorem brianchon (h2 : (2 : K) ≠ 0) {q : QuadraticForm K (Fin 3 → K)} (hq : NoLine q)
    {p V : Fin 6 → ℙ K (Fin 3 → K)} (hp : Function.Injective p) (hc : ∀ i, q (p i).rep = 0)
    (hV : ∀ i, OnPolar q (p i) (V i)) (hV' : ∀ i, OnPolar q (p (i + 1)) (V i)) :
    (V 0 ≠ V 3 ∧ V 1 ≠ V 4 ∧ V 2 ≠ V 5) ∧
      ∃ O, IsCollinear {O, V 0, V 3} ∧ IsCollinear {O, V 1, V 4} ∧ IsCollinear {O, V 2, V 5} := by
  have symm : ∀ {X Y}, OnPolar q X Y → OnPolar q Y X := fun h => by
    rw [OnPolar, QuadraticMap.polar_comm]; exact h
  have h01 : p 0 ≠ p 1 := hp.ne (by decide)
  have nc : ∀ i j k, i ≠ j → i ≠ k → j ≠ k → ¬ IsCollinear {p i, p j, p k} := fun i j k h1 h2 h3 =>
    not_collinear_of_conic hq (hp.ne h1) (hp.ne h2) (hp.ne h3) (hc i) (hc j) (hc k)
  refine ⟨⟨fun h => ?_, fun h => ?_, fun h => ?_⟩, ?_⟩
  · exact nc 0 1 3 (by decide) (by decide) (by decide) (collinear_of_polar h2 hq h01 (hc 0) (hc 1)
      (symm (hV 0)) (symm (hV' 0)) (h ▸ symm (hV 3)))
  · exact nc 1 2 4 (by decide) (by decide) (by decide) (collinear_of_polar h2 hq h01 (hc 0) (hc 1)
      (symm (hV 1)) (symm (hV' 1)) (h ▸ symm (hV 4)))
  · exact nc 2 3 5 (by decide) (by decide) (by decide) (collinear_of_polar h2 hq h01 (hc 0) (hc 1)
      (symm (hV 2)) (symm (hV' 2)) (h ▸ symm (hV 5)))
  obtain ⟨P, hP1, hP2⟩ := exists_zero (lineForm (p 0).rep (p 1).rep) (lineForm (p 3).rep (p 4).rep)
  obtain ⟨Q, hQ1, hQ2⟩ := exists_zero (lineForm (p 1).rep (p 2).rep) (lineForm (p 4).rep (p 5).rep)
  obtain ⟨R, hR1, hR2⟩ := exists_zero (lineForm (p 2).rep (p 3).rep) (lineForm (p 5).rep (p 0).rep)
  have hcol := pascal hq hp hc (isCollinear_iff_br.2 hP1) (isCollinear_iff_br.2 hP2) (isCollinear_iff_br.2 hQ1)
    (isCollinear_iff_br.2 hQ2) (isCollinear_iff_br.2 hR1) (isCollinear_iff_br.2 hR2)
  obtain ⟨M, -, hM, hMem⟩ := isCollinear_iff_rep.1 hcol
  -- the pole of the line `P Q R`
  have hker : LinearMap.ker ((QuadraticMap.polarBilin q).flip.compr₂ (LinearMap.id) |>.compl₁₂ LinearMap.id M.subtype) ≠ ⊥ :=
    LinearMap.ker_ne_bot_of_finrank_lt (by
      rw [finrank_linearMap, finrank_self, mul_one, finrank_fin_fun]; omega)
  obtain ⟨o, ho, ho0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hker
  obtain ⟨u, hu⟩ := exists_smul_eq_mk_rep K o ho0
  have hO : ∀ X : ℙ K (Fin 3 → K), X.rep ∈ M → OnPolar q X (mk K o ho0) := by
    intro X hX
    have h1 : QuadraticMap.polar q X.rep o = 0 := by
      have := LinearMap.congr_fun (LinearMap.mem_ker.1 ho) ⟨X.rep, hX⟩
      simpa using this
    rw [OnPolar, ← hu, Units.smul_def, QuadraticMap.polar_smul_right, h1, smul_zero]
  have hline : ∀ {X a b W : ℙ K (Fin 3 → K)}, a ≠ b → IsCollinear {X, a, b} → OnPolar q a W → OnPolar q b W →
      OnPolar q X W := by
    intro X a b W hab h h1 h2
    obtain ⟨s, t, hst⟩ := (isCollinear_triple hab).1 h
    have h1' : QuadraticMap.polar q a.rep W.rep = 0 := h1
    have h2' : QuadraticMap.polar q b.rep W.rep = 0 := h2
    rw [OnPolar, ← hst, QuadraticMap.polar_add_left, QuadraticMap.polar_smul_left, QuadraticMap.polar_smul_left, h1', h2']
    simp
  refine ⟨mk K o ho0, ?_, ?_, ?_⟩
  · exact collinear_of_polar h2 hq h01 (hc 0) (hc 1) (hO P (hMem P (by simp)))
      (hline h01 (isCollinear_iff_br.2 hP1) (hV 0) (hV' 0))
      (hline (hp.ne (by decide)) (isCollinear_iff_br.2 hP2) (hV 3) (hV' 3))
  · exact collinear_of_polar h2 hq h01 (hc 0) (hc 1) (hO Q (hMem Q (by simp)))
      (hline (hp.ne (by decide)) (isCollinear_iff_br.2 hQ1) (hV 1) (hV' 1))
      (hline (hp.ne (by decide)) (isCollinear_iff_br.2 hQ2) (hV 4) (hV' 4))
  · exact collinear_of_polar h2 hq h01 (hc 0) (hc 1) (hO R (hMem R (by simp)))
      (hline (hp.ne (by decide)) (isCollinear_iff_br.2 hR1) (hV 2) (hV' 2))
      (hline (hp.ne (by decide)) (isCollinear_iff_br.2 hR2) (hV 5) (hV' 5))

end Thousand.Brianchon
