import Mathlib.Combinatorics.Hall.Basic
import Mathlib.Combinatorics.Enumerative.DoubleCounting
import Mathlib.Tactic

/-! # Galvin's theorem: list edge colourings of bipartite multigraphs

A finite bipartite multigraph with sides `X`, `Y` is given by a finite type `E` of edges and the maps `a : E → X` and
`b : E → Y` that send an edge to its ends. -/

namespace Thousand.Galvin

open Finset

variable {E X Y V : Type*} [Fintype E] [DecidableEq E] [DecidableEq X] [DecidableEq Y] [DecidableEq V]

/-- The colouring `c` of the edges is proper: two different edges with a common end get different colours. -/
def Proper {C : Type*} (a : E → X) (b : E → Y) (c : E → C) : Prop :=
  ∀ e f, e ≠ f → (a e = a f ∨ b e = b f) → c e ≠ c f

/-- The edges can be coloured properly with `k` colours. -/
def EdgeColorable (a : E → X) (b : E → Y) (k : ℕ) : Prop := ∃ c : E → Fin k, Proper a b c

/-- The edges can be coloured properly from any lists of (at least) `k` colours. -/
def EdgeChoosable (a : E → X) (b : E → Y) (k : ℕ) : Prop :=
  ∀ (C : Type) [DecidableEq C] (L : E → Finset C), (∀ e, k ≤ #(L e)) → ∃ c : E → C, (∀ e, c e ∈ L e) ∧ Proper a b c

/-- The largest number of edges at a vertex. -/
def maxDegree [Fintype X] [Fintype Y] (a : E → X) (b : E → Y) : ℕ :=
  max (univ.sup fun x => #{e | a e = x}) (univ.sup fun y => #{e | b e = y})

/-! ### Kőnig's edge colouring theorem -/

omit [Fintype E] [DecidableEq E] in
theorem count_fibres (q : E → V) (n : ℕ) (F : Finset E) (h : ∀ v, #{e ∈ F | q e = v} = n) (T : Finset V) :
    #T * n = #{e ∈ F | q e ∈ T} := by
  have := card_eq_sum_card_fiberwise (f := q) (s := F.filter fun e => q e ∈ T) (t := T) fun e he => (mem_filter.1 he).2
  rw [this, ← smul_eq_mul, ← sum_const]
  refine sum_congr rfl fun v hv => ?_
  rw [← h v, filter_filter]; congr 1; ext e; simp only [mem_filter]
  exact ⟨fun h => ⟨h.1, by rw [h.2]; exact hv, h.2⟩, fun h => ⟨h.1, h.2.2⟩⟩

/-- A `k`-regular bipartite multigraph can be coloured with `k` colours. -/
theorem regular_coloring [Fintype V] (a b : E → V) (k : ℕ) : ∀ F : Finset E, (∀ v, #{e ∈ F | a e = v} = k) →
    (∀ v, #{e ∈ F | b e = v} = k) →
    ∃ c : E → ℕ, (∀ e ∈ F, c e < k) ∧ ∀ e ∈ F, ∀ f ∈ F, e ≠ f → (a e = a f ∨ b e = b f) → c e ≠ c f := by
  induction k with
  | zero =>
    intro F h _
    have hF : ∀ e, e ∉ F := fun e he => by
      have := h (a e); rw [card_eq_zero] at this
      exact notMem_empty e (this ▸ mem_filter.2 ⟨he, rfl⟩)
    exact ⟨fun _ => 0, fun e he => absurd he (hF e), fun e he => absurd he (hF e)⟩
  | succ k ih =>
    intro F h1 h2
    obtain ⟨g, hg, hg'⟩ := (all_card_le_biUnion_card_iff_exists_injective
        fun v => ({e ∈ F | a e = v} : Finset E).image b).1 (by
      intro s
      refine Nat.le_of_mul_le_mul_right (c := k + 1) ?_ (Nat.succ_pos k)
      set T := s.biUnion fun v => ({e ∈ F | a e = v} : Finset E).image b with hT
      have e1 := count_fibres a (k + 1) F h1 s
      have e2 := count_fibres b (k + 1) F h2 T
      rw [e1, e2]
      refine card_le_card fun e he => ?_
      rw [mem_filter] at he ⊢
      exact ⟨he.1, mem_biUnion.2 ⟨a e, he.2, mem_image.2 ⟨e, mem_filter.2 ⟨he.1, rfl⟩, rfl⟩⟩⟩)
    choose m hm hm' using fun v => mem_image.1 (hg' v)
    have hmF : ∀ v, m v ∈ F := fun v => (mem_filter.1 (hm v)).1
    have hma : ∀ v, a (m v) = v := fun v => (mem_filter.1 (hm v)).2
    have hsurj : Function.Surjective g := Finite.injective_iff_surjective.1 hg
    have cnt : ∀ (q : E → V) (v : V) (e₀ : E), e₀ ∈ F → q e₀ = v → (∀ w, q (m w) = v → m w = e₀) →
        e₀ ∈ univ.image m → #{e ∈ F \ univ.image m | q e = v} + 1 = #{e ∈ F | q e = v} := by
      intro q v e₀ h0 hq hu hm0
      rw [← card_erase_add_one (mem_filter.2 ⟨h0, hq⟩)]
      congr 2; ext e
      simp only [mem_filter, mem_sdiff, mem_erase, mem_image, mem_univ, true_and]
      constructor
      · rintro ⟨⟨h1, h2⟩, h3⟩
        exact ⟨fun h => h2 (h ▸ by simpa using hm0), h1, h3⟩
      · rintro ⟨h1, h2, h3⟩
        exact ⟨⟨h2, by rintro ⟨w, rfl⟩; exact h1 (hu w h3)⟩, h3⟩
    obtain ⟨c, hc1, hc2⟩ := ih (F \ univ.image m) (fun v => by
        have := cnt a v (m v) (hmF v) (hma v) (fun w hw => by rw [hma] at hw; rw [hw]) (by simp)
        rw [h1] at this; omega) (fun v => by
        obtain ⟨w, rfl⟩ := hsurj v
        have := cnt b (g w) (m w) (hmF w) (hm' w) (fun w' hw => by rw [hm'] at hw; rw [hg hw]) (by simp)
        rw [h2] at this; omega)
    refine ⟨fun e => if e ∈ univ.image m then k else c e, fun e he => ?_, fun e he f hf hef hab => ?_⟩
    · dsimp only
      split_ifs with h
      · omega
      · have := hc1 e (mem_sdiff.2 ⟨he, h⟩); omega
    · dsimp only
      split_ifs with h h' h'
      · obtain ⟨v, -, rfl⟩ := mem_image.1 h
        obtain ⟨w, -, rfl⟩ := mem_image.1 h'
        exfalso; apply hef
        rcases hab with h | h
        · rw [hma, hma] at h; rw [h]
        · rw [hm', hm'] at h; rw [hg h]
      · exact (hc1 f (mem_sdiff.2 ⟨hf, h'⟩)).ne'
      · exact (hc1 e (mem_sdiff.2 ⟨he, h⟩)).ne
      · exact hc2 e (mem_sdiff.2 ⟨he, h⟩) f (mem_sdiff.2 ⟨hf, h'⟩) hef hab

/-- **Kőnig's edge colouring theorem**: a bipartite multigraph of maximal degree at most `k` can be coloured with `k`
colours. -/
theorem edgeColorable [Fintype X] [Fintype Y] (a : E → X) (b : E → Y) {k : ℕ} (hk : maxDegree a b ≤ k) :
    EdgeColorable a b k := by
  have ha : ∀ x, #{e | a e = x} ≤ k := fun x =>
    ((le_sup (f := fun x => #{e | a e = x}) (mem_univ x)).trans (le_max_left _ _)).trans hk
  have hb : ∀ y, #{e | b e = y} ≤ k := fun y =>
    ((le_sup (f := fun y => #{e | b e = y}) (mem_univ y)).trans (le_max_right _ _)).trans hk
  let d : X ⊕ Y → ℕ := Sum.elim (fun x => #{e | a e = x}) fun y => #{e | b e = y}
  have hd : ∀ v, d v ≤ k := Sum.rec ha hb
  let a' : E ⊕ E ⊕ (Σ v : X ⊕ Y, Fin (k - d v)) → X ⊕ Y :=
    Sum.elim (fun e => .inl (a e)) (Sum.elim (fun e => .inr (b e)) fun s => s.1)
  let b' : E ⊕ E ⊕ (Σ v : X ⊕ Y, Fin (k - d v)) → X ⊕ Y :=
    Sum.elim (fun e => .inr (b e)) (Sum.elim (fun e => .inl (a e)) fun s => s.1)
  have hs : ∀ v, #{s : Σ v : X ⊕ Y, Fin (k - d v) | s.1 = v} = k - d v := by
    intro v
    have : ({s : Σ v : X ⊕ Y, Fin (k - d v) | s.1 = v} : Finset _) = univ.map ⟨Sigma.mk v, sigma_mk_injective⟩ := by
      ext ⟨w, i⟩
      simp only [mem_filter, mem_univ, true_and, mem_map, Function.Embedding.coeFn_mk]
      constructor
      · rintro rfl; exact ⟨i, rfl⟩
      · rintro ⟨j, h⟩; exact (congrArg Sigma.fst h).symm
    rw [this, card_map, card_univ, Fintype.card_fin]
  obtain ⟨c, hc1, hc2⟩ := regular_coloring a' b' k univ (fun v => by
      rw [card_filter, Fintype.sum_sum_type, Fintype.sum_sum_type]
      have h3 := hs v
      rw [card_filter] at h3
      have h4 := hd v
      rcases v with x | y
      · have h5 : ∑ e, (if a e = x then 1 else 0) = d (.inl x) := (card_filter _ _).symm
        simp only [a', Sum.elim_inl, Sum.elim_inr, Sum.inl.injEq, reduceCtorEq, if_false, sum_const_zero, zero_add]
        rw [h5]; exact (congrArg (d _ + ·) h3).trans (by omega)
      · have h5 : ∑ e, (if b e = y then 1 else 0) = d (.inr y) := (card_filter _ _).symm
        simp only [a', Sum.elim_inl, Sum.elim_inr, Sum.inr.injEq, reduceCtorEq, if_false, sum_const_zero, zero_add]
        rw [h5]; exact (congrArg (d _ + ·) h3).trans (by omega)) (fun v => by
      rw [card_filter, Fintype.sum_sum_type, Fintype.sum_sum_type]
      have h3 := hs v
      rw [card_filter] at h3
      have h4 := hd v
      rcases v with x | y
      · have h5 : ∑ e, (if a e = x then 1 else 0) = d (.inl x) := (card_filter _ _).symm
        simp only [b', Sum.elim_inl, Sum.elim_inr, Sum.inl.injEq, reduceCtorEq, if_false, sum_const_zero, zero_add]
        rw [h5]; exact (congrArg (d _ + ·) h3).trans (by omega)
      · have h5 : ∑ e, (if b e = y then 1 else 0) = d (.inr y) := (card_filter _ _).symm
        simp only [b', Sum.elim_inl, Sum.elim_inr, Sum.inr.injEq, reduceCtorEq, if_false, sum_const_zero, zero_add]
        rw [h5]; exact (congrArg (d _ + ·) h3).trans (by omega))
  refine ⟨fun e => ⟨c (.inl e), hc1 _ (mem_univ _)⟩, fun e f hef hab h => ?_⟩
  refine hc2 (.inl e) (mem_univ _) (.inl f) (mem_univ _) (fun h => hef (Sum.inl.inj h)) ?_ (congrArg Fin.val h)
  exact hab.imp (congrArg Sum.inl) (congrArg Sum.inr)

/-! ### Kernels -/

/-- `f` is preferred to `e` at a common end: smaller colours are better at `X`, larger colours are better at `Y`. -/
def Pref (a : E → X) (b : E → Y) (c : E → ℕ) (e f : E) : Prop := (a e = a f ∧ c f < c e) ∨ (b e = b f ∧ c e < c f)

/-- Every set of edges has a kernel (Gale–Shapley): an independent subset `M` such that every other edge prefers an
edge of `M`. -/
theorem exists_kernel (a : E → X) (b : E → Y) (c : E → ℕ) (hc : Proper a b c) (n : ℕ) : ∀ F : Finset E, #F = n →
    ∃ M ⊆ F, (∀ e ∈ M, ∀ f ∈ M, e ≠ f → a e ≠ a f ∧ b e ≠ b f) ∧ ∀ e ∈ F, e ∉ M → ∃ f ∈ M, Pref a b c e f := by
  induction n with
  | zero => intro F hF; rw [card_eq_zero] at hF; subst hF; exact ⟨∅, by simp⟩
  | succ n ih =>
    intro F hF
    -- the edges that are best at their end in `X`
    set M := F.filter fun e => ∀ f ∈ F, a e = a f → c e ≤ c f with hM
    by_cases h : ∃ e ∈ M, ∃ f ∈ M, b e = b f ∧ c e < c f
    · obtain ⟨e, he, f, hf, hb, hlt⟩ := h
      rw [hM, mem_filter] at he hf
      have hfe : f ∈ F.erase e := mem_erase.2 ⟨fun h => by rw [h] at hlt; exact lt_irrefl _ hlt, hf.1⟩
      obtain ⟨N, hN, h1, h2⟩ := ih (F.erase e) (by rw [card_erase_of_mem he.1, hF]; rfl)
      refine ⟨N, hN.trans (erase_subset _ _), h1, fun g hg hgN => ?_⟩
      by_cases hge : g = e
      · subst hge
        by_cases hfN : f ∈ N
        · exact ⟨f, hfN, .inr ⟨hb, hlt⟩⟩
        · obtain ⟨g', hg', h⟩ := h2 f hfe hfN
          rcases h with h | h
          · exact absurd h.2 (not_lt.2 (hf.2 g' (mem_of_mem_erase (hN hg')) h.1))
          · exact ⟨g', hg', .inr ⟨hb.trans h.1, hlt.trans h.2⟩⟩
      · exact h2 g (mem_erase.2 ⟨hge, hg⟩) hgN
    · push Not at h
      refine ⟨M, filter_subset _ _, fun e he f hf hef => ⟨fun hab => ?_, fun hab => ?_⟩, fun e he heM => ?_⟩
      · have h1 := (mem_filter.1 he).2 f (mem_filter.1 hf).1 hab
        have h2 := (mem_filter.1 hf).2 e (mem_filter.1 he).1 hab.symm
        exact hc e f hef (.inl hab) (le_antisymm h1 h2)
      · exact hc e f hef (.inr hab) (le_antisymm (h f hf e he hab.symm) (h e he f hf hab))
      · obtain ⟨f, hf, hmin⟩ := exists_min_image (F.filter fun f => a f = a e) c ⟨e, by simp [he]⟩
        rw [mem_filter] at hf
        have hfM : f ∈ M := mem_filter.2 ⟨hf.1, fun g hg hfg => hmin g (mem_filter.2 ⟨hg, by rw [← hfg, hf.2]⟩)⟩
        refine ⟨f, hfM, .inl ⟨hf.2.symm, lt_of_le_of_ne (hmin e (by simp [he])) fun h => ?_⟩⟩
        exact hc f e (fun h => heM (h ▸ hfM)) (.inl hf.2) h

open Classical in
/-- If each list is longer than the number of preferred edges, there is a colouring from the lists. -/
theorem exists_list_coloring {C : Type*} [Nonempty C] (a : E → X) (b : E → Y) (c : E → ℕ) (hc : Proper a b c) (n : ℕ) :
    ∀ (F : Finset E) (L : E → Finset C), #F = n → (∀ e ∈ F, #{f ∈ F | Pref a b c e f} < #(L e)) →
    ∃ g : E → C, (∀ e ∈ F, g e ∈ L e) ∧ ∀ e ∈ F, ∀ f ∈ F, e ≠ f → (a e = a f ∨ b e = b f) → g e ≠ g f := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro F L hF hL
  rcases F.eq_empty_or_nonempty with rfl | ⟨e₀, he₀⟩
  · exact ⟨fun _ => Classical.arbitrary C, by simp, by simp⟩
  obtain ⟨α, hα⟩ : (L e₀).Nonempty := card_pos.1 (by have := hL e₀ he₀; omega)
  obtain ⟨M, hM, hind, hdom⟩ := exists_kernel a b c hc _ (F.filter fun e => α ∈ L e) rfl
  have hMF : M ⊆ F := hM.trans (filter_subset _ _)
  have hMne : M.Nonempty := by
    by_cases h : e₀ ∈ M
    · exact ⟨e₀, h⟩
    · obtain ⟨f, hf, -⟩ := hdom e₀ (mem_filter.2 ⟨he₀, hα⟩) h; exact ⟨f, hf⟩
  obtain ⟨g, hg1, hg2⟩ := ih #(F \ M) (by rw [← hF]; exact card_lt_card (sdiff_ssubset hMF hMne)) (F \ M)
    (fun e => (L e).erase α) rfl (fun e he => by
      obtain ⟨heF, heM⟩ := mem_sdiff.1 he
      have h0 := hL e heF
      by_cases h : α ∈ L e
      · rw [card_erase_of_mem h]
        obtain ⟨f, hf, hef⟩ := hdom e (mem_filter.2 ⟨heF, h⟩) heM
        have : #{f ∈ F \ M | Pref a b c e f} < #{f ∈ F | Pref a b c e f} := by
          refine card_lt_card ⟨fun f hf => ?_, fun h => ?_⟩
          · rw [mem_filter, mem_sdiff] at hf; exact mem_filter.2 ⟨hf.1.1, hf.2⟩
          · have := h (mem_filter.2 ⟨hMF hf, hef⟩)
            rw [mem_filter, mem_sdiff] at this; exact this.1.2 hf
        omega
      · rw [erase_eq_of_notMem h]
        refine lt_of_le_of_lt (card_le_card fun f hf => ?_) h0
        rw [mem_filter, mem_sdiff] at hf; exact mem_filter.2 ⟨hf.1.1, hf.2⟩)
  refine ⟨fun e => if e ∈ M then α else g e, fun e he => ?_, fun e he f hf hef hab => ?_⟩
  · dsimp only
    split_ifs with h
    · exact (mem_filter.1 (hM h)).2
    · exact mem_of_mem_erase (hg1 e (mem_sdiff.2 ⟨he, h⟩))
  · dsimp only
    split_ifs with h h' h'
    · rcases hab with hab | hab
      · exact absurd hab (hind e h f h' hef).1
      · exact absurd hab (hind e h f h' hef).2
    · exact (ne_of_mem_erase (hg1 f (mem_sdiff.2 ⟨hf, h'⟩))).symm
    · exact ne_of_mem_erase (hg1 e (mem_sdiff.2 ⟨he, h⟩))
    · exact hg2 e (mem_sdiff.2 ⟨he, h⟩) f (mem_sdiff.2 ⟨hf, h'⟩) hef hab

/-- A bipartite multigraph that has a proper edge colouring with `k` colours has one from any lists of `k` colours. -/
theorem choosable_of_colorable {a : E → X} {b : E → Y} {k : ℕ} (h : EdgeColorable a b k) : EdgeChoosable a b k := by
  classical
  obtain ⟨c, hc⟩ := h
  intro C _ L hL
  rcases isEmpty_or_nonempty E with hE | ⟨⟨e₀⟩⟩
  · exact ⟨isEmptyElim, isEmptyElim, isEmptyElim⟩
  have hk : 0 < k := (Nat.zero_le _).trans_lt (c e₀).2
  have : Nonempty C := by
    obtain ⟨x, -⟩ : (L e₀).Nonempty := card_pos.1 (hk.trans_le (hL e₀)); exact ⟨x⟩
  have hc' : Proper a b fun e => (c e : ℕ) := fun e f h1 h2 h3 => hc e f h1 h2 (Fin.ext h3)
  obtain ⟨g, hg1, hg2⟩ := exists_list_coloring a b (fun e => (c e : ℕ)) hc' _ univ L rfl (fun e _ => by
    refine lt_of_lt_of_le ?_ (hL e)
    suffices h : #(univ.filter (Pref a b (fun e => (c e : ℕ)) e)) < k by convert h
    have hinj : ∀ f ∈ univ.filter (Pref a b (fun e => (c e : ℕ)) e), ∀ f' ∈ univ.filter (Pref a b (fun e => (c e : ℕ)) e),
        c f = c f' → f = f' := by
      intro f hf f' hf' hcc
      have hf := (mem_filter.1 hf).2
      have hf' := (mem_filter.1 hf').2
      by_contra hne
      simp only [Pref] at hf hf'
      rw [hcc] at hf
      rcases hf with hf | hf <;> rcases hf' with hf' | hf'
      · exact hc f f' hne (.inl (hf.1.symm.trans hf'.1)) hcc
      · omega
      · omega
      · exact hc f f' hne (.inr (hf.1.symm.trans hf'.1)) hcc
    have h1 : #(univ.filter (Pref a b (fun e => (c e : ℕ)) e)) ≤ #((univ : Finset (Fin k)).erase (c e)) := by
      refine card_le_card_of_injOn c (fun f hf => ?_) hinj
      have hf := (mem_filter.1 hf).2
      refine mem_erase.2 ⟨fun h => ?_, mem_univ _⟩
      simp only [Pref] at hf; rw [h] at hf; omega
    rw [card_erase_of_mem (mem_univ _), card_univ, Fintype.card_fin] at h1
    omega)
  exact ⟨g, fun e => hg1 e (mem_univ e), fun e f => hg2 e (mem_univ e) f (mem_univ f)⟩

theorem maxDegree_le [Fintype X] [Fintype Y] {a : E → X} {b : E → Y} {k : ℕ} (h : EdgeColorable a b k) :
    maxDegree a b ≤ k := by
  obtain ⟨c, hc⟩ := h
  have key : ∀ s : Finset E, (∀ e ∈ s, ∀ f ∈ s, a e = a f ∨ b e = b f) → #s ≤ k := by
    intro s hs
    have := card_le_card_of_injOn (s := s) (t := (univ : Finset (Fin k))) c (fun _ _ => mem_univ _) fun e he f hf h => by
      by_contra hne; exact hc e f hne (hs e he f hf) h
    simpa using this
  refine max_le (Finset.sup_le fun x _ => key _ fun e he f hf => ?_) (Finset.sup_le fun y _ => key _ fun e he f hf => ?_)
  · exact .inl ((mem_filter.1 he).2.trans (mem_filter.1 hf).2.symm)
  · exact .inr ((mem_filter.1 he).2.trans (mem_filter.1 hf).2.symm)

/-- Q5278348, **Galvin's theorem**: for a finite bipartite multigraph, the list chromatic index (the smallest `k` such that
the edges can be coloured properly from any lists of `k` colours) is equal to the chromatic index (the smallest `k`
such that the edges can be coloured properly with `k` colours); both are the maximal degree. -/
theorem galvin [Fintype X] [Fintype Y] (a : E → X) (b : E → Y) :
    IsLeast {k | EdgeChoosable a b k} (maxDegree a b) ∧ IsLeast {k | EdgeColorable a b k} (maxDegree a b) := by
  refine ⟨⟨choosable_of_colorable (edgeColorable a b le_rfl), fun k hk => maxDegree_le (k := k) ?_⟩,
    edgeColorable a b le_rfl, fun k hk => maxDegree_le hk⟩
  obtain ⟨c, -, hc⟩ := hk (Fin k) (fun _ => univ) (by simp)
  exact ⟨c, hc⟩

end Thousand.Galvin
