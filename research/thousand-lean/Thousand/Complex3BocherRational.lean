import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Analysis.Calculus.Deriv.Polynomial
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Topology.Compactification.OnePoint.Basic
import Mathlib.Algebra.Polynomial.FieldDivision
import Mathlib.Tactic

/-!
# Bôcher's theorem on the critical points of rational functions
-/

set_option autoImplicit false

open Polynomial ComplexConjugate

namespace Thousand.BocherRational

/-- The force at `z` in the field of particles at the zeros (repelling) and the poles (attracting) of `p / q`, with masses
equal to the multiplicities, where the force is the mass times the inverse of the distance. -/
noncomputable def force (p q : ℂ[X]) (z : ℂ) : ℂ :=
  (p.roots.map fun a => (z - a) / (‖z - a‖ : ℂ) ^ 2).sum - (q.roots.map fun b => (z - b) / (‖z - b‖ : ℂ) ^ 2).sum

theorem conj_one_div (w : ℂ) : conj (1 / w) = w / (‖w‖ : ℂ) ^ 2 := by
  by_cases hw : w = 0
  · simp [hw]
  have h1 : conj w ≠ 0 := by simpa using hw
  rw [map_div₀, map_one, ← Complex.mul_conj']
  field_simp

theorem deriv_eq {p q : ℂ[X]} {z : ℂ} (hq : q.eval z ≠ 0) :
    deriv (fun w => p.eval w / q.eval w) z =
      (p.derivative.eval z * q.eval z - p.eval z * q.derivative.eval z) / q.eval z ^ 2 :=
  ((p.hasDerivAt z).div (q.hasDerivAt z) hq).deriv

theorem conj_force {p q : ℂ[X]} {z : ℂ} (hp : p.eval z ≠ 0) (hq : q.eval z ≠ 0) :
    conj (force p q z) = p.derivative.eval z / p.eval z - q.derivative.eval z / q.eval z := by
  rw [(IsAlgClosed.splits p).eval_derivative_div_eval_of_ne_zero hp,
    (IsAlgClosed.splits q).eval_derivative_div_eval_of_ne_zero hq, force, map_sub, map_multiset_sum, map_multiset_sum,
    Multiset.map_map, Multiset.map_map]
  congr 2 <;> refine Multiset.map_congr rfl fun a _ => ?_ <;>
    rw [Function.comp_apply, ← conj_one_div, Complex.conj_conj]

/-- Q5005143, **Bôcher's theorem**, first part: let `r = p / q` be a rational function in lowest terms, and let `z` be a point that is
not a pole. Then `z` is a zero of the derivative `r'` if and only if it is a multiple zero of `r` or a position of equilibrium
(not at a particle) in the field of force of particles at the zeros and poles of `r`. -/
theorem critical_iff {p q : ℂ[X]} (hp0 : p ≠ 0) {z : ℂ} (hz : q.eval z ≠ 0) :
    deriv (fun w => p.eval w / q.eval w) z = 0 ↔ 1 < p.rootMultiplicity z ∨ (p.eval z ≠ 0 ∧ force p q z = 0) := by
  rw [deriv_eq hz, div_eq_zero_iff, or_iff_left (pow_ne_zero 2 hz), one_lt_rootMultiplicity_iff_isRoot hp0]
  by_cases hp : p.eval z = 0
  · simp [hp, hz, IsRoot.def]
  · have h1 : force p q z = 0 ↔ p.derivative.eval z * q.eval z - p.eval z * q.derivative.eval z = 0 := by
      rw [← map_eq_zero (starRingEnd ℂ), conj_force hp hz, div_sub_div _ _ hp hz, div_eq_zero_iff,
        or_iff_left (mul_ne_zero hp hz)]
    simp [hp, IsRoot.def, h1]

/-- The function `A |ζ|² + 2 Re (conj B ζ) + D` on the Riemann sphere (only its sign matters, which at `∞` is that of
`A`). -/
noncomputable def form (A : ℝ) (B : ℂ) (D : ℝ) : OnePoint ℂ → ℝ :=
  fun ζ => ζ.elim A fun z => A * ‖z‖ ^ 2 + 2 * (conj B * z).re + D

/-- A **circular region** of the Riemann sphere: one of the two sides of a circle or a line, with or without the circle
itself. For `A > 0` it is a disc, for `A < 0` the exterior of a disc with `∞`, for `A = 0` a half plane. -/
def IsCircularRegion (C : Set (OnePoint ℂ)) : Prop :=
  ∃ (A : ℝ) (B : ℂ) (D : ℝ), A * D < ‖B‖ ^ 2 ∧ (C = {ζ | form A B D ζ ≤ 0} ∨ C = {ζ | form A B D ζ < 0})

/-- A closed disc is a circular region. -/
theorem isCircularRegion_closedBall (c : ℂ) {ρ : ℝ} (hρ : 0 < ρ) :
    IsCircularRegion ((fun z : ℂ => (z : OnePoint ℂ)) '' Metric.closedBall c ρ) := by
  refine ⟨1, -c, ‖c‖ ^ 2 - ρ ^ 2, by rw [norm_neg]; nlinarith, .inl ?_⟩
  ext ζ
  induction ζ using OnePoint.rec with
  | infty => simp [form]
  | coe z =>
    have h1 : ‖z - c‖ ^ 2 = ‖z‖ ^ 2 - 2 * (conj c * z).re + ‖c‖ ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_sub, Complex.normSq_eq_norm_sq, Complex.normSq_eq_norm_sq,
        mul_comm z]; ring
    have h2 : ‖z - c‖ ≤ ρ ↔ ‖z - c‖ ^ 2 ≤ ρ ^ 2 := (sq_le_sq₀ (norm_nonneg _) hρ.le).symm
    simp only [Set.mem_image, mem_closedBall_iff_norm, OnePoint.coe_eq_coe, exists_eq_right, Set.mem_ofPred_eq, h2, h1]
    change _ ↔ 1 * ‖z‖ ^ 2 + 2 * (conj (-c) * z).re + (‖c‖ ^ 2 - ρ ^ 2) ≤ 0
    rw [map_neg, neg_mul, Complex.neg_re]
    constructor <;> intro h <;> linarith

/-- The same form in the coordinate `w = 1 / (ζ - z)`. -/
noncomputable def form' (A : ℝ) (B : ℂ) (D : ℝ) (z w : ℂ) : ℝ :=
  form A B D z * ‖w‖ ^ 2 + 2 * ((A * conj z + conj B) * conj w).re + A

theorem form'_eq (A : ℝ) (B : ℂ) (D : ℝ) (z : ℂ) {w : ℂ} (hw : w ≠ 0) :
    form' A B D z w = ‖w‖ ^ 2 * form A B D ((z + 1 / w : ℂ) : OnePoint ℂ) := by
  change (A * ‖z‖ ^ 2 + 2 * (conj B * z).re + D) * ‖w‖ ^ 2 + 2 * ((A * conj z + conj B) * conj w).re + A =
    ‖w‖ ^ 2 * (A * ‖z + 1 / w‖ ^ 2 + 2 * (conj B * (z + 1 / w)).re + D)
  have hn' : w.re * w.re + w.im * w.im ≠ 0 := by rw [← Complex.normSq_apply]; simpa using hw
  simp only [← Complex.normSq_eq_norm_sq, Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
    Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.ofReal_re, Complex.ofReal_im, one_div, Complex.inv_re,
    Complex.inv_im, div_eq_mul_inv, Complex.one_re, Complex.one_im]
  have ht := mul_inv_cancel₀ hn'
  generalize (w.re * w.re + w.im * w.im)⁻¹ = t at ht ⊢
  linear_combination -(2 * A * (z.re * w.re - z.im * w.im) + A * (1 + (w.re * w.re + w.im * w.im) * t) +
    2 * (B.re * w.re - B.im * w.im)) * ht

theorem convexOn_form' (A : ℝ) (B : ℂ) (D : ℝ) {z : ℂ} (hz : 0 ≤ form A B D z) :
    ConvexOn ℝ Set.univ (form' A B D z) := by
  refine ⟨convex_univ, fun x _ y _ a b ha hb hab => ?_⟩
  have h1 : form' A B D z (a • x + b • y) =
      a * form' A B D z x + b * form' A B D z y - a * b * (form A B D z * Complex.normSq (x - y)) := by
    obtain rfl : b = 1 - a := by linarith
    simp only [form', ← Complex.normSq_eq_norm_sq, Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
      Complex.mul_im, Complex.conj_re, Complex.conj_im, Complex.ofReal_re, Complex.ofReal_im, Complex.real_smul,
      Complex.sub_re, Complex.sub_im]
    ring
  rw [h1, smul_eq_mul, smul_eq_mul]
  have : 0 ≤ a * b * (form A B D z * Complex.normSq (x - y)) := by
    have := Complex.normSq_nonneg (x - y); positivity
  linarith

/-- A multiset of points of a convex set has its mean value in the set. -/
theorem exists_mean {K : Set ℂ} (hK : Convex ℝ K) (s : Multiset ℂ) (hs : s ≠ 0) (h : ∀ w ∈ s, w ∈ K) :
    ∃ x ∈ K, s.sum = (s.card : ℂ) * x := by
  induction s using Multiset.induction with
  | empty => exact absurd rfl hs
  | cons a s ih =>
    by_cases h0 : s = 0
    · subst h0; exact ⟨a, h a (by simp), by simp⟩
    obtain ⟨x, hx, e⟩ := ih h0 fun w hw => h w (Multiset.mem_cons_of_mem hw)
    have hn : (0 : ℝ) < s.card + 1 := by positivity
    refine ⟨(s.card / (s.card + 1) : ℝ) • x + (1 / (s.card + 1) : ℝ) • a,
      hK hx (h a (Multiset.mem_cons_self a s)) (by positivity) (by positivity) (by field_simp), ?_⟩
    have hn' : (s.card : ℂ) + 1 ≠ 0 := by exact_mod_cast hn.ne'
    rw [Multiset.sum_cons, e, Multiset.card_cons]
    simp only [Complex.real_smul]; push_cast; field_simp; ring

/-- The convex set that corresponds to a circular region. -/
theorem exists_convex {C : Set (OnePoint ℂ)} (hC : IsCircularRegion C) {z : ℂ} (hz : (z : OnePoint ℂ) ∉ C) :
    ∃ K : Set ℂ, Convex ℝ K ∧ (0 ∈ K ↔ OnePoint.infty ∈ C) ∧
      ∀ w : ℂ, w ≠ 0 → (w ∈ K ↔ ((z + 1 / w : ℂ) : OnePoint ℂ) ∈ C) := by
  obtain ⟨A, B, D, -, rfl | rfl⟩ := hC
  · rw [Set.mem_ofPred_eq, not_le] at hz
    refine ⟨{w | form' A B D z w ≤ 0}, by simpa using (convexOn_form' A B D hz.le).convex_le 0, ?_, fun w hw => ?_⟩
    · simp [form', form]
    · rw [Set.mem_ofPred_eq, form'_eq A B D z hw, Set.mem_ofPred_eq]
      have : 0 < ‖w‖ ^ 2 := by positivity
      constructor <;> intro h <;> nlinarith
  · rw [Set.mem_ofPred_eq, not_lt] at hz
    refine ⟨{w | form' A B D z w < 0}, by simpa using (convexOn_form' A B D hz).convex_lt 0, ?_, fun w hw => ?_⟩
    · simp [form', form]
    · rw [Set.mem_ofPred_eq, form'_eq A B D z hw, Set.mem_ofPred_eq]
      have : 0 < ‖w‖ ^ 2 := by positivity
      constructor <;> intro h
      · by_contra h'; rw [not_lt] at h'; nlinarith [mul_nonneg this.le h']
      · exact mul_neg_of_pos_of_neg this h

theorem mean_mem {C : Set (OnePoint ℂ)} {z : ℂ} {p : ℂ[X]} {N : ℕ} (hN : 0 < N) (hpN : p.natDegree ≤ N)
    (hp : p ≠ 0) (hroot : ∀ a, p.IsRoot a → (a : OnePoint ℂ) ∈ C) (hinf : p.natDegree < N → OnePoint.infty ∈ C)
    {K : Set ℂ} (hK : Convex ℝ K) (h0 : 0 ∈ K ↔ OnePoint.infty ∈ C)
    (hKC : ∀ w : ℂ, w ≠ 0 → (w ∈ K ↔ ((z + 1 / w : ℂ) : OnePoint ℂ) ∈ C)) (hpz : p.eval z ≠ 0) :
    -(p.derivative.eval z / p.eval z) / N ∈ K := by
  set s : Multiset ℂ := (p.roots.map fun a => 1 / (a - z)) + Multiset.replicate (N - p.natDegree) 0 with hs
  have hcard : s.card = N := by
    rw [hs, Multiset.card_add, Multiset.card_map, Multiset.card_replicate, ← (IsAlgClosed.splits p).natDegree_eq_card_roots]
    omega
  have hsum : s.sum = -(p.derivative.eval z / p.eval z) := by
    rw [hs, Multiset.sum_add, Multiset.sum_replicate, smul_zero, add_zero,
      (IsAlgClosed.splits p).eval_derivative_div_eval_of_ne_zero hpz, ← Multiset.sum_map_neg]
    congr 1
    refine Multiset.map_congr rfl fun a _ => ?_
    rw [← neg_sub z a, one_div, one_div, inv_neg]
  obtain ⟨x, hx, e⟩ := exists_mean hK s (fun h => by rw [h, Multiset.card_zero] at hcard; omega) fun w hw => by
    rw [hs, Multiset.mem_add] at hw
    rcases hw with hw | hw
    · obtain ⟨a, ha, rfl⟩ := Multiset.mem_map.1 hw
      have hr : p.IsRoot a := (mem_roots hp).1 ha
      have haz : a - z ≠ 0 := sub_ne_zero.2 fun h => hpz (h ▸ hr)
      rw [hKC _ (one_div_ne_zero haz), one_div_one_div, add_sub_cancel]
      exact hroot a hr
    · obtain ⟨h1, rfl⟩ := Multiset.mem_replicate.1 hw
      exact h0.2 (hinf (by omega))
  rw [← hsum, e, hcard, mul_div_cancel_left₀ _ (by exact_mod_cast hN.ne')]
  exact hx

/-- Q5005143, **Bôcher's theorem** on critical points: let `r = p / q` be a rational function given by two nonzero polynomials that are not
both constant (a common root is excluded by the conditions below), and let
`C₁`, `C₂` be disjoint circular regions of the Riemann sphere such that `C₁` contains all zeros of `r` and `C₂` contains all
poles of `r` (the point `∞` is a zero if the degree of `q` is larger, and a pole if the degree of `p` is larger). Then each
finite critical point of `r` (a zero of `r'`) lies in `C₁` or in `C₂`. -/
theorem critical_points {p q : ℂ[X]} (hp : p ≠ 0) (hq : q ≠ 0)
    (hr : 0 < p.natDegree ∨ 0 < q.natDegree) {C₁ C₂ : Set (OnePoint ℂ)} (h₁ : IsCircularRegion C₁)
    (h₂ : IsCircularRegion C₂) (hdisj : Disjoint C₁ C₂)
    (hzero : ∀ a, p.IsRoot a → (a : OnePoint ℂ) ∈ C₁) (hzero' : p.natDegree < q.natDegree → OnePoint.infty ∈ C₁)
    (hpole : ∀ b, q.IsRoot b → (b : OnePoint ℂ) ∈ C₂) (hpole' : q.natDegree < p.natDegree → OnePoint.infty ∈ C₂)
    {z : ℂ} (hz : q.eval z ≠ 0) (hcrit : deriv (fun w => p.eval w / q.eval w) z = 0) :
    (z : OnePoint ℂ) ∈ C₁ ∪ C₂ := by
  by_contra hcon
  rw [Set.mem_union, not_or] at hcon
  have hpz : p.eval z ≠ 0 := fun h => hcon.1 (hzero z h)
  have h3 : force p q z = 0 := (((critical_iff hp hz).1 hcrit).resolve_left fun h =>
    hpz ((one_lt_rootMultiplicity_iff_isRoot hp).1 h).1).2
  have h4 := conj_force hpz hz
  rw [h3, map_zero, eq_comm, sub_eq_zero] at h4
  set N := max p.natDegree q.natDegree with hN
  have hN0 : 0 < N := by omega
  obtain ⟨K₁, c1, z1, k1⟩ := exists_convex h₁ hcon.1
  obtain ⟨K₂, c2, z2, k2⟩ := exists_convex h₂ hcon.2
  have m1 := mean_mem hN0 (le_max_left _ _) hp hzero (fun h => hzero' (by omega)) c1 z1 k1 hpz
  have m2 := mean_mem hN0 (le_max_right _ _) hq hpole (fun h => hpole' (by omega)) c2 z2 k2 hz
  rw [← h4] at m2
  set m := -(p.derivative.eval z / p.eval z) / N
  by_cases hm : m = 0
  · rw [hm] at m1 m2
    exact Set.disjoint_left.1 hdisj (z1.1 m1) (z2.1 m2)
  · exact Set.disjoint_left.1 hdisj ((k1 m hm).1 m1) ((k2 m hm).1 m2)

end Thousand.BocherRational
