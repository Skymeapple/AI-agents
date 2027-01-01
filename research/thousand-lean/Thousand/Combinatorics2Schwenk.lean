import Mathlib.GroupTheory.Perm.Cycle.Concrete
import Mathlib.Data.List.GetD
import Mathlib.Tactic

/-! # Schwenk's theorem on closed knight's tours -/

namespace Thousand.Schwenk

open Equiv Equiv.Perm

/-- A knight can move from `x` to `y`. -/
def Knight (x y : ℤ × ℤ) : Prop :=
  (|x.1 - y.1| = 1 ∧ |x.2 - y.2| = 2) ∨ (|x.1 - y.1| = 2 ∧ |x.2 - y.2| = 1)

instance (x y : ℤ × ℤ) : Decidable (Knight x y) := by unfold Knight; infer_instance

theorem Knight.symm {x y : ℤ × ℤ} (h : Knight x y) : Knight y x := by
  unfold Knight at h ⊢; rwa [abs_sub_comm y.1, abs_sub_comm y.2]

/-- The position of a square of the `m × n` board. -/
def pos {m n : ℕ} (x : Fin m × Fin n) : ℤ × ℤ := (x.1.val, x.2.val)

/-- A closed knight's tour of the `m × n` board: a cyclic permutation of all squares such that a knight can move from each
square to the next one. -/
def IsClosedTour {m n : ℕ} (σ : Perm (Fin m × Fin n)) : Prop :=
  σ.IsCycleOn Set.univ ∧ ∀ x, Knight (pos x) (pos (σ x))

/-! ### Tours of sets of squares -/

/-- `σ` moves the squares of `S` in one cycle, by knight's moves except perhaps at `d`. -/
structure Tour (S : Set (ℤ × ℤ)) (σ : Perm (ℤ × ℤ)) : Prop where
  cyc : σ.IsCycleOn S
  out : ∀ x ∉ S, σ x = x
  step : ∀ x ∈ S, Knight x (σ x)

/-- `x` and `y` follow each other, in one of the two orders. -/
def Edge (σ : Perm (ℤ × ℤ)) (x y : ℤ × ℤ) : Prop := σ x = y ∨ σ y = x

theorem Tour.mem {S : Set (ℤ × ℤ)} {σ : Perm (ℤ × ℤ)} (h : Tour S σ) {x : ℤ × ℤ} : σ x ∈ S ↔ x ∈ S := h.cyc.apply_mem_iff

theorem Tour.inv {S : Set (ℤ × ℤ)} {σ : Perm (ℤ × ℤ)} (h : Tour S σ) : Tour S σ⁻¹ where
  cyc := h.cyc.inv
  out x hx := by rw [inv_eq_iff_eq, h.out x hx]
  step x hx := by
    have h1 : σ⁻¹ x ∈ S := by rw [← h.mem]; simpa using hx
    have := (h.step _ h1).symm; simpa using this

theorem edge_inv {σ : Perm (ℤ × ℤ)} {x y : ℤ × ℤ} : Edge σ⁻¹ x y ↔ Edge σ x y := by
  unfold Edge; rw [inv_eq_iff_eq, inv_eq_iff_eq]
  constructor <;> rintro (h | h) <;> simp [h]

/-- Going round a finite cycle from the successor of `a` one meets everything before `a`. -/
theorem reach {S : Set (ℤ × ℤ)} (hS : S.Finite) {σ ρ : Perm (ℤ × ℤ)} (hσ : σ.IsCycleOn S) {a : ℤ × ℤ} (ha : a ∈ S)
    (h : ∀ x ∈ S, x ≠ a → ρ x = σ x) {x : ℤ × ℤ} (hx : x ∈ S) : SameCycle ρ (σ a) x := by
  classical
  have hb : σ a ∈ S := hσ.apply_mem_iff.2 ha
  have hex : ∃ k : ℕ, (σ ^ k) (σ a) = x := by
    have h1 : σ.IsCycleOn (hS.toFinset : Set (ℤ × ℤ)) := by rwa [hS.coe_toFinset]
    obtain ⟨k, -, hk⟩ := h1.exists_pow_eq (hS.mem_toFinset.2 hb) (hS.mem_toFinset.2 hx)
    exact ⟨k, hk⟩
  have hk := Nat.find_spec hex
  have hmin := fun m (h : m < Nat.find hex) => Nat.find_min hex h
  have hmem : ∀ j : ℕ, (σ ^ j) (σ a) ∈ S := fun j => by
    induction j with
    | zero => simpa using hb
    | succ j ih => rw [pow_succ', Perm.mul_apply]; exact hσ.apply_mem_iff.2 ih
  have key : ∀ j ≤ Nat.find hex, SameCycle ρ (σ a) ((σ ^ j) (σ a)) := by
    intro j
    induction j with
    | zero => intro _; exact .refl _ _
    | succ j ih =>
      intro hj
      have hne : (σ ^ j) (σ a) ≠ a := by
        intro he
        have h2 : (σ ^ (j + 1)) (σ a) = σ a := by rw [pow_succ', Perm.mul_apply, he]
        refine hmin (Nat.find hex - (j + 1)) (by omega) ?_
        refine Eq.trans ?_ hk
        conv_rhs => rw [show Nat.find hex = (Nat.find hex - (j + 1)) + (j + 1) by omega, pow_add, Perm.mul_apply, h2]
      rw [pow_succ', Perm.mul_apply, ← h _ (hmem j) hne]
      exact (ih (by omega)).apply_right
  have := key _ le_rfl
  rwa [hk] at this

/-- Two cycles are joined at `a` and `d`. -/
theorem merge {S T : Set (ℤ × ℤ)} (hS : S.Finite) (hT : T.Finite) (hST : Disjoint S T) {σ τ : Perm (ℤ × ℤ)}
    (h1 : Tour S σ) (c2 : τ.IsCycleOn T) (o2 : ∀ x ∉ T, τ x = x) {d : ℤ × ℤ} (s2 : ∀ x ∈ T, x ≠ d → Knight x (τ x))
    {a : ℤ × ℤ} (ha : a ∈ S) (hd : d ∈ T) (k1 : Knight a (τ d)) (k2 : Knight d (σ a)) :
    ∃ ρ, Tour (S ∪ T) ρ ∧ (∀ x ∈ S, x ≠ a → ρ x = σ x) ∧ ∀ x ∈ T, x ≠ d → ρ x = τ x := by
  have hS' : ∀ x ∈ S, x ∉ T := fun x h h' => Set.disjoint_left.1 hST h h'
  have hT' : ∀ x ∈ T, x ∉ S := fun x h h' => Set.disjoint_left.1 hST h' h
  have mT : ∀ x ∈ T, τ x ∈ T := fun x h => c2.apply_mem_iff.2 h
  let ρ := σ * τ * swap a d
  have r1 : ∀ x ∈ S, x ≠ a → ρ x = σ x := fun x hx hne => by
    have : x ≠ d := by rintro rfl; exact hS' _ hx hd
    simp only [ρ, Perm.mul_apply, swap_apply_of_ne_of_ne hne this, o2 x (hS' x hx)]
  have r2 : ∀ x ∈ T, x ≠ d → ρ x = τ x := fun x hx hne => by
    have : x ≠ a := by rintro rfl; exact hT' _ hx ha
    simp only [ρ, Perm.mul_apply, swap_apply_of_ne_of_ne this hne, h1.out _ (hT' _ (mT x hx))]
  have r3 : ρ a = τ d := by simp only [ρ, Perm.mul_apply, swap_apply_left, h1.out _ (hT' _ (mT d hd))]
  have r4 : ρ d = σ a := by simp only [ρ, Perm.mul_apply, swap_apply_right, o2 a (hS' a ha)]
  have r5 : ∀ x ∉ S ∪ T, ρ x = x := fun x hx => by
    have hx1 : x ∉ S := fun h => hx (.inl h)
    have hx2 : x ∉ T := fun h => hx (.inr h)
    have e1 : x ≠ a := by rintro rfl; exact hx1 ha
    have e2 : x ≠ d := by rintro rfl; exact hx2 hd
    simp only [ρ, Perm.mul_apply, swap_apply_of_ne_of_ne e1 e2, o2 x hx2, h1.out x hx1]
  have mem : ∀ x ∈ S ∪ T, ρ x ∈ S ∪ T := by
    rintro x (hx | hx)
    · by_cases h : x = a
      · subst h; rw [r3]; exact .inr (mT d hd)
      · rw [r1 x hx h]; exact .inl (h1.mem.2 hx)
    · by_cases h : x = d
      · subst h; rw [r4]; exact .inl (h1.mem.2 ha)
      · rw [r2 x hx h]; exact .inr (mT x hx)
  refine ⟨ρ, ⟨⟨⟨mem, ρ.injective.injOn, ?_⟩, ?_⟩, r5, ?_⟩, r1, r2⟩
  · intro x hx
    refine ⟨ρ⁻¹ x, ?_, by simp⟩
    by_contra h
    have := r5 _ h
    rw [show ρ (ρ⁻¹ x) = x by simp] at this
    rw [← this] at h; exact h hx
  · have c1 : ∀ x ∈ S, SameCycle ρ (σ a) x := fun x hx => reach hS h1.cyc ha r1 hx
    have c3 : ∀ x ∈ T, SameCycle ρ (τ d) x := fun x hx => reach hT c2 hd r2 hx
    have c4 : SameCycle ρ (σ a) (τ d) := by rw [← r3]; exact (c1 a ha).apply_right
    have c5 : ∀ x ∈ S ∪ T, SameCycle ρ (σ a) x := by
      rintro x (hx | hx)
      · exact c1 x hx
      · exact c4.trans (c3 x hx)
    exact fun x hx y hy => (c5 x hx).symm.trans (c5 y hy)
  · rintro x (hx | hx)
    · by_cases h : x = a
      · subst h; rw [r3]; exact k1
      · rw [r1 x hx h]; exact h1.step x hx
    · by_cases h : x = d
      · subst h; rw [r4]; exact k2
      · rw [r2 x hx h]; exact s2 x hx h

theorem merge_edges {S T : Set (ℤ × ℤ)} (hS : S.Finite) (hT : T.Finite) (hST : Disjoint S T) {σ τ : Perm (ℤ × ℤ)}
    (h1 : Tour S σ) (h2 : Tour T τ) {a b c d : ℤ × ℤ} (ha : a ∈ S) (hd : d ∈ T) (e1 : Edge σ a b) (e2 : Edge τ c d)
    (k1 : Knight a c) (k2 : Knight b d) :
    ∃ ρ, Tour (S ∪ T) ρ ∧ (∀ x ∈ S, ∀ y ∈ S, Edge σ x y → ¬ (x = a ∧ y = b) → ¬ (x = b ∧ y = a) → Edge ρ x y) ∧
      ∀ x ∈ T, ∀ y ∈ T, Edge τ x y → ¬ (x = c ∧ y = d) → ¬ (x = d ∧ y = c) → Edge ρ x y := by
  obtain ⟨σ', h1', s1, s1'⟩ : ∃ σ', Tour S σ' ∧ σ' a = b ∧ ∀ x y, Edge σ x y → Edge σ' x y := by
    rcases e1 with h | h
    · exact ⟨σ, h1, h, fun _ _ h => h⟩
    · exact ⟨σ⁻¹, h1.inv, by rw [inv_eq_iff_eq, h], fun _ _ => edge_inv.2⟩
  obtain ⟨τ', h2', s2, s2'⟩ : ∃ τ', Tour T τ' ∧ τ' d = c ∧ ∀ x y, Edge τ x y → Edge τ' x y := by
    rcases e2 with h | h
    · exact ⟨τ⁻¹, h2.inv, by rw [inv_eq_iff_eq, h], fun _ _ => edge_inv.2⟩
    · exact ⟨τ, h2, h, fun _ _ h => h⟩
  obtain ⟨ρ, h, r1, r2⟩ := merge hS hT hST h1' h2'.cyc h2'.out (fun x hx _ => h2'.step x hx) ha hd (by rwa [s2])
    (by rw [s1]; exact k2.symm)
  refine ⟨ρ, h, fun x hx y hy he n1 n2 => ?_, fun x hx y hy he n1 n2 => ?_⟩
  · rcases s1' _ _ he with h | h
    · left; rw [r1 x hx, h]; rintro rfl; exact n1 ⟨rfl, h.symm.trans s1⟩
    · right; rw [r1 y hy, h]; rintro rfl; exact n2 ⟨h.symm.trans s1, rfl⟩
  · rcases s2' _ _ he with h | h
    · left; rw [r2 x hx, h]; rintro rfl; exact n2 ⟨rfl, h.symm.trans s2⟩
    · right; rw [r2 y hy, h]; rintro rfl; exact n1 ⟨h.symm.trans s2, rfl⟩

/-- Moving a tour. -/
theorem Tour.map {S T : Set (ℤ × ℤ)} {σ : Perm (ℤ × ℤ)} (h : Tour S σ) (e : Perm (ℤ × ℤ)) (hT : ∀ x, e x ∈ T ↔ x ∈ S)
    (he : ∀ x y, Knight x y → Knight (e x) (e y)) :
    ∃ τ, Tour T τ ∧ ∀ x y, Edge σ x y → Edge τ (e x) (e y) := by
  have hτ : ∀ x, (e * σ * e⁻¹) (e x) = e (σ x) := fun x => by simp
  have hT' : ∀ y ∈ T, ∃ x ∈ S, e x = y := fun y hy => ⟨e⁻¹ y, by rw [← hT]; simpa using hy, by simp⟩
  refine ⟨e * σ * e⁻¹, ⟨?_, fun y hy => ?_, fun y hy => ?_⟩, fun x y hxy => ?_⟩
  · have : T = (e : ℤ × ℤ → ℤ × ℤ) '' S := by
      ext y; constructor
      · exact fun hy => hT' y hy
      · rintro ⟨x, hx, rfl⟩; exact (hT x).2 hx
    rw [this]; exact h.cyc.conj
  · obtain ⟨x, rfl⟩ := e.surjective y
    rw [hτ, h.out x fun h => hy ((hT x).2 h)]
  · obtain ⟨x, hx, rfl⟩ := hT' y hy
    rw [hτ]; exact he _ _ (h.step x hx)
  · rcases hxy with h | h
    · left; rw [hτ, h]
    · right; rw [hτ, h]

/-- If there are only two possible neighbours `p`, `q` of `x`, the tour contains the move between `x` and `q`. -/
theorem Tour.forced {S : Set (ℤ × ℤ)} {σ : Perm (ℤ × ℤ)} (h : Tour S σ) {x p q z : ℤ × ℤ} (hx : x ∈ S)
    (hpq : ∀ y ∈ S, Knight x y → y = p ∨ y = q) (hz : z ∈ S) (h1 : z ≠ x) (h2 : z ≠ p) : Edge σ x q := by
  have a1 := hpq _ (h.mem.2 hx) (h.step x hx)
  have a2 := hpq _ (h.inv.mem.2 hx) (h.inv.step x hx)
  rcases a1 with a1 | a1
  · rcases a2 with a2 | a2
    · exfalso
      rw [inv_eq_iff_eq] at a2
      obtain ⟨k, hk⟩ := h.cyc.2 hx hz
      have : ∀ k : ℕ, (σ ^ k) x = x ∨ (σ ^ k) x = p := by
        intro k
        induction k with
        | zero => left; rfl
        | succ k ih =>
          rw [pow_succ', Perm.mul_apply]
          rcases ih with ih | ih
          · right; rw [ih, a1]
          · left; rw [ih, ← a2]
      have hsq : (σ ^ (2 : ℤ)) x = x := by rw [zpow_ofNat, pow_two, Perm.mul_apply, a1, ← a2]
      rcases Int.even_or_odd' k with ⟨m, rfl | rfl⟩
      · rw [zpow_mul, zpow_apply_eq_self_of_apply_eq_self hsq] at hk; exact h1 hk.symm
      · rw [add_comm, zpow_add, zpow_one, Perm.mul_apply, zpow_mul, zpow_apply_eq_self_of_apply_eq_self hsq, a1] at hk
        exact h2 hk.symm
    · right; rw [inv_eq_iff_eq] at a2; exact a2.symm
  · left; exact a1

/-! ### Tours given by lists -/

/-- The squares of the `m × n` board. -/
def board (m n : ℕ) : Set (ℤ × ℤ) := {x | 0 ≤ x.1 ∧ x.1 < m ∧ 0 ≤ x.2 ∧ x.2 < n}

theorem board_finite (m n : ℕ) : (board m n).Finite := by
  refine ((Set.finite_Icc (0 : ℤ) m).prod (Set.finite_Icc (0 : ℤ) n)).subset fun x hx => ?_
  obtain ⟨h1, h2, h3, h4⟩ := hx
  exact ⟨⟨h1, h2.le⟩, ⟨h3, h4.le⟩⟩

/-- The list consists of the squares of the board, and its consecutive squares (and, if `closed`, the last and the first)
are joined by knight's moves. -/
def Check (m n : ℕ) (closed : Bool) (L : List (ℤ × ℤ)) : Prop :=
  L.Nodup ∧ (∀ x ∈ L, 0 ≤ x.1 ∧ x.1 < m ∧ 0 ≤ x.2 ∧ x.2 < n) ∧ (∀ i ∈ List.range m, ∀ j ∈ List.range n, ((i : ℤ), (j : ℤ)) ∈ L) ∧
    ∀ i < L.length, (closed = true ∨ i + 1 < L.length) → Knight (L.getD i 0) (L.getD ((i + 1) % L.length) 0)

instance (m n : ℕ) (c : Bool) (L : List (ℤ × ℤ)) : Decidable (Check m n c L) := by unfold Check; infer_instance

theorem Check.perm {m n : ℕ} {c : Bool} {L : List (ℤ × ℤ)} (h : Check m n c L) :
    L.formPerm.IsCycleOn (board m n) ∧ (∀ x ∉ board m n, L.formPerm x = x) ∧
      ∀ i < L.length, L.formPerm (L.getD i 0) = L.getD ((i + 1) % L.length) 0 := by
  obtain ⟨h1, h2, h3, -⟩ := h
  have hmem : ∀ x, x ∈ L ↔ x ∈ board m n := by
    intro x
    refine ⟨h2 x, fun ⟨a1, a2, a3, a4⟩ => ?_⟩
    have := h3 x.1.toNat (List.mem_range.2 (by omega)) x.2.toNat (List.mem_range.2 (by omega))
    rwa [Int.toNat_of_nonneg a1, Int.toNat_of_nonneg a3] at this
  refine ⟨?_, fun x hx => List.formPerm_apply_of_notMem fun h => hx ((hmem x).1 h), fun i hi => ?_⟩
  · have : board m n = {x | x ∈ L} := by ext x; exact (hmem x).symm
    rw [this]; exact h1.isCycleOn_formPerm
  · have hi' : (i + 1) % L.length < L.length := Nat.mod_lt _ (by omega)
    rw [List.getD_eq_getElem _ _ hi, List.getD_eq_getElem _ _ hi', List.formPerm_apply_getElem _ h1]

theorem Check.tour {m n : ℕ} {L : List (ℤ × ℤ)} (h : Check m n true L) : Tour (board m n) L.formPerm := by
  obtain ⟨h1, h2, h3⟩ := h.perm
  refine ⟨h1, h2, fun x hx => ?_⟩
  have hx' : x ∈ L := by
    obtain ⟨a1, a2, a3, a4⟩ := hx
    have := h.2.2.1 x.1.toNat (List.mem_range.2 (by omega)) x.2.toNat (List.mem_range.2 (by omega))
    rwa [Int.toNat_of_nonneg a1, Int.toNat_of_nonneg a3] at this
  obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem hx'
  have := h.2.2.2 i hi (.inl rfl)
  rwa [← h3 i hi, List.getD_eq_getElem _ _ hi] at this

/-- The squares `x` and `y` are neighbours in the closed list. -/
def ListEdge (L : List (ℤ × ℤ)) (x y : ℤ × ℤ) : Prop :=
  ∃ i < L.length, (L.getD i 0 = x ∧ L.getD ((i + 1) % L.length) 0 = y) ∨ (L.getD i 0 = y ∧ L.getD ((i + 1) % L.length) 0 = x)

instance (L : List (ℤ × ℤ)) (x y : ℤ × ℤ) : Decidable (ListEdge L x y) := by unfold ListEdge; infer_instance

theorem Check.edge {m n : ℕ} {c : Bool} {L : List (ℤ × ℤ)} (h : Check m n c L) {x y : ℤ × ℤ} (he : ListEdge L x y) :
    Edge L.formPerm x y := by
  obtain ⟨i, hi, ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩⟩ := he
  · exact .inl (h.perm.2.2 i hi)
  · exact .inr (h.perm.2.2 i hi)

/-! ### Joining boards -/

/-- There is a tour with one special move at the right side and one at the lower side of the board. -/
def Good (m n : ℕ) : Prop :=
  ∃ σ, Tour (board m n) σ ∧ Edge σ (1, n - 2) (3, n - 1) ∧ Edge σ (m - 2, 1) (m - 1, 3)

theorem knight_shift (c x y : ℤ × ℤ) (h : Knight x y) : Knight (Equiv.addRight c x) (Equiv.addRight c y) := by
  unfold Knight at h ⊢; simpa using h

theorem knight_swap (x y : ℤ × ℤ) (h : Knight x y) : Knight (Equiv.prodComm ℤ ℤ x) (Equiv.prodComm ℤ ℤ y) := by
  unfold Knight at h ⊢; simp only [prodComm_apply, Prod.fst_swap, Prod.snd_swap]; tauto

theorem Good.transpose {m n : ℕ} (h : Good m n) : Good n m := by
  obtain ⟨σ, h1, h2, h3⟩ := h
  obtain ⟨τ, t1, t2⟩ := h1.map (T := board n m) (Equiv.prodComm ℤ ℤ) (fun x => by simp [board]; tauto) knight_swap
  refine ⟨τ, t1, ?_, ?_⟩
  · have := t2 _ _ h3; simpa using this
  · have := t2 _ _ h2; simpa using this

theorem Good.glue {m n₁ n₂ : ℕ} (hm : 5 ≤ m) (hn₁ : 5 ≤ n₁) (hn₂ : 5 ≤ n₂) (h₁ : Good m n₁) (h₂ : Good m n₂) :
    Good m (n₁ + n₂) := by
  obtain ⟨σ, a1, a2, a3⟩ := h₁
  obtain ⟨τ₀, b1, b2, b3⟩ := h₂
  have b4 : Edge τ₀ (0, 0) (2, 1) := by
    refine b1.forced (p := (1, 2)) (z := (0, 1)) ⟨by simp, by simp; omega, by simp, by simp; omega⟩ ?_
      ⟨by simp, by simp; omega, by simp, by simp; omega⟩ (by simp) (by simp)
    rintro ⟨x, y⟩ ⟨h1, -, h2, -⟩ h
    simp only [Knight, zero_sub, abs_neg] at h h1 h2
    rw [abs_of_nonneg h1, abs_of_nonneg h2] at h
    rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp
  let T : Set (ℤ × ℤ) := {x | 0 ≤ x.1 ∧ x.1 < m ∧ n₁ ≤ x.2 ∧ x.2 < n₁ + n₂}
  obtain ⟨τ, t1, t2⟩ := b1.map (T := T) (Equiv.addRight ((0 : ℤ), (n₁ : ℤ))) (fun x => by simp [T, board]; omega)
    (knight_shift _)
  have hU : board m (n₁ + n₂) = board m n₁ ∪ T := by
    ext x; simp only [board, T, Set.mem_setOf_eq, Set.mem_union]; push_cast; omega
  have hT : T.Finite := (board_finite m (n₁ + n₂)).subset (by rw [hU]; exact Set.subset_union_right)
  have hd : Disjoint (board m n₁) T := Set.disjoint_left.2 fun x h h' => by
    simp only [board, T, Set.mem_setOf_eq] at h h'; omega
  have c1 := t2 _ _ b4
  have c2 := t2 _ _ b2
  simp only [Equiv.coe_addRight, Prod.mk_add_mk, add_zero, zero_add] at c1 c2
  obtain ⟨ρ, r1, r2, r3⟩ := merge_edges (board_finite m n₁) hT hd a1 t1 (a := (1, n₁ - 2)) (b := (3, n₁ - 1))
    (c := (0, n₁)) (d := (2, 1 + n₁)) ⟨by simp, by simp; omega, by simp; omega, by simp⟩
    ⟨by simp, by simp; omega, by simp, by simp; omega⟩ a2 c1 (by left; simp) (by
      left; constructor
      · norm_num
      · simp only; rw [show (n₁ : ℤ) - 1 - (1 + n₁) = -2 by ring]; rfl)
  refine ⟨ρ, by rw [hU]; exact r1, ?_, ?_⟩
  · have := r3 _ ⟨by simp, by simp; omega, by simp; omega, by simp; omega⟩ _
      ⟨by simp, by simp; omega, by simp; omega, by simp; omega⟩ c2 (by simp) (by simp)
    push_cast
    rw [show (n₁ : ℤ) + n₂ - 2 = n₂ - 2 + n₁ by ring, show (n₁ : ℤ) + n₂ - 1 = n₂ - 1 + n₁ by ring]; exact this
  · refine r2 _ ⟨by simp; omega, by simp, by simp, by simp; omega⟩ _ ⟨by simp; omega, by simp, by simp, by simp; omega⟩ a3 ?_ ?_
    · rintro ⟨h, -⟩; rw [Prod.mk.injEq] at h; omega
    · rintro ⟨h, h'⟩; rw [Prod.mk.injEq] at h h'; omega

/-- An open tour of the 3 × 4 board. -/
def strip : List (ℤ × ℤ) :=
  [(1, 0), (0, 2), (2, 3), (1, 1), (0, 3), (2, 2), (0, 1), (1, 3), (2, 1), (0, 0), (1, 2), (2, 0)]

theorem extend_three {n : ℕ} (hn : 3 ≤ n) (h : ∃ σ, Tour (board 3 n) σ) : ∃ σ, Tour (board 3 (n + 4)) σ := by
  obtain ⟨σ₀, a0⟩ := h
  have hc : Check 3 4 false strip := by decide +kernel
  obtain ⟨b1, b2, b3⟩ := hc.perm
  let τ₀ := strip.formPerm
  let e : Perm (ℤ × ℤ) := Equiv.addRight ((0 : ℤ), (n : ℤ))
  let T : Set (ℤ × ℤ) := {x | 0 ≤ x.1 ∧ x.1 < 3 ∧ n ≤ x.2 ∧ x.2 < n + 4}
  have hTe : T = (e : ℤ × ℤ → ℤ × ℤ) '' board 3 4 := by
    ext x; constructor
    · rintro ⟨h1, h2, h3, h4⟩
      exact ⟨(x.1, x.2 - n), ⟨h1, h2, by simpa using h3, by simp; omega⟩, by simp [e]⟩
    · rintro ⟨x, ⟨h1, h2, h3, h4⟩, rfl⟩
      simp only [e, Equiv.coe_addRight, T, Set.mem_setOf_eq, Prod.fst_add, Prod.snd_add]
      push_cast at h2 h4; omega
  have hτ : ∀ x, (e * τ₀ * e⁻¹) (e x) = e (τ₀ x) := fun x => by simp
  have hU : board 3 (n + 4) = board 3 n ∪ T := by
    ext x; simp only [board, T, Set.mem_setOf_eq, Set.mem_union]; push_cast; omega
  have hT : T.Finite := (board_finite 3 (n + 4)).subset (by rw [hU]; exact Set.subset_union_right)
  have hd : Disjoint (board 3 n) T := Set.disjoint_left.2 fun x h h' => by
    simp only [board, T, Set.mem_setOf_eq] at h h'; omega
  have a1 : Edge σ₀ (0, n - 1) (2, n - 2) := by
    refine a0.forced (p := (1, n - 3)) (z := (0, 0)) ⟨by simp, by simp, by simp; omega, by simp⟩ ?_
      ⟨by simp, by simp, by simp, by simp; omega⟩ (by simp; omega) (by simp)
    rintro ⟨x, y⟩ ⟨h1, -, -, h2⟩ h
    simp only [Knight, zero_sub, abs_neg] at h h1 h2
    rw [abs_of_nonneg h1, abs_of_nonneg (by omega)] at h
    simp only [Prod.mk.injEq]; omega
  obtain ⟨σ, a2, a3⟩ : ∃ σ, Tour (board 3 n) σ ∧ σ (2, (n : ℤ) - 2) = (0, (n : ℤ) - 1) := by
    rcases a1 with h | h
    · exact ⟨σ₀⁻¹, a0.inv, inv_eq_iff_eq.2 h.symm⟩
    · exact ⟨σ₀, a0, h⟩
  have hlast : τ₀ (2, 0) = (1, 0) := b3 11 (by decide)
  have hcol : ((2 : ℤ), (n : ℤ)) = e (2, 0) := by simp [e]
  have htd : (e * τ₀ * e⁻¹) (2, (n : ℤ)) = (1, (n : ℤ)) := by rw [hcol, hτ, hlast]; simp [e]
  obtain ⟨ρ, hρ, -⟩ := merge (board_finite 3 n) hT hd a2 (τ := e * τ₀ * e⁻¹) (by rw [hTe]; exact b1.conj) (fun x hx => by
      obtain ⟨x, rfl⟩ := e.surjective x
      rw [hτ, b2 x fun h => hx (by rw [hTe]; exact ⟨x, h, rfl⟩)]) (d := (2, n)) (fun x hx hne => by
      rw [hTe] at hx
      obtain ⟨x, hx, rfl⟩ := hx
      rw [hτ]
      refine knight_shift _ _ _ ?_
      have hx' : x ∈ strip := by
        obtain ⟨a1, a2, a3, a4⟩ := hx
        have := hc.2.2.1 x.1.toNat (List.mem_range.2 (by omega)) x.2.toNat (List.mem_range.2 (by omega))
        rwa [Int.toNat_of_nonneg a1, Int.toNat_of_nonneg a3] at this
      obtain ⟨i, hi, rfl⟩ := List.getElem_of_mem hx'
      have hi11 : i ≠ 11 := by rintro rfl; exact hne hcol.symm
      have hlen : strip.length = 12 := rfl
      have := hc.2.2.2 i hi (.inr (by omega))
      rwa [← b3 i hi, List.getD_eq_getElem _ _ hi] at this) (a := (2, n - 2)) ⟨by simp, by simp, by simp; omega, by simp⟩
    ⟨by simp, by simp, by simp, by simp⟩ (by rw [htd]; left; simp) (by rw [a3]; right; simp)
  exact ⟨ρ, by rw [hU]; exact hρ⟩

/-! ### Explicit tours -/

/-- A closed knight's tour of the 5 × 6 board. -/
def tour_5_6 : List (ℤ × ℤ) :=
  [(3, 4), (1, 5), (0, 3), (1, 1), (3, 2), (4, 0), (2, 1), (0, 0), (1, 2), (0, 4), (2, 5), (4, 4), (2, 3), (0, 2),
   (1, 0), (3, 1), (4, 3), (3, 5), (1, 4), (3, 3), (4, 5), (2, 4), (0, 5), (1, 3), (0, 1), (2, 0), (4, 1), (2, 2),
   (3, 0), (4, 2)]

/-- A closed knight's tour of the 5 × 8 board. -/
def tour_5_8 : List (ℤ × ℤ) :=
  [(2, 2), (0, 3), (1, 1), (3, 0), (4, 2), (3, 4), (4, 6), (2, 7), (0, 6), (2, 5), (1, 7), (3, 6), (4, 4), (3, 2),
   (4, 0), (2, 1), (0, 0), (1, 2), (2, 0), (4, 1), (3, 3), (1, 4), (0, 2), (1, 0), (3, 1), (4, 3), (3, 5), (4, 7),
   (2, 6), (0, 7), (1, 5), (2, 3), (0, 4), (1, 6), (3, 7), (4, 5), (2, 4), (0, 5), (1, 3), (0, 1)]

/-- A closed knight's tour of the 5 × 10 board. -/
def tour_5_10 : List (ℤ × ℤ) :=
  [(3, 3), (4, 1), (2, 2), (1, 0), (3, 1), (4, 3), (3, 5), (4, 7), (3, 9), (1, 8), (0, 6), (1, 4), (0, 2), (2, 3),
   (0, 4), (1, 2), (0, 0), (2, 1), (4, 0), (3, 2), (2, 0), (0, 1), (1, 3), (2, 5), (4, 4), (3, 6), (4, 8), (2, 9),
   (0, 8), (2, 7), (4, 6), (3, 8), (1, 9), (0, 7), (1, 5), (3, 4), (4, 2), (3, 0), (1, 1), (0, 3), (2, 4), (1, 6),
   (3, 7), (4, 9), (2, 8), (0, 9), (1, 7), (0, 5), (2, 6), (4, 5)]

/-- A closed knight's tour of the 6 × 6 board. -/
def tour_6_6 : List (ℤ × ℤ) :=
  [(3, 2), (2, 0), (0, 1), (1, 3), (0, 5), (2, 4), (4, 5), (5, 3), (4, 1), (3, 3), (5, 4), (3, 5), (1, 4), (0, 2),
   (1, 0), (2, 2), (0, 3), (1, 5), (3, 4), (5, 5), (4, 3), (5, 1), (3, 0), (4, 2), (5, 0), (3, 1), (5, 2), (4, 0),
   (2, 1), (0, 0), (1, 2), (0, 4), (2, 5), (4, 4), (2, 3), (1, 1)]

/-- A closed knight's tour of the 6 × 8 board. -/
def tour_6_8 : List (ℤ × ℤ) :=
  [(4, 4), (5, 6), (3, 5), (4, 7), (5, 5), (3, 6), (5, 7), (4, 5), (3, 7), (1, 6), (2, 4), (0, 3), (1, 1), (3, 0),
   (5, 1), (4, 3), (2, 2), (0, 1), (2, 0), (4, 1), (5, 3), (3, 4), (2, 6), (0, 7), (1, 5), (2, 7), (4, 6), (5, 4),
   (4, 2), (5, 0), (3, 1), (1, 0), (0, 2), (2, 3), (0, 4), (1, 2), (0, 0), (2, 1), (4, 0), (3, 2), (1, 3), (0, 5),
   (1, 7), (2, 5), (0, 6), (1, 4), (3, 3), (5, 2)]

/-- A closed knight's tour of the 6 × 10 board. -/
def tour_6_10 : List (ℤ × ℤ) :=
  [(3, 2), (1, 3), (0, 1), (2, 0), (4, 1), (5, 3), (4, 5), (5, 7), (3, 8), (5, 9), (4, 7), (5, 5), (4, 3), (5, 1),
   (3, 0), (1, 1), (0, 3), (2, 2), (1, 0), (0, 2), (1, 4), (0, 6), (1, 8), (3, 9), (5, 8), (4, 6), (5, 4), (3, 5),
   (1, 6), (2, 4), (0, 5), (2, 6), (3, 4), (4, 2), (5, 0), (3, 1), (5, 2), (4, 0), (2, 1), (0, 0), (1, 2), (3, 3),
   (2, 5), (0, 4), (2, 3), (1, 5), (0, 7), (1, 9), (2, 7), (0, 8), (2, 9), (4, 8), (3, 6), (1, 7), (0, 9), (2, 8),
   (4, 9), (3, 7), (5, 6), (4, 4)]

/-- A closed knight's tour of the 7 × 6 board. -/
def tour_7_6 : List (ℤ × ℤ) :=
  [(3, 1), (5, 0), (4, 2), (6, 1), (4, 0), (2, 1), (0, 0), (1, 2), (0, 4), (2, 5), (1, 3), (0, 5), (2, 4), (0, 3),
   (1, 5), (3, 4), (5, 5), (6, 3), (5, 1), (4, 3), (6, 2), (5, 4), (3, 3), (4, 5), (6, 4), (5, 2), (6, 0), (4, 1),
   (5, 3), (6, 5), (4, 4), (3, 2), (2, 0), (0, 1), (2, 2), (3, 0), (1, 1), (2, 3), (3, 5), (1, 4), (0, 2), (1, 0)]

/-- A closed knight's tour of the 7 × 8 board. -/
def tour_7_8 : List (ℤ × ℤ) :=
  [(4, 0), (3, 2), (5, 1), (6, 3), (4, 2), (5, 4), (3, 5), (2, 7), (0, 6), (1, 4), (3, 3), (2, 5), (1, 7), (3, 6),
   (5, 7), (4, 5), (6, 6), (4, 7), (5, 5), (6, 7), (4, 6), (3, 4), (2, 6), (0, 7), (1, 5), (2, 3), (1, 1), (3, 0),
   (2, 2), (0, 3), (2, 4), (0, 5), (1, 3), (0, 1), (2, 0), (4, 1), (6, 0), (5, 2), (6, 4), (4, 3), (6, 2), (5, 0),
   (3, 1), (1, 0), (0, 2), (2, 1), (0, 0), (1, 2), (0, 4), (1, 6), (3, 7), (5, 6), (4, 4), (6, 5), (5, 3), (6, 1)]

/-- A closed knight's tour of the 7 × 10 board. -/
def tour_7_10 : List (ℤ × ℤ) :=
  [(3, 1), (5, 0), (4, 2), (6, 1), (4, 0), (2, 1), (0, 0), (1, 2), (0, 4), (1, 6), (0, 8), (2, 9), (4, 8), (6, 9),
   (5, 7), (4, 9), (6, 8), (5, 6), (6, 4), (5, 2), (6, 0), (4, 1), (6, 2), (5, 4), (6, 6), (5, 8), (3, 9), (1, 8),
   (3, 7), (4, 5), (3, 3), (2, 5), (0, 6), (1, 4), (0, 2), (1, 0), (2, 2), (3, 0), (1, 1), (0, 3), (2, 4), (4, 3),
   (5, 1), (6, 3), (4, 4), (6, 5), (5, 3), (3, 2), (2, 0), (0, 1), (1, 3), (0, 5), (1, 7), (0, 9), (2, 8), (0, 7),
   (2, 6), (3, 8), (1, 9), (2, 7), (4, 6), (3, 4), (1, 5), (3, 6), (5, 5), (6, 7), (5, 9), (4, 7), (3, 5), (2, 3)]

/-- A closed knight's tour of the 8 × 6 board. -/
def tour_8_6 : List (ℤ × ℤ) :=
  [(5, 3), (3, 4), (1, 5), (0, 3), (1, 1), (3, 0), (5, 1), (7, 0), (6, 2), (7, 4), (5, 5), (6, 3), (7, 5), (5, 4),
   (7, 3), (6, 1), (4, 2), (5, 0), (7, 1), (5, 2), (4, 0), (3, 2), (2, 4), (0, 5), (1, 3), (0, 1), (2, 0), (4, 1),
   (6, 0), (7, 2), (6, 4), (4, 5), (3, 3), (2, 5), (0, 4), (1, 2), (0, 0), (2, 1), (0, 2), (1, 0), (2, 2), (1, 4),
   (3, 5), (4, 3), (3, 1), (2, 3), (4, 4), (6, 5)]

/-- A closed knight's tour of the 8 × 8 board. -/
def tour_8_8 : List (ℤ × ℤ) :=
  [(4, 0), (5, 2), (6, 0), (7, 2), (5, 3), (3, 4), (1, 5), (0, 7), (2, 6), (4, 7), (3, 5), (1, 4), (0, 6), (2, 7),
   (4, 6), (6, 7), (7, 5), (5, 4), (3, 3), (4, 1), (2, 0), (0, 1), (1, 3), (3, 2), (4, 4), (2, 5), (1, 7), (0, 5),
   (2, 4), (3, 6), (5, 7), (4, 5), (6, 6), (7, 4), (6, 2), (7, 0), (5, 1), (4, 3), (6, 4), (7, 6), (5, 5), (6, 3),
   (7, 1), (5, 0), (4, 2), (3, 0), (2, 2), (0, 3), (1, 1), (2, 3), (3, 1), (1, 0), (0, 2), (2, 1), (0, 0), (1, 2),
   (0, 4), (1, 6), (3, 7), (5, 6), (7, 7), (6, 5), (7, 3), (6, 1)]

/-- A closed knight's tour of the 8 × 10 board. -/
def tour_8_10 : List (ℤ × ℤ) :=
  [(5, 9), (3, 8), (1, 9), (0, 7), (2, 8), (0, 9), (1, 7), (0, 5), (2, 6), (1, 8), (3, 9), (4, 7), (3, 5), (1, 4),
   (3, 3), (4, 1), (5, 3), (6, 5), (4, 6), (2, 7), (0, 6), (2, 5), (0, 4), (1, 6), (0, 8), (2, 9), (3, 7), (4, 9),
   (6, 8), (7, 6), (5, 5), (7, 4), (6, 6), (4, 5), (6, 4), (7, 2), (6, 0), (5, 2), (7, 1), (5, 0), (3, 1), (4, 3),
   (6, 2), (7, 0), (5, 1), (3, 0), (1, 1), (3, 2), (2, 4), (0, 3), (2, 2), (1, 0), (0, 2), (2, 3), (1, 5), (3, 6),
   (4, 4), (6, 3), (4, 2), (3, 4), (1, 3), (0, 1), (2, 0), (1, 2), (0, 0), (2, 1), (4, 0), (6, 1), (7, 3), (5, 4),
   (7, 5), (6, 7), (7, 9), (5, 8), (7, 7), (5, 6), (4, 8), (6, 9), (5, 7), (7, 8)]

/-- A closed knight's tour of the 9 × 6 board. -/
def tour_9_6 : List (ℤ × ℤ) :=
  [(4, 0), (5, 2), (4, 4), (6, 5), (8, 4), (6, 3), (7, 5), (8, 3), (7, 1), (5, 0), (4, 2), (3, 0), (1, 1), (0, 3),
   (1, 5), (3, 4), (5, 5), (4, 3), (2, 2), (1, 0), (0, 2), (1, 4), (3, 5), (5, 4), (6, 2), (7, 0), (5, 1), (3, 2),
   (5, 3), (7, 4), (8, 2), (6, 1), (8, 0), (7, 2), (6, 4), (8, 5), (7, 3), (8, 1), (6, 0), (4, 1), (2, 0), (0, 1),
   (1, 3), (0, 5), (2, 4), (4, 5), (3, 3), (2, 5), (0, 4), (2, 3), (3, 1), (1, 2), (0, 0), (2, 1)]

/-- A closed knight's tour of the 9 × 8 board. -/
def tour_9_8 : List (ℤ × ℤ) :=
  [(8, 5), (7, 7), (5, 6), (3, 7), (1, 6), (0, 4), (2, 5), (0, 6), (2, 7), (4, 6), (6, 7), (8, 6), (6, 5), (5, 7),
   (7, 6), (6, 4), (8, 3), (7, 1), (5, 0), (6, 2), (4, 3), (2, 4), (0, 3), (1, 1), (3, 0), (2, 2), (0, 1), (2, 0),
   (4, 1), (6, 0), (8, 1), (7, 3), (6, 1), (8, 0), (7, 2), (8, 4), (6, 3), (8, 2), (7, 0), (5, 1), (3, 2), (1, 3),
   (3, 4), (4, 2), (2, 3), (1, 5), (0, 7), (2, 6), (0, 5), (1, 7), (3, 6), (4, 4), (5, 2), (4, 0), (2, 1), (0, 0),
   (1, 2), (3, 1), (1, 0), (0, 2), (1, 4), (3, 5), (4, 7), (5, 5), (7, 4), (5, 3), (4, 5), (3, 3), (5, 4), (7, 5),
   (8, 7), (6, 6)]

/-- A closed knight's tour of the 9 × 10 board. -/
def tour_9_10 : List (ℤ × ℤ) :=
  [(5, 7), (3, 6), (1, 7), (0, 9), (2, 8), (4, 9), (6, 8), (8, 9), (7, 7), (6, 9), (8, 8), (7, 6), (8, 4), (6, 5),
   (8, 6), (7, 4), (5, 5), (6, 3), (8, 2), (7, 0), (6, 2), (4, 3), (6, 4), (8, 5), (7, 3), (8, 1), (6, 0), (4, 1),
   (2, 0), (0, 1), (1, 3), (0, 5), (2, 4), (1, 6), (0, 8), (2, 9), (4, 8), (6, 7), (7, 9), (8, 7), (7, 5), (8, 3),
   (7, 1), (5, 0), (3, 1), (1, 0), (0, 2), (2, 1), (0, 0), (1, 2), (0, 4), (2, 3), (1, 1), (0, 3), (2, 2), (3, 0),
   (4, 2), (5, 4), (3, 3), (1, 4), (0, 6), (2, 5), (4, 6), (3, 4), (5, 3), (3, 2), (5, 1), (7, 2), (8, 0), (6, 1),
   (4, 0), (5, 2), (4, 4), (5, 6), (3, 5), (4, 7), (6, 6), (5, 8), (3, 9), (1, 8), (3, 7), (4, 5), (2, 6), (0, 7),
   (1, 5), (2, 7), (1, 9), (3, 8), (5, 9), (7, 8)]

/-- A closed knight's tour of the 3 × 10 board. -/
def tour_3_10 : List (ℤ × ℤ) :=
  [(2, 4), (0, 3), (1, 1), (2, 3), (1, 5), (0, 7), (1, 9), (2, 7), (0, 8), (2, 9), (1, 7), (0, 9), (2, 8), (1, 6),
   (0, 4), (2, 5), (1, 3), (2, 1), (0, 0), (1, 2), (2, 0), (0, 1), (2, 2), (1, 0), (0, 2), (1, 4), (0, 6), (1, 8),
   (2, 6), (0, 5)]

/-- A closed knight's tour of the 3 × 12 board. -/
def tour_3_12 : List (ℤ × ℤ) :=
  [(2, 7), (0, 8), (1, 10), (2, 8), (1, 6), (2, 4), (0, 3), (1, 1), (2, 3), (0, 4), (2, 5), (1, 7), (0, 9), (1, 11),
   (2, 9), (0, 10), (2, 11), (1, 9), (0, 11), (2, 10), (1, 8), (0, 6), (1, 4), (2, 2), (1, 0), (0, 2), (2, 1), (0,
   0), (1, 2), (2, 0), (0, 1), (1, 3), (0, 5), (2, 6), (0, 7), (1, 5)]

/-- The squares that a knight can reach from the square `6 i + j` of the 3 × 6 board. -/
def table_6 : List (List ℕ) :=
  [[8, 13], [9, 14, 12], [10, 15, 6, 13], [11, 16, 7, 14], [17, 8, 15], [9, 16], [14, 2], [15, 3], [16, 4, 12, 0],
   [17, 5, 13, 1], [14, 2], [15, 3], [8, 1], [9, 2, 0], [10, 3, 6, 1], [11, 4, 7, 2], [5, 8, 3], [9, 4]]

/-- The squares that a knight can reach from the square `8 i + j` of the 3 × 8 board. -/
def table_8 : List (List ℕ) :=
  [[10, 17], [11, 18, 16], [12, 19, 8, 17], [13, 20, 9, 18], [14, 21, 10, 19], [15, 22, 11, 20], [23, 12, 21], [13,
   22], [18, 2], [19, 3], [20, 4, 16, 0], [21, 5, 17, 1], [22, 6, 18, 2], [23, 7, 19, 3], [20, 4], [21, 5], [10, 1],
   [11, 2, 0], [12, 3, 8, 1], [13, 4, 9, 2], [14, 5, 10, 3], [15, 6, 11, 4], [7, 12, 5], [13, 6]]

theorem Check.good {m n : ℕ} {L : List (ℤ × ℤ)} (h : Check m n true L) (h1 : ListEdge L (1, n - 2) (3, n - 1))
    (h2 : ListEdge L (m - 2, 1) (m - 1, 3)) : Good m n := ⟨_, h.tour, h.edge h1, h.edge h2⟩

theorem good_5_6 : Good 5 6 := Check.good (L := tour_5_6) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_5_8 : Good 5 8 := Check.good (L := tour_5_8) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_5_10 : Good 5 10 := Check.good (L := tour_5_10) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_6_6 : Good 6 6 := Check.good (L := tour_6_6) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_6_8 : Good 6 8 := Check.good (L := tour_6_8) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_6_10 : Good 6 10 := Check.good (L := tour_6_10) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_7_6 : Good 7 6 := Check.good (L := tour_7_6) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_7_8 : Good 7 8 := Check.good (L := tour_7_8) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_7_10 : Good 7 10 := Check.good (L := tour_7_10) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_8_6 : Good 8 6 := Check.good (L := tour_8_6) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_8_8 : Good 8 8 := Check.good (L := tour_8_8) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_8_10 : Good 8 10 := Check.good (L := tour_8_10) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_9_6 : Good 9 6 := Check.good (L := tour_9_6) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_9_8 : Good 9 8 := Check.good (L := tour_9_8) (by decide +kernel) (by decide +kernel) (by decide +kernel)
theorem good_9_10 : Good 9 10 := Check.good (L := tour_9_10) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem good_base {m n : ℕ} (hm : 5 ≤ m) (hm' : m ≤ 9) (hn : n = 6 ∨ n = 8 ∨ n = 10) : Good m n := by
  interval_cases m <;> rcases hn with rfl | rfl | rfl
  exacts [good_5_6, good_5_8, good_5_10, good_6_6, good_6_8, good_6_10, good_7_6, good_7_8, good_7_10, good_8_6, good_8_8,
    good_8_10, good_9_6, good_9_8, good_9_10]

theorem good_of_small {m : ℕ} (hm : 5 ≤ m) (hm' : m ≤ 9) (k : ℕ) : Good m (2 * k + 6) := by
  induction k using Nat.strong_induction_on with
  | _ k ih =>
    rcases lt_or_ge k 3 with h | h
    · exact good_base hm hm' (by omega)
    · obtain ⟨j, rfl⟩ : ∃ j, k = j + 3 := ⟨k - 3, by omega⟩
      have := (ih j (by omega)).glue hm (by omega) (by omega) (good_base hm hm' (n := 6) (by omega))
      rwa [show 2 * (j + 3) + 6 = 2 * j + 6 + 6 by ring]

theorem good_of_even {m : ℕ} (hm : 5 ≤ m) (k : ℕ) : Good m (2 * k + 6) := by
  induction m using Nat.strong_induction_on with
  | _ m ih =>
    rcases Nat.lt_or_ge 9 m with h | h
    · obtain ⟨j, rfl⟩ : ∃ j, m = j + 5 := ⟨m - 5, by omega⟩
      exact ((ih j (by omega) (by omega)).transpose.glue (by omega) (by omega) le_rfl
        (good_of_small le_rfl (by norm_num) k).transpose).transpose
    · exact good_of_small hm h k

theorem three_tour (k : ℕ) : ∃ σ, Tour (board 3 (2 * k + 10)) σ := by
  induction k using Nat.strong_induction_on with
  | _ k ih =>
    match k with
    | 0 => exact ⟨_, Check.tour (L := tour_3_10) (by decide +kernel)⟩
    | 1 => exact ⟨_, Check.tour (L := tour_3_12) (by decide +kernel)⟩
    | j + 2 => exact extend_three (by omega) (ih j (by omega))

/-! ### From sets of squares to boards -/

theorem Tour.closed {m n : ℕ} {σ : Perm (ℤ × ℤ)} (h : Tour (board m n) σ) :
    ∃ τ : Perm (Fin m × Fin n), IsClosedTour τ := by
  have hpos : ∀ x : Fin m × Fin n, pos x ∈ board m n := fun x => by
    have := x.1.2; have := x.2.2; simp only [board, pos, Set.mem_setOf_eq]; omega
  have hinj : Function.Injective (pos : Fin m × Fin n → ℤ × ℤ) := fun x y hxy => by
    simp only [pos, Prod.mk.injEq, Nat.cast_inj] at hxy
    exact Prod.ext (Fin.ext hxy.1) (Fin.ext hxy.2)
  have hsurj : ∀ y ∈ board m n, ∃ x : Fin m × Fin n, pos x = y := by
    rintro ⟨a, b⟩ ⟨h1, h2, h3, h4⟩
    simp only at h1 h2 h3 h4
    refine ⟨(⟨a.toNat, by omega⟩, ⟨b.toNat, by omega⟩), ?_⟩
    simp only [pos, Prod.mk.injEq]; omega
  choose g hg using fun x : Fin m × Fin n => hsurj _ (h.mem.2 (hpos x))
  have hgi : Function.Injective g := fun x y hxy => by
    have := (hg x).symm.trans ((congrArg pos hxy).trans (hg y))
    exact hinj (σ.injective this)
  let τ : Perm (Fin m × Fin n) := Equiv.ofBijective g (Finite.injective_iff_bijective.1 hgi)
  have hτ : ∀ x, pos (τ x) = σ (pos x) := hg
  have hpow : ∀ (k : ℕ) x, pos ((τ ^ k) x) = (σ ^ k) (pos x) := by
    intro k x
    induction k with
    | zero => rfl
    | succ k ih => rw [pow_succ', pow_succ', Perm.mul_apply, Perm.mul_apply, hτ, ih]
  refine ⟨τ, ⟨⟨by simp [Set.bijOn_univ, τ.bijective], ?_⟩, fun x => ?_⟩⟩
  · intro x _ y _
    have h1 : σ.IsCycleOn ((board_finite m n).toFinset : Set (ℤ × ℤ)) := by
      rw [Set.Finite.coe_toFinset]; exact h.cyc
    obtain ⟨k, -, hk⟩ := h1.exists_pow_eq ((board_finite m n).mem_toFinset.2 (hpos x))
      ((board_finite m n).mem_toFinset.2 (hpos y))
    exact ⟨k, hinj (by rw [zpow_natCast, hpow, hk])⟩
  · rw [hτ]; exact h.step _ (hpos x)

theorem IsClosedTour.transpose {m n : ℕ} {σ : Perm (Fin m × Fin n)} (h : IsClosedTour σ) :
    ∃ τ : Perm (Fin n × Fin m), IsClosedTour τ := by
  refine ⟨(Equiv.prodComm _ _).permCongr σ, ?_, fun x => ?_⟩
  · refine ⟨by simp [Set.bijOn_univ, Equiv.bijective], fun x _ y _ => ?_⟩
    obtain ⟨k, hk⟩ := h.1.2 (Set.mem_univ x.swap) (Set.mem_univ y.swap)
    have h1 : ((Equiv.prodComm (Fin m) (Fin n)).permCongr σ) ^ k = (Equiv.prodComm (Fin m) (Fin n)).permCongr (σ ^ k) :=
      (map_zpow (Equiv.prodComm (Fin m) (Fin n)).permCongrHom σ k).symm
    refine ⟨k, ?_⟩
    rw [h1]
    have : (Equiv.prodComm (Fin m) (Fin n)).permCongr (σ ^ k) x = ((σ ^ k) x.swap).swap := rfl
    rw [this, hk, Prod.swap_swap]
  · have := h.2 x.swap
    have e : (Equiv.prodComm (Fin m) (Fin n)).permCongr σ x = (σ x.swap).swap := rfl
    rw [e]
    exact knight_swap _ _ this

/-! ### Boards without a tour -/

section
variable {m n : ℕ} {σ : Perm (Fin m × Fin n)}

theorem IsClosedTour.cyc (h : IsClosedTour σ) : σ.IsCycleOn ((Finset.univ : Finset (Fin m × Fin n)) : Set (Fin m × Fin n)) := by
  rw [Finset.coe_univ]; exact h.1

/-- The colour of a square. -/
def col (x : Fin m × Fin n) : ℤ := (-1) ^ (x.1.val + x.2.val)

theorem col_step (h : IsClosedTour σ) (x : Fin m × Fin n) : col (σ x) = -col x := by
  have h1 := h.2 x
  generalize σ x = y at h1
  simp only [Knight, pos] at h1
  have h2 : (x.1.val + x.2.val) % 2 ≠ (y.1.val + y.2.val) % 2 := by
    rcases h1 with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases abs_eq (by norm_num) |>.1 a with a | a <;>
      rcases abs_eq (by norm_num) |>.1 b with b | b <;> omega
  unfold col
  rcases Nat.even_or_odd (x.1.val + x.2.val) with h3 | h3 <;> rcases Nat.even_or_odd (y.1.val + y.2.val) with h4 | h4
  · rw [Nat.even_iff] at h3 h4; omega
  · rw [h3.neg_one_pow, h4.neg_one_pow]
  · rw [h3.neg_one_pow, h4.neg_one_pow]; rfl
  · rw [Nat.odd_iff] at h3 h4; omega

theorem not_odd (h : IsClosedTour σ) (hm : Odd m) (hn : Odd n) : False := by
  have h1 : ∑ x, col (σ x) = ∑ x, col x := Equiv.sum_comp σ col
  simp only [col_step h, Finset.sum_neg_distrib] at h1
  have h2 : ∑ x : Fin m × Fin n, col x = 1 := by
    have h3 : ∀ k : ℕ, Odd k → ∑ i : Fin k, (-1 : ℤ) ^ i.val = 1 := fun k hk => by
      rw [Fin.sum_univ_eq_sum_range (fun i => (-1 : ℤ) ^ i), neg_one_geom_sum, if_neg (Nat.not_even_iff_odd.2 hk)]
    simp only [col, pow_add, Fintype.sum_prod_type, ← Finset.mul_sum, h3 n hn, mul_one, h3 m hm]
  omega

theorem not_one {σ : Perm (Fin 1 × Fin n)} (hn : 1 ≤ n) (h : IsClosedTour σ) : False := by
  have h1 := h.2 (0, ⟨0, hn⟩)
  simp only [Knight, pos, Fin.val_eq_zero, sub_self, abs_zero] at h1
  omega

theorem not_two {σ : Perm (Fin 2 × Fin n)} (hn : 2 ≤ n) (h : IsClosedTour σ) : False := by
  let x : Fin 2 × Fin n := (0, ⟨0, by omega⟩)
  have key : ∀ y : Fin 2 × Fin n, Knight (pos x) (pos y) → y.1.val = 1 ∧ y.2.val = 2 := by
    intro y hy
    have := y.1.2
    simp only [Knight, pos, x, Fin.val_zero, Nat.cast_zero, zero_sub, abs_neg, Nat.abs_cast] at hy
    omega
  have h1 := key _ (h.2 x)
  have h2 := key (σ⁻¹ x) (by have := (h.2 (σ⁻¹ x)).symm; simpa using this)
  have h3 : σ x = σ⁻¹ x := Prod.ext (Fin.ext (h1.1.trans h2.1.symm)) (Fin.ext (h1.2.trans h2.2.symm))
  have h4 : (σ ^ 2) x = x := by rw [pow_two, Perm.mul_apply, h3]; simp
  rw [h.cyc.pow_apply_eq (Finset.mem_univ x)] at h4
  have := Nat.le_of_dvd (by norm_num) h4
  simp at this; omega

theorem not_four {σ : Perm (Fin 4 × Fin n)} (hn : 2 ≤ n) (h : IsClosedTour σ) : False := by
  classical
  let A : Finset (Fin 4 × Fin n) := ({0, 3} : Finset (Fin 4)) ×ˢ Finset.univ
  let B : Finset (Fin 4 × Fin n) := ({1, 2} : Finset (Fin 4)) ×ˢ Finset.univ
  have mA : ∀ x, x ∈ A ↔ x.1 = 0 ∨ x.1 = 3 := fun x => by simp [A]
  have mB : ∀ x, x ∈ B ↔ x.1 = 1 ∨ x.1 = 2 := fun x => by simp [B]
  have hAB : ∀ x ∈ A, σ x ∈ B := by
    intro x hx
    rw [mA] at hx
    have h1 := h.2 x
    generalize σ x = y at h1
    rw [mB]
    have := y.1.2
    simp only [Fin.ext_iff] at hx ⊢
    simp only [Knight, pos] at h1
    change x.1.val = 0 ∨ x.1.val = 3 at hx
    change y.1.val = 1 ∨ y.1.val = 2
    rcases h1 with ⟨a, b⟩ | ⟨a, b⟩ <;> rcases abs_eq (by norm_num) |>.1 a with a | a <;> omega
  have himg : A.image σ = B := Finset.eq_of_subset_of_card_le (Finset.image_subset_iff.2 hAB) (by
    rw [Finset.card_image_of_injective _ σ.injective]; simp [A, B])
  have hBA : ∀ x ∈ B, σ x ∈ A := by
    intro x hx
    by_contra hc
    have h1 : σ x ∈ B := by
      rw [mB]; rw [mA] at hc; generalize (σ x).1 = i at hc ⊢; revert i; decide
    rw [← himg, Finset.mem_image] at h1
    obtain ⟨y, hy, he⟩ := h1
    rw [σ.injective he, mA] at hy
    rw [mB] at hx
    generalize x.1 = i at hx hy; revert i; decide
  have key : ∀ k : ℕ, let y := (σ ^ k) ((0, ⟨0, by omega⟩) : Fin 4 × Fin n); (y ∈ A ∧ col y = 1) ∨ (y ∈ B ∧ col y = -1) := by
    intro k
    induction k with
    | zero => left; simp [mA, col]
    | succ k ih =>
      simp only at ih ⊢
      rw [pow_succ', Perm.mul_apply, col_step h]
      rcases ih with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · right; exact ⟨hAB _ h1, by rw [h2]⟩
      · left; exact ⟨hBA _ h1, by rw [h2]; rfl⟩
  obtain ⟨k, -, hk⟩ := h.cyc.exists_pow_eq (Finset.mem_univ ((0, ⟨0, by omega⟩) : Fin 4 × Fin n))
    (Finset.mem_univ ((0, ⟨1, by omega⟩) : Fin 4 × Fin n))
  have := key k
  simp only [hk, mA, mB, col] at this
  simp at this

/-! The boards 3 × 6 and 3 × 8: all paths are searched. -/

/-- Can the path that is now at `x` and has visited the squares in the bit set `v` be continued by `k` further squares and
then closed at the square `0`? -/
def search (T : List (List ℕ)) : ℕ → ℕ → ℕ → Bool
  | 0, x, _ => (T.getD x []).contains 0
  | k + 1, x, v => (T.getD x []).any fun y => !v.testBit y && search T k y (v ||| 2 ^ y)

theorem search_of_tour {σ : Perm (Fin m × Fin n)} (hm : 0 < m) (hn : 0 < n) (h : IsClosedTour σ) (T : List (List ℕ))
    (hT : ∀ x y : Fin m × Fin n, Knight (pos x) (pos y) → n * y.1.val + y.2.val ∈ T.getD (n * x.1.val + x.2.val) []) :
    search T (m * n - 1) 0 1 = true := by
  let x₀ : Fin m × Fin n := (⟨0, hm⟩, ⟨0, hn⟩)
  let c : Fin m × Fin n → ℕ := fun x => n * x.1.val + x.2.val
  have hc : Function.Injective c := by
    intro x y hxy
    have e1 := congrArg (· / n) hxy
    have e2 := congrArg (· % n) hxy
    simp only [c, Nat.mul_add_div hn, Nat.mul_add_mod, Nat.div_eq_of_lt x.2.2, Nat.div_eq_of_lt y.2.2,
      Nat.mod_eq_of_lt x.2.2, Nat.mod_eq_of_lt y.2.2, add_zero] at e1 e2
    exact Prod.ext (Fin.ext e1) (Fin.ext e2)
  let p : ℕ → ℕ := fun i => c ((σ ^ i) x₀)
  have hp0 : p 0 = 0 := by simp [p, c, x₀]
  have hcard : (Finset.univ : Finset (Fin m × Fin n)).card = m * n := by simp
  have hpinj : ∀ i < m * n, ∀ j < m * n, p i = p j → i = j := by
    intro i hi j hj hij
    have := (h.cyc.pow_apply_eq_pow_apply (Finset.mem_univ x₀)).1 (hc hij)
    rw [hcard] at this
    exact Nat.ModEq.eq_of_lt_of_lt this hi hj
  have hstep : ∀ i, p (i + 1) ∈ T.getD (p i) [] := fun i => by
    simp only [p]; rw [pow_succ', Perm.mul_apply]; exact hT _ _ (h.2 _)
  have hpos : 0 < m * n := Nat.mul_pos hm hn
  have hlast : p (m * n) = 0 := by
    rw [← hp0]; simp only [p]
    rw [(h.cyc.pow_apply_eq (Finset.mem_univ x₀)).2 (by rw [hcard]), pow_zero, Perm.one_apply]
  have key : ∀ k i v, i + k + 1 = m * n → (∀ y, v.testBit y = true → ∃ j ≤ i, p j = y) → search T k (p i) v = true := by
    intro k
    induction k with
    | zero =>
      intro i v hi _
      have h1 := hstep i
      rw [show i + 1 = m * n by omega, hlast] at h1
      simpa [search] using h1
    | succ k ih =>
      intro i v hi hv
      rw [search, List.any_eq_true]
      refine ⟨p (i + 1), hstep i, ?_⟩
      rw [Bool.and_eq_true]
      refine ⟨?_, ih (i + 1) _ (by omega) fun y hy => ?_⟩
      · rw [Bool.not_eq_true', Bool.eq_false_iff]
        intro h1
        obtain ⟨j, hj, hj'⟩ := hv _ h1
        have := hpinj j (by omega) (i + 1) (by omega) hj'
        omega
      · rw [Nat.testBit_or, Bool.or_eq_true, Nat.testBit_two_pow, decide_eq_true_eq] at hy
        rcases hy with hy | hy
        · obtain ⟨j, hj, hj'⟩ := hv _ hy
          exact ⟨j, by omega, hj'⟩
        · exact ⟨i + 1, le_rfl, hy⟩
  have := key (m * n - 1) 0 1 (by omega) fun y hy => by
    refine ⟨0, le_rfl, ?_⟩
    rw [show (1 : ℕ) = 2 ^ 0 from rfl, Nat.testBit_two_pow, decide_eq_true_eq] at hy
    rw [hp0, hy]
  rwa [hp0] at this

theorem not_six {σ : Perm (Fin 3 × Fin 6)} (h : IsClosedTour σ) : False := by
  have h1 := search_of_tour (by norm_num) (by norm_num) h table_6 (by decide +kernel)
  have h2 : search table_6 (3 * 6 - 1) 0 1 = false := by decide +kernel
  rw [h2] at h1; exact Bool.noConfusion h1

theorem not_eight {σ : Perm (Fin 3 × Fin 8)} (h : IsClosedTour σ) : False := by
  have h1 := search_of_tour (by norm_num) (by norm_num) h table_8 (by decide +kernel)
  have h2 : search table_8 (3 * 8 - 1) 0 1 = false := by decide +kernel
  rw [h2] at h1; exact Bool.noConfusion h1

end

/-- Q12524, **Schwenk's theorem**: an `m × n` chessboard with `1 ≤ m ≤ n` has a closed knight's tour (a cyclic order of all
its squares such that a knight can move from each square to the next one), unless `m` and `n` are both odd, or `m` is 1, 2
or 4, or `m = 3` and `n` is 4, 6 or 8. In these exceptional cases there is none. -/
theorem schwenk {m n : ℕ} (hm : 1 ≤ m) (hmn : m ≤ n) :
    (∃ σ : Perm (Fin m × Fin n), IsClosedTour σ) ↔
      ¬ ((Odd m ∧ Odd n) ∨ (m = 1 ∨ m = 2 ∨ m = 4) ∨ (m = 3 ∧ (n = 4 ∨ n = 6 ∨ n = 8))) := by
  constructor
  · rintro ⟨σ, h⟩ (⟨h1, h2⟩ | (rfl | rfl | rfl) | ⟨rfl, rfl | rfl | rfl⟩)
    · exact not_odd h h1 h2
    · exact not_one hmn h
    · exact not_two hmn h
    · exact not_four (by omega) h
    · obtain ⟨τ, hτ⟩ := h.transpose
      exact not_four (by norm_num) hτ
    · exact not_six h
    · exact not_eight h
  · intro h
    rw [not_or, not_or, not_and_or, Nat.not_odd_iff_even, Nat.not_odd_iff_even, Nat.even_iff, Nat.even_iff] at h
    obtain ⟨h1, h2, h3⟩ := h
    by_cases h5 : 5 ≤ m
    · rcases h1 with h1 | h1
      · obtain ⟨k, rfl⟩ : ∃ k, m = 2 * k + 6 := ⟨(m - 6) / 2, by omega⟩
        obtain ⟨σ, hσ, -⟩ := (good_of_even (show 5 ≤ n by omega) k).transpose
        exact hσ.closed
      · obtain ⟨k, rfl⟩ : ∃ k, n = 2 * k + 6 := ⟨(n - 6) / 2, by omega⟩
        obtain ⟨σ, hσ, -⟩ := good_of_even h5 k
        exact hσ.closed
    · obtain rfl : m = 3 := by omega
      obtain ⟨k, rfl⟩ : ∃ k, n = 2 * k + 10 := ⟨(n - 10) / 2, by omega⟩
      obtain ⟨σ, hσ⟩ := three_tour k
      exact hσ.closed

end Thousand.Schwenk
