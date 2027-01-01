import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.CycleGraph
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Constructions
import Mathlib.Tactic

/-! # Brooks's theorem

For maximal degree at least 3 the proof follows M. Zając, *A short proof of Brooks' theorem*: colour greedily along a
longest path. -/

namespace Thousand.Brooks

open SimpleGraph Finset

variable {V : Type*} [Fintype V] [DecidableEq V] {G : SimpleGraph V} [DecidableRel G.Adj] {k : ℕ}

/-- `c` is a proper colouring of the vertices in `S`. -/
def Proper (G : SimpleGraph V) (S : Finset V) (c : V → Fin k) : Prop :=
  ∀ u ∈ S, ∀ v ∈ S, G.Adj u v → c u ≠ c v

/-- One more vertex can be coloured if its coloured neighbours have less than `k` colours. -/
theorem Proper.extend {S : Finset V} {c : V → Fin k} (hc : Proper G S c) {v : V} (hv : v ∉ S)
    (h : #((G.neighborFinset v ∩ S).image c) < k) :
    ∃ c' : V → Fin k, (∀ u ∈ S, c' u = c u) ∧ Proper G (insert v S) c' := by
  obtain ⟨x, -, hx⟩ : ∃ x ∈ (univ : Finset (Fin k)), x ∉ (G.neighborFinset v ∩ S).image c :=
    exists_mem_notMem_of_card_lt_card (by simpa using h)
  have hx' : ∀ u ∈ S, G.Adj v u → c u ≠ x := fun u hu huv hcu =>
    hx (mem_image.2 ⟨u, by simp [hu, huv], hcu⟩)
  have h1 : ∀ u ∈ S, Function.update c v x u = c u := fun u hu =>
    Function.update_of_ne (by rintro rfl; exact hv hu) _ _
  refine ⟨Function.update c v x, h1, ?_⟩
  intro u hu w hw huw
  rcases mem_insert.1 hu with hu' | hu' <;> rcases mem_insert.1 hw with hw' | hw'
  · exact absurd (hu'.trans hw'.symm) huw.ne
  · rw [hu', Function.update_self, h1 w hw']; exact (hx' w hw' (hu' ▸ huw)).symm
  · rw [hw', Function.update_self, h1 u hu']; exact hx' u hu' (hw' ▸ huw.symm)
  · rw [h1 u hu', h1 w hw']; exact hc u hu' w hw' huw

/-- A vertex of degree at most `k` with an uncoloured neighbour can be coloured. -/
theorem Proper.extend_of_uncoloured {S : Finset V} {c : V → Fin k} (hc : Proper G S c) {v u : V} (hv : v ∉ S)
    (hd : G.degree v ≤ k) (hu : G.Adj v u) (huS : u ∉ S) :
    ∃ c' : V → Fin k, (∀ u ∈ S, c' u = c u) ∧ Proper G (insert v S) c' := by
  refine hc.extend hv (card_image_le.trans_lt ?_)
  refine lt_of_lt_of_le (card_lt_card ?_) hd
  refine ⟨inter_subset_left, fun h => huS ?_⟩
  exact (mem_inter.1 (h (by simpa using hu))).2

/-- A vertex of degree at most `k` with two neighbours of the same colour can be coloured. -/
theorem Proper.extend_of_eq {S : Finset V} {c : V → Fin k} (hc : Proper G S c) {v x y : V} (hv : v ∉ S)
    (hd : G.degree v ≤ k) (hx : G.Adj v x) (hy : G.Adj v y) (hxy : x ≠ y) (hxS : x ∈ S) (hyS : y ∈ S) (he : c x = c y) :
    ∃ c' : V → Fin k, (∀ u ∈ S, c' u = c u) ∧ Proper G (insert v S) c' := by
  refine hc.extend hv ?_
  have h1 : (G.neighborFinset v ∩ S).image c ⊆ ((G.neighborFinset v).erase x).image c := by
    intro z hz
    obtain ⟨u, hu, rfl⟩ := mem_image.1 hz
    by_cases hux : u = x
    · exact mem_image.2 ⟨y, by simp [hxy.symm, hy], by rw [hux, he]⟩
    · exact mem_image.2 ⟨u, mem_erase.2 ⟨hux, (mem_inter.1 hu).1⟩, rfl⟩
  refine (card_le_card h1).trans_lt (card_image_le.trans_lt ?_)
  exact (card_erase_lt_of_mem (by simpa using hx)).trans_le hd

/-- Greedy colouring: every vertex of `B` has, when it is its turn (in the order of decreasing `h`), a neighbour that is
not coloured yet. -/
theorem Proper.greedy {A : Finset V} {c : V → Fin k} (hc : Proper G A c) (hd : ∀ v, G.degree v ≤ k) (h : V → ℕ) :
    ∀ (n : ℕ) (B : Finset V), #B = n → Disjoint A B →
      (∀ v ∈ B, ∃ u, G.Adj v u ∧ u ∉ A ∧ (u ∉ B ∨ h u < h v)) →
      ∃ c' : V → Fin k, (∀ u ∈ A, c' u = c u) ∧ Proper G (A ∪ B) c' := by
  intro n
  induction n with
  | zero =>
    intro B hB _ _
    rw [card_eq_zero] at hB
    subst hB
    exact ⟨c, fun _ _ => rfl, by simpa using hc⟩
  | succ n ih =>
    intro B hB hAB hu
    have hne : B.Nonempty := card_pos.1 (by omega)
    obtain ⟨v, hv, hmin⟩ := exists_min_image B h hne
    have hvA : v ∉ A := fun h' => Finset.disjoint_left.1 hAB h' hv
    obtain ⟨c', h1, h2⟩ := ih (B.erase v) (by rw [card_erase_of_mem hv, hB]; rfl) (hAB.mono_right (erase_subset _ _))
      (by
        intro x hx
        obtain ⟨u, h1, h2, h3⟩ := hu x (mem_of_mem_erase hx)
        exact ⟨u, h1, h2, h3.imp_left fun h' h'' => h' (mem_of_mem_erase h'')⟩)
    obtain ⟨u, hu1, hu2, hu3⟩ := hu v hv
    have huB : u ∉ B := by
      rcases hu3 with h' | h'
      · exact h'
      · exact fun h'' => (hmin u h'').not_gt h'
    obtain ⟨c'', h3, h4⟩ := h2.extend_of_uncoloured (v := v) (u := u) (by simp [hvA]) (hd v) hu1 (by simp [hu2, huB])
    refine ⟨c'', fun u hu => by rw [h3 u (by simp [hu]), h1 u hu], ?_⟩
    have : insert v (A ∪ B.erase v) = A ∪ B := by rw [← union_insert, insert_erase hv]
    rwa [this] at h4

/-- `p 0, …, p r` is a path in `S`. -/
structure PathIn (G : SimpleGraph V) (S : Finset V) (p : ℕ → V) (r : ℕ) : Prop where
  mem : ∀ i ≤ r, p i ∈ S
  inj : ∀ i ≤ r, ∀ j ≤ r, p i = p j → i = j
  adj : ∀ i < r, G.Adj (p i) (p (i + 1))

theorem PathIn.lt_card {S : Finset V} {p : ℕ → V} {r : ℕ} (h : PathIn G S p r) : r < #S := by
  have := card_le_card_of_injOn (s := range (r + 1)) (t := S) p
    (fun i hi => h.mem i (Nat.lt_succ_iff.1 (mem_range.1 hi)))
    (fun i hi j hj hij => h.inj i (Nat.lt_succ_iff.1 (mem_range.1 hi)) j (Nat.lt_succ_iff.1 (mem_range.1 hj)) hij)
  rw [card_range] at this
  omega

/-- A path can be prolonged to one whose last vertex has all its neighbours in `S` on the path. -/
theorem exists_maximal {S : Finset V} {p₀ : ℕ → V} (h0 : PathIn G S p₀ 2) :
    ∃ p r, 2 ≤ r ∧ PathIn G S p r ∧ (∀ i ≤ 2, p i = p₀ i) ∧ ∀ u ∈ S, G.Adj (p r) u → ∃ i ≤ r, p i = u := by
  classical
  let Q : ℕ → Prop := fun r => 2 ≤ r ∧ ∃ p, PathIn G S p r ∧ ∀ i ≤ 2, p i = p₀ i
  have hQ2 : Q 2 := ⟨le_rfl, p₀, h0, fun _ _ => rfl⟩
  have hb : ∀ r, Q r → r ≤ #S := by rintro r ⟨-, p, hp, -⟩; exact hp.lt_card.le
  obtain ⟨hr2, p, hp, hp0⟩ := Nat.findGreatest_spec (P := Q) (hb 2 hQ2) hQ2
  have hmax : ∀ r', Nat.findGreatest Q #S < r' → ¬ Q r' := fun r' h1 h2 => Nat.findGreatest_is_greatest h1 (hb r' h2) h2
  generalize Nat.findGreatest Q #S = r at *
  refine ⟨p, r, hr2, hp, hp0, fun u hu hadj => ?_⟩
  by_contra hcon
  push Not at hcon
  have e1 : ∀ i ≤ r, Function.update p (r + 1) u i = p i := fun i hi => Function.update_of_ne (by omega) _ _
  have e2 : Function.update p (r + 1) u (r + 1) = u := Function.update_self _ _ _
  refine hmax (r + 1) (Nat.lt_succ_self r) ⟨by omega, Function.update p (r + 1) u, ⟨?_, ?_, ?_⟩, ?_⟩
  · intro i hi
    rcases Nat.le_succ_iff.1 hi with hi | rfl
    · rw [e1 i hi]; exact hp.mem i hi
    · rw [e2]; exact hu
  · intro i hi j hj hij
    rcases Nat.le_succ_iff.1 hi with hi | rfl <;> rcases Nat.le_succ_iff.1 hj with hj | rfl
    · rw [e1 i hi, e1 j hj] at hij; exact hp.inj i hi j hj hij
    · rw [e1 i hi, e2] at hij; exact absurd hij (hcon i hi)
    · rw [e1 j hj, e2] at hij; exact absurd hij.symm (hcon j hj)
    · rfl
  · intro i hi
    rcases Nat.lt_succ_iff_lt_or_eq.1 hi with hi | rfl
    · rw [e1 i hi.le, e1 (i + 1) hi]; exact hp.adj i hi
    · rw [e1 i le_rfl, e2]; exact hadj
  · intro i hi
    rw [e1 i (hi.trans hr2), hp0 i hi]

/-- The main step: the vertices of `S` have all their `k ≥ 3` neighbours in `S`, and smaller sets can be coloured. -/
theorem step (hk : 3 ≤ k) (hd : ∀ v, G.degree v ≤ k) (hK : G.CliqueFree (k + 1)) {S : Finset V} (hS : S.Nonempty)
    (hreg : ∀ v ∈ S, G.degree v = k ∧ ∀ u, G.Adj v u → u ∈ S)
    (ih : ∀ T, T ⊂ S → ∃ c : V → Fin k, Proper G T c) : ∃ c : V → Fin k, Proper G S c := by
  classical
  -- a path `a b d` with `a`, `d` not adjacent
  obtain ⟨b, hb⟩ := hS
  obtain ⟨a, ha, d, hd', had, hnad⟩ : ∃ a, G.Adj b a ∧ ∃ d, G.Adj b d ∧ a ≠ d ∧ ¬ G.Adj a d := by
    by_contra hcon
    push Not at hcon
    refine hK (insert b (G.neighborFinset b)) ⟨?_, ?_⟩
    · intro x hx y hy hxy
      simp only [coe_insert, Set.mem_insert_iff, mem_coe, mem_neighborFinset] at hx hy
      rcases hx with rfl | hx <;> rcases hy with rfl | hy
      · exact absurd rfl hxy
      · exact hy
      · exact hx.symm
      · exact hcon x hx y hy hxy
    · rw [card_insert_of_notMem (by simp), card_neighborFinset_eq_degree, (hreg b hb).1]
  have hp₀ : PathIn G S (fun i => if i = 0 then a else if i = 1 then b else d) 2 := by
    have hab := ha.ne; have hbd := hd'.ne
    refine ⟨?_, ?_, ?_⟩
    · intro i hi
      interval_cases i
      · exact (hreg b hb).2 a ha
      · exact hb
      · exact (hreg b hb).2 d hd'
    · intro i hi j hj hij
      interval_cases i <;> interval_cases j <;> simp_all
    · intro i hi
      interval_cases i
      · exact ha.symm
      · exact hd'
  obtain ⟨p, r, hr, hp, hp0, hend⟩ := exists_maximal hp₀
  have p0 : p 0 = a := by simpa using hp0 0 (by omega)
  have p1 : p 1 = b := by simpa using hp0 1 (by omega)
  have p2 : p 2 = d := by simpa using hp0 2 (by omega)
  -- the index of a vertex of the path
  obtain ⟨q, hq⟩ : ∃ q : V → ℕ, ∀ i ≤ r, q (p i) = i := by
    refine ⟨Function.invFunOn p (Set.Iic r), fun i hi => ?_⟩
    have h1 : ∃ j ∈ Set.Iic r, p j = p i := ⟨i, hi, rfl⟩
    exact hp.inj _ (Function.invFunOn_mem h1) i hi (Function.invFunOn_eq h1)
  -- the first neighbour of the last vertex
  have hex : ∃ j, j ≤ r ∧ G.Adj (p r) (p j) := ⟨r - 1, by omega, by
    have := hp.adj (r - 1) (by omega)
    rw [Nat.sub_add_cancel (by omega)] at this
    exact this.symm⟩
  obtain ⟨j, ⟨hjr, hj⟩, hjmin⟩ : ∃ j, (j ≤ r ∧ G.Adj (p r) (p j)) ∧ ∀ i, i ≤ r ∧ G.Adj (p r) (p i) → j ≤ i :=
    ⟨Nat.find hex, Nat.find_spec hex, fun i hi => Nat.find_min' hex hi⟩
  have hjr' : j < r := lt_of_le_of_ne hjr (by rintro rfl; exact hj.ne rfl)
  let C : Finset V := (Icc j r).image p
  have hC : ∀ x, x ∈ C ↔ ∃ i, j ≤ i ∧ i ≤ r ∧ p i = x := by intro x; simp [C, and_assoc]
  have hCS : C ⊆ S := by
    intro x hx
    obtain ⟨i, -, hi, rfl⟩ := (hC x).1 hx
    exact hp.mem i hi
  have hCi : ∀ i, i ≤ r → (p i ∈ C ↔ j ≤ i) := by
    intro i hi
    rw [hC]
    refine ⟨?_, fun h => ⟨i, h, hi, rfl⟩⟩
    rintro ⟨m, h1, h2, h3⟩
    rw [← hp.inj m h2 i hi h3]; exact h1
  have hendC : ∀ u, G.Adj (p r) u → u ∈ C := by
    intro u hu
    obtain ⟨i, hi, rfl⟩ := hend u ((hreg _ (hp.mem r le_rfl)).2 u hu) hu
    exact (hCi i hi).2 (hjmin i ⟨hi, hu⟩)
  have hCne : (p r) ∈ C := (hCi r le_rfl).2 hjr
  have hsdiff : S \ C ⊂ S := by
    refine ⟨sdiff_subset, fun h => ?_⟩
    exact (mem_sdiff.1 (h (hp.mem r le_rfl))).2 hCne
  obtain ⟨c₀, hc₀⟩ := ih _ hsdiff
  by_cases hout : ∃ i, i ≤ r ∧ j ≤ i ∧ ∃ u, G.Adj (p i) u ∧ u ∉ C
  · -- the last vertex of the cycle with a neighbour outside
    obtain ⟨i, ⟨hir, hji, u, hu, huC⟩, himax⟩ : ∃ i, (i ≤ r ∧ j ≤ i ∧ ∃ u, G.Adj (p i) u ∧ u ∉ C) ∧
        ∀ m, (m ≤ r ∧ j ≤ m ∧ ∃ u, G.Adj (p m) u ∧ u ∉ C) → m ≤ i := by
      obtain ⟨i₀, hi₀⟩ := hout
      refine ⟨_, Nat.findGreatest_spec (P := fun i => i ≤ r ∧ j ≤ i ∧ ∃ u, G.Adj (p i) u ∧ u ∉ C) hi₀.1 hi₀, ?_⟩
      intro m hm
      exact Nat.le_findGreatest hm.1 hm
    have hir' : i < r := lt_of_le_of_ne hir (by rintro rfl; exact huC (hendC u hu))
    have hnext : ∀ x, G.Adj (p (i + 1)) x → x ∈ C := by
      intro x hx
      by_contra hxC
      have := himax (i + 1) ⟨hir', by omega, x, hx, hxC⟩
      omega
    have huS : u ∈ S \ C := mem_sdiff.2 ⟨(hreg _ (hp.mem i hir)).2 u hu, huC⟩
    have hi1C : p (i + 1) ∈ C := (hCi _ hir').2 (by omega)
    have hiC : p i ∈ C := (hCi _ hir).2 hji
    have hne1 : p i ≠ p (i + 1) := fun h => by have := hp.inj i hir (i + 1) hir' h; omega
    -- give `p (i+1)` the colour of `u`
    have e1 : ∀ x ∈ S \ C, Function.update c₀ (p (i + 1)) (c₀ u) x = c₀ x := fun x hx =>
      Function.update_of_ne (by rintro rfl; exact (mem_sdiff.1 hx).2 hi1C) _ _
    have hc₁ : Proper G (insert (p (i + 1)) (S \ C)) (Function.update c₀ (p (i + 1)) (c₀ u)) := by
      intro x hx y hy hxy
      rcases mem_insert.1 hx with rfl | hx <;> rcases mem_insert.1 hy with rfl | hy
      · exact absurd rfl hxy.ne
      · exact absurd (hnext y hxy) (mem_sdiff.1 hy).2
      · exact absurd (hnext x hxy.symm) (mem_sdiff.1 hx).2
      · rw [e1 x hx, e1 y hy]; exact hc₀ x hx y hy hxy
    obtain ⟨c₂, h1, h2⟩ := hc₁.greedy hd (fun v => if q v ≤ i then i - q v else i + (r - q v) + 1) _
      ((C.erase (p i)).erase (p (i + 1))) rfl (by
        rw [Finset.disjoint_left]
        intro x hx hx'
        simp only [mem_erase] at hx'
        rcases mem_insert.1 hx with rfl | hx
        · exact hx'.1 rfl
        · exact (mem_sdiff.1 hx).2 hx'.2.2) (by
        intro x hx
        simp only [mem_erase] at hx
        obtain ⟨hx1, hx2, hxC⟩ := hx
        obtain ⟨m, hjm, hmr, rfl⟩ := (hC x).1 hxC
        have hmi : m ≠ i := by rintro rfl; exact hx2 rfl
        have hmi1 : m ≠ i + 1 := by rintro rfl; exact hx1 rfl
        have notA : ∀ n, n ≤ r → j ≤ n → n ≠ i + 1 → p n ∉ insert (p (i + 1)) (S \ C) := by
          intro n hn hjn hni hmem
          rcases mem_insert.1 hmem with h' | h'
          · exact hni (hp.inj _ hn _ hir' h')
          · exact (mem_sdiff.1 h').2 ((hCi n hn).2 hjn)
        by_cases hmi' : m ≤ i
        · have hmr' : m < r := by omega
          refine ⟨p (m + 1), hp.adj m hmr', notA _ hmr' (by omega) (by omega), .inr ?_⟩
          simp only [hq m hmr, hq (m + 1) hmr']
          rw [if_pos hmi', if_pos (by omega)]; omega
        · by_cases hmr' : m < r
          · refine ⟨p (m + 1), hp.adj m hmr', notA _ hmr' (by omega) (by omega), .inr ?_⟩
            simp only [hq m hmr, hq (m + 1) hmr']
            rw [if_neg hmi', if_neg (by omega)]; omega
          · have : m = r := by omega
            subst this
            refine ⟨p j, hj, notA _ hjr le_rfl (by omega), .inr ?_⟩
            simp only [hq m hmr, hq j hjr]
            rw [if_neg hmi', if_pos hji]; omega)
    have hcol : c₂ u = c₂ (p (i + 1)) := by
      rw [h1 u (mem_insert_of_mem huS), h1 _ (mem_insert_self _ _), e1 u huS, Function.update_self]
    obtain ⟨c₃, -, h4⟩ := h2.extend_of_eq (v := p i) (x := u) (y := p (i + 1)) (by simp [hne1, hiC]) (hd _) hu
      (hp.adj i hir') (by rintro rfl; exact huC hi1C) (by simp [(mem_sdiff.1 huS).1, huC]) (by simp) hcol
    refine ⟨c₃, fun x hx y hy => h4 x ?_ y ?_⟩
    all_goals
      simp only [mem_insert, mem_union, mem_sdiff, mem_erase]
      tauto
  · -- no neighbours outside
    push Not at hout
    have hclosed : ∀ x ∈ C, ∀ y, G.Adj x y → y ∈ C := by
      intro x hx y hxy
      obtain ⟨i, h1, h2, rfl⟩ := (hC x).1 hx
      exact hout i h2 h1 y hxy
    by_cases hCS' : C = S
    swap
    · obtain ⟨c₁, hc₁⟩ := ih C (hCS.ssubset_of_ne hCS')
      refine ⟨fun x => if x ∈ C then c₁ x else c₀ x, fun x hx y hy hxy => ?_⟩
      by_cases hxC : x ∈ C
      · have hyC := hclosed x hxC y hxy
        simp only [hxC, hyC, if_true]; exact hc₁ x hxC y hyC hxy
      · have hyC : y ∉ C := fun h => hxC (hclosed y h x hxy.symm)
        simp only [hxC, hyC, if_false]
        exact hc₀ x (mem_sdiff.2 ⟨hx, hxC⟩) y (mem_sdiff.2 ⟨hy, hyC⟩) hxy
    -- the whole set is on the path
    have hall : ∀ x ∈ S, ∃ i ≤ r, p i = x := by
      intro x hx
      obtain ⟨i, -, h2, h3⟩ := (hC x).1 (hCS' ▸ hx)
      exact ⟨i, h2, h3⟩
    obtain ⟨m, hmr, hm3, hbm⟩ : ∃ m, m ≤ r ∧ 3 ≤ m ∧ G.Adj b (p m) := by
      obtain ⟨x, hx, hx'⟩ : ∃ x ∈ G.neighborFinset b, x ∉ ({a, d} : Finset V) := by
        refine exists_mem_notMem_of_card_lt_card ?_
        rw [card_neighborFinset_eq_degree, (hreg b hb).1]
        exact card_le_two.trans_lt (by omega)
      rw [mem_neighborFinset] at hx
      obtain ⟨m, hm, rfl⟩ := hall x ((hreg b hb).2 x hx)
      refine ⟨m, hm, ?_, hx⟩
      by_contra hlt
      have : m = 0 ∨ m = 1 ∨ m = 2 := by omega
      rcases this with rfl | rfl | rfl
      · simp [p0] at hx'
      · rw [p1] at hx; exact hx.ne rfl
      · simp [p2] at hx'
    have ne : ∀ {x y}, x ≤ r → y ≤ r → x ≠ y → p x ≠ p y := fun hx hy hxy h => hxy (hp.inj _ hx _ hy h)
    have hc₁ : Proper G {p 0, p 2} (fun _ => (⟨0, by omega⟩ : Fin k)) := by
      intro x hx y hy hxy
      exfalso
      simp only [mem_insert, mem_singleton, p0, p2] at hx hy
      rcases hx with rfl | rfl <;> rcases hy with rfl | rfl
      · exact hxy.ne rfl
      · exact hnad hxy
      · exact hnad hxy.symm
      · exact hxy.ne rfl
    obtain ⟨c₂, h1, h2⟩ := hc₁.greedy hd (fun v => if q v < m then m - q v else q v - m) _
      ((Icc 3 r).image p) rfl (by
        rw [Finset.disjoint_left]
        intro x hx hx'
        obtain ⟨n, hn, rfl⟩ := mem_image.1 hx'
        rw [mem_Icc] at hn
        rcases mem_insert.1 hx with h' | h'
        · exact ne hn.2 (by omega) (by omega) h'
        · exact ne hn.2 (by omega) (by omega) (mem_singleton.1 h')) (by
        intro x hx
        obtain ⟨n, hn, rfl⟩ := mem_image.1 hx
        rw [mem_Icc] at hn
        have notA : ∀ n, n ≤ r → n ≠ 0 → n ≠ 2 → p n ∉ ({p 0, p 2} : Finset V) := by
          intro n hn h0 h2 h'
          rcases mem_insert.1 h' with h' | h'
          · exact ne hn (by omega) h0 h'
          · exact ne hn (by omega) h2 (mem_singleton.1 h')
        rcases lt_trichotomy n m with hnm | rfl | hnm
        · refine ⟨p (n + 1), hp.adj n (by omega), notA _ (by omega) (by omega) (by omega), .inr ?_⟩
          simp only [hq n hn.2, hq (n + 1) (by omega)]
          split_ifs <;> omega
        · refine ⟨p 1, by rw [p1]; exact hbm.symm, notA _ (by omega) (by omega) (by omega), .inl ?_⟩
          intro h'
          obtain ⟨l, hl, hl'⟩ := mem_image.1 h'
          rw [mem_Icc] at hl
          exact ne hl.2 (by omega) (by omega) hl'
        · refine ⟨p (n - 1), ?_, notA _ (by omega) (by omega) (by omega), .inr ?_⟩
          · have := hp.adj (n - 1) (by omega)
            rw [Nat.sub_add_cancel (by omega)] at this
            exact this.symm
          · simp only [hq n hn.2, hq (n - 1) (by omega)]
            split_ifs <;> omega)
    obtain ⟨c₃, -, h4⟩ := h2.extend_of_eq (v := p 1) (x := p 0) (y := p 2) (by
        intro h'
        rcases mem_union.1 h' with h' | h'
        · rcases mem_insert.1 h' with h' | h'
          · exact ne (by omega) (by omega) (by omega) h'
          · exact ne (by omega) (by omega) (by omega) (mem_singleton.1 h')
        · obtain ⟨l, hl, hl'⟩ := mem_image.1 h'
          rw [mem_Icc] at hl
          exact ne hl.2 (by omega) (by omega) hl') (hd _) (by rw [p0, p1]; exact ha) (by rw [p1, p2]; exact hd')
      (ne (by omega) (by omega) (by omega)) (by simp) (by simp) (by rw [h1 _ (by simp), h1 _ (by simp)])
    have hsub : S ⊆ insert (p 1) ({p 0, p 2} ∪ (Icc 3 r).image p) := by
      intro x hx
      obtain ⟨n, hn, rfl⟩ := hall x hx
      rcases Nat.lt_or_ge n 3 with h3 | h3
      · interval_cases n <;> simp
      · exact mem_insert_of_mem (mem_union_right _ (mem_image_of_mem _ (mem_Icc.2 ⟨h3, hn⟩)))
    exact ⟨c₃, fun x hx y hy => h4 x (hsub hx) y (hsub hy)⟩

/-- Brooks's theorem for graphs without the complete graph on `k + 1` vertices, `k ≥ 3`; the graph need not be
connected. -/
theorem colorable_of_cliqueFree (hk : 3 ≤ k) (hd : ∀ v, G.degree v ≤ k) (hK : G.CliqueFree (k + 1)) : G.Colorable k := by
  have key : ∀ S : Finset V, ∃ c : V → Fin k, Proper G S c := by
    intro S
    induction S using Finset.strongInduction with | H S ih =>
    rcases S.eq_empty_or_nonempty with rfl | hS
    · exact ⟨fun _ => ⟨0, by omega⟩, by simp [Proper]⟩
    by_cases hreg : ∀ v ∈ S, G.degree v = k ∧ ∀ u, G.Adj v u → u ∈ S
    · exact step hk hd hK hS hreg ih
    · push Not at hreg
      obtain ⟨v, hv, hreg⟩ := hreg
      obtain ⟨c, hc⟩ := ih (S.erase v) (erase_ssubset hv)
      have hlt : #(G.neighborFinset v ∩ S.erase v) < k := by
        rcases (hd v).lt_or_eq with h | h
        · exact (card_le_card inter_subset_left).trans_lt h
        · obtain ⟨u, hu, huS⟩ := hreg h
          refine (card_lt_card ⟨inter_subset_left, fun h' => huS ?_⟩).trans_le (hd v)
          exact mem_of_mem_erase (mem_inter.1 (h' (by simpa using hu))).2
      obtain ⟨c', -, h'⟩ := hc.extend (notMem_erase v S) (card_image_le.trans_lt hlt)
      rw [insert_erase hv] at h'
      exact ⟨c', h'⟩
  obtain ⟨c, hc⟩ := key univ
  exact ⟨Coloring.mk c fun {u v} h => hc u (mem_univ _) v (mem_univ _) h⟩

omit [Fintype V] [DecidableEq V] [DecidableRel G.Adj] in
/-- In a connected graph a nonempty set that contains the neighbours of its elements is everything. -/
theorem mem_of_closed (hG : G.Connected) {S : Set V} {v₀ : V} (h0 : v₀ ∈ S) (h : ∀ v ∈ S, ∀ u, G.Adj v u → u ∈ S)
    (v : V) : v ∈ S := by
  obtain ⟨p⟩ := hG.preconnected v₀ v
  induction p with
  | nil => exact h0
  | cons h' _ ih => exact ih (h _ h0 _ h')

/-- A connected graph of maximal degree at most `k` that contains a complete graph on `k + 1` vertices is complete. -/
theorem eq_top_of_clique (hG : G.Connected) (hd : ∀ v, G.degree v ≤ k) {s : Finset V} (hs : G.IsNClique (k + 1) s) :
    G = ⊤ := by
  have hne : s.Nonempty := card_pos.1 (by rw [hs.card_eq]; omega)
  obtain ⟨v₀, h0⟩ := hne
  have hall := mem_of_closed hG (S := (s : Set V)) h0 (by
    intro v hv u hu
    have h1 : s.erase v ⊆ G.neighborFinset v := by
      intro x hx
      rw [mem_neighborFinset]
      exact hs.isClique hv (mem_of_mem_erase hx) (ne_of_mem_erase hx).symm
    have h2 : s.erase v = G.neighborFinset v := by
      refine eq_of_subset_of_card_le h1 ?_
      rw [card_erase_of_mem hv, hs.card_eq]; exact hd v
    have : u ∈ s.erase v := by rw [h2]; simpa using hu
    exact mem_of_mem_erase this)
  ext u v
  rw [top_adj]
  exact ⟨fun h => h.ne, fun h => hs.isClique (hall u) (hall v) h⟩

/-- A connected graph of maximal degree at most 2 that is not 2-colourable is an odd cycle. -/
theorem odd_cycle (hG : G.Connected) (hd : ∀ v, G.degree v ≤ 2) (h2 : ¬ G.Colorable 2) :
    ∃ n, 3 ≤ n ∧ Odd n ∧ Nonempty (G ≃g cycleGraph n) := by
  have hac : ¬ G.IsAcyclic := fun h => h2 h.colorable_two
  rw [isAcyclic_iff_free_cycleGraph] at hac
  push Not at hac
  obtain ⟨n, hn, hcon⟩ := hac
  obtain ⟨f⟩ : cycleGraph n ⊑ G := by simpa [Free] using hcon
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 3 := ⟨n - 3, by omega⟩
  have hnb : ∀ i, (((cycleGraph (m + 3)).neighborFinset i).image f) = G.neighborFinset (f i) := by
    intro i
    refine eq_of_subset_of_card_le ?_ ?_
    · intro x hx
      obtain ⟨y, hy, rfl⟩ := mem_image.1 hx
      rw [mem_neighborFinset] at hy ⊢
      exact f.toHom.map_adj hy
    · rw [card_image_of_injective _ (show Function.Injective (f : _ → V) from f.injective), card_neighborFinset_eq_degree, card_neighborFinset_eq_degree,
        cycleGraph_degree_three_le]
      exact hd _
  have hsurj : Function.Surjective f := by
    have := mem_of_closed hG (S := Set.range f) (v₀ := f 0) ⟨0, rfl⟩ (by
      rintro _ ⟨i, rfl⟩ u hu
      have hu' : u ∈ G.neighborFinset (f i) := by simpa using hu
      rw [← hnb i] at hu'
      obtain ⟨y, -, rfl⟩ := mem_image.1 hu'
      exact ⟨y, rfl⟩)
    exact this
  have hiso : ∀ {x y}, G.Adj (f x) (f y) ↔ (cycleGraph (m + 3)).Adj x y := by
    intro x y
    refine ⟨fun h => ?_, fun h => f.toHom.map_adj h⟩
    have h' : f y ∈ G.neighborFinset (f x) := by simpa using h
    rw [← hnb x] at h'
    obtain ⟨z, hz, hzy⟩ := mem_image.1 h'
    rw [f.injective hzy] at hz
    simpa using hz
  let e : cycleGraph (m + 3) ≃g G := ⟨Equiv.ofBijective f ⟨f.injective, hsurj⟩, hiso⟩
  refine ⟨m + 3, hn, ?_, ⟨e.symm⟩⟩
  by_contra hodd
  rw [Nat.not_odd_iff_even] at hodd
  have h3 : (cycleGraph (m + 3)).Colorable 2 := IsBipartite.cycleGraph_of_even hodd
  obtain ⟨c⟩ := h3
  exact h2 ⟨Hom.comp c e.symm.toHom⟩

/-- Q512897, **Brooks's theorem**: a connected finite graph that is neither complete nor a cycle of odd length can be
coloured with `Δ` colours, where `Δ` is the largest degree. -/
theorem brooks (hG : G.Connected) (hK : G ≠ ⊤) (hC : ¬ ∃ n, 3 ≤ n ∧ Odd n ∧ Nonempty (G ≃g cycleGraph n)) :
    G.Colorable G.maxDegree := by
  have hd : ∀ v, G.degree v ≤ G.maxDegree := G.degree_le_maxDegree
  have hfree : G.CliqueFree (G.maxDegree + 1) := fun s hs => hK (eq_top_of_clique hG hd hs)
  rcases Nat.lt_or_ge G.maxDegree 3 with h3 | h3
  swap
  · exact colorable_of_cliqueFree h3 hd hfree
  by_cases h2 : G.maxDegree = 2
  · by_contra hcol
    rw [h2] at hcol
    exact hC (odd_cycle hG (fun v => h2 ▸ hd v) hcol)
  -- the maximal degree is 0 or 1
  exfalso
  obtain ⟨v₀⟩ := hG.nonempty
  rcases Nat.eq_zero_or_pos G.maxDegree with h0 | h0
  · rw [h0] at hfree
    exact hfree {v₀} ⟨by simp, by simp⟩
  · have h1 : G.maxDegree = 1 := by omega
    rw [h1] at hfree
    have : Nonempty V := ⟨v₀⟩
    obtain ⟨v, hv⟩ := G.exists_maximal_degree_vertex
    have h4 : 0 < #(G.neighborFinset v) := by rw [card_neighborFinset_eq_degree, ← hv]; exact h0
    obtain ⟨w, hw⟩ := card_pos.1 h4
    rw [mem_neighborFinset] at hw
    refine hfree {v, w} ⟨?_, card_pair hw.ne⟩
    intro x hx y hy hxy
    simp only [coe_insert, coe_singleton, Set.mem_insert_iff, Set.mem_singleton_iff] at hx hy
    rcases hx with rfl | rfl <;> rcases hy with rfl | rfl
    · exact absurd rfl hxy
    · exact hw
    · exact hw.symm
    · exact absurd rfl hxy

/-- Q512897, **Brooks's theorem** in terms of the chromatic number. -/
theorem brooks_chromaticNumber (hG : G.Connected) (hK : G ≠ ⊤)
    (hC : ¬ ∃ n, 3 ≤ n ∧ Odd n ∧ Nonempty (G ≃g cycleGraph n)) : G.chromaticNumber ≤ G.maxDegree :=
  chromaticNumber_le_iff_colorable.2 (brooks hG hK hC)

end Thousand.Brooks
