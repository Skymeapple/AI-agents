import Mathlib.Order.Nat
import Mathlib.Data.PNat.Interval
import Mathlib.Data.Nat.Nth
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic

/-! # The Lambek–Moser theorem -/

namespace Thousand.Number3LambekMoser

/-- The inverse function of a function `f` from the positive integers to the nonnegative integers: `inv f n` is
the number of positive integers `m` with `f m < n`. -/
noncomputable def inv (f : ℕ+ → ℕ) (n : ℕ+) : ℕ := Nat.card {m : ℕ+ | f m < n}

/-- `n ↦ f n + n`. -/
def plus (f : ℕ+ → ℕ) (n : ℕ+) : ℕ := f n + n

/-- Unbounded functions. -/
def Unbounded (f : ℕ+ → ℕ) : Prop := ∀ N, ∃ m, N ≤ f m

theorem le_inv_iff {f : ℕ+ → ℕ} (hf : Monotone f) (hu : Unbounded f) (m n : ℕ+) :
    (m : ℕ) ≤ inv f n ↔ f m < n := by
  obtain ⟨M, hM⟩ := hu n
  have hfin : {m : ℕ+ | f m < n}.Finite := (Set.finite_Iic M).subset fun m hm => by
    by_contra h
    exact absurd (hM.trans (hf (not_le.1 h).le)) (not_le.2 hm)
  rcases {m : ℕ+ | f m < n}.eq_empty_or_nonempty with h0 | h0
  · rw [inv, h0]
    have : ¬ f m < n := fun h => by
      have h1 : m ∈ {m : ℕ+ | f m < n} := h
      rw [h0] at h1; exact h1
    simp [this, m.pos.ne']
  · obtain ⟨k, hk, hmax⟩ := hfin.exists_maximalFor id _ h0
    have hS : {m : ℕ+ | f m < n} = ↑(Finset.Icc 1 k) := by
      ext j
      rw [Finset.coe_Icc]
      constructor
      · intro hj
        refine ⟨j.2, ?_⟩
        by_contra h
        exact h (hmax hj (not_le.1 h).le)
      · exact fun hj => (hf hj.2).trans_lt hk
    have hc : inv f n = k := by
      rw [inv, hS]
      simp
    rw [hc, PNat.coe_le_coe]
    have : m ∈ {m : ℕ+ | f m < n} ↔ m ∈ (↑(Finset.Icc 1 k) : Set ℕ+) := by rw [hS]
    rw [Finset.coe_Icc] at this
    exact ⟨fun h => this.2 ⟨m.2, h⟩, fun h => (this.1 h).2⟩

theorem inv_monotone {f : ℕ+ → ℕ} (hf : Monotone f) (hu : Unbounded f) : Monotone (inv f) := by
  intro a b hab
  rcases Nat.eq_zero_or_pos (inv f a) with h | h
  · rw [h]; exact Nat.zero_le _
  · have h1 := (le_inv_iff hf hu ⟨inv f a, h⟩ a).1 le_rfl
    exact (le_inv_iff hf hu ⟨inv f a, h⟩ b).2 (h1.trans_le hab)

theorem inv_unbounded {f : ℕ+ → ℕ} (hf : Monotone f) (hu : Unbounded f) : Unbounded (inv f) := by
  intro N
  refine ⟨⟨f (N.succPNat) + 1, Nat.succ_pos _⟩, ?_⟩
  exact (Nat.le_succ N).trans ((le_inv_iff hf hu N.succPNat _).2 (Nat.lt_succ_self _))

/-- The inverse of the inverse is the function. -/
theorem inv_inv {f : ℕ+ → ℕ} (hf : Monotone f) (hu : Unbounded f) : inv (inv f) = f := by
  funext m
  refine eq_of_forall_le_iff fun k => ?_
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · simp
  · have h1 := le_inv_iff (inv_monotone hf hu) (inv_unbounded hf hu) ⟨k, hk⟩ m
    have h2 := le_inv_iff hf hu m ⟨k, hk⟩
    change k ≤ _ ↔ _ at h1
    rw [h1, ← not_le, h2]
    exact not_lt

theorem plus_strictMono {f : ℕ+ → ℕ} (hf : Monotone f) : StrictMono (plus f) :=
  fun _ _ h => add_lt_add_of_le_of_lt (hf h.le) h

theorem range_disjoint {f : ℕ+ → ℕ} (hf : Monotone f) (hu : Unbounded f) (m n : ℕ+) :
    plus f m ≠ plus (inv f) n := by
  have := le_inv_iff hf hu m n
  unfold plus
  omega

theorem exists_eq {f : ℕ+ → ℕ} (hf : Monotone f) (hu : Unbounded f) {N : ℕ} (hN : 0 < N)
    (h : ∀ m, plus f m ≠ N) : ∃ n, plus (inv f) n = N := by
  have hex : ∃ m : ℕ, N ≤ plus f m.succPNat := ⟨N, by unfold plus; simp; omega⟩
  classical
  let m := Nat.find hex
  have h1 : N < plus f m.succPNat := lt_of_le_of_ne (Nat.find_spec hex) (h _).symm
  have h2 : m < N := by
    rcases Nat.eq_zero_or_pos m with h0 | h0
    · omega
    · have h3 : plus f (m - 1).succPNat < N := not_le.1 (Nat.find_min hex (show m - 1 < m by omega))
      unfold plus at h3
      rw [Nat.succPNat_coe] at h3; omega
  refine ⟨⟨N - m, by omega⟩, ?_⟩
  have h4 : inv f ⟨N - m, by omega⟩ = m := by
    refine le_antisymm ?_ ?_
    · by_contra h5
      have h6 := (le_inv_iff hf hu m.succPNat ⟨N - m, by omega⟩).1 (by rw [Nat.succPNat_coe]; omega)
      unfold plus at h1
      rw [Nat.succPNat_coe] at h1
      change _ < N - m at h6
      omega
    · rcases Nat.eq_zero_or_pos m with h0 | h0
      · exact h0.le.trans (Nat.zero_le _)
      · have h3 : plus f (m - 1).succPNat < N := not_le.1 (Nat.find_min hex (show m - 1 < m by omega))
        have h7 : (((m - 1).succPNat : ℕ+) : ℕ) = m := by rw [Nat.succPNat_coe]; omega
        have h6 := (le_inv_iff hf hu (m - 1).succPNat ⟨N - m, by omega⟩).2 (by
          unfold plus at h3; rw [h7] at h3
          change _ < N - m; omega)
        rwa [h7] at h6
  change inv f _ + (N - m) = N
  rw [h4]
  omega

/-- Q6481192, **Lambek–Moser theorem**. Let `f` be a nondecreasing unbounded function from the positive
integers to the nonnegative integers, and let `f* n` be the number of the `m` with `f m < n`. Then the
functions `n ↦ f n + n` and `n ↦ f* n + n` are strictly increasing, and every positive integer is a value of
exactly one of them. Conversely, every partition of the positive integers into two infinite sets `A` and `B`
comes from exactly one such function `f`. -/
theorem lambek_moser :
    (∀ f : ℕ+ → ℕ, Monotone f → Unbounded f →
      StrictMono (plus f) ∧ StrictMono (plus (inv f)) ∧
        Set.range (plus f) ∪ Set.range (plus (inv f)) = {N | 0 < N} ∧
        Disjoint (Set.range (plus f)) (Set.range (plus (inv f)))) ∧
    ∀ A B : Set ℕ, A.Infinite → B.Infinite → A ∪ B = {N | 0 < N} → Disjoint A B →
      ∃! f : ℕ+ → ℕ, Monotone f ∧ Unbounded f ∧ Set.range (plus f) = A ∧ Set.range (plus (inv f)) = B := by
  have part1 : ∀ f : ℕ+ → ℕ, Monotone f → Unbounded f →
      StrictMono (plus f) ∧ StrictMono (plus (inv f)) ∧
        Set.range (plus f) ∪ Set.range (plus (inv f)) = {N | 0 < N} ∧
        Disjoint (Set.range (plus f)) (Set.range (plus (inv f))) := by
    intro f hf hu
    refine ⟨plus_strictMono hf, plus_strictMono (inv_monotone hf hu), ?_, ?_⟩
    · ext N
      constructor
      · rintro (⟨m, rfl⟩ | ⟨m, rfl⟩) <;> exact Nat.add_pos_right _ m.pos
      · intro hN
        by_cases h : ∃ m, plus f m = N
        · exact .inl h
        · push Not at h
          exact .inr (exists_eq hf hu hN h)
    · rw [Set.disjoint_left]
      rintro _ ⟨m, rfl⟩ ⟨n, hn⟩
      exact range_disjoint hf hu m n hn.symm
  refine ⟨part1, fun A B hA hB hAB hdis => ?_⟩
  classical
  have hApos : ∀ a ∈ A, 0 < a := fun a ha => by
    have : a ∈ A ∪ B := .inl ha
    rw [hAB] at this; exact this
  let g : ℕ → ℕ := Nat.nth (· ∈ A)
  have hgm : StrictMono g := Nat.nth_strictMono hA
  have hgr : Set.range g = A := Nat.range_nth_of_infinite hA
  have hg (n : ℕ) : n + 1 ≤ g n := by
    induction n with
    | zero => exact hApos _ (hgr ▸ ⟨0, rfl⟩)
    | succ n ih => have : g n < g (n + 1) := hgm (Nat.lt_succ_self n); omega
  let f : ℕ+ → ℕ := fun n => g n.natPred - n
  have hfp (n : ℕ+) : plus f n = g n.natPred := by
    have h1 := hg n.natPred
    rw [PNat.natPred_add_one] at h1
    exact Nat.sub_add_cancel h1
  have hfm : Monotone f := by
    have h1 : ∀ n k, g n + k ≤ g (n + k) := by
      intro n k
      induction k with
      | zero => exact le_rfl
      | succ k ih => have : g (n + k) < g (n + k + 1) := hgm (Nat.lt_succ_self (n + k)); have h9 : n + (k + 1) = n + k + 1 := rfl
                     rw [h9]; omega
    intro a b hab
    have h2 := h1 a.natPred (b.natPred - a.natPred)
    have h3 := a.natPred_add_one
    have h4 := b.natPred_add_one
    have h5 : (a : ℕ) ≤ b := hab
    rw [show a.natPred + (b.natPred - a.natPred) = b.natPred by omega] at h2
    change g a.natPred - a ≤ g b.natPred - b
    omega
  have hfr : Set.range (plus f) = A := by
    rw [← hgr]
    ext N
    constructor
    · rintro ⟨n, rfl⟩; exact ⟨_, (hfp n).symm⟩
    · rintro ⟨n, rfl⟩; exact ⟨n.succPNat, by rw [hfp, Nat.natPred_succPNat]⟩
  have hfu : Unbounded f := by
    by_contra h
    unfold Unbounded at h
    push Not at h
    obtain ⟨C, hC⟩ := h
    -- the function is eventually constant
    obtain ⟨m, hm⟩ : ∃ m, ∀ n, f n ≤ f m := by
      have hfin : (Set.range f).Finite := (Set.finite_Iio C).subset (by rintro _ ⟨n, rfl⟩; exact hC n)
      obtain ⟨_, ⟨m, rfl⟩, h⟩ := hfin.exists_maximalFor id _ (Set.range_nonempty f)
      exact ⟨m, fun n => (le_total (f n) (f m)).elim id fun h' => h ⟨n, rfl⟩ h'⟩
    obtain ⟨b, hb, hbm⟩ := hB.exists_gt (plus f m)
    have h1 : f m < b := lt_of_le_of_lt (Nat.le_add_right _ _) hbm
    have h2 : m ≤ (⟨b - f m, by omega⟩ : ℕ+) := by
      change (m : ℕ) ≤ b - f m
      unfold plus at hbm; omega
    have h3 : plus f ⟨b - f m, by omega⟩ = b := by
      change f _ + (b - f m) = b
      rw [le_antisymm (hm _) (hfm h2)]
      omega
    exact Set.disjoint_left.1 hdis (hfr ▸ ⟨_, h3⟩) hb
  have hcompl : ∀ f' : ℕ+ → ℕ, Monotone f' → Unbounded f' → Set.range (plus f') = A →
      Set.range (plus (inv f')) = B := by
    intro f' h1 h2 h3
    obtain ⟨-, -, h4, h5⟩ := part1 f' h1 h2
    rw [h3] at h4 h5
    ext N
    have h6 : N ∈ A ∪ Set.range (plus (inv f')) ↔ N ∈ A ∪ B := by rw [h4, hAB]
    have h7 : N ∈ A → N ∉ Set.range (plus (inv f')) := fun h => Set.disjoint_left.1 h5 h
    have h8 : N ∈ A → N ∉ B := fun h => Set.disjoint_left.1 hdis h
    simp only [Set.mem_union] at h6
    tauto
  refine ⟨f, ⟨hfm, hfu, hfr, hcompl f hfm hfu hfr⟩, ?_⟩
  rintro f' ⟨h1, h2, h3, -⟩
  have h4 := ((plus_strictMono h1).range_inj (plus_strictMono hfm)).1 (h3.trans hfr.symm)
  funext n
  have := congrFun h4 n
  exact Nat.add_right_cancel this

end Thousand.Number3LambekMoser
