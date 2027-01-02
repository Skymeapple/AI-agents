import Rosetta.Syntax
/-!
# What science adds: units and evidence

* A law may only relate quantities of equal dimension; then its truth does not
  depend on the choice of units (`units_invariant`).
* One observation can refute a universal law, and no finite number of
  observations can establish it (`refuted_by_one`, `not_proved_by_data`).
-/
namespace Rosetta

instance : Std.Associative (α := Rat) (· * ·) := ⟨Rat.mul_assoc⟩
instance : Std.Commutative (α := Rat) (· * ·) := ⟨Rat.mul_comm⟩

/-- Exponents of mass, length and time. -/
structure Dim where
  M : Int
  L : Int
  T : Int
deriving DecidableEq, Repr

def Dim.add (a b : Dim) : Dim := ⟨a.M + b.M, a.L + b.L, a.T + b.T⟩

/-- Dimension of a term; `none` if it adds unlike quantities. -/
def Term.dim (δ : Nat → Dim) : Term → Option Dim
  | .var n => some (δ n)
  | .lit _ => some ⟨0, 0, 0⟩
  | .add a b =>
      match a.dim δ, b.dim δ with
      | some d, some e => if d = e then some d else none
      | _, _ => none
  | .mul a b =>
      match a.dim δ, b.dim δ with
      | some d, some e => some (d.add e)
      | _, _ => none

def sameDim (δ : Nat → Dim) (a b : Term) : Bool :=
  match a.dim δ, b.dim δ with
  | some d, some e => d = e
  | _, _ => false

/-- Dimensional correctness. Bound variables take the dimension of their name. -/
def Form.dimOk (δ : Nat → Dim) : Form → Bool
  | .tt | .ff => true
  | .eq a b | .le a b => sameDim δ a b
  | .pred _ a => a.dim δ = some ⟨0, 0, 0⟩
  | .neg p | .all _ p | .ex _ p => p.dimOk δ
  | .and p q | .or p q | .imp p q | .iff p q => p.dimOk δ && q.dimOk δ

/-- Quantities are rational numbers relative to a system of units. -/
@[reducible] def ratModel (P : Nat → Rat → Prop) : Model :=
  ⟨Rat, fun n => (n : Rat), (· + ·), (· * ·), (· ≤ ·), P⟩

/-- A change of units: positive factors for mass, length and time. -/
structure Units where
  m : Rat
  l : Rat
  t : Rat
  hm : 0 < m
  hl : 0 < l
  ht : 0 < t

/-- The factor by which a quantity of dimension `d` is multiplied. -/
def Units.factor (u : Units) (d : Dim) : Rat := u.m ^ d.M * u.l ^ d.L * u.t ^ d.T

theorem Units.factor_pos (u : Units) (d : Dim) : 0 < u.factor d :=
  Rat.mul_pos (Rat.mul_pos (Rat.zpow_pos u.hm) (Rat.zpow_pos u.hl)) (Rat.zpow_pos u.ht)

theorem Units.factor_ne (u : Units) (d : Dim) : u.factor d ≠ 0 :=
  fun h => absurd (u.factor_pos d) (by rw [h]; exact Rat.lt_irrefl)

theorem ne_of_pos {q : Rat} (h : 0 < q) : q ≠ 0 :=
  fun e => absurd h (by rw [e]; exact Rat.lt_irrefl)

theorem Units.factor_add (u : Units) (d e : Dim) :
    u.factor (d.add e) = u.factor d * u.factor e := by
  simp only [factor, Dim.add, Rat.zpow_add (ne_of_pos u.hm), Rat.zpow_add (ne_of_pos u.hl),
    Rat.zpow_add (ne_of_pos u.ht)]
  ac_rfl

theorem Units.factor_zero (u : Units) : u.factor ⟨0, 0, 0⟩ = 1 := by
  simp [factor]

def rescale (u : Units) (δ : Nat → Dim) (ρ : Nat → Rat) : Nat → Rat :=
  fun x => u.factor (δ x) * ρ x

theorem rescale_upd (u : Units) (δ : Nat → Dim) (ρ : Nat → Rat) (x : Nat) (d : Rat) :
    upd (rescale u δ ρ) x (u.factor (δ x) * d) = rescale u δ (upd ρ x d) := by
  funext y; simp only [upd, rescale]; split <;> simp_all

theorem Term.eval_rescale (u : Units) (δ : Nat → Dim) (P : Nat → Rat → Prop)
    (ρ : Nat → Rat) (t : Term) : ∀ {d : Dim}, t.dim δ = some d →
      t.eval (ratModel P) (rescale u δ ρ) = u.factor d * t.eval (ratModel P) ρ := by
  induction t with
  | var n => intro d h; simp [Term.dim] at h; subst h; rfl
  | lit n => intro d h; simp [Term.dim] at h; subst h; simp [Units.factor_zero]
  | add a b iha ihb =>
    intro d h
    simp only [Term.dim] at h; split at h <;> simp at h
    rename_i ha hb; obtain ⟨rfl, rfl⟩ := h
    simp only [Term.eval, iha ha, ihb hb, Rat.mul_add]
  | mul a b iha ihb =>
    intro d h
    simp only [Term.dim] at h; split at h <;> simp at h
    rename_i ha hb; subst h
    simp only [Term.eval, iha ha, ihb hb, Units.factor_add]
    ac_rfl

theorem sameDim_iff {δ : Nat → Dim} {a b : Term} (h : sameDim δ a b = true) :
    ∃ d, a.dim δ = some d ∧ b.dim δ = some d := by
  simp only [sameDim] at h; split at h <;> simp at h
  rename_i ha hb; subst h; exact ⟨_, ha, hb⟩

theorem Rat.cancel {c a b : Rat} (hc : 0 < c) : c * a = c * b ↔ a = b := by
  refine ⟨fun h => ?_, fun h => h ▸ rfl⟩
  have := congrArg (c⁻¹ * ·) h
  simpa [← Rat.mul_assoc, Rat.inv_mul_cancel c (ne_of_pos hc)] using this

/-- **Dimensionally correct laws hold in all unit systems or in none.** -/
theorem units_invariant (u : Units) (δ : Nat → Dim) (P : Nat → Rat → Prop) (p : Form) :
    p.dimOk δ = true → ∀ ρ : Nat → Rat,
      (p.eval (ratModel P) (rescale u δ ρ) ↔ p.eval (ratModel P) ρ) := by
  induction p with
  | tt | ff => simp
  | eq a b =>
    intro h ρ
    obtain ⟨d, ha, hb⟩ := sameDim_iff h
    simp only [Form.eval, Term.eval_rescale u δ P ρ _ ha, Term.eval_rescale u δ P ρ _ hb]
    exact Rat.cancel (u.factor_pos d)
  | le a b =>
    intro h ρ
    obtain ⟨d, ha, hb⟩ := sameDim_iff h
    simp only [Form.eval, Term.eval_rescale u δ P ρ _ ha, Term.eval_rescale u δ P ρ _ hb]
    exact ⟨fun h => Rat.le_of_mul_le_mul_left h (u.factor_pos d),
      fun h => Rat.mul_le_mul_of_nonneg_left h (Rat.le_of_lt (u.factor_pos d))⟩
  | pred k a =>
    intro h ρ
    simp [Form.dimOk] at h
    simp only [Form.eval, Term.eval_rescale u δ P ρ _ h, Units.factor_zero, Rat.one_mul]
  | neg p ih => intro h ρ; exact not_congr (ih h ρ)
  | and p q ihp ihq =>
    intro h ρ; simp [Form.dimOk] at h; exact and_congr (ihp h.1 ρ) (ihq h.2 ρ)
  | or p q ihp ihq =>
    intro h ρ; simp [Form.dimOk] at h; exact or_congr (ihp h.1 ρ) (ihq h.2 ρ)
  | imp p q ihp ihq =>
    intro h ρ; simp [Form.dimOk] at h; exact imp_congr (ihp h.1 ρ) (ihq h.2 ρ)
  | iff p q ihp ihq =>
    intro h ρ; simp [Form.dimOk] at h; exact iff_congr (ihp h.1 ρ) (ihq h.2 ρ)
  | all x p ih =>
    intro h ρ
    refine ⟨fun H d => ?_, fun H d => ?_⟩
    · have := H (u.factor (δ x) * d)
      rw [rescale_upd] at this; exact (ih h _).mp this
    · have := (ih h _).mpr (H ((u.factor (δ x))⁻¹ * d))
      rwa [← rescale_upd, ← Rat.mul_assoc, Rat.mul_inv_cancel _ (u.factor_ne _),
        Rat.one_mul] at this
  | ex x p ih =>
    intro h ρ
    constructor
    · rintro ⟨d, H⟩
      refine ⟨(u.factor (δ x))⁻¹ * d, (ih h _).mp ?_⟩
      rwa [← rescale_upd, ← Rat.mul_assoc, Rat.mul_inv_cancel _ (u.factor_ne _), Rat.one_mul]
    · rintro ⟨d, H⟩
      refine ⟨u.factor (δ x) * d, ?_⟩
      rw [rescale_upd]; exact (ih h _).mpr H

/-! ## Evidence -/

/-- One counterexample refutes a universal law, in any model. -/
theorem refuted_by_one (M : Model) (ρ : Nat → M.D) (x : Nat) (p : Form) (d : M.D)
    (h : ¬ p.eval M (upd ρ x d)) : ¬ (Form.all x p).eval M ρ :=
  fun H => h (H d)

/-- Any finite set of observations fits two worlds: one where the law
`∀ x0, P0 x0` holds and one where it fails. -/
theorem not_proved_by_data (seen : List Nat) (ρ : Nat → Nat) :
    ∃ P Q : Nat → Nat → Prop,
      (∀ k, ∀ n ∈ seen, (P k n ↔ Q k n)) ∧
      (Form.all 0 (.pred 0 (.var 0))).eval (natModel P) ρ ∧
      ¬ (Form.all 0 (.pred 0 (.var 0))).eval (natModel Q) ρ := by
  refine ⟨fun _ _ => True, fun _ n => n ∈ seen, fun _ n hn => by simp [hn],
    by simp, fun H => ?_⟩
  have bound : ∀ l : List Nat, ∀ n ∈ l, n ≤ l.sum := by
    intro l; induction l with
    | nil => simp
    | cons a l ih =>
      intro n hn; simp at hn ⊢
      rcases hn with rfl | hn
      · omega
      · have := ih n hn; omega
  have := bound seen _ (H (seen.sum + 1))
  simp [upd] at this
  omega

end Rosetta
