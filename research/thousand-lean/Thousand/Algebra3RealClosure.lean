import Mathlib.FieldTheory.IsRealClosed.Basic
import Mathlib.FieldTheory.Isaacs
import Mathlib.FieldTheory.Galois.Sylow
import Mathlib.FieldTheory.IsAlgClosed.AlgebraicClosure
import Mathlib.FieldTheory.PrimitiveElement
import Mathlib.RingTheory.Trace.Basic
import Mathlib.Algebra.Order.Ring.Cone
import Mathlib.LinearAlgebra.QuadraticForm.Basic
import Mathlib.Tactic

/-! # The real closure of an ordered field (theorem of Artin and Schreier) -/

open Module Polynomial

universe u

namespace Thousand.Algebra3RealClosure

/-- `R` is a real closure of the ordered field `K`: it is a real closed ordered field, algebraic over `K`, and
its order extends the order of `K`. -/
structure IsRealClosure (K R : Type*) [Field K] [LinearOrder K] [Field R] [LinearOrder R]
    [Algebra K R] : Prop where
  strictOrdered : IsStrictOrderedRing R
  realClosed : IsRealClosed R
  algebraic : Algebra.IsAlgebraic K R
  le_iff : ∀ a b : K, algebraMap K R a ≤ algebraMap K R b ↔ a ≤ b

section order

variable {R : Type*} [Field R] [IsRealClosed R]

theorem isSquare_add {x y : R} (hx : IsSquare x) (hy : IsSquare y) : IsSquare (x + y) := by
  rcases IsRealClosed.isSquare_or_isSquare_neg (x + y) with h | ⟨z, hz⟩
  · exact h
  obtain ⟨a, rfl⟩ := hx
  obtain ⟨b, rfl⟩ := hy
  by_cases h0 : z = 0
  · rw [h0, mul_zero, neg_eq_zero] at hz
    rw [hz]; exact IsSquare.zero
  · exfalso
    refine IsSemireal.not_isSumSq_neg_one (R := R) ?_
    have : (-1 : R) = (a / z) * (a / z) + (b / z) * (b / z) := by
      field_simp
      linear_combination hz
    rw [this]
    exact (IsSumSq.mul_self _).add (IsSumSq.mul_self _)

theorem eq_zero_of_isSquare {x : R} (hx : IsSquare x) (hx' : IsSquare (-x)) : x = 0 := by
  by_contra h0
  obtain ⟨a, rfl⟩ := hx
  obtain ⟨b, hb⟩ := hx'
  have ha : a ≠ 0 := by rintro rfl; simp at h0
  refine IsSemireal.not_isSumSq_neg_one (R := R) ?_
  have : (-1 : R) = (b / a) * (b / a) := by field_simp; linear_combination hb
  rw [this]; exact IsSumSq.mul_self _

/-- A real closed field is an ordered field; the nonnegative elements are the squares. -/
theorem exists_order (R : Type*) [Field R] [IsRealClosed R] :
    ∃ _ : LinearOrder R, IsStrictOrderedRing R := by
  classical
  letI o : LinearOrder R :=
    { le := fun a b => IsSquare (b - a)
      le_refl := fun a => by simp
      le_trans := fun a b c h1 h2 => by simpa using isSquare_add h2 h1
      le_antisymm := fun a b h1 h2 => by
        have := eq_zero_of_isSquare h1 (by simpa using h2)
        exact (sub_eq_zero.1 this).symm
      le_total := fun a b => by
        simpa using IsRealClosed.isSquare_or_isSquare_neg (b - a)
      toDecidableLE := Classical.decRel _ }
  have hle (a b : R) : a ≤ b ↔ IsSquare (b - a) := Iff.rfl
  haveI : IsOrderedAddMonoid R := { add_le_add_left := fun a b h c => (by
    rw [hle] at h ⊢; simpa using h) }
  haveI : ZeroLEOneClass R := ⟨by rw [hle, sub_zero]; exact IsSquare.one⟩
  refine ⟨o, IsStrictOrderedRing.of_mul_pos fun a b ha hb => ?_⟩
  refine lt_of_le_of_ne ?_ (mul_ne_zero ha.ne' hb.ne').symm
  have h1 := (hle _ _).1 ha.le
  have h2 := (hle _ _).1 hb.le
  rw [hle]
  rw [sub_zero] at *
  exact h1.mul h2

end order

section existence

variable {K : Type u} [Field K] [LinearOrder K] [IsStrictOrderedRing K] {Ω : Type u} [Field Ω] [Algebra K Ω]

/-- The set of the nonnegative elements of an ordered subring of `Ω` that contains `K`. -/
structure Cone (K : Type u) [Field K] [LinearOrder K] {Ω : Type u} [Field Ω] [Algebra K Ω]
    (S : Subsemiring Ω) : Prop where
  pos : ∀ a : K, 0 ≤ a → algebraMap K Ω a ∈ S
  neg : (-1 : Ω) ∉ S
  sq : ∀ x ∈ S, ∀ y ∈ S, (x - y) * (x - y) ∈ S

/-- The differences. -/
def D {S : Subsemiring Ω} (hS : Cone K S) : Subalgebra K Ω where
  carrier := {z | ∃ x ∈ S, ∃ y ∈ S, z = x - y}
  mul_mem' := by
    rintro _ _ ⟨a, ha, b, hb, rfl⟩ ⟨c, hc, d, hd, rfl⟩
    exact ⟨a * c + b * d, add_mem (mul_mem ha hc) (mul_mem hb hd), a * d + b * c,
      add_mem (mul_mem ha hd) (mul_mem hb hc), by ring⟩
  add_mem' := by
    rintro _ _ ⟨a, ha, b, hb, rfl⟩ ⟨c, hc, d, hd, rfl⟩
    exact ⟨a + c, add_mem ha hc, b + d, add_mem hb hd, by ring⟩
  algebraMap_mem' := fun a => by
    rcases le_total 0 a with h | h
    · exact ⟨_, hS.pos a h, 0, zero_mem _, by simp⟩
    · exact ⟨0, zero_mem _, _, hS.pos (-a) (by simpa using h), by simp⟩

variable {S : Subsemiring Ω}

theorem le_D (hS : Cone K S) {x : Ω} (hx : x ∈ S) : x ∈ D hS := ⟨x, hx, 0, zero_mem _, by simp⟩

theorem sq_mem (hS : Cone K S) {x : Ω} (hx : x ∈ D hS) : x * x ∈ S := by
  obtain ⟨a, ha, b, hb, rfl⟩ := hx; exact hS.sq a ha b hb

theorem exists_maximal (K Ω : Type u) [Field K] [LinearOrder K] [IsStrictOrderedRing K] [Field Ω]
    [Algebra K Ω] : ∃ S : Subsemiring Ω, Cone K S ∧ ∀ T, Cone K T → S ≤ T → T ≤ S := by
  let S₀ : Subsemiring Ω :=
    { carrier := {z | ∃ a : K, 0 ≤ a ∧ algebraMap K Ω a = z}
      mul_mem' := by rintro _ _ ⟨a, ha, rfl⟩ ⟨b, hb, rfl⟩; exact ⟨a * b, mul_nonneg ha hb, map_mul _ _ _⟩
      one_mem' := ⟨1, zero_le_one, map_one _⟩
      add_mem' := by rintro _ _ ⟨a, ha, rfl⟩ ⟨b, hb, rfl⟩; exact ⟨a + b, add_nonneg ha hb, map_add _ _ _⟩
      zero_mem' := ⟨0, le_rfl, map_zero _⟩ }
  have h0 : Cone K S₀ := by
    refine ⟨fun a ha => ⟨a, ha, rfl⟩, ?_, ?_⟩
    · rintro ⟨a, ha, h⟩
      have : a = -1 := (algebraMap K Ω).injective (by rw [h]; simp)
      rw [this] at ha
      linarith [zero_lt_one (α := K)]
    · rintro _ ⟨a, ha, rfl⟩ _ ⟨b, hb, rfl⟩
      exact ⟨(a - b) * (a - b), mul_self_nonneg _, by simp⟩
  obtain ⟨S, -, hS⟩ := zorn_le_nonempty₀ {S : Subsemiring Ω | Cone K S} (fun c hc hch T hT => by
    have hmem {x} := Subsemiring.mem_sSup_of_directedOn (x := x) ⟨T, hT⟩ hch.directedOn
    refine ⟨sSup c, ⟨fun a ha => hmem.2 ⟨T, hT, (hc hT).pos a ha⟩, fun h => ?_, fun x hx y hy => ?_⟩,
      fun z hz => le_sSup hz⟩
    · obtain ⟨U, hU, h⟩ := hmem.1 h
      exact (hc hU).neg h
    · obtain ⟨U, hU, hx⟩ := hmem.1 hx
      obtain ⟨V, hV, hy⟩ := hmem.1 hy
      rcases hch.total hU hV with h | h
      · exact hmem.2 ⟨V, hV, (hc hV).sq x (h hx) y hy⟩
      · exact hmem.2 ⟨U, hU, (hc hU).sq x hx y (h hy)⟩) S₀ h0
  exact ⟨S, hS.prop, fun T hT h => hS.le_of_ge hT h⟩

variable (hS : Cone K S) (hmax : ∀ T, Cone K T → S ≤ T → T ≤ S)
include hmax

theorem total {z : Ω} (hz : z ∈ D hS) : z ∈ S ∨ -z ∈ S := by
  let T (w : Ω) (hw : w ∈ D hS) : Subsemiring Ω :=
    { carrier := {x | ∃ a ∈ S, ∃ b ∈ S, x = a + w * b}
      mul_mem' := by
        rintro _ _ ⟨a, ha, b, hb, rfl⟩ ⟨c, hc, d, hd, rfl⟩
        exact ⟨a * c + w * w * (b * d), add_mem (mul_mem ha hc) (mul_mem (sq_mem hS hw) (mul_mem hb hd)),
          a * d + b * c, add_mem (mul_mem ha hd) (mul_mem hb hc), by ring⟩
      one_mem' := ⟨1, one_mem _, 0, zero_mem _, by simp⟩
      add_mem' := by
        rintro _ _ ⟨a, ha, b, hb, rfl⟩ ⟨c, hc, d, hd, rfl⟩
        exact ⟨a + c, add_mem ha hc, b + d, add_mem hb hd, by ring⟩
      zero_mem' := ⟨0, zero_mem _, 0, zero_mem _, by simp⟩ }
  have hST (w hw) : S ≤ T w hw := fun x hx => ⟨x, hx, 0, zero_mem _, by simp⟩
  have key (w hw) (h : (-1 : Ω) ∉ T w hw) : w ∈ S := by
    have hTD : ∀ x ∈ T w hw, x ∈ D hS := by
      rintro _ ⟨a, ha, b, hb, rfl⟩
      exact add_mem (le_D hS ha) (mul_mem hw (le_D hS hb))
    refine hmax (T w hw) ⟨fun a ha => hST w hw (hS.pos a ha), h, fun x hx y hy => hST w hw ?_⟩ (hST w hw)
      ⟨0, zero_mem _, 1, one_mem _, by simp⟩
    exact sq_mem hS (sub_mem (hTD x hx) (hTD y hy))
  by_contra! hcon
  have h1 : (-1 : Ω) ∈ T z hz := by by_contra h; exact hcon.1 (key z hz h)
  have h2 : (-1 : Ω) ∈ T (-z) (neg_mem hz) := by by_contra h; exact hcon.2 (key _ (neg_mem hz) h)
  obtain ⟨a, ha, b, hb, h1⟩ := h1
  obtain ⟨c, hc, d, hd, h2⟩ := h2
  refine hS.neg ?_
  have : (-1 : Ω) = a + c + a * c + z * z * (b * d) := by linear_combination (1 + c) * h1 - z * b * h2
  rw [this]
  exact add_mem (add_mem (add_mem ha hc) (mul_mem ha hc)) (mul_mem (sq_mem hS hz) (mul_mem hb hd))

/-- The set of the sums of `s x²` with `s` in `S` and `x` in `E`. -/
def quad (S : Subsemiring Ω) (E : Subalgebra K Ω) : Subsemiring Ω :=
  Submonoid.subsemiringClosure
    { carrier := {z | ∃ s ∈ S, ∃ x ∈ E, z = s * (x * x)}
      one_mem' := ⟨1, one_mem _, 1, one_mem _, by simp⟩
      mul_mem' := by
        rintro _ _ ⟨s, hs, x, hx, rfl⟩ ⟨t, ht, y, hy, rfl⟩
        exact ⟨s * t, mul_mem hs ht, x * y, mul_mem hx hy, by ring⟩ }

omit [LinearOrder K] [IsStrictOrderedRing K] hmax in
theorem quad_induction {E : Subalgebra K Ω} {p : Ω → Prop} (h0 : p 0)
    (hadd : ∀ x y, p x → p y → p (x + y)) (h : ∀ s ∈ S, ∀ x ∈ E, p (s * (x * x))) {z : Ω} (hz : z ∈ quad S E) :
    p z := by
  rw [quad, Submonoid.subsemiringClosure_mem] at hz
  induction hz using AddSubmonoid.closure_induction with
  | mem z hz => obtain ⟨s, hs, x, hx, rfl⟩ := hz; exact h s hs x hx
  | zero => exact h0
  | add x y _ _ hx hy => exact hadd x y hx hy

theorem le_of_quad [CharZero Ω] {E : Subalgebra K Ω} (hE : ∀ x ∈ S, x ∈ E) (h : (-1 : Ω) ∉ quad S E) {z : Ω}
    (hz : z ∈ E) : z ∈ D hS := by
  have hq (s) (hs : s ∈ S) (x) (hx : x ∈ E) : s * (x * x) ∈ quad S E := by
    rw [quad, Submonoid.subsemiringClosure_mem]
    exact AddSubmonoid.subset_closure ⟨s, hs, x, hx, rfl⟩
  have hSq : S ≤ quad S E := fun x hx => by simpa using hq x hx 1 (one_mem _)
  have hqE : ∀ x ∈ quad S E, x ∈ E := fun x hx =>
    quad_induction (p := (· ∈ E)) (zero_mem _) (fun _ _ => add_mem)
      (fun s hs x hx => mul_mem (hE s hs) (mul_mem hx hx)) hx
  have hle := hmax (quad S E) ⟨fun a ha => hSq (hS.pos a ha), h, fun x hx y hy => by
    simpa using hq 1 (one_mem _) (x - y) (sub_mem (hqE x hx) (hqE y hy))⟩ hSq
  have h2 : (2⁻¹ : Ω) ∈ E := by
    have := E.algebraMap_mem (2⁻¹ : K)
    rwa [map_inv₀, map_ofNat] at this
  refine ⟨_, hle (hq 1 (one_mem _) (2⁻¹ * (z + 1)) (mul_mem h2 (add_mem hz (one_mem _)))),
    _, hle (hq 1 (one_mem _) (2⁻¹ * (z - 1)) (mul_mem h2 (sub_mem hz (one_mem _)))), ?_⟩
  ring

theorem sqrt_mem [CharZero Ω] [Algebra.IsAlgebraic K Ω] {a b : Ω} (ha : a ∈ S) (hb : b * b = a) : b ∈ D hS := by
  by_contra hbD
  let E : Subalgebra K Ω :=
    { carrier := {z | ∃ x ∈ D hS, ∃ y ∈ D hS, z = x + y * b}
      mul_mem' := by
        rintro _ _ ⟨x, hx, y, hy, rfl⟩ ⟨z, hz, w, hw, rfl⟩
        exact ⟨x * z + y * w * a, add_mem (mul_mem hx hz) (mul_mem (mul_mem hy hw) (le_D hS ha)),
          x * w + y * z, add_mem (mul_mem hx hw) (mul_mem hy hz), by rw [← hb]; ring⟩
      add_mem' := by
        rintro _ _ ⟨x, hx, y, hy, rfl⟩ ⟨z, hz, w, hw, rfl⟩
        exact ⟨x + z, add_mem hx hz, y + w, add_mem hy hw, by ring⟩
      algebraMap_mem' := fun c => ⟨_, (D hS).algebraMap_mem c, 0, zero_mem _, by simp⟩ }
  refine hbD (le_of_quad hS hmax (E := E) (fun x hx => ⟨x, le_D hS hx, 0, zero_mem _, by simp⟩) (fun h => ?_)
    ⟨0, zero_mem _, 1, one_mem _, by simp⟩)
  obtain ⟨u, hu, v, hv, h⟩ := quad_induction (p := fun z => ∃ u ∈ S, ∃ v ∈ D hS, z = u + v * b)
    ⟨0, zero_mem _, 0, zero_mem _, by simp⟩
    (by
      rintro _ _ ⟨x, hx, y, hy, rfl⟩ ⟨z, hz, w, hw, rfl⟩
      exact ⟨x + z, add_mem hx hz, y + w, add_mem hy hw, by ring⟩)
    (by
      rintro s hs _ ⟨x, hx, y, hy, rfl⟩
      refine ⟨s * (x * x + y * y * a), mul_mem hs (add_mem (sq_mem hS hx) (mul_mem (sq_mem hS hy) ha)),
        s * (x * y + x * y), mul_mem (le_D hS hs) (add_mem (mul_mem hx hy) (mul_mem hx hy)), ?_⟩
      rw [← hb]; ring) h
  by_cases hv0 : v = 0
  · rw [hv0, zero_mul, add_zero] at h
    exact hS.neg (h ▸ hu)
  · refine hbD ?_
    have : b = (-1 - u) * v⁻¹ := by field_simp; linear_combination -h
    rw [this]
    exact mul_mem (sub_mem (neg_mem (one_mem _)) (le_D hS hu))
      ((D hS).inv_mem_of_algebraic (x := ⟨v, hv⟩) (Algebra.IsAlgebraic.isAlgebraic _))

/-- The field of the differences. -/
noncomputable def F [Algebra.IsAlgebraic K Ω] (hS : Cone K S) : IntermediateField K Ω :=
  (D hS).toIntermediateField fun v hv =>
    (D hS).inv_mem_of_algebraic (x := ⟨v, hv⟩) (Algebra.IsAlgebraic.isAlgebraic _)

omit hmax in
include hS in
theorem mem_S_antisymm [Algebra.IsAlgebraic K Ω] {x : Ω} (h : x ∈ S) (h' : -x ∈ S) : x = 0 := by
  by_contra h0
  refine hS.neg ?_
  have h1 : x⁻¹ ∈ F hS := inv_mem (le_D hS h)
  have h2 : (-1 : Ω) = -x * x * (x⁻¹ * x⁻¹) := by field_simp
  rw [h2]
  exact mul_mem (mul_mem h' h) (sq_mem hS h1)

/-- Polynomials that are obviously nonnegative. -/
def Good [Algebra.IsAlgebraic K Ω] (hS : Cone K S) (n : ℕ) (h : (F hS)[X]) : Prop :=
  (h = 0 ∨ ((h.leadingCoeff : F hS) : Ω) ∈ S ∧ Even h.natDegree ∧ h.natDegree + 2 ≤ 2 * n) ∧
    ∀ r : F hS, ((h.eval r : F hS) : Ω) ∈ S

omit hmax in
theorem Good.add [Algebra.IsAlgebraic K Ω] {n : ℕ} {g h : (F hS)[X]} (hg : Good hS n g) (hh : Good hS n h) :
    Good hS n (g + h) := by
  refine ⟨?_, fun r => ?_⟩
  · rcases hg.1 with rfl | ⟨g1, g2, g3⟩
    · rw [zero_add]; exact hh.1
    rcases hh.1 with rfl | ⟨h1, h2, h3⟩
    · rw [add_zero]; exact hg.1
    by_cases hg0 : g = 0
    · rw [hg0, zero_add]; exact .inr ⟨h1, h2, h3⟩
    by_cases hh0 : h = 0
    · rw [hh0, add_zero]; exact .inr ⟨g1, g2, g3⟩
    right
    rcases lt_trichotomy g.natDegree h.natDegree with hlt | heq | hlt
    · rw [natDegree_add_eq_right_of_natDegree_lt hlt, leadingCoeff_add_of_degree_lt (degree_lt_degree hlt)]
      exact ⟨h1, h2, h3⟩
    · have hne : g.leadingCoeff + h.leadingCoeff ≠ 0 := by
        intro h0
        have h5 : ((g.leadingCoeff : F hS) : Ω) = -((h.leadingCoeff : F hS) : Ω) := by
          have := congrArg (Subtype.val : F hS → Ω) h0
          exact eq_neg_of_add_eq_zero_left this
        have := mem_S_antisymm hS h1 (h5 ▸ g1)
        exact hh0 (leadingCoeff_eq_zero.1 (Subtype.ext this))
      have hdeg : g.degree = h.degree := by rw [degree_eq_natDegree hg0, degree_eq_natDegree hh0, heq]
      have hd : (g + h).natDegree = h.natDegree :=
        natDegree_eq_of_degree_eq (degree_add_eq_of_leadingCoeff_add_ne_zero hne |>.trans (by rw [hdeg, max_self]))
      rw [leadingCoeff_add_of_degree_eq hdeg hne, hd]
      exact ⟨add_mem g1 h1, h2, h3⟩
    · rw [natDegree_add_eq_left_of_natDegree_lt hlt, leadingCoeff_add_of_degree_lt' (degree_lt_degree hlt)]
      exact ⟨g1, g2, g3⟩
  · rw [eval_add]; exact add_mem (hg.2 r) (hh.2 r)

theorem exists_root_odd [IsAlgClosed Ω] [CharZero Ω] [Algebra.IsAlgebraic K Ω] (n : ℕ) :
    ∀ f : (F hS)[X], f.natDegree = n → Odd n → ∃ x, f.IsRoot x := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro f hfn hn
  have hf0 : f ≠ 0 := by rintro rfl; rw [natDegree_zero] at hfn; subst hfn; exact absurd hn (by decide)
  have hnpos : 0 < n := hn.pos
  by_cases hirr : Irreducible f
  swap
  · -- a factor of smaller odd degree
    have hu : ¬IsUnit f := fun h => by rw [natDegree_eq_zero_of_isUnit h] at hfn; omega
    rw [irreducible_iff] at hirr
    push Not at hirr
    obtain ⟨g, h, rfl, hg, hh⟩ := hirr hu
    have hg0 := left_ne_zero_of_mul hf0
    have hh0 := right_ne_zero_of_mul hf0
    rw [natDegree_mul hg0 hh0] at hfn
    have h1 : 0 < g.natDegree := natDegree_pos_iff_degree_pos.2 (degree_pos_of_ne_zero_of_nonunit hg0 hg)
    have h2 : 0 < h.natDegree := natDegree_pos_iff_degree_pos.2 (degree_pos_of_ne_zero_of_nonunit hh0 hh)
    rcases Nat.even_or_odd g.natDegree with he | ho
    · have : Odd h.natDegree := by rw [← hfn] at hn; exact (Nat.odd_add'.1 hn).2 he
      obtain ⟨x, hx⟩ := ih _ (by omega) h rfl this
      exact ⟨x, by rw [IsRoot, eval_mul, hx.eq_zero, mul_zero]⟩
    · obtain ⟨x, hx⟩ := ih _ (by omega) g rfl ho
      exact ⟨x, by rw [IsRoot, eval_mul, hx.eq_zero, zero_mul]⟩
  obtain ⟨β, hβ⟩ := IsAlgClosed.exists_aeval_eq_zero Ω f (degree_pos_of_irreducible hirr).ne'
  let E : Subalgebra K Ω := (aeval (R := F hS) β).range.restrictScalars K
  have hred (g : (F hS)[X]) : ∃ g' : (F hS)[X], aeval β g' = aeval β g ∧ (g' = 0 ∨ g'.natDegree < n) := by
    refine ⟨g % f, ?_, ?_⟩
    · conv_rhs => rw [← EuclideanDomain.div_add_mod g f]
      rw [map_add, map_mul, hβ, zero_mul, zero_add]
    · refine or_iff_not_imp_left.2 fun h0 => ?_
      rw [← hfn]
      exact natDegree_lt_natDegree h0 (EuclideanDomain.mod_lt g hf0)
  have hβD : β ∈ D hS := by
    refine le_of_quad hS hmax (E := E) (fun x hx => ⟨C ⟨x, le_D hS hx⟩, by simp⟩) (fun h => ?_)
      ⟨X, by simp⟩
    obtain ⟨g, hg, h⟩ := quad_induction (p := fun z => ∃ g : (F hS)[X], Good hS n g ∧ z = aeval β g)
      ⟨0, ⟨.inl rfl, fun r => by simp⟩, by simp⟩
      (by
        rintro _ _ ⟨g, hg, rfl⟩ ⟨h, hh, rfl⟩
        exact ⟨g + h, hg.add hS hh, by rw [map_add]⟩)
      (by
        rintro s hs _ ⟨g, rfl⟩
        obtain ⟨g', h1, h2⟩ := hred g
        refine ⟨C ⟨s, le_D hS hs⟩ * (g' * g'), ⟨?_, fun r => ?_⟩, ?_⟩
        · by_cases hs0 : s = 0
          · left
            have : (⟨s, le_D hS hs⟩ : F hS) = 0 := Subtype.ext hs0
            rw [this, C_0, zero_mul]
          rcases h2 with h2 | h2
          · left; rw [h2, mul_zero, mul_zero]
          by_cases hg0 : g' = 0
          · left; rw [hg0, mul_zero, mul_zero]
          right
          have hs1 : (⟨s, le_D hS hs⟩ : F hS) ≠ 0 := fun h => hs0 (congrArg Subtype.val h)
          rw [natDegree_C_mul hs1, natDegree_mul hg0 hg0, leadingCoeff_mul, leadingCoeff_mul, leadingCoeff_C]
          exact ⟨mul_mem hs (sq_mem hS (g'.leadingCoeff).2), ⟨_, rfl⟩, by omega⟩
        · rw [eval_mul, eval_mul, eval_C]
          exact mul_mem hs (sq_mem hS (g'.eval r).2)
        · rw [map_mul, map_mul, aeval_C, h1]; rfl) h
    have h1 : Good hS n 1 := ⟨.inr ⟨by rw [leadingCoeff_one]; exact one_mem S, by simp, by simp; omega⟩,
      fun r => by rw [eval_one]; exact one_mem S⟩
    have h2 := h1.add hS hg
    have hne (r : F hS) : (1 + g).eval r ≠ 0 := by
      intro h0
      rw [eval_add, eval_one] at h0
      have h3 : ((g.eval r : F hS) : Ω) = -1 := by
        have := congrArg (Subtype.val : F hS → Ω) h0
        exact (neg_eq_of_add_eq_zero_right this).symm
      exact hS.neg (h3 ▸ hg.2 r)
    have hne0 : 1 + g ≠ 0 := fun h0 => hne 0 (by rw [h0, eval_zero])
    obtain ⟨-, h3, h4⟩ := h2.1.resolve_left hne0
    have hdvd : f ∣ 1 + g := by
      by_contra hnd
      obtain ⟨a, b, hab⟩ := (Irreducible.coprime_iff_not_dvd hirr).2 hnd
      have h5 := congrArg (aeval β) hab
      rw [map_add, map_mul, map_mul, hβ, map_add, ← h, map_one, mul_zero, add_neg_cancel, mul_zero, add_zero] at h5
      exact zero_ne_one h5
    obtain ⟨q, hq⟩ := hdvd
    have hq0 : q ≠ 0 := by rintro rfl; rw [mul_zero] at hq; exact hne0 hq
    rw [hq, natDegree_mul hf0 hq0, hfn] at h3 h4
    obtain ⟨r, hr⟩ := ih q.natDegree (by omega) q rfl (by
      rcases Nat.even_or_odd q.natDegree with he | ho
      · exact absurd ((Nat.even_add.1 h3).2 he) (Nat.not_even_iff_odd.2 hn)
      · exact ho)
    exact hne r (by rw [hq, eval_mul, hr.eq_zero, mul_zero])
  refine ⟨⟨β, hβD⟩, Subtype.ext ?_⟩
  have h1 : aeval (algebraMap (F hS) Ω ⟨β, hβD⟩) f = 0 := hβ
  rw [aeval_algebraMap_apply] at h1
  exact h1

/-- A maximal cone gives a real closed field. -/
theorem realClosed [IsAlgClosed Ω] [CharZero Ω] [Algebra.IsAlgebraic K Ω] : IsRealClosed (F hS) := by
  have hsq (x : F hS) (hx : (x : Ω) ∈ S) : IsSquare x := by
    obtain ⟨b, hb⟩ := IsAlgClosed.exists_pow_nat_eq (x : Ω) (n := 2) (by norm_num)
    rw [pow_two] at hb
    exact ⟨⟨b, sqrt_mem hS hmax hx hb⟩, Subtype.ext hb.symm⟩
  have hsum (x : F hS) (hx : IsSumSq x) : (x : Ω) ∈ S := by
    induction hx with
    | zero => exact zero_mem S
    | sq_add a _ ih => exact add_mem (sq_mem hS a.2) ih
  have : IsSemireal (F hS) := isSemireal_iff_not_isSumSq_neg_one.2 fun h => hS.neg (hsum _ h)
  refine { isSquare_or_isSquare_neg := fun x => ?_, exists_isRoot_of_odd_natDegree := fun {f} hf => ?_ }
  · exact (total hS hmax x.2).imp (hsq x) (hsq (-x))
  · exact exists_root_odd hS hmax _ f rfl hf

omit hmax in
/-- Existence of the real closure. -/
theorem exists_realClosure (K : Type u) [Field K] [LinearOrder K] [IsStrictOrderedRing K] :
    ∃ (R : Type u) (_ : Field R) (_ : LinearOrder R) (_ : Algebra K R), IsRealClosure K R := by
  let Ω := AlgebraicClosure K
  have : CharZero Ω := charZero_of_injective_algebraMap (algebraMap K Ω).injective
  obtain ⟨S, hS, hmax⟩ := exists_maximal K Ω
  have h1 := realClosed hS hmax
  obtain ⟨o, ho⟩ := exists_order (F hS)
  have hmono (a : K) (ha : 0 ≤ a) : 0 ≤ algebraMap K (F hS) a := by
    obtain ⟨b, hb⟩ := IsAlgClosed.exists_pow_nat_eq (algebraMap K Ω a) (n := 2) (by norm_num)
    rw [pow_two] at hb
    have : algebraMap K (F hS) a = ⟨b, sqrt_mem hS hmax (hS.pos a ha) hb⟩ * ⟨b, sqrt_mem hS hmax (hS.pos a ha) hb⟩ :=
      Subtype.ext hb.symm
    rw [this]; exact mul_self_nonneg _
  have hm : Monotone (algebraMap K (F hS)) := fun a b h => by
    have := hmono (b - a) (sub_nonneg.2 h)
    rwa [map_sub, sub_nonneg] at this
  refine ⟨F hS, inferInstance, o, inferInstance, ho, h1, inferInstance, fun a b => ?_⟩
  exact (hm.strictMono_of_injective (algebraMap K (F hS)).injective).le_iff_le

end existence

section closed

variable {R : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] [IsRealClosed R]

/-- A real closed field has no proper extension of odd degree. -/
theorem finrank_odd {E : Type*} [Field E] [Algebra R E] [FiniteDimensional R E] (h : Odd (finrank R E)) :
    finrank R E = 1 := by
  obtain ⟨α, hα⟩ := Field.exists_primitive_element R E
  have hi : IsIntegral R α := Algebra.IsIntegral.isIntegral α
  have h1 : (minpoly R α).natDegree = finrank R E := by
    rw [← IntermediateField.adjoin.finrank hi, hα, IntermediateField.finrank_top']
  obtain ⟨x, hx⟩ := IsRealClosed.exists_isRoot_of_odd_natDegree (h1 ▸ h)
  rw [← h1]
  exact natDegree_eq_of_degree_eq_some (degree_eq_one_of_irreducible_of_root (minpoly.irreducible hi) hx)

variable {E : Type*} [Field E] [Algebra R E] {i : E} (hi : i * i = -1)

/-- The field of the `a + b i`. -/
def G (R : Type*) [Field R] {E : Type*} [Field E] [Algebra R E] {i : E} [Algebra.IsAlgebraic R E] (hi : i * i = -1) : IntermediateField R E :=
  Subalgebra.toIntermediateField
    { carrier := {z | ∃ a b : R, z = algebraMap R E a + algebraMap R E b * i}
      mul_mem' := by
        rintro _ _ ⟨a, b, rfl⟩ ⟨c, d, rfl⟩
        exact ⟨a * c - b * d, a * d + b * c, by
          simp only [map_sub, map_add, map_mul]
          linear_combination (algebraMap R E b * algebraMap R E d) * hi⟩
      add_mem' := by
        rintro _ _ ⟨a, b, rfl⟩ ⟨c, d, rfl⟩
        exact ⟨a + c, b + d, by simp only [map_add]; ring⟩
      algebraMap_mem' := fun a => ⟨a, 0, by simp⟩ }
    fun _ hv => Subalgebra.inv_mem_of_algebraic _ (x := ⟨_, hv⟩) (Algebra.IsAlgebraic.isAlgebraic _)

theorem G_sqrt [Algebra.IsAlgebraic R E] {w : E} (hw : w * w ∈ G R hi) : w ∈ G R hi := by
  obtain ⟨a, b, h⟩ := hw
  obtain ⟨s, hs0, hs⟩ : ∃ s : R, 0 ≤ s ∧ s * s = a * a + b * b := by
    obtain ⟨s, hs⟩ := IsSquare.of_nonneg (add_nonneg (mul_self_nonneg a) (mul_self_nonneg b))
    exact ⟨|s|, abs_nonneg s, by rw [abs_mul_abs_self, hs]⟩
  have has : |a| ≤ s := abs_le_of_sq_le_sq (by nlinarith [mul_self_nonneg b]) hs0
  rw [abs_le] at has
  obtain ⟨p, hp⟩ := IsSquare.of_nonneg (show (0 : R) ≤ (s + a) / 2 by linarith)
  obtain ⟨q, hq⟩ := IsSquare.of_nonneg (show (0 : R) ≤ (s - a) / 2 by linarith)
  have hpq : (2 * p * q - b) * (2 * p * q + b) = 0 := by
    have : (2 * p * q) * (2 * p * q) = 4 * (p * p) * (q * q) := by ring
    rw [← hp, ← hq] at this
    linear_combination this + hs
  -- a square root of `a + b i`
  have key : ∀ c d : R, c * c - d * d = a → 2 * c * d = b → w ∈ G R hi := by
    intro c d h1 h2
    have h3 : (w - (algebraMap R E c + algebraMap R E d * i)) * (w + (algebraMap R E c + algebraMap R E d * i)) = 0 := by
      rw [← h1, ← h2] at h
      simp only [map_sub, map_mul, map_ofNat] at h
      linear_combination h - algebraMap R E d * algebraMap R E d * hi
    have h4 : algebraMap R E c + algebraMap R E d * i ∈ G R hi := ⟨c, d, rfl⟩
    rcases mul_eq_zero.1 h3 with h5 | h5
    · rw [sub_eq_zero.1 h5]; exact h4
    · rw [eq_neg_of_add_eq_zero_left h5]; exact neg_mem h4
  rcases mul_eq_zero.1 hpq with h1 | h1
  · exact key p q (by rw [← hp, ← hq]; ring) (by linear_combination h1)
  · exact key p (-q) (by rw [neg_mul_neg, ← hp, ← hq]; ring) (by linear_combination -h1)

theorem G_eq_top_of_galois [FiniteDimensional R E] [IsGalois R E] : G R hi = ⊤ := by
  have h2 : Nat.Prime 2 := Nat.prime_two
  obtain ⟨m, q, hq, hm⟩ := Nat.exists_eq_pow_mul_and_not_dvd (finrank_pos (R := R) (M := E)).ne' 2 (by norm_num)
  -- the degree of `E` is a power of two
  have hq1 : finrank R E = 2 ^ m := by
    obtain ⟨N, hN⟩ := IsGalois.exists_intermediateField_finrank_pow_prime (K := R) (L := E) h2 (n := m) ⟨q, hm⟩
    have h3 := Module.finrank_mul_finrank R N E
    have h4 : finrank R N = q := by
      rw [hN, hm, mul_comm] at h3
      exact Nat.eq_of_mul_eq_mul_left (by positivity) h3
    have h5 := finrank_odd (R := R) (E := N) (by rw [h4]; exact Nat.odd_iff.2 (by omega))
    rw [hm, ← h4, h5, mul_one]
  have h3 := Module.finrank_mul_finrank R (G R hi) E
  obtain ⟨k, -, hk⟩ := (Nat.dvd_prime_pow h2).1 (show finrank (G R hi) E ∣ 2 ^ m from ⟨_, by rw [← hq1, ← h3, mul_comm]⟩)
  rcases k with _ | k
  · exact IntermediateField.finrank_eq_one_iff_eq_top.1 (by simpa using hk)
  exfalso
  obtain ⟨N, hN, hN'⟩ := IsGalois.exists_intermediateField_finrank_pow_prime_ge h2 (G R hi) (n := k)
    (by rw [hk]; exact pow_dvd_pow 2 (Nat.le_succ k))
  let N' := IntermediateField.extendScalars hN
  have h4 := Module.finrank_mul_finrank (G R hi) N' E
  have h5 : finrank N' E = 2 ^ k := hN'
  have h6 : finrank (G R hi) N' = 2 := by
    rw [h5, hk, pow_succ, mul_comm] at h4
    exact Nat.eq_of_mul_eq_mul_left (by positivity) h4
  have h7 : ∃ x ∈ N, x ∉ G R hi := by
    by_contra! h7
    have h8 : N = G R hi := le_antisymm h7 hN
    rw [h8, hk, pow_succ] at hN'
    have : 0 < 2 ^ k := by positivity
    omega
  obtain ⟨x, hx, hxG⟩ := h7
  let x' : N' := ⟨x, hx⟩
  have hint : IsIntegral (G R hi) x' := Algebra.IsIntegral.isIntegral x'
  have hd : (minpoly (G R hi) x').natDegree ≤ 2 := h6 ▸ minpoly.natDegree_le x'
  have hr := minpoly.aeval (G R hi) x'
  rw [aeval_eq_sum_range' (n := 3) (by omega)] at hr
  have hmon := minpoly.monic hint
  have hr' := congrArg (Subtype.val : N' → E) hr
  have hdeg : (minpoly (G R hi) x').natDegree = 2 := by
    refine le_antisymm hd ?_
    by_contra h
    have h1 : (minpoly (G R hi) x').natDegree = 1 := by have := minpoly.natDegree_pos hint; omega
    obtain ⟨y, hy⟩ := minpoly.natDegree_eq_one_iff.1 h1
    exact hxG (by
      have := congrArg (Subtype.val : N' → E) hy
      change (y : E) = x at this
      rw [← this]; exact y.2)
  have hc2 : (minpoly (G R hi) x').coeff 2 = 1 := by rw [← hdeg]; exact hmon
  have hr2 : (((minpoly (G R hi) x').coeff 0 : G R hi) : E) + (((minpoly (G R hi) x').coeff 1 : G R hi) : E) * x + x * x = 0 := by
    rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_one, hc2, pow_zero, pow_one, one_smul] at hr
    have := congrArg (Subtype.val : N' → E) hr
    change _ * (1 : E) + _ * x + x ^ 2 = 0 at this
    rw [mul_one, pow_two] at this
    exact this
  set b := (minpoly (G R hi) x').coeff 1
  set c := (minpoly (G R hi) x').coeff 0
  haveI : CharZero E := charZero_of_injective_algebraMap (algebraMap R E).injective
  have h9 : x + (b : E) / 2 ∈ G R hi := by
    refine G_sqrt hi ?_
    have : (x + (b : E) / 2) * (x + (b : E) / 2) = (b : E) * b / 4 - c := by linear_combination hr2
    rw [this]
    exact sub_mem (div_mem (mul_mem b.2 b.2) (ofNat_mem _ 4)) c.2
  refine hxG ?_
  have := sub_mem h9 (div_mem b.2 (ofNat_mem (G R hi) 2))
  rwa [add_sub_cancel_right] at this

include hi in
/-- In an algebraic extension that contains `i`, all elements have the form `a + b i`. -/
theorem exists_re_im [Algebra.IsAlgebraic R E] [Normal R E] (z : E) :
    ∃ a b : R, z = algebraMap R E a + algebraMap R E b * i := by
  let L := IntermediateField.adjoin R ({i, z} : Set E)
  haveI : FiniteDimensional R L :=
    IntermediateField.finiteDimensional_adjoin fun x _ => Algebra.IsIntegral.isIntegral x
  let N := IntermediateField.normalClosure R L E
  have hle : L ≤ N := L.le_normalClosure
  have hi' : i ∈ N := hle (IntermediateField.subset_adjoin _ _ (by simp))
  have hz' : z ∈ N := hle (IntermediateField.subset_adjoin _ _ (by simp))
  haveI : Normal R N := normalClosure.normal R L E
  haveI : FiniteDimensional R N := normalClosure.is_finiteDimensional R L E
  haveI : IsGalois R N := ⟨⟩
  have h := G_eq_top_of_galois (R := R) (E := N) (i := ⟨i, hi'⟩) (Subtype.ext hi)
  obtain ⟨a, b, hab⟩ : (⟨z, hz'⟩ : N) ∈ G R (E := N) (i := ⟨i, hi'⟩) (Subtype.ext hi) := by rw [h]; trivial
  exact ⟨a, b, congrArg Subtype.val hab⟩

theorem i_notMem (hi : i * i = -1) (r : R) : algebraMap R E r ≠ i := by
  intro h
  have h1 : algebraMap R E (r * r) = algebraMap R E (-1) := by rw [map_mul, h, hi, map_neg, map_one]
  have h2 := (algebraMap R E).injective h1
  nlinarith [mul_self_nonneg r]

theorem re_im_unique (hi : i * i = -1) {a b a' b' : R}
    (h : algebraMap R E a + algebraMap R E b * i = algebraMap R E a' + algebraMap R E b' * i) :
    a = a' ∧ b = b' := by
  have hb : b = b' := by
    by_contra hb
    have hb' : algebraMap R E (b - b') ≠ 0 := by
      exact (_root_.map_ne_zero (algebraMap R E)).2 (sub_ne_zero.2 hb)
    refine i_notMem (R := R) hi ((a' - a) / (b - b')) ?_
    rw [map_div₀, div_eq_iff hb', map_sub, map_sub]
    linear_combination -h
  refine ⟨?_, hb⟩
  rw [hb] at h
  exact (algebraMap R E).injective (add_right_cancel h)

/-- Real part, imaginary part and conjugation on the algebraic closure of a real closed field. -/
theorem exists_conj (R : Type*) [Field R] [LinearOrder R] [IsStrictOrderedRing R] [IsRealClosed R] :
    ∃ (i : AlgebraicClosure R) (re im : AlgebraicClosure R →ₗ[R] R)
      (c : AlgebraicClosure R →ₐ[R] AlgebraicClosure R), i * i = -1 ∧
      (∀ z, z = algebraMap R (AlgebraicClosure R) (re z) + algebraMap R (AlgebraicClosure R) (im z) * i) ∧
      ∀ z, c z = algebraMap R (AlgebraicClosure R) (re z) - algebraMap R (AlgebraicClosure R) (im z) * i := by
  obtain ⟨i, hi⟩ := IsAlgClosed.exists_pow_nat_eq (-1 : AlgebraicClosure R) (n := 2) (by norm_num)
  rw [pow_two] at hi
  choose a b hab using exists_re_im (R := R) hi
  haveI : IsGalois R (AlgebraicClosure R) := ⟨⟩
  obtain ⟨c, hc⟩ : ∃ c : Gal(AlgebraicClosure R/R), c i ≠ i := by
    by_contra! h
    obtain ⟨r, hr⟩ := (InfiniteGalois.mem_range_algebraMap_iff_fixed i).2 h
    exact i_notMem hi r hr
  have hc' : c i = -i := by
    have h1 : (c i - i) * (c i + i) = 0 := by
      have h2 : c i * c i = -1 := by rw [← map_mul, hi, map_neg, map_one]
      linear_combination h2 - hi
    exact eq_neg_of_add_eq_zero_left ((mul_eq_zero.1 h1).resolve_left (sub_ne_zero.2 hc))
  refine ⟨i, ⟨⟨a, fun z w => ?_⟩, fun r z => ?_⟩, ⟨⟨b, fun z w => ?_⟩, fun r z => ?_⟩, c.toAlgHom, hi, hab, fun z => ?_⟩
  · refine (re_im_unique hi (b := b (z + w)) (b' := b z + b w) ?_).1
    rw [← hab]; conv_lhs => rw [hab z, hab w]
    simp only [map_add]; ring
  · refine (re_im_unique hi (b := b (r • z)) (b' := r * b z) ?_).1
    rw [← hab]; conv_lhs => rw [hab z]
    rw [Algebra.smul_def]
    simp only [smul_eq_mul, RingHom.id_apply, map_mul]; ring
  · refine (re_im_unique hi (a := a (z + w)) (a' := a z + a w) ?_).2
    rw [← hab]; conv_lhs => rw [hab z, hab w]
    simp only [map_add]; ring
  · refine (re_im_unique hi (a := a (r • z)) (a' := r * a z) ?_).2
    rw [← hab]; conv_lhs => rw [hab z]
    rw [Algebra.smul_def]
    simp only [smul_eq_mul, RingHom.id_apply, map_mul]; ring
  · change c z = _
    conv_lhs => rw [hab z]
    rw [map_add, map_mul, hc', AlgEquiv.commutes, AlgEquiv.commutes]
    change _ = algebraMap R _ (a z) - algebraMap R _ (b z) * i
    ring

end closed

section signature

theorem exists_kernel {R ι τ : Type*} [Field R] [Fintype ι] [DecidableEq ι] (P : Finset ι) (T : Finset τ)
    (ℓ : τ → (ι → R) →ₗ[R] R) (h : T.card < P.card) :
    ∃ x : ι → R, x ≠ 0 ∧ (∀ j, j ∉ P → x j = 0) ∧ ∀ σ ∈ T, ℓ σ x = 0 := by
  let ext : (P → R) →ₗ[R] (ι → R) :=
    { toFun := fun y j => if h : j ∈ P then y ⟨j, h⟩ else 0
      map_add' := fun x y => by funext j; by_cases h : j ∈ P <;> simp [h]
      map_smul' := fun r y => by funext j; by_cases h : j ∈ P <;> simp [h] }
  let Φ : (P → R) →ₗ[R] (T → R) := LinearMap.pi fun σ => ℓ σ ∘ₗ ext
  have hker : LinearMap.ker Φ ≠ ⊥ := LinearMap.ker_ne_bot_of_finrank_lt (by simpa using h)
  obtain ⟨y, hy, hy0⟩ := (Submodule.ne_bot_iff _).1 hker
  refine ⟨ext y, fun h0 => hy0 ?_, fun j hj => dif_neg hj, fun σ hσ => congrFun hy ⟨σ, hσ⟩⟩
  funext j
  have := congrFun h0 j
  exact (dif_pos j.2).symm.trans this

/-- Half of a set with an involution. -/
theorem exists_half {H : Type*} [Fintype H] [DecidableEq H] (c : H → H) (hc : ∀ σ, c (c σ) = σ) :
    ∃ T : Finset H, (∀ σ, σ ∈ T ∨ c σ ∈ T ∨ c σ = σ) ∧
      2 * T.card + (Finset.univ.filter fun σ => c σ = σ).card = Fintype.card H := by
  let e := Fintype.equivFin H
  refine ⟨Finset.univ.filter fun σ => e σ < e (c σ), fun σ => ?_, ?_⟩
  · simp only [Finset.mem_filter, Finset.mem_univ, true_and, hc]
    rcases lt_trichotomy (e σ) (e (c σ)) with h | h | h
    · exact .inl h
    · exact .inr (.inr (e.injective h).symm)
    · exact .inr (.inl h)
  · have h1 : (Finset.univ.filter fun σ => e σ < e (c σ)).card = (Finset.univ.filter fun σ => e (c σ) < e σ).card := by
      refine Finset.card_bij (fun σ _ => c σ) (fun σ hσ => ?_) (fun σ _ τ _ h => ?_) fun σ hσ => ⟨c σ, ?_, hc σ⟩
      · simpa [hc] using hσ
      · rw [← hc σ, h, hc]
      · simpa [hc] using hσ
    have h2 : (Finset.univ : Finset H) = (Finset.univ.filter fun σ => e σ < e (c σ)) ∪
        ((Finset.univ.filter fun σ => e (c σ) < e σ) ∪ Finset.univ.filter fun σ => c σ = σ) := by
      ext σ
      simp only [Finset.mem_univ, Finset.mem_union, Finset.mem_filter, true_and, true_iff]
      rcases lt_trichotomy (e σ) (e (c σ)) with h | h | h
      · exact .inl h
      · exact .inr (.inr (e.injective h).symm)
      · exact .inr (.inl h)
    refine Eq.trans ?_ (congrArg Finset.card h2).symm
    rw [Finset.card_union_of_disjoint, Finset.card_union_of_disjoint, ← h1]
    · ring
    · rw [Finset.disjoint_left]
      intro σ h3 h4
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at h3 h4
      rw [h4] at h3; exact lt_irrefl _ h3
    · rw [Finset.disjoint_left]
      intro σ h3 h4
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_union] at h3 h4
      rcases h4 with h4 | h4
      · exact lt_asymm h3 h4
      · rw [h4] at h3; exact lt_irrefl _ h3

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]
  {L : Type*} [Field L] [Algebra K L] [FiniteDimensional K L]
  {R : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] [IsRealClosed R] [Algebra K R]

/-- The signature of the trace form: the number of positive (negative) squares in a diagonal form is at most
half of the degree (less than half of the degree), depending on whether there is a homomorphism to `R`. -/
theorem signature (hR : ∀ a : K, 0 < a → 0 < algebraMap K R a) {n : ℕ} (b : Basis (Fin n) K L)
    (hb : ∀ j k, j ≠ k → Algebra.trace K L (b j * b k) = 0) :
    (IsEmpty (L →ₐ[K] R) → 2 * (Finset.univ.filter fun j => 0 < Algebra.trace K L (b j * b j)).card ≤ n) ∧
    (Nonempty (L →ₐ[K] R) → 2 * (Finset.univ.filter fun j => Algebra.trace K L (b j * b j) < 0).card < n) := by
  classical
  let C := AlgebraicClosure R
  obtain ⟨i, re, im, c, hi, hz, hc⟩ := exists_conj R
  have hre (r : R) : re (algebraMap R C r) = r ∧ im (algebraMap R C r) = 0 := by
    refine re_im_unique hi ?_
    rw [← hz, map_zero, zero_mul, add_zero]
  have hcc (z : C) : c (c z) = z := by
    have h1 := hz (c z)
    have h2 : algebraMap R C (re z) + algebraMap R C (-im z) * i =
        algebraMap R C (re (c z)) + algebraMap R C (im (c z)) * i := by
      rw [← h1, hc, map_neg]; ring
    obtain ⟨h3, h4⟩ := re_im_unique hi h2
    rw [hc (c z), ← h3, ← h4, map_neg, neg_mul, sub_neg_eq_add, ← hz]
  let c' : (L →ₐ[K] C) → (L →ₐ[K] C) := fun σ => (c.restrictScalars K).comp σ
  have hc' (σ x) : c' σ x = c (σ x) := rfl
  obtain ⟨T, hT, hcard⟩ := exists_half c' fun σ => AlgHom.ext fun x => hcc _
  rw [AlgHom.card, Module.finrank_eq_card_basis b, Fintype.card_fin] at hcard
  -- real embeddings
  have hreal (σ : L →ₐ[K] C) (hσ : c' σ = σ) (x : L) : im (σ x) = 0 := by
    have h1 : c (σ x) = σ x := DFunLike.congr_fun hσ x
    have h2 : algebraMap R C (re (σ x)) + algebraMap R C (-im (σ x)) * i =
        algebraMap R C (re (σ x)) + algebraMap R C (im (σ x)) * i := by
      rw [← hz, map_neg]
      conv_rhs => rw [← h1, hc]
      ring
    have := (re_im_unique hi h2).2
    linarith
  let val (σ : L →ₐ[K] C) : (Fin n → R) →ₗ[R] C :=
    { toFun := fun x => ∑ j, algebraMap R C (x j) * σ (b j)
      map_add' := fun x y => by simp [add_mul, Finset.sum_add_distrib]
      map_smul' := fun r x => by
        simp only [Pi.smul_apply, smul_eq_mul, map_mul, RingHom.id_apply, Algebra.smul_def, Finset.mul_sum]
        exact Finset.sum_congr rfl fun _ _ => by ring }
  have hval (σ x) : val σ x = ∑ j, algebraMap R C (x j) * σ (b j) := rfl
  have hvalc (σ x) : val (c' σ) x = c (val σ x) := by
    rw [hval, hval, map_sum]
    exact Finset.sum_congr rfl fun j _ => by rw [map_mul, AlgHom.commutes, hc']
  have hvalre (σ x) : re (val (c' σ) x) = re (val σ x) ∧ im (val (c' σ) x) = -im (val σ x) := by
    refine re_im_unique hi ?_
    rw [← hz, hvalc, hc, map_neg]; ring
  have hQ (x : Fin n → R) : ∑ σ : L →ₐ[K] C, val σ x * val σ x =
      algebraMap R C (∑ j, algebraMap K R (Algebra.trace K L (b j * b j)) * (x j * x j)) := by
    have h1 (σ : L →ₐ[K] C) : val σ x * val σ x =
        ∑ j, ∑ k, algebraMap R C (x j * x k) * σ (b j * b k) := by
      rw [hval, Finset.sum_mul_sum]
      refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
      rw [map_mul, map_mul]; ring
    rw [Finset.sum_congr rfl fun σ _ => h1 σ, Finset.sum_comm, map_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [Finset.sum_comm]
    have h2 (k) : ∑ σ : L →ₐ[K] C, algebraMap R C (x j * x k) * σ (b j * b k) =
        algebraMap R C (x j * x k) * algebraMap K C (Algebra.trace K L (b j * b k)) := by
      rw [← Finset.mul_sum, trace_eq_sum_embeddings]
    rw [Finset.sum_congr rfl fun k _ => h2 k, Finset.sum_eq_single j]
    · rw [map_mul (algebraMap R C) (algebraMap K R _), ← IsScalarTower.algebraMap_apply K R C]; ring
    · intro k _ hk; rw [hb j k hk.symm, map_zero, mul_zero]
    · simp
  have hsq (z : C) : z * z = algebraMap R C (re z * re z - im z * im z) + algebraMap R C (2 * re z * im z) * i := by
    conv_lhs => rw [hz z]
    simp only [map_sub, map_mul, map_ofNat]
    linear_combination (algebraMap R C (im z) * algebraMap R C (im z)) * hi
  constructor
  · intro hemp
    have hfix : (Finset.univ.filter fun σ => c' σ = σ).card = 0 := by
      rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
      intro σ _ hσ
      have h1 (x) : algebraMap R C (re (σ x)) = σ x := by
        conv_rhs => rw [hz (σ x), hreal σ hσ x, map_zero, zero_mul, add_zero]
      have hinj := (algebraMap R C).injective
      exact hemp.false
        { toFun := fun x => re (σ x)
          map_one' := hinj (by rw [h1, map_one, map_one])
          map_mul' := fun x y => hinj (by rw [h1, map_mul, map_mul, h1, h1])
          map_zero' := hinj (by rw [h1, map_zero, map_zero])
          map_add' := fun x y => hinj (by rw [h1, map_add, map_add, h1, h1])
          commutes' := fun a => hinj (by
            change algebraMap R C (re (σ (algebraMap K L a))) = _
            rw [h1, AlgHom.commutes, ← IsScalarTower.algebraMap_apply K R C]) }
    by_contra! hlt
    obtain ⟨x, hx0, hxP, hx⟩ := exists_kernel (R := R)
      (Finset.univ.filter fun j => 0 < Algebra.trace K L (b j * b j)) T (fun σ => re ∘ₗ val σ) (by omega)
    have hre0 (σ) : re (val σ x) = 0 := by
      rcases hT σ with h | h | h
      · exact hx σ h
      · rw [← (hvalre σ x).1]; exact hx _ h
      · exfalso
        have : σ ∈ Finset.univ.filter fun σ => c' σ = σ := by simp [h]
        rw [Finset.card_eq_zero.1 hfix] at this
        exact absurd this (Finset.notMem_empty _)
    have h1 : algebraMap R C (∑ σ : L →ₐ[K] C, -(im (val σ x) * im (val σ x))) =
        algebraMap R C (∑ j, algebraMap K R (Algebra.trace K L (b j * b j)) * (x j * x j)) := by
      rw [← hQ, map_sum]
      exact Finset.sum_congr rfl fun σ _ => by rw [hsq, hre0]; simp
    have h2 := (algebraMap R C).injective h1
    have h3 : ∑ σ : L →ₐ[K] C, -(im (val σ x) * im (val σ x)) ≤ 0 :=
      Finset.sum_nonpos fun σ _ => neg_nonpos.2 (mul_self_nonneg _)
    obtain ⟨j, hj⟩ := Function.ne_iff.1 hx0
    have h4 : 0 < ∑ j, algebraMap K R (Algebra.trace K L (b j * b j)) * (x j * x j) := by
      refine Finset.sum_pos' (fun k _ => ?_) ⟨j, Finset.mem_univ _, ?_⟩
      · by_cases hk : 0 < Algebra.trace K L (b k * b k)
        · exact mul_nonneg (hR _ hk).le (mul_self_nonneg _)
        · rw [hxP k (by simp [not_lt.1 hk]), mul_zero, mul_zero]
      · have hj' : 0 < Algebra.trace K L (b j * b j) := by
          by_contra hk
          exact hj (hxP j (by simp [not_lt.1 hk]))
        exact mul_pos (hR _ hj') (mul_self_pos.2 hj)
    linarith
  · rintro ⟨f⟩
    have hfix : 0 < (Finset.univ.filter fun σ => c' σ = σ).card := by
      refine Finset.card_pos.2 ⟨(IsScalarTower.toAlgHom K R C).comp f, ?_⟩
      rw [Finset.mem_filter]
      exact ⟨Finset.mem_univ _, AlgHom.ext fun x => c.commutes (f x)⟩
    by_contra! hlt
    obtain ⟨x, hx0, hxP, hx⟩ := exists_kernel (R := R)
      (Finset.univ.filter fun j => Algebra.trace K L (b j * b j) < 0) T (fun σ => im ∘ₗ val σ) (by omega)
    have him0 (σ) : im (val σ x) = 0 := by
      rcases hT σ with h | h | h
      · exact hx σ h
      · have h1 := (hvalre σ x).2
        have h2 : im (val (c' σ) x) = 0 := hx _ h
        rw [h2] at h1; linarith
      · have h1 := (hvalre σ x).2
        rw [h] at h1; linarith
    have h1 : algebraMap R C (∑ σ : L →ₐ[K] C, re (val σ x) * re (val σ x)) =
        algebraMap R C (∑ j, algebraMap K R (Algebra.trace K L (b j * b j)) * (x j * x j)) := by
      rw [← hQ, map_sum]
      exact Finset.sum_congr rfl fun σ _ => by rw [hsq, him0]; simp
    have h2 := (algebraMap R C).injective h1
    have h3 : 0 ≤ ∑ σ : L →ₐ[K] C, re (val σ x) * re (val σ x) :=
      Finset.sum_nonneg fun σ _ => mul_self_nonneg _
    obtain ⟨j, hj⟩ := Function.ne_iff.1 hx0
    have hR' (a : K) (ha : a < 0) : algebraMap K R a < 0 := by
      have := hR (-a) (neg_pos.2 ha)
      rw [map_neg] at this; linarith
    have h4 : 0 < ∑ j, -(algebraMap K R (Algebra.trace K L (b j * b j)) * (x j * x j)) := by
      refine Finset.sum_pos' (fun k _ => ?_) ⟨j, Finset.mem_univ _, ?_⟩
      · by_cases hk : Algebra.trace K L (b k * b k) < 0
        · have := mul_nonneg (neg_nonneg.2 (hR' _ hk).le) (mul_self_nonneg (x k))
          linarith
        · rw [hxP k (by simp [not_lt.1 hk]), mul_zero, mul_zero, neg_zero]
      · have hj' : Algebra.trace K L (b j * b j) < 0 := by
          by_contra hk
          exact hj (hxP j (by simp [not_lt.1 hk]))
        have := mul_pos (neg_pos.2 (hR' _ hj')) (mul_self_pos.2 hj)
        linarith
    rw [Finset.sum_neg_distrib, ← h2] at h4
    linarith

/-- If the finite extension `L` of the ordered field `K` embeds in one real closed extension of `K`, it embeds
in all of them. -/
theorem exists_hom (hR : ∀ a : K, 0 < a → 0 < algebraMap K R a) {R' : Type*} [Field R'] [LinearOrder R']
    [IsStrictOrderedRing R'] [IsRealClosed R'] [Algebra K R'] (hR' : ∀ a : K, 0 < a → 0 < algebraMap K R' a)
    (f : L →ₐ[K] R) : Nonempty (L →ₐ[K] R') := by
  classical
  by_contra hemp
  rw [not_nonempty_iff] at hemp
  haveI : Invertible (2 : K) := invertibleOfNonzero two_ne_zero
  obtain ⟨b, hb⟩ := LinearMap.BilinForm.exists_orthogonal_basis (K := K) (B := Algebra.traceForm K L)
    ⟨(Algebra.traceForm_isSymm K (S := L)).eq⟩
  have hb' : ∀ j k, j ≠ k → Algebra.trace K L (b j * b k) = 0 := fun j k h => hb h
  have h1 := (signature hR' b hb').1 hemp
  have h2 := (signature hR b hb').2 ⟨f⟩
  have h3 (j) : Algebra.trace K L (b j * b j) ≠ 0 :=
    hb.not_isOrtho_basis_self_of_separatingLeft (traceForm_nondegenerate K L).1 j
  have h4 : (Finset.univ : Finset (Fin (finrank K L))) =
      (Finset.univ.filter fun j => 0 < Algebra.trace K L (b j * b j)) ∪
        Finset.univ.filter fun j => Algebra.trace K L (b j * b j) < 0 := by
    ext j
    simpa using (lt_or_gt_of_ne (h3 j)).symm
  have h5 := Finset.card_union_le (Finset.univ.filter fun j => 0 < Algebra.trace K L (b j * b j))
    (Finset.univ.filter fun j => Algebra.trace K L (b j * b j) < 0)
  rw [← h4, Finset.card_univ, Fintype.card_fin] at h5
  omega

end signature

section uniqueness

theorem IsRealClosure.exists_algHom {K R R' : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]
    [Field R] [LinearOrder R] [Algebra K R] [Field R'] [LinearOrder R'] [Algebra K R']
    (h : IsRealClosure K R) (h' : IsRealClosure K R') : Nonempty (R →ₐ[K] R') := by
  haveI := h.strictOrdered
  haveI := h'.strictOrdered
  haveI := h.realClosed
  haveI := h'.realClosed
  haveI := h.algebraic
  refine Field.nonempty_algHom_of_exists_root fun x => ?_
  have hx : IsIntegral K x := Algebra.IsIntegral.isIntegral x
  haveI : FiniteDimensional K (IntermediateField.adjoin K {x}) := IntermediateField.adjoin.finiteDimensional hx
  have pos (a : K) (ha : 0 < a) : 0 < algebraMap K R a := by
    have := lt_iff_lt_of_le_iff_le (h.le_iff a 0)
    rw [map_zero] at this; exact this.2 ha
  have pos' (a : K) (ha : 0 < a) : 0 < algebraMap K R' a := by
    have := lt_iff_lt_of_le_iff_le (h'.le_iff a 0)
    rw [map_zero] at this; exact this.2 ha
  obtain ⟨g⟩ := exists_hom (R := R) (R' := R') pos pos' (IntermediateField.val (IntermediateField.adjoin K {x}))
  refine ⟨g (IntermediateField.AdjoinSimple.gen K x), ?_⟩
  have h1 : aeval (IntermediateField.AdjoinSimple.gen K x) (minpoly K x) = 0 := by
    have := minpoly.aeval K (IntermediateField.AdjoinSimple.gen K x)
    rwa [IntermediateField.minpoly_gen] at this
  rw [aeval_algHom_apply, h1, map_zero]

/-- Homomorphisms of real closed fields are strictly increasing. -/
theorem strictMono_hom {R R' : Type*} [Field R] [LinearOrder R] [IsStrictOrderedRing R] [IsRealClosed R]
    [Field R'] [LinearOrder R'] [IsStrictOrderedRing R'] (f : R →+* R') : StrictMono f := by
  refine Monotone.strictMono_of_injective (fun a b hab => ?_) f.injective
  obtain ⟨c, hc⟩ := IsSquare.of_nonneg (sub_nonneg.2 hab)
  rw [← sub_nonneg, ← map_sub, hc, map_mul]
  exact mul_self_nonneg _

theorem eq_of_algHom {K R : Type*} [Field K] [Field R] [LinearOrder R] [IsStrictOrderedRing R] [IsRealClosed R]
    [Algebra K R] [Algebra.IsAlgebraic K R] (e : R →ₐ[K] R) (x : R) : e x = x := by
  have hm : StrictMono e := strictMono_hom (e : R →+* R)
  have hp : minpoly K x ≠ 0 := minpoly.ne_zero (Algebra.IsIntegral.isIntegral x)
  have hroot (n : ℕ) : e^[n] x ∈ (minpoly K x).rootSet R := by
    rw [mem_rootSet_of_ne hp]
    induction n with
    | zero => exact minpoly.aeval K x
    | succ n ih => rw [Function.iterate_succ_apply', aeval_algHom_apply, ih, map_zero]
  by_contra hne
  have hinj : Function.Injective fun n => e^[n] x := by
    rcases lt_or_gt_of_ne hne with h | h
    · exact (strictAnti_nat_of_succ_lt fun n => by
        rw [Function.iterate_succ_apply]; exact hm.iterate n h).injective
    · exact (strictMono_nat_of_lt_succ fun n => by
        rw [Function.iterate_succ_apply]; exact hm.iterate n h).injective
  exact Set.infinite_of_injective_forall_mem hinj hroot (rootSet_finite _ _)

end uniqueness

/-- Q2068227, **Artin–Schreier theorem** on real closures: every ordered field `K` has a real closure, that is,
a real closed algebraic extension with an order that extends the order of `K`; and for any two real closures
`R` and `R'` of `K` there is exactly one isomorphism of fields from `R` to `R'` over `K`. This isomorphism
preserves the order. -/
theorem artin_schreier_realClosure (K : Type u) [Field K] [LinearOrder K] [IsStrictOrderedRing K] :
    (∃ (R : Type u) (_ : Field R) (_ : LinearOrder R) (_ : Algebra K R), IsRealClosure K R) ∧
    ∀ (R R' : Type*) [Field R] [LinearOrder R] [Algebra K R] [Field R'] [LinearOrder R'] [Algebra K R'],
      IsRealClosure K R → IsRealClosure K R' →
        ∃ e : R ≃ₐ[K] R', (∀ e' : R ≃ₐ[K] R', e' = e) ∧ ∀ x y, e x ≤ e y ↔ x ≤ y := by
  refine ⟨exists_realClosure K, ?_⟩
  intro R R' _ _ _ _ _ _ h h'
  obtain ⟨f⟩ := h.exists_algHom h'
  obtain ⟨g⟩ := h'.exists_algHom h
  haveI := h.strictOrdered
  haveI := h'.strictOrdered
  haveI := h.realClosed
  haveI := h'.realClosed
  haveI := h.algebraic
  haveI := h'.algebraic
  let e : R ≃ₐ[K] R' := AlgEquiv.ofAlgHom f g (AlgHom.ext fun x => eq_of_algHom (f.comp g) x)
    (AlgHom.ext fun x => eq_of_algHom (g.comp f) x)
  refine ⟨e, fun e' => AlgEquiv.ext fun x => ?_, fun x y => (strictMono_hom (f : R →+* R')).le_iff_le⟩
  have := eq_of_algHom (e.symm.toAlgHom.comp e'.toAlgHom) x
  exact (AlgEquiv.symm_apply_eq e).1 this

end Thousand.Algebra3RealClosure
