import Thousand.Algebra2PoincareBirkhoffWitt
import Mathlib.Algebra.Lie.Free
import Mathlib.Algebra.FreeAlgebra
import Mathlib.Algebra.MonoidAlgebra.Basic
import Mathlib.Data.Sum.Order
import Mathlib.Tactic

/-! # The Shirshov–Witt theorem: subalgebras of free Lie algebras are free -/

open Module Thousand.Algebra2PoincareBirkhoffWitt

namespace Thousand.Algebra3ShirshovWitt

attribute [local instance 100] LieRing.ofAssociativeRing

/-! ### A consequence of the Poincaré–Birkhoff–Witt theorem -/

section pbw

variable {k L I J : Type*} [Field k] [LieRing L] [LieAlgebra k L] [LinearOrder I] [LinearOrder J]

/-- The ordered monomials that start with an element of the first part of the basis. -/
def W (B : Basis (I ⊕ₗ J) k L) : Submodule k (UniversalEnvelopingAlgebra k L) :=
  Submodule.span k {y | ∃ i t, (Sum.inlₗ i :: t : List (I ⊕ₗ J)).Pairwise (· ≤ ·) ∧ y = mon B (Sum.inlₗ i :: t)}

theorem split {w : List (I ⊕ₗ J)} (hw : w.Pairwise (· ≤ ·)) : ∃ u v : List (I ⊕ₗ J), w = u ++ v ∧ (∀ a ∈ u, ∃ i, a = Sum.inlₗ i) ∧
    (∀ a ∈ v, ∃ j, a = Sum.inrₗ j) ∧ v.Pairwise (· ≤ ·) := by
  induction w with
  | nil => exact ⟨[], [], rfl, by simp, by simp, .nil⟩
  | cons x w ih =>
    rw [List.pairwise_cons] at hw
    obtain ⟨u, v, rfl, hu, hv, hv'⟩ := ih hw.2
    rcases hx : ofLex x with i | j
    · refine ⟨x :: u, v, rfl, fun a ha => ?_, hv, hv'⟩
      rcases List.mem_cons.1 ha with rfl | ha
      · exact ⟨i, congrArg toLex hx⟩
      · exact hu a ha
    · refine ⟨[], x :: (u ++ v), rfl, by simp, fun a ha => ?_, List.pairwise_cons.2 hw⟩
      have hx' : x = Sum.inrₗ j := congrArg toLex hx
      rcases List.mem_cons.1 ha with rfl | ha
      · exact ⟨j, hx'⟩
      · have h1 := hw.1 a ha
        rcases ha' : ofLex a with i' | j'
        · have ha2 : a = Sum.inlₗ i' := congrArg toLex ha'
          rw [hx', ha2] at h1
          exact absurd h1 Sum.Lex.not_inr_le_inl
        · exact ⟨j', congrArg toLex ha'⟩

theorem mon_append (B : Basis (I ⊕ₗ J) k L) (u v : List (I ⊕ₗ J)) : mon B (u ++ v) = mon B u * mon B v := by simp [mon]

variable {B : Basis (I ⊕ₗ J) k L} {G : LieSubalgebra k L}

theorem mem_span_of_repr {g : L} (hg : ∀ j, B.repr g (Sum.inrₗ j) = 0) :
    g ∈ Submodule.span k (B '' Set.range fun i => (Sum.inlₗ i : I ⊕ₗ J)) := by
  rw [B.mem_span_image]
  intro a ha
  rcases h : ofLex a with i | j
  · exact ⟨i, (congrArg toLex h).symm⟩
  · have h' : a = Sum.inrₗ j := congrArg toLex h
    rw [Finset.mem_coe, Finsupp.mem_support_iff, h'] at ha
    exact absurd (hg j) ha

theorem mon_mem_W (hG1 : ∀ i, B (Sum.inlₗ i) ∈ G) (hG2 : ∀ g ∈ G, ∀ j, B.repr g (Sum.inrₗ j) = 0) {v : List (I ⊕ₗ J)}
    (hv : ∀ a ∈ v, ∃ j, a = Sum.inrₗ j) (hv' : v.Pairwise (· ≤ ·)) (u : List (I ⊕ₗ J)) :
    (∀ a ∈ u, ∃ i, a = Sum.inlₗ i) → u ≠ [] → mon B (u ++ v) ∈ W B := by
  induction u using ind with
  | _ u h1 h2 =>
  intro hu hne
  by_cases h : u.Pairwise (· ≤ ·)
  · obtain ⟨a, t, rfl⟩ := List.exists_cons_of_ne_nil hne
    obtain ⟨i, rfl⟩ := hu a List.mem_cons_self
    refine Submodule.subset_span ⟨i, t ++ v, ?_, rfl⟩
    refine List.pairwise_append.2 ⟨h, hv', fun a ha b hb => ?_⟩
    obtain ⟨i, rfl⟩ := hu a ha
    obtain ⟨j, rfl⟩ := hv b hb
    exact (Sum.Lex.inl_lt_inr i j).le
  · obtain ⟨u', a, b, v', rfl, hlt⟩ := (exists_desc h).some
    have ha : ∃ i, a = Sum.inlₗ i := hu a (by simp)
    have hb : ∃ i, b = Sum.inlₗ i := hu b (by simp)
    have h3 : mon B u' * UniversalEnvelopingAlgebra.ι k ⁅B a, B b⁆ * mon B v' * mon B v ∈ W B := by
      have hg : ⁅B a, B b⁆ ∈ G := by
        obtain ⟨i, rfl⟩ := ha
        obtain ⟨i', rfl⟩ := hb
        exact G.lie_mem (hG1 i) (hG1 i')
      have hg := mem_span_of_repr (hG2 _ hg)
      generalize ⁅B a, B b⁆ = z at hg ⊢
      induction hg using Submodule.span_induction with
      | mem x hx =>
        obtain ⟨_, ⟨i, rfl⟩, rfl⟩ := hx
        have h5 := h1 (u' ++ Sum.inlₗ i :: v') (by simp) (fun x hx => by
          rcases List.mem_append.1 hx with hx | hx
          · exact hu x (by simp [hx])
          · rcases List.mem_cons.1 hx with rfl | hx
            · exact ⟨i, rfl⟩
            · exact hu x (by simp [hx])) (by simp)
        simpa [mon, mul_assoc] using h5
      | zero => simp
      | add x y _ _ hx hy => rw [map_add, mul_add, add_mul, add_mul]; exact add_mem hx hy
      | smul c x _ hx => rw [map_smul, mul_smul_comm, smul_mul_assoc, smul_mul_assoc]; exact Submodule.smul_mem _ c hx
    have h4 : mon B (u' ++ a :: b :: v' ++ v) = mon B (u' ++ b :: a :: v' ++ v) +
        mon B u' * UniversalEnvelopingAlgebra.ι k ⁅B a, B b⁆ * mon B v' * mon B v := by
      rw [LieHom.map_lie, LieRing.of_associative_ring_bracket]
      simp only [mon, List.map_append, List.map_cons, List.prod_append, List.prod_cons]
      noncomm_ring
    rw [h4]
    refine add_mem (h2 _ (by simp) (inv_swap u' v' hlt) (fun x hx => hu x ?_) (by simp)) h3
    simp only [List.mem_append, List.mem_cons] at hx ⊢; tauto

theorem mul_mem_W (hG1 : ∀ i, B (Sum.inlₗ i) ∈ G) (hG2 : ∀ g ∈ G, ∀ j, B.repr g (Sum.inrₗ j) = 0) {g : L} (hg : g ∈ G)
    (u : UniversalEnvelopingAlgebra k L) : UniversalEnvelopingAlgebra.ι k g * u ∈ W B := by
  have hu := span_mon B (Submodule.mem_top (x := u))
  induction hu using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨⟨w, hw⟩, rfl⟩ := hx
    obtain ⟨u, v, rfl, hu, hv, hv'⟩ := split hw
    replace hg := mem_span_of_repr (hG2 _ hg)
    induction hg using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨_, ⟨i, rfl⟩, rfl⟩ := hx
      have h5 := mon_mem_W hG1 hG2 hv hv' (Sum.inlₗ i :: u) (fun x hx => by
        rcases List.mem_cons.1 hx with rfl | hx
        · exact ⟨i, rfl⟩
        · exact hu x hx) (by simp)
      simpa [mon, mul_assoc] using h5
    | zero => simp
    | add x y _ _ hx hy => rw [map_add, add_mul]; exact add_mem hx hy
    | smul c x _ hx => rw [map_smul, smul_mul_assoc]; exact Submodule.smul_mem _ c hx
  | zero => simp
  | add x y _ _ hx hy => rw [mul_add]; exact add_mem hx hy
  | smul c x _ hx => rw [mul_smul_comm]; exact Submodule.smul_mem _ c hx

theorem mem_of_ideal_basis (hG1 : ∀ i, B (Sum.inlₗ i) ∈ G) (hG2 : ∀ g ∈ G, ∀ j, B.repr g (Sum.inrₗ j) = 0) {x : L}
    (hx : UniversalEnvelopingAlgebra.ι k x ∈ Submodule.span k {y | ∃ g ∈ G, ∃ u, y = UniversalEnvelopingAlgebra.ι k g * u}) : x ∈ G := by
  classical
  obtain ⟨M, hM⟩ := poincare_birkhoff_witt B
  have h1 : UniversalEnvelopingAlgebra.ι k x ∈ W B := by
    refine Submodule.span_le.2 ?_ hx
    rintro _ ⟨g, hg, u, rfl⟩
    exact mul_mem_W hG1 hG2 hg u
  have h2 (j : J) : B.repr x (Sum.inrₗ j) = 0 := by
    let w : {l : List (I ⊕ₗ J) // l.Pairwise (· ≤ ·)} := ⟨[Sum.inrₗ j], List.pairwise_singleton _ _⟩
    have h3 : W B ≤ LinearMap.ker (M.coord w) := by
      refine Submodule.span_le.2 ?_
      rintro _ ⟨i, t, ht, rfl⟩
      have h4 : mon B (Sum.inlₗ i :: t) = M ⟨_, ht⟩ := (hM ⟨_, ht⟩).symm
      rw [SetLike.mem_coe, LinearMap.mem_ker, h4, M.coord_apply, M.repr_self, Finsupp.single_apply, if_neg]
      intro h
      have := congrArg Subtype.val h
      simp only [w, List.cons.injEq] at this
      exact absurd (toLex.injective this.1) (by simp)
    have h5 : (M.coord w) ∘ₗ (UniversalEnvelopingAlgebra.ι k : L →ₗ⁅k⁆ _).toLinearMap = B.coord (Sum.inrₗ j) := by
      refine B.ext fun a => ?_
      have h6 : UniversalEnvelopingAlgebra.ι k (B a) = M ⟨[a], List.pairwise_singleton _ _⟩ := by rw [hM]; simp
      rw [LinearMap.comp_apply, LieHom.coe_toLinearMap, h6, M.coord_apply, M.repr_self, B.coord_apply, B.repr_self,
        Finsupp.single_apply, Finsupp.single_apply]
      refine if_congr ?_ rfl rfl
      rw [Subtype.ext_iff]; simp [w]
    have h6 := LinearMap.congr_fun h5 x
    rw [LinearMap.comp_apply] at h6
    exact h6.symm.trans (h3 h1)
  have h3 := mem_span_of_repr h2
  have h4 : Submodule.span k (B '' Set.range fun i => (Sum.inlₗ i : I ⊕ₗ J)) ≤ G.toSubmodule := by
    refine Submodule.span_le.2 ?_
    rintro _ ⟨_, ⟨i, rfl⟩, rfl⟩
    exact hG1 i
  exact h4 h3

end pbw

/-- For a Lie subalgebra `G` of `L`, an element of `L` in the right ideal that `G` generates in the enveloping algebra is in `G`. -/
theorem mem_of_ideal {k L : Type*} [Field k] [LieRing L] [LieAlgebra k L] (G : LieSubalgebra k L) {x : L}
    (hx : UniversalEnvelopingAlgebra.ι k x ∈ Submodule.span k {y | ∃ g ∈ G, ∃ u, y = UniversalEnvelopingAlgebra.ι k g * u}) : x ∈ G := by
  classical
  obtain ⟨q, hq⟩ := G.toSubmodule.exists_isCompl
  let bG := Basis.ofVectorSpace k G.toSubmodule
  let bQ := Basis.ofVectorSpace k q
  letI : LinearOrder (Basis.ofVectorSpaceIndex k G.toSubmodule) := linearOrderOfSTO WellOrderingRel
  letI : LinearOrder (Basis.ofVectorSpaceIndex k q) := linearOrderOfSTO WellOrderingRel
  let E := Submodule.prodEquivOfIsCompl _ _ hq
  let B := ((bG.prod bQ).map E).reindex (toLex : _ ≃ (_ ⊕ₗ _))
  refine mem_of_ideal_basis (B := B) (G := G) (fun i => ?_) (fun g hg j => ?_) hx
  · have : B (Sum.inlₗ i) = (bG i : L) := by simp [B, E, Sum.inlₗ]
    rw [this]; exact (bG i).2
  · have h1 : E.symm g = (⟨g, hg⟩, 0) := by
      rw [LinearEquiv.symm_apply_eq]; simp [E]
    simp [B, h1, Sum.inrₗ]

/-! ### The graded algebra of words -/

section words

variable {k X : Type*} [Field k]

/-- The algebra of the words in `X`. -/
abbrev A (k X : Type*) [Field k] := MonoidAlgebra k (FreeMonoid X)

open Classical in
/-- The homogeneous component of degree `n`. -/
noncomputable def comp (n : ℕ) : A k X →ₗ[k] A k X where
  toFun a := .ofCoeff (a.coeff.filter fun w => w.length = n)
  map_add' a b := by ext w; simp [Finsupp.filter_apply]
  map_smul' c a := by ext w; simp [Finsupp.filter_apply]

theorem coeff_comp (n : ℕ) (a : A k X) (w : FreeMonoid X) [Decidable (w.length = n)] :
    (comp n a).coeff w = if w.length = n then a.coeff w else 0 := by
  classical
  change (a.coeff.filter fun w => w.length = n) w = _
  rw [Finsupp.filter_apply]; congr

theorem comp_single (n : ℕ) (w : FreeMonoid X) (c : k) [Decidable (w.length = n)] :
    comp n (MonoidAlgebra.single w c : A k X) = if w.length = n then .single w c else 0 := by
  classical
  ext v
  rw [coeff_comp]
  by_cases h : w = v
  · subst h; split_ifs <;> simp
  · split_ifs <;> simp [Finsupp.single_apply, h]

theorem comp_comp (m n : ℕ) (a : A k X) : comp m (comp n a) = if m = n then comp n a else 0 := by
  classical
  ext w
  rw [coeff_comp, coeff_comp]
  split_ifs with h1 h2 h3 h3 <;> simp_all [coeff_comp]

theorem comp_mul (n : ℕ) (a b : A k X) : comp n (a * b) = ∑ p ∈ Finset.antidiagonal n, comp p.1 a * comp p.2 b := by
  classical
  induction a using MonoidAlgebra.induction_linear with
  | zero => simp
  | add a a' h h' => rw [add_mul, map_add, h, h', ← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun p _ => by rw [map_add, add_mul]
  | single v c =>
    induction b using MonoidAlgebra.induction_linear with
    | zero => simp
    | add b b' h h' => rw [mul_add, map_add, h, h', ← Finset.sum_add_distrib]; exact Finset.sum_congr rfl fun p _ => by rw [map_add, mul_add]
    | single w d =>
      rw [MonoidAlgebra.single_mul_single, comp_single, FreeMonoid.length_mul]
      split_ifs with h
      · rw [Finset.sum_eq_single (v.length, w.length)]
        · rw [comp_single, comp_single, if_pos rfl, if_pos rfl, MonoidAlgebra.single_mul_single]
        · rintro ⟨i, j⟩ - hij
          rw [comp_single, comp_single]
          by_cases h1 : v.length = i
          · rw [if_neg (show ¬ w.length = j from fun h2 => hij (by rw [h1, h2])), mul_zero]
          · rw [if_neg h1, zero_mul]
        · intro h'; exact absurd (Finset.mem_antidiagonal.2 h) h'
      · refine (Finset.sum_eq_zero ?_).symm
        rintro ⟨i, j⟩ hij
        rw [Finset.mem_antidiagonal] at hij
        rw [comp_single, comp_single]
        by_cases h1 : v.length = i
        · rw [if_neg (show ¬ w.length = j by omega), mul_zero]
        · rw [if_neg h1, zero_mul]

/-- All words of `a` have length at most `n`. -/
def Le (n : ℕ) (a : A k X) : Prop := ∀ m, n < m → comp m a = 0

theorem exists_le (a : A k X) : ∃ n, Le n a := by
  classical
  refine ⟨a.coeff.support.sup fun w => w.length, fun m hm => ?_⟩
  ext w
  rw [coeff_comp]
  split_ifs with h
  · by_contra h'
    have := Finset.le_sup (f := fun w : FreeMonoid X => w.length) (Finsupp.mem_support_iff.2 h')
    exact absurd (h ▸ this) (not_le.2 hm)
  · simp

theorem Le.add {n : ℕ} {a b : A k X} (ha : Le n a) (hb : Le n b) : Le n (a + b) := fun m hm => by
  rw [map_add, ha m hm, hb m hm, add_zero]
theorem Le.smul {n : ℕ} {a : A k X} (ha : Le n a) (c : k) : Le n (c • a) := fun m hm => by rw [map_smul, ha m hm, smul_zero]
theorem Le.sum {ι : Type*} {n : ℕ} {s : Finset ι} {a : ι → A k X} (ha : ∀ i ∈ s, Le n (a i)) : Le n (∑ i ∈ s, a i) := fun m hm => by
  rw [map_sum]; exact Finset.sum_eq_zero fun i hi => ha i hi m hm
theorem Le.mono {m n : ℕ} (h : m ≤ n) {a : A k X} (ha : Le m a) : Le n a := fun l hl => ha l (by omega)

theorem Le.mul {m n : ℕ} {a b : A k X} (ha : Le m a) (hb : Le n b) : Le (m + n) (a * b) := fun l hl => by
  rw [comp_mul]
  refine Finset.sum_eq_zero fun p hp => ?_
  rw [Finset.mem_antidiagonal] at hp
  rcases lt_or_ge m p.1 with h | h
  · rw [ha _ h, zero_mul]
  · rw [hb _ (by omega), mul_zero]

theorem comp_mul_top {m n : ℕ} {a b : A k X} (ha : Le m a) (hb : Le n b) : comp (m + n) (a * b) = comp m a * comp n b := by
  rw [comp_mul, Finset.sum_eq_single (m, n)]
  · rintro ⟨i, j⟩ hij hne
    rw [Finset.mem_antidiagonal] at hij
    rcases lt_or_ge m i with h | h
    · rw [ha _ h, zero_mul]
    · rcases h.eq_or_lt with rfl | h
      · exact absurd (by rw [show j = n by omega]) hne
      · rw [hb j (by omega), mul_zero]
  · intro h; exact absurd (Finset.mem_antidiagonal.2 (rfl : (m, n).1 + (m, n).2 = m + n)) h

theorem eq_zero_of_comp {a : A k X} (h : ∀ n, comp n a = 0) : a = 0 := by
  classical
  ext w
  have := congrArg (fun b : A k X => b.coeff w) (h w.length)
  simpa [coeff_comp] using this

theorem Le.sub_one {n : ℕ} {a : A k X} (ha : Le n a) (h : comp n a = 0) : Le (n - 1) a := fun m hm => by
  rcases Nat.lt_or_ge n m with h' | h'
  · exact ha m h'
  · rw [show m = n by omega, h]

theorem Le.comp (m n : ℕ) (h : m ≤ n) (a : A k X) : Le n (comp m a) := fun l hl => by rw [comp_comp, if_neg (by omega)]

/-- Remove the final segment `w` from the words that end with `w`, and delete the other words. -/
noncomputable def del (w : FreeMonoid X) : A k X →ₗ[k] A k X where
  toFun a := .ofCoeff (a.coeff.comapDomain (· * w) (mul_left_injective w).injOn)
  map_add' a b := by ext v; simp
  map_smul' c a := by ext v; simp

theorem coeff_del (w v : FreeMonoid X) (a : A k X) : (del w a).coeff v = a.coeff (v * w) := rfl

theorem del_mul (w : FreeMonoid X) (a b : A k X) (hb : ∀ v, v.length < w.length → b.coeff v = 0) : del w (a * b) = a * del w b := by
  classical
  have h1 (v : FreeMonoid X) (hv : w.length ≤ v.length) (u : FreeMonoid X) (c d : k) :
      del w (MonoidAlgebra.single u c * MonoidAlgebra.single v d : A k X) = MonoidAlgebra.single u c * del w (MonoidAlgebra.single v d : A k X) := by
    by_cases h : ∃ t, v = t * w
    · obtain ⟨t, rfl⟩ := h
      have h2 (s : FreeMonoid X) (e : k) : del w (MonoidAlgebra.single (s * w) e : A k X) = MonoidAlgebra.single s e := by
        ext r
        rw [coeff_del, MonoidAlgebra.coeff_single, MonoidAlgebra.coeff_single, Finsupp.single_apply, Finsupp.single_apply]
        simp only [mul_left_inj]
      rw [h2, MonoidAlgebra.single_mul_single, MonoidAlgebra.single_mul_single, ← mul_assoc, h2]
    · have h2 (s : FreeMonoid X) (e : k) (hs : ¬ ∃ t, s = t * w) : del w (MonoidAlgebra.single s e : A k X) = 0 := by
        ext r
        rw [coeff_del, MonoidAlgebra.coeff_single, Finsupp.single_apply, if_neg fun h => hs ⟨r, h.symm⟩]; rfl
      rw [h2 v d h, mul_zero, MonoidAlgebra.single_mul_single, h2]
      rintro ⟨t, ht⟩
      refine h ?_
      have h3 : FreeMonoid.toList w <:+ FreeMonoid.toList v := by
        refine List.suffix_of_suffix_length_le (l₃ := FreeMonoid.toList (u * v)) ?_ ?_ hv
        · rw [ht, FreeMonoid.toList_mul]; exact List.suffix_append _ _
        · rw [FreeMonoid.toList_mul]; exact List.suffix_append _ _
      obtain ⟨t', ht'⟩ := h3
      exact ⟨FreeMonoid.ofList t', FreeMonoid.ext (by rw [FreeMonoid.toList_mul]; exact ht'.symm)⟩
  have h2 : b = ∑ v ∈ b.coeff.support, MonoidAlgebra.single v (b.coeff v) := (MonoidAlgebra.sum_coeff_single b).symm
  have h3 : a = ∑ v ∈ a.coeff.support, MonoidAlgebra.single v (a.coeff v) := (MonoidAlgebra.sum_coeff_single a).symm
  rw [h2, Finset.mul_sum, map_sum, map_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun v hv => ?_
  have hv' : w.length ≤ v.length := by
    by_contra h
    exact Finsupp.mem_support_iff.1 hv (hb v (by omega))
  rw [h3, Finset.sum_mul, Finset.sum_mul, map_sum]
  exact Finset.sum_congr rfl fun u _ => h1 v hv' u _ _

theorem del_top (w : FreeMonoid X) (b : A k X) (hb : comp w.length b = b) : del w b = algebraMap k (A k X) (b.coeff w) := by
  classical
  ext v
  rw [coeff_del, ← hb, coeff_comp, coeff_comp]
  rw [MonoidAlgebra.coe_algebraMap]
  simp only [Function.comp_apply, Algebra.algebraMap_self_apply, MonoidAlgebra.coeff_single, Finsupp.single_apply, FreeMonoid.length_mul]
  by_cases hv : v = 1
  · subst hv
    have h1 : (1 : FreeMonoid X).length = 0 := rfl
    rw [one_mul]; simp [h1]
  · have : v.length ≠ 0 := by rwa [Ne, FreeMonoid.length_eq_zero]
    rw [if_neg (by omega)]; simp [hv]

theorem exists_top {a : A k X} (ha : a ≠ 0) : ∃ e, Le e a ∧ comp e a ≠ 0 := by
  classical
  have hex := exists_le a
  refine ⟨Nat.find hex, Nat.find_spec hex, fun h => ?_⟩
  rcases Nat.eq_zero_or_pos (Nat.find hex) with h0 | h0
  · refine ha (eq_zero_of_comp fun n => ?_)
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · rw [h0] at h; exact h
    · exact Nat.find_spec hex n (by omega)
  · exact Nat.find_min hex (show Nat.find hex - 1 < Nat.find hex by omega) ((Nat.find_spec hex).sub_one h)

theorem comp_algebraMap {n : ℕ} (hn : 0 < n) (c : k) : comp n (algebraMap k (A k X) c) = 0 := by
  classical
  rw [MonoidAlgebra.coe_algebraMap, Function.comp_apply, comp_single, if_neg]
  change ¬ 0 = n; omega

/-- The weak algorithm in the free algebra, in the form in which it is used here. -/
theorem independent {Y : Type*} (y : Y → A k X) (deg : Y → ℕ) (hdeg : ∀ i, 1 ≤ deg i) (hy : ∀ i, Le (deg i) (y i))
    (hind : ∀ (n : ℕ) (s : Finset Y) (c : Y → k), (∀ i ∈ s, deg i = n) →
      ∑ i ∈ s, c i • comp n (y i) ∈ Submodule.span k {z | ∃ i, deg i < n ∧ ∃ a, z = comp (deg i) (y i) * a} → ∀ i ∈ s, c i = 0)
    (s : Finset Y) (b : Y → A k X) (c : k) (h : ∑ i ∈ s, y i * b i = algebraMap k _ c) : ∀ i ∈ s, b i = 0 := by
  classical
  by_contra hcon
  push Not at hcon
  obtain ⟨i₁, hi₁, hb₁⟩ := hcon
  have htop (i) : ∃ e, b i ≠ 0 → Le e (b i) ∧ comp e (b i) ≠ 0 := by
    by_cases hb : b i = 0
    · exact ⟨0, fun h => absurd hb h⟩
    · obtain ⟨e, he⟩ := exists_top hb; exact ⟨e, fun _ => he⟩
  choose e he using htop
  obtain ⟨i₂, hi₂, hmax⟩ := Finset.exists_max_image (s.filter fun i => b i ≠ 0) (fun i => deg i + e i) ⟨i₁, Finset.mem_filter.2 ⟨hi₁, hb₁⟩⟩
  obtain ⟨hi₂s, hb₂⟩ := Finset.mem_filter.1 hi₂
  set N := deg i₂ + e i₂ with hN
  let β : Y → A k X := fun i => comp (N - deg i) (b i)
  have hββ (i) : comp (N - deg i) (β i) = β i := by simp only [β]; rw [comp_comp, if_pos rfl]
  set T := s.filter fun i => β i ≠ 0 with hT
  have hbT (i) (hi : i ∈ T) : b i ≠ 0 := fun h0 => (Finset.mem_filter.1 hi).2 (by simp only [β]; rw [h0, map_zero])
  have hle (i) (his : i ∈ s) (hb : b i ≠ 0) : deg i + e i ≤ N := hmax i (Finset.mem_filter.2 ⟨his, hb⟩)
  have h1 : ∑ i ∈ T, comp (deg i) (y i) * β i = 0 := by
    have h2 := congrArg (comp N) h
    rw [comp_algebraMap (by have := hdeg i₂; omega), map_sum] at h2
    rw [← h2, hT, Finset.sum_filter]
    refine Finset.sum_congr rfl fun i hi => ?_
    by_cases hb : b i = 0
    · have : β i = 0 := by simp only [β]; rw [hb, map_zero]
      rw [if_neg (not_not.2 this), hb, mul_zero, map_zero]
    · have h3 := hle i hi hb
      have h4 := comp_mul_top (hy i) (((he i hb).1).mono (show e i ≤ N - deg i by omega))
      rw [show deg i + (N - deg i) = N by omega] at h4
      rw [h4]
      split_ifs with h5
      · rfl
      · rw [show comp (N - deg i) (b i) = 0 from not_not.1 h5, mul_zero]
  have hTne : T.Nonempty := ⟨i₂, Finset.mem_filter.2 ⟨hi₂s, by
    simp only [β]; rw [hN, Nat.add_sub_cancel_left]; exact (he i₂ hb₂).2⟩⟩
  obtain ⟨i₀, hi₀, hmax₀⟩ := Finset.exists_max_image T deg hTne
  have hβ₀ := (Finset.mem_filter.1 hi₀).2
  obtain ⟨w, hw⟩ : ∃ w, (β i₀).coeff w ≠ 0 := by
    by_contra h'; push Not at h'
    exact hβ₀ (by ext w; rw [h' w]; rfl)
  have hlen (i) (w : FreeMonoid X) (h' : (β i).coeff w ≠ 0) : w.length = N - deg i := by
    by_contra h2
    rw [← hββ i, coeff_comp, if_neg h2] at h'
    exact h' rfl
  have hwl := hlen i₀ w hw
  have h2 : ∑ i ∈ T, comp (deg i) (y i) * del w (β i) = 0 := by
    rw [← map_zero (del w), ← h1, map_sum]
    refine Finset.sum_congr rfl fun i hi => (del_mul w _ _ fun v hv => ?_).symm
    by_contra h'
    have h3 := hlen i v h'
    have h4 := hmax₀ i hi
    omega
  refine hw (hind (deg i₀) (T.filter fun i => deg i = deg i₀) (fun i => (β i).coeff w) (fun i hi => (Finset.mem_filter.1 hi).2) ?_ i₀
    (Finset.mem_filter.2 ⟨hi₀, rfl⟩))
  rw [← Finset.sum_filter_add_sum_filter_not T fun i => deg i = deg i₀] at h2
  have h3 : ∑ i ∈ T.filter (fun i => deg i = deg i₀), (β i).coeff w • comp (deg i₀) (y i) =
      ∑ i ∈ T.filter (fun i => deg i = deg i₀), comp (deg i) (y i) * del w (β i) := by
    refine Finset.sum_congr rfl fun i hi => ?_
    have hd := (Finset.mem_filter.1 hi).2
    rw [del_top w (β i) (by rw [hwl, ← hd]; exact hββ i), ← Algebra.commutes, ← Algebra.smul_def, hd]
  rw [h3, eq_neg_of_add_eq_zero_left h2]
  refine neg_mem (Submodule.sum_mem _ fun i hi => Submodule.subset_span ⟨i, ?_, _, rfl⟩)
  obtain ⟨hi, hne⟩ := Finset.mem_filter.1 hi
  exact lt_of_le_of_ne (hmax₀ i hi) hne

/-- Every element is a constant plus a sum of multiples of letters. -/
theorem exists_tails {Y : Type*} (p : A k Y) : ∃ (c : k) (s : Finset Y) (q : Y → A k Y),
    p = algebraMap k _ c + ∑ i ∈ s, MonoidAlgebra.single (FreeMonoid.of i) 1 * q i ∧ ∀ i ∉ s, q i = 0 := by
  classical
  induction p using MonoidAlgebra.induction_linear with
  | zero => exact ⟨0, ∅, fun _ => 0, by simp, fun _ _ => rfl⟩
  | add p p' h h' =>
    obtain ⟨c, s, q, rfl, hq⟩ := h
    obtain ⟨c', s', q', rfl, hq'⟩ := h'
    refine ⟨c + c', s ∪ s', fun i => q i + q' i, ?_, fun i hi => ?_⟩
    · simp only [mul_add, Finset.sum_add_distrib, map_add]
      rw [Finset.sum_subset (Finset.subset_union_left (s₁ := s) (s₂ := s')) fun i _ hi => by rw [hq i hi, mul_zero],
        Finset.sum_subset (Finset.subset_union_right (s₁ := s) (s₂ := s')) fun i _ hi => by rw [hq' i hi, mul_zero]]
      abel
    · rw [Finset.mem_union, not_or] at hi
      change q i + q' i = 0
      rw [hq i hi.1, hq' i hi.2, add_zero]
  | single w c =>
    obtain ⟨w⟩ := w
    match w with
    | [] => change ∃ c' s q, MonoidAlgebra.single (1 : FreeMonoid Y) c = _ ∧ _
            exact ⟨c, ∅, fun _ => 0, by rw [MonoidAlgebra.coe_algebraMap]; simp, fun _ _ => rfl⟩
    | i :: w =>
      change ∃ c' s q, MonoidAlgebra.single (FreeMonoid.of i * FreeMonoid.ofList w) c = _ ∧ _
      refine ⟨0, {i}, fun j => if j = i then MonoidAlgebra.single (FreeMonoid.ofList w) c else 0, ?_, fun j hj => ?_⟩
      · simp [MonoidAlgebra.single_mul_single]
      · exact if_neg (by simpa using hj)

theorem coeff_tails {Y : Type*} (c : k) (s : Finset Y) (q : Y → A k Y) (j : Y) (hj : j ∈ s) (v : FreeMonoid Y) :
    (algebraMap k (A k Y) c + ∑ i ∈ s, MonoidAlgebra.single (FreeMonoid.of i) 1 * q i).coeff (FreeMonoid.of j * v) = (q j).coeff v := by
  classical
  have h1 (i : Y) (p : A k Y) : (MonoidAlgebra.single (FreeMonoid.of i) (1 : k) * p).coeff (FreeMonoid.of j * v) = if i = j then p.coeff v else 0 := by
    have h0 (w : FreeMonoid Y) : FreeMonoid.of i * w = FreeMonoid.of j * v ↔ i = j ∧ w = v := by
      rw [FreeMonoid.ext_iff, FreeMonoid.toList_of_mul, FreeMonoid.toList_of_mul, List.cons.injEq, ← FreeMonoid.ext_iff]
    induction p using MonoidAlgebra.induction_linear with
    | zero => simp
    | add p p' h h' => rw [mul_add, MonoidAlgebra.coeff_add, Finsupp.add_apply, h, h', MonoidAlgebra.coeff_add, Finsupp.add_apply]; split_ifs <;> simp
    | single w d =>
      rw [MonoidAlgebra.single_mul_single, one_mul, MonoidAlgebra.coeff_single, Finsupp.single_apply, MonoidAlgebra.coeff_single,
        Finsupp.single_apply]
      by_cases h1 : i = j
      · by_cases h2 : w = v
        · rw [if_pos ((h0 w).2 ⟨h1, h2⟩).symm, if_pos h1, if_pos h2.symm]
        · rw [if_neg fun h => h2 ((h0 w).1 h.symm).2, if_pos h1, if_neg fun h => h2 h.symm]
      · rw [if_neg fun h => h1 ((h0 w).1 h.symm).1, if_neg h1]
  have h2 : (algebraMap k (A k Y) c).coeff (FreeMonoid.of j * v) = 0 := by
    rw [MonoidAlgebra.coe_algebraMap, Function.comp_apply, MonoidAlgebra.coeff_single, Finsupp.single_apply, if_neg]
    intro h; exact absurd (congrArg FreeMonoid.toList h) (by simp)
  rw [MonoidAlgebra.coeff_add, Finsupp.add_apply, h2, zero_add, MonoidAlgebra.coeff_sum, Finsupp.finsetSum_apply]
  simp only [h1, Finset.sum_ite_eq', if_pos hj]

/-- If the family `y` is independent in the sense above, then it generates a free algebra. -/
theorem eval_injective {Y : Type*} (φ : A k Y →ₐ[k] A k X)
    (hind : ∀ (s : Finset Y) (b : Y → A k X) (c : k), ∑ i ∈ s, φ (.single (FreeMonoid.of i) 1) * b i = algebraMap k _ c → ∀ i ∈ s, b i = 0) :
    Function.Injective φ := by
  classical
  rw [injective_iff_map_eq_zero]
  intro p hp
  have key : ∀ (w : FreeMonoid Y) (p : A k Y), φ p = 0 → p.coeff w = 0 := by
    rintro ⟨w⟩
    induction w with
    | nil =>
      intro p hp
      change p.coeff 1 = 0
      obtain ⟨c, s, q, rfl, hq⟩ := exists_tails p
      rw [map_add, map_sum, AlgHom.commutes, add_comm] at hp
      simp only [map_mul] at hp
      have h1 := eq_neg_of_add_eq_zero_left hp
      rw [← map_neg] at h1
      have h2 := hind s _ _ h1
      rw [Finset.sum_eq_zero fun i hi => by rw [h2 i hi, mul_zero], zero_add] at hp
      have hc : c = 0 := (algebraMap k (A k X)).injective (by rw [hp, map_zero])
      have h3 (i : Y) (p : A k Y) : (MonoidAlgebra.single (FreeMonoid.of i) (1 : k) * p).coeff 1 = 0 := by
        refine MonoidAlgebra.coeff_single_mul_of_forall_mul_ne _ _ fun d h => ?_
        exact absurd (congrArg FreeMonoid.toList h) (by simp)
      rw [hc, map_zero, zero_add, MonoidAlgebra.coeff_sum, Finsupp.finsetSum_apply]
      exact Finset.sum_eq_zero fun i _ => h3 i _
    | cons j v ih =>
      intro p hp
      change p.coeff (FreeMonoid.of j * FreeMonoid.ofList v) = 0
      obtain ⟨c, s, q, rfl, hq⟩ := exists_tails p
      rw [map_add, map_sum, AlgHom.commutes, add_comm] at hp
      simp only [map_mul] at hp
      have h1 := eq_neg_of_add_eq_zero_left hp
      rw [← map_neg] at h1
      have h2 := hind s _ _ h1
      have h3 := coeff_tails c (insert j s) q j (Finset.mem_insert_self _ _) (FreeMonoid.ofList v)
      rw [← Finset.sum_subset (Finset.subset_insert j s) fun i _ hi => by rw [hq i hi, mul_zero]] at h3
      rw [h3]
      by_cases hj : j ∈ s
      · exact ih _ (h2 j hj)
      · rw [hq j hj]; rfl
  ext w
  exact key w p hp

end words

/-! ### The free Lie algebra inside the free algebra -/

section free

variable {k X : Type*} [Field k]

/-- The embedding of the free Lie algebra into the algebra of words. -/
noncomputable def em (k X : Type*) [Field k] : FreeLieAlgebra k X →ₗ⁅k⁆ A k X :=
  FreeLieAlgebra.lift k fun x => MonoidAlgebra.single (FreeMonoid.of x) 1

theorem em_of (x : X) : em k X (FreeLieAlgebra.of k x) = MonoidAlgebra.single (FreeMonoid.of x) 1 :=
  FreeLieAlgebra.lift_of_apply _ _

/-- The algebra of words is the universal enveloping algebra. -/
noncomputable def equ (k X : Type*) [Field k] : UniversalEnvelopingAlgebra k (FreeLieAlgebra k X) ≃ₐ[k] A k X :=
  (FreeLieAlgebra.universalEnvelopingEquivFreeAlgebra k X).trans FreeAlgebra.equivMonoidAlgebraFreeMonoid

theorem equ_ι (l : FreeLieAlgebra k X) : equ k X (UniversalEnvelopingAlgebra.ι k l) = em k X l := by
  have h : ((equ k X).toAlgHom.toLieHom).comp (UniversalEnvelopingAlgebra.ι k) = em k X := by
    refine FreeLieAlgebra.hom_ext fun x => ?_
    rw [em_of]
    simp [equ, FreeAlgebra.equivMonoidAlgebraFreeMonoid]
  exact LieHom.congr_fun h l

theorem em_injective : Function.Injective (em k X) := by
  intro a b h
  rw [← equ_ι, ← equ_ι] at h
  exact ι_injective k _ ((equ k X).injective h)

theorem em_ideal (G : LieSubalgebra k (FreeLieAlgebra k X)) {l : FreeLieAlgebra k X}
    (h : em k X l ∈ Submodule.span k {z | ∃ g ∈ G, ∃ a, z = em k X g * a}) : l ∈ G := by
  refine mem_of_ideal G ?_
  have h1 := Submodule.mem_map_of_mem (f := (equ k X).symm.toLinearMap) h
  rw [Submodule.map_span, AlgEquiv.toLinearMap_apply, ← equ_ι, AlgEquiv.symm_apply_apply] at h1
  refine Submodule.span_mono ?_ h1
  rintro _ ⟨_, ⟨g, hg, a, rfl⟩, rfl⟩
  exact ⟨g, hg, (equ k X).symm a, by rw [AlgEquiv.toLinearMap_apply, map_mul, ← equ_ι, AlgEquiv.symm_apply_apply]⟩

theorem subalgebra_top (S : LieSubalgebra k (FreeLieAlgebra k X)) (h : ∀ x, FreeLieAlgebra.of k x ∈ S) (l : FreeLieAlgebra k X) : l ∈ S := by
  have h1 : S.incl.comp (FreeLieAlgebra.lift k fun x => (⟨FreeLieAlgebra.of k x, h x⟩ : S)) = LieHom.id := by
    refine FreeLieAlgebra.hom_ext fun x => ?_
    simp
  have h2 := LieHom.congr_fun h1 l
  rw [LieHom.comp_apply, LieHom.id_apply] at h2
  rw [← h2]; exact Subtype.property _

theorem comp_lie (n : ℕ) (a b : A k X) : comp n ⁅a, b⁆ = ∑ p ∈ Finset.antidiagonal n, ⁅comp p.1 a, comp p.2 b⁆ := by
  rw [LieRing.of_associative_ring_bracket, map_sub, comp_mul, comp_mul, ← Finset.Nat.sum_antidiagonal_swap (n := n)
    (f := fun p => comp p.1 b * comp p.2 a), ← Finset.sum_sub_distrib]
  rfl

theorem em_comp (l : FreeLieAlgebra k X) : comp 0 (em k X l) = 0 ∧ ∀ n, ∃ l', em k X l' = comp n (em k X l) := by
  classical
  let S : LieSubalgebra k (FreeLieAlgebra k X) :=
    { carrier := {l | comp 0 (em k X l) = 0 ∧ ∀ n, ∃ l', em k X l' = comp n (em k X l)}
      add_mem' := by
        rintro a b ⟨h1, h2⟩ ⟨h3, h4⟩
        refine ⟨by rw [map_add, map_add, h1, h3, add_zero], fun n => ?_⟩
        obtain ⟨a', ha⟩ := h2 n
        obtain ⟨b', hb⟩ := h4 n
        exact ⟨a' + b', by rw [map_add, map_add, map_add, ha, hb]⟩
      zero_mem' := ⟨by rw [map_zero, map_zero], fun n => ⟨0, by rw [map_zero, map_zero]⟩⟩
      smul_mem' := by
        rintro c a ⟨h1, h2⟩
        refine ⟨by rw [map_smul, map_smul, h1, smul_zero], fun n => ?_⟩
        obtain ⟨a', ha⟩ := h2 n
        exact ⟨c • a', by rw [map_smul, map_smul, map_smul, ha]⟩
      lie_mem' := by
        rintro a b ⟨h1, h2⟩ ⟨h3, h4⟩
        choose f hf using h2
        choose g hg using h4
        refine ⟨by rw [LieHom.map_lie, comp_lie]; simp [h1], fun n => ⟨∑ p ∈ Finset.antidiagonal n, ⁅f p.1, g p.2⁆, ?_⟩⟩
        rw [map_sum, LieHom.map_lie, comp_lie]
        exact Finset.sum_congr rfl fun p _ => by rw [LieHom.map_lie, hf, hg] }
  refine subalgebra_top S (fun x => ?_) l
  have hl : (FreeMonoid.of x).length = 1 := rfl
  refine ⟨by rw [em_of, comp_single, if_neg (by rw [hl]; decide)], fun n => ?_⟩
  by_cases hn : n = 1
  · exact ⟨FreeLieAlgebra.of k x, by rw [em_of, comp_single, if_pos (by rw [hl, hn])]⟩
  · exact ⟨0, by rw [em_of, comp_single, if_neg (by rw [hl]; exact fun h => hn h.symm), map_zero]⟩

/-! ### The proof of the theorem -/

variable (H : LieSubalgebra k (FreeLieAlgebra k X))

/-- The elements of degree at most `n` of the subalgebra. -/
noncomputable def Hn (n : ℕ) : Submodule k (FreeLieAlgebra k X) where
  carrier := {h | h ∈ H ∧ Le n (em k X h)}
  add_mem' := by rintro a b ⟨h1, h2⟩ ⟨h3, h4⟩; exact ⟨add_mem h1 h3, by rw [map_add]; exact h2.add h4⟩
  zero_mem' := ⟨zero_mem H, by rw [map_zero]; exact fun m _ => map_zero _⟩
  smul_mem' := by rintro c a ⟨h1, h2⟩; exact ⟨H.smul_mem c h1, by rw [map_smul]; exact h2.smul c⟩

/-- The Lie algebra generated by the leading forms of degree less than `n`. -/
noncomputable def Gn (n : ℕ) : LieSubalgebra k (FreeLieAlgebra k X) :=
  LieSubalgebra.lieSpan k _ {l | ∃ m < n, ∃ h ∈ Hn H m, em k X l = comp m (em k X h)}

/-- The leading form of degree `n`, modulo the Lie algebra generated by those of smaller degree. -/
noncomputable def lead (n : ℕ) : Hn H n →ₗ[k] A k X ⧸ (Gn H n).toSubmodule.map (em k X).toLinearMap :=
  (Submodule.mkQ _) ∘ₗ comp n ∘ₗ (em k X).toLinearMap ∘ₗ (Hn H n).subtype

theorem lead_eq_zero (n : ℕ) (h : Hn H n) : lead H n h = 0 ↔ ∃ g ∈ Gn H n, em k X g = comp n (em k X h) := by
  rw [lead, LinearMap.comp_apply, Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero, Submodule.mem_map]
  rfl

theorem exists_family {V W : Type*} [AddCommGroup V] [Module k V] [AddCommGroup W] [Module k W] (f : V →ₗ[k] W) :
    ∃ (ι : Set f.range) (y : ι → V), LinearIndependent k (f ∘ y) ∧ ∀ v, f v ∈ Submodule.span k (Set.range (f ∘ y)) := by
  let b := Basis.ofVectorSpace k f.range
  have hy (i) : ∃ v, f v = b i := (b i).2
  choose y hy using hy
  have h1 : f ∘ y = f.range.subtype ∘ b := funext hy
  refine ⟨_, y, ?_, fun v => ?_⟩
  · rw [h1]; exact b.linearIndependent.map' _ (Submodule.ker_subtype _)
  · rw [h1, Set.range_comp, Submodule.span_image, b.span_eq]
    exact ⟨⟨f v, v, rfl⟩, trivial, rfl⟩

theorem generates (K : LieSubalgebra k (FreeLieAlgebra k X)) (hK : K ≤ H)
    (hspan : ∀ n (h : Hn H n), ∃ h' : Hn H n, (h' : FreeLieAlgebra k X) ∈ K ∧ lead H n h = lead H n h') : ∀ n, ∀ h ∈ Hn H n, h ∈ K := by
  classical
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro h hh
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · have h1 : em k X h = 0 := eq_zero_of_comp fun m => by
      rcases Nat.eq_zero_or_pos m with rfl | hm
      · exact (em_comp h).1
      · exact hh.2 m hm
    rw [em_injective (h1.trans (map_zero _).symm)]; exact zero_mem K
  let S : LieSubalgebra k (FreeLieAlgebra k X) :=
    { carrier := {g | ∀ d, ∃ κ ∈ K, Le d (em k X κ) ∧ comp d (em k X κ) = comp d (em k X g)}
      add_mem' := by
        intro a b ha hb d
        obtain ⟨κ, h1, h2, h3⟩ := ha d
        obtain ⟨κ', h1', h2', h3'⟩ := hb d
        exact ⟨κ + κ', add_mem h1 h1', by rw [map_add]; exact h2.add h2', by rw [map_add, map_add, h3, h3', map_add, map_add]⟩
      zero_mem' := fun d => ⟨0, zero_mem K, by rw [map_zero]; exact fun m _ => map_zero _, rfl⟩
      smul_mem' := by
        intro c a ha d
        obtain ⟨κ, h1, h2, h3⟩ := ha d
        exact ⟨c • κ, K.smul_mem c h1, by rw [map_smul]; exact h2.smul c, by rw [map_smul, map_smul, h3, map_smul, map_smul]⟩
      lie_mem' := by
        intro a b ha hb d
        choose f hf1 hf2 hf3 using ha
        choose g hg1 hg2 hg3 using hb
        have hL (i j) : Le (i + j) ⁅em k X (f i), em k X (g j)⁆ := by
          rw [LieRing.of_associative_ring_bracket, sub_eq_add_neg, ← neg_one_smul k]
          exact ((hf2 i).mul (hg2 j)).add ((add_comm j i ▸ (hg2 j).mul (hf2 i)).smul _)
        refine ⟨∑ p ∈ Finset.antidiagonal d, ⁅f p.1, g p.2⁆, sum_mem fun p _ => K.lie_mem (hf1 _) (hg1 _), ?_, ?_⟩
        · rw [map_sum]
          refine Le.sum fun p hp => ?_
          rw [LieHom.map_lie, ← Finset.mem_antidiagonal.1 hp]; exact hL _ _
        · rw [map_sum, map_sum, LieHom.map_lie, comp_lie]
          refine Finset.sum_congr rfl fun p hp => ?_
          rw [← hf3, ← hg3, LieHom.map_lie, LieRing.of_associative_ring_bracket, LieRing.of_associative_ring_bracket, map_sub,
            ← Finset.mem_antidiagonal.1 hp, comp_mul_top (hf2 _) (hg2 _), add_comm p.1, comp_mul_top (hg2 _) (hf2 _)] }
  have hS : Gn H n ≤ S := by
    refine LieSubalgebra.lieSpan_le.2 ?_
    rintro l ⟨m, hm, h', hh', e⟩ d
    by_cases hd : d = m
    · subst hd
      exact ⟨h', ih d hm h' hh', hh'.2, by rw [e, comp_comp, if_pos rfl]⟩
    · exact ⟨0, zero_mem K, by rw [map_zero]; exact fun m _ => map_zero _, by rw [e, comp_comp, if_neg hd, map_zero, map_zero]⟩
  obtain ⟨h', hh'K, hh'⟩ := hspan n ⟨h, hh⟩
  rw [← sub_eq_zero, ← map_sub, lead_eq_zero] at hh'
  obtain ⟨g, hg, hge⟩ := hh'
  obtain ⟨κ, hκ, hκ1, hκ2⟩ := hS hg n
  rw [hge, comp_comp, if_pos rfl] at hκ2
  have h1 : h - h' - κ ∈ Hn H n := sub_mem (sub_mem hh h'.2) ⟨hK hκ, hκ1⟩
  have h2 : comp n (em k X (h - h' - κ)) = 0 := by
    rw [map_sub, map_sub, hκ2, sub_eq_zero]; rfl
  have h3 := ih (n - 1) (by omega) _ ⟨h1.1, h1.2.sub_one h2⟩
  have h4 := add_mem (add_mem h3 hκ) hh'K
  rwa [sub_add_cancel, sub_add_cancel] at h4

end free

universe u v

/-- Q5499906, **Shirshov–Witt theorem**: every Lie subalgebra of a free Lie algebra over a field is a free Lie algebra. -/
theorem shirshov_witt (k : Type u) (X : Type v) [Field k] (H : LieSubalgebra k (FreeLieAlgebra k X)) :
    ∃ Y : Type (max u v), Nonempty (H ≃ₗ⁅k⁆ FreeLieAlgebra k Y) := by
  classical
  choose ι y hli hsp using fun n => exists_family (lead H n)
  let Y := Σ n, ι n
  let z : Y → FreeLieAlgebra k X := fun i => (y i.1 i.2 : FreeLieAlgebra k X)
  have hzH (i : Y) : z i ∈ Hn H i.1 := (y i.1 i.2).2
  let f : FreeLieAlgebra k Y →ₗ⁅k⁆ H := FreeLieAlgebra.lift k fun i => ⟨z i, (hzH i).1⟩
  have hf (i : Y) : (f (FreeLieAlgebra.of k i) : FreeLieAlgebra k X) = z i := by simp [f]
  refine ⟨Y, ⟨(LieEquiv.ofBijective f ⟨?_, ?_⟩).symm⟩⟩
  · -- injectivity
    have hdeg (i : Y) : 1 ≤ i.1 := by
      by_contra h0
      obtain ⟨n, i⟩ := i
      have h0 : n = 0 := by simpa using h0
      subst h0
      refine (hli 0).ne_zero i ?_
      refine (lead_eq_zero H 0 _).2 ⟨0, zero_mem _, ?_⟩
      rw [map_zero]; exact (em_comp _).1.symm
    let φ : A k Y →ₐ[k] A k X := MonoidAlgebra.lift k (A k X) (FreeMonoid Y) (FreeMonoid.lift fun i => em k X (z i))
    have hφ (i : Y) : φ (.single (FreeMonoid.of i) 1) = em k X (z i) := by simp [φ]
    have hinj : Function.Injective φ := by
      refine eval_injective φ fun s b c h => ?_
      simp only [hφ] at h
      refine independent (fun i : Y => em k X (z i)) (fun i => i.1) hdeg (fun i => (hzH i).2) (fun n s c hs hc => ?_) s b c h
      -- independence of the leading forms
      have hv (i : Y) : ∃ v : Hn H n, i.1 = n → (v : FreeLieAlgebra k X) = z i := by
        by_cases h : i.1 = n
        · exact ⟨⟨z i, h ▸ hzH i⟩, fun _ => rfl⟩
        · exact ⟨0, fun h' => absurd h' h⟩
      choose v hv using hv
      obtain ⟨l, hl⟩ := (em_comp (∑ i ∈ s, c i • z i)).2 n
      have hl' : em k X l = ∑ i ∈ s, c i • comp n (em k X (z i)) := by
        rw [hl, map_sum, map_sum]; simp only [map_smul]
      have hlG : l ∈ Gn H n := by
        refine em_ideal _ ?_
        rw [hl']
        refine Submodule.span_mono ?_ hc
        rintro _ ⟨i, hi, a, rfl⟩
        obtain ⟨g, hg⟩ := (em_comp (z i)).2 i.1
        exact ⟨g, LieSubalgebra.subset_lieSpan ⟨i.1, hi, z i, hzH i, hg⟩, a, by rw [hg]⟩
      have h0 : lead H n (∑ i ∈ s, c i • v i) = 0 := by
        refine (lead_eq_zero H n _).2 ⟨l, hlG, ?_⟩
        rw [hl]
        congr 2
        rw [Submodule.coe_sum]
        exact Finset.sum_congr rfl fun i hi => by rw [Submodule.coe_smul, hv i (hs i hi)]
      intro i hi
      have h1 : LinearIndependent k fun i : {i // i ∈ s} => lead H n (v i) := by
        have h2 (i : {i // i ∈ s}) : ∃ a : ι n, i.1 = ⟨n, a⟩ := by
          obtain ⟨⟨m, a⟩, hi⟩ := i
          obtain rfl : m = n := hs _ hi
          exact ⟨a, rfl⟩
        choose a ha using h2
        have h3 : (fun i : {i // i ∈ s} => lead H n (v i)) = (lead H n ∘ y n) ∘ a := by
          funext i
          refine congrArg (lead H n) (Subtype.ext ?_)
          rw [hv i (hs _ i.2), ha i]
        rw [h3]
        refine (hli n).comp a fun i j hij => Subtype.ext ?_
        rw [ha i, ha j, hij]
      have h2 := Fintype.linearIndependent_iff.1 h1 (fun i => c i) (by
        rw [map_sum] at h0
        rw [← h0, ← Finset.sum_coe_sort s]
        exact Finset.sum_congr rfl fun i _ => (map_smul _ _ _).symm)
      exact h2 ⟨i, hi⟩
    have hcomm : (em k X).comp (H.incl.comp f) = φ.toLieHom.comp (em k Y) := by
      refine FreeLieAlgebra.hom_ext fun i => ?_
      rw [LieHom.comp_apply, LieHom.comp_apply, LieHom.comp_apply, em_of]
      exact (congrArg (em k X) (hf i)).trans (hφ i).symm
    intro a b hab
    have h1 := LieHom.congr_fun hcomm a
    have h2 := LieHom.congr_fun hcomm b
    rw [LieHom.comp_apply, LieHom.comp_apply, LieHom.comp_apply, hab] at h1
    rw [LieHom.comp_apply, LieHom.comp_apply, LieHom.comp_apply] at h2
    exact em_injective (hinj (h1.symm.trans h2))
  · -- surjectivity
    let K := (H.incl.comp f).range
    have hzK (i : Y) : z i ∈ K := ⟨FreeLieAlgebra.of k i, hf i⟩
    have hK : K ≤ H := by rintro _ ⟨a, rfl⟩; exact (f a).2
    have hgen := generates H K hK fun n h => by
      obtain ⟨c, hc⟩ := (Finsupp.mem_span_range_iff_exists_finsupp).1 (hsp n h)
      refine ⟨c.sum fun i r => r • y n i, ?_, ?_⟩
      · rw [Finsupp.sum, Submodule.coe_sum]
        exact sum_mem fun i _ => K.smul_mem _ (hzK ⟨n, i⟩)
      · rw [← hc, Finsupp.sum, Finsupp.sum, map_sum]
        exact Finset.sum_congr rfl fun i _ => (map_smul _ _ _).symm
    rintro ⟨h, hh⟩
    obtain ⟨n, hn⟩ := exists_le (em k X h)
    obtain ⟨a, ha⟩ := hgen n h ⟨hh, hn⟩
    exact ⟨a, Subtype.ext ha⟩

end Thousand.Algebra3ShirshovWitt
