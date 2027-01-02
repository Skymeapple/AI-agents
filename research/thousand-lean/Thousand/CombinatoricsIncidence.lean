import Mathlib.Combinatorics.Configuration
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional
import Mathlib.Tactic

/-! # The De Bruijn–Erdős theorem of incidence geometry -/

namespace Thousand.Incidence

open Configuration

/-- A nontrivial linear space: two different points are on exactly one line, every line has at least two points, and
the points (at least two) are not all on one line. This is the structure that a finite set of points, not all on a
line, and the lines determined by it form in any projective or affine space; see `determined`. -/
structure IsLinearSpace (P L : Type*) [Membership P L] : Prop where
  nontrivial : Nontrivial P
  unique_line : ∀ p q : P, p ≠ q → ∃! l : L, p ∈ l ∧ q ∈ l
  two_points : ∀ l : L, ∃ p q : P, p ≠ q ∧ p ∈ l ∧ q ∈ l
  not_collinear : ∀ l : L, ∃ p : P, p ∉ l

/-- A near pencil: all points except one are on one line. -/
def IsNearPencil (P L : Type*) [Membership P L] : Prop := ∃ (l : L) (p₀ : P), p₀ ∉ l ∧ ∀ p : P, p ≠ p₀ → p ∈ l

variable {P L : Type*} [Membership P L]

theorem IsLinearSpace.eq (h : IsLinearSpace P L) {p q : P} {l m : L} (hpq : p ≠ q) (h1 : p ∈ l) (h2 : q ∈ l)
    (h3 : p ∈ m) (h4 : q ∈ m) : l = m :=
  (h.unique_line p q hpq).unique ⟨h1, h2⟩ ⟨h3, h4⟩

/-- A linear space is a configuration with lines in the sense of Mathlib. -/
noncomputable def IsLinearSpace.hasLines (h : IsLinearSpace P L) : HasLines P L where
  exists_point := h.not_collinear
  exists_line := by
    intro p
    have := h.nontrivial
    obtain ⟨q, hq⟩ := exists_ne p
    obtain ⟨l, ⟨h1, h2⟩, -⟩ := h.unique_line p q hq.symm
    obtain ⟨r, hr⟩ := h.not_collinear l
    have hqr : q ≠ r := by rintro rfl; exact hr h2
    obtain ⟨m, ⟨h3, h4⟩, -⟩ := h.unique_line q r hqr
    refine ⟨m, fun hp => hr ?_⟩
    rw [h.eq hq h2 h1 h3 hp]; exact h4
  eq_or_eq := by
    intro p q l m h1 h2 h3 h4
    by_cases hpq : p = q
    · exact .inl hpq
    · exact .inr (h.eq hpq h1 h2 h3 h4)
  mkLine := fun {p q} hpq => (h.unique_line p q hpq).choose
  mkLine_ax := fun {p q} hpq => (h.unique_line p q hpq).choose_spec.1

/-- If any two lines meet and the space is not a near pencil, it is a projective plane. -/
theorem IsLinearSpace.exists_config (h : IsLinearSpace P L) (hm : ∀ l m : L, l ≠ m → ∃ p : P, p ∈ l ∧ p ∈ m)
    (hnp : ¬ IsNearPencil P L) :
    ∃ (p₁ p₂ p₃ : P) (l₁ l₂ l₃ : L), p₁ ∉ l₂ ∧ p₁ ∉ l₃ ∧ p₂ ∉ l₁ ∧ p₂ ∈ l₂ ∧ p₂ ∈ l₃ ∧ p₃ ∉ l₁ ∧ p₃ ∈ l₂ ∧ p₃ ∉ l₃ := by
  have hnp' : ∀ (l : L) (p₀ : P), p₀ ∉ l → ∃ p, p ≠ p₀ ∧ p ∉ l := by
    intro l p₀ h0
    by_contra hcon
    push Not at hcon
    exact hnp ⟨l, p₀, h0, hcon⟩
  have other : ∀ (l : L) (p : P), ∃ q, q ≠ p ∧ q ∈ l := by
    intro l p
    obtain ⟨a, b, hab, ha, hb⟩ := h.two_points l
    by_cases hap : a = p
    · exact ⟨b, fun hbp => hab (hap.trans hbp.symm), hb⟩
    · exact ⟨a, hap, ha⟩
  have := h.nontrivial
  -- two lines through a common point `o`
  obtain ⟨o, q, hoq⟩ := exists_pair_ne P
  obtain ⟨l₂, ⟨ho2, -⟩, -⟩ := h.unique_line o q hoq
  obtain ⟨r, hr⟩ := h.not_collinear l₂
  have hor : o ≠ r := by rintro rfl; exact hr ho2
  obtain ⟨l₃, ⟨ho3, hr3⟩, -⟩ := h.unique_line o r hor
  have h23 : l₂ ≠ l₃ := by rintro rfl; exact hr hr3
  have cap : ∀ x, x ∈ l₂ → x ∈ l₃ → x = o := by
    intro x h1 h2; by_contra hx; exact h23 (h.eq hx h1 ho2 h2 ho3)
  -- a point outside the two lines
  obtain ⟨p₁, h12, h13⟩ : ∃ p, p ∉ l₂ ∧ p ∉ l₃ := by
    by_contra hcon
    push Not at hcon
    obtain ⟨a, hao, ha⟩ := other l₂ o
    obtain ⟨b, hbo, hb⟩ := other l₃ o
    have ha3 : a ∉ l₃ := fun h' => hao (cap a ha h')
    have hb2 : b ∉ l₂ := fun h' => hbo (cap b h' hb)
    obtain ⟨a', haa, ha'⟩ := hnp' l₃ a ha3
    obtain ⟨b', hbb, hb'⟩ := hnp' l₂ b hb2
    have ha'2 : a' ∈ l₂ := by by_contra h'; exact ha' (hcon a' h')
    have hb'3 : b' ∈ l₃ := hcon b' hb'
    have hab : a ≠ b := by rintro rfl; exact hb2 ha
    have hab' : a' ≠ b' := by rintro rfl; exact hb' ha'2
    obtain ⟨m, ⟨m1, m2⟩, -⟩ := h.unique_line a b hab
    obtain ⟨m', ⟨m3, m4⟩, -⟩ := h.unique_line a' b' hab'
    have c2 : ∀ x ∈ m, x ∈ l₂ → x = a := by
      intro x h1 h2; by_contra hx; exact hb2 (h.eq hx h1 m1 h2 ha ▸ m2)
    have c3 : ∀ x ∈ m, x ∈ l₃ → x = b := by
      intro x h1 h2; by_contra hx; exact ha3 (h.eq hx h1 m2 h2 hb ▸ m1)
    have d2 : ∀ x ∈ m', x ∈ l₂ → x = a' := by
      intro x h1 h2; by_contra hx; exact hb' (h.eq hx h1 m3 h2 ha'2 ▸ m4)
    have d3 : ∀ x ∈ m', x ∈ l₃ → x = b' := by
      intro x h1 h2; by_contra hx; exact ha' (h.eq hx h1 m4 h2 hb'3 ▸ m3)
    have hmm : m ≠ m' := by rintro rfl; exact haa (c2 a' m3 ha'2)
    obtain ⟨x, x1, x2⟩ := hm m m' hmm
    by_cases hx : x ∈ l₂
    · exact haa ((d2 x x2 hx).symm.trans (c2 x x1 hx))
    · exact hbb ((d3 x x2 (hcon x hx)).symm.trans (c3 x x1 (hcon x hx)))
  -- the line `l₁` through a point off the two lines and a point `a` of `l₃`
  have build : ∀ (p x a : P), p ∉ l₂ → p ∉ l₃ → x ∈ l₂ → x ≠ o → a ∈ l₃ → a ≠ o → (∀ m : L, p ∈ m → a ∈ m → x ∉ m) →
      ∃ (p₁ p₂ p₃ : P) (l₁ l₂ l₃ : L), p₁ ∉ l₂ ∧ p₁ ∉ l₃ ∧ p₂ ∉ l₁ ∧ p₂ ∈ l₂ ∧ p₂ ∈ l₃ ∧ p₃ ∉ l₁ ∧ p₃ ∈ l₂ ∧ p₃ ∉ l₃ := by
    intro p x a hp2 hp3 hx hxo ha hao hx'
    have hpa : p ≠ a := by rintro rfl; exact hp3 ha
    obtain ⟨m, ⟨m1, m2⟩, -⟩ := h.unique_line p a hpa
    refine ⟨p, o, x, m, l₂, l₃, hp2, hp3, fun h' => ?_, ho2, ho3, hx' m m1 m2, hx, fun h' => hxo (cap x hx h')⟩
    exact hp3 (h.eq hao m2 h' ha ho3 ▸ m1)
  obtain ⟨x, hxo, hx⟩ := other l₂ o
  obtain ⟨a, hao, ha⟩ := other l₃ o
  have hp1a : p₁ ≠ a := by rintro rfl; exact h13 ha
  obtain ⟨m, ⟨m1, m2⟩, -⟩ := h.unique_line p₁ a hp1a
  by_cases hxm : x ∈ m
  swap
  · exact build p₁ x a h12 h13 hx hxo ha hao fun m' h1 h2 => by rw [h.eq hp1a h1 h2 m1 m2]; exact hxm
  have hom : o ∉ m := fun h' => h12 (h.eq hxo hxm h' hx ho2 ▸ m1)
  obtain ⟨y, hyo, hym⟩ := hnp' m o hom
  have hxa : x ≠ a := by rintro rfl; exact hxo (cap x hx ha)
  by_cases hy2 : y ∈ l₂
  · refine build p₁ y a h12 h13 hy2 hyo ha hao fun m' h1 h2 => by rw [h.eq hp1a h1 h2 m1 m2]; exact hym
  by_cases hy3 : y ∈ l₃
  · refine build p₁ x y h12 h13 hx hxo hy3 hyo fun m' h1 h2 h3 => ?_
    have hp1x : p₁ ≠ x := by rintro rfl; exact h12 hx
    exact hym (h.eq hp1x h1 h3 m1 hxm ▸ h2)
  · exact build y x a hy2 hy3 hx hxo ha hao fun m' h1 h2 h3 => hym (h.eq hxa h3 h2 hxm m2 ▸ h1)

/-- Q3527056, **De Bruijn–Erdős theorem** (incidence geometry), inequality: `n` points that are not all on one line
determine at least `n` lines. -/
theorem card_le [Finite P] [Finite L] (h : IsLinearSpace P L) : Nat.card P ≤ Nat.card L := by
  have := Fintype.ofFinite P
  have := Fintype.ofFinite L
  have := h.hasLines
  rw [Nat.card_eq_fintype_card, Nat.card_eq_fintype_card]
  exact HasLines.card_le P L

/-- The lines of a near pencil: the long line and the lines through the exceptional point. -/
theorem card_nearPencil [Finite P] [Finite L] (h : IsLinearSpace P L) (hnp : IsNearPencil P L) :
    Nat.card L ≤ Nat.card P := by
  classical
  obtain ⟨l, p₀, h0, hl⟩ := hnp
  let f : P → L := fun p => if hp : p₀ = p then l else (h.unique_line p₀ p hp).choose
  refine Nat.card_le_card_of_surjective f fun m => ?_
  by_cases hm : p₀ ∈ m
  · obtain ⟨a, b, hab, ha, hb⟩ := h.two_points m
    obtain ⟨c, hc, hcm⟩ : ∃ c, p₀ ≠ c ∧ c ∈ m := by
      by_cases hca : p₀ = a
      · exact ⟨b, fun h' => hab (hca.symm.trans h'), hb⟩
      · exact ⟨a, hca, ha⟩
    refine ⟨c, ?_⟩
    simp only [f, hc, dite_false]
    have hs := (h.unique_line p₀ c hc).choose_spec.1
    exact h.eq hc hs.1 hs.2 hm hcm
  · obtain ⟨a, b, hab, ha, hb⟩ := h.two_points m
    refine ⟨p₀, ?_⟩
    simp only [f, dite_true]
    exact h.eq hab (hl a (by rintro rfl; exact hm ha)) (hl b (by rintro rfl; exact hm hb)) ha hb

/-- Q3527056, **De Bruijn–Erdős theorem** (incidence geometry), case of equality: `n` points that are not all on one
line determine exactly `n` lines iff they form a near pencil (all but one point are on one line) or a projective plane.
In both cases any two of the lines meet in one of the points. -/
theorem card_eq_iff [Finite P] [Finite L] (h : IsLinearSpace P L) :
    Nat.card P = Nat.card L ↔ IsNearPencil P L ∨ Nonempty (ProjectivePlane P L) := by
  have := Fintype.ofFinite P
  have := Fintype.ofFinite L
  constructor
  · intro hc
    have hL := h.hasLines
    have hP : HasPoints P L := HasLines.hasPoints (by simpa [Nat.card_eq_fintype_card] using hc)
    by_cases hnp : IsNearPencil P L
    · exact .inl hnp
    · refine .inr ⟨{ hP, hL with exists_config := h.exists_config (fun l m hlm => ?_) hnp }⟩
      exact ⟨_, hP.mkPoint_ax hlm⟩
  · rintro (hnp | hpp')
    · exact le_antisymm (card_le h) (card_nearPencil h hnp)
    · obtain hpp := hpp'.some
      rw [Nat.card_eq_fintype_card, Nat.card_eq_fintype_card]
      exact @ProjectivePlane.card_points_eq_card_lines P L _ hpp _ _

theorem meet_of_card_eq [Finite P] [Finite L] (h : IsLinearSpace P L) (hc : Nat.card P = Nat.card L) {l m : L}
    (hlm : l ≠ m) : ∃! p : P, p ∈ l ∧ p ∈ m := by
  have := Fintype.ofFinite P
  have := Fintype.ofFinite L
  have hL := h.hasLines
  have hP : HasPoints P L := HasLines.hasPoints (by simpa [Nat.card_eq_fintype_card] using hc)
  exact HasPoints.existsUnique_point P L l m hlm

/-! ### Points in an affine space -/

section Affine

variable {k V A : Type*} [Field k] [AddCommGroup V] [Module k V] [AddTorsor V A]

/-- The lines determined by a set of points `S`: the lines through two different points of `S`. -/
def determined (k : Type*) {V A : Type*} [Field k] [AddCommGroup V] [Module k V] [AddTorsor V A] (S : Set A) :
    Set (AffineSubspace k A) := {l | ∃ p ∈ S, ∃ q ∈ S, p ≠ q ∧ l = line[k, p, q]}

instance (S : Set A) : Membership S (determined k S) := ⟨fun l p => (p : A) ∈ (l : AffineSubspace k A)⟩

theorem line_eq {p q a b : A} (hab : a ≠ b) (ha : a ∈ line[k, p, q]) (hb : b ∈ line[k, p, q]) :
    line[k, p, q] = line[k, a, b] :=
  (affineSpan_pair_eq_of_mem_of_mem_of_ne ha hb hab).symm

/-- The points of `S` and the lines determined by `S` form a linear space if `S` is not collinear. -/
theorem isLinearSpace_determined {S : Set A} (hS : ¬ Collinear k S) : IsLinearSpace S (determined k S) where
  nontrivial := by
    rw [Set.nontrivial_coe_sort]
    by_contra h
    rw [Set.not_nontrivial_iff] at h
    rcases h.eq_empty_or_singleton with rfl | ⟨x, rfl⟩
    · exact hS (collinear_empty k A)
    · exact hS (collinear_singleton k x)
  unique_line := by
    intro p q hpq
    have hpq' : (p : A) ≠ q := fun h => hpq (Subtype.ext h)
    refine ⟨⟨line[k, (p : A), q], p, p.2, q, q.2, hpq', rfl⟩, ⟨left_mem_affineSpan_pair k _ _,
      right_mem_affineSpan_pair k _ _⟩, ?_⟩
    rintro ⟨_, a, ha, b, hb, hab, rfl⟩ ⟨h1, h2⟩
    exact Subtype.ext (line_eq hpq' h1 h2)
  two_points := by
    rintro ⟨_, a, ha, b, hb, hab, rfl⟩
    exact ⟨⟨a, ha⟩, ⟨b, hb⟩, fun h => hab (congrArg Subtype.val h), left_mem_affineSpan_pair k _ _,
      right_mem_affineSpan_pair k _ _⟩
  not_collinear := by
    rintro ⟨_, a, ha, b, hb, hab, rfl⟩
    by_contra hcon
    push Not at hcon
    refine hS ((collinear_iff_of_mem ha).2 ⟨b -ᵥ a, fun x hx => ?_⟩)
    obtain ⟨r, hr⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 (show x ∈ line[k, a, b] from hcon ⟨x, hx⟩)
    exact ⟨r, by rw [← hr, AffineMap.lineMap_apply]⟩

/-- Q3527056, **De Bruijn–Erdős theorem** for a finite set `S` of points in an affine plane or space over any field: if
`S` is not collinear, it determines at least `|S|` lines. -/
theorem card_le_determined {S : Set A} (hfin : S.Finite) (hS : ¬ Collinear k S) :
    S.ncard ≤ (determined k S).ncard := by
  have : Finite S := hfin
  have hd : (determined k S).Finite := by
    refine ((hfin.prod hfin).image fun x : A × A => line[k, x.1, x.2]).subset ?_
    rintro _ ⟨p, hp, q, hq, -, rfl⟩
    exact ⟨(p, q), ⟨hp, hq⟩, rfl⟩
  have : Finite (determined k S) := hd
  exact card_le (isLinearSpace_determined hS)

end Affine

end Thousand.Incidence
