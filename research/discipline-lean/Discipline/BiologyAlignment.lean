import Mathlib

/-! # Global sequence alignment with affine gap penalties (35) -/

namespace Discipline.Alignment

variable {α : Type*}

/-- A column of an alignment: two letters facing each other, or a letter facing a gap. -/
inductive Column (α : Type*)
  | sub (a b : α)
  | del (a : α)
  | ins (b : α)

/-- The kinds of columns. -/
inductive Kind
  | sub | del | ins
  deriving DecidableEq

open Column

/-- The kind of a column. -/
def Column.kind : Column α → Kind
  | sub _ _ => .sub
  | del _ => .del
  | ins _ => .ins

/-- First row of an alignment, gaps removed. -/
def top : List (Column α) → List α
  | [] => []
  | sub a _ :: A => a :: top A
  | del a :: A => a :: top A
  | ins _ :: A => top A

/-- Second row of an alignment, gaps removed. -/
def bottom : List (Column α) → List α
  | [] => []
  | sub _ b :: A => b :: bottom A
  | del _ :: A => bottom A
  | ins b :: A => b :: bottom A

/-- `A` is a global alignment of `xs` and `ys`. -/
def Aligns (A : List (Column α)) (xs ys : List α) : Prop := top A = xs ∧ bottom A = ys

/-- Run-length encoding: the maximal blocks of equal entries, with their lengths. -/
def runs : List Kind → List (Kind × ℕ)
  | [] => []
  | k :: ks => match runs ks with
    | [] => [(k, 1)]
    | (k', n) :: rs => if k = k' then (k, n + 1) :: rs else (k, 1) :: (k', n) :: rs

/-- Affine penalty of a run: a gap of length `n` costs `d + (n - 1) e` (opening `d`, extension `e`);
runs of substitutions cost nothing here. -/
def runPenalty (d e : ℝ) : Kind × ℕ → ℝ
  | (.sub, _) => 0
  | (_, n) => d + (n - 1) * e

/-- Sum of the substitution scores. -/
def subScore (w : α → α → ℝ) : List (Column α) → ℝ
  | [] => 0
  | sub a b :: A => w a b + subScore w A
  | del _ :: A => subScore w A
  | ins _ :: A => subScore w A

/-- The score of an alignment: substitution scores minus the affine penalties of all maximal gaps. -/
def score (w : α → α → ℝ) (d e : ℝ) (A : List (Column α)) : ℝ :=
  subScore w A - ((runs (A.map Column.kind)).map (runPenalty d e)).sum

/-- Cost of a gap symbol of kind `k` directly after a column of kind `p`: extension or opening. -/
def gapCost (d e : ℝ) (p k : Kind) : ℝ := if p = k then e else d

/-- The dynamic programme (Gotoh's three-state recursion): `best p xs ys` is computed from the values
for shorter sequences. The index `p` is the kind of the preceding column, so the three tables are
`best .sub`, `best .del` and `best .ins`. -/
noncomputable def best (w : α → α → ℝ) (d e : ℝ) : Kind → List α → List α → ℝ
  | _, [], [] => 0
  | p, _ :: xs, [] => -gapCost d e p .del + best w d e .del xs []
  | p, [], _ :: ys => -gapCost d e p .ins + best w d e .ins [] ys
  | p, a :: xs, b :: ys => max (w a b + best w d e .sub xs ys)
      (max (-gapCost d e p .del + best w d e .del xs (b :: ys))
        (-gapCost d e p .ins + best w d e .ins (a :: xs) ys))
  termination_by _ xs ys => xs.length + ys.length

/-- Score of an alignment that continues after a column of kind `p`, column by column. -/
def scoreAfter (w : α → α → ℝ) (d e : ℝ) : Kind → List (Column α) → ℝ
  | _, [] => 0
  | _, sub a b :: A => w a b + scoreAfter w d e .sub A
  | p, del _ :: A => -gapCost d e p .del + scoreAfter w d e .del A
  | p, ins _ :: A => -gapCost d e p .ins + scoreAfter w d e .ins A

/-- The first kind in a list, if it is a gap of kind `p`, is an extension and not an opening. -/
def correction (d e : ℝ) (p : Kind) : List Kind → ℝ
  | [] => 0
  | k :: _ => if k ≠ .sub ∧ p = k then d - e else 0

theorem runs_cons_ne (k : Kind) (ks : List Kind) :
    ∃ n rs, runs (k :: ks) = (k, n) :: rs := by
  rw [runs]
  split
  · exact ⟨_, _, rfl⟩
  · split_ifs
    · exact ⟨_, _, rfl⟩
    · exact ⟨_, _, rfl⟩

/-- Column-by-column scoring agrees with scoring by maximal gaps. -/
theorem scoreAfter_eq (w : α → α → ℝ) (d e : ℝ) (A : List (Column α)) :
    ∀ p, scoreAfter w d e p A = score w d e A + correction d e p (A.map Column.kind) := by
  induction A with
  | nil => intro p; simp [scoreAfter, score, subScore, runs, correction]
  | cons c A ih =>
    intro p
    have key : ∀ k : Kind, ((runs (k :: A.map Column.kind)).map (runPenalty d e)).sum =
        ((runs (A.map Column.kind)).map (runPenalty d e)).sum +
          (if k = .sub then 0 else d) - correction d e k (A.map Column.kind) := by
      intro k
      cases hA : A.map Column.kind with
      | nil => cases k <;> simp [runs, runPenalty, correction]
      | cons k' ks =>
        obtain ⟨n, rs, h⟩ := runs_cons_ne k' ks
        rw [runs, h]
        by_cases hk : k = k'
        · subst hk
          cases k <;> simp [runPenalty, correction] <;> ring
        · cases k <;> simp [hk, runPenalty, correction] <;> ring
    cases c with
    | sub a b =>
      rw [scoreAfter, ih]
      simp only [score, subScore, List.map_cons, Column.kind, key]
      simp [correction]; ring
    | del a =>
      rw [scoreAfter, ih]
      simp only [score, subScore, List.map_cons, Column.kind, key]
      cases p <;> simp [correction, gapCost] <;> ring
    | ins b =>
      rw [scoreAfter, ih]
      simp only [score, subScore, List.map_cons, Column.kind, key]
      cases p <;> simp [correction, gapCost] <;> ring

theorem scoreAfter_sub (w : α → α → ℝ) (d e : ℝ) (A : List (Column α)) :
    scoreAfter w d e .sub A = score w d e A := by
  rw [scoreAfter_eq]
  cases hA : A.map Column.kind with
  | nil => simp [correction]
  | cons k ks => cases k <;> simp [correction]

/-- No alignment beats the dynamic programme. -/
theorem scoreAfter_le (w : α → α → ℝ) (d e : ℝ) (A : List (Column α)) :
    ∀ p, scoreAfter w d e p A ≤ best w d e p (top A) (bottom A) := by
  induction A with
  | nil => intro p; simp [scoreAfter, top, bottom, best]
  | cons c A ih =>
    intro p
    cases c with
    | sub a b =>
      rw [scoreAfter, top, bottom, best]
      exact le_max_of_le_left (add_le_add_right (ih _) _)
    | del a =>
      rw [scoreAfter, top, bottom]
      have := ih .del
      cases hb : bottom A with
      | nil => rw [hb] at this; rw [best]; exact add_le_add_right this _
      | cons b ys =>
        rw [hb] at this; rw [best]
        exact le_max_of_le_right (le_max_of_le_left (add_le_add_right this _))
    | ins b =>
      rw [scoreAfter, top, bottom]
      have := ih .ins
      cases ha : top A with
      | nil => rw [ha] at this; rw [best]; exact add_le_add_right this _
      | cons a xs =>
        rw [ha] at this; rw [best]
        exact le_max_of_le_right (le_max_of_le_right (add_le_add_right this _))

/-- The value of the dynamic programme is attained by an alignment. -/
theorem exists_scoreAfter (w : α → α → ℝ) (d e : ℝ) (p : Kind) (xs ys : List α) :
    ∃ A, Aligns A xs ys ∧ scoreAfter w d e p A = best w d e p xs ys := by
  induction p, xs, ys using best.induct with
  | case1 p => exact ⟨[], ⟨rfl, rfl⟩, by simp [scoreAfter, best]⟩
  | case2 p a xs ih =>
    obtain ⟨A, ⟨h1, h2⟩, h3⟩ := ih
    exact ⟨del a :: A, ⟨by rw [top, h1], by rw [bottom, h2]⟩, by rw [scoreAfter, h3, best]⟩
  | case3 p b ys ih =>
    obtain ⟨A, ⟨h1, h2⟩, h3⟩ := ih
    exact ⟨ins b :: A, ⟨by rw [top, h1], by rw [bottom, h2]⟩, by rw [scoreAfter, h3, best]⟩
  | case4 p a xs b ys ih1 ih2 ih3 =>
    rw [best]
    rcases max_choice (w a b + best w d e .sub xs ys)
      (max (-gapCost d e p .del + best w d e .del xs (b :: ys))
        (-gapCost d e p .ins + best w d e .ins (a :: xs) ys)) with h | h
    · obtain ⟨A, ⟨h1, h2⟩, h3⟩ := ih1
      exact ⟨sub a b :: A, ⟨by rw [top, h1], by rw [bottom, h2]⟩, by rw [scoreAfter, h3, h]⟩
    · rw [h]
      rcases max_choice (-gapCost d e p .del + best w d e .del xs (b :: ys))
        (-gapCost d e p .ins + best w d e .ins (a :: xs) ys) with h' | h'
      · obtain ⟨A, ⟨h1, h2⟩, h3⟩ := ih2
        exact ⟨del a :: A, ⟨by rw [top, h1], by rw [bottom, h2]⟩, by rw [scoreAfter, h3, h']⟩
      · obtain ⟨A, ⟨h1, h2⟩, h3⟩ := ih3
        exact ⟨ins b :: A, ⟨by rw [top, h1], by rw [bottom, h2]⟩, by rw [scoreAfter, h3, h']⟩

/-- Entry 35, **sequence alignment with affine gap penalties**: for all sequences `xs, ys`, all
substitution scores `w` and all gap opening and extension penalties `d, e`, the value
`best .sub xs ys` of the dynamic programme is the maximum of the scores of all global alignments of
`xs` and `ys`, where every maximal gap of length `n` is charged `d + (n - 1) e`. -/
theorem best_isGreatest (w : α → α → ℝ) (d e : ℝ) (xs ys : List α) :
    IsGreatest {s | ∃ A, Aligns A xs ys ∧ score w d e A = s} (best w d e .sub xs ys) := by
  constructor
  · obtain ⟨A, hA, h⟩ := exists_scoreAfter w d e .sub xs ys
    exact ⟨A, hA, by rw [← scoreAfter_sub, h]⟩
  · rintro _ ⟨A, ⟨rfl, rfl⟩, rfl⟩
    rw [← scoreAfter_sub]
    exact scoreAfter_le w d e A .sub

end Discipline.Alignment
