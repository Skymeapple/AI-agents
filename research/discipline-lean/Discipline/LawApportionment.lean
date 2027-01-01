import Mathlib

/-! # Apportionment of seats: divisor methods and the theorem of Balinski and Young (84) -/

namespace Discipline.Apportionment

open Finset

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- An apportionment method assigns to the populations of the states `ι` and to a number of seats a set of
apportionments; there can be several, because of ties. -/
abbrev Method (ι : Type*) := (ι → ℕ) → ℕ → Set (ι → ℕ)

/-- The exact share of state `i` in `h` seats. -/
noncomputable def quota (p : ι → ℕ) (h : ℕ) (i : ι) : ℝ := h * p i / ∑ j, (p j : ℝ)

/-- The apportionment `a` satisfies quota: each state receives its exact share, rounded down or up. -/
def SatisfiesQuota (p : ι → ℕ) (h : ℕ) (a : ι → ℕ) : Prop :=
  ∀ i, ⌊quota p h i⌋₊ ≤ a i ∧ a i ≤ ⌈quota p h i⌉₊

/-- The method is symmetric: renaming the states renames the seats, nothing else. -/
def Symmetric (M : Method ι) : Prop :=
  ∀ p h a (π : Equiv.Perm ι), a ∈ M p h → a ∘ π ∈ M (p ∘ π) h

/-- **Population monotonicity** (Balinski and Young). Let `a` and `a'` be apportionments for the positive
populations `p` and `p'`. If state `i` has not lost ground relative to state `j`, that is
`p' i / p' j ≥ p i / p j`, then it does not happen that `i` loses seats while `j` gains seats, except for a
tie: the ratios are equal, and with `a' i` and `a' j` in place of `a i` and `a j`, `a` is an apportionment
for `p` too. -/
def PopulationMonotone (M : Method ι) : Prop :=
  ∀ (p p' : ι → ℕ) (h h' : ℕ) (a a' : ι → ℕ) (i j : ι), (∀ k, 0 < p k) → (∀ k, 0 < p' k) →
    a ∈ M p h → a' ∈ M p' h' → (p i : ℝ) / p j ≤ (p' i : ℝ) / p' j → a' i < a i → a j < a' j →
    (p i : ℝ) / p j = (p' i : ℝ) / p' j ∧
      Function.update (Function.update a i (a' i)) j (a' j) ∈ M p h

/-! ### Divisor methods -/

/-- A divisor criterion: `d a` is the point between `a` and `a + 1` at which rounding changes from `a` to
`a + 1`. Examples: `d a = a + 1` (Jefferson, D'Hondt), `d a = a + 1 / 2` (Webster, Sainte-Laguë), `d a = a`
(Adams), `d a = √(a (a + 1))` (Huntington-Hill). -/
structure Criterion where
  /-- the rounding points -/
  d : ℕ → ℝ
  strictMono : StrictMono d
  le_d : ∀ a : ℕ, (a : ℝ) ≤ d a
  d_le : ∀ a : ℕ, d a ≤ a + 1

/-- The divisor method of a criterion: choose a divisor `x > 0` such that the quotients `p i / x`, rounded
according to `d`, add up to `h`. At a rounding point both neighbours are allowed. -/
def divisorMethod (D : Criterion) : Method ι := fun p h =>
  {a | ∑ i, a i = h ∧ ∃ x : ℝ, 0 < x ∧
    ∀ i, (p i : ℝ) / x ≤ D.d (a i) ∧ ∀ b, a i = b + 1 → D.d b ≤ (p i : ℝ) / x}

/-- Entry 84, **divisor methods are population monotone**, also between different numbers of seats. -/
theorem divisorMethod_populationMonotone (D : Criterion) :
    PopulationMonotone (divisorMethod D : Method ι) := by
  rintro p p' h h' a a' i j hp hp' ⟨hsum, x, hx, ha⟩ ⟨-, x', hx', ha'⟩ hr hi hj
  have hij : i ≠ j := by rintro rfl; omega
  have hpi : (0 : ℝ) < p i := by exact_mod_cast hp i
  have hpj : (0 : ℝ) < p j := by exact_mod_cast hp j
  have hpi' : (0 : ℝ) < p' i := by exact_mod_cast hp' i
  have hpj' : (0 : ℝ) < p' j := by exact_mod_cast hp' j
  obtain ⟨b, hb⟩ : ∃ b, a i = b + 1 := ⟨a i - 1, by omega⟩
  obtain ⟨b', hb'⟩ : ∃ b', a' j = b' + 1 := ⟨a' j - 1, by omega⟩
  have h1 : (p' i : ℝ) / x' ≤ D.d (a' i) := (ha' i).1
  have h2 : D.d (a' i) ≤ D.d b := D.strictMono.monotone (by omega)
  have h3 : D.d b ≤ (p i : ℝ) / x := (ha i).2 b hb
  have h4 : (p j : ℝ) / x ≤ D.d (a j) := (ha j).1
  have h5 : D.d (a j) ≤ D.d b' := D.strictMono.monotone (by omega)
  have h6 : D.d b' ≤ (p' j : ℝ) / x' := (ha' j).2 b' hb'
  have h7 : (p' i : ℝ) * x ≤ p i * x' := by
    have := h1.trans (h2.trans h3)
    rwa [div_le_div_iff₀ hx' hx] at this
  have h8 : (p j : ℝ) * x' ≤ p' j * x := by
    have := h4.trans (h5.trans h6)
    rwa [div_le_div_iff₀ hx hx'] at this
  have h9 : (p i : ℝ) * p' j ≤ p' i * p j := by rwa [div_le_div_iff₀ hpj hpj'] at hr
  -- all these inequalities are equalities
  have e1 : (p' i : ℝ) * x = p i * x' := by
    refine le_antisymm h7 ?_
    have h10 : (p i : ℝ) * x' * p j ≤ p' i * x * p j := by
      calc (p i : ℝ) * x' * p j = p i * (p j * x') := by ring
        _ ≤ p i * (p' j * x) := by gcongr
        _ = (p i * p' j) * x := by ring
        _ ≤ (p' i * p j) * x := by gcongr
        _ = p' i * x * p j := by ring
    exact le_of_mul_le_mul_right h10 hpj
  have e2 : (p j : ℝ) * x' = p' j * x := by
    refine le_antisymm h8 ?_
    have h10 : (p' j : ℝ) * x * p i ≤ p j * x' * p i := by
      calc (p' j : ℝ) * x * p i = (p i * p' j) * x := by ring
        _ ≤ (p' i * p j) * x := by gcongr
        _ = p j * (p' i * x) := by ring
        _ = p j * x' * p i := by rw [e1]; ring
    exact le_of_mul_le_mul_right h10 hpi
  have e1' : (p' i : ℝ) / x' = p i / x := by rw [div_eq_div_iff hx'.ne' hx.ne', e1]
  have e2' : (p j : ℝ) / x = p' j / x' := by rw [div_eq_div_iff hx.ne' hx'.ne', e2]
  have hbi : a' i = b := D.strictMono.injective (le_antisymm h2 (h3.trans (e1' ▸ h1)))
  have hbj : a j = b' := D.strictMono.injective (le_antisymm h5 (h6.trans (e2' ▸ h4)))
  refine ⟨?_, ?_, x, hx, fun k => ?_⟩
  · rw [div_eq_div_iff hpj.ne' hpj'.ne']
    have h10 : (p i * p' j : ℝ) * x = p' i * p j * x := by
      calc (p i * p' j : ℝ) * x = p i * (p' j * x) := by ring
        _ = p j * (p i * x') := by rw [← e2]; ring
        _ = p' i * p j * x := by rw [← e1]; ring
    exact mul_right_cancel₀ hx.ne' h10
  · have hji : j ∈ (univ : Finset ι).erase i := mem_erase.2 ⟨hij.symm, mem_univ _⟩
    rw [← add_sum_erase _ _ (mem_univ i), ← add_sum_erase _ _ hji] at hsum ⊢
    rw [sum_congr rfl fun k hk => ?_]
    · simp only [Function.update_of_ne hij, Function.update_self]
      have : ∀ S : ℕ, a i + (a j + S) = h → a' i + (a' j + S) = h := by omega
      exact this _ hsum
    · have hk1 := (mem_erase.1 hk).1
      have hk2 := (mem_erase.1 (mem_erase.1 hk).2).1
      rw [Function.update_of_ne hk1, Function.update_of_ne hk2]
  · by_cases hkj : k = j
    · subst hkj
      simp only [Function.update_self]
      refine ⟨h4.trans (D.strictMono.monotone hj.le), fun c hc => ?_⟩
      obtain rfl : c = b' := by omega
      exact e2' ▸ h6
    by_cases hki : k = i
    · subst hki
      simp only [Function.update_of_ne hkj, Function.update_self]
      refine ⟨e1' ▸ h1, fun c hc => ?_⟩
      exact (D.strictMono.monotone (by omega)).trans h3
    · simp only [Function.update_of_ne hkj, Function.update_of_ne hki]
      exact ha k

omit [DecidableEq ι] in
/-- Divisor methods are symmetric. -/
theorem divisorMethod_symmetric (D : Criterion) : Symmetric (divisorMethod D : Method ι) := by
  rintro p h a π ⟨hsum, x, hx, ha⟩
  exact ⟨(Equiv.sum_comp π a).trans hsum, x, hx, fun i => ha (π i)⟩

/-- One more seat can always be assigned: it goes to a state with the largest `p i / d (a i)`. -/
theorem divisorMethod_succ [Nonempty ι] (D : Criterion) {p : ι → ℕ} (hp : ∀ i, 0 < p i) {h : ℕ}
    {a : ι → ℕ} (ha : a ∈ divisorMethod D p h) : (divisorMethod D p (h + 1)).Nonempty := by
  obtain ⟨hsum, x, hx, ha⟩ := ha
  have hp' : ∀ i, (0 : ℝ) < p i := fun i => by exact_mod_cast hp i
  have hd : ∀ i, 0 < D.d (a i) := fun i => (div_pos (hp' i) hx).trans_le (ha i).1
  obtain ⟨i, -, hi⟩ := exists_max_image univ (fun i => (p i : ℝ) / D.d (a i)) univ_nonempty
  have hy : 0 < (p i : ℝ) / D.d (a i) := div_pos (hp' i) (hd i)
  have hyx : (p i : ℝ) / D.d (a i) ≤ x := by
    have := (ha i).1
    rwa [div_le_iff₀ hx, mul_comm, ← div_le_iff₀ (hd i)] at this
  have e : (p i : ℝ) / (p i / D.d (a i)) = D.d (a i) := div_div_cancel₀ (hp' i).ne'
  refine ⟨Function.update a i (a i + 1), ?_, _, hy, fun k => ?_⟩
  · rw [sum_update_of_mem (mem_univ i), ← hsum, ← add_sum_erase _ _ (mem_univ i), sdiff_singleton_eq_erase]
    ring
  · by_cases hk : k = i
    · subst hk
      rw [Function.update_self, e]
      refine ⟨D.strictMono.monotone (Nat.le_succ _), fun b hb => ?_⟩
      obtain rfl : a k = b := by omega
      exact le_rfl
    · rw [Function.update_of_ne hk]
      refine ⟨?_, fun b hb => ((ha k).2 b hb).trans (div_le_div_of_nonneg_left (hp' k).le hy hyx)⟩
      rw [div_le_iff₀ hy, mul_comm, ← div_le_iff₀ (hd k)]
      exact hi k (mem_univ k)

/-- Divisor methods are defined: with at least as many seats as states there is an apportionment; if
`d 0 > 0`, any number of seats will do. -/
theorem divisorMethod_nonempty [Nonempty ι] (D : Criterion) {p : ι → ℕ} (hp : ∀ i, 0 < p i) {h : ℕ}
    (hh : Fintype.card ι ≤ h ∨ 0 < D.d 0) : (divisorMethod D p h).Nonempty := by
  have hp' : ∀ i, (0 : ℝ) < p i := fun i => by exact_mod_cast hp i
  have base : ∀ m : ℕ, 0 < D.d m → (∀ b, m = b + 1 → D.d b ≤ 0) →
      (divisorMethod D p (Fintype.card ι * m)).Nonempty := by
    intro m hm hb
    have hS : 0 < ∑ i, (p i : ℝ) := sum_pos (fun i _ => hp' i) univ_nonempty
    refine ⟨fun _ => m, by simp, (∑ i, (p i : ℝ)) / D.d m, div_pos hS hm, fun i =>
      ⟨?_, fun b e => (hb b e).trans (div_pos (hp' i) (div_pos hS hm)).le⟩⟩
    rw [div_le_iff₀ (div_pos hS hm), mul_div_cancel₀ _ hm.ne']
    exact single_le_sum (f := fun i => (p i : ℝ)) (fun j _ => (hp' j).le) (mem_univ i)
  have up : ∀ m k, (divisorMethod D p m).Nonempty → (divisorMethod D p (m + k)).Nonempty := by
    intro m k h0
    induction k with
    | zero => exact h0
    | succ k ih => obtain ⟨a, ha⟩ := ih; exact divisorMethod_succ D hp ha
  by_cases h0 : 0 < D.d 0
  · have := up _ h (base 0 h0 fun b e => by omega)
    simpa using this
  · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (hh.resolve_right h0)
    have h1 : (0 : ℝ) < D.d 1 := lt_of_lt_of_le (by norm_num) (D.le_d 1)
    have := up _ k (base 1 h1 fun b e => by obtain rfl : b = 0 := by omega
                                            exact not_lt.1 h0)
    simpa using this

/-! ### The impossibility theorem -/

/-- Entry 84, **theorem of Balinski and Young**: for at least four states and at least seven seats, no
symmetric apportionment method satisfies quota and is population monotone. Quota and the existence of an
apportionment are only used for the given number `h` of seats. -/
theorem balinski_young (hι : 4 ≤ Fintype.card ι) {h : ℕ} (hh : 7 ≤ h) (M : Method ι)
    (hsymm : Symmetric M) (hne : ∀ p, (∀ i, 0 < p i) → (M p h).Nonempty)
    (hsum : ∀ p, (∀ i, 0 < p i) → ∀ a ∈ M p h, ∑ i, a i = h)
    (hquota : ∀ p, (∀ i, 0 < p i) → ∀ a ∈ M p h, SatisfiesQuota p h a) : ¬ PopulationMonotone M := by
  intro hmono
  obtain ⟨m, hm⟩ : ∃ m, Fintype.card ι = m + 2 := ⟨Fintype.card ι - 2, by omega⟩
  obtain ⟨g, rfl⟩ : ∃ g, h = g + 3 := ⟨h - 3, by omega⟩
  have hm2 : 2 ≤ m := by omega
  have hg4 : 4 ≤ g := by omega
  obtain ⟨o, k, hok⟩ := Fintype.exists_pair_of_one_lt_card (by omega : 1 < Fintype.card ι)
  have hk : k ∈ univ.erase o := mem_erase.2 ⟨hok.symm, mem_univ _⟩
  have split : ∀ f : ι → ℕ, ∑ i, f i = f o + (f k + ∑ i ∈ (univ.erase o).erase k, f i) := fun f => by
    rw [add_sum_erase _ _ hk, add_sum_erase _ _ (mem_univ o)]
  have hcard1 : (univ.erase o).card = m + 1 := by rw [card_erase_of_mem (mem_univ o), card_univ]; omega
  have hcard2 : ((univ.erase o).erase k).card = m := by rw [card_erase_of_mem hk]; omega
  -- first census: the large state has the share `h - 2`, the others divide the share `2` equally
  let p : ι → ℕ := fun i => if i = o then (g + 1) * (m + 1) else 2
  have hp : ∀ i, 0 < p i := fun i => by simp only [p]; split_ifs <;> positivity
  have hpo : p o = (g + 1) * (m + 1) := if_pos rfl
  have hpn : ∀ i, i ≠ o → p i = 2 := fun i hi => if_neg hi
  have hptot : ∑ i, p i = (g + 3) * (m + 1) := by
    rw [← add_sum_erase _ _ (mem_univ o), sum_congr rfl fun i hi => hpn i (mem_erase.1 hi).1, sum_const,
      hcard1, hpo, smul_eq_mul]
    ring
  obtain ⟨a, ha⟩ := hne p hp
  have hao : g + 1 ≤ a o := by
    have h1 := (hquota p hp a ha o).1
    have h2 : quota p (g + 3) o = ((g + 1 : ℕ) : ℝ) := by
      rw [quota, ← Nat.cast_sum, hptot, hpo]; push_cast; field_simp
    rwa [h2, Nat.floor_natCast] at h1
  obtain ⟨j, hj, haj⟩ : ∃ j ∈ univ.erase o, a j = 0 := by
    by_contra hcon
    push Not at hcon
    have h1 : (univ.erase o).card • 1 ≤ ∑ i ∈ univ.erase o, a i :=
      card_nsmul_le_sum _ _ _ fun i hi => Nat.one_le_iff_ne_zero.2 (hcon i hi)
    have h2 := hsum p hp a ha
    rw [← add_sum_erase _ _ (mem_univ o)] at h2
    rw [hcard1, smul_eq_mul] at h1
    omega
  -- second census: shares `h - 3` and `2`, and the remaining states divide the share `1` equally
  let p' : ι → ℕ := fun i => if i = o then g * m else if i = k then 2 * m else 1
  have hp' : ∀ i, 0 < p' i := fun i => by simp only [p']; split_ifs <;> positivity
  have hpo' : p' o = g * m := if_pos rfl
  have hpk' : p' k = 2 * m := by simp only [p', if_neg hok.symm, if_true]
  have hpn' : ∀ i, i ≠ o → i ≠ k → p' i = 1 := fun i h1 h2 => by simp only [p', if_neg h1, if_neg h2]
  have hptot' : ∑ i, p' i = (g + 3) * m := by
    rw [split, sum_congr rfl fun i hi => hpn' i (mem_erase.1 (mem_erase.1 hi).2).1 (mem_erase.1 hi).1,
      sum_const, hcard2, hpo', hpk', smul_eq_mul]
    ring
  have hm0 : (0 : ℝ) < m := by exact_mod_cast (by omega : 0 < m)
  obtain ⟨a', ha'⟩ := hne p' hp'
  have hao' : a' o ≤ g := by
    have h1 := (hquota p' hp' a' ha' o).2
    have h2 : quota p' (g + 3) o = ((g : ℕ) : ℝ) := by
      rw [quota, ← Nat.cast_sum, hptot', hpo']; push_cast; field_simp
    rwa [h2, Nat.ceil_natCast] at h1
  have hak' : a' k ≤ 2 := by
    have h1 := (hquota p' hp' a' ha' k).2
    have h2 : quota p' (g + 3) k = ((2 : ℕ) : ℝ) := by
      rw [quota, ← Nat.cast_sum, hptot', hpk']; push_cast; field_simp
    rwa [h2, Nat.ceil_natCast] at h1
  obtain ⟨l, hl, hal⟩ : ∃ l ∈ (univ.erase o).erase k, 0 < a' l := by
    by_contra hcon
    push Not at hcon
    have h2 := hsum p' hp' a' ha'
    rw [split, sum_eq_zero fun i hi => Nat.le_zero.1 (hcon i hi)] at h2
    omega
  have hlo : l ≠ o := (mem_erase.1 (mem_erase.1 hl).2).1
  have hlk : l ≠ k := (mem_erase.1 hl).1
  have hjo : j ≠ o := (mem_erase.1 hj).1
  -- by symmetry, `l` may receive nothing in the first census
  have hb := hsymm p (g + 3) a (Equiv.swap j l) ha
  have hpp : p ∘ Equiv.swap j l = p := by
    funext i
    simp only [Function.comp_apply, Equiv.swap_apply_def]
    split_ifs with h1 h2
    · rw [h1, hpn _ hlo, hpn _ hjo]
    · rw [h2, hpn _ hlo, hpn _ hjo]
    · rfl
  rw [hpp] at hb
  have hbo : (a ∘ Equiv.swap j l) o = a o := by
    rw [Function.comp_apply, Equiv.swap_apply_of_ne_of_ne hjo.symm hlo.symm]
  have hbl : (a ∘ Equiv.swap j l) l = 0 := by rw [Function.comp_apply, Equiv.swap_apply_right, haj]
  have hlt : (p o : ℝ) / p l < (p' o : ℝ) / p' l := by
    rw [hpo, hpn l hlo, hpo', hpn' l hlo hlk]
    have : (g + 1) * (m + 1) < 2 * (g * m) := by nlinarith [Nat.mul_le_mul hg4 hm2]
    have : ((g + 1 : ℝ)) * (m + 1) < 2 * (g * m) := by exact_mod_cast this
    push_cast
    rw [div_one, div_lt_iff₀ (by norm_num)]
    linarith
  exact hlt.ne (hmono p p' _ _ _ a' o l hp hp' hb ha' hlt.le (by omega) (by omega)).1

end Discipline.Apportionment
