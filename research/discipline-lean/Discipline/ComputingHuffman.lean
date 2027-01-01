import Mathlib

/-! # The converse of Kraft's inequality, and Huffman's algorithm (74) -/

namespace Discipline.Huffman

open InformationTheory

/-! ### The converse of Kraft's inequality -/

theorem exists_code_finset {α ι : Type*} [Fintype α] [Nonempty α] (l : ι → ℕ) (s : Finset ι) :
    ∑ i ∈ s, (1 / (Fintype.card α : ℝ)) ^ l i ≤ 1 →
    ∃ c : ι → List α, (∀ i ∈ s, (c i).length = l i) ∧
      ∀ i ∈ s, ∀ j ∈ s, c i <+: c j → i = j := by
  classical
  induction s using Finset.induction_on_max_value l with
  | empty => exact fun _ => ⟨fun _ => [], by simp, by simp⟩
  | insert a s ha hmax ih =>
    intro hsum
    set D := Fintype.card α with hD
    have hD0 : (0 : ℝ) < D := by exact_mod_cast Fintype.card_pos
    rw [Finset.sum_insert ha] at hsum
    have hpos : 0 < (1 / (D : ℝ)) ^ l a := by positivity
    obtain ⟨c, hc, hpre⟩ := ih (by linarith)
    let words : Finset (List α) := Finset.univ.image fun g : Fin (l a) → α => List.ofFn g
    let bad : ι → Finset (List α) := fun i =>
      Finset.univ.image fun g : Fin (l a - l i) → α => c i ++ List.ofFn g
    have hwords : words.card = D ^ l a := by
      rw [Finset.card_image_of_injective _ List.ofFn_injective]; simp [hD]
    have hbad : (s.biUnion bad).card ≤ ∑ i ∈ s, D ^ (l a - l i) :=
      Finset.card_biUnion_le.trans (Finset.sum_le_sum fun i _ =>
        Finset.card_image_le.trans (by simp [hD]))
    have hlt : ∑ i ∈ s, D ^ (l a - l i) < D ^ l a := by
      have h1 : (∑ i ∈ s, (D : ℝ) ^ (l a - l i)) = D ^ l a * ∑ i ∈ s, (1 / (D : ℝ)) ^ l i := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i hi => ?_
        rw [pow_sub₀ _ hD0.ne' (hmax i hi), one_div, inv_pow]
      have h2 : (∑ i ∈ s, (D : ℝ) ^ (l a - l i)) < D ^ l a := by
        rw [h1]
        have : (0 : ℝ) < D ^ l a := by positivity
        nlinarith
      exact_mod_cast h2
    obtain ⟨w, hw, hwb⟩ := Finset.exists_mem_notMem_of_card_lt_card
      (hbad.trans_lt (hlt.trans_eq hwords.symm))
    have hwl : w.length = l a := by
      obtain ⟨g, -, rfl⟩ := Finset.mem_image.1 hw; simp
    have hnot : ∀ i ∈ s, ¬ c i <+: w := by
      rintro i hi ⟨t, rfl⟩
      refine hwb (Finset.mem_biUnion.2 ⟨i, hi, Finset.mem_image.2 ?_⟩)
      have ht : t.length = l a - l i := by
        rw [List.length_append, hc i hi] at hwl; omega
      exact ⟨fun k => t.get (k.cast ht.symm), Finset.mem_univ _, by
        congr 1
        exact List.ext_getElem (by simp [ht]) (by simp)⟩
    have hne : ∀ i ∈ s, i ≠ a := fun i hi e => ha (e ▸ hi)
    refine ⟨Function.update c a w, fun i hi => ?_, fun i hi j hj hij => ?_⟩
    · rcases Finset.mem_insert.1 hi with rfl | hi
      · simpa using hwl
      · simpa [hne i hi] using hc i hi
    · rcases Finset.mem_insert.1 hi with rfl | his <;> rcases Finset.mem_insert.1 hj with rfl | hjs
      · rfl
      · simp only [Function.update_self, Function.update_of_ne (hne j hjs)] at hij
        have h1 := hij.eq_of_length_le (by rw [hwl, hc j hjs]; exact hmax j hjs)
        exact absurd (h1 ▸ List.prefix_refl _) (hnot j hjs)
      · simp only [Function.update_self, Function.update_of_ne (hne i his)] at hij
        exact absurd hij (hnot i his)
      · simp only [Function.update_of_ne (hne i his), Function.update_of_ne (hne j hjs)] at hij
        exact hpre i his j hjs hij

/-- Entry 74, **converse of Kraft's inequality**: if lengths `l i` satisfy `∑ D ^ (-l i) ≤ 1`, where `D`
is the size of the alphabet, then there is a prefix-free code with exactly these word lengths. -/
theorem kraft_converse {α ι : Type*} [Fintype α] [Nonempty α] [Fintype ι] (l : ι → ℕ)
    (h : ∑ i, (1 / (Fintype.card α : ℝ)) ^ l i ≤ 1) :
    ∃ c : ι → List α, Function.Injective c ∧ IsPrefixFree (Set.range c) ∧
      ∀ i, (c i).length = l i := by
  obtain ⟨c, h1, h2⟩ := exists_code_finset l Finset.univ h
  refine ⟨c, fun i j hij => h2 i (Finset.mem_univ _) j (Finset.mem_univ _) (hij ▸ List.prefix_refl _),
    ?_, fun i => h1 i (Finset.mem_univ _)⟩
  rintro _ ⟨i, rfl⟩ _ ⟨j, rfl⟩ hij
  rw [h2 i (Finset.mem_univ _) j (Finset.mem_univ _) hij]

/-- Entry 74, **Kraft-McMillan inequality** for a code given as a function on symbols; the version for
sets of words is in Mathlib. -/
theorem kraft_mcmillan {α ι : Type*} [Fintype α] [Nonempty α] [Fintype ι] {c : ι → List α}
    (hc : Function.Injective c)
    (h : IsPrefixFree (Set.range c) ∨ IsUniquelyDecodable (Set.range c)) :
    ∑ i, (1 / (Fintype.card α : ℝ)) ^ (c i).length ≤ 1 := by
  classical
  have e : ((Finset.univ.image c : Finset (List α)) : Set (List α)) = Set.range c := by simp
  have h1 : ∑ w ∈ Finset.univ.image c, (1 / (Fintype.card α : ℝ)) ^ w.length ≤ 1 := by
    rcases h with h | h
    · exact (e ▸ h : IsPrefixFree _).finsetSum_one_div_card_pow_length_le_one
    · exact (e ▸ h : IsUniquelyDecodable _).finsetSum_one_div_card_pow_length_le_one
  rwa [Finset.sum_image fun _ _ _ _ h => hc h] at h1

/-! ### Huffman's algorithm -/

/-- Binary code trees with symbols at the leaves. -/
inductive Tree (α : Type*)
  | leaf (a : α)
  | node (l r : Tree α)

namespace Tree

variable {α K : Type*}

/-- The symbols at the leaves. -/
def symbols : Tree α → List α
  | leaf a => [a]
  | node l r => l.symbols ++ r.symbols

/-- The code word of a symbol: the path from the root, `false` for left and `true` for right. -/
def code [DecidableEq α] : Tree α → α → List Bool
  | leaf _, _ => []
  | node l r, a => if a ∈ l.symbols then false :: l.code a else true :: r.code a

theorem symbols_ne_nil : ∀ t : Tree α, t.symbols ≠ []
  | leaf a => by simp [symbols]
  | node l r => by simp [symbols, symbols_ne_nil l]

theorem code_prefix [DecidableEq α] {t : Tree α} (ht : t.symbols.Nodup) {a b : α}
    (ha : a ∈ t.symbols) (hb : b ∈ t.symbols) (h : t.code a <+: t.code b) : a = b := by
  induction t with
  | leaf c => simp_all [symbols]
  | node l r hl hr =>
    rw [symbols, List.nodup_append] at ht
    rw [symbols, List.mem_append] at ha hb
    rw [code, code] at h
    split_ifs at h with h1 h2 h2
    · exact hl ht.1 h1 h2 (List.cons_prefix_cons.1 h).2
    · exact absurd (List.cons_prefix_cons.1 h).1 (by simp)
    · exact absurd (List.cons_prefix_cons.1 h).1 (by simp)
    · exact hr ht.2.1 (ha.resolve_left h1) (hb.resolve_left h2) (List.cons_prefix_cons.1 h).2

variable [CommRing K] [LinearOrder K] [IsStrictOrderedRing K]

/-- The total weight of the leaves. -/
def weight (w : α → K) (t : Tree α) : K := (t.symbols.map w).sum

/-- The sum of the weights of the inner nodes. -/
def innerCost (w : α → K) : Tree α → K
  | leaf _ => 0
  | node l r => l.innerCost w + r.innerCost w + (l.weight w + r.weight w)

omit [LinearOrder K] [IsStrictOrderedRing K] in
theorem sum_code_eq [DecidableEq α] (w : α → K) {t : Tree α} (ht : t.symbols.Nodup) :
    (t.symbols.map fun a => w a * (t.code a).length).sum = t.innerCost w := by
  induction t with
  | leaf a => simp [symbols, code, innerCost]
  | node l r hl hr =>
    rw [symbols, List.nodup_append] at ht
    have e1 : (l.symbols.map fun a => w a * ((node l r).code a).length) =
        l.symbols.map fun a => w a * (l.code a).length + w a :=
      List.map_congr_left fun a ha => by simp [code, ha]; ring
    have e2 : (r.symbols.map fun a => w a * ((node l r).code a).length) =
        r.symbols.map fun a => w a * (r.code a).length + w a :=
      List.map_congr_left fun a ha => by
        have : a ∉ l.symbols := fun h => ht.2.2 a h a ha rfl
        simp [code, this]; ring
    rw [symbols, List.map_append, List.sum_append, e1, e2, List.sum_map_add, List.sum_map_add,
      hl ht.1, hr ht.2.1, innerCost, weight, weight]
    ring

end Tree

section Algorithm

variable {α K : Type*} [CommRing K] [LinearOrder K]

/-- Compare weighted trees by their weights. -/
abbrev Le (x y : K × Tree α) : Prop := x.1 ≤ y.1

/-- The main loop, on a list of weighted trees in increasing order of weight: as long as there are two
trees, join the two lightest and insert the result at its place. -/
def build : List (K × Tree α) → Option (Tree α)
  | [] => none
  | [t] => some t.2
  | t :: u :: ts => build (ts.orderedInsert Le (t.1 + u.1, .node t.2 u.2))
  termination_by ts => ts.length
  decreasing_by simp [List.orderedInsert_length]

/-- **Huffman's algorithm** for the symbols `as` with weights `w`. -/
def huffman (w : α → K) (as : List α) : Option (Tree α) :=
  build ((as.map fun a => (w a, Tree.leaf a)).insertionSort Le)

/-- The Huffman code of a symbol. -/
def huffmanCode [DecidableEq α] (w : α → K) (as : List α) (a : α) : List Bool :=
  ((huffman w as).map fun t => t.code a).getD []

theorem build_isSome : ∀ ts : List (K × Tree α), ts ≠ [] → (build ts).isSome
  | [], h => absurd rfl h
  | [t], _ => by simp [build]
  | t :: u :: ts, _ => by
    rw [build]
    exact build_isSome _ (List.ne_nil_of_length_pos (by simp [List.orderedInsert_length]))
  termination_by ts => ts.length
  decreasing_by simp [List.orderedInsert_length]

/-- All symbols of a list of weighted trees. -/
def allSymbols (ts : List (K × Tree α)) : List α := ts.flatMap fun t => t.2.symbols

theorem build_symbols : ∀ (ts : List (K × Tree α)) (t : Tree α), build ts = some t →
    t.symbols.Perm (allSymbols ts)
  | [], t, h => by simp [build] at h
  | [u], t, h => by
    simp only [build, Option.some.injEq] at h
    simp [allSymbols, h]
  | u :: v :: ts, t, h => by
    rw [build] at h
    refine (build_symbols _ t h).trans ?_
    refine ((List.perm_orderedInsert Le _ ts).flatMap_right _).trans ?_
    simp [allSymbols, Tree.symbols]
  termination_by ts => ts.length
  decreasing_by simp [List.orderedInsert_length]

end Algorithm

/-! ### Optimality -/

section Optimality

variable {α K : Type*} [CommRing K] [LinearOrder K] [IsStrictOrderedRing K]

/-- The binary Kraft sum of a multiset of pairs (weight, length). -/
def kraft (M : Multiset (K × ℕ)) : ℚ := (M.map fun p => (1 / 2 : ℚ) ^ p.2).sum

/-- The weighted total length. -/
def total (M : Multiset (K × ℕ)) : K := (M.map fun p => p.1 * (p.2 : K)).sum

omit [CommRing K] [LinearOrder K] [IsStrictOrderedRing K] in
@[simp] theorem kraft_cons (p : K × ℕ) (M) : kraft (p ::ₘ M) = (1 / 2) ^ p.2 + kraft M := by
  simp [kraft]

omit [LinearOrder K] [IsStrictOrderedRing K] in
@[simp] theorem total_cons (p : K × ℕ) (M) : total (p ::ₘ M) = p.1 * p.2 + total M := by
  simp [total]

/-- Exchange argument: the lengths can be permuted so that the two smallest weights get the two largest
lengths, without raising the total. -/
theorem exchange {x y : K} (hxy : x ≤ y) (a b : ℕ) (R : Multiset (K × ℕ)) :
    (∀ p ∈ R, y ≤ p.1) → ∃ (a' b' : ℕ) (R' : Multiset (K × ℕ)),
      R'.map Prod.fst = R.map Prod.fst ∧ b' ≤ a' ∧ (∀ p ∈ R', p.2 ≤ b') ∧
      (1 / 2 : ℚ) ^ a' + (1 / 2) ^ b' + kraft R' = (1 / 2) ^ a + (1 / 2) ^ b + kraft R ∧
      x * a' + y * b' + total R' ≤ x * a + y * b + total R := by
  have swap : ∀ {u v : K} {m n : ℕ}, u ≤ v → m ≤ n → u * n + v * m ≤ u * m + v * n := by
    intro u v m n h1 h2
    have h2 : (m : K) ≤ n := by exact_mod_cast h2
    nlinarith [mul_nonneg (sub_nonneg.2 h1) (sub_nonneg.2 h2)]
  induction R using Multiset.induction_on with
  | empty =>
    intro _
    rcases le_total b a with h | h
    · exact ⟨a, b, 0, rfl, h, by simp, rfl, le_rfl⟩
    · exact ⟨b, a, 0, rfl, h, by simp, by ring, by linarith [swap hxy h]⟩
  | cons p R ih =>
    intro hR
    obtain ⟨z, c⟩ := p
    have hz : y ≤ z := hR (z, c) (Multiset.mem_cons_self _ _)
    obtain ⟨a', b', R', h1, h2, h3, h4, h5⟩ := ih fun q hq => hR q (Multiset.mem_cons_of_mem hq)
    rcases le_or_gt c b' with hc | hc
    · refine ⟨a', b', (z, c) ::ₘ R', by simp [h1], h2, ?_, ?_, ?_⟩
      · intro q hq
        rcases Multiset.mem_cons.1 hq with rfl | hq
        exacts [hc, h3 q hq]
      · simp only [kraft_cons]; linarith
      · simp only [total_cons]; linarith
    rcases le_or_gt c a' with hc' | hc'
    · refine ⟨a', c, (z, b') ::ₘ R', by simp [h1], hc', ?_, ?_, ?_⟩
      · intro q hq
        rcases Multiset.mem_cons.1 hq with rfl | hq
        exacts [hc.le, (h3 q hq).trans hc.le]
      · simp only [kraft_cons]; linarith
      · simp only [total_cons]; linarith [swap hz hc.le]
    · refine ⟨c, a', (z, b') ::ₘ R', by simp [h1], hc'.le, ?_, ?_, ?_⟩
      · intro q hq
        rcases Multiset.mem_cons.1 hq with rfl | hq
        exacts [h2, (h3 q hq).trans h2]
      · simp only [kraft_cons]; linarith
      · simp only [total_cons]; linarith [swap hz h2, swap (hxy.trans hz) hc'.le, swap hxy hc'.le,
          swap hz hc.le, swap hxy h2]

omit [CommRing K] [LinearOrder K] [IsStrictOrderedRing K] in
theorem kraft_mul_pow {b : ℕ} (R : Multiset (K × ℕ)) :
    (∀ p ∈ R, p.2 ≤ b) → ∃ k : ℕ, kraft R * 2 ^ b = k := by
  induction R using Multiset.induction_on with
  | empty => exact fun _ => ⟨0, by simp [kraft]⟩
  | cons p R ih =>
    intro h
    obtain ⟨k, hk⟩ := ih fun q hq => h q (Multiset.mem_cons_of_mem hq)
    have hp := h p (Multiset.mem_cons_self _ _)
    refine ⟨2 ^ (b - p.2) + k, ?_⟩
    rw [kraft_cons, add_mul, hk]
    push_cast
    rw [pow_sub₀ _ (by norm_num) hp, one_div, inv_pow]
    ring

omit [CommRing K] [LinearOrder K] [IsStrictOrderedRing K] in
/-- If one length exceeds all others, it can be lowered to the next largest. -/
theorem shorten {a b : ℕ} (hba : b ≤ a) {R : Multiset (K × ℕ)} (hR : ∀ p ∈ R, p.2 ≤ b)
    (h : (1 / 2 : ℚ) ^ a + (1 / 2) ^ b + kraft R ≤ 1) : (1 / 2 : ℚ) ^ b + (1 / 2) ^ b + kraft R ≤ 1 := by
  rcases hba.eq_or_lt with rfl | hlt
  · exact h
  obtain ⟨k, hk⟩ := kraft_mul_pow R hR
  have h2 : (0 : ℚ) < 2 ^ b := by positivity
  have h3 : (1 / 2 : ℚ) ^ b * 2 ^ b = 1 := by rw [← mul_pow]; norm_num
  have h4 : (0 : ℚ) < (1 / 2) ^ a := by positivity
  have h5 : (k : ℚ) + 1 < 2 ^ b := by nlinarith
  have h6 : k + 1 < 2 ^ b := by exact_mod_cast h5
  have h7 : (k : ℚ) + 2 ≤ 2 ^ b := by exact_mod_cast h6
  by_contra hcon
  push Not at hcon
  nlinarith

/-- The tree built from a sorted list is at least as good as any lengths that satisfy Kraft's inequality. -/
theorem build_optimal (w : α → K) : ∀ (ts : List (K × Tree α)) (t : Tree α), build ts = some t →
    ts.Pairwise Le → (∀ u ∈ ts, u.1 = u.2.weight w) → (∀ u ∈ ts, 0 ≤ u.1) →
    ∀ M : Multiset (K × ℕ), M.map Prod.fst = ((ts.map Prod.fst : List K) : Multiset K) → kraft M ≤ 1 →
      t.innerCost w ≤ (ts.map fun u => u.2.innerCost w).sum + total M
  | [], t, h => by simp [build] at h
  | [u], t, h => by
    intro _ _ h0 M hM _
    simp only [build, Option.some.injEq] at h
    subst h
    have : 0 ≤ total M := by
      refine Multiset.sum_nonneg fun x hx => ?_
      obtain ⟨p, hp, rfl⟩ := Multiset.mem_map.1 hx
      have : p.1 ∈ M.map Prod.fst := Multiset.mem_map_of_mem _ hp
      rw [hM] at this
      have : p.1 = u.1 := by simpa using this
      exact mul_nonneg (this ▸ h0 u (by simp)) (Nat.cast_nonneg _)
    simpa using this
  | u :: v :: ts, t, h => by
    intro hs hw h0 M hM hK
    rw [build] at h
    rw [List.pairwise_cons, List.pairwise_cons] at hs
    have huv : u.1 ≤ v.1 := hs.1 v (by simp)
    -- split the lengths of the two lightest trees off
    simp only [List.map_cons, ← Multiset.cons_coe] at hM
    obtain ⟨p, hp, hp1, hM1⟩ := (Multiset.map_eq_cons Prod.fst M _ _).2 hM
    obtain ⟨q, hq, hq1, hM2⟩ := (Multiset.map_eq_cons Prod.fst _ _ _).2 hM1
    set R := (M.erase p).erase q with hRdef
    have hMR : M = p ::ₘ q ::ₘ R := by rw [hRdef, Multiset.cons_erase hq, Multiset.cons_erase hp]
    have hR : ∀ r ∈ R, v.1 ≤ r.1 := by
      intro r hr
      have : r.1 ∈ R.map Prod.fst := Multiset.mem_map_of_mem _ hr
      rw [hM2, Multiset.mem_coe, List.mem_map] at this
      obtain ⟨x, hx, e⟩ := this
      exact e ▸ hs.2.1 x hx
    obtain ⟨a, b, R', h1, h2, h3, h4, h5⟩ := exchange huv p.2 q.2 R hR
    have hK' : (1 / 2 : ℚ) ^ a + (1 / 2) ^ b + kraft R' ≤ 1 := by
      rw [h4]
      rw [hMR, kraft_cons, kraft_cons] at hK
      linarith
    have hK2 := shorten h2 h3 hK'
    have hkr : 0 ≤ kraft R' := Multiset.sum_nonneg fun x hx => by
      obtain ⟨r, -, rfl⟩ := Multiset.mem_map.1 hx; positivity
    obtain ⟨b, rfl⟩ : ∃ n, b = n + 1 := by
      rcases b with _ | b
      · norm_num at hK2; linarith
      · exact ⟨b, rfl⟩
    have ih := build_optimal w _ t h
      ((List.Pairwise.orderedInsert (r := Le) _ _ hs.2.2))
      (fun x hx => by
        rcases (List.mem_orderedInsert Le).1 hx with rfl | hx
        · simp [Tree.weight, Tree.symbols, hw u (by simp), hw v (by simp)]
        · exact hw x (by simp [hx]))
      (fun x hx => by
        rcases (List.mem_orderedInsert Le).1 hx with rfl | hx
        · exact add_nonneg (h0 u (by simp)) (h0 v (by simp))
        · exact h0 x (by simp [hx]))
      ((u.1 + v.1, b) ::ₘ R')
      (by
        rw [Multiset.map_cons, h1, hM2, Multiset.cons_coe, Multiset.coe_eq_coe]
        exact ((List.perm_orderedInsert Le (u.1 + v.1, Tree.node u.2 v.2) ts).map Prod.fst).symm)
      (by
        rw [kraft_cons]
        have : (1 / 2 : ℚ) ^ b = (1 / 2) ^ (b + 1) + (1 / 2) ^ (b + 1) := by ring
        change (1 / 2 : ℚ) ^ b + kraft R' ≤ 1
        rw [this]; exact hK2)
    have e1 : ((ts.orderedInsert Le (u.1 + v.1, Tree.node u.2 v.2)).map fun u => u.2.innerCost w).sum =
        (u.2.innerCost w + v.2.innerCost w + (u.1 + v.1)) + (ts.map fun u => u.2.innerCost w).sum := by
      rw [((List.perm_orderedInsert Le (u.1 + v.1, Tree.node u.2 v.2) ts).map _).sum_eq]
      simp [Tree.innerCost, hw u (by simp), hw v (by simp)]
    rw [e1, total_cons] at ih
    rw [hMR, total_cons, total_cons, hp1, hq1]
    have h6 : u.1 * ((b + 1 : ℕ) : K) ≤ u.1 * (a : K) :=
      mul_le_mul_of_nonneg_left (by exact_mod_cast h2) (h0 u (by simp))
    simp only [List.map_cons, List.sum_cons]
    push_cast at h5 h6 ih ⊢
    linarith
  termination_by ts => ts.length
  decreasing_by simp [List.orderedInsert_length]

variable [Fintype α] [DecidableEq α]

theorem huffman_spec [Nonempty α] (w : α → K) :
    ∃ t, huffman w Finset.univ.toList = some t ∧ t.symbols.Perm (Finset.univ : Finset α).toList := by
  have h1 : (Finset.univ : Finset α).toList ≠ [] := by simp
  have h2 := build_isSome (((Finset.univ : Finset α).toList.map fun a => (w a, Tree.leaf a)).insertionSort
    Le) (fun e => h1 (by
      have := (List.perm_insertionSort Le ((Finset.univ : Finset α).toList.map
        fun a => (w a, Tree.leaf a))).length_eq
      rw [e] at this
      exact List.length_eq_zero_iff.1 (by simpa using this.symm)))
  obtain ⟨t, ht⟩ := Option.isSome_iff_exists.1 h2
  refine ⟨t, ht, (build_symbols _ t ht).trans
    (((List.perm_insertionSort Le _).flatMap_right _).trans ?_)⟩
  rw [List.flatMap_map]
  simp [Tree.symbols]

/-- Entry 74, **Huffman's algorithm yields a prefix-free code** that distinguishes all symbols. -/
theorem huffmanCode_prefixFree [Nonempty α] (w : α → K) :
    Function.Injective (huffmanCode w (Finset.univ : Finset α).toList) ∧
      IsPrefixFree (Set.range (huffmanCode w (Finset.univ : Finset α).toList)) := by
  obtain ⟨t, ht, hp⟩ := huffman_spec w
  have hn : t.symbols.Nodup := hp.nodup_iff.2 (Finset.nodup_toList _)
  have hm : ∀ a, a ∈ t.symbols := fun a => hp.mem_iff.2 (by simp)
  have e : huffmanCode w (Finset.univ : Finset α).toList = t.code := by
    funext a; simp [huffmanCode, ht]
  rw [e]
  refine ⟨fun a b h => Tree.code_prefix hn (hm a) (hm b) (h ▸ List.prefix_refl _), ?_⟩
  rintro _ ⟨a, rfl⟩ _ ⟨b, rfl⟩ h
  rw [Tree.code_prefix hn (hm a) (hm b) h]

/-- Entry 74, **optimality of Huffman's code**: for nonnegative symbol weights, no binary code that is
prefix-free, or only uniquely decodable, has a smaller weighted code length than the one computed by
Huffman's algorithm. -/
theorem huffman_optimal [Nonempty α] (w : α → K) (hw : ∀ a, 0 ≤ w a) {c : α → List Bool}
    (hc : Function.Injective c)
    (h : IsPrefixFree (Set.range c) ∨ IsUniquelyDecodable (Set.range c)) :
    ∑ a, w a * ((huffmanCode w (Finset.univ : Finset α).toList a).length : K) ≤
      ∑ a, w a * ((c a).length : K) := by
  obtain ⟨t, ht, hp⟩ := huffman_spec w
  have hn : t.symbols.Nodup := hp.nodup_iff.2 (Finset.nodup_toList _)
  have e : huffmanCode w (Finset.univ : Finset α).toList = t.code := by
    funext a; simp [huffmanCode, ht]
  let M : Multiset (K × ℕ) := (Finset.univ : Finset α).val.map fun a => (w a, (c a).length)
  have hperm := List.perm_insertionSort Le ((Finset.univ : Finset α).toList.map
    fun a => (w a, Tree.leaf a))
  have hK : kraft M ≤ 1 := by
    have h1 := kraft_mcmillan hc h
    have h2 : kraft M = ∑ a, (1 / 2 : ℚ) ^ (c a).length := by
      rw [kraft, Multiset.map_map]; rfl
    rw [h2]
    have h3 : ((∑ a, (1 / 2 : ℚ) ^ (c a).length : ℚ) : ℝ) ≤ 1 := by
      push_cast
      simpa using h1
    exact_mod_cast h3
  have hmem : ∀ u ∈ ((Finset.univ : Finset α).toList.map fun a => (w a, Tree.leaf a)).insertionSort Le,
      ∃ a, u = (w a, Tree.leaf a) := fun u hu => by
    obtain ⟨a, -, rfl⟩ := List.mem_map.1 (hperm.mem_iff.1 hu)
    exact ⟨a, rfl⟩
  have key := build_optimal w _ t ht (List.pairwise_insertionSort Le _)
    (fun u hu => by obtain ⟨a, rfl⟩ := hmem u hu; simp [Tree.weight, Tree.symbols])
    (fun u hu => by obtain ⟨a, rfl⟩ := hmem u hu; exact hw a) M
    (by
      rw [Multiset.coe_eq_coe.2 (hperm.map Prod.fst), List.map_map, ← Multiset.map_coe,
        Finset.coe_toList, Multiset.map_map]
      rfl) hK
  have hzero : ((((Finset.univ : Finset α).toList.map fun a => (w a, Tree.leaf a)).insertionSort
      Le).map fun u => u.2.innerCost w).sum = 0 := by
    refine List.sum_eq_zero fun x hx => ?_
    obtain ⟨u, hu, rfl⟩ := List.mem_map.1 hx
    obtain ⟨a, rfl⟩ := hmem u hu
    rfl
  have hl : ∑ a, w a * ((t.code a).length : K) = t.innerCost w := by
    rw [← Tree.sum_code_eq w hn, (hp.map _).sum_eq, Finset.sum_map_toList]
  have hr : total M = ∑ a, w a * ((c a).length : K) := by
    rw [total, Multiset.map_map]; rfl
  rw [e, hl, ← hr]
  linarith

end Optimality

end Discipline.Huffman
