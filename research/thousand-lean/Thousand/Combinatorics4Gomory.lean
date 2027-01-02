import Mathlib.Data.Finset.Union
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Nat.ModEq
import Mathlib.Tactic

/-! # Gomory's theorem on the mutilated chessboard -/

namespace Thousand.Gomory

open Finset

/-- The squares of the chessboard. -/
abbrev Square := Fin 8 × Fin 8

/-- The colour of a square. -/
def colour (s : Square) : Bool := (s.1.val + s.2.val) % 2 = 0

/-- Two squares have a common edge. -/
def Adj (s t : Square) : Prop :=
  s.1 = t.1 ∧ (s.2.val + 1 = t.2.val ∨ t.2.val + 1 = s.2.val) ∨ s.2 = t.2 ∧ (s.1.val + 1 = t.1.val ∨ t.1.val + 1 = s.1.val)

instance : DecidableRel Adj := fun s t => by unfold Adj; infer_instance

/-- A domino covers two squares with a common edge. -/
def IsDomino (d : Finset Square) : Prop := ∃ s t, Adj s t ∧ d = {s, t}

/-- The set `S` of squares can be covered by dominoes that do not overlap and do not stick out. -/
def Tileable (S : Finset Square) : Prop :=
  ∃ D : Finset (Finset Square), (∀ d ∈ D, IsDomino d) ∧ (∀ d ∈ D, ∀ d' ∈ D, d ≠ d' → Disjoint d d') ∧ D.biUnion id = S

/-- A closed tour of a rook through all squares, with steps to neighbours. -/
def tour (i : ℕ) : Square :=
  let i := i % 64
  if i = 0 then (0, 0) else if i ≤ 56 then
    (Fin.ofNat 8 ((i - 1) / 7), if (i - 1) / 7 % 2 = 0 then Fin.ofNat 8 (1 + (i - 1) % 7) else Fin.ofNat 8 (7 - (i - 1) % 7))
  else (Fin.ofNat 8 (64 - i), 0)

theorem tour_mod (i : ℕ) : tour (i % 64) = tour i := by simp [tour]

theorem tour_adj (i : ℕ) : Adj (tour i) (tour (i + 1)) := by
  have h : ∀ i < 64, Adj (tour i) (tour ((i + 1) % 64)) := by decide +kernel
  have := h (i % 64) (Nat.mod_lt _ (by norm_num))
  rwa [tour_mod, Nat.mod_add_mod, tour_mod] at this

theorem tour_inj {i j : ℕ} (h : tour i = tour j) : i % 64 = j % 64 := by
  have h1 : ∀ i < 64, ∀ j < 64, tour i = tour j → i = j := by decide +kernel
  exact h1 _ (Nat.mod_lt _ (by norm_num)) _ (Nat.mod_lt _ (by norm_num)) (by rw [tour_mod, tour_mod, h])

theorem tour_surj (s : Square) : ∃ i < 64, tour i = s := by
  have h : ∀ s : Square, ∃ i < 64, tour i = s := by decide +kernel
  exact h s

theorem tour_colour (i : ℕ) : colour (tour i) = decide (i % 2 = 0) := by
  have h : ∀ i < 64, colour (tour i) = decide (i % 2 = 0) := by decide +kernel
  have := h (i % 64) (Nat.mod_lt _ (by norm_num))
  rwa [tour_mod, Nat.mod_mod_of_dvd _ (by norm_num)] at this

/-- Q2916568, **Gomory's theorem**: if two squares of different colours are removed from a chessboard, then the rest can be tiled by dominoes. -/
theorem gomory (s t : Square) (hst : colour s ≠ colour t) : Tileable ((univ.erase s).erase t) := by
  obtain ⟨p, hp, rfl⟩ := tour_surj s
  obtain ⟨q, hq, rfl⟩ := tour_surj t
  -- go around the tour, starting at the first square
  obtain ⟨d, hd, hd2, hdq⟩ : ∃ d < 64, d % 2 = 1 ∧ tour q = tour (p + d) := by
    have h2 : p % 2 ≠ q % 2 := fun h => hst (by rw [tour_colour, tour_colour, h])
    refine ⟨(q + 64 - p) % 64, Nat.mod_lt _ (by norm_num), by omega, ?_⟩
    rw [← tour_mod (p + _)]; congr 1; omega
  rw [hdq]
  let K := (range 63).filter fun k => k % 2 = 1 ∧ k < d ∨ k % 2 = 0 ∧ d < k
  have hK : ∀ k, k ∈ K ↔ k < 63 ∧ (k % 2 = 1 ∧ k < d ∨ k % 2 = 0 ∧ d < k) := fun k => by simp [K]
  have inj : ∀ {a b}, a < 64 → b < 64 → tour (p + a) = tour (p + b) → a = b := fun ha hb h => by have := tour_inj h; omega
  refine ⟨K.image fun k => {tour (p + k), tour (p + k + 1)}, ?_, ?_, ?_⟩
  · intro d hd
    obtain ⟨k, -, rfl⟩ := mem_image.1 hd
    exact ⟨_, _, tour_adj _, rfl⟩
  · intro e he e' he' hne
    obtain ⟨k, hk, rfl⟩ := mem_image.1 he
    obtain ⟨l, hl, rfl⟩ := mem_image.1 he'
    have hkl : k ≠ l := fun h => hne (by rw [h])
    rw [hK] at hk hl
    rw [disjoint_left]
    intro x hx hy
    simp only [mem_insert, mem_singleton, add_assoc] at hx hy
    rcases hx with rfl | rfl <;> rcases hy with h | h <;> have := inj (by omega) (by omega) h <;> omega
  · ext x
    simp only [mem_biUnion, mem_image, id, mem_erase, mem_univ, and_true]
    constructor
    · rintro ⟨e, ⟨k, hk, rfl⟩, hx⟩
      rw [hK] at hk
      simp only [mem_insert, mem_singleton, add_assoc] at hx
      constructor <;> rintro rfl
      · rcases hx with h | h <;> have := inj (by omega) (by omega) h <;> omega
      · rcases hx with h | h <;> have := inj (a := 0) (by omega) (by omega) h <;> omega
    · rintro ⟨h1, h2⟩
      obtain ⟨i, hi, rfl⟩ := tour_surj x
      obtain ⟨m, hm, e⟩ : ∃ m < 64, tour i = tour (p + m) :=
        ⟨(i + 64 - p) % 64, Nat.mod_lt _ (by norm_num), by rw [← tour_mod (p + _)]; congr 1; omega⟩
      rw [e] at h1 h2 ⊢
      have hm0 : m ≠ 0 := fun h => h2 (by rw [h, add_zero])
      have hmd : m ≠ d := fun h => h1 (by rw [h])
      by_cases hc : m % 2 = 1 ∧ m < d ∨ m % 2 = 0 ∧ d < m
      · exact ⟨_, ⟨m, (hK m).2 ⟨by omega, hc⟩, rfl⟩, by simp⟩
      · refine ⟨_, ⟨m - 1, (hK _).2 ⟨by omega, by omega⟩, rfl⟩, ?_⟩
        rw [show p + (m - 1) + 1 = p + m by omega]; simp

end Thousand.Gomory
