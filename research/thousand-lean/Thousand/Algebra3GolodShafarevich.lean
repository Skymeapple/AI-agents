import Mathlib.LinearAlgebra.FreeAlgebra
import Mathlib.RingTheory.TwoSidedIdeal.Operations
import Mathlib.RingTheory.TwoSidedIdeal.Kernel
import Mathlib.RingTheory.Congruence.Hom
import Mathlib.Algebra.Algebra.Operations
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic

/-! # The Golod–Shafarevich theorem -/

open Module

namespace Thousand.Algebra3GolodShafarevich

/-- The homogeneous part of degree `j` of the free algebra: the `j`-th power of the span of the variables. -/
def hom (K : Type*) [Field K] (X : Type*) (j : ℕ) : Submodule K (FreeAlgebra K X) :=
  Submodule.span K (Set.range (FreeAlgebra.ι K)) ^ j

section words

variable (K : Type*) [Field K] (X : Type*)

/-- The words. -/
noncomputable def E : FreeMonoid X →* FreeAlgebra K X := FreeMonoid.lift (FreeAlgebra.ι K)

theorem basis_eq (w : FreeMonoid X) : FreeAlgebra.basisFreeMonoid K X w = E K X w := by
  have h : ∀ w, FreeAlgebra.equivMonoidAlgebraFreeMonoid (E K X w) = MonoidAlgebra.of K (FreeMonoid X) w := by
    intro w
    induction w using FreeMonoid.inductionOn' with
    | one => rw [map_one, map_one, map_one]
    | of_mul x w ih =>
      rw [map_mul, map_mul, ih, map_mul]
      congr 1
  have h2 : FreeAlgebra.basisFreeMonoid K X w =
      FreeAlgebra.equivMonoidAlgebraFreeMonoid.symm (MonoidAlgebra.of K (FreeMonoid X) w) := rfl
  rw [h2, ← h w, AlgEquiv.symm_apply_apply]

variable {K X}

theorem span_E : Submodule.span K (Set.range (E K X)) = ⊤ := by
  rw [← (FreeAlgebra.basisFreeMonoid K X).span_eq]
  congr 2; funext w; exact (basis_eq K X w).symm

theorem hom_eq_span (j : ℕ) : hom K X j = Submodule.span K (E K X '' {w | w.length = j}) := by
  induction j with
  | zero =>
    rw [hom, pow_zero, Submodule.one_eq_span]
    congr 1
    ext x
    constructor
    · rintro rfl; exact ⟨1, rfl, map_one _⟩
    · rintro ⟨w, hw, rfl⟩
      rw [FreeMonoid.length_eq_zero.1 hw, map_one]; rfl
  | succ j ih =>
    rw [hom, pow_succ, ← hom, ih, Submodule.span_mul_span]
    congr 1
    ext x
    constructor
    · rintro ⟨_, ⟨w, hw, rfl⟩, _, ⟨y, rfl⟩, rfl⟩
      refine ⟨w * FreeMonoid.of y, ?_, by rw [map_mul]; rfl⟩
      change (w * FreeMonoid.of y).length = j + 1
      rw [FreeMonoid.length_mul, FreeMonoid.length_of, hw]
    · rintro ⟨w, hw, rfl⟩
      have hw' : w.toList.length = j + 1 := hw
      obtain ⟨u, y, huy⟩ : ∃ u y, w.toList = u ++ [y] := by
        rcases List.eq_nil_or_concat w.toList with h | ⟨u, y, h⟩
        · rw [h] at hw'; simp at hw'
        · exact ⟨u, y, by rw [h, List.concat_eq_append]⟩
      have h1 : w = FreeMonoid.ofList u * FreeMonoid.of y := by rw [← FreeMonoid.ofList_toList w, huy]; rfl
      refine ⟨_, ⟨FreeMonoid.ofList u, ?_, rfl⟩, _, ⟨y, rfl⟩, ?_⟩
      · rw [huy] at hw'
        change u.length = j
        simpa using hw'
      · change E K X _ * E K X (FreeMonoid.of y) = _
        rw [h1, map_mul]

theorem E_mem (w : FreeMonoid X) : E K X w ∈ hom K X w.length := by
  rw [hom_eq_span]; exact Submodule.subset_span ⟨w, rfl, rfl⟩

theorem mul_mem_hom {i j : ℕ} {a b : FreeAlgebra K X} (ha : a ∈ hom K X i) (hb : b ∈ hom K X j) :
    a * b ∈ hom K X (i + j) := by
  rw [hom, pow_add]; exact Submodule.mul_mem_mul ha hb

/-- The projection to the part of degree `j`. -/
noncomputable def proj (j : ℕ) : FreeAlgebra K X →ₗ[K] FreeAlgebra K X :=
  (FreeAlgebra.basisFreeMonoid K X).constr K fun w => if w.length = j then E K X w else 0

theorem proj_hom {i : ℕ} (j : ℕ) {x : FreeAlgebra K X} (hx : x ∈ hom K X i) :
    proj j x = if i = j then x else 0 := by
  rw [hom_eq_span] at hx
  induction hx using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨w, rfl, rfl⟩ := hx
    rw [← basis_eq, proj, Basis.constr_basis, basis_eq]
  | zero => simp
  | add x y _ _ hx hy => rw [map_add, hx, hy]; split_ifs <;> simp
  | smul c x _ hx => rw [map_smul, hx]; split_ifs <;> simp

theorem finite_hom [Finite X] (j : ℕ) : Module.Finite K (hom K X j) := by
  rw [hom]
  have : (Submodule.span K (Set.range (FreeAlgebra.ι K : X → _))).FG := Submodule.fg_span (Set.finite_range _)
  exact Module.Finite.iff_fg.2 (this.pow j)

theorem finrank_hom [Fintype X] (j : ℕ) : finrank K (hom K X j) = Fintype.card X ^ j := by
  have h1 : LinearIndependent K fun w : {w : FreeMonoid X | w.length = j} => E K X w := by
    have := (FreeAlgebra.basisFreeMonoid K X).linearIndependent.comp
      (fun w : {w : FreeMonoid X | w.length = j} => (w : FreeMonoid X)) Subtype.val_injective
    convert this using 2 with w
    exact (basis_eq K X w).symm
  let e : List.Vector X j ≃ {w : FreeMonoid X | w.length = j} :=
    ⟨fun v => ⟨FreeMonoid.ofList v.1, v.2⟩, fun w => ⟨w.1.toList, w.2⟩, fun _ => rfl, fun _ => rfl⟩
  have h2 : Fintype {w : FreeMonoid X | w.length = j} := Fintype.ofEquiv _ e
  rw [hom_eq_span, Set.image_eq_range, finrank_span_eq_card h1, ← Fintype.card_congr e, card_vector]

end words

section ideal

variable {K : Type*} [Field K] {X : Type*} {ι : Type*} (f : ι → FreeAlgebra K X) (δ : ι → ℕ)

/-- The span of the `w f w'` with words `w, w'`. -/
def I : Submodule K (FreeAlgebra K X) :=
  Submodule.span K {x | ∃ u i v, x = E K X u * f i * E K X v}

theorem mem_I_mul_left {x : FreeAlgebra K X} (hx : x ∈ I f) (a : FreeAlgebra K X) : a * x ∈ I f := by
  have ha : a ∈ Submodule.span K (Set.range (E K X)) := by rw [span_E]; trivial
  induction ha using Submodule.span_induction with
  | mem a ha =>
    obtain ⟨w, rfl⟩ := ha
    induction hx using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨u, i, v, rfl⟩ := hx
      exact Submodule.subset_span ⟨w * u, i, v, by rw [map_mul]; simp only [mul_assoc]⟩
    | zero => rw [mul_zero]; exact zero_mem _
    | add _ _ _ _ h h' => rw [mul_add]; exact add_mem h h'
    | smul c _ _ h => rw [mul_smul_comm]; exact Submodule.smul_mem _ c h
  | zero => rw [zero_mul]; exact zero_mem _
  | add _ _ _ _ h h' => rw [add_mul]; exact add_mem h h'
  | smul c _ _ h => rw [smul_mul_assoc]; exact Submodule.smul_mem _ c h

theorem mem_I_mul_right {x : FreeAlgebra K X} (hx : x ∈ I f) (a : FreeAlgebra K X) : x * a ∈ I f := by
  have ha : a ∈ Submodule.span K (Set.range (E K X)) := by rw [span_E]; trivial
  induction ha using Submodule.span_induction with
  | mem a ha =>
    obtain ⟨w, rfl⟩ := ha
    induction hx using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨u, i, v, rfl⟩ := hx
      exact Submodule.subset_span ⟨u, i, v * w, by rw [map_mul]; simp only [mul_assoc]⟩
    | zero => rw [zero_mul]; exact zero_mem _
    | add _ _ _ _ h h' => rw [add_mul]; exact add_mem h h'
    | smul c _ _ h => rw [smul_mul_assoc]; exact Submodule.smul_mem _ c h
  | zero => rw [mul_zero]; exact zero_mem _
  | add _ _ _ _ h h' => rw [mul_add]; exact add_mem h h'
  | smul c _ _ h => rw [mul_smul_comm]; exact Submodule.smul_mem _ c h

theorem mem_I_iff {x : FreeAlgebra K X} : x ∈ I f ↔ x ∈ TwoSidedIdeal.span (Set.range f) := by
  constructor
  · intro hx
    induction hx using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨u, i, v, rfl⟩ := hx
      exact TwoSidedIdeal.mul_mem_right _ _ _ (TwoSidedIdeal.mul_mem_left _ _ _ (TwoSidedIdeal.subset_span ⟨i, rfl⟩))
    | zero => exact zero_mem _
    | add _ _ _ _ h h' => exact add_mem h h'
    | smul c x _ h => rw [Algebra.smul_def]; exact TwoSidedIdeal.mul_mem_left _ _ _ h
  · intro hx
    let J : TwoSidedIdeal (FreeAlgebra K X) := TwoSidedIdeal.mk' (I f : Set (FreeAlgebra K X)) (zero_mem _)
      (fun h h' => add_mem h h') (fun h => neg_mem h) (fun h => mem_I_mul_left f h _) (fun h => mem_I_mul_right f h _)
    have hJ : TwoSidedIdeal.span (Set.range f) ≤ J := by
      rw [TwoSidedIdeal.span_le]
      rintro _ ⟨i, rfl⟩
      exact (TwoSidedIdeal.mem_mk' _ _ _ _ _ _ _).2 (Submodule.subset_span ⟨1, i, 1, by simp⟩)
    exact (TwoSidedIdeal.mem_mk' _ _ _ _ _ _ _).1 (hJ hx)

variable {f δ}

theorem proj_mem_I (hf : ∀ i, f i ∈ hom K X (δ i)) (j : ℕ) {x : FreeAlgebra K X} (hx : x ∈ I f) :
    proj j x ∈ Submodule.span K
      {x | ∃ u i v, u.length + δ i + v.length = j ∧ x = E K X u * f i * E K X v} := by
  induction hx using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨u, i, v, rfl⟩ := hx
    rw [proj_hom j (mul_mem_hom (mul_mem_hom (E_mem u) (hf i)) (E_mem v))]
    split_ifs with h
    · exact Submodule.subset_span ⟨u, i, v, h, rfl⟩
    · exact zero_mem _
  | zero => rw [map_zero]; exact zero_mem _
  | add _ _ _ _ h h' => rw [map_add]; exact add_mem h h'
  | smul c _ _ h => rw [map_smul]; exact Submodule.smul_mem _ c h

/-- The key inclusion: with a complement `C` of `I` in the lower degrees, the part of degree `j + 1` of the
ideal is contained in `∑ I_j x + ∑ C_{j + 1 - δ i} f i`. -/
theorem key_le [Fintype X] (hδ : ∀ i, 1 ≤ δ i) (hf : ∀ i, f i ∈ hom K X (δ i)) (j : ℕ) (s : Finset ι)
    (hs : ∀ i, δ i ≤ j + 1 → i ∈ s) (C : ℕ → Submodule K (FreeAlgebra K X))
    (hC : ∀ m, hom K X m ≤ (I f ⊓ hom K X m) ⊔ C m) :
    I f ⊓ hom K X (j + 1) ≤
      (Finset.univ.sup fun x : X => (I f ⊓ hom K X j).map (LinearMap.mulRight K (FreeAlgebra.ι K x))) ⊔
        s.sup fun i => (C (j + 1 - δ i)).map (LinearMap.mulRight K (f i)) := by
  set P := Finset.univ.sup fun x : X => (I f ⊓ hom K X j).map (LinearMap.mulRight K (FreeAlgebra.ι K x))
  set Q := s.sup fun i => (C (j + 1 - δ i)).map (LinearMap.mulRight K (f i))
  have hP (y) (hy : y ∈ I f ⊓ hom K X j) (x : X) : y * FreeAlgebra.ι K x ∈ P :=
    (Finset.le_sup (f := fun x : X => (I f ⊓ hom K X j).map (LinearMap.mulRight K (FreeAlgebra.ι K x)))
      (Finset.mem_univ x)) ⟨y, hy, rfl⟩
  -- elements `a g` with `a` in the ideal and `g` of positive degree
  have hP' (m i : ℕ) (hmi : m + (i + 1) = j + 1) (a) (ha : a ∈ I f ⊓ hom K X m) (g) (hg : g ∈ hom K X (i + 1)) :
      a * g ∈ P := by
    rw [hom, pow_succ] at hg
    induction hg using Submodule.mul_induction_on' with
    | mem_mul_mem g hg v hv =>
      induction hv using Submodule.span_induction with
      | mem v hv =>
        obtain ⟨x, rfl⟩ := hv
        rw [← mul_assoc]
        refine hP _ ⟨mem_I_mul_right f ha.1 g, ?_⟩ x
        have := mul_mem_hom ha.2 (show g ∈ hom K X i from hg)
        rwa [show m + i = j by omega] at this
      | zero => simp
      | add _ _ _ _ h h' => rw [mul_add, mul_add]; exact add_mem h h'
      | smul c _ _ h => rw [mul_smul_comm, mul_smul_comm]; exact Submodule.smul_mem _ c h
    | add _ _ _ _ h h' => rw [mul_add]; exact add_mem h h'
  rintro x ⟨hxI, hxj⟩
  have h1 := proj_mem_I hf (j + 1) hxI
  rw [proj_hom (j + 1) hxj, if_pos rfl] at h1
  refine Submodule.span_le.2 ?_ h1
  rintro _ ⟨u, i, v, hlen, rfl⟩
  rcases Nat.eq_zero_or_pos v.length with hv | hv
  · rw [FreeMonoid.length_eq_zero.1 hv, map_one, mul_one]
    rw [hv, add_zero] at hlen
    have hm : j + 1 - δ i = u.length := by omega
    obtain ⟨a, ha, c, hc, hac⟩ := Submodule.mem_sup.1 (hC _ (E_mem (K := K) u))
    change E K X u * f i ∈ P ⊔ Q
    rw [← hac, add_mul]
    refine add_mem (Submodule.mem_sup_left ?_) (Submodule.mem_sup_right ?_)
    · have hi := hδ i
      refine hP' u.length (δ i - 1) (by omega) a ha (f i) ?_
      rw [Nat.sub_add_cancel hi]; exact hf i
    · exact (Finset.le_sup (f := fun i => (C (j + 1 - δ i)).map (LinearMap.mulRight K (f i))) (hs i (by omega)))
        ⟨c, by rw [hm]; exact hc, rfl⟩
  · refine Submodule.mem_sup_left (hP' (u.length + δ i) (v.length - 1) (by omega) _
      ⟨Submodule.subset_span ⟨u, i, 1, by rw [map_one, mul_one]⟩, mul_mem_hom (E_mem u) (hf i)⟩ _ ?_)
    rw [Nat.sub_add_cancel hv]; exact E_mem v

end ideal

theorem finrank_sup_le {K V κ : Type*} [Field K] [AddCommGroup V] [Module K V] (s : Finset κ)
    (U : κ → Submodule K V) (hU : ∀ i, Module.Finite K (U i)) :
    Module.Finite K (s.sup U : Submodule K V) ∧ finrank K (s.sup U : Submodule K V) ≤ ∑ i ∈ s, finrank K (U i) := by
  classical
  induction s using Finset.induction_on with
  | empty => rw [Finset.sup_empty]; exact ⟨inferInstance, by simp⟩
  | insert i s hi ih =>
    obtain ⟨h1, h2⟩ := ih
    haveI := hU i
    rw [Finset.sup_insert, Finset.sum_insert hi]
    exact ⟨inferInstance, (Submodule.finrank_add_le_finrank_add_finrank _ _).trans (by omega)⟩

section main

variable {K : Type*} [Field K] {X : Type*} [Fintype X] {ι : Type*} {f : ι → FreeAlgebra K X} {δ : ι → ℕ}

/-- The quotient of the free algebra by the two-sided ideal that is generated by the `f i`. -/
abbrev Quot (f : ι → FreeAlgebra K X) : Type _ := (TwoSidedIdeal.span (Set.range f)).ringCon.Quotient

/-- The dimension of the part of degree `j` of the quotient. -/
noncomputable def b (f : ι → FreeAlgebra K X) (j : ℕ) : ℕ :=
  finrank K ((hom K X j).map (RingCon.mkₐ K (TwoSidedIdeal.span (Set.range f)).ringCon).toLinearMap)

theorem mk_eq_zero {x : FreeAlgebra K X} :
    (RingCon.mkₐ K (TwoSidedIdeal.span (Set.range f)).ringCon) x = 0 ↔ x ∈ I f := by
  rw [mem_I_iff, TwoSidedIdeal.mem_iff]
  exact RingCon.eq _

theorem b_add (j : ℕ) : b f j + finrank K (I f ⊓ hom K X j : Submodule K _) = Fintype.card X ^ j := by
  haveI := finite_hom (K := K) (X := X) j
  let g := (RingCon.mkₐ K (TwoSidedIdeal.span (Set.range f)).ringCon).toLinearMap.domRestrict (hom K X j)
  have h1 := LinearMap.finrank_range_add_finrank_ker g
  rw [LinearMap.range_domRestrict, finrank_hom] at h1
  rw [b, ← h1]
  congr 1
  have h2 : LinearMap.ker g = (I f).comap (hom K X j).subtype := by
    ext x; exact mk_eq_zero
  rw [h2]
  rw [← Submodule.finrank_map_subtype_eq (hom K X j), Submodule.map_comap_subtype, inf_comm]

/-- The inequality of Golod and Shafarevich. -/
theorem inequality (hδ : ∀ i, 2 ≤ δ i) (hf : ∀ i, f i ∈ hom K X (δ i)) (hfin : ∀ m, {i | δ i = m}.Finite) (j : ℕ) :
    Fintype.card X * b f j ≤
      b f (j + 1) + ∑ m ∈ Finset.Icc 2 (j + 1), Nat.card {i | δ i = m} * b f (j + 1 - m) := by
  classical
  have hfin' : {i | δ i ≤ j + 1}.Finite := by
    refine ((Finset.range (j + 2)).finite_toSet.biUnion fun m _ => hfin m).subset fun i hi => ?_
    simp only [Set.mem_iUnion]
    exact ⟨δ i, by simpa [Nat.lt_succ_iff] using hi, rfl⟩
  let s := hfin'.toFinset
  have hs (i) : i ∈ s ↔ δ i ≤ j + 1 := by simp [s]
  -- complements
  have hcompl (m : ℕ) : ∃ C : Submodule K (FreeAlgebra K X), hom K X m ≤ (I f ⊓ hom K X m) ⊔ C ∧
      Module.Finite K C ∧ finrank K C = b f m := by
    haveI := finite_hom (K := K) (X := X) m
    obtain ⟨C, hC⟩ := exists_isCompl ((I f).comap (hom K X m).subtype)
    refine ⟨C.map (hom K X m).subtype, ?_, inferInstance, ?_⟩
    · intro x hx
      have h1 : (⟨x, hx⟩ : hom K X m) ∈ (I f).comap (hom K X m).subtype ⊔ C := by rw [hC.sup_eq_top]; trivial
      obtain ⟨a, ha, c, hc, hac⟩ := Submodule.mem_sup.1 h1
      have h2 : (a : FreeAlgebra K X) + c = x := congrArg Subtype.val hac
      rw [← h2]
      exact Submodule.add_mem_sup ⟨ha, a.2⟩ ⟨c, hc, rfl⟩
    · rw [Submodule.finrank_map_subtype_eq]
      have h1 := Submodule.finrank_add_eq_of_isCompl hC
      rw [← Submodule.finrank_map_subtype_eq (hom K X m), Submodule.map_comap_subtype, inf_comm, finrank_hom] at h1
      have h2 := b_add (f := f) m
      omega
  choose C hC hCfin hCrank using hcompl
  have h1 := key_le (fun i => (by have := hδ i; omega)) hf j s (fun i hi => (hs i).2 hi) C hC
  have fin1 (x : X) : Module.Finite K ((I f ⊓ hom K X j).map (LinearMap.mulRight K (FreeAlgebra.ι K x))) := by
    haveI := finite_hom (K := K) (X := X) j
    haveI : Module.Finite K (I f ⊓ hom K X j : Submodule K _) := Submodule.finiteDimensional_of_le inf_le_right
    infer_instance
  have r1 := finrank_sup_le Finset.univ (fun x : X => (I f ⊓ hom K X j).map (LinearMap.mulRight K (FreeAlgebra.ι K x))) fin1
  have r2 := finrank_sup_le s (fun i => (C (j + 1 - δ i)).map (LinearMap.mulRight K (f i))) fun i => inferInstance
  haveI := r1.1
  haveI := r2.1
  haveI hfj := finite_hom (K := K) (X := X) j
  haveI : Module.Finite K (I f ⊓ hom K X j : Submodule K _) := Submodule.finiteDimensional_of_le inf_le_right
  have h2 := (Submodule.finrank_mono h1).trans (Submodule.finrank_add_le_finrank_add_finrank _ _)
  have h3 : ∑ x : X, finrank K ((I f ⊓ hom K X j).map (LinearMap.mulRight K (FreeAlgebra.ι K x))) ≤
      Fintype.card X * finrank K (I f ⊓ hom K X j : Submodule K _) := by
    refine (Finset.sum_le_sum fun x _ => Submodule.finrank_map_le _ _).trans ?_
    rw [Finset.sum_const, Finset.card_univ, smul_eq_mul]
  have h4 : ∑ i ∈ s, finrank K ((C (j + 1 - δ i)).map (LinearMap.mulRight K (f i))) ≤
      ∑ m ∈ Finset.Icc 2 (j + 1), Nat.card {i | δ i = m} * b f (j + 1 - m) := by
    refine (Finset.sum_le_sum fun i _ => (Submodule.finrank_map_le _ _).trans (hCrank _).le).trans ?_
    rw [← Finset.sum_fiberwise_of_maps_to (t := Finset.Icc 2 (j + 1)) (g := δ)
      fun i hi => Finset.mem_Icc.2 ⟨hδ i, (hs i).1 hi⟩]
    refine Finset.sum_le_sum fun m hm => ?_
    rw [Finset.sum_congr rfl fun i hi => by rw [(Finset.mem_filter.1 hi).2], Finset.sum_const, smul_eq_mul]
    refine Nat.mul_le_mul_right _ (le_of_eq ?_)
    rw [← Nat.card_eq_finsetCard]
    refine Nat.card_congr (Equiv.subtypeEquivRight fun i => ?_)
    rw [Finset.mem_filter, hs]
    exact ⟨fun h => h.2, fun h => ⟨h ▸ (Finset.mem_Icc.1 hm).2, h⟩⟩
  have h5 := b_add (f := f) j
  have h6 := b_add (f := f) (j + 1)
  have h7 := congrArg (Fintype.card X * ·) h5
  simp only [mul_add, ← pow_succ'] at h7
  rw [← h7] at h6
  omega

theorem infinite_of_pos (hb : ∀ j, 0 < b f j) (hf : ∀ i, f i ∈ hom K X (δ i)) : ¬ Module.Finite K (Quot f) := by
  intro hfin
  set π := RingCon.mkₐ K (TwoSidedIdeal.span (Set.range f)).ringCon
  have h1 (j : ℕ) : ∃ x ∈ hom K X j, x ∉ I f := by
    by_contra! h
    have h2 : (hom K X j).map π.toLinearMap = ⊥ := by
      rw [eq_bot_iff]
      rintro _ ⟨x, hx, rfl⟩
      exact mk_eq_zero.2 (h x hx)
    have := hb j
    rw [b, h2, finrank_bot] at this; exact lt_irrefl _ this
  choose x hx hxI using h1
  have hli : LinearIndependent K fun j => π (x j) := by
    rw [linearIndependent_iff']
    intro s c hc j hj
    by_contra hcj
    have h2 : ∑ i ∈ s, c i • x i ∈ I f := by
      refine mk_eq_zero.1 ?_
      rw [map_sum, ← hc]
      exact Finset.sum_congr rfl fun i _ => map_smul _ _ _
    have h3 := proj_mem_I hf j h2
    have h4 : proj j (∑ i ∈ s, c i • x i) = c j • x j := by
      rw [map_sum, Finset.sum_eq_single j]
      · rw [map_smul, proj_hom j (hx j), if_pos rfl]
      · intro i _ hij
        rw [map_smul, proj_hom j (hx i), if_neg hij, smul_zero]
      · exact fun h => absurd hj h
    rw [h4] at h3
    have h5 : c j • x j ∈ I f := by
      refine Submodule.span_mono ?_ h3
      rintro _ ⟨u, i, v, -, rfl⟩; exact ⟨u, i, v, rfl⟩
    exact hxI j ((Submodule.smul_mem_iff _ hcj).1 h5)
  exact not_finite_iff_infinite.2 inferInstance (hli.finite_of_isNoetherian : Finite ℕ)

/-- The numerical part: if the `r m` are small enough, the dimensions grow at least like `ρ ^ j`. -/
theorem growth {N : ℝ} {r : ℕ → ℕ} {β : ℕ → ℕ} {ρ : ℝ} (hρ : 0 < ρ) (h0 : 0 < β 0)
    (h : ∀ j, N * β j ≤ β (j + 1) + ∑ m ∈ Finset.Icc 2 (j + 1), (r m : ℝ) * β (j + 1 - m))
    (hr : ∀ j, ∑ m ∈ Finset.Icc 2 (j + 1), (r m : ℝ) * ρ⁻¹ ^ (m - 1) ≤ N - ρ) : ∀ j, 0 < β j := by
  have key : ∀ j, 0 < β j ∧ ρ * β j ≤ β (j + 1) := by
    intro j
    induction j using Nat.strong_induction_on with
    | _ j ih =>
    have hpos : 0 < β j := by
      rcases j with _ | j
      · exact h0
      · obtain ⟨h1, h2⟩ := ih j (Nat.lt_succ_self j)
        have : (0 : ℝ) < β j := by exact_mod_cast h1
        have h3 : (0 : ℝ) < β (j + 1) := lt_of_lt_of_le (by positivity) h2
        exact_mod_cast h3
    refine ⟨hpos, ?_⟩
    have hle : ∀ t ≤ j, (β (j - t) : ℝ) ≤ ρ⁻¹ ^ t * β j := by
      intro t
      induction t with
      | zero => intro _; simp
      | succ t iht =>
        intro ht
        have h1 := iht (by omega)
        have h2 := (ih (j - (t + 1)) (by omega)).2
        rw [show j - (t + 1) + 1 = j - t by omega] at h2
        rw [pow_succ]
        calc (β (j - (t + 1)) : ℝ) = ρ⁻¹ * (ρ * β (j - (t + 1))) := by field_simp
          _ ≤ ρ⁻¹ * (ρ⁻¹ ^ t * β j) := mul_le_mul_of_nonneg_left (h2.trans h1) (by positivity)
          _ = _ := by ring
    have h1 : ∑ m ∈ Finset.Icc 2 (j + 1), (r m : ℝ) * β (j + 1 - m) ≤ (N - ρ) * β j := by
      refine le_trans ?_ (mul_le_mul_of_nonneg_right (hr j) (Nat.cast_nonneg _))
      rw [Finset.sum_mul]
      refine Finset.sum_le_sum fun m hm => ?_
      rw [Finset.mem_Icc] at hm
      rw [mul_assoc]
      refine mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _)
      have := hle (m - 1) (by omega)
      rwa [show j - (m - 1) = j + 1 - m by omega] at this
    have := h j
    linarith
  exact fun j => (key j).1

theorem b_zero (hδ : ∀ i, 2 ≤ δ i) (hf : ∀ i, f i ∈ hom K X (δ i)) : b f 0 = 1 := by
  have h1 := b_add (f := f) 0
  rw [pow_zero] at h1
  have h2 : I f ⊓ hom K X 0 = ⊥ := by
    rw [eq_bot_iff]
    rintro x ⟨hx, hx0⟩
    have h3 := proj_mem_I hf 0 hx
    rw [proj_hom 0 hx0, if_pos rfl] at h3
    refine Submodule.span_le.2 ?_ h3
    rintro _ ⟨u, i, v, h, -⟩
    have := hδ i; omega
  rw [h2, finrank_bot] at h1; exact h1

/-- Q17018210, **Golod–Shafarevich theorem**: let `A` be the free associative algebra over a field `K` with
the finite set `X` of variables, and let `f i` be homogeneous elements of `A` of degrees `δ i ≥ 2`, with only
finitely many, `r m`, of each degree `m`. Let `B` be the quotient of `A` by the two-sided ideal that is generated
by the `f i`, and let `b j` be the dimension of the part of degree `j` of `B`. Then
`b (j + 1) ≥ |X| * b j - ∑_{m = 2}^{j + 1} r m * b (j + 1 - m)` for all `j`. If moreover `|X| ≥ 1` and
`r m ≤ ((|X| - 1) / 2) ^ 2` for all `m`, then `B` has infinite dimension. -/
theorem golod_shafarevich (hδ : ∀ i, 2 ≤ δ i) (hf : ∀ i, f i ∈ hom K X (δ i)) (hfin : ∀ m, {i | δ i = m}.Finite) :
    (∀ j, (b f (j + 1) : ℤ) ≥
      Fintype.card X * b f j - ∑ m ∈ Finset.Icc 2 (j + 1), (Nat.card {i | δ i = m} : ℤ) * b f (j + 1 - m)) ∧
    (1 ≤ Fintype.card X → (∀ m, (Nat.card {i | δ i = m} : ℝ) ≤ (((Fintype.card X : ℝ) - 1) / 2) ^ 2) →
      ¬ Module.Finite K (Quot f)) := by
  have hineq := inequality hδ hf hfin
  refine ⟨fun j => ?_, fun hX hr => infinite_of_pos ?_ hf⟩
  · have : ((Fintype.card X * b f j : ℕ) : ℤ) ≤
        ((b f (j + 1) + ∑ m ∈ Finset.Icc 2 (j + 1), Nat.card {i | δ i = m} * b f (j + 1 - m) : ℕ) : ℤ) :=
      Int.ofNat_le.2 (hineq j)
    rw [Nat.cast_add, Nat.cast_sum, Nat.cast_mul] at this
    simp only [Nat.cast_mul] at this
    linarith
  · set s : ℝ := ((Fintype.card X : ℝ) - 1) / 2 with hs
    have hs0 : 0 ≤ s := by have : (1 : ℝ) ≤ Fintype.card X := by exact_mod_cast hX
                           rw [hs]; linarith
    refine growth (N := Fintype.card X) (r := fun m => Nat.card {i | δ i = m}) (ρ := s + 1) (by linarith)
      (by rw [b_zero hδ hf]; exact one_pos) (fun j => by exact_mod_cast hineq j) fun j => ?_
    have hN : (Fintype.card X : ℝ) - (s + 1) = s := by rw [hs]; ring
    rw [hN]
    have h1 : ∀ j, ∑ m ∈ Finset.Icc 2 (j + 1), s ^ 2 * (s + 1)⁻¹ ^ (m - 1) = s * (1 - (s + 1)⁻¹ ^ j) := by
      intro j
      induction j with
      | zero => simp
      | succ j ih =>
        rw [Finset.sum_Icc_succ_top (by omega), ih, Nat.add_sub_cancel, pow_succ]
        have : (s + 1)⁻¹ * (s + 1) = 1 := inv_mul_cancel₀ (by positivity)
        linear_combination (s * (s + 1)⁻¹ ^ j) * this
    refine (Finset.sum_le_sum fun m _ => mul_le_mul_of_nonneg_right (hr m) (by positivity)).trans ?_
    rw [h1]
    have : 0 ≤ s * (s + 1)⁻¹ ^ j := by positivity
    linarith

end main

end Thousand.Algebra3GolodShafarevich
