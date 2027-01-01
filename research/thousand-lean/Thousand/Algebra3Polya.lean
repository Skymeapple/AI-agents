import Mathlib.GroupTheory.GroupAction.Quotient
import Mathlib.GroupTheory.Perm.Cycle.Basic
import Mathlib.Algebra.MvPolynomial.Eval
import Mathlib.RingTheory.MvPowerSeries.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finsupp.Interval
import Mathlib.Tactic

/-! # The Pólya enumeration theorem -/

open MulAction

namespace Thousand.Algebra3Polya

attribute [local instance] arrowAction
open scoped Classical in
attribute [local instance] Classical.propDecidable

variable {G X : Type*} [Group G] [Fintype G] [MulAction G X] [Fintype X]

/-- The cycles of a permutation (fixed points are cycles of length `1`): the classes of the relation
`SameCycle`. -/
abbrev Cycles (s : Equiv.Perm X) : Type _ := Quotient (Equiv.Perm.SameCycle.setoid s)

/-- The length of a cycle. -/
noncomputable def len {s : Equiv.Perm X} (q : Cycles s) : ℕ := Fintype.card {x : X // (⟦x⟧ : Cycles s) = q}

/-- The cycle index of the action of `G` on `X`: the average over `g` of the monomials `t_1 ^ j_1 t_2 ^ j_2 ⋯`,
where `j_k` is the number of cycles of length `k` of `g`. -/
noncomputable def cycleIndex (G X : Type*) [Group G] [Fintype G] [MulAction G X] [Fintype X] : MvPolynomial ℕ ℚ :=
  MvPolynomial.C ((Fintype.card G : ℚ)⁻¹) * ∑ g : G, ∏ q : Cycles (toPerm g : Equiv.Perm X), MvPolynomial.X (len q)

theorem arrow_smul {C : Type*} (g : G) (φ : X → C) (x : X) : (g • φ) x = φ (g⁻¹ • x) := rfl

/-- The weight of a colouring is invariant. -/
theorem prod_smul {C R : Type*} [CommMonoid R] (w : C → R) (g : G) (φ : X → C) :
    ∏ x, w ((g • φ) x) = ∏ x, w (φ x) :=
  Equiv.prod_comp (toPerm g⁻¹ : Equiv.Perm X) fun x => w (φ x)

/-- The weight of a class of colourings. -/
def orbitWeight {C R : Type*} [CommMonoid R] (w : C → R) : orbitRel.Quotient G (X → C) → R :=
  Quotient.lift (fun φ => ∏ x, w (φ x)) (by
    rintro φ ψ ⟨g, rfl⟩
    exact prod_smul w g ψ)

/-- Burnside's lemma with weights. -/
theorem burnside {A R : Type*} [CommRing R] [MulAction G A] [Fintype A] (W : orbitRel.Quotient G A → R) :
    (Fintype.card G : R) * ∑ o, W o = ∑ g : G, ∑ a : {a : A // g • a = a}, W ⟦a.1⟧ := by
  have h1 : ∑ g : G, ∑ a : {a : A // g • a = a}, W ⟦a.1⟧ = ∑ a : A, (Fintype.card (stabilizer G a) : R) * W ⟦a⟧ := by
    have h2 (g : G) : ∑ a : {a : A // g • a = a}, W ⟦a.1⟧ = ∑ a : A, if g • a = a then W ⟦a⟧ else 0 := by
      rw [← Finset.sum_filter]
      exact (Finset.sum_subtype (Finset.univ.filter fun a : A => g • a = a) (by simp) fun a => W ⟦a⟧).symm
    simp_rw [h2]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
    congr 2
    rw [Fintype.card_subtype]
    rfl
  rw [h1, Finset.mul_sum, ← Finset.sum_fiberwise (s := Finset.univ) (g := fun a : A => (⟦a⟧ : orbitRel.Quotient G A))]
  refine Finset.sum_congr rfl fun o _ => ?_
  have h3 : ∀ a ∈ Finset.univ.filter (fun a : A => (⟦a⟧ : orbitRel.Quotient G A) = o),
      (Fintype.card (stabilizer G a) : R) * W ⟦a⟧ * (1 : R) = (Fintype.card (stabilizer G a) : R) * W o := by
    intro a ha
    rw [(Finset.mem_filter.1 ha).2, mul_one]
  induction o using Quotient.inductionOn with
  | _ b =>
  have h4 : ∀ a ∈ Finset.univ.filter (fun a : A => (⟦a⟧ : orbitRel.Quotient G A) = ⟦b⟧),
      (Fintype.card (stabilizer G a) : R) * W ⟦a⟧ = (Fintype.card (stabilizer G b) : R) * W ⟦b⟧ := by
    intro a ha
    have ha' := (Finset.mem_filter.1 ha).2
    rw [ha']
    congr 2
    exact Fintype.card_congr (stabilizerEquivStabilizerOfOrbitRel (Quotient.exact ha')).toEquiv
  rw [Finset.sum_congr rfl h4, Finset.sum_const, nsmul_eq_mul, ← mul_assoc]
  congr 1
  rw [← card_orbit_mul_card_stabilizer_eq_card_group G b]
  push_cast
  congr 2
  rw [Fintype.card_subtype]
  refine congrArg Finset.card ?_
  ext a
  simp only [Finset.mem_filter, Finset.mem_univ, true_and]
  exact ⟨fun h => Quotient.sound h, fun h => Quotient.exact h⟩

/-- Colourings fixed by a permutation are colourings of its cycles. -/
def fixedEquiv {C : Type*} (g : G) :
    {φ : X → C // g • φ = φ} ≃ (Cycles (toPerm g : Equiv.Perm X) → C) where
  toFun φ := Quotient.lift φ.1 (by
    have h (x : X) : φ.1 (g • x) = φ.1 x := by
      conv_lhs => rw [← φ.2]
      rw [arrow_smul, inv_smul_smul]
    have h' (x : X) : φ.1 (g⁻¹ • x) = φ.1 x := by rw [← h, smul_inv_smul]
    rintro x y ⟨k, rfl⟩
    have h1 : ((toPerm g : Equiv.Perm X) ^ k) x = (g ^ k) • x := by
      rw [show (toPerm g : Equiv.Perm X) = toPermHom G X g from rfl, ← map_zpow]; rfl
    rw [h1]
    induction k using Int.induction_on with
    | zero => simp
    | succ n ih => rw [add_comm, zpow_add, zpow_one, mul_smul, h]; exact ih (by rw [show (toPerm g : Equiv.Perm X) = toPermHom G X g from rfl, ← map_zpow]; rfl)
    | pred n ih => rw [sub_eq_add_neg, add_comm, zpow_add, zpow_neg_one, mul_smul, h']; exact ih (by rw [show (toPerm g : Equiv.Perm X) = toPermHom G X g from rfl, ← map_zpow]; rfl))
  invFun ψ := ⟨fun x => ψ ⟦x⟧, by
    funext x
    rw [arrow_smul]
    exact congrArg ψ (Quotient.sound ⟨1, by simp⟩)⟩
  left_inv φ := rfl
  right_inv ψ := by
    funext q
    induction q using Quotient.inductionOn with
    | _ x => rfl

theorem sum_fixed {C R : Type*} [Fintype C] [CommRing R] (w : C → R) (g : G) :
    ∑ φ : {φ : X → C // g • φ = φ}, ∏ x, w (φ.1 x) =
      ∏ q : Cycles (toPerm g : Equiv.Perm X), ∑ c, w c ^ len q := by
  rw [Finset.prod_univ_sum, Fintype.piFinset_univ]
  refine Fintype.sum_equiv (fixedEquiv g) _ _ fun φ => ?_
  rw [← Finset.prod_fiberwise (s := Finset.univ) (g := fun x : X => (⟦x⟧ : Cycles (toPerm g : Equiv.Perm X)))]
  refine Finset.prod_congr rfl fun q _ => ?_
  have h1 : ∀ x ∈ Finset.univ.filter (fun x : X => (⟦x⟧ : Cycles (toPerm g : Equiv.Perm X)) = q),
      w (φ.1 x) = w (fixedEquiv g φ q) := by
    intro x hx
    rw [← (Finset.mem_filter.1 hx).2]; rfl
  rw [Finset.prod_congr rfl h1, Finset.prod_const, len, Fintype.card_subtype]

/-- Q1037559, **Pólya enumeration theorem**, finitely many colours: let the finite group `G` act on the finite
set `X`, and let `w` be a function from the finite set `C` of colours to a commutative `ℚ`-algebra. The sum of the
weights `∏ x, w (φ x)` over all colourings `φ : X → C` up to the action of `G` is the value of the
cycle index at `t_k = ∑ c, w c ^ k`. -/
theorem polya {C R : Type*} [Fintype C] [CommRing R] [Algebra ℚ R] (w : C → R) :
    ∑ o : orbitRel.Quotient G (X → C), orbitWeight w o =
      MvPolynomial.aeval (fun k => ∑ c, w c ^ k) (cycleIndex G X) := by
  have h1 := burnside (G := G) (A := X → C) (orbitWeight w)
  have h2 : (algebraMap ℚ R (Fintype.card G : ℚ)⁻¹) * (Fintype.card G : R) = 1 := by
    rw [← map_natCast (algebraMap ℚ R), ← map_mul, inv_mul_cancel₀ (by exact_mod_cast Fintype.card_ne_zero), map_one]
  rw [cycleIndex, map_mul, MvPolynomial.aeval_C, map_sum]
  simp only [map_prod, MvPolynomial.aeval_X]
  rw [← one_mul (∑ o, _), ← h2, mul_assoc, h1]
  refine congrArg (_ * ·) (Finset.sum_congr rfl fun g _ => ?_)
  convert sum_fixed w g
  rfl

/-- The number of colourings with `|C|` colours up to symmetry is the value of the cycle index at
`t_1 = t_2 = ⋯ = |C|`. -/
theorem polya_count {C : Type*} [Fintype C] :
    (Nat.card (orbitRel.Quotient G (X → C)) : ℚ) =
      MvPolynomial.eval (fun _ => (Fintype.card C : ℚ)) (cycleIndex G X) := by
  have h := polya (G := G) (X := X) (C := C) (R := ℚ) fun _ => 1
  have h1 : ∀ o : orbitRel.Quotient G (X → C), orbitWeight (fun _ : C => (1 : ℚ)) o = 1 := by
    intro o
    induction o using Quotient.inductionOn with
    | _ φ => exact Finset.prod_const_one
  simp only [h1, one_pow, Finset.sum_const, nsmul_eq_mul, mul_one, Finset.card_univ] at h
  rw [Nat.card_eq_fintype_card, h]; rfl

section series

variable {σ C : Type*} (w : C → σ →₀ ℕ)

/-- The generating function of the colours, with `t ^ k` in place of `t`: the coefficient of `t ^ m` is the
number of colours `c` with `k • w c = m`. -/
noncomputable def colourSeries (k : ℕ) : MvPowerSeries σ ℚ := fun m => Nat.card {c // k • w c = m}

/-- The weight of a class of colourings, for weights in `ℕ ^ σ`: the sum of the weights of the colours. -/
noncomputable def orbitDeg : orbitRel.Quotient G (X → C) → (σ →₀ ℕ) :=
  Quotient.lift (fun φ => ∑ x, w (φ x)) (by
    rintro φ ψ ⟨g, rfl⟩
    exact Equiv.sum_comp (toPerm g⁻¹ : Equiv.Perm X) fun x => w (ψ x))

/-- Equal coefficients up to degree `n`. -/
def Agree (n : σ →₀ ℕ) (a b : MvPowerSeries σ ℚ) : Prop := ∀ m ≤ n, MvPowerSeries.coeff m a = MvPowerSeries.coeff m b

theorem Agree.mul {n : σ →₀ ℕ} {a b c d : MvPowerSeries σ ℚ} (h : Agree n a b) (h' : Agree n c d) :
    Agree n (a * c) (b * d) := by
  intro m hm
  rw [MvPowerSeries.coeff_mul, MvPowerSeries.coeff_mul]
  refine Finset.sum_congr rfl fun p hp => ?_
  have hp' := Finset.mem_antidiagonal.1 hp
  rw [h p.1 (le_trans (by rw [← hp']; exact le_self_add) hm), h' p.2 (le_trans (by rw [← hp']; exact le_add_self) hm)]

theorem Agree.prod {n : σ →₀ ℕ} {κ : Type*} (s : Finset κ) {a b : κ → MvPowerSeries σ ℚ} (h : ∀ i ∈ s, Agree n (a i) (b i)) :
    Agree n (∏ i ∈ s, a i) (∏ i ∈ s, b i) := by
  induction s using Finset.induction_on with
  | empty => exact fun _ _ => rfl
  | insert i s hi ih =>
    rw [Finset.prod_insert hi, Finset.prod_insert hi]
    exact (h i (Finset.mem_insert_self i s)).mul (ih fun j hj => h j (Finset.mem_insert_of_mem hj))

theorem agree_aeval {n : σ →₀ ℕ} {a b : ℕ → MvPowerSeries σ ℚ} (h : ∀ k, 1 ≤ k → Agree n (a k) (b k)) :
    Agree n (MvPolynomial.aeval a (cycleIndex G X)) (MvPolynomial.aeval b (cycleIndex G X)) := by
  rw [cycleIndex, map_mul, map_mul, MvPolynomial.aeval_C, MvPolynomial.aeval_C, map_sum, map_sum]
  refine Agree.mul (fun _ _ => rfl) fun m hm => ?_
  rw [map_sum, map_sum]
  refine Finset.sum_congr rfl fun g _ => ?_
  simp only [map_prod, MvPolynomial.aeval_X]
  refine Agree.prod _ (fun q _ => h _ ?_) m hm
  obtain ⟨x, hx⟩ := Quotient.exists_rep q
  exact Fintype.card_pos_iff.2 ⟨⟨x, hx⟩⟩

/-- **Pólya enumeration theorem** with generating functions: let the colours have weights in `ℕ ^ σ`, with only
finitely many colours of each weight, and let `f` be the generating function of the colours. The number of
colourings of `X` of total weight `n` up to the action of `G` is the coefficient of `t ^ n` in the value of the
cycle index at `t_k = f (t ^ k)`. -/
theorem polya_series (hw : ∀ m, {c | w c = m}.Finite) (n : σ →₀ ℕ) :
    (Nat.card {o : orbitRel.Quotient G (X → C) // orbitDeg w o = n} : ℚ) =
      MvPowerSeries.coeff n (MvPolynomial.aeval (colourSeries w) (cycleIndex G X)) := by
  have hfin : {c | w c ≤ n}.Finite := by
    refine ((Set.finite_Iic n).biUnion fun m _ => hw m).subset fun c hc => ?_
    simp only [Set.mem_iUnion]
    exact ⟨w c, hc, rfl⟩
  let C' := {c // w c ≤ n}
  haveI : Fintype C' := hfin.fintype
  let w' : C' → MvPowerSeries σ ℚ := fun c => MvPowerSeries.monomial (w c.1) 1
  have hpow (c : C') (k : ℕ) : w' c ^ k = MvPowerSeries.monomial (k • w c.1) 1 := by
    rw [MvPowerSeries.monomial_pow, one_pow]
  have hagree : ∀ k, 1 ≤ k → Agree n (colourSeries w k) (∑ c, w' c ^ k) := by
    intro k hk m hm
    rw [map_sum]
    simp_rw [hpow, MvPowerSeries.coeff_monomial]
    rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_one]
    change (Nat.card {c // k • w c = m} : ℚ) = _
    congr 1
    rw [← Fintype.card_subtype, ← Nat.card_eq_fintype_card]
    refine Nat.card_congr ⟨fun c => ⟨⟨c.1, ?_⟩, c.2.symm⟩, fun c => ⟨c.1.1, c.2.symm⟩, fun _ => rfl, fun _ => rfl⟩
    exact (le_smul_of_one_le_left (zero_le (a := w c.1)) hk).trans (c.2.le.trans hm)
  rw [agree_aeval hagree n le_rfl, ← polya, map_sum]
  have hdeg (o : orbitRel.Quotient G (X → C')) :
      orbitWeight w' o = MvPowerSeries.monomial (orbitDeg (fun c : C' => w c.1) o) 1 := by
    induction o using Quotient.inductionOn with
    | _ φ =>
      change ∏ x, w' (φ x) = MvPowerSeries.monomial (∑ x, w (φ x).1) 1
      rw [MvPowerSeries.prod_monomial]; simp
  simp_rw [hdeg, MvPowerSeries.coeff_monomial]
  rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_one, ← Fintype.card_subtype, ← Nat.card_eq_fintype_card]
  congr 1
  let F : orbitRel.Quotient G (X → C') → orbitRel.Quotient G (X → C) :=
    Quotient.map (fun φ x => (φ x).1) (by rintro φ ψ ⟨g, rfl⟩; exact ⟨g, rfl⟩)
  have hF (o) : orbitDeg w (F o) = orbitDeg (fun c : C' => w c.1) o := by
    induction o using Quotient.inductionOn with
    | _ φ => rfl
  symm
  refine Nat.card_congr (Equiv.ofBijective (fun o => ⟨F o.1, (hF o.1).trans o.2.symm⟩) ⟨?_, ?_⟩)
  · rintro ⟨o, ho⟩ ⟨o', ho'⟩ h
    have h1 : F o = F o' := congrArg Subtype.val h
    refine Subtype.ext ?_
    change o = o'
    clear h ho ho'
    induction o using Quotient.inductionOn with
    | _ φ =>
    induction o' using Quotient.inductionOn with
    | _ ψ =>
    obtain ⟨g, hg⟩ := Quotient.exact h1
    exact Quotient.sound ⟨g, funext fun x => Subtype.ext (congrFun hg x)⟩
  · rintro ⟨o, ho⟩
    induction o using Quotient.inductionOn with
    | _ φ =>
    have h1 (x) : w (φ x) ≤ n := by
      rw [← ho]
      exact Finset.single_le_sum (f := fun x => w (φ x)) (fun _ _ => zero_le) (Finset.mem_univ x)
    exact ⟨⟨⟦fun x => ⟨φ x, h1 x⟩⟧, ho.symm⟩, rfl⟩

end series

end Thousand.Algebra3Polya
