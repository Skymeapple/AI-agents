import Mathlib.Dynamics.PeriodicPts.Lemmas
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.Compact
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Algebra.Order.Archimedean.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Push

/-! # Sharkovskii's theorem

The proof follows Burns and Hasselblatt: a shortest chain of orbit points spiralling away from a fixed point gives loops of
intervals that cover each other. -/

open Set Function

namespace Thousand.Sharkovskii

/-! ## Loops of intervals -/

/-- An interval contained in the image of `[a, b]` is exactly the image of a subinterval. -/
lemma exists_exact {g : ℝ → ℝ} {a b k l : ℝ} (hg : ContinuousOn g (Icc a b)) (hkl : k ≤ l) (h : Icc k l ⊆ g '' Icc a b) :
    ∃ a' b', a' ≤ b' ∧ Icc a' b' ⊆ Icc a b ∧ g '' Icc a' b' = Icc k l := by
  obtain ⟨u, hu, hgu⟩ := h (left_mem_Icc.2 hkl)
  obtain ⟨v, hv, hgv⟩ := h (right_mem_Icc.2 hkl)
  -- the statement for a function with `g u = k`, `g v = l`, `u ≤ v`
  have key : ∀ (g : ℝ → ℝ) (u v k l : ℝ), u ≤ v → k ≤ l → ContinuousOn g (Icc u v) → g u = k → g v = l →
      ∃ a' b', a' ≤ b' ∧ Icc a' b' ⊆ Icc u v ∧ g '' Icc a' b' = Icc k l := by
    intro g u v k l huv hkl hc hgu hgv
    have hA : IsCompact (Icc u v ∩ g ⁻¹' {k}) := isCompact_Icc.of_isClosed_subset
      (hc.preimage_isClosed_of_isClosed isClosed_Icc isClosed_singleton) inter_subset_left
    obtain ⟨a', ⟨ha', hga'⟩, hamax⟩ := hA.exists_isGreatest ⟨u, left_mem_Icc.2 huv, hgu⟩
    have hga' : g a' = k := hga'
    have hsub1 : Icc a' v ⊆ Icc u v := Icc_subset_Icc_left ha'.1
    have hB : IsCompact (Icc a' v ∩ g ⁻¹' {l}) := isCompact_Icc.of_isClosed_subset
      ((hc.mono hsub1).preimage_isClosed_of_isClosed isClosed_Icc isClosed_singleton) inter_subset_left
    obtain ⟨b', ⟨hb', hgb'⟩, hbmin⟩ := hB.exists_isLeast ⟨v, right_mem_Icc.2 ha'.2, hgv⟩
    have hgb' : g b' = l := hgb'
    have hsub2 : Icc a' b' ⊆ Icc u v := (Icc_subset_Icc_right hb'.2).trans hsub1
    refine ⟨a', b', hb'.1, hsub2, Subset.antisymm ?_ ?_⟩
    · rintro _ ⟨t, ht, rfl⟩
      constructor
      · by_contra hlt
        push Not at hlt
        obtain ⟨s, hs, hgs⟩ := intermediate_value_Icc ht.2 (hc.mono ((Icc_subset_Icc_left ht.1).trans hsub2))
          ⟨hlt.le, by rw [hgb']; exact hkl⟩
        have h1 : s ≤ a' := hamax ⟨hsub2 ⟨ht.1.trans hs.1, hs.2⟩, hgs⟩
        have h2 : s = t := le_antisymm (h1.trans ht.1) hs.1
        rw [← h2, hgs] at hlt; exact lt_irrefl _ hlt
      · by_contra hlt
        push Not at hlt
        obtain ⟨s, hs, hgs⟩ := intermediate_value_Icc ht.1 (hc.mono ((Icc_subset_Icc_right ht.2).trans hsub2))
          ⟨by rw [hga']; exact hkl, hlt.le⟩
        have h1 : b' ≤ s := hbmin ⟨⟨hs.1, hs.2.trans (ht.2.trans hb'.2)⟩, hgs⟩
        have h2 : s = t := le_antisymm hs.2 (ht.2.trans h1)
        rw [← h2, hgs] at hlt; exact lt_irrefl _ hlt
    · have := intermediate_value_Icc hb'.1 (hc.mono hsub2)
      rwa [hga', hgb'] at this
  rcases le_total u v with huv | huv
  · obtain ⟨a', b', h1, h2, h3⟩ := key g u v k l huv hkl (hg.mono (Icc_subset_Icc hu.1 hv.2)) hgu hgv
    exact ⟨a', b', h1, h2.trans (Icc_subset_Icc hu.1 hv.2), h3⟩
  · obtain ⟨a', b', h1, h2, h3⟩ := key (fun t => -g t) v u (-l) (-k) huv (by linarith)
      (hg.mono (Icc_subset_Icc hv.1 hu.2)).neg (by simp [hgv]) (by simp [hgu])
    refine ⟨a', b', h1, h2.trans (Icc_subset_Icc hv.1 hu.2), ?_⟩
    have h4 := congrArg (fun S => (fun t : ℝ => -t) '' S) h3
    simp only [image_image, neg_neg, image_neg_Icc] at h4
    exact h4

variable {X : Set ℝ} {f : ℝ → ℝ}

/-- A point with a prescribed itinerary through intervals that cover each other. -/
lemma itinerary (hX : ContinuousOn f X) (hm : MapsTo f X X) {I : ℕ → Set ℝ} (hI : ∀ i, ∃ u v, u ≤ v ∧ I i = Icc u v)
    (hIX : ∀ i, I i ⊆ X) (l : ℕ) (hcov : ∀ i < l, I (i + 1) ⊆ f '' I i) :
    ∃ a b, a ≤ b ∧ Icc a b ⊆ I 0 ∧ (∀ i ≤ l, ∀ x ∈ Icc a b, f^[i] x ∈ I i) ∧ f^[l] '' Icc a b = I l := by
  induction l with
  | zero =>
    obtain ⟨u, v, huv, h⟩ := hI 0
    exact ⟨u, v, huv, h.ge, fun i hi x hx => by rw [Nat.le_zero.1 hi, h]; exact hx, by rw [h]; exact image_id _⟩
  | succ l ih =>
    obtain ⟨a, b, hab, h0, h1, h2⟩ := ih fun i hi => hcov i (by omega)
    obtain ⟨u, v, huv, h⟩ := hI (l + 1)
    have h3 : Icc u v ⊆ f^[l + 1] '' Icc a b := by
      rw [← h, iterate_succ', image_comp, h2]; exact hcov l (Nat.lt_succ_self l)
    obtain ⟨a', b', hab', hs, he⟩ := exists_exact ((hX.iterate hm (l + 1)).mono (h0.trans (hIX 0))) huv h3
    refine ⟨a', b', hab', hs.trans h0, fun i hi x hx => ?_, by rw [he, h]⟩
    rcases Nat.lt_succ_iff_lt_or_eq.1 (Nat.lt_succ_of_le hi) with h4 | rfl
    · exact h1 i (Nat.lt_succ_iff.1 h4) x (hs hx)
    · rw [h, ← he]; exact mem_image_of_mem _ hx

/-- A loop of intervals contains a periodic point following it. -/
lemma loop (hX : ContinuousOn f X) (hm : MapsTo f X X) {I : ℕ → Set ℝ} (hI : ∀ i, ∃ u v, u ≤ v ∧ I i = Icc u v)
    (hIX : ∀ i, I i ⊆ X) (l : ℕ) (hcov : ∀ i < l, I (i + 1) ⊆ f '' I i) (hl : I l = I 0) :
    ∃ y, f^[l] y = y ∧ ∀ i ≤ l, f^[i] y ∈ I i := by
  obtain ⟨a, b, hab, h0, h1, h2⟩ := itinerary hX hm hI hIX l hcov
  have hc : ContinuousOn (fun t => f^[l] t - t) (Icc a b) :=
    ((hX.iterate hm l).mono (h0.trans (hIX 0))).sub continuousOn_id
  have hsub : Icc a b ⊆ f^[l] '' Icc a b := by rw [h2, hl]; exact h0
  obtain ⟨u, hu, hfu⟩ := hsub (left_mem_Icc.2 hab)
  obtain ⟨v, hv, hfv⟩ := hsub (right_mem_Icc.2 hab)
  obtain ⟨y, hy, hy0⟩ := isPreconnected_Icc.intermediate_value hu hv hc
    (show (0 : ℝ) ∈ Icc (f^[l] u - u) (f^[l] v - v) from ⟨by rw [hfu]; linarith [hu.1], by rw [hfv]; linarith [hv.2]⟩)
  exact ⟨y, by simpa [sub_eq_zero] using hy0, fun i hi => h1 i hi y hy⟩

/-! ## Betweenness -/

lemma uIcc_trans {c a b d : ℝ} (h1 : a ∈ uIcc c b) (h2 : b ∈ uIcc c d) : a ∈ uIcc c d :=
  uIcc_subset_uIcc left_mem_uIcc h2 h1

lemma uIcc_trans_ne {c a b d : ℝ} (h1 : a ∈ uIcc c b) (h2 : b ∈ uIcc c d) (h : a ≠ b) : a ≠ d := by
  rw [mem_uIcc] at h1 h2
  grind

lemma uIcc_comparable {c a b d : ℝ} (hb : b ≠ c) (h1 : c ∈ uIcc a b) (h2 : c ∈ uIcc b d) : a ∈ uIcc c d ∨ d ∈ uIcc c a := by
  simp only [mem_uIcc] at *
  rcases lt_or_gt_of_ne hb with h | h
  · have ha : c ≤ a := by rcases h1 with h1 | h1 <;> linarith [h1.1, h1.2]
    have hd : c ≤ d := by rcases h2 with h2 | h2 <;> linarith [h2.1, h2.2]
    exact (le_total a d).imp (fun h => .inl ⟨ha, h⟩) fun h => .inl ⟨hd, h⟩
  · have ha : a ≤ c := by rcases h1 with h1 | h1 <;> linarith [h1.1, h1.2]
    have hd : d ≤ c := by rcases h2 with h2 | h2 <;> linarith [h2.1, h2.2]
    exact (le_total d a).imp (fun h => .inr ⟨h, ha⟩) fun h => .inr ⟨h, hd⟩

lemma uIcc_opposite {c a b d : ℝ} (hb : b ≠ c) (h1 : c ∈ uIcc a b) (h2 : b ∈ uIcc c d) : c ∈ uIcc a d := by
  rw [mem_uIcc] at *
  grind

lemma uIcc_opposite' {c a b d : ℝ} (h1 : c ∈ uIcc a b) (h2 : d ∈ uIcc c a) : c ∈ uIcc d b := by
  rw [mem_uIcc] at *
  grind

lemma uIcc_same {c a b d : ℝ} (hb : b ≠ c) (h1 : c ∈ uIcc a b) (h2 : c ∉ uIcc b d) : c ∈ uIcc a d := by
  rw [mem_uIcc] at *
  grind

lemma uIcc_sub_of_mem {c a b d : ℝ} (h1 : c ∈ uIcc a b) (h2 : d ∈ uIcc c a) : uIcc c d ⊆ uIcc a b :=
  uIcc_subset_uIcc h1 (uIcc_subset_uIcc h1 left_mem_uIcc h2)

/-- Points common to `[a, b]` and to `[c, d]`, where `d` is between `c` and `a`, and `a` between `c` and `b`. -/
lemma uIcc_inter {c a b d t : ℝ} (h1 : a ∈ uIcc c b) (h2 : d ∈ uIcc c a) (ht : t ∈ uIcc a b) (ht' : t ∈ uIcc c d) : t = a := by
  rw [mem_uIcc] at *
  grind

lemma uIcc_inter_opposite {c a b d t : ℝ} (ha : a ≠ c) (h1 : a ∈ uIcc c b) (h2 : c ∈ uIcc a d) (ht : t ∈ uIcc a b)
    (ht' : t ∈ uIcc c d) : t = a := by
  rw [mem_uIcc] at *
  grind

/-! ## The chain of orbit points -/

/-- A cycle `O` of `f` and a fixed point `c` between two neighbouring points `p`, `q` of the cycle. -/
structure Setting (X : Set ℝ) (f : ℝ → ℝ) (O : Set ℝ) (m : ℕ) (c p q : ℝ) : Prop where
  cont : ContinuousOn f X
  maps : MapsTo f X X
  conn : X.OrdConnected
  sub : O ⊆ X
  invariant : ∀ y ∈ O, f y ∈ O
  period : ∀ y ∈ O, minimalPeriod f y = m
  generated : ∀ T ⊆ O, p ∈ T → (∀ y ∈ T, f y ∈ T) → T = O
  card : ∃ F : Finset ℝ, (F : Set ℝ) = O ∧ F.card = m
  p_mem : p ∈ O
  q_mem : q ∈ O
  lt_c : p < c
  c_lt : c < q
  fixed : f c = c
  gap : ∀ y ∈ O, y ≤ p ∨ q ≤ y

namespace Setting

variable {O : Set ℝ} {m : ℕ} {c p q : ℝ}

lemma ne_c (S : Setting X f O m c p q) {y : ℝ} (hy : y ∈ O) : y ≠ c := by
  rcases S.gap y hy with h | h
  · exact (h.trans_lt S.lt_c).ne
  · exact (S.c_lt.trans_le h).ne'

lemma c_mem (S : Setting X f O m c p q) : c ∈ X := S.conn.out (S.sub S.p_mem) (S.sub S.q_mem) ⟨S.lt_c.le, S.c_lt.le⟩

lemma uIcc_sub (S : Setting X f O m c p q) {a b : ℝ} (ha : a ∈ X) (hb : b ∈ X) : uIcc a b ⊆ X := S.conn.uIcc_subset ha hb

lemma cover (S : Setting X f O m c p q) {a b : ℝ} (ha : a ∈ X) (hb : b ∈ X) : uIcc (f a) (f b) ⊆ f '' uIcc a b :=
  intermediate_value_uIcc (S.cont.mono (S.uIcc_sub ha hb))

/-- `p`, `q` are the points of the cycle nearest to `c`. -/
lemma nearest (S : Setting X f O m c p q) {a y : ℝ} (ha : a = p ∨ a = q) (hy : y ∈ O) (h : a ∈ uIcc c y ∨ y ∈ uIcc c a) :
    a ∈ uIcc c y := by
  have h1 := S.gap y hy
  have h2 := S.lt_c
  have h3 := S.c_lt
  simp only [mem_uIcc] at *
  rcases ha with rfl | rfl
  · refine .inr ⟨?_, h2.le⟩
    rcases h with (h | h) | (h | h) <;> rcases h1 with h1 | h1 <;> linarith [h.1, h.2]
  · refine .inl ⟨h3.le, ?_⟩
    rcases h with (h | h) | (h | h) <;> rcases h1 with h1 | h1 <;> linarith [h.1, h.2]

lemma gap_sub (S : Setting X f O m c p q) {a b : ℝ} (ha : a ∈ O) (hb : b ∈ O) (h : c ∈ uIcc a b) : uIcc p q ⊆ uIcc a b := by
  have h1 := S.gap a ha
  have h2 := S.gap b hb
  have h3 := S.lt_c
  have h4 := S.c_lt
  rw [mem_uIcc] at h
  refine uIcc_subset_uIcc ?_ ?_ <;> rw [mem_uIcc] <;> grind

/-- A step from `x` to a point `y` of the cycle between `c` and `f x`, where `x` and `f x` are on different sides of `c`. -/
def Step (f : ℝ → ℝ) (O : Set ℝ) (c x y : ℝ) : Prop := c ∈ uIcc x (f x) ∧ y ∈ O ∧ y ∈ uIcc c (f x)

/-- A chain of steps from the pair `p`, `q` to a point that stays on the same side of `c`. -/
structure Chain (f : ℝ → ℝ) (O : Set ℝ) (c p q : ℝ) (n : ℕ) (x : ℕ → ℝ) : Prop where
  pos : 1 ≤ n
  start0 : x 0 = p ∨ x 0 = q
  start1 : x 1 = p ∨ x 1 = q
  ne : x 0 ≠ x 1
  step : ∀ i, 1 ≤ i → i < n → Step f O c (x i) (x (i + 1))
  last : c ∉ uIcc (x n) (f (x n))

lemma mem_of_pq (S : Setting X f O m c p q) {a : ℝ} (ha : a = p ∨ a = q) : a ∈ O := by
  rcases ha with rfl | rfl
  exacts [S.p_mem, S.q_mem]

lemma Chain.mem (S : Setting X f O m c p q) {n : ℕ} {x : ℕ → ℝ} (h : Chain f O c p q n x) : ∀ i ≤ n, x i ∈ O := by
  intro i hi
  rcases i with _ | _ | i
  · exact S.mem_of_pq h.start0
  · exact S.mem_of_pq h.start1
  · exact (h.step (i + 1) (by omega) (by omega)).2.1

/-- If some point of the cycle stays on its side of `c`, there is a chain. -/
lemma exists_chain (S : Setting X f O m c p q) (hns : ∃ y ∈ O, c ∉ uIcc y (f y)) : ∃ n x, Chain f O c p q n x := by
  by_contra hcon
  push Not at hcon
  let T : Set ℝ := {y | y ∈ O ∧ ∃ n, ∃ x : ℕ → ℝ, 1 ≤ n ∧ (x 0 = p ∨ x 0 = q) ∧ (x 1 = p ∨ x 1 = q) ∧ x 0 ≠ x 1 ∧
    (∀ i, 1 ≤ i → i < n → Step f O c (x i) (x (i + 1))) ∧ x n = y}
  have hsw : ∀ y ∈ T, c ∈ uIcc y (f y) := by
    rintro y ⟨-, n, x, h1, h2, h3, h4, h5, rfl⟩
    by_contra h6
    exact hcon n x ⟨h1, h2, h3, h4, h5, h6⟩
  have hpq : p ≠ q := (S.lt_c.trans S.c_lt).ne
  have hT : T = O := by
    refine S.generated T (fun y hy => hy.1) ⟨S.p_mem, 1, fun i => if i = 0 then q else p, le_rfl, by simp, by simp,
      by simpa using hpq.symm, fun i h1 h2 => by omega, by simp⟩ fun y hy => ?_
    have hs := hsw y hy
    obtain ⟨hyO, n, x, h1, h2, h3, h4, h5, rfl⟩ := hy
    refine ⟨S.invariant _ hyO, n + 1, fun i => if i ≤ n then x i else f (x n), by omega, by simpa using h2,
      by simpa [h1] using h3, by simpa [h1] using h4, fun i hi hin => ?_, by simp⟩
    have h6 : i ≤ n := by omega
    simp only [h6, if_true]
    rcases Nat.lt_or_ge i n with h7 | h7
    · rw [if_pos (by omega)]; exact h5 i hi h7
    · obtain rfl : i = n := by omega
      rw [if_neg (by omega)]
      exact ⟨hs, S.invariant _ hyO, right_mem_uIcc⟩
  obtain ⟨y, hy, hy'⟩ := hns
  exact hy' (hsw y (hT ▸ hy))

/-- Properties of a shortest chain: it spirals outwards. -/
lemma exists_spiral (S : Setting X f O m c p q) (hns : ∃ y ∈ O, c ∉ uIcc y (f y)) (hp : c ∈ uIcc p (f p)) (hq : c ∈ uIcc q (f q)) :
    ∃ (N : ℕ) (x : ℕ → ℝ), uIcc (x 0) (x 1) = uIcc p q ∧ (∀ i ≤ N + 2, x i ∈ O) ∧
      (∀ i < N + 2, c ∈ uIcc (x i) (f (x i)) ∧ x (i + 1) ∈ uIcc c (f (x i))) ∧
      c ∉ uIcc (x (N + 2)) (f (x (N + 2))) ∧ ∀ i, i + 2 ≤ N + 2 → x i ∈ uIcc c (x (i + 2)) ∧ x i ≠ x (i + 2) := by
  classical
  have hex := S.exists_chain hns
  obtain ⟨x, hx⟩ := Nat.find_spec hex
  have hmin : ∀ k < Nat.find hex, ∀ y, ¬ Chain f O c p q k y := fun k hk y hy => Nat.find_min hex hk ⟨y, hy⟩
  set n := Nat.find hex with hn
  have hsw : ∀ a, a = p ∨ a = q → c ∈ uIcc a (f a) := by rintro a (rfl | rfl) <;> assumption
  have hn2 : 2 ≤ n := by
    rcases Nat.lt_or_ge 1 n with h | h
    · exact h
    · exfalso
      have h1 : n = 1 := le_antisymm h hx.pos
      have h2 := hx.last
      rw [h1] at h2
      exact h2 (hsw _ hx.start1)
  have hmem := hx.mem S
  have hpqc : ∀ a b, (a = p ∨ a = q) → (b = p ∨ b = q) → a ≠ b → c ∈ uIcc a b := by
    have h1 := S.lt_c.le
    have h2 := S.c_lt.le
    rintro a b (rfl | rfl) (rfl | rfl) hab
    · exact absurd rfl hab
    · exact mem_uIcc.2 (.inl ⟨h1, h2⟩)
    · exact mem_uIcc.2 (.inr ⟨h1, h2⟩)
    · exact absurd rfl hab
  have hstep : ∀ i < n, c ∈ uIcc (x i) (f (x i)) ∧ x (i + 1) ∈ uIcc c (f (x i)) := by
    intro i hi
    rcases Nat.eq_zero_or_pos i with rfl | h
    · have h1 := hsw _ hx.start0
      refine ⟨h1, S.nearest hx.start1 (S.invariant _ (hmem 0 (by omega))) ?_⟩
      have h2 := hpqc _ _ hx.start0 hx.start1 hx.ne
      rw [uIcc_comm] at h2
      exact uIcc_comparable (S.ne_c (hmem 0 (by omega))) h2 h1
    · exact ⟨(hx.step i h hi).1, (hx.step i h hi).2.2⟩
  have hopp : ∀ i < n, c ∈ uIcc (x i) (x (i + 1)) := fun i hi => by
    have h1 := uIcc_opposite' (c := c) (a := f (x i)) (b := x i) (d := x (i + 1)) (by rw [uIcc_comm]; exact (hstep i hi).1) (hstep i hi).2
    rwa [uIcc_comm] at h1
  refine ⟨n - 2, x, ?_, ?_⟩
  · rcases hx.start0 with h0 | h0 <;> rcases hx.start1 with h1 | h1
    · exact absurd (h0.trans h1.symm) hx.ne
    · rw [h0, h1]
    · rw [h0, h1, uIcc_comm]
    · exact absurd (h0.trans h1.symm) hx.ne
  rw [show n - 2 + 2 = n by omega]
  refine ⟨hmem, hstep, hx.last, fun j hj => ?_⟩
  by_contra hcon
  -- otherwise the chain can be shortened
  have hback : x (j + 2) ∈ uIcc c (x j) := by
    rcases uIcc_comparable (S.ne_c (hmem (j + 1) (by omega))) (hopp j (by omega)) (hopp (j + 1) (by omega)) with h | h
    · have h1 : x j = x (j + 2) := by
        by_contra h2; exact hcon ⟨h, h2⟩
      rw [← h1]; exact right_mem_uIcc
    · exact h
  have hnear : ∀ a, (a = p ∨ a = q) → x (j + 2) ∈ uIcc c a → x (j + 2) = a := fun a ha h1 => by
    have h2 := S.nearest ha (hmem (j + 2) hj) (.inr h1)
    by_contra h3
    exact uIcc_trans_ne h1 h2 h3 rfl
  rcases Nat.eq_zero_or_pos j with rfl | hj0
  · have h1 := hnear _ hx.start0 hback
    exact hmin (n - 1) (by omega) (fun i => x (i + 1)) ⟨by omega, hx.start1, by rw [h1]; exact hx.start0, by
      change x 1 ≠ x 2; rw [show x 2 = x 0 from h1]; exact hx.ne.symm, fun i h2 h3 => hx.step (i + 1) (by omega) (by omega), by
      simp only [show n - 1 + 1 = n by omega]; exact hx.last⟩
  · have h1 : (fun i => if i < j then x i else x (i + 2)) 1 = x 1 := by
      rcases Nat.lt_or_ge 1 j with h | h
      · simp only [h, if_true]
      · obtain rfl : j = 1 := by omega
        simpa using hnear _ hx.start1 hback
    have h0 : (fun i => if i < j then x i else x (i + 2)) 0 = x 0 := by simp [hj0]
    have hnj : ¬ n - 2 < j := by omega
    refine hmin (n - 2) (by omega) (fun i => if i < j then x i else x (i + 2)) ⟨?_, hx.start0.imp h0.trans h0.trans,
      hx.start1.imp h1.trans h1.trans, fun h => hx.ne (h0.symm.trans (h.trans h1)), fun i h2 h3 => ?_, ?_⟩
    · by_contra h4
      have h5 : n = 2 := by omega
      omega
    · rcases Nat.lt_trichotomy (i + 1) j with h4 | h4 | h4
      · simp only [h4, show i < j by omega, if_true]; exact hx.step i h2 (by omega)
      · have h5 := hx.step i h2 (by omega)
        simp only [show i < j by omega, if_true, show ¬ i + 1 < j by omega, if_false]
        refine ⟨h5.1, hmem _ (by omega), ?_⟩
        rw [h4]; rw [h4] at h5
        exact uIcc_trans hback h5.2.2
      · simp only [show ¬ i < j by omega, show ¬ i + 1 < j by omega, if_false]
        exact hx.step (i + 2) (by omega) (by omega)
    · simp only [hnj, if_false, show n - 2 + 2 = n by omega]; exact hx.last

set_option maxHeartbeats 1000000 in
/-- If some point of the cycle stays on its side of `c`, there are points of every even period and of every period `≥ m`. -/
lemma periods (S : Setting X f O m c p q) (hns : ∃ y ∈ O, c ∉ uIcc y (f y)) (hp : c ∈ uIcc p (f p)) (hq : c ∈ uIcc q (f q))
    {l : ℕ} (hl2 : 2 ≤ l) (hl : Even l ∨ m ≤ l) : ∃ y ∈ X, minimalPeriod f y = l := by
  obtain ⟨N, x, hx01, hmem, hstep, hlast, hout⟩ := S.exists_spiral hns hp hq
  have hX : ∀ i ≤ N + 2, x i ∈ X := fun i hi => S.sub (hmem i hi)
  have hc := S.c_mem
  have hopp : ∀ i < N + 2, c ∈ uIcc (x i) (x (i + 1)) := fun i hi => by
    have h1 := uIcc_opposite' (c := c) (a := f (x i)) (b := x i) (d := x (i + 1)) (by rw [uIcc_comm]; exact (hstep i hi).1) (hstep i hi).2
    rwa [uIcc_comm] at h1
  have hmono : ∀ k i, i + 2 * k ≤ N + 2 → x i ∈ uIcc c (x (i + 2 * k)) ∧ (0 < k → x i ≠ x (i + 2 * k)) := by
    intro k
    induction k with
    | zero => intro i _; exact ⟨right_mem_uIcc, fun h => absurd h (lt_irrefl _)⟩
    | succ k ih =>
      intro i hi
      have h1 := ih i (by omega)
      have h2 := hout (i + 2 * k) (by omega)
      rw [show i + 2 * (k + 1) = i + 2 * k + 2 by ring]
      refine ⟨uIcc_trans h1.1 h2.1, fun _ => ?_⟩
      rcases Nat.eq_zero_or_pos k with rfl | hk
      · simpa using h2.2
      · exact uIcc_trans_ne h1.1 h2.1 (h1.2 hk)
  have hopp' : ∀ k i, i + 2 * k + 1 ≤ N + 2 → c ∈ uIcc (x i) (x (i + 2 * k + 1)) := fun k i hi =>
    uIcc_opposite' (hopp (i + 2 * k) (by omega)) (hmono k i (by omega)).1
  -- the points of the chain are distinct
  have hcard : N + 3 ≤ m := by
    obtain ⟨F, hF, hFm⟩ := S.card
    rw [← hFm, ← Finset.card_range (N + 3)]
    refine Finset.card_le_card_of_injOn x (fun i hi => ?_) ?_
    · rw [hF]; exact hmem i (by have := Finset.mem_range.1 hi; omega)
    · have key : ∀ i j, i < j → j ≤ N + 2 → x i ≠ x j := by
        intro i j hij hj he
        obtain ⟨k, hk | hk⟩ : ∃ k, j = i + 2 * k ∨ j = i + 2 * k + 1 := ⟨(j - i) / 2, by omega⟩
        · subst hk; exact (hmono k i hj).2 (by omega) he
        · subst hk
          have h1 := hopp' k i hj
          rw [← he, uIcc_self, mem_singleton_iff] at h1
          exact S.ne_c (hmem i (by omega)) h1.symm
      intro i hi j hj he
      have hi := Finset.mem_range.1 hi
      have hj := Finset.mem_range.1 hj
      rcases Nat.lt_trichotomy i j with h | h | h
      · exact absurd he (key i j h (by omega))
      · exact h
      · exact absurd he.symm (key j i h (by omega))
  -- the coverings
  let M : Set ℝ := uIcc (x N) (x (N + 2))
  let J : Set ℝ := uIcc p q
  let C : ℕ → Set ℝ := fun j => uIcc c (x j)
  have hCC : ∀ j < N + 2, C (j + 1) ⊆ f '' C j := fun j hj => by
    refine Subset.trans ?_ (S.cover hc (hX j (by omega)))
    rw [S.fixed]; exact uIcc_subset_uIcc left_mem_uIcc (hstep j hj).2
  have hMC : M ⊆ C (N + 2) := uIcc_subset_uIcc (hout N le_rfl).1 right_mem_uIcc
  have hCM : M ⊆ f '' C (N + 1) := hMC.trans (hCC (N + 1) (by omega))
  have hfM : c ∈ uIcc (f (x N)) (f (x (N + 2))) := by
    have h1 : c ∈ uIcc (f (x N)) (x N) := by rw [uIcc_comm]; exact (hstep N (by omega)).1
    exact uIcc_same (S.ne_c (hmem (N + 2) le_rfl)) (uIcc_opposite (S.ne_c (hmem N (by omega))) h1 (hout N le_rfl).1) hlast
  have hMC' : ∀ j k, j + 2 * k = N + 1 → C j ⊆ f '' M := fun j k hjk => by
    refine Subset.trans ?_ (S.cover (hX N (by omega)) (hX (N + 2) le_rfl))
    refine uIcc_sub_of_mem hfM (uIcc_trans ?_ (hstep N (by omega)).2)
    have := (hmono k j (by omega)).1
    rwa [hjk] at this
  have hMJ : J ⊆ f '' M := (S.gap_sub (S.invariant _ (hmem N (by omega))) (S.invariant _ (hmem (N + 2) le_rfl)) hfM).trans
    (S.cover (hX N (by omega)) (hX (N + 2) le_rfl))
  have hJ : J = uIcc (x 0) (x 1) := hx01.symm
  have hJJ : J ⊆ f '' J := by
    have h1 : c ∈ uIcc (f (x 0)) (f (x 1)) := by
      have h2 := hopp 0 (by omega)
      have h3 := (hstep 0 (by omega)).1
      have h4 := (hstep 1 (by omega)).1
      have h5 : c ∈ uIcc (f (x 0)) (x 0) := by rw [uIcc_comm]; exact h3
      have h7 := S.ne_c (hmem 0 (by omega))
      have h8 := S.ne_c (hmem 1 (by omega))
      simp only [zero_add, mem_uIcc] at *
      rcases lt_or_gt_of_ne h7 with h | h <;> rcases h2 with h2 | h2 <;> rcases h3 with h3 | h3 <;> rcases h4 with h4 | h4 <;>
        first
        | exact .inl ⟨by linarith [h2.1, h2.2, h3.1, h3.2, h4.1, h4.2], by linarith [h2.1, h2.2, h3.1, h3.2, h4.1, h4.2]⟩
        | exact .inr ⟨by linarith [h2.1, h2.2, h3.1, h3.2, h4.1, h4.2], by linarith [h2.1, h2.2, h3.1, h3.2, h4.1, h4.2]⟩
        | (exfalso; rcases lt_or_gt_of_ne h8 with h | h <;> linarith [h2.1, h2.2, h3.1, h3.2, h4.1, h4.2])
    refine (S.gap_sub (S.invariant _ (hmem 0 (by omega))) (S.invariant _ (hmem 1 (by omega))) h1).trans ?_
    rw [hJ]; exact S.cover (hX 0 (by omega)) (hX 1 (by omega))
  have hCJ : C 1 ⊆ J := by rw [hJ]; exact uIcc_subset_uIcc (hopp 0 (by omega)) right_mem_uIcc
  -- intersections
  have hxN := S.ne_c (hmem N (by omega))
  have hMCi : ∀ j, j ≤ N + 1 → ∀ t ∈ M, t ∈ C j → t = x N := by
    intro j hj t ht ht'
    obtain ⟨k, hk | hk⟩ : ∃ k, N = j + 2 * k ∨ N + 1 = j + 2 * k := ⟨(N + 1 - j) / 2, by omega⟩
    · refine uIcc_inter (hout N le_rfl).1 ?_ ht ht'
      have := (hmono k j (by omega)).1
      rwa [← hk] at this
    · refine uIcc_inter_opposite hxN (hout N le_rfl).1 ?_ ht ht'
      have h1 := (hmono k j (by omega)).1
      rw [← hk] at h1
      have h2 := hopp N (by omega)
      rw [uIcc_comm] at h2 ⊢
      exact uIcc_opposite' h2 h1
  have hMJi : ∀ t ∈ M, t ∈ J → t = x N := by
    intro t ht ht'
    rw [hJ] at ht'
    rcases uIcc_subset_uIcc_union_uIcc (b := c) ht' with h | h
    · exact hMCi 0 (by omega) t ht (by rw [uIcc_comm] at h; exact h)
    · exact hMCi 1 (by omega) t ht h
  -- the intervals
  have hIuv : ∀ a b : ℝ, ∃ u v, u ≤ v ∧ uIcc a b = Icc u v := fun a b => ⟨a ⊓ b, a ⊔ b, inf_le_sup, rfl⟩
  have hCX : ∀ j ≤ N + 2, C j ⊆ X := fun j hj => S.uIcc_sub hc (hX j hj)
  have hMX : M ⊆ X := S.uIcc_sub (hX N (by omega)) (hX (N + 2) le_rfl)
  have hJX : J ⊆ X := S.uIcc_sub (S.sub S.p_mem) (S.sub S.q_mem)
  -- the conclusion from a loop
  have hfin : ∀ I : ℕ → Set ℝ, (∀ i, ∃ u v, u ≤ v ∧ I i = Icc u v) → (∀ i, I i ⊆ X) → (∀ i < l, I (i + 1) ⊆ f '' I i) →
      I 0 = M → I l = M → (∀ i, 0 < i → i < l → ∀ t ∈ M, t ∈ I i → t = x N) →
      (2 * m ≤ l → ∀ i, 0 < i → i < 4 → I i = J) → ∃ y ∈ X, minimalPeriod f y = l := by
    intro I h1 h2 h3 h4 h5 h6 h7
    obtain ⟨y, hy, hyI⟩ := loop S.cont S.maps h1 h2 l h3 (h5.trans h4.symm)
    have hyM : y ∈ M := by rw [← h4]; exact hyI 0 (Nat.zero_le _)
    refine ⟨y, hMX hyM, ?_⟩
    have hper : IsPeriodicPt f l y := hy
    have hd0 := hper.minimalPeriod_pos (by omega)
    by_contra hne
    have hdl : minimalPeriod f y < l := lt_of_le_of_ne (hper.minimalPeriod_le (by omega)) hne
    have h8 := hyI _ hdl.le
    rw [iterate_minimalPeriod] at h8
    have hyN := h6 _ hd0 hdl y hyM h8
    have hyO : y ∈ O := hyN ▸ hmem N (by omega)
    have hdm := S.period y hyO
    -- three consecutive points of the cycle in `{p, q}`
    have hO : ∀ i, f^[i] y ∈ O := fun i => by
      induction i with
      | zero => exact hyO
      | succ i ih => rw [iterate_succ_apply']; exact S.invariant _ ih
    have hdvd : m ∣ l := hdm ▸ hper.minimalPeriod_dvd
    have hl2m : 2 * m ≤ l := by
      obtain ⟨k, hk⟩ := hdvd
      have : 2 ≤ k := by
        by_contra hk2
        have : k = 0 ∨ k = 1 := by omega
        rcases this with rfl | rfl <;> omega
      rw [hk]; nlinarith
    have h9 := h7 hl2m
    have hpq : ∀ i, 0 < i → i < 4 → f^[i] y = p ∨ f^[i] y = q := fun i hi hi4 => by
      have h10 := hyI i (by omega)
      rw [h9 i hi hi4] at h10
      have h11 := S.gap _ (hO i)
      have h12 : p ≤ q := (S.lt_c.trans S.c_lt).le
      change f^[i] y ∈ uIcc p q at h10
      rw [uIcc_of_le h12] at h10
      exact h11.imp (fun h => le_antisymm h h10.1) fun h => le_antisymm h10.2 h
    have hinj : ∀ i j, 0 < i → i < j → j < 4 → f^[i] y ≠ f^[j] y := fun i j hi hij hj he => by
      have h10 : IsPeriodicPt f (j - i) (f^[i] y) := by
        change f^[j - i] (f^[i] y) = _
        rw [← iterate_add_apply, show j - i + i = j by omega]; exact he.symm
      have h11 := h10.minimalPeriod_le (by omega)
      rw [S.period _ (hO i)] at h11
      omega
    have b1 := hinj 1 2 (by omega) (by omega) (by omega)
    have b2 := hinj 1 3 (by omega) (by omega) (by omega)
    have b3 := hinj 2 3 (by omega) (by omega) (by omega)
    rcases hpq 1 (by omega) (by omega) with a1 | a1 <;> rcases hpq 2 (by omega) (by omega) with a2 | a2 <;>
      rcases hpq 3 (by omega) (by omega) with a3 | a3 <;>
      first
      | exact b1 (a1.trans a2.symm)
      | exact b2 (a1.trans a3.symm)
      | exact b3 (a2.trans a3.symm)
  by_cases hlong : N + 2 ≤ l
  · -- the long loop `M → J → ⋯ → J → C 2 → ⋯ → C (N + 1) → M`
    obtain ⟨t, rfl⟩ := Nat.exists_eq_add_of_le hlong
    refine hfin (fun i => if i = 0 ∨ N + 2 + t ≤ i then M else if i ≤ t + 1 then J else C (i - t)) (fun i => ?_) (fun i => ?_)
      (fun i hi => ?_) (by simp) (by simp) (fun i h1 h2 s hs hs' => ?_) ?_
    · split_ifs <;> exact hIuv _ _
    · split_ifs
      · exact hMX
      · exact hJX
      · exact hCX _ (by omega)
    · rcases Nat.eq_zero_or_pos i with rfl | h0
      · rw [if_neg (by omega), if_pos (by omega), if_pos (by omega)]; exact hMJ
      · rw [if_neg (show ¬(i = 0 ∨ N + 2 + t ≤ i) by omega)]
        by_cases h1 : i ≤ t + 1
        · rw [if_pos h1]
          by_cases h2 : i ≤ t
          · rw [if_neg (by omega), if_pos (by omega)]; exact hJJ
          · obtain rfl : i = t + 1 := by omega
            have h3 : f '' C 1 ⊆ f '' J := image_mono hCJ
            by_cases h4 : N = 0
            · subst h4
              rw [if_pos (by omega)]; exact hCM.trans h3
            · rw [if_neg (by omega), if_neg (by omega), show t + 1 + 1 - t = 1 + 1 by omega]
              exact (hCC 1 (by omega)).trans h3
        · rw [if_neg h1]
          by_cases h2 : i = N + 1 + t
          · rw [if_pos (by omega), show i - t = N + 1 by omega]; exact hCM
          · rw [if_neg (by omega), if_neg (by omega), show i + 1 - t = i - t + 1 by omega]
            exact hCC _ (by omega)
    · simp only [show ¬(i = 0 ∨ N + 2 + t ≤ i) by omega, if_false] at hs'
      split_ifs at hs' with h3
      · exact hMJi s hs hs'
      · exact hMCi _ (by omega) s hs hs'
    · intro h i h1 h2
      rw [if_neg (by omega), if_pos (by omega)]
  · -- the short loop `M → C j → ⋯ → C (N + 1) → M`
    have hlm : l < m := by omega
    obtain ⟨k, hk⟩ : Even l := hl.resolve_right (by omega)
    obtain ⟨k, rfl⟩ : ∃ k', k = k' + 1 := ⟨k - 1, by omega⟩
    obtain ⟨j, hj⟩ : ∃ j, j + 2 * k = N + 1 := ⟨N + 1 - 2 * k, by omega⟩
    have hl' : l = 2 * k + 2 := by omega
    subst hl'
    refine hfin (fun i => if i = 0 ∨ 2 * k + 2 ≤ i then M else C (j + i - 1)) (fun i => ?_) (fun i => ?_)
      (fun i hi => ?_) (by simp) (by simp) (fun i h1 h2 s hs hs' => ?_) (fun h => by omega)
    · split_ifs <;> exact hIuv _ _
    · split_ifs
      · exact hMX
      · exact hCX _ (by omega)
    · rcases Nat.eq_zero_or_pos i with rfl | h0
      · rw [if_neg (by omega), if_pos (by omega)]; exact hMC' _ k (by omega)
      · rw [if_neg (show ¬(i = 0 ∨ 2 * k + 2 ≤ i) by omega)]
        by_cases h2 : i = 2 * k + 1
        · rw [if_pos (by omega), show j + i - 1 = N + 1 by omega]; exact hCM
        · rw [if_neg (by omega), show j + (i + 1) - 1 = j + i - 1 + 1 by omega]
          exact hCC _ (by omega)
    · simp only [show ¬(i = 0 ∨ 2 * k + 2 ≤ i) by omega, if_false] at hs'
      exact hMCi _ (by omega) s hs hs'

end Setting

/-! ## Periods forced by a period -/

/-- Around a cycle of at least two points there is a setting as above. -/
lemma exists_setting (hXc : X.OrdConnected) (hX : ContinuousOn f X) (hm : MapsTo f X X) {x : ℝ} (hx : x ∈ X)
    (h2 : 2 ≤ minimalPeriod f x) :
    ∃ c p q, Setting X f {y | ∃ i, f^[i] x = y} (minimalPeriod f x) c p q ∧ q ≤ f p ∧ f q ≤ p := by
  classical
  set m := minimalPeriod f x with hmdef
  set O : Set ℝ := {y | ∃ i, f^[i] x = y} with hO
  have hxp : x ∈ periodicPts f := minimalPeriod_pos_iff_mem_periodicPts.1 (by omega)
  have hinv : ∀ y ∈ O, f y ∈ O := by
    rintro _ ⟨i, rfl⟩; exact ⟨i + 1, iterate_succ_apply' f i x⟩
  have hper : ∀ y ∈ O, minimalPeriod f y = m := by
    rintro _ ⟨i, rfl⟩; exact minimalPeriod_apply_iterate hxp i
  have hsub : O ⊆ X := by rintro _ ⟨i, rfl⟩; exact hm.iterate i hx
  have hxm : f^[m] x = x := iterate_minimalPeriod
  let F : Finset ℝ := (Finset.range m).image fun i => f^[i] x
  have hF : (F : Set ℝ) = O := by
    ext y
    simp only [F, Finset.coe_image, Finset.coe_range, mem_image, mem_Iio, hO, mem_ofPred_eq]
    constructor
    · rintro ⟨i, -, h⟩; exact ⟨i, h⟩
    · rintro ⟨i, rfl⟩; exact ⟨i % m, Nat.mod_lt _ (by omega), iterate_mod_minimalPeriod_eq⟩
  have hFc : F.card = m := by
    rw [Finset.card_image_of_injOn, Finset.card_range]
    intro i hi j hj h
    exact iterate_injOn_Iio_minimalPeriod (f := f) (x := x) (Finset.mem_range.1 hi) (Finset.mem_range.1 hj) h
  have hFm : ∀ y, y ∈ F ↔ y ∈ O := fun y => by rw [← hF]; rfl
  have hne : ∀ y ∈ O, f y ≠ y := fun y hy h => by
    have h1 : IsPeriodicPt f 1 y := h
    have := h1.minimalPeriod_le one_pos
    rw [hper y hy] at this; omega
  have hxO : x ∈ O := ⟨0, rfl⟩
  have hFne : F.Nonempty := ⟨x, (hFm x).2 hxO⟩
  -- the largest point that moves to the right
  have hP : (F.filter fun y => y < f y).Nonempty := by
    have h1 := F.min'_mem hFne
    refine ⟨F.min' hFne, Finset.mem_filter.2 ⟨h1, ?_⟩⟩
    have h3 := (hFm _).1 h1
    exact lt_of_le_of_ne (F.min'_le _ ((hFm _).2 (hinv _ h3))) (hne _ h3).symm
  set p := (F.filter fun y => y < f y).max' hP with hp
  have hp1 := Finset.mem_filter.1 ((F.filter fun y => y < f y).max'_mem hP)
  rw [← hp] at hp1
  have hpO : p ∈ O := (hFm p).1 hp1.1
  have hQ : (F.filter fun y => p < y).Nonempty := ⟨f p, Finset.mem_filter.2 ⟨(hFm _).2 (hinv p hpO), hp1.2⟩⟩
  set q := (F.filter fun y => p < y).min' hQ with hq
  have hq1 := Finset.mem_filter.1 ((F.filter fun y => p < y).min'_mem hQ)
  rw [← hq] at hq1
  have hqO : q ∈ O := (hFm q).1 hq1.1
  have hgap : ∀ y ∈ O, y ≤ p ∨ q ≤ y := fun y hy => by
    rcases le_or_gt y p with h | h
    · exact .inl h
    · exact .inr (Finset.min'_le _ _ (Finset.mem_filter.2 ⟨(hFm y).2 hy, h⟩))
  have hfq : f q < q := by
    refine lt_of_le_of_ne (not_lt.1 fun h => ?_) (hne q hqO)
    exact absurd (Finset.le_max' _ q (Finset.mem_filter.2 ⟨hq1.1, h⟩)) (not_le.2 hq1.2)
  have hfp : q ≤ f p := (hgap _ (hinv p hpO)).resolve_left (not_le.2 hp1.2)
  have hfq' : f q ≤ p := (hgap _ (hinv q hqO)).resolve_right (not_le.2 hfq)
  -- the fixed point
  have hIX : Icc p q ⊆ X := hXc.out (hsub hpO) (hsub hqO)
  have hc : ContinuousOn (fun t => t - f t) (Icc p q) := continuousOn_id.sub (hX.mono hIX)
  obtain ⟨c, hc1, hc2⟩ := intermediate_value_Icc hq1.2.le hc
    (show (0 : ℝ) ∈ Icc (p - f p) (q - f q) from ⟨by linarith [hp1.2], by linarith⟩)
  have hfc : f c = c := by simp only at hc2; linarith
  refine ⟨c, p, q, ⟨hX, hm, hXc, hsub, hinv, hper, fun T hT hpT hTi => ?_, ⟨F, hF, hFc⟩, hpO, hqO,
    lt_of_le_of_ne hc1.1 fun h => hne p hpO (h ▸ hfc), lt_of_le_of_ne hc1.2 fun h => hne q hqO (h ▸ hfc), hfc, hgap⟩, hfp, hfq'⟩
  refine Subset.antisymm hT ?_
  rintro _ ⟨j, rfl⟩
  obtain ⟨i, hi⟩ := hpO
  have hTit : ∀ k, f^[k] p ∈ T := fun k => by
    induction k with
    | zero => exact hpT
    | succ k ih => rw [iterate_succ_apply']; exact hTi _ ih
  have h3 : f^[m * i] x = x := ((isPeriodicPt_minimalPeriod f x).mul_const i)
  have h4 : i ≤ m * i := Nat.le_mul_of_pos_left i (by omega)
  have h5 := hTit (j + (m * i - i))
  rw [← hi, ← iterate_add_apply, show j + (m * i - i) + i = j + m * i by omega, iterate_add_apply, h3] at h5
  exact h5

/-- Every cycle forces a fixed point. -/
lemma fixed_of_period (hXc : X.OrdConnected) (hX : ContinuousOn f X) (hm : MapsTo f X X) {x : ℝ} (hx : x ∈ X)
    (h : 0 < minimalPeriod f x) : ∃ y ∈ X, minimalPeriod f y = 1 := by
  rcases Nat.lt_or_ge 1 (minimalPeriod f x) with h2 | h2
  · obtain ⟨c, p, q, S, -⟩ := exists_setting hXc hX hm hx h2
    exact ⟨c, S.c_mem, minimalPeriod_eq_one_iff_isFixedPt.2 S.fixed⟩
  · exact ⟨x, hx, by omega⟩

lemma switch_left {c p q y z : ℝ} (hpc : p < c) (hcq : c < q) (hy : y ≤ p) (hz : z ≤ p ∨ q ≤ z) (h : c ∈ uIcc y z) : q ≤ z := by
  refine hz.resolve_left fun h1 => ?_
  rcases mem_uIcc.1 h with h | h <;> linarith [h.1, h.2]

lemma switch_right {c p q y z : ℝ} (hpc : p < c) (hcq : c < q) (hy : q ≤ y) (hz : z ≤ p ∨ q ≤ z) (h : c ∈ uIcc y z) : z ≤ p := by
  refine hz.resolve_right fun h1 => ?_
  rcases mem_uIcc.1 h with h | h <;> linarith [h.1, h.2]

/-- Every cycle of at least two points forces period two. -/
lemma two_of_period (hXc : X.OrdConnected) (hX : ContinuousOn f X) (hm : MapsTo f X X) {x : ℝ} (hx : x ∈ X)
    (h : 2 ≤ minimalPeriod f x) : ∃ y ∈ X, minimalPeriod f y = 2 := by
  obtain ⟨c, p, q, S, hfp, hfq⟩ := exists_setting hXc hX hm hx h
  set O : Set ℝ := {y | ∃ i, f^[i] x = y} with hO
  have h1 := S.lt_c
  have h2 := S.c_lt
  by_cases hns : ∃ y ∈ O, c ∉ uIcc y (f y)
  · exact S.periods hns (mem_uIcc.2 (.inl ⟨h1.le, h2.le.trans hfp⟩)) (mem_uIcc.2 (.inr ⟨hfq.trans h1.le, h2.le⟩)) le_rfl
      (.inl even_two)
  push Not at hns
  -- every point of the cycle changes sides
  obtain ⟨F, hF, hFm⟩ := S.card
  have hFO : ∀ y, y ∈ F ↔ y ∈ O := fun y => by rw [← hF]; rfl
  have hFne : F.Nonempty := ⟨p, (hFO p).2 S.p_mem⟩
  have hu := (hFO _).1 (F.min'_mem hFne)
  have hv := (hFO _).1 (F.max'_mem hFne)
  set u := F.min' hFne
  set v := F.max' hFne
  have hul : ∀ y ∈ O, u ≤ y := fun y hy => F.min'_le y ((hFO y).2 hy)
  have hvl : ∀ y ∈ O, y ≤ v := fun y hy => F.le_max' y ((hFO y).2 hy)
  have hsurj : ∀ y ∈ O, ∃ w ∈ O, f w = y := by
    rintro _ ⟨i, rfl⟩
    refine ⟨f^[i + (minimalPeriod f x - 1)] x, ⟨_, rfl⟩, ?_⟩
    rw [← iterate_succ_apply' f, show (i + (minimalPeriod f x - 1)).succ = i + minimalPeriod f x by omega, iterate_add_apply,
      iterate_minimalPeriod]
  have hleft : ∀ y ∈ O, y ≤ p → q ≤ f y := fun y hy h => switch_left h1 h2 h (S.gap _ (S.invariant y hy)) (hns y hy)
  have hright : ∀ y ∈ O, q ≤ y → f y ≤ p := fun y hy h => switch_right h1 h2 h (S.gap _ (S.invariant y hy)) (hns y hy)
  have hpq := h1.trans h2
  have hL : Icc u p ⊆ X := S.conn.out (S.sub hu) (S.sub S.p_mem)
  have hR : Icc q v ⊆ X := S.conn.out (S.sub S.q_mem) (S.sub hv)
  have hLR : Icc q v ⊆ f '' Icc u p := by
    obtain ⟨w, hw, hfw⟩ := hsurj _ S.q_mem
    obtain ⟨w', hw', hfw'⟩ := hsurj _ hv
    have k1 : w ≤ p := (S.gap w hw).resolve_right fun h => by have := hright w hw h; linarith
    have k2 : w' ≤ p := (S.gap w' hw').resolve_right fun h => by have := hright w' hw' h; linarith [hvl q S.q_mem]
    have k3 : uIcc w w' ⊆ Icc u p := ordConnected_Icc.uIcc_subset ⟨hul w hw, k1⟩ ⟨hul w' hw', k2⟩
    have k4 := (S.cover (hL ⟨hul w hw, k1⟩) (hL ⟨hul w' hw', k2⟩)).trans (image_mono k3)
    rwa [hfw, hfw', uIcc_of_le (hvl q S.q_mem)] at k4
  have hRL : Icc u p ⊆ f '' Icc q v := by
    obtain ⟨w, hw, hfw⟩ := hsurj _ S.p_mem
    obtain ⟨w', hw', hfw'⟩ := hsurj _ hu
    have k1 : q ≤ w := (S.gap w hw).resolve_left fun h => by have := hleft w hw h; linarith
    have k2 : q ≤ w' := (S.gap w' hw').resolve_left fun h => by have := hleft w' hw' h; linarith [hul p S.p_mem]
    have k3 : uIcc w' w ⊆ Icc q v := ordConnected_Icc.uIcc_subset ⟨k2, hvl w' hw'⟩ ⟨k1, hvl w hw⟩
    have k4 := (S.cover (hR ⟨k2, hvl w' hw'⟩) (hR ⟨k1, hvl w hw⟩)).trans (image_mono k3)
    rwa [hfw, hfw', uIcc_of_le (hul p S.p_mem)] at k4
  obtain ⟨y, hy, hyI⟩ := loop hX hm (I := fun i => if i = 1 then Icc q v else Icc u p)
    (fun i => by
      split_ifs
      exacts [⟨q, v, hvl q S.q_mem, rfl⟩, ⟨u, p, hul p S.p_mem, rfl⟩])
    (fun i => by split_ifs <;> assumption) 2
    (fun i hi => by
      have : i = 0 ∨ i = 1 := by omega
      rcases this with rfl | rfl
      · simpa using hLR
      · simpa using hRL) (by simp)
  have k0 : y ∈ Icc u p := by simpa using hyI 0 (by omega)
  have k1 : f y ∈ Icc q v := by simpa using hyI 1 (by omega)
  refine ⟨y, hL k0, ?_⟩
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  refine minimalPeriod_eq_prime hy fun h => ?_
  have h : f y = y := h
  linarith [k0.2, k1.1]

/-- A cycle of odd length `m ≥ 3` forces all even periods and all periods `≥ m`. -/
lemma odd_period (hXc : X.OrdConnected) (hX : ContinuousOn f X) (hm : MapsTo f X X) {x : ℝ} (hx : x ∈ X)
    (h : Odd (minimalPeriod f x)) (h3 : 1 < minimalPeriod f x) {l : ℕ} (hl2 : 2 ≤ l) (hl : Even l ∨ minimalPeriod f x ≤ l) :
    ∃ y ∈ X, minimalPeriod f y = l := by
  obtain ⟨c, p, q, S, hfp, hfq⟩ := exists_setting hXc hX hm hx h3
  have h1 := S.lt_c
  have h2 := S.c_lt
  refine S.periods ?_ (mem_uIcc.2 (.inl ⟨h1.le, h2.le.trans hfp⟩)) (mem_uIcc.2 (.inr ⟨hfq.trans h1.le, h2.le⟩)) hl2 hl
  by_contra hns
  push Not at hns
  have hO : ∀ i, f^[i] x ∈ {y | ∃ i, f^[i] x = y} := fun i => ⟨i, rfl⟩
  have hstep : ∀ i, f^[i + 1] x ≤ p ↔ ¬ f^[i] x ≤ p := fun i => by
    have h4 := S.gap _ (hO (i + 1))
    have h5 := hns _ (hO i)
    rw [iterate_succ_apply'] at h4 ⊢
    constructor
    · intro h6 h7
      have := switch_left h1 h2 h7 h4 h5
      linarith
    · intro h6
      exact switch_right h1 h2 ((S.gap _ (hO i)).resolve_left h6) h4 h5
  have heven : ∀ k, f^[2 * k] x ≤ p ↔ x ≤ p := fun k => by
    induction k with
    | zero => rfl
    | succ k ih => rw [show 2 * (k + 1) = 2 * k + 1 + 1 by ring, hstep, hstep, not_not, ih]
  obtain ⟨k, hk⟩ := h
  have h4 := hstep (2 * k)
  rw [heven, ← hk, iterate_minimalPeriod] at h4
  tauto

/-! ## The theorem -/

/-- Sharkovskii's order `m ▷ n` of the positive integers:
`3 ▷ 5 ▷ 7 ▷ ⋯ ▷ 2·3 ▷ 2·5 ▷ ⋯ ▷ 2²·3 ▷ 2²·5 ▷ ⋯ ▷ 2³ ▷ 2² ▷ 2 ▷ 1`. -/
inductive Precedes : ℕ → ℕ → Prop
  /-- `2ᵃ r ▷ 2ᵃ s` for odd `1 < r < s`. -/
  | same {a r s : ℕ} : Odd r → Odd s → 1 < r → r < s → Precedes (2 ^ a * r) (2 ^ a * s)
  /-- `2ᵃ r ▷ 2ᵇ s` for `a < b` and odd `r, s > 1`. -/
  | higher {a b r s : ℕ} : Odd r → Odd s → 1 < r → 1 < s → a < b → Precedes (2 ^ a * r) (2 ^ b * s)
  /-- `2ᵃ r ▷ 2ᵇ` for odd `r > 1`. -/
  | power {a b r : ℕ} : Odd r → 1 < r → Precedes (2 ^ a * r) (2 ^ b)
  /-- `2ᵃ ▷ 2ᵇ` for `b < a`. -/
  | down {a b : ℕ} : b < a → Precedes (2 ^ a) (2 ^ b)

/-- If `f^[2 ^ k]` has least period `e` at `y`, then `f` has least period `2 ^ i * e` with `i ≤ k`, and `i = k` if `e` is even. -/
lemma period_of_iterate {y : ℝ} {k e : ℕ} (he : 0 < e) (h : minimalPeriod f^[2 ^ k] y = e) :
    ∃ i ≤ k, minimalPeriod f y = 2 ^ i * e ∧ (Even e → i = k) := by
  rw [minimalPeriod_iterate_eq_div_gcd (by positivity)] at h
  obtain ⟨i, hi, hg⟩ := (Nat.dvd_prime_pow Nat.prime_two).1 (Nat.gcd_dvd_right (minimalPeriod f y) (2 ^ k))
  have h1 : minimalPeriod f y = 2 ^ i * e := by
    rw [← h, ← hg, Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _)]
  refine ⟨i, hi, h1, fun hev => ?_⟩
  by_contra hne
  have hlt : i < k := lt_of_le_of_ne hi hne
  obtain ⟨t, ht⟩ := hev
  have h2 : 2 ^ (i + 1) ∣ Nat.gcd (minimalPeriod f y) (2 ^ k) :=
    Nat.dvd_gcd ⟨t, by rw [h1, ht]; ring⟩ (pow_dvd_pow 2 hlt)
  rw [hg] at h2
  exact absurd (Nat.le_of_dvd (by positivity) h2) (not_le.2 (Nat.pow_lt_pow_right one_lt_two (Nat.lt_succ_self i)))

lemma iterate_period {x : ℝ} {a i r : ℕ} (hi : i ≤ a) (h : minimalPeriod f x = 2 ^ a * r) :
    minimalPeriod f^[2 ^ i] x = 2 ^ (a - i) * r := by
  have h1 : 2 ^ a = 2 ^ i * 2 ^ (a - i) := by rw [← pow_add]; congr 1; omega
  rw [minimalPeriod_iterate_eq_div_gcd (by positivity), h, h1, mul_assoc, Nat.gcd_mul_right_left,
    Nat.mul_div_cancel_left _ (by positivity)]

/-- Q2226855, **Sharkovskii's theorem**: let `f` be a continuous map of an interval `X ⊆ ℝ` into itself. If `f` has a point of
least period `m` and `m ▷ n` in Sharkovskii's order, then `f` has a point of least period `n`. -/
theorem sharkovskii (hXc : X.OrdConnected) (hX : ContinuousOn f X) (hm : MapsTo f X X) {m n : ℕ} (hmn : Precedes m n)
    (h : ∃ x ∈ X, minimalPeriod f x = m) : ∃ y ∈ X, minimalPeriod f y = n := by
  obtain ⟨x, hx, hxm⟩ := h
  have hg : ∀ k, ContinuousOn f^[2 ^ k] X ∧ MapsTo f^[2 ^ k] X X := fun k => ⟨hX.iterate hm _, hm.iterate _⟩
  -- a power of two not exceeding the one in `m`
  have hpow : ∀ a b r, 0 < r → b ≤ a → minimalPeriod f x = 2 ^ a * r → ∃ y ∈ X, minimalPeriod f y = 2 ^ b := by
    intro a b r hr hba hp
    rcases Nat.eq_zero_or_pos b with rfl | hb
    · rw [pow_zero]; exact fixed_of_period hXc hX hm hx (by rw [hp]; positivity)
    · have h1 := iterate_period (i := b - 1) (by omega) hp
      have h2 : 2 ≤ 2 ^ (a - (b - 1)) * r := by
        have : 2 ^ 1 ≤ 2 ^ (a - (b - 1)) := Nat.pow_le_pow_right two_pos (by omega)
        nlinarith
      obtain ⟨y, hy, hy2⟩ := two_of_period hXc (hg (b - 1)).1 (hg (b - 1)).2 hx (h1 ▸ h2)
      obtain ⟨i, -, h3, h4⟩ := period_of_iterate two_pos hy2
      refine ⟨y, hy, ?_⟩
      rw [h3, h4 even_two, ← pow_succ]; congr 1; omega
  -- even multiples
  have heven : ∀ (x : ℝ), x ∈ X → ∀ a r, Odd r → 1 < r → minimalPeriod f x = 2 ^ a * r → ∀ e, 0 < e → Even e →
      ∃ y ∈ X, minimalPeriod f y = 2 ^ a * e := by
    intro x hx a r hr hr1 hp e he0 he
    have h1 := iterate_period (i := a) le_rfl hp
    rw [Nat.sub_self, pow_zero, one_mul] at h1
    obtain ⟨t, ht⟩ := id he
    obtain ⟨y, hy, hy2⟩ := odd_period hXc (hg a).1 (hg a).2 hx (h1 ▸ hr) (h1 ▸ hr1) (l := e) (by omega) (.inl he)
    obtain ⟨i, -, h3, h4⟩ := period_of_iterate he0 hy2
    exact ⟨y, hy, by rw [h3, h4 he]⟩
  cases hmn with
  | @same a r s hr hs hr1 hrs =>
    have h1 := iterate_period (i := a) le_rfl hxm
    rw [Nat.sub_self, pow_zero, one_mul] at h1
    obtain ⟨y, hy, hy2⟩ := odd_period hXc (hg a).1 (hg a).2 hx (h1 ▸ hr) (h1 ▸ hr1) (l := s) (by omega) (.inr (h1 ▸ hrs.le))
    obtain ⟨i, hi, h3, -⟩ := period_of_iterate (by omega) hy2
    rcases hi.eq_or_lt with rfl | hlt
    · exact ⟨y, hy, h3⟩
    · obtain ⟨z, hz, hz2⟩ := heven y hy i s hs (by omega) h3 (2 ^ (a - i) * s) (Nat.mul_pos (by positivity) (by omega))
        ((Nat.even_pow.2 ⟨even_two, by omega⟩).mul_right s)
      refine ⟨z, hz, ?_⟩
      rw [hz2, ← mul_assoc, ← pow_add]; congr 2; omega
  | @higher a b r s hr hs hr1 hs1 hab =>
    obtain ⟨z, hz, hz2⟩ := heven x hx a r hr hr1 hxm (2 ^ (b - a) * s) (by positivity)
      ((Nat.even_pow.2 ⟨even_two, by omega⟩).mul_right s)
    refine ⟨z, hz, ?_⟩
    rw [hz2, ← mul_assoc, ← pow_add]; congr 2; omega
  | @power a b r hr hr1 =>
    rcases le_or_gt b a with hba | hab
    · exact hpow a b r (by omega) hba hxm
    · obtain ⟨z, hz, hz2⟩ := heven x hx a r hr hr1 hxm (2 ^ (b - a)) (by positivity) (Nat.even_pow.2 ⟨even_two, by omega⟩)
      refine ⟨z, hz, ?_⟩
      rw [hz2, ← pow_add]; congr 1; omega
  | @down a b hba => exact hpow a b 1 one_pos hba.le (by rw [hxm, mul_one])

end Thousand.Sharkovskii
