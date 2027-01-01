import Mathlib.RingTheory.OreLocalization.Ring
import Mathlib.RingTheory.OreLocalization.NonZeroDivisors
import Mathlib.RingTheory.SimpleModule.Basic
import Mathlib.RingTheory.Artinian.Module
import Mathlib.LinearAlgebra.DFinsupp
import Mathlib.Tactic

/-! # Goldie's theorem

The version for left ideals: Mathlib's Ore localization is the ring of left fractions `s⁻¹ r`. -/

open nonZeroDivisors

namespace Thousand.Algebra2Goldie

variable (R : Type*) [Ring R]

/-- `R` is semiprime: `a R a = 0` only for `a = 0`. (Equivalently, `R` has no nilpotent ideals but `0`.) -/
def Semiprime : Prop := ∀ a : R, (∀ r, a * r * a = 0) → a = 0

variable {R} in
/-- The left annihilator of a set. -/
def lann (X : Set R) : Submodule R R where
  carrier := {r | ∀ x ∈ X, r * x = 0}
  zero_mem' := fun x _ => zero_mul x
  add_mem' := fun ha hb x hx => by rw [add_mul, ha x hx, hb x hx, add_zero]
  smul_mem' := fun c r hr x hx => by rw [smul_eq_mul, mul_assoc, hr x hx, mul_zero]

variable {R} in
theorem mem_lann_singleton {a x : R} : x ∈ lann {a} ↔ x * a = 0 :=
  ⟨fun h => h a rfl, fun h y hy => by rw [Set.mem_singleton_iff.1 hy, h]⟩

/-- `R` is a left Goldie ring: it has the ascending chain condition on left annihilators, and there is no
infinite direct sum of nonzero left ideals in `R`. -/
def LeftGoldie : Prop :=
  (∀ X : ℕ → Set R, Monotone (fun n => lann (X n)) → ∃ n, ∀ m, n ≤ m → lann (X m) = lann (X n)) ∧
    ¬∃ I : ℕ → Submodule R R, iSupIndep I ∧ ∀ n, I n ≠ ⊥

variable {R}

/-- Essential left ideals. -/
def Ess (E : Submodule R R) : Prop := ∀ I : Submodule R R, I ≠ ⊥ → ∃ x ∈ E, x ∈ I ∧ x ≠ 0

theorem Ess.exists_mul {E : Submodule R R} (h : Ess E) {a : R} (ha : a ≠ 0) :
    ∃ r, r * a ∈ E ∧ r * a ≠ 0 := by
  obtain ⟨x, hx, hx', hx0⟩ := h (Submodule.span R {a}) (by simpa using ha)
  obtain ⟨r, rfl⟩ := Submodule.mem_span_singleton.1 hx'
  exact ⟨r, hx, hx0⟩

theorem ess_iff {E : Submodule R R} : Ess E ↔ ∀ a, a ≠ 0 → ∃ r, r * a ∈ E ∧ r * a ≠ 0 := by
  refine ⟨fun h a ha => h.exists_mul ha, fun h I hI => ?_⟩
  obtain ⟨a, ha, ha0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hI
  obtain ⟨r, hr, hr0⟩ := h a ha0
  exact ⟨r * a, hr, I.smul_mem r ha, hr0⟩

/-- The preimage of an essential left ideal under a right multiplication is essential. -/
theorem Ess.comap {E : Submodule R R} (h : Ess E) (b : R) :
    Ess (E.comap (LinearMap.toSpanSingleton R R b)) := by
  rw [ess_iff]
  intro a ha
  by_cases hab : a * b = 0
  · exact ⟨1, by simp [hab], by simpa using ha⟩
  · obtain ⟨r, hr, hr0⟩ := h.exists_mul hab
    refine ⟨r, ?_, fun h' => hr0 (by rw [← mul_assoc, h', zero_mul])⟩
    simpa [mul_assoc] using hr

/-- Independence is checked from one side. -/
theorem iSupIndep_of_tail {I : ℕ → Submodule R R}
    (h : ∀ n, ∀ x ∈ I n, x ∈ (⨆ j, I (n + 1 + j)) → x = 0) : iSupIndep I := by
  classical
  refine iSupIndep_of_dfinsupp_lsum_injective _ ?_
  rw [injective_iff_map_eq_zero]
  intro x hx
  by_contra hne
  have hs : x.support.Nonempty := by rwa [Finset.nonempty_iff_ne_empty, Ne, DFinsupp.support_eq_empty]
  let n := x.support.min' hs
  have hn : n ∈ x.support := Finset.min'_mem _ _
  rw [DFinsupp.lsum_apply_apply, DFinsupp.sumAddHom_apply, DFinsupp.sum,
    ← Finset.add_sum_erase _ _ hn] at hx
  refine DFinsupp.mem_support_iff.1 hn (Subtype.ext (h n _ (x n).2 ?_))
  have h1 := eq_neg_of_add_eq_zero_left hx
  change (x n : R) = _ at h1
  rw [h1]
  refine neg_mem (sum_mem fun j hj => ?_)
  have h2 : n < j := lt_of_le_of_ne (Finset.min'_le _ _ (Finset.mem_of_mem_erase hj))
    (Finset.ne_of_mem_erase hj).symm
  have h3 : n + 1 + (j - (n + 1)) = j := by omega
  refine Submodule.mem_iSup_of_mem (j - (n + 1)) ?_
  rw [h3]; exact (x j).2

section forward

variable (hP : Semiprime R) (hG : LeftGoldie R)

include hG in
/-- Maximal annihilators of elements exist. -/
theorem exists_max (T : Set R) (hT : T.Nonempty) :
    ∃ a ∈ T, ∀ b ∈ T, lann {a} ≤ lann {b} → lann {b} = lann {a} := by
  by_contra! hno
  choose! f hf hf' hf'' using hno
  obtain ⟨a, ha⟩ := hT
  let s : ℕ → R := fun n => f^[n] a
  have hs (n) : s n ∈ T := by
    induction n with
    | zero => exact ha
    | succ n ih => change f^[n + 1] a ∈ T; rw [Function.iterate_succ_apply']; exact hf _ ih
  have hs' (n) : s (n + 1) = f (s n) := Function.iterate_succ_apply' _ _ _
  obtain ⟨n, hn⟩ := hG.1 (fun n => {s n}) (monotone_nat_of_le_succ fun n => by
    rw [hs']; exact hf' _ (hs n))
  refine hf'' _ (hs n) ?_
  rw [← hs']; exact hn (n + 1) (Nat.le_succ n)

include hP hG in
/-- The left singular ideal is zero. -/
theorem singular_eq_zero {a : R} (ha : Ess (lann {a})) : a = 0 := by
  by_contra ha0
  obtain ⟨a, ⟨ha, ha0⟩, hmax⟩ := exists_max hG {a | Ess (lann {a}) ∧ a ≠ 0} ⟨a, ha, ha0⟩
  refine ha0 (hP a fun r => ?_)
  by_contra hr
  have h1 (b x : R) (hb : Ess (lann {b})) : Ess (lann {x * b}) := by
    have := hb.comap x
    convert this using 1
    ext y
    rw [mem_lann_singleton, Submodule.mem_comap, mem_lann_singleton, LinearMap.toSpanSingleton_apply,
      smul_eq_mul, mul_assoc]
  have h3 : lann {a} ≤ lann {a * r * a} := by
    intro x hx
    rw [mem_lann_singleton] at hx ⊢
    rw [← mul_assoc, ← mul_assoc, hx, zero_mul, zero_mul]
  have h4 := hmax _ ⟨h1 a (a * r) ha, hr⟩ h3
  obtain ⟨s, hs, hs0⟩ := (h1 a r ha).exists_mul ha0
  rw [mem_lann_singleton] at hs
  refine hs0 (mem_lann_singleton.1 (h4 ▸ mem_lann_singleton.2 ?_))
  rw [← hs]; simp only [mul_assoc]

include hP hG in
/-- Every nonzero left ideal contains an element that is not nilpotent. -/
theorem exists_not_nilpotent {I : Submodule R R} (hI : I ≠ ⊥) : ∃ a ∈ I, ¬IsNilpotent a := by
  by_contra! hnil
  obtain ⟨a₀, ha₀, ha₀'⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hI
  obtain ⟨a, ⟨ha, ha0⟩, hmax⟩ := exists_max hG {a | a ∈ I ∧ a ≠ 0} ⟨a₀, ha₀, ha₀'⟩
  refine ha0 (hP a fun r => ?_)
  obtain ⟨n, hn⟩ := hnil (r * a) (I.smul_mem r ha)
  by_contra hr
  -- the first power with `a (r a) ^ k = 0`
  classical
  have hex : ∃ k, a * (r * a) ^ k = 0 := ⟨n, by rw [hn, mul_zero]⟩
  obtain ⟨k, hk⟩ : ∃ k, Nat.find hex = k := ⟨_, rfl⟩
  have hk1 := hk ▸ Nat.find_spec hex
  have hk2 : ∀ j < k, a * (r * a) ^ j ≠ 0 := fun j hj => Nat.find_min hex (hk ▸ hj)
  match k, hk1, hk2 with
  | 0, hk1, _ => exact ha0 (by simpa using hk1)
  | 1, hk1, _ => exact hr (by rw [pow_one] at hk1; rw [mul_assoc, hk1])
  | k + 2, hk1, hk2 =>
    have h1 : a * (r * a) ^ (k + 1) ∈ I := by
      rw [pow_succ, ← mul_assoc, ← mul_assoc]; exact I.smul_mem _ ha
    have h2 : lann {a} ≤ lann {a * (r * a) ^ (k + 1)} := by
      intro x hx
      rw [mem_lann_singleton] at hx ⊢
      rw [← mul_assoc, hx, zero_mul]
    have h3 := hmax _ ⟨h1, hk2 _ (by omega)⟩ h2
    have h4 : a * r ∈ lann {a * (r * a) ^ (k + 1)} := by
      rw [mem_lann_singleton, ← hk1, pow_succ' _ (k + 1)]; simp only [mul_assoc]
    rw [h3, mem_lann_singleton] at h4
    exact hr h4

include hG in
/-- If no nonzero element is killed by `c` on the right, then `R c` is essential. -/
theorem ess_of_lann {c : R} (hc : ∀ x, x * c = 0 → x = 0) : Ess (Submodule.span R {c}) := by
  intro I hI
  by_contra! hno
  have hcn (n : ℕ) (x : R) (hx : x * c ^ n = 0) : x = 0 := by
    induction n with
    | zero => simpa using hx
    | succ n ih => rw [pow_succ, ← mul_assoc] at hx; exact ih (hc _ hx)
  refine hG.2 ⟨fun n => I.map (LinearMap.toSpanSingleton R R (c ^ n)), iSupIndep_of_tail ?_, fun n h => ?_⟩
  · rintro n _ ⟨x, hx, rfl⟩ h
    have h1 : (⨆ j, I.map (LinearMap.toSpanSingleton R R (c ^ (n + 1 + j)))) ≤
        Submodule.span R {c ^ (n + 1)} := by
      refine iSup_le fun j => ?_
      rintro _ ⟨y, hy, rfl⟩
      refine Submodule.mem_span_singleton.2 ⟨y * c ^ j, ?_⟩
      rw [LinearMap.toSpanSingleton_apply, smul_eq_mul, smul_eq_mul, mul_assoc, ← pow_add,
        add_comm j (n + 1)]
    obtain ⟨y, hy⟩ := Submodule.mem_span_singleton.1 (h1 h)
    rw [LinearMap.toSpanSingleton_apply, smul_eq_mul, smul_eq_mul, pow_succ', ← mul_assoc] at hy
    have h2 : x - y * c = 0 := hcn n _ (by rw [sub_mul, hy, sub_self])
    have h3 : x = 0 := hno x (Submodule.mem_span_singleton.2 ⟨y, (sub_eq_zero.1 h2).symm⟩) hx
    rw [h3, map_zero]
  · obtain ⟨a, ha, ha0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hI
    have h1 : a * c ^ n ∈ I.map (LinearMap.toSpanSingleton R R (c ^ n)) := ⟨a, ha, rfl⟩
    rw [show I.map (LinearMap.toSpanSingleton R R (c ^ n)) = ⊥ from h, Submodule.mem_bot] at h1
    exact ha0 (hcn n a h1)

include hP hG in
theorem regular_of_lann {c : R} (hc : ∀ x, x * c = 0 → x = 0) : c ∈ R⁰ := by
  refine ⟨fun x hx => ?_, hc⟩
  refine singular_eq_zero hP hG fun I hI => ?_
  obtain ⟨y, hy, hyI, hy0⟩ := ess_of_lann hG hc I hI
  obtain ⟨z, rfl⟩ := Submodule.mem_span_singleton.1 hy
  exact ⟨_, mem_lann_singleton.2 (by rw [smul_eq_mul, mul_assoc, hx, mul_zero]), hyI, hy0⟩

include hP hG in
/-- Every essential left ideal contains a regular element. -/
theorem exists_regular {E : Submodule R R} (hE : Ess E) : ∃ c ∈ E, c ∈ R⁰ := by
  classical
  -- in a nonzero left ideal there is `a ≠ 0` with `x a² = 0` only if `x a = 0`
  have hsq (I : Submodule R R) (hI : I ≠ ⊥) : ∃ a ∈ I, a ≠ 0 ∧ ∀ x, x * a * a = 0 → x * a = 0 := by
    obtain ⟨b, hb, hb'⟩ := exists_not_nilpotent hP hG hI
    obtain ⟨n, hn⟩ := hG.1 (fun n => {b ^ n}) (monotone_nat_of_le_succ fun n x hx => by
      rw [mem_lann_singleton] at hx ⊢; rw [pow_succ, ← mul_assoc, hx, zero_mul])
    refine ⟨b ^ (n + 1), ?_, fun h => hb' ⟨_, h⟩, fun x hx => ?_⟩
    · rw [pow_succ]; exact I.smul_mem _ hb
    · have h1 : x ∈ lann {b ^ ((n + 1) + (n + 1))} := by
        rw [mem_lann_singleton, pow_add, ← mul_assoc]; exact hx
      rw [hn _ (by omega), ← hn (n + 1) (by omega)] at h1
      exact mem_lann_singleton.1 h1
  by_contra! hno
  -- a sequence `a 0, a 1, …` in `E` with `a j * a i = 0` for `i < j`
  have hstep (l : List R) : ∃ a, (l.Pairwise (fun a b => a * b = 0) → (∀ a ∈ l, a ∈ E ∧
      ∀ x, x * a * a = 0 → x * a = 0) → a ∈ E ∧ a ≠ 0 ∧ (∀ x, x * a * a = 0 → x * a = 0) ∧
        ∀ b ∈ l, a * b = 0) := by
    by_cases h : l.Pairwise (fun a b => a * b = 0) ∧ ∀ a ∈ l, a ∈ E ∧ ∀ x, x * a * a = 0 → x * a = 0
    swap
    · exact ⟨0, fun h1 h2 => (h ⟨h1, h2⟩).elim⟩
    obtain ⟨h1, h2⟩ := h
    by_cases h3 : E ⊓ lann {b | b ∈ l} = ⊥
    · -- then the sum of the list is regular
      exfalso
      have h4 (x : R) : ∀ l : List R, l.Pairwise (fun a b => a * b = 0) →
          (∀ a ∈ l, ∀ x, x * a * a = 0 → x * a = 0) → x * l.sum = 0 → ∀ a ∈ l, x * a = 0 := by
        intro l
        induction l using List.reverseRecOn with
        | nil => intro _ _ _ a ha; simp at ha
        | append_singleton l b ih =>
          intro hl hl' hx a ha
          rw [List.pairwise_append] at hl
          have h5 : l.sum * b = 0 := by
            have : ∀ l : List R, (∀ a ∈ l, a * b = 0) → l.sum * b = 0 := by
              intro l; induction l with
              | nil => intro _; simp
              | cons c l ih => intro h; rw [List.sum_cons, add_mul, h c (by simp), ih fun a ha => h a (by simp [ha]), add_zero]
            exact this l fun a ha => hl.2.2 a ha b (by simp)
          rw [List.sum_append, List.sum_singleton, mul_add] at hx
          have h6 : x * b = 0 := by
            refine hl' b (by simp) x ?_
            have := congrArg (· * b) hx
            simpa [add_mul, mul_assoc, h5] using this
          rw [h6, add_zero] at hx
          rcases List.mem_append.1 ha with h7 | h7
          · exact ih hl.1 (fun a ha => hl' a (by simp [ha])) hx a h7
          · rw [List.mem_singleton.1 h7, h6]
      refine hno l.sum (E.toAddSubmonoid.list_sum_mem fun a ha => (h2 a ha).1) (regular_of_lann hP hG fun x hx => ?_)
      by_contra hx0
      obtain ⟨r, hr, hr0⟩ := hE.exists_mul hx0
      refine hr0 ((Submodule.mem_bot R).1 (h3 ▸ ⟨hr, fun b hb => ?_⟩))
      rw [mul_assoc, h4 x l h1 (fun a ha => (h2 a ha).2) hx b hb, mul_zero]
    · obtain ⟨a, ha, ha0, ha'⟩ := hsq _ h3
      exact ⟨a, fun _ _ => ⟨ha.1, ha0, ha', fun b hb => ha.2 b hb⟩⟩
  choose next hnext using hstep
  let L : ℕ → List R := fun n => Nat.rec [] (fun _ l => next l :: l) n
  have hL (n) : L (n + 1) = next (L n) :: L n := rfl
  have hinv (n) : (L n).Pairwise (fun a b => a * b = 0) ∧ ∀ a ∈ L n, a ∈ E ∧ ∀ x, x * a * a = 0 → x * a = 0 := by
    induction n with
    | zero => exact ⟨.nil, fun a ha => by simp [L] at ha⟩
    | succ n ih =>
      obtain ⟨h1, h2, h3, h4⟩ := hnext _ ih.1 ih.2
      rw [hL]
      refine ⟨List.pairwise_cons.2 ⟨h4, ih.1⟩, fun a ha => ?_⟩
      rcases List.mem_cons.1 ha with rfl | ha
      · exact ⟨h1, h3⟩
      · exact ih.2 a ha
  let a : ℕ → R := fun n => next (L n)
  have ha (n) := hnext _ (hinv n).1 (hinv n).2
  have hmem (i k) : a i ∈ L (i + 1 + k) := by
    induction k with
    | zero => exact List.mem_cons_self
    | succ k ih => exact List.mem_cons_of_mem _ ih
  refine hG.2 ⟨fun n => Submodule.span R {a n}, iSupIndep_of_tail fun n x hx h => ?_, fun n => ?_⟩
  · obtain ⟨r, rfl⟩ := Submodule.mem_span_singleton.1 hx
    refine (ha n).2.2.1 r ?_
    have h1 : (⨆ j, Submodule.span R {a (n + 1 + j)}) ≤ lann {a n} := by
      refine iSup_le fun j => (Submodule.span_singleton_le_iff_mem _ _).2 ?_
      exact mem_lann_singleton.2 ((ha (n + 1 + j)).2.2.2 _ (hmem n j))
    exact mem_lann_singleton.1 (h1 h)
  · rw [Ne, Submodule.span_singleton_eq_bot]; exact (ha n).2.1

include hP hG in
/-- The Ore condition. -/
theorem ore (r : R) (s : R⁰) : ∃ (r' : R) (s' : R⁰), s' * r = r' * s := by
  obtain ⟨c, hc, hc'⟩ := exists_regular hP hG
    ((ess_of_lann hG fun x hx => s.2.2 x hx).comap r)
  obtain ⟨r', hr'⟩ := Submodule.mem_span_singleton.1 hc
  exact ⟨r', ⟨c, hc'⟩, hr'.symm⟩

/-- The structure of a left Ore set on the regular elements. -/
noncomputable def oreSet (h : ∀ (r : R) (s : R⁰), ∃ (r' : R) (s' : R⁰), s' * r = r' * s) :
    OreLocalization.OreSet R⁰ where
  ore_right_cancel r₁ r₂ s hs :=
    ⟨1, by rw [sub_eq_zero.1 (s.2.2 (r₁ - r₂) (by rw [sub_mul, hs, sub_self]))]⟩
  oreNum r s := (h r s).choose
  oreDenom r s := (h r s).choose_spec.choose
  ore_eq r s := (h r s).choose_spec.choose_spec

end forward

section quotient

variable [OreLocalization.OreSet R⁰]

local notation "Q" => OreLocalization R⁰ R

/-- The map to the ring of fractions. -/
noncomputable def num : R →+* Q := OreLocalization.numeratorRingHom

theorem num_injective : Function.Injective (num : R → Q) :=
  OreLocalization.numeratorHom_inj fun _ h => h.1

theorem isUnit_num {s : R} (hs : s ∈ R⁰) : IsUnit (num s : Q) := OreLocalization.numerator_isUnit ⟨s, hs⟩

theorem exists_num (q : Q) : ∃ s ∈ R⁰, ∃ r : R, num s * q = num r := by
  induction q using OreLocalization.ind with
  | _ r s =>
    refine ⟨s, s.2, r, ?_⟩
    exact OreLocalization.mul_cancel

theorem ore_num (r : R) {s : R} (hs : s ∈ R⁰) : ∃ s' ∈ R⁰, ∃ r', s' * r = r' * s :=
  ⟨_, (OreLocalization.oreDenom r ⟨s, hs⟩).2, _, OreLocalization.ore_eq r ⟨s, hs⟩⟩

/-- The extension of a left ideal to the ring of fractions. -/
def extend (I : Submodule R R) : Submodule Q Q where
  carrier := {q | ∃ s ∈ R⁰, ∃ r ∈ I, num s * q = num r}
  zero_mem' := ⟨1, one_mem _, 0, I.zero_mem, by simp⟩
  add_mem' := by
    rintro p q ⟨s, hs, r, hr, h⟩ ⟨s', hs', r', hr', h'⟩
    obtain ⟨t, ht, t', htt⟩ := ore_num s hs'
    refine ⟨t * s, mul_mem ht hs, t * r + t' * r', I.add_mem (I.smul_mem t hr) (I.smul_mem t' hr'), ?_⟩
    have h1 : num (t * s) * p = num (t * r) := by rw [map_mul, mul_assoc, h, map_mul]
    have h2 : num (t * s) * q = num (t' * r') := by rw [htt, map_mul, mul_assoc, h', map_mul]
    rw [mul_add, h1, h2, map_add]
  smul_mem' := by
    rintro p q ⟨s, hs, r, hr, h⟩
    obtain ⟨b, hb, a, hab⟩ := exists_num p
    obtain ⟨t, ht, t', htt⟩ := ore_num a hs
    refine ⟨t * b, mul_mem ht hb, t' * r, I.smul_mem t' hr, ?_⟩
    rw [smul_eq_mul, ← mul_assoc, map_mul, mul_assoc (num t), hab, ← map_mul, htt, map_mul, mul_assoc, h,
      map_mul]

theorem mem_extend {I : Submodule R R} {q : Q} : q ∈ extend I ↔ ∃ s ∈ R⁰, ∃ r ∈ I, num s * q = num r := Iff.rfl

/-- The restriction of a left ideal of the ring of fractions. -/
def restrict (J : Submodule Q Q) : Submodule R R where
  carrier := {r | num r ∈ J}
  zero_mem' := by simp
  add_mem' := fun ha hb => by simpa using J.add_mem ha hb
  smul_mem' := fun c r hr => by
    change num (c * r) ∈ J
    rw [map_mul]; exact J.smul_mem _ hr

theorem restrict_ne_bot {J : Submodule Q Q} (hJ : J ≠ ⊥) : restrict J ≠ ⊥ := by
  obtain ⟨q, hq, hq0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hJ
  obtain ⟨s, hs, r, h⟩ := exists_num q
  intro hbot
  have h1 : r ∈ restrict J := by change num r ∈ J; rw [← h]; exact J.smul_mem _ hq
  rw [hbot, Submodule.mem_bot] at h1
  rw [h1, map_zero] at h
  exact hq0 ((isUnit_num hs).mul_right_eq_zero.1 h)

/-- The ring of fractions of a semiprime left Goldie ring is semisimple. -/
theorem isSemisimpleRing (hP : Semiprime R) (hG : LeftGoldie R) : IsSemisimpleRing Q := by
  have key (J : Submodule Q Q) (hJ : ∀ K : Submodule Q Q, Disjoint J K → K = ⊥) : J = ⊤ := by
    have h1 : Ess (restrict J) := by
      intro I hI
      by_contra! hno
      have h2 : extend I = ⊥ := hJ _ (by
        rw [Submodule.disjoint_def]
        rintro q hq ⟨s, hs, r, hr, h⟩
        have h3 : r ∈ restrict J := by change num r ∈ J; rw [← h]; exact J.smul_mem _ hq
        rw [hno r h3 hr, map_zero] at h
        exact (isUnit_num hs).mul_right_eq_zero.1 h)
      obtain ⟨a, ha, ha0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hI
      have h3 : num a ∈ extend I := ⟨1, one_mem _, a, ha, by simp⟩
      rw [h2, Submodule.mem_bot, ← map_zero num] at h3
      exact ha0 (num_injective h3)
    obtain ⟨c, hc, hc'⟩ := exists_regular hP hG h1
    exact Ideal.eq_top_of_isUnit_mem J hc (isUnit_num hc')
  refine (isSemisimpleModule_iff _ _).2 ⟨fun J => ?_⟩
  obtain ⟨K, hK⟩ := zorn_le₀ {K : Submodule Q Q | Disjoint J K} (fun c hc hc' => by
    refine ⟨sSup c, ?_, fun _ => le_sSup⟩
    exact (hc'.directedOn.disjoint_sSup_right).2 hc)
  refine ⟨K, hK.prop, codisjoint_iff.2 (key _ fun N hN => ?_)⟩
  have h1 : Disjoint J (K ⊔ N) := hK.prop.disjoint_sup_right_of_disjoint_sup_left hN
  have h2 : K ⊔ N ≤ K := hK.le_of_ge h1 le_sup_left
  have h3 : N ≤ J ⊔ K := (le_sup_right.trans h2).trans le_sup_right
  exact le_bot_iff.1 (hN h3 le_rfl)

/-- A ring with a semisimple ring of left fractions is a semiprime left Goldie ring. -/
theorem semiprime_goldie (h : IsSemisimpleRing Q) : Semiprime R ∧ LeftGoldie R := by
  have hnoeth : IsNoetherian Q Q := inferInstance
  refine ⟨fun a ha => ?_, fun X hX => ?_, ?_⟩
  · -- an essential left ideal with `a r x = 0`
    let E : Submodule R R :=
      { carrier := {x | ∀ r, a * r * x = 0}
        zero_mem' := fun r => mul_zero _
        add_mem' := fun hx hy r => by rw [mul_add, hx r, hy r, add_zero]
        smul_mem' := fun c x hx r => by rw [smul_eq_mul, ← mul_assoc, mul_assoc a r c]; exact hx _ }
    have hE : Ess E := by
      rw [ess_iff]
      intro x hx
      by_cases h1 : ∀ r, a * r * x = 0
      · exact ⟨1, by rw [one_mul]; exact h1, by rwa [one_mul]⟩
      · push Not at h1
        obtain ⟨r, hr⟩ := h1
        exact ⟨a * r, fun r' => by rw [← mul_assoc, ← mul_assoc, ha r', zero_mul, zero_mul], hr⟩
    have htop : extend E = ⊤ := by
      obtain ⟨K, hK⟩ := exists_isCompl (extend E)
      have : K = ⊥ := by
        by_contra hK0
        obtain ⟨x, hx, hxK, hx0⟩ := hE _ (restrict_ne_bot hK0)
        have h1 := Submodule.disjoint_def.1 hK.disjoint (num x) ⟨1, one_mem _, x, hx, by simp⟩ hxK
        exact hx0 (num_injective (h1.trans (map_zero num).symm))
      rw [this] at hK; exact eq_top_of_isCompl_bot hK
    obtain ⟨s, hs, r, hr, h1⟩ : (1 : Q) ∈ extend E := htop ▸ Submodule.mem_top
    rw [mul_one] at h1
    rw [← num_injective h1] at hr
    have := hr 1
    rw [mul_one] at this
    exact hs.2 a this
  · obtain ⟨n, hn⟩ := monotone_stabilizes_iff_noetherian.2 hnoeth
      ⟨fun n => lann (num '' X n), monotone_nat_of_le_succ fun n q hq => by
        rintro _ ⟨x, hx, rfl⟩
        obtain ⟨s, hs, r, h1⟩ := exists_num q
        have h2 : r ∈ lann (X n) := fun y hy => num_injective (by
          rw [map_mul, ← h1, mul_assoc, hq _ ⟨y, hy, rfl⟩, mul_zero, map_zero])
        have h3 := hX (Nat.le_succ n) h2 x hx
        refine (isUnit_num hs).mul_right_eq_zero.1 ?_
        rw [← mul_assoc, h1, ← map_mul, h3, map_zero]⟩
    refine ⟨n, fun m hm => ?_⟩
    have h1 (k) (r : R) : r ∈ lann (X k) ↔ num r ∈ lann (num '' X k) := by
      constructor
      · rintro hr _ ⟨x, hx, rfl⟩; rw [← map_mul, hr x hx, map_zero]
      · intro hr x hx
        exact num_injective (by rw [map_mul, hr _ ⟨x, hx, rfl⟩, map_zero])
    ext r
    rw [h1, h1, show lann (num '' X m) = lann (num '' X n) from (hn m hm).symm]
  · rintro ⟨I, hI, hI0⟩
    have hmono : Monotone fun n => extend (⨆ j ≤ n, I j) := by
      intro n m hnm
      have h0 : (⨆ j ≤ n, I j) ≤ ⨆ j ≤ m, I j := biSup_mono fun j hj => le_trans hj hnm
      rintro q ⟨s, hs, r, hr, h1⟩
      exact ⟨s, hs, r, h0 hr, h1⟩
    obtain ⟨n, hn⟩ := monotone_stabilizes_iff_noetherian.2 hnoeth ⟨_, hmono⟩
    obtain ⟨a, ha, ha0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot (hI0 (n + 1))
    have h1 : num a ∈ extend (⨆ j ≤ n + 1, I j) :=
      ⟨1, one_mem _, a, Submodule.mem_iSup_of_mem (n + 1) (Submodule.mem_iSup_of_mem le_rfl ha), by simp⟩
    rw [← show extend (⨆ j ≤ n, I j) = extend (⨆ j ≤ n + 1, I j) from hn (n + 1) (Nat.le_succ n)] at h1
    obtain ⟨s, hs, r, hr, h2⟩ := h1
    rw [← map_mul] at h2
    have h3 := num_injective h2
    have h0 : (⨆ j ≤ n, I j) ≤ ⨆ j ≠ n + 1, I j := biSup_mono fun j hj => by omega
    have h4 : r ∈ ⨆ j ≠ n + 1, I j := h0 hr
    have h5 := Submodule.disjoint_def.1 (hI (n + 1)) r (h3 ▸ (I (n + 1)).smul_mem s ha) h4
    exact ha0 (hs.1 a (h3.trans h5))

end quotient

/-- Q5580171, **Goldie's theorem** (for left ideals): a ring `R` is a semiprime left Goldie ring, that is, it
is semiprime, it satisfies the ascending chain condition on left annihilators, and it has no infinite direct
sum of nonzero left ideals, if and only if the regular elements of `R` satisfy the left Ore condition and the
classical ring of left fractions of `R` is semisimple (and so artinian). -/
theorem goldie (R : Type*) [Ring R] : Semiprime R ∧ LeftGoldie R ↔
    ∃ _ : OreLocalization.OreSet R⁰, IsSemisimpleRing (OreLocalization R⁰ R) := by
  constructor
  · rintro ⟨hP, hG⟩
    letI := oreSet (ore hP hG)
    exact ⟨this, isSemisimpleRing hP hG⟩
  · rintro ⟨_, h⟩; exact semiprime_goldie h

end Thousand.Algebra2Goldie
