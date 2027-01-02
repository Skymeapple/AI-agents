import Mathlib.Combinatorics.SimpleGraph.LapMatrix
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.LinearAlgebra.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.Matrix.Adjugate
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Tactic

/-! # Kirchhoff's matrix tree theorem

The rows of the reduced Laplacian are sums over the neighbours. Expanding the determinant gives a sum over the maps `f`
that choose a neighbour `f v` of every vertex `v ≠ r`. Such a map contributes 1 if every vertex reaches the root `r`
under iteration of `f`, and 0 otherwise; the maps of the first kind are the spanning trees, directed towards `r`. -/

namespace Thousand.Kirchhoff

open SimpleGraph Finset Matrix

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Every vertex reaches `r` under iteration of `f`. -/
def Reach (r : V) (f : V → V) : Prop := ∀ v, ∃ k : ℕ, f^[k] v = r

/-- The matrix with rows `e_v - e_{f v}` for `v ≠ r`, and `e_r`. -/
def mat (r : V) (f : V → V) : Matrix V V ℤ :=
  fun v => if v = r then Pi.single r 1 else Pi.single v 1 - Pi.single (f v) 1

/-- The number of steps to the root. -/
noncomputable def height {r : V} {f : V → V} (h : Reach r f) (v : V) : ℕ := Nat.find (h v)

theorem height_lt {r : V} {f : V → V} (h : Reach r f) {v : V} (hv : v ≠ r) : height h (f v) < height h v := by
  have h1 : f^[height h v] v = r := Nat.find_spec (h v)
  obtain ⟨m, hm⟩ : ∃ m, height h v = m + 1 := Nat.exists_eq_succ_of_ne_zero fun h0 => hv (by rw [h0] at h1; exact h1)
  rw [hm, Function.iterate_succ_apply] at h1
  rw [hm]
  exact Nat.lt_succ_of_le (Nat.find_min' (h (f v)) h1)

theorem det_mat_of_reach {r : V} {f : V → V} (h : Reach r f) : (mat r f).det = 1 := by
  have entry : ∀ v u, v ≠ u → mat r f v u ≠ 0 → height h u < height h v := by
    intro v u hvu hne
    unfold mat at hne
    split_ifs at hne with hv
    · subst hv; simp [Pi.single_apply, hvu.symm] at hne
    · by_cases hu : u = f v
      · rw [hu]; exact height_lt h hv
      · simp [Pi.single_apply, hvu.symm, hu] at hne
  have hb : BlockTriangular (mat r f) (OrderDual.toDual ∘ height h) := by
    intro v u huv
    by_contra hne
    have huv' : height h v < height h u := huv
    exact absurd (entry v u (by rintro rfl; exact lt_irrefl _ huv') hne) huv'.not_gt
  rw [hb.det]
  refine prod_eq_one fun a _ => ?_
  have : (mat r f).toSquareBlock (OrderDual.toDual ∘ height h) a = 1 := by
    ext ⟨v, hv⟩ ⟨u, hu⟩
    change mat r f v u = (1 : Matrix {x // (OrderDual.toDual ∘ height h) x = a} {x // (OrderDual.toDual ∘ height h) x = a} ℤ)
      ⟨v, hv⟩ ⟨u, hu⟩
    rw [Matrix.one_apply]
    split_ifs with hvu
    · have hvu : v = u := congrArg Subtype.val hvu
      subst hvu
      unfold mat
      split_ifs with hr
      · subst hr; simp
      · have : v ≠ f v := fun h' => (height_lt h hr).ne (by rw [← h'])
        simp [Pi.single_apply, this]
    · by_contra hne
      refine (entry v u (fun h' => hvu (Subtype.ext h')) hne).ne ?_
      exact OrderDual.toDual.injective (hu.trans hv.symm)
  rw [this, det_one]

theorem det_mat_of_not_reach {r : V} {f : V → V} (h : ¬ Reach r f) : (mat r f).det = 0 := by
  classical
  unfold Reach at h
  push Not at h
  obtain ⟨v₀, hv₀⟩ := h
  refine Matrix.exists_mulVec_eq_zero_iff.1 ⟨fun v => if ∀ k : ℕ, f^[k] v ≠ r then 1 else 0, fun h0 => ?_, ?_⟩
  · have := congrFun h0 v₀; simp [hv₀] at this
  · ext v
    by_cases hv : v = r
    · subst hv
      have : ¬ ∀ k : ℕ, f^[k] v ≠ v := fun h' => h' 0 rfl
      simp only [mulVec, mat, if_true, single_dotProduct, this, if_false, mul_zero, Pi.zero_apply]
    · have hiff : (∀ k : ℕ, f^[k] v ≠ r) ↔ ∀ k : ℕ, f^[k] (f v) ≠ r := by
        constructor
        · intro h' k; rw [← Function.iterate_succ_apply]; exact h' _
        · rintro h' (_ | k)
          · exact hv
          · rw [Function.iterate_succ_apply]; exact h' k
      simp only [mulVec, mat, hv, if_false, sub_dotProduct, single_dotProduct, one_mul, hiff, sub_self, Pi.zero_apply]

/-- The admissible choices: `f r = r`, and `f v` is a neighbour of `v` for `v ≠ r`. -/
def choices (G : SimpleGraph V) [DecidableRel G.Adj] (r : V) : Finset (V → V) :=
  Fintype.piFinset fun v => if v = r then {r} else G.neighborFinset v

theorem mem_choices {G : SimpleGraph V} [DecidableRel G.Adj] {r : V} {f : V → V} :
    f ∈ choices G r ↔ f r = r ∧ ∀ v, v ≠ r → G.Adj v (f v) := by
  rw [choices, Fintype.mem_piFinset]
  constructor
  · intro h
    refine ⟨by simpa using h r, fun v hv => ?_⟩
    have := h v
    rwa [if_neg hv, mem_neighborFinset] at this
  · rintro ⟨h1, h2⟩ v
    split_ifs with hv
    · subst hv; simpa using h1
    · rw [mem_neighborFinset]; exact h2 v hv

open Classical in
/-- Expansion of a principal cofactor of the Laplacian. -/
theorem adjugate_eq_card_reach (G : SimpleGraph V) [DecidableRel G.Adj] (r : V) :
    (G.lapMatrix ℤ).adjugate r r = #((choices G r).filter (Reach r)) := by
  rw [adjugate_apply]
  have h1 : (G.lapMatrix ℤ).updateRow r (Pi.single r 1) = fun v => ∑ u ∈ (if v = r then {r} else G.neighborFinset v),
      (if v = r then Pi.single r 1 else Pi.single v 1 - Pi.single u 1 : V → ℤ) := by
    ext v w
    by_cases hv : v = r
    · subst hv; simp
    · rw [updateRow_ne hv]
      simp only [hv, if_false]
      have h0 : G.lapMatrix ℤ v w = (if v = w then (G.degree v : ℤ) else 0) - if G.Adj v w then 1 else 0 := by
        simp [lapMatrix, degMatrix, diagonal_apply, adjMatrix_apply]
      rw [Finset.sum_sub_distrib, sum_const, card_neighborFinset_eq_degree, Pi.sub_apply, Pi.smul_apply,
        Finset.sum_apply, h0]
      simp [Pi.single_apply, eq_comm]
  rw [h1]
  have h2 := (detRowAlternating (n := V) (R := ℤ)).toMultilinearMap.map_sum_finset
    (A := fun v => if v = r then {r} else G.neighborFinset v)
    (g := fun v u => (if v = r then Pi.single r 1 else Pi.single v 1 - Pi.single u 1 : V → ℤ))
  refine h2.trans ?_
  change ∑ f ∈ choices G r, (mat r f).det = _
  rw [card_filter]
  push_cast
  refine sum_congr rfl fun f _ => ?_
  split_ifs with hf
  · exact det_mat_of_reach hf
  · exact det_mat_of_not_reach hf

/-- The graph with the edges `{v, f v}`. -/
def toGraph (f : V → V) : SimpleGraph V where
  Adj u v := u ≠ v ∧ (f u = v ∨ f v = u)
  symm := ⟨fun _ _ h => ⟨h.1.symm, h.2.symm⟩⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

theorem toGraph_adj {r : V} {f : V → V} (h : Reach r f) {v : V} (hv : v ≠ r) : (toGraph f).Adj v (f v) :=
  ⟨fun h' => (height_lt h hv).ne (by rw [← h']), .inl rfl⟩

/-- The path from `v` to the root starts with the edge to `f v`. -/
theorem exists_path {r : V} {f : V → V} (h : Reach r f) : ∀ (n : ℕ) (v : V), height h v = n →
    ∃ p : (toGraph f).Walk v r, p.IsPath ∧ (∀ w ∈ p.support, height h w ≤ n) ∧ (v ≠ r → p.snd = f v) := by
  intro n
  induction n using Nat.strong_induction_on with | _ n ih =>
  intro v hn
  by_cases hv : v = r
  · subst hv
    exact ⟨.nil, .nil, by simp [hn], fun h' => absurd rfl h'⟩
  · obtain ⟨p, hp, hp', -⟩ := ih (height h (f v)) (hn ▸ height_lt h hv) (f v) rfl
    refine ⟨.cons (toGraph_adj h hv) p, hp.cons fun hmem => ?_, ?_, fun _ => by simp⟩
    · exact absurd (hp' v hmem) (height_lt h hv).not_ge
    · intro w hw
      rw [Walk.support_cons, List.mem_cons] at hw
      rcases hw with rfl | hw
      · exact hn.le
      · exact (hp' w hw).trans (hn ▸ (height_lt h hv).le)

theorem isTree_toGraph {r : V} {f : V → V} (hr : f r = r) (h : Reach r f) : (toGraph f).IsTree := by
  have hreach : ∀ v, (toGraph f).Reachable v r := fun v => by
    obtain ⟨p, -⟩ := exists_path h _ v rfl
    exact ⟨p⟩
  have hconn : (toGraph f).Connected :=
    { preconnected := fun u v => (hreach u).trans (hreach v).symm, nonempty := ⟨r⟩ }
  rw [isTree_iff_connected_and_card]
  refine ⟨hconn, le_antisymm ?_ hconn.card_vert_le_card_edgeSet_add_one⟩
  have h1 : (toGraph f).edgeSet ⊆ ((univ.erase r).image fun v => s(v, f v) : Finset (Sym2 V)) := by
    intro e he
    induction e using Sym2.ind with | mk a b =>
    obtain ⟨hab, h2⟩ := he
    rw [coe_image]
    rcases h2 with h2 | h2
    · refine ⟨a, by simp; rintro rfl; exact hab (hr.symm.trans h2), by dsimp only; rw [h2]⟩
    · refine ⟨b, by simp; rintro rfl; exact hab (h2.symm.trans hr), by dsimp only; rw [h2, Sym2.eq_swap]⟩
  have h2 : Nat.card (toGraph f).edgeSet ≤ #(univ.erase r) := by
    refine (Nat.card_mono (Finset.finite_toSet _) h1).trans ?_
    rw [Nat.card_coe_set_eq, Set.ncard_coe_finset]
    exact card_image_le
  rw [card_erase_of_mem (mem_univ r), card_univ] at h2
  rw [Nat.card_eq_fintype_card (α := V)]
  have : 0 < Fintype.card V := Fintype.card_pos_iff.2 ⟨r⟩
  omega

/-- The parent map of a spanning tree. -/
theorem exists_parent {T : SimpleGraph V} (hT : T.IsTree) (r : V) :
    ∃ f : V → V, f r = r ∧ (∀ v, v ≠ r → T.Adj v (f v)) ∧ Reach r f ∧ toGraph f = T := by
  classical
  choose P hP hP' using fun v => hT.existsUnique_path v r
  let f : V → V := fun v => if v = r then r else (P v).snd
  have hr : f r = r := by simp [f]
  have hadj : ∀ v, v ≠ r → T.Adj v (f v) := by
    intro v hv
    simp only [f, hv, if_false]
    exact (P v).adj_snd (Walk.not_nil_of_ne hv)
  have hreach : ∀ {v : V} (p : T.Walk v r), p.IsPath → ∃ k : ℕ, f^[k] v = r := by
    intro v p
    induction p with
    | nil => intro _; exact ⟨0, rfl⟩
    | @cons v w r h q ih =>
      intro hp
      have hvr : v ≠ r := by
        rintro rfl
        exact ((Walk.cons_isPath_iff _ _).1 hp).2 q.end_mem_support
      obtain ⟨k, hk⟩ := ih P hP hP' hr hadj hp.of_cons
      refine ⟨k + 1, ?_⟩
      have h1 : f v = w := by
        simp only [f, hvr, if_false]
        rw [← hP' v _ hp]; simp
      rw [Function.iterate_succ_apply, h1, hk]
  have hR : Reach r f := fun v => hreach (P v) (hP v)
  refine ⟨f, hr, hadj, hR, ?_⟩
  have hle : toGraph f ≤ T := by
    rintro a b ⟨hab, rfl | rfl⟩
    · exact hadj a (by rintro rfl; exact hab hr.symm)
    · exact (hadj b (by rintro rfl; exact hab hr)).symm
  exact le_antisymm hle ((isTree_iff_minimal_connected.1 hT).2 (isTree_toGraph hr hR).connected hle)

open Classical in
/-- The spanning trees correspond to the choices that reach the root. -/
theorem card_reach_eq (G : SimpleGraph V) [DecidableRel G.Adj] (r : V) :
    #((choices G r).filter (Reach r)) = Nat.card {T : SimpleGraph V // T ≤ G ∧ T.IsTree} := by
  rw [Nat.card_eq_fintype_card, Fintype.card_subtype]
  refine card_bij (fun f _ => toGraph f) ?_ ?_ ?_
  · intro f hf
    obtain ⟨hf, hR⟩ := mem_filter.1 hf
    obtain ⟨h1, h2⟩ := mem_choices.1 hf
    refine mem_filter.2 ⟨mem_univ _, ?_, isTree_toGraph h1 hR⟩
    rintro a b ⟨hab, rfl | rfl⟩
    · exact h2 a (by rintro rfl; exact hab h1.symm)
    · exact (h2 b (by rintro rfl; exact hab h1)).symm
  · intro f hf g hg hfg
    obtain ⟨hf, hRf⟩ := mem_filter.1 hf
    obtain ⟨hg, hRg⟩ := mem_filter.1 hg
    have f1 := (mem_choices.1 hf).1
    have g1 := (mem_choices.1 hg).1
    funext v
    by_cases hv : v = r
    · rw [hv, f1, g1]
    · obtain ⟨p, hp, -, hp'⟩ := exists_path hRf _ v rfl
      obtain ⟨q, hq, -, hq'⟩ := exists_path hRg _ v rfl
      have key : ∀ {T T' : SimpleGraph V} (hT : T = T') (_ : T.IsTree) (p : T.Walk v r) (q : T'.Walk v r),
          p.IsPath → q.IsPath → p.snd = q.snd := by
        rintro T _ rfl hT p q hp hq
        rw [(hT.existsUnique_path v r).unique hp hq]
      rw [← hp' hv, ← hq' hv]
      exact key hfg (isTree_toGraph f1 hRf) p q hp hq
  · intro T hT
    obtain ⟨-, hTG, hT⟩ := mem_filter.1 hT
    obtain ⟨f, h1, h2, h3, h4⟩ := exists_parent hT r
    exact ⟨f, mem_filter.2 ⟨mem_choices.2 ⟨h1, fun v hv => hTG (h2 v hv)⟩, h3⟩, h4⟩

/-- All cofactors of a symmetric matrix with row sums 0 are equal. -/
theorem adjugate_const {A : Matrix V V ℤ} (hA : A *ᵥ 1 = 0) (hs : Aᵀ = A) (i j k l : V) :
    A.adjugate i j = A.adjugate k l := by
  have h1 : ∀ i i' j, A.adjugate i j = A.adjugate i' j := by
    intro i i' j
    rw [adjugate_apply, adjugate_apply, ← sub_eq_zero]
    have h2 : (A.updateRow j (Pi.single i 1 - Pi.single i' 1)).det = 0 := by
      refine Matrix.exists_mulVec_eq_zero_iff.1 ⟨1, fun h0 => one_ne_zero (congrFun h0 i), ?_⟩
      ext v
      by_cases hv : v = j
      · subst hv; simp [mulVec, dotProduct, Finset.sum_sub_distrib]
      · have := congrFun hA v
        simp only [mulVec] at this ⊢
        rw [updateRow_ne hv]; exact this
    rw [sub_eq_add_neg, det_updateRow_add, ← neg_one_smul ℤ, det_updateRow_smul] at h2
    linarith
  have h2 : ∀ i j, A.adjugate i j = A.adjugate j i := fun i j => by
    conv_lhs => rw [← hs, ← adjugate_transpose, transpose_apply]
  rw [h1 i l j, h2 l j, h1 j k l]

/-- Q2226691, **Kirchhoff's theorem** (matrix tree theorem): every cofactor of the Laplacian matrix (degree matrix minus
adjacency matrix) of a finite simple graph `G` is the number of spanning trees of `G`. The cofactors are the entries
of the adjugate matrix. -/
theorem kirchhoff (G : SimpleGraph V) [DecidableRel G.Adj] (i j : V) :
    (G.lapMatrix ℤ).adjugate i j = Nat.card {T : SimpleGraph V // T ≤ G ∧ T.IsTree} := by
  rw [adjugate_const (lapMatrix_mulVec_one_eq_zero ℤ G) (isSymm_lapMatrix ℤ G) i j i i, adjugate_eq_card_reach,
    card_reach_eq]

/-- Q2226691, **Kirchhoff's theorem** with the vertices `0, …, n`: deleting row `i` and column `j` of the Laplacian
leaves a matrix whose determinant is, up to the sign `(-1)^(i+j)`, the number of spanning trees. -/
theorem kirchhoff_minor {n : ℕ} (G : SimpleGraph (Fin (n + 1))) [DecidableRel G.Adj] (i j : Fin (n + 1)) :
    (-1) ^ (i + j : ℕ) * ((G.lapMatrix ℤ).submatrix i.succAbove j.succAbove).det =
      Nat.card {T : SimpleGraph (Fin (n + 1)) // T ≤ G ∧ T.IsTree} := by
  rw [← kirchhoff G j i, adjugate_fin_succ_eq_det_submatrix]

/-! ### The form with the eigenvalues -/

/-- The trace of the adjugate of a real symmetric matrix is the sum of the products of all eigenvalues but one. -/
theorem trace_adjugate {A : Matrix V V ℝ} (hA : A.IsHermitian) :
    A.adjugate.trace = ∑ i, ∏ j ∈ univ.erase i, hA.eigenvalues j := by
  have h1 := hA.spectral_theorem
  rw [Unitary.conjStarAlgAut_apply] at h1
  set U : Matrix V V ℝ := (hA.eigenvectorUnitary : Matrix V V ℝ) with hU
  have h2 : star U * U = 1 := Unitary.coe_star_mul_self hA.eigenvectorUnitary
  conv_lhs => rw [h1]
  rw [adjugate_mul_distrib, adjugate_mul_distrib, ← Matrix.mul_assoc, Matrix.trace_mul_comm, ← Matrix.mul_assoc,
    ← adjugate_mul_distrib, h2, adjugate_one, Matrix.one_mul, adjugate_diagonal, trace_diagonal]
  rfl

/-- The real Laplacian is symmetric. -/
theorem lap_hermitian (G : SimpleGraph V) [DecidableRel G.Adj] : (G.lapMatrix ℝ).IsHermitian :=
  isHermitian_lapMatrix ℝ G

theorem sum_prod_eigenvalues (G : SimpleGraph V) [DecidableRel G.Adj] :
    ∑ i, ∏ j ∈ univ.erase i, (lap_hermitian G).eigenvalues j =
      Fintype.card V * Nat.card {T : SimpleGraph V // T ≤ G ∧ T.IsTree} := by
  have h1 : G.lapMatrix ℝ = (Int.castRingHom ℝ).mapMatrix (G.lapMatrix ℤ) := by
    ext i j
    have h : ∀ (R : Type) [Ring R], G.lapMatrix R i j =
        (if i = j then (G.degree i : R) else 0) - if G.Adj i j then 1 else 0 := fun R _ => by
      simp [lapMatrix, degMatrix, diagonal_apply, adjMatrix_apply]
    change G.lapMatrix ℝ i j = ((G.lapMatrix ℤ i j : ℤ) : ℝ)
    rw [h ℝ, h ℤ]
    split_ifs <;> simp
  have h2 : (G.lapMatrix ℝ).adjugate.trace = ∑ i, ((G.lapMatrix ℤ).adjugate i i : ℝ) := by
    rw [h1, ← RingHom.map_adjugate]; rfl
  rw [← trace_adjugate, h2]
  simp [kirchhoff]

/-- Q2226691, **Kirchhoff's theorem** with eigenvalues: 0 is an eigenvalue `λ i₀` of the Laplacian matrix of `G`, and
the product of all the other eigenvalues (counted with multiplicity) is `n` times the number of spanning trees. -/
theorem kirchhoff_eigenvalues [Nonempty V] (G : SimpleGraph V) [DecidableRel G.Adj] :
    ∃ i₀, (lap_hermitian G).eigenvalues i₀ = 0 ∧ ∏ i ∈ univ.erase i₀, (lap_hermitian G).eigenvalues i =
      Fintype.card V * Nat.card {T : SimpleGraph V // T ≤ G ∧ T.IsTree} := by
  have h1 : (G.lapMatrix ℝ).det = 0 := by
    refine Matrix.exists_mulVec_eq_zero_iff.1 ⟨1, one_ne_zero, lapMatrix_mulVec_one_eq_zero ℝ G⟩
  rw [(lap_hermitian G).det_eq_prod_eigenvalues, prod_eq_zero_iff] at h1
  obtain ⟨i₀, -, h0⟩ := h1
  have h0 : (lap_hermitian G).eigenvalues i₀ = 0 := by simpa using h0
  refine ⟨i₀, h0, ?_⟩
  rw [← sum_prod_eigenvalues, sum_eq_single i₀ (fun i _ hi => ?_) (by simp)]
  exact prod_eq_zero (mem_erase.2 ⟨hi.symm, mem_univ _⟩) h0

/-- Q2226691, **Kirchhoff's theorem** for a connected graph: `n` times the number of spanning trees is the product of the
nonzero eigenvalues of the Laplacian matrix. -/
theorem kirchhoff_nonzero_eigenvalues (G : SimpleGraph V) [DecidableRel G.Adj] (hG : G.Connected) :
    (Fintype.card V * Nat.card {T : SimpleGraph V // T ≤ G ∧ T.IsTree} : ℝ) =
      ∏ i with (lap_hermitian G).eigenvalues i ≠ 0, (lap_hermitian G).eigenvalues i := by
  have := hG.nonempty
  obtain ⟨i₀, h0, h1⟩ := kirchhoff_eigenvalues G
  have h2 : 0 < Nat.card {T : SimpleGraph V // T ≤ G ∧ T.IsTree} := by
    obtain ⟨T, h3, h4⟩ := hG.exists_isTree_le
    have : Nonempty {T : SimpleGraph V // T ≤ G ∧ T.IsTree} := ⟨⟨T, h3, h4⟩⟩
    exact Nat.card_pos
  have h3 : ∏ i ∈ univ.erase i₀, (lap_hermitian G).eigenvalues i ≠ 0 := by
    rw [h1]
    have : 0 < Fintype.card V := Fintype.card_pos
    positivity
  rw [← h1]
  refine prod_congr ?_ fun _ _ => rfl
  ext i
  simp only [mem_erase, mem_univ, and_true, mem_filter, true_and]
  constructor
  · intro hi; exact prod_ne_zero_iff.1 h3 i (mem_erase.2 ⟨hi, mem_univ _⟩)
  · rintro hi rfl; exact hi h0

end Thousand.Kirchhoff
