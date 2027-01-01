import Mathlib.Combinatorics.SimpleGraph.Extremal.ErdosStoneSimonovits
import Mathlib.Combinatorics.SimpleGraph.Extremal.TuranDensity
import Mathlib.Combinatorics.SimpleGraph.Extremal.Zarankiewicz
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Analysis.Asymptotics.Lemmas
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

/-! # The Kővári–Sós–Turán theorem and the Erdős–Stone theorem -/

namespace Thousand.Extremal

open SimpleGraph Finset Filter Asymptotics
open scoped Topology

/-! ## Kővári–Sós–Turán -/

theorem descFactorial_bound {d m s : ℕ} (hd : d ≤ m) (hs : s ≤ m) :
    (d + 1 - s) ^ s * m.descFactorial s ≤ d.descFactorial s * (m + 1 - s) ^ s := by
  rw [Nat.descFactorial_eq_prod_range, Nat.descFactorial_eq_prod_range]
  have h1 : ∀ x : ℕ, x ^ s = ∏ _i ∈ range s, x := by simp
  rw [h1, h1, ← prod_mul_distrib, ← prod_mul_distrib]
  refine prod_le_prod' fun i hi => ?_
  have hi := mem_range.1 hi
  rcases Nat.lt_or_ge d s with h | h
  · rw [Nat.sub_eq_zero_of_le (by omega)]; simp
  · obtain ⟨a, rfl⟩ := Nat.exists_eq_add_of_le h
    obtain ⟨b, rfl⟩ := Nat.exists_eq_add_of_le hd
    obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_lt hi
    have e1 : i + j + 1 + a + 1 - (i + j + 1) = a + 1 := by omega
    have e2 : i + j + 1 + a + b - i = j + 1 + a + b := by omega
    have e3 : i + j + 1 + a - i = j + 1 + a := by omega
    have e4 : i + j + 1 + a + b + 1 - (i + j + 1) = a + b + 1 := by omega
    rw [e1, e2, e3, e4]
    nlinarith [Nat.zero_le (b * j)]

/-- The double count: `N w` are subsets of an `m`-set such that no `t` of them have `s` common elements. -/
theorem double_count {m n s t : ℕ} (hs : s ≤ m) (ht : 1 ≤ t) (N : Fin n → Finset (Fin m))
    (hN : ∀ A : Finset (Fin m), #A = s → #(univ.filter fun w => A ⊆ N w) < t) :
    ∑ w, (#(N w) + 1 - s) ^ s ≤ (t - 1) * (m + 1 - s) ^ s := by
  have h1 : ∑ w, (#(N w)).choose s ≤ m.choose s * (t - 1) := by
    calc ∑ w, (#(N w)).choose s = ∑ w, #((powersetCard s univ).filter fun A => A ⊆ N w) := by
          refine sum_congr rfl fun w _ => ?_
          rw [← card_powersetCard]; congr 1; ext A; simp [mem_powersetCard, and_comm]
      _ = ∑ A ∈ powersetCard s (univ : Finset (Fin m)), #(univ.filter fun w => A ⊆ N w) := by
          simp_rw [card_filter]; rw [sum_comm]
      _ ≤ ∑ _A ∈ powersetCard s (univ : Finset (Fin m)), (t - 1) := by
          refine sum_le_sum fun A hA => ?_
          have := hN A (mem_powersetCard.1 hA).2
          omega
      _ = m.choose s * (t - 1) := by simp
  have h2 : 0 < m.descFactorial s := Nat.descFactorial_pos.2 hs
  refine Nat.le_of_mul_le_mul_right (c := m.descFactorial s) ?_ h2
  calc (∑ w, (#(N w) + 1 - s) ^ s) * m.descFactorial s
      = ∑ w, (#(N w) + 1 - s) ^ s * m.descFactorial s := by rw [sum_mul]
    _ ≤ ∑ w, (#(N w)).descFactorial s * (m + 1 - s) ^ s :=
        sum_le_sum fun w _ => descFactorial_bound (by simpa using card_le_univ (N w)) hs
    _ = (∑ w, (#(N w)).choose s) * (s.factorial * (m + 1 - s) ^ s) := by
        rw [sum_mul]; refine sum_congr rfl fun w _ => ?_
        rw [Nat.descFactorial_eq_factorial_mul_choose]; ring
    _ ≤ m.choose s * (t - 1) * (s.factorial * (m + 1 - s) ^ s) := Nat.mul_le_mul_right _ h1
    _ = (t - 1) * (m + 1 - s) ^ s * m.descFactorial s := by
        rw [Nat.descFactorial_eq_factorial_mul_choose]; ring

/-- The power mean step: bound for the sum of the sizes of subsets `N w` of an `m`-set such that no `s` elements are in
`t` of them. -/
theorem sum_card_le {m n s t : ℕ} (hs1 : 1 ≤ s) (hs : s ≤ m) (ht : 1 ≤ t) (N : Fin n → Finset (Fin m))
    (hN : ∀ A : Finset (Fin m), #A = s → #(univ.filter fun w => A ⊆ N w) < t) :
    (∑ w, #(N w) : ℝ) ≤
      ((t : ℝ) - 1) ^ (1 / s : ℝ) * ((m : ℝ) - s + 1) * (n : ℝ) ^ (1 - 1 / s : ℝ) + ((s : ℝ) - 1) * n := by
  have hs1' : (1 : ℝ) ≤ s := by exact_mod_cast hs1
  have hs' : (s : ℝ) ≤ m := by exact_mod_cast hs
  have ht' : (1 : ℝ) ≤ t := by exact_mod_cast ht
  have hpos : 0 ≤ ((t : ℝ) - 1) ^ (1 / s : ℝ) * ((m : ℝ) - s + 1) * (n : ℝ) ^ (1 - 1 / s : ℝ) :=
    mul_nonneg (mul_nonneg (Real.rpow_nonneg (by linarith) _) (by linarith)) (by positivity)
  have hcount := double_count (s := s) (t := t) hs ht N hN
  -- power mean inequality
  set X : ℝ := ∑ w, ((#(N w) + 1 - s : ℕ) : ℝ) with hX
  have hX0 : 0 ≤ X := by positivity
  have hpow : X ^ s ≤ (n : ℝ) ^ (s - 1) * (((t : ℝ) - 1) * ((m : ℝ) - s + 1) ^ s) := by
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp only [hX, univ_eq_empty, sum_empty]
      rw [zero_pow (by omega)]
      exact mul_nonneg (by positivity) (mul_nonneg (by linarith) (pow_nonneg (by linarith) _))
    have h1 := pow_sum_div_card_le_sum_pow (s := (univ : Finset (Fin n))) (f := fun w => ((#(N w) + 1 - s : ℕ) : ℝ))
      (fun _ _ => by positivity) (s - 1)
    rw [Nat.sub_add_cancel hs1, card_univ, Fintype.card_fin, div_le_iff₀ (by positivity), mul_comm] at h1
    refine h1.trans (mul_le_mul_of_nonneg_left ?_ (by positivity))
    have h2 : ((∑ w, (#(N w) + 1 - s) ^ s : ℕ) : ℝ) ≤ (((t - 1) * (m + 1 - s) ^ s : ℕ) : ℝ) := by
      exact_mod_cast hcount
    push_cast [Nat.cast_sub ht, Nat.cast_sub (show s ≤ m + 1 by omega)] at h2
    rw [show (m : ℝ) - s + 1 = m + 1 - s by ring]
    exact h2
  have hXle : X ≤ ((t : ℝ) - 1) ^ (1 / s : ℝ) * ((m : ℝ) - s + 1) * (n : ℝ) ^ (1 - 1 / s : ℝ) := by
    refine le_of_pow_le_pow_left₀ (n := s) (by omega) hpos (hpow.trans (le_of_eq ?_))
    have hs0 : (s : ℝ) ≠ 0 := by positivity
    rw [mul_pow, mul_pow, ← Real.rpow_natCast (((t : ℝ) - 1) ^ (1 / s : ℝ)), ← Real.rpow_mul (by linarith),
      one_div_mul_cancel hs0, Real.rpow_one, ← Real.rpow_natCast ((n : ℝ) ^ (1 - 1 / s : ℝ)),
      ← Real.rpow_mul (by positivity),
      show (1 - 1 / s : ℝ) * s = ((s - 1 : ℕ) : ℝ) by push_cast [Nat.cast_sub hs1]; field_simp, Real.rpow_natCast]
    ring
  have hsum : (∑ w, #(N w) : ℝ) ≤ X + ((s : ℝ) - 1) * n := by
    rw [hX]
    have h1 : ((s : ℝ) - 1) * n = ∑ _w : Fin n, ((s : ℝ) - 1) := by simp; ring
    rw [h1, ← sum_add_distrib]
    refine sum_le_sum fun w _ => ?_
    have h2 : #(N w) + 1 ≤ (#(N w) + 1 - s) + s := by omega
    have h3 : ((#(N w) + 1 : ℕ) : ℝ) ≤ (((#(N w) + 1 - s) + s : ℕ) : ℝ) := by exact_mod_cast h2
    push_cast at h3
    linarith
  linarith

open Classical in
/-- Q8066611, **Kővári–Sós–Turán theorem** in the one-sided form of Zarankiewicz's problem: let `E` be the edges of a
bipartite graph between `V` (with `m` vertices) and `W` (with `n` vertices). If there are no `s` vertices of `V` and
`t` vertices of `W` that are all joined, then the number of edges is at most
`(t - 1)^(1/s) (m - s + 1) n^(1 - 1/s) + (s - 1) n` (`1 ≤ s ≤ m`, `1 ≤ t`). The other orientation (`t` vertices of `V`
and `s` of `W`) is allowed. -/
theorem kovari_sos_turan_bipartite {V W : Type*} [Fintype V] [Fintype W] (E : V → W → Prop) {s t : ℕ} (hs1 : 1 ≤ s)
    (hs : s ≤ Fintype.card V) (ht : 1 ≤ t)
    (hfree : ¬ ∃ (A : Finset V) (B : Finset W), #A = s ∧ #B = t ∧ ∀ v ∈ A, ∀ w ∈ B, E v w) :
    (#(univ.filter fun e : V × W => E e.1 e.2) : ℝ) ≤
      ((t : ℝ) - 1) ^ (1 / s : ℝ) * ((Fintype.card V : ℝ) - s + 1) * (Fintype.card W : ℝ) ^ (1 - 1 / s : ℝ) +
        ((s : ℝ) - 1) * Fintype.card W := by
  let e := Fintype.equivFin V
  let f := Fintype.equivFin W
  have h1 := sum_card_le hs1 hs ht (fun w => univ.filter fun v => E (e.symm v) (f.symm w)) (by
    intro A hA
    by_contra hcon
    push Not at hcon
    obtain ⟨B, hB, hBt⟩ := exists_subset_card_eq hcon
    refine hfree ⟨A.map e.symm.toEmbedding, B.map f.symm.toEmbedding, by simp [hA], by simp [hBt], ?_⟩
    intro v hv w hw
    obtain ⟨v', hv', rfl⟩ := Finset.mem_map.1 hv
    obtain ⟨w', hw', rfl⟩ := Finset.mem_map.1 hw
    exact (mem_filter.1 ((mem_filter.1 (hB hw')).2 hv')).2)
  refine le_trans (le_of_eq ?_) h1
  rw [← Nat.cast_sum, Nat.cast_inj]
  simp only [card_filter]
  rw [Fintype.sum_prod_type, sum_comm, ← Equiv.sum_comp f.symm]
  exact sum_congr rfl fun w _ => (Equiv.sum_comp e.symm _).symm

/-- Q8066611, **Kővári–Sós–Turán theorem**, for bipartite graphs: a bipartite graph with classes of `m` and `n`
vertices that contains no complete bipartite graph `K_{s,t}` has at most
`(t - 1)^(1/s) (m - s + 1) n^(1 - 1/s) + (s - 1) n` edges (`1 ≤ s ≤ m`, `1 ≤ t`). `zarankiewicz m n s t` is Mathlib's
name for the largest number of edges of such a graph. -/
theorem zarankiewicz_le {m n s t : ℕ} (hs1 : 1 ≤ s) (hs : s ≤ m) (ht : 1 ≤ t) :
    (zarankiewicz m n s t : ℝ) ≤
      ((t : ℝ) - 1) ^ (1 / s : ℝ) * ((m : ℝ) - s + 1) * (n : ℝ) ^ (1 - 1 / s : ℝ) + ((s : ℝ) - 1) * n := by
  have hs1' : (1 : ℝ) ≤ s := by exact_mod_cast hs1
  have hs' : (s : ℝ) ≤ m := by exact_mod_cast hs
  have ht' : (1 : ℝ) ≤ t := by exact_mod_cast ht
  have hpos : 0 ≤ ((t : ℝ) - 1) ^ (1 / s : ℝ) * ((m : ℝ) - s + 1) * (n : ℝ) ^ (1 - 1 / s : ℝ) :=
    mul_nonneg (mul_nonneg (Real.rpow_nonneg (by linarith) _) (by linarith)) (by positivity)
  rw [zarankiewicz_le_iff_of_nonneg (V := Fin m) (W := Fin n) (α := Fin s) (β := Fin t) (by simp) (by simp) (by simp)
    (by simp) (add_nonneg hpos (mul_nonneg (by linarith) (by positivity)))]
  intro G _ hG hfree
  classical
  set N : Fin n → Finset (Fin m) := fun w => univ.filter fun v => G.Adj (Sum.inl v) (Sum.inr w) with hN
  have hbip : G.IsBipartiteWith ((univ.map Function.Embedding.inl : Finset (Fin m ⊕ Fin n)) : Set (Fin m ⊕ Fin n))
      ((univ.map Function.Embedding.inr : Finset (Fin m ⊕ Fin n)) : Set (Fin m ⊕ Fin n)) := by
    refine ⟨?_, ?_⟩
    · rw [Set.disjoint_left]; intro x; simp; rintro y rfl; simp
    · intro v w hvw
      have := hG hvw
      rcases v with v | v <;> rcases w with w | w <;> simp at this ⊢
  have hedge : #G.edgeFinset = ∑ w, #(N w) := by
    rw [← isBipartiteWith_sum_degrees_eq_card_edges' hbip, sum_map]
    refine sum_congr rfl fun w _ => ?_
    have h1 : G.neighborFinset (Sum.inr w) = (N w).map Function.Embedding.inl := by
      ext x
      rcases x with v | v
      · simp [hN, adj_comm]
      · simp only [mem_neighborFinset, Finset.mem_map, Function.Embedding.inl_apply, reduceCtorEq,
          and_false, exists_false, iff_false]
        intro h; have := hG h; simp at this
    change G.degree (Sum.inr w) = _
    rw [← card_neighborFinset_eq_degree, h1, card_map]
  rw [hedge]; push_cast
  refine sum_card_le hs1 hs ht N ?_
  intro A hA
  by_contra hcon
  push Not at hcon
  obtain ⟨B, hB, hBt⟩ := exists_subset_card_eq hcon
  apply hfree
  rw [completeBipartiteGraph_isContained_iff]
  refine ⟨A.map Function.Embedding.inl, B.map Function.Embedding.inr, by simp [hA], by simp [hBt], ?_⟩
  intro x hx y hy
  obtain ⟨v, hv, rfl⟩ := Finset.mem_map.1 (mem_coe.1 hx)
  obtain ⟨w, hw, rfl⟩ := Finset.mem_map.1 (mem_coe.1 hy)
  have h1 := (mem_filter.1 (hB hw)).2 hv
  exact (mem_filter.1 h1).2

/-- Q8066611, **Kővári–Sós–Turán theorem**, for arbitrary graphs: a graph with `n ≥ s` vertices that contains no
`K_{s,t}` has at most `((t - 1)^(1/s) (n - s + 1) n^(1 - 1/s) + (s - 1) n) / 2` edges. -/
theorem kovari_sos_turan {n s t : ℕ} (hs1 : 1 ≤ s) (hs : s ≤ n) (ht : 1 ≤ t) :
    (extremalNumber n (completeBipartiteGraph (Fin s) (Fin t)) : ℝ) ≤
      (((t : ℝ) - 1) ^ (1 / s : ℝ) * ((n : ℝ) - s + 1) * (n : ℝ) ^ (1 - 1 / s : ℝ) + ((s : ℝ) - 1) * n) / 2 := by
  have : Nonempty (Fin s) := ⟨⟨0, hs1⟩⟩
  have : Nonempty (Fin t) := ⟨⟨0, ht⟩⟩
  have h1 := two_mul_extremalNumber_le_zarankiewicz_symm (n := n) (α := Fin s) (β := Fin t) (s := s) (t := t)
    (by simp) (by simp)
  have h2 : (2 : ℝ) * extremalNumber n (completeBipartiteGraph (Fin s) (Fin t)) ≤ zarankiewicz n n s t := by
    exact_mod_cast h1
  linarith [zarankiewicz_le (n := n) hs1 hs ht]

/-- Q8066611, **Kővári–Sós–Turán theorem**, asymptotic form: `ex(n, K_{s,t}) = O(n^(2 - 1/s))`. -/
theorem kovari_sos_turan_isBigO {s t : ℕ} (hs1 : 1 ≤ s) (ht : 1 ≤ t) :
    (fun n : ℕ => (extremalNumber n (completeBipartiteGraph (Fin s) (Fin t)) : ℝ)) =O[atTop]
      fun n : ℕ => (n : ℝ) ^ (2 - 1 / s : ℝ) := by
  have hs1' : (1 : ℝ) ≤ s := by exact_mod_cast hs1
  have ht' : (1 : ℝ) ≤ t := by exact_mod_cast ht
  refine IsBigO.of_bound (((t : ℝ) - 1) ^ (1 / s : ℝ) + s) ?_
  filter_upwards [eventually_ge_atTop s] with n hn
  have hn' : (s : ℝ) ≤ n := by exact_mod_cast hn
  have hn1 : (1 : ℝ) ≤ n := hs1'.trans hn'
  rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg (by positivity)]
  refine (kovari_sos_turan hs1 hn ht).trans ?_
  have hT : 0 ≤ ((t : ℝ) - 1) ^ (1 / s : ℝ) := Real.rpow_nonneg (by linarith) _
  have e1 : (n : ℝ) ^ (2 - 1 / s : ℝ) = n * (n : ℝ) ^ (1 - 1 / s : ℝ) := by
    rw [show (2 - 1 / s : ℝ) = 1 + (1 - 1 / s) by ring, Real.rpow_add (by linarith), Real.rpow_one]
  have e2 : 1 ≤ (n : ℝ) ^ (1 - 1 / s : ℝ) := by
    refine Real.one_le_rpow hn1 ?_
    rw [sub_nonneg, div_le_one (by linarith)]; exact hs1'
  rw [e1]
  set y := (n : ℝ) ^ (1 - 1 / s : ℝ)
  set T := ((t : ℝ) - 1) ^ (1 / s : ℝ)
  have h1 : T * ((n : ℝ) - s + 1) * y ≤ T * (n * y) := by
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_right (by linarith) (by linarith)) hT
  have h2 : ((s : ℝ) - 1) * n ≤ s * (n * y) := by
    have : (n : ℝ) ≤ n * y := le_mul_of_one_le_right (by linarith) e2
    nlinarith
  have h3 : 0 ≤ T * (n * y) := by positivity
  have h4 : 0 ≤ s * (n * y) := by positivity
  nlinarith

/-! ## Erdős–Stone -/

/-- If `H`-free graphs on `n` vertices have minimum degree less than `c n` for large `n`, the Turán density of `H` is at
most `c`. -/
theorem turanDensity_le_of_minDegree {W : Type*} {H : SimpleGraph W} (hH : H ≠ ⊥) {c : ℝ}
    (h : ∀ᶠ n in atTop, ∀ {G : SimpleGraph (Fin n)} [DecidableRel G.Adj], c * n ≤ G.minDegree → H ⊑ G) :
    turanDensity H ≤ c := by
  classical
  obtain ⟨n₀, hn₀⟩ := eventually_atTop.1 h
  have step : ∀ n, n₀ ≤ n → (extremalNumber (n + 1) H : ℝ) ≤ extremalNumber n H + c * (n + 1) := by
    intro n hn
    obtain ⟨G, _, hG⟩ := exists_isExtremal_free (V := Fin (n + 1)) hH
    have hmin : (G.minDegree : ℝ) < c * (n + 1) := by
      by_contra hcon
      push Not at hcon
      exact hG.prop (hn₀ (n + 1) (by omega) (G := G) (by push_cast; exact hcon))
    obtain ⟨v, hv⟩ := G.exists_minimal_degree_vertex
    have h1 := card_edgeFinset_deleteIncidenceSet_le_extremalNumber hG.prop v
    have h2 := card_edgeFinset_of_isExtremal_free hG
    rw [card_edgeFinset_deleteIncidenceSet, h2] at h1
    simp only [Fintype.card_fin, Nat.add_sub_cancel] at h1 h2
    have h3 : extremalNumber (n + 1) H ≤ extremalNumber n H + G.minDegree := by rw [hv]; omega
    have h4 : (extremalNumber (n + 1) H : ℝ) ≤ extremalNumber n H + G.minDegree := by exact_mod_cast h3
    linarith
  have sum : ∀ k : ℕ, (extremalNumber (n₀ + k) H : ℝ) ≤
      extremalNumber n₀ H + c * (((n₀ + k : ℝ)) * (n₀ + k + 1) / 2 - n₀ * (n₀ + 1) / 2) := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have := step (n₀ + k) (by omega)
      push_cast at this ⊢
      rw [← add_assoc]
      linarith
  set A : ℝ := (extremalNumber n₀ H : ℝ) - c * (n₀ * (n₀ + 1) / 2) with hA
  have hn1 : Tendsto (fun n : ℕ => (n : ℝ) - 1) atTop atTop :=
    tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
  have l1 : Tendsto (fun n : ℕ => A / ((n : ℝ) * (n - 1) / 2)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop ((tendsto_natCast_atTop_atTop.atTop_mul_atTop₀ hn1).atTop_div_const two_pos)
  have l2 : Tendsto (fun n : ℕ => c * (1 + 2 / ((n : ℝ) - 1))) atTop (𝓝 (c * (1 + 0))) :=
    (tendsto_const_nhds.add (tendsto_const_nhds.div_atTop hn1)).const_mul c
  have l3 := l1.add l2
  rw [add_zero, mul_one, zero_add] at l3
  refine le_of_tendsto_of_tendsto (tendsto_turanDensity H) l3 ?_
  filter_upwards [eventually_ge_atTop (n₀ + 2)] with n hn
  obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (show n₀ ≤ n by omega)
  have h1 := sum k
  have h2 : (2 : ℝ) ≤ ((n₀ + k : ℕ) : ℝ) := by exact_mod_cast (by omega : 2 ≤ n₀ + k)
  rw [Nat.cast_choose_two]
  rw [show (n₀ : ℝ) + k = ((n₀ + k : ℕ) : ℝ) by push_cast; ring] at h1
  set x : ℝ := ((n₀ + k : ℕ) : ℝ)
  have hx : 0 < x * (x - 1) / 2 := by have : 0 < x - 1 := by linarith
                                      positivity
  have hx1 : x - 1 ≠ 0 := by linarith
  have hx0 : x ≠ 0 := by linarith
  have e : A / (x * (x - 1) / 2) + c * (1 + 2 / (x - 1)) = (A + c * (x * (x + 1) / 2)) / (x * (x - 1) / 2) := by
    field_simp; ring
  rw [e]
  refine div_le_div_of_nonneg_right ?_ hx.le
  rw [hA]; linarith

/-- The Turán density of a graph that cannot be coloured with `r ≥ 1` colours is at least `1 - 1/r`. -/
theorem le_turanDensity {W : Type*} {H : SimpleGraph W} {r : ℕ} (hr : 1 ≤ r) (hH : ¬ H.Colorable r) :
    1 - 1 / (r : ℝ) ≤ turanDensity H := by
  have hr' : (1 : ℝ) ≤ r := by exact_mod_cast hr
  -- the complete equipartite graphs `K_r(m)` are `H`-free
  have hlow : ∀ m : ℕ, ((r.choose 2 * m ^ 2 : ℕ) : ℝ) ≤ extremalNumber (r * m) H := by
    intro m
    have h1 : H.Free (completeEquipartiteGraph r m) := by
      rintro ⟨f⟩
      exact hH ⟨Hom.comp (⟨Prod.fst, id⟩ : (completeEquipartiteGraph r m).Coloring (Fin r)) f.toHom⟩
    have h2 := card_edgeFinset_le_extremalNumber h1
    rw [card_edgeFinset_completeEquipartiteGraph, Fintype.card_prod, Fintype.card_fin, Fintype.card_fin] at h2
    exact_mod_cast h2
  have hsub : Tendsto (fun m : ℕ => r * m) atTop atTop :=
    tendsto_atTop_mono (fun m => Nat.le_mul_of_pos_left m (by omega)) tendsto_id
  refine ge_of_tendsto ((tendsto_turanDensity H).comp hsub) ?_
  filter_upwards [eventually_ge_atTop 2] with m hm
  have hm' : (2 : ℝ) ≤ m := by exact_mod_cast hm
  have hrm : (2 : ℝ) ≤ r * m := by nlinarith
  have h1 := hlow m
  push_cast [Nat.cast_choose_two] at h1
  simp only [Function.comp_apply]
  rw [Nat.cast_choose_two]
  push_cast
  have hD : 0 < (r : ℝ) * m * (r * m - 1) / 2 := by
    have : 0 < (r : ℝ) * m - 1 := by linarith
    positivity
  rw [le_div_iff₀ hD]
  refine le_trans ?_ h1
  have e : (1 - 1 / (r : ℝ)) * (r * m * (r * m - 1) / 2) = (r - 1) * m * (r * m - 1) / 2 := by
    field_simp
  rw [e]
  have h2 : 0 ≤ ((r : ℝ) - 1) * m := mul_nonneg (by linarith) (by linarith)
  nlinarith

/-- `K_{r+1}(t)` with `t ≥ 1` is not `r`-colourable. -/
theorem not_colorable {r t : ℕ} (ht : 1 ≤ t) : ¬ (completeEquipartiteGraph (r + 1) t).Colorable r := by
  rintro ⟨c⟩
  have hinj : Function.Injective fun i : Fin (r + 1) => c (i, ⟨0, ht⟩) := by
    intro i j hij
    by_contra hne
    exact c.valid (v := (i, ⟨0, ht⟩)) (w := (j, ⟨0, ht⟩)) hne hij
  have := Fintype.card_le_of_injective _ hinj
  simp at this

theorem turanDensity_equipartite {r t : ℕ} (hr : 1 ≤ r) (ht : 1 ≤ t) :
    turanDensity (completeEquipartiteGraph (r + 1) t) = 1 - 1 / r := by
  refine le_antisymm (le_of_forall_pos_le_add fun ε hε => ?_) (le_turanDensity hr (not_colorable ht))
  refine turanDensity_le_of_minDegree ?_ ?_
  · intro h
    have h1 : (completeEquipartiteGraph (r + 1) t).Adj (⟨0, by omega⟩, ⟨0, ht⟩) (⟨1, by omega⟩, ⟨0, ht⟩) := by
      rw [completeEquipartiteGraph_adj]; simp
    rw [h] at h1; exact h1
  · filter_upwards [eventually_completeEquipartiteGraph_isContained_of_minDegree hε r t] with n hn
    intro G _ hG
    exact hn hG

/-- Q5385326, **Erdős–Stone theorem**: for `r ≥ 1` and `t ≥ 1` the largest number of edges of a graph with `n` vertices
that does not contain `K_{r+1}(t)`, the complete `(r+1)`-partite graph with `t` vertices in every class, is
`(1 - 1/r + o(1)) n(n-1)/2`. -/
theorem erdos_stone {r t : ℕ} (hr : 1 ≤ r) (ht : 1 ≤ t) :
    Tendsto (fun n : ℕ => (extremalNumber n (completeEquipartiteGraph (r + 1) t) : ℝ) / n.choose 2) atTop
      (𝓝 (1 - 1 / r)) := by
  rw [← turanDensity_equipartite hr ht]
  exact tendsto_turanDensity _

/-- Q5385326, **Erdős–Stone theorem** for an arbitrary finite graph `H` of chromatic number `r + 1 ≥ 2` (the
Erdős–Stone–Simonovits form): `ex(n, H) = (1 - 1/(χ(H) - 1) + o(1)) n(n-1)/2`. -/
theorem erdos_stone_simonovits {W : Type*} [Finite W] {H : SimpleGraph W} {r : ℕ} (hr : 1 ≤ r)
    (hH : H.chromaticNumber = r + 1) :
    Tendsto (fun n : ℕ => (extremalNumber n H : ℝ) / n.choose 2) atTop (𝓝 (1 - 1 / r)) := by
  classical
  have := Fintype.ofFinite W
  have h1 : H.Colorable (r + 1) := chromaticNumber_le_iff_colorable.1 (by rw [hH]; push_cast; rfl)
  have h2 : ¬ H.Colorable r := fun h => by
    have h3 := chromaticNumber_le_iff_colorable.2 h
    rw [hH] at h3
    have : ((r + 1 : ℕ) : ℕ∞) ≤ r := by push_cast; exact h3
    have := Nat.cast_le.1 this
    omega
  obtain ⟨c⟩ := h1
  have h4 := isContained_completeEquipartiteGraph_of_colorable c (Fintype.card W + 1) fun i =>
    (Fintype.card_subtype_le _).trans (Nat.le_succ _)
  have h5 : turanDensity H ≤ 1 - 1 / r := by
    refine le_of_tendsto_of_tendsto' (tendsto_turanDensity H) (erdos_stone hr (Nat.le_add_left 1 (Fintype.card W)))
      fun n => ?_
    have h6 : (extremalNumber n H : ℝ) ≤ extremalNumber n (completeEquipartiteGraph (r + 1) (Fintype.card W + 1)) := by
      exact_mod_cast h4.extremalNumber_le
    gcongr
  rw [← le_antisymm h5 (le_turanDensity hr h2)]
  exact tendsto_turanDensity H

end Thousand.Extremal
