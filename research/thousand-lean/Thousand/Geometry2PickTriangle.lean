import Thousand.Geometry2PickParity
import Mathlib.LinearAlgebra.FreeModule.Finite.CardQuotient
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Measure.Lebesgue.Integral
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-! # Lattice triangles -/

namespace Thousand.Pick

open MeasureTheory

/-- Twice the signed area of the triangle `a b x`. -/
def o {R : Type*} [CommRing R] (a b x : R × R) : R := (b.1 - a.1) * (x.2 - a.2) - (b.2 - a.2) * (x.1 - a.1)

theorem o_cyc {R : Type*} [CommRing R] (a b c : R × R) : o b c a = o a b c := by unfold o; ring
theorem o_sum {R : Type*} [CommRing R] (a b c x : R × R) : o a b x + o b c x + o c a x = o a b c := by unfold o; ring
theorem o_swap {R : Type*} [CommRing R] (a b c : R × R) : o a c b = -o a b c := by unfold o; ring

/-- The edges of a triangle. -/
def tri (a b c : Pt) : List Ed := [(a, b), (b, c), (c, a)]

theorem bd_tri {a b c x : Pt} : x ∈ bd (tri a b c) ↔ x ∈ seg (a, b) ∨ x ∈ seg (b, c) ∨ x ∈ seg (c, a) := by simp [bd, tri]

theorem cl_tri (a b c : Pt) : Cl (tri a b c) := fun f => by
  simp only [tri, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  linear_combination two_eq (f a) + two_eq (f b) + two_eq (f c)

theorem o_seg {a b c x : Pt} (hx : x ∈ seg (a, b)) : ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ o a b x = 0 ∧ o b c x = (1 - t) * o a b c ∧
    o c a x = t * o a b c := by
  obtain ⟨t, t0, t1, h1, h2⟩ := mem_seg.1 hx
  simp only at h1 h2
  refine ⟨t, t0, t1, ?_, ?_, ?_⟩ <;> unfold o <;> rw [h1, h2] <;> ring

theorem seg_of_o {a b c x : Pt} (hD : 0 < o a b c) (h1 : o a b x = 0) (h2 : 0 ≤ o b c x) (h3 : 0 ≤ o c a x) :
    x ∈ seg (a, b) := by
  have hs := o_sum a b c x
  refine mem_seg.2 ⟨o c a x / o a b c, div_nonneg h3 hD.le, by rw [div_le_one hD]; linarith, ?_, ?_⟩
  · simp only
    have : (x.1 - a.1) * o a b c = o c a x * (b.1 - a.1) + o a b x * (c.1 - a.1) := by unfold o; ring
    rw [h1, zero_mul, add_zero] at this
    rw [div_mul_eq_mul_div, ← this, mul_div_cancel_right₀ _ hD.ne']; ring
  · simp only
    have : (x.2 - a.2) * o a b c = o c a x * (b.2 - a.2) + o a b x * (c.2 - a.2) := by unfold o; ring
    rw [h1, zero_mul, add_zero] at this
    rw [div_mul_eq_mul_div, ← this, mul_div_cancel_right₀ _ hD.ne']; ring

theorem mem_bd_tri {a b c x : Pt} (hD : 0 < o a b c) : x ∈ bd (tri a b c) ↔
    (0 ≤ o a b x ∧ 0 ≤ o b c x ∧ 0 ≤ o c a x) ∧ (o a b x = 0 ∨ o b c x = 0 ∨ o c a x = 0) := by
  have hD1 : 0 < o b c a := by rwa [o_cyc]
  have hD2 : 0 < o c a b := by rwa [o_cyc, o_cyc]
  rw [bd_tri]
  constructor
  · rintro (h | h | h)
    · obtain ⟨t, t0, t1, h1, h2, h3⟩ := o_seg (c := c) h
      exact ⟨⟨h1.ge, by rw [h2]; exact mul_nonneg (by linarith) hD.le, by rw [h3]; exact mul_nonneg t0 hD.le⟩, .inl h1⟩
    · obtain ⟨t, t0, t1, h1, h2, h3⟩ := o_seg (c := a) h
      exact ⟨⟨by rw [h3]; exact mul_nonneg t0 hD1.le, h1.ge, by rw [h2]; exact mul_nonneg (by linarith) hD1.le⟩, .inr (.inl h1)⟩
    · obtain ⟨t, t0, t1, h1, h2, h3⟩ := o_seg (c := b) h
      exact ⟨⟨by rw [h2]; exact mul_nonneg (by linarith) hD2.le, by rw [h3]; exact mul_nonneg t0 hD2.le, h1.ge⟩, .inr (.inr h1)⟩
  · rintro ⟨⟨h1, h2, h3⟩, h | h | h⟩
    · exact .inl (seg_of_o hD h h2 h3)
    · exact .inr (.inl (seg_of_o hD1 h h3 h1))
    · exact .inr (.inr (seg_of_o hD2 h h1 h2))

theorem par_tri_zero_aux {a b c x : Pt} (hD : 0 < o a b c) (h : o a b x < 0) : par (tri a b c) x = 0 := by
  refine par_half (cl_tri a b c) (g := (-(b.2 - a.2), b.1 - a.1)) ?_
  have e1 : ∀ y, lin (-(b.2 - a.2), b.1 - a.1) y = o a b y + lin (-(b.2 - a.2), b.1 - a.1) a := fun y => by
    unfold lin o; ring
  have e2 : o a b a = 0 := by unfold o; ring
  have e3 : o a b b = 0 := by unfold o; ring
  have k : ∀ y, 0 ≤ o a b y → lin (-(b.2 - a.2), b.1 - a.1) x < lin (-(b.2 - a.2), b.1 - a.1) y := fun y hy => by
    rw [e1 x, e1 y]; linarith
  have ka := k a e2.ge
  have kb := k b e3.ge
  have kc := k c hD.le
  simp only [tri, List.mem_cons, List.not_mem_nil, or_false]
  rintro e (rfl | rfl | rfl)
  exacts [⟨ka, kb⟩, ⟨kb, kc⟩, ⟨kc, ka⟩]

theorem par_tri_rot (a b c x : Pt) : par (tri a b c) x = par (tri b c a) x :=
  par_perm (List.perm_append_comm (l₁ := [(a, b)]) (l₂ := [(b, c), (c, a)])) x

theorem par_tri_zero {a b c x : Pt} (hD : 0 < o a b c) (h : o a b x < 0 ∨ o b c x < 0 ∨ o c a x < 0) :
    par (tri a b c) x = 0 := by
  rcases h with h | h | h
  · exact par_tri_zero_aux hD h
  · rw [par_tri_rot]; exact par_tri_zero_aux (by rwa [o_cyc]) h
  · rw [par_tri_rot, par_tri_rot]; exact par_tri_zero_aux (by rwa [o_cyc, o_cyc]) h

theorem par_tri_one {a b c x : Pt} (h1 : 0 < o a b x) (h2 : 0 < o b c x) (h3 : 0 < o c a x) : par (tri a b c) x = 1 := by
  have hW : ∀ a b : Pt, 0 < o a b x → (Up (a, b) x ∧ 0 < W (a, b) x ↔ a.2 ≤ x.2 ∧ ¬ b.2 ≤ x.2) := by
    intro a b h
    have e : W (a, b) x = o a b x * (b.2 - a.2) := by unfold W o; ring
    rw [e, mul_pos_iff_of_pos_left h]
    simp only [Up, not_le]
    constructor
    · rintro ⟨h4 | h4, h5⟩
      · exact h4
      · linarith [h4.1, h4.2]
    · intro h4; exact ⟨.inl h4, by linarith [h4.1, h4.2]⟩
  have hs := o_sum a b c x
  have hx : x.2 * (o a b x + o b c x + o c a x) = o b c x * a.2 + o c a x * b.2 + o a b x * c.2 := by unfold o; ring
  simp only [tri, par, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, cr_eq, hW a b h1, hW b c h2, hW c a h3]
  by_cases ha : a.2 ≤ x.2 <;> by_cases hb : b.2 ≤ x.2 <;> by_cases hc : c.2 ≤ x.2 <;> simp [ha, hb, hc]
  · -- all below
    have k1 := mul_nonneg h2.le (sub_nonneg.2 ha)
    have k2 := mul_nonneg h3.le (sub_nonneg.2 hb)
    have k3 := mul_nonneg h1.le (sub_nonneg.2 hc)
    have k4 : o b c x * (x.2 - a.2) = 0 := by linarith
    have k5 : o c a x * (x.2 - b.2) = 0 := by linarith
    have k6 := (mul_eq_zero.1 k4).resolve_left h2.ne'
    have k7 := (mul_eq_zero.1 k5).resolve_left h3.ne'
    have : o a b x = 0 := by unfold o; rw [k6, show b.2 - a.2 = 0 by linarith]; ring
    linarith
  · rw [not_le] at ha hb hc
    have := mul_pos h2 (sub_pos.2 ha)
    have := mul_pos h3 (sub_pos.2 hb)
    have := mul_pos h1 (sub_pos.2 hc)
    linarith

/-- The interior of a closed polygon: the points not on the polygon for which the number of crossings is odd. -/
def inn (K : List Ed) : Set Pt := {x | x ∉ bd K ∧ par K x = 1}

theorem mem_inn_tri {a b c x : Pt} (hD : 0 < o a b c) : x ∈ inn (tri a b c) ↔ 0 < o a b x ∧ 0 < o b c x ∧ 0 < o c a x := by
  constructor
  · rintro ⟨h1, h2⟩
    rw [mem_bd_tri hD] at h1
    by_cases h : o a b x < 0 ∨ o b c x < 0 ∨ o c a x < 0
    · rw [par_tri_zero hD h] at h2; exact absurd h2 (by decide)
    · simp only [not_or, not_lt] at h
      have h3 : ¬ (o a b x = 0 ∨ o b c x = 0 ∨ o c a x = 0) := fun h' => h1 ⟨h, h'⟩
      simp only [not_or] at h3
      exact ⟨lt_of_le_of_ne h.1 (Ne.symm h3.1), lt_of_le_of_ne h.2.1 (Ne.symm h3.2.1), lt_of_le_of_ne h.2.2 (Ne.symm h3.2.2)⟩
  · rintro ⟨h1, h2, h3⟩
    refine ⟨fun h => ?_, par_tri_one h1 h2 h3⟩
    rcases ((mem_bd_tri hD).1 h).2 with h | h | h <;> linarith

/-! ### Area -/

/-- The linear map with the columns `u`, `v`. -/
noncomputable def lm {R : Type*} [CommRing R] (u v : R × R) : R × R →ₗ[R] R × R :=
  Matrix.toLin (Module.Basis.finTwoProd R) (Module.Basis.finTwoProd R) !![u.1, v.1; u.2, v.2]

theorem lm_apply {R : Type*} [CommRing R] (u v x : R × R) :
    lm u v x = (u.1 * x.1 + v.1 * x.2, u.2 * x.1 + v.2 * x.2) := Matrix.toLin_finTwoProd_apply _ _ _ _ _

theorem lm_det {R : Type*} [CommRing R] (u v : R × R) : LinearMap.det (lm u v) = u.1 * v.2 - v.1 * u.2 := by
  rw [lm, LinearMap.det_toLin, Matrix.det_fin_two_of]

theorem volume_std : volume {x : Pt | 0 < x.1 ∧ 0 < x.2 ∧ x.1 + x.2 < 1} = ENNReal.ofReal (1 / 2) := by
  have h : {x : Pt | 0 < x.1 ∧ 0 < x.2 ∧ x.1 + x.2 < 1} = regionBetween (fun _ => 0) (fun t => 1 - t) (Set.Ioo 0 1) := by
    ext x; simp only [regionBetween, Set.mem_setOf_eq, Set.mem_Ioo]
    constructor
    · rintro ⟨h1, h2, h3⟩; exact ⟨⟨h1, by linarith⟩, h2, by linarith⟩
    · rintro ⟨⟨h1, -⟩, h2, h3⟩; exact ⟨h1, h2, by linarith⟩
  have i1 : IntegrableOn (fun _ : ℝ => (0 : ℝ)) (Set.Ioo 0 1) := integrableOn_zero
  have i2 : IntegrableOn (fun t : ℝ => 1 - t) (Set.Ioo 0 1) :=
    ((continuous_const.sub continuous_id).integrableOn_Icc (a := 0) (b := 1)).mono_set Set.Ioo_subset_Icc_self
  rw [h, Measure.volume_eq_prod, volume_regionBetween_eq_integral i1 i2 measurableSet_Ioo (fun x hx => by linarith [hx.2])]
  congr 1
  rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le zero_le_one]
  simp only [Pi.sub_apply, sub_zero]
  rw [intervalIntegral.integral_sub (by simp) (by simp), integral_id]; norm_num

theorem volume_tri {a b c : Pt} (hD : 0 < o a b c) :
    volume {x : Pt | 0 < o a b x ∧ 0 < o b c x ∧ 0 < o c a x} = ENNReal.ofReal (o a b c / 2) := by
  have h : {x : Pt | 0 < o a b x ∧ 0 < o b c x ∧ 0 < o c a x} =
      (fun x => a + x) '' (lm (b - a) (c - a) '' {x : Pt | 0 < x.1 ∧ 0 < x.2 ∧ x.1 + x.2 < 1}) := by
    ext x
    simp only [Set.mem_image, Set.mem_setOf_eq, exists_exists_and_eq_and]
    constructor
    · rintro ⟨h1, h2, h3⟩
      have hs := o_sum a b c x
      refine ⟨(o c a x / o a b c, o a b x / o a b c), ⟨div_pos h3 hD, div_pos h1 hD, ?_⟩, ?_⟩
      · simp only; rw [← add_div, div_lt_one hD]; linarith
      · rw [lm_apply]
        have hD' := hD.ne'
        ext
        · simp only [Prod.fst_add, Prod.fst_sub]; field_simp; unfold o; ring
        · simp only [Prod.snd_add, Prod.snd_sub]; field_simp; unfold o; ring
    · rintro ⟨y, ⟨h1, h2, h3⟩, rfl⟩
      have e1 : o a b (a + lm (b - a) (c - a) y) = y.2 * o a b c := by
        rw [lm_apply]; unfold o; simp only [Prod.fst_add, Prod.fst_sub, Prod.snd_add, Prod.snd_sub]; ring
      have e2 : o b c (a + lm (b - a) (c - a) y) = (1 - y.1 - y.2) * o a b c := by
        rw [lm_apply]; unfold o; simp only [Prod.fst_add, Prod.fst_sub, Prod.snd_add, Prod.snd_sub]; ring
      have e3 : o c a (a + lm (b - a) (c - a) y) = y.1 * o a b c := by
        rw [lm_apply]; unfold o; simp only [Prod.fst_add, Prod.fst_sub, Prod.snd_add, Prod.snd_sub]; ring
      rw [e1, e2, e3]
      exact ⟨mul_pos h2 hD, mul_pos (by linarith) hD, mul_pos h1 hD⟩
  have : (volume : Measure (ℝ × ℝ)).IsAddLeftInvariant := by rw [Measure.volume_eq_prod]; infer_instance
  have : (volume : Measure (ℝ × ℝ)).IsAddHaarMeasure := by rw [Measure.volume_eq_prod]; infer_instance
  rw [h, Set.image_add_left, measure_preimage_add, Measure.addHaar_image_linearMap, volume_std, lm_det,
    ← ENNReal.ofReal_mul (abs_nonneg _)]
  congr 1
  have : (b - a).1 * (c - a).2 - (c - a).1 * (b - a).2 = o a b c := by
    unfold o; simp only [Prod.fst_sub, Prod.snd_sub]; ring
  rw [this, abs_of_pos hD]; ring

/-! ### Lattice points -/

/-- The lattice points in a half-open parallelogram. -/
theorem card_parallelogram {a b c : ℤ × ℤ} (hD : 0 < o a b c) :
    {w : ℤ × ℤ | (0 ≤ o c a w ∧ o c a w < o a b c) ∧ 0 ≤ o a b w ∧ o a b w < o a b c}.Finite ∧
    ({w : ℤ × ℤ | (0 ≤ o c a w ∧ o c a w < o a b c) ∧ 0 ≤ o a b w ∧ o a b w < o a b c}.ncard : ℤ) = o a b c := by
  set S := {w : ℤ × ℤ | (0 ≤ o c a w ∧ o c a w < o a b c) ∧ 0 ≤ o a b w ∧ o a b w < o a b c}
  let f := lm (b - a) (c - a)
  have hdet : LinearMap.det f = o a b c := by
    rw [lm_det]; unfold o; simp only [Prod.fst_sub, Prod.snd_sub]; ring
  have e1 : ∀ w y, o a b (w + f y) = o a b w + y.2 * o a b c := fun w y => by
    simp only [f, lm_apply]; unfold o; simp only [Prod.fst_add, Prod.fst_sub, Prod.snd_add, Prod.snd_sub]; ring
  have e2 : ∀ w y, o c a (w + f y) = o c a w + y.1 * o a b c := fun w y => by
    simp only [f, lm_apply]; unfold o; simp only [Prod.fst_add, Prod.fst_sub, Prod.snd_add, Prod.snd_sub]; ring
  have hinj : Function.Injective f := by
    rw [injective_iff_map_eq_zero]
    intro y hy
    have h1 := e1 a y
    have h2 := e2 a y
    rw [hy, add_zero] at h1 h2
    have h1 : y.2 * o a b c = 0 := by linarith
    have h2 : y.1 * o a b c = 0 := by linarith
    exact Prod.ext ((mul_eq_zero.1 h2).resolve_right hD.ne') ((mul_eq_zero.1 h1).resolve_right hD.ne')
  have hcard := Submodule.natAbs_det_equiv (LinearMap.range f) (LinearEquiv.ofInjective f hinj)
  have hf : (LinearMap.range f).subtype ∘ₗ AddMonoidHom.toIntLinearMap
      ((LinearEquiv.ofInjective f hinj : (ℤ × ℤ) ≃ₗ[ℤ] LinearMap.range f) : ℤ × ℤ →+ LinearMap.range f) = f := by
    ext <;> rfl
  rw [hf, hdet] at hcard
  let g : S → (ℤ × ℤ) ⧸ LinearMap.range f := fun w => Submodule.Quotient.mk w.1
  have hg : Function.Bijective g := by
    constructor
    · rintro ⟨w, ⟨a1, a2⟩, a3, a4⟩ ⟨w', ⟨b1, b2⟩, b3, b4⟩ h
      obtain ⟨y, hy⟩ := (Submodule.Quotient.eq _).1 h
      have h0 : w = w' + f y := by rw [hy]; simp
      have h1 := e1 w' y
      have h2 := e2 w' y
      rw [← h0] at h1 h2
      have y1 : y.1 = 0 := by
        rcases lt_trichotomy y.1 0 with h | h | h
        · nlinarith
        · exact h
        · nlinarith
      have y2 : y.2 = 0 := by
        rcases lt_trichotomy y.2 0 with h | h | h
        · nlinarith
        · exact h
        · nlinarith
      have : y = 0 := Prod.ext y1 y2
      rw [this, map_zero, add_zero] at h0
      exact Subtype.ext h0
    · intro z
      obtain ⟨w, rfl⟩ := Submodule.Quotient.mk_surjective _ z
      refine ⟨⟨w + f (-(o c a w / o a b c), -(o a b w / o a b c)), ?_⟩, ?_⟩
      · have h1 := Int.emod_add_mul_ediv (o c a w) (o a b c)
        have h2 := Int.emod_add_mul_ediv (o a b w) (o a b c)
        have h3 := Int.emod_nonneg (o c a w) hD.ne'
        have h4 := Int.emod_nonneg (o a b w) hD.ne'
        have h5 := Int.emod_lt_of_pos (o c a w) hD
        have h6 := Int.emod_lt_of_pos (o a b w) hD
        simp only [S, Set.mem_setOf_eq, e1, e2]
        refine ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;> linarith
      · exact (Submodule.Quotient.eq _).2 ⟨_, by simp; rfl⟩
  have h1 := Nat.card_congr (Equiv.ofBijective g hg)
  have h2 : Nat.card S ≠ 0 := by rw [h1, ← hcard]; exact Int.natAbs_ne_zero.2 hD.ne'
  have hfin : S.Finite := (Nat.finite_of_card_ne_zero h2)
  refine ⟨hfin, ?_⟩
  rw [← Nat.card_coe_set_eq, h1, ← hcard, Int.natAbs_of_nonneg hD.le]

/-- A lattice point as a point of the plane. -/
def c (w : ℤ × ℤ) : Pt := (w.1, w.2)

theorem c_inj : Function.Injective c := fun x y h => by
  simpa [c, Prod.ext_iff] using h

theorem o_c (x y z : ℤ × ℤ) : o (c x) (c y) (c z) = (o x y z : ℤ) := by unfold o c; push_cast; ring

/-- The lattice points in a set. -/
def latt (S : Set Pt) : Set (ℤ × ℤ) := {w | c w ∈ S}

/-- The statement of the theorem for the interior `I` and the boundary `B`. -/
def IsPick (I B : Set Pt) : Prop :=
  (latt I).Finite ∧ (latt B).Finite ∧ volume I ≠ ⊤ ∧
    (volume I).toReal = (latt I).ncard + (latt B).ncard / 2 - 1

theorem pick_tri_pos {x y z : ℤ × ℤ} (hD : 0 < o x y z) : IsPick (inn (tri (c x) (c y) (c z))) (bd (tri (c x) (c y) (c z))) := by
  have hD' : 0 < o (c x) (c y) (c z) := by rw [o_c]; exact_mod_cast hD
  have hI : inn (tri (c x) (c y) (c z)) = {p | 0 < o (c x) (c y) p ∧ 0 < o (c y) (c z) p ∧ 0 < o (c z) (c x) p} := by
    ext p; exact mem_inn_tri hD'
  have lI : latt (inn (tri (c x) (c y) (c z))) = {w | 0 < o x y w ∧ 0 < o y z w ∧ 0 < o z x w} := by
    ext w; simp only [latt, Set.mem_setOf_eq, mem_inn_tri hD', o_c, Int.cast_pos]
  have lB : latt (bd (tri (c x) (c y) (c z))) =
      {w | (0 ≤ o x y w ∧ 0 ≤ o y z w ∧ 0 ≤ o z x w) ∧ (o x y w = 0 ∨ o y z w = 0 ∨ o z x w = 0)} := by
    ext w; simp only [latt, Set.mem_setOf_eq, mem_bd_tri hD', o_c, Int.cast_nonneg_iff, Int.cast_eq_zero]
  have hs := fun w => o_sum x y z w
  obtain ⟨fS, cS⟩ := card_parallelogram hD
  set S := {w : ℤ × ℤ | (0 ≤ o z x w ∧ o z x w < o x y z) ∧ 0 ≤ o x y w ∧ o x y w < o x y z}
  rw [IsPick, lI, lB, hI, volume_tri hD']
  set I := {w : ℤ × ℤ | 0 < o x y w ∧ 0 < o y z w ∧ 0 < o z x w}
  set B := {w : ℤ × ℤ | (0 ≤ o x y w ∧ 0 ≤ o y z w ∧ 0 ≤ o z x w) ∧ (o x y w = 0 ∨ o y z w = 0 ∨ o z x w = 0)}
  let I' := {w : ℤ × ℤ | o z x w < o x y z ∧ o x y w < o x y z ∧ o y z w < 0}
  have a1 : o z x y = o x y z := by unfold o; ring
  have a2 : o x y y = 0 := by unfold o; ring
  have a3 : o z x z = 0 := by unfold o; ring
  have a4 : o y z y = 0 := by unfold o; ring
  have a5 : o y z z = 0 := by unfold o; ring
  have uniq : ∀ w w', o x y w = o x y w' → o z x w = o z x w' → w = w' := by
    intro w w' h1 h2
    have e1 : (w.1 - w'.1) * o x y z = (o z x w - o z x w') * (y.1 - x.1) + (o x y w - o x y w') * (z.1 - x.1) := by
      unfold o; ring
    have e2 : (w.2 - w'.2) * o x y z = (o z x w - o z x w') * (y.2 - x.2) + (o x y w - o x y w') * (z.2 - x.2) := by
      unfold o; ring
    rw [h1, h2] at e1 e2
    simp only [sub_self, zero_mul, add_zero] at e1 e2
    exact Prod.ext (sub_eq_zero.1 ((mul_eq_zero.1 e1).resolve_right hD.ne'))
      (sub_eq_zero.1 ((mul_eq_zero.1 e2).resolve_right hD.ne'))
  have hy : y ∈ B := ⟨⟨a2.ge, a4.ge, by rw [a1]; exact hD.le⟩, .inl a2⟩
  have hz : z ∈ B := ⟨⟨hD.le, a5.ge, a3.ge⟩, .inr (.inr a3)⟩
  have hyz : y ≠ z := fun h => by
    have h1 : o x y y = o x y z := by rw [← h]
    rw [a2] at h1; exact hD.ne h1
  have split : S = (B \ {y, z}) ∪ (I ∪ I') := by
    ext w
    have h0 := hs w
    simp only [S, B, I, I', Set.mem_setOf_eq, Set.mem_union, Set.mem_sdiff, Set.mem_insert_iff, Set.mem_singleton_iff]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3, h4⟩
      by_cases h5 : o y z w < 0
      · exact .inr (.inr ⟨h2, h4, h5⟩)
      · by_cases h6 : 0 < o x y w ∧ 0 < o y z w ∧ 0 < o z x w
        · exact .inr (.inl h6)
        · refine .inl ⟨⟨⟨h3, not_lt.1 h5, h1⟩, by omega⟩, ?_⟩
          rintro (rfl | rfl) <;> omega
    · rintro (⟨⟨⟨h1, h2, h3⟩, h4⟩, h5⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩)
      · have n1 : o z x w ≠ o x y z := fun h => h5 (.inl (uniq _ _ (by omega) (by omega)))
        have n2 : o x y w ≠ o x y z := fun h => h5 (.inr (uniq _ _ (by omega) (by omega)))
        omega
      · omega
      · omega
  have fI : I.Finite := fS.subset (by rw [split]; exact fun w hw => .inr (.inl hw))
  have fI' : I'.Finite := fS.subset (by rw [split]; exact fun w hw => .inr (.inr hw))
  have fB0 : (B \ {y, z}).Finite := fS.subset (by rw [split]; exact fun w hw => .inl hw)
  have fB : B.Finite := (fB0.union (Set.toFinite {y, z})).subset fun w hw => by
    by_cases h : w ∈ ({y, z} : Set (ℤ × ℤ))
    · exact .inr h
    · exact .inl ⟨hw, h⟩
  have cB : (B \ {y, z}).ncard + 2 = B.ncard := by
    rw [← Set.ncard_pair hyz]
    exact Set.ncard_sdiff_add_ncard_of_subset (Set.insert_subset hy (Set.singleton_subset_iff.2 hz)) fB
  have cI : I'.ncard = I.ncard := by
    have : I' = (fun w => y + z - w) '' I := by
      have e1 : ∀ w, o x y (y + z - w) = o x y z - o x y w := fun w => by unfold o; simp; ring
      have e2 : ∀ w, o z x (y + z - w) = o x y z - o z x w := fun w => by unfold o; simp; ring
      have e3 : ∀ w, o y z (y + z - w) = - o y z w := fun w => by unfold o; simp; ring
      ext w
      simp only [I, I', Set.mem_image, Set.mem_setOf_eq]
      constructor
      · rintro ⟨h1, h2, h3⟩
        refine ⟨y + z - w, ?_, by simp⟩
        rw [e1, e2, e3]; omega
      · rintro ⟨v, ⟨h1, h2, h3⟩, rfl⟩
        rw [e1, e2, e3]; omega
    rw [this, Set.ncard_image_of_injective _ (sub_right_injective)]
  have d1 : Disjoint I I' := Set.disjoint_left.2 fun w h h' => by
    have := h.2.1; have := h'.2.2; omega
  have d2 : Disjoint (B \ {y, z}) (I ∪ I') := Set.disjoint_left.2 fun w h h' => by
    obtain ⟨⟨⟨h1, h2, h3⟩, h4⟩, -⟩ := h
    rcases h' with h' | h'
    · have := h'.1; have := h'.2.1; have := h'.2.2; omega
    · have := h'.2.2; omega
  rw [split, Set.ncard_union_eq d2 fB0 (fI.union fI'), Set.ncard_union_eq d1 fI fI', cI] at cS
  refine ⟨fI, fB, ENNReal.ofReal_ne_top, ?_⟩
  rw [ENNReal.toReal_ofReal (by positivity), o_c, ← cS, ← cB]
  push_cast; ring

theorem tri_swap (a b c : Pt) : (∀ x, par (tri a b c) x = par (tri a c b) x) ∧ bd (tri a b c) = bd (tri a c b) := by
  constructor
  · intro x
    simp only [tri, par, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
    rw [cr_swap a b, cr_swap b c, cr_swap c a]; ring
  · ext x; rw [bd_tri, bd_tri, seg_swap a b, seg_swap b c, seg_swap c a]; tauto

/-- The theorem for triangles. -/
theorem pick_tri {x y z : ℤ × ℤ} (hD : o x y z ≠ 0) : IsPick (inn (tri (c x) (c y) (c z))) (bd (tri (c x) (c y) (c z))) := by
  rcases lt_or_gt_of_ne hD with h | h
  · have h1 := pick_tri_pos (x := x) (y := z) (z := y) (by rw [o_swap]; omega)
    obtain ⟨h2, h3⟩ := tri_swap (c x) (c y) (c z)
    have h4 : inn (tri (c x) (c y) (c z)) = inn (tri (c x) (c z) (c y)) := by
      ext p; simp only [inn, Set.mem_setOf_eq, h2, h3]
    rw [h3, h4]; exact h1
  · exact pick_tri_pos h

end Thousand.Pick
