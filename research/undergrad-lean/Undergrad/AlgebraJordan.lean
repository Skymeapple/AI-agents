import Mathlib

/-! # Jordan normal form, triangularization, diagonalization (entries 8, 6, 5) -/

open Module Polynomial

namespace Undergrad.Jordan

universe u v

variable {K : Type u} {V : Type v} [Field K] [AddCommGroup V] [Module K V]

/-- The Jordan block `J_n(μ)`: `μ` on the diagonal, `1` just above it, `0` elsewhere. -/
def jordanBlock (μ : K) (n : ℕ) : Matrix (Fin n) (Fin n) K :=
  Matrix.of fun i j => if i = j then μ else if (i : ℕ) + 1 = j then 1 else 0

/-- `f` has, in the basis `b`, the Jordan matrix with blocks `J_{n i}(μ i)`. -/
def IsJordanBasis (f : End K V) {m : ℕ} (μ : Fin m → K) (n : Fin m → ℕ)
    (b : Basis (Σ i, Fin (n i)) K V) : Prop :=
  LinearMap.toMatrix b b f = Matrix.blockDiagonal' fun i => jordanBlock (μ i) (n i)

/-- In `K[X] / (X - μ)^n` the classes of `(X - μ)^k`, `k < n`, form a `K`-basis. -/
theorem exists_basis_quotient (μ : K) (n : ℕ) :
    ∃ b : Basis (Fin n) K (K[X] ⧸ (Submodule.span K[X] {(X - C μ) ^ n})),
      ∀ k, b k = Submodule.Quotient.mk ((X - C μ) ^ (k : ℕ)) := by
  have hmon : ((X - C μ) ^ n).Monic := (monic_X_sub_C μ).pow n
  have hli : LinearIndependent K fun k : Fin n =>
      (Submodule.Quotient.mk ((X - C μ) ^ (k : ℕ)) :
        K[X] ⧸ (Submodule.span K[X] {(X - C μ) ^ n})) := by
    rw [Fintype.linearIndependent_iff]
    intro g hg
    have h1 : (X - C μ) ^ n ∣ ∑ k : Fin n, C (g k) * (X - C μ) ^ (k : ℕ) := by
      rw [← Ideal.mem_span_singleton, ← Ideal.submodule_span_eq, ← Submodule.Quotient.mk_eq_zero,
        ← hg]
      change Submodule.mkQ _ _ = _
      rw [map_sum]
      refine Finset.sum_congr rfl fun k _ => ?_
      rw [← smul_eq_C_mul]; rfl
    have h2 : ∑ k : Fin n, C (g k) * (X - C μ) ^ (k : ℕ) = 0 := by
      refine eq_zero_of_dvd_of_degree_lt h1 ?_
      rw [degree_pow, degree_X_sub_C, nsmul_one]
      refine (degree_sum_le _ _).trans_lt ?_
      rw [Finset.sup_lt_iff (show (⊥ : WithBot ℕ) < (n : WithBot ℕ) from WithBot.bot_lt_coe n)]
      intro k _
      refine (degree_mul_le _ _).trans_lt ?_
      refine (add_le_add degree_C_le le_rfl).trans_lt ?_
      rw [degree_pow, degree_X_sub_C, nsmul_one, zero_add]
      exact_mod_cast k.2
    have h3 := congrArg (fun p => p.comp (X + C μ)) h2
    simp only [sum_comp, mul_comp, C_comp, pow_comp, sub_comp, X_comp, add_sub_cancel_right,
      zero_comp] at h3
    intro k
    have h4 := congrArg (fun p : K[X] => p.coeff k) h3
    simpa [finsetSum_coeff, coeff_X_pow, Fin.val_inj] using h4
  have hfin : finrank K (K[X] ⧸ (Submodule.span K[X] {(X - C μ) ^ n})) = n := by
    have := finrank_quotient_span_eq_natDegree (K := K) (f := (X - C μ) ^ n)
    simpa using this
  have : FiniteDimensional K (K[X] ⧸ (Submodule.span K[X] {(X - C μ) ^ n})) := by
    exact hmon.finite_quotient
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · have : Subsingleton (K[X] ⧸ (Submodule.span K[X] {(X - C μ) ^ 0})) :=
      finrank_zero_iff.1 hfin
    exact ⟨Basis.empty _, fun k => k.elim0⟩
  · have : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
    exact ⟨basisOfLinearIndependentOfCardEqFinrank hli (by simp [hfin]), by simp⟩

theorem dfinsupp_basis_apply {ι : Type*} [DecidableEq ι] {M : ι → Type*} {η : ι → Type*}
    [∀ i, AddCommGroup (M i)] [∀ i, Module K (M i)] (b : ∀ i, Basis (η i) K (M i)) (i : ι)
    (j : η i) : DFinsupp.basis b ⟨i, j⟩ = DFinsupp.single i (b i j) := by
  apply (DFinsupp.basis b).repr.injective
  rw [Basis.repr_self]
  symm
  change (sigmaFinsuppLequivDFinsupp K).symm (DFinsupp.mapRange.linearEquiv (fun i => (b i).repr)
    (DFinsupp.single i (b i j))) = _
  rw [LinearEquiv.symm_apply_eq]
  refine Eq.trans ?_ (sigmaFinsuppEquivDFinsupp_single _ _).symm
  simp

/-- First step: a basis made of cyclic strings `v, (f - μ) v, (f - μ)² v, …`. -/
theorem exists_strings [FiniteDimensional K V] (f : End K V) (hf : f.charpoly.Splits) :
    ∃ (ι : Type u) (_ : Fintype ι) (μ : ι → K) (n : ι → ℕ) (b : Basis (Σ i, Fin (n i)) K V),
      ∀ i (k : Fin (n i)), f (b ⟨i, k⟩) =
        μ i • b ⟨i, k⟩ + if h : (k : ℕ) + 1 < n i then b ⟨i, ⟨k + 1, h⟩⟩ else 0 := by
  classical
  have htors : Module.IsTorsion K[X] (AEval' f) := AEval.isTorsion_of_finiteDimensional K V f
  obtain ⟨ι, _, p, hp, e, ⟨φ⟩⟩ := Module.equiv_directSum_of_isTorsion htors
  have key : ∀ i, ∃ (μ : K) (b : Basis (Fin (e i)) K (K[X] ⧸ Submodule.span K[X] {p i ^ e i})),
      (∀ k, b k = Submodule.Quotient.mk ((X - C μ) ^ (k : ℕ))) ∧
      (Submodule.Quotient.mk ((X - C μ) ^ e i) : K[X] ⧸ Submodule.span K[X] {p i ^ e i}) = 0 := by
    intro i
    have h1 : ∃ μ, Submodule.span K[X] {p i ^ e i} = Submodule.span K[X] {(X - C μ) ^ e i} := by
      rcases Nat.eq_zero_or_pos (e i) with h0 | h0
      · exact ⟨0, by simp [h0]⟩
      have hdvd : p i ^ e i ∣ minpoly K f := by
        rw [← Ideal.mem_span_singleton, ← Ideal.submodule_span_eq, ← Submodule.Quotient.mk_eq_zero]
        have h2 : ∀ x : AEval' f, minpoly K f • x = 0 := fun x => by
          apply (AEval.of K V f).symm.injective
          rw [AEval.of_symm_smul, minpoly.aeval, zero_smul, map_zero]
        have h3 := congrArg φ (h2 (φ.symm (DirectSum.of (fun i => K[X] ⧸ Submodule.span K[X]
          {p i ^ e i}) i (Submodule.Quotient.mk 1))))
        rw [map_smul, LinearEquiv.apply_symm_apply, map_zero] at h3
        have h4 := congrArg (fun z => z i) h3
        simp only [DirectSum.smul_apply, DirectSum.of_eq_same, DirectSum.zero_apply] at h4
        rw [← Submodule.Quotient.mk_smul, smul_eq_mul, mul_one] at h4
        exact h4
      have hsp : (p i).Splits := hf.of_dvd (LinearMap.charpoly_monic f).ne_zero
        ((dvd_pow_self _ h0.ne').trans (hdvd.trans (LinearMap.minpoly_dvd_charpoly f)))
      obtain ⟨μ, hμ⟩ := exists_root_of_degree_eq_one (hsp.degree_eq_one_of_irreducible (hp i))
      refine ⟨μ, ?_⟩
      have h5 : Associated (X - C μ) (p i) :=
        (irreducible_X_sub_C μ).associated_of_dvd (hp i) (dvd_iff_isRoot.2 hμ)
      exact (Ideal.span_singleton_eq_span_singleton.2 (h5.pow_pow (n := e i))).symm
    obtain ⟨μ, hμ⟩ := h1
    refine ⟨μ, ?_⟩
    rw [hμ]
    obtain ⟨b, hb⟩ := exists_basis_quotient μ (e i)
    refine ⟨b, hb, ?_⟩
    rw [Submodule.Quotient.mk_eq_zero]
    exact Submodule.mem_span_singleton_self _
  choose μ b hb hb0 using key
  let L : (Π₀ i, K[X] ⧸ Submodule.span K[X] {p i ^ e i}) ≃ₗ[K] V :=
    (φ.symm.restrictScalars K).trans (AEval.of K V f).symm
  have hL : ∀ x, f (L x) = L ((X : K[X]) • x) := fun x => by
    have h1 : φ.symm ((X : K[X]) • x) = (X : K[X]) • φ.symm x := map_smul _ _ _
    change f ((AEval.of K V f).symm (φ.symm x)) = (AEval.of K V f).symm (φ.symm ((X : K[X]) • x))
    rw [h1, AEval.of_symm_X_smul]
    rfl
  refine ⟨ι, inferInstance, μ, e, (DFinsupp.basis b).map L, fun i k => ?_⟩
  have h1 : (X : K[X]) • (DFinsupp.single i (b i k) :
      Π₀ i, K[X] ⧸ Submodule.span K[X] {p i ^ e i}) = μ i • DFinsupp.single i (b i k) +
        DFinsupp.single i (Submodule.Quotient.mk ((X - C (μ i)) ^ ((k : ℕ) + 1))) := by
    rw [← DFinsupp.single_smul, ← DFinsupp.single_smul, ← DFinsupp.single_add, hb,
      ← Submodule.Quotient.mk_smul, ← Submodule.Quotient.mk_smul, ← Submodule.Quotient.mk_add]
    congr 2
    rw [smul_eq_C_mul, smul_eq_mul]
    ring
  simp only [Basis.map_apply, dfinsupp_basis_apply, hL, h1, map_add, map_smul]
  congr 1
  split_ifs with h
  · rw [hb]
  · have h2 : (k : ℕ) + 1 = e i := by omega
    rw [h2, hb0]; simp

/-- **Entry 8, Jordan normal form (existence).** Let `f` be an endomorphism of a finite-dimensional
vector space whose characteristic polynomial splits. Then there is a basis in which the matrix of
`f` is block diagonal with Jordan blocks `J_{n i}(μ i)`, all of positive size. -/
theorem exists_jordan_basis [FiniteDimensional K V] (f : End K V) (hf : f.charpoly.Splits) :
    ∃ (m : ℕ) (μ : Fin m → K) (n : Fin m → ℕ) (_ : ∀ i, 0 < n i)
      (b : Basis (Σ i, Fin (n i)) K V), IsJordanBasis f μ n b := by
  classical
  obtain ⟨ι, _, μ, n, b, hb⟩ := exists_strings f hf
  let g := (Fintype.equivFin {i // 0 < n i}).symm
  let E : (Σ j, Fin (n (g j))) → Σ i, Fin (n i) := fun x => ⟨g x.1, Fin.rev x.2⟩
  have hE : Function.Bijective E := by
    constructor
    · rintro ⟨i, k⟩ ⟨j, l⟩ h
      have h1 : (g i : ι) = g j := congrArg Sigma.fst h
      obtain rfl : i = j := g.injective (Subtype.ext h1)
      simpa [E] using h
    · rintro ⟨i, k⟩
      obtain ⟨j, hj⟩ := g.surjective ⟨i, k.pos⟩
      have h1 : (g j : ι) = i := congrArg Subtype.val hj
      subst h1
      exact ⟨⟨j, Fin.rev k⟩, by simp [E]⟩
  refine ⟨_, fun j => μ (g j), fun j => n (g j), fun j => (g j).2,
    b.reindex (Equiv.ofBijective E hE).symm, ?_⟩
  ext ⟨i, k⟩ ⟨j, l⟩
  have h2 : (b.reindex (Equiv.ofBijective E hE).symm) ⟨j, l⟩ = b ⟨g j, Fin.rev l⟩ := by
    simp [E]
  have h3 : ∀ v, (b.reindex (Equiv.ofBijective E hE).symm).repr v ⟨i, k⟩ =
    b.repr v ⟨g i, Fin.rev k⟩ := fun v => by simp [Basis.repr_reindex, E]
  rw [LinearMap.toMatrix_apply, h2, h3, hb]
  by_cases hij : i = j
  · subst hij
    rw [Matrix.blockDiagonal'_apply_eq]
    simp only [jordanBlock, Matrix.of_apply, map_add, map_smul, add_apply,
      smul_apply, Basis.repr_self, Finsupp.single_apply]
    have e1 : ((⟨g i, Fin.rev k⟩ : Σ i, Fin (n i)) = ⟨g i, Fin.rev l⟩) ↔ k = l := by
      simp
    have e2 : ∀ h, ((⟨g i, Fin.rev k⟩ : Σ i, Fin (n i)) = ⟨g i, ⟨(Fin.rev l : ℕ) + 1, h⟩⟩) ↔
        (k : ℕ) + 1 = l := by
      intro h
      have hk : (k : ℕ) < n (g i) := k.2
      have hl : (l : ℕ) < n (g i) := l.2
      simp only [Sigma.mk.injEq, heq_eq_eq, true_and, Fin.ext_iff, Fin.val_rev] at h ⊢
      omega
    by_cases hkl : k = l
    · subst hkl
      rw [ite_eq_left rfl, ite_eq_left rfl]
      split_ifs with h
      · simp only [Basis.repr_self, Finsupp.single_apply]
        rw [ite_eq_right (by rw [e2 h]; omega)]
        simp
      · simp
    · rw [ite_eq_right (mt e1.1 hkl), ite_eq_right hkl]
      split_ifs with h h5 h5
      · simp [Basis.repr_self, Finsupp.single_apply, (e2 h).2 h5]
      · simp only [Basis.repr_self, Finsupp.single_apply, ite_eq_right (mt (e2 h).1 h5)]
        simp
      · exfalso
        have hk : (k : ℕ) < n (g i) := k.2
        have hl : (l : ℕ) < n (g i) := l.2
        simp only [Fin.val_rev] at h
        omega
      · simp
  · rw [Matrix.blockDiagonal'_apply_ne _ _ _ hij]
    have h4 : (g i : ι) ≠ g j := fun h => hij (g.injective (Subtype.ext h))
    split_ifs <;> simp [h4.symm]

section Uniqueness

variable {f : End K V} {m : ℕ} {μ : Fin m → K} {n : Fin m → ℕ} {b : Basis (Σ i, Fin (n i)) K V}

theorem IsJordanBasis.repr_apply (h : IsJordanBasis f μ n b) (x : V) (i : Fin m) (j : Fin (n i)) :
    b.repr (f x) ⟨i, j⟩ = μ i * b.repr x ⟨i, j⟩ +
      if hj : (j : ℕ) + 1 < n i then b.repr x ⟨i, ⟨j + 1, hj⟩⟩ else 0 := by
  rw [← LinearMap.toMatrix_mulVec_repr b b f x, show LinearMap.toMatrix b b f = _ from h,
    Matrix.mulVec, dotProduct, Fintype.sum_sigma, Finset.sum_eq_single i]
  · simp only [Matrix.blockDiagonal'_apply_eq, jordanBlock, Matrix.of_apply]
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ j), ite_eq_left rfl]
    congr 1
    split_ifs with hj
    · rw [Finset.sum_eq_single ⟨j + 1, hj⟩]
      · rw [ite_eq_right (by simp [Fin.ext_iff]), ite_eq_left rfl, one_mul]
      · intro k hk hk'
        rw [ite_eq_right (Finset.ne_of_mem_erase hk).symm, ite_eq_right, zero_mul]
        intro h1; exact hk' (Fin.ext h1.symm)
      · intro h1; simp [Fin.ext_iff] at h1
    · refine Finset.sum_eq_zero fun k hk => ?_
      rw [ite_eq_right (Finset.ne_of_mem_erase hk).symm, ite_eq_right, zero_mul]
      have := k.2; omega
  · intro k _ hk
    refine Finset.sum_eq_zero fun l _ => ?_
    rw [Matrix.blockDiagonal'_apply_ne _ _ _ hk.symm, zero_mul]
  · simp

theorem IsJordanBasis.sub_repr_apply (h : IsJordanBasis f μ n b) (c : K) (x : V) (i : Fin m)
    (j : Fin (n i)) : b.repr ((f - algebraMap K (End K V) c) x) ⟨i, j⟩ =
      (μ i - c) * b.repr x ⟨i, j⟩ +
      if hj : (j : ℕ) + 1 < n i then b.repr x ⟨i, ⟨j + 1, hj⟩⟩ else 0 := by
  simp only [LinearMap.sub_apply, map_sub, Finsupp.sub_apply, h.repr_apply,
    Module.algebraMap_end_apply, map_smul, smul_apply, smul_eq_mul]
  ring

/-- On the blocks with eigenvalue `c`, `(f - c)^k` shifts coordinates by `k`. -/
theorem IsJordanBasis.pow_repr_eq (h : IsJordanBasis f μ n b) (k : ℕ) (x : V) (i : Fin m)
    (j : Fin (n i)) : b.repr (((f - algebraMap K (End K V) (μ i)) ^ k) x) ⟨i, j⟩ =
      if hj : (j : ℕ) + k < n i then b.repr x ⟨i, ⟨j + k, hj⟩⟩ else 0 := by
  induction k generalizing j with
  | zero => simp
  | succ k ih =>
    rw [pow_succ', mul_apply_eq_comp, h.sub_repr_apply, sub_self, zero_mul, zero_add]
    split_ifs with h1 h2 h2
    · rw [ih, dite_eq_left (by simp only; omega)]
      congr 3; simp; ring
    · rw [ih, dite_eq_right]
      simp only; omega
    · omega
    · rfl

/-- On the blocks with eigenvalue different from `c`, `f - c` is injective. -/
theorem IsJordanBasis.repr_eq_zero_of_pow (h : IsJordanBasis f μ n b) (c : K) (k : ℕ) (x : V)
    (i : Fin m) (hi : μ i ≠ c)
    (hx : ∀ j, b.repr (((f - algebraMap K (End K V) c) ^ k) x) ⟨i, j⟩ = 0) (j : Fin (n i)) :
    b.repr x ⟨i, j⟩ = 0 := by
  induction k generalizing j with
  | zero => simpa using hx j
  | succ k ih =>
    refine ih (fun j => ?_) j
    set y := ((f - algebraMap K (End K V) c) ^ k) x
    have hy : ∀ j, (μ i - c) * b.repr y ⟨i, j⟩ +
        (if hj : (j : ℕ) + 1 < n i then b.repr y ⟨i, ⟨j + 1, hj⟩⟩ else 0) = 0 := fun j => by
      rw [← h.sub_repr_apply]
      have := hx j
      rwa [pow_succ', mul_apply_eq_comp] at this
    have hsub : μ i - c ≠ 0 := sub_ne_zero.2 hi
    obtain ⟨d, hd⟩ : ∃ d, (j : ℕ) + d + 1 = n i := ⟨n i - j - 1, by have := j.2; omega⟩
    induction d generalizing j with
    | zero =>
      have := hy j
      rw [dite_eq_right (by omega), add_zero] at this
      exact (mul_eq_zero.1 this).resolve_left hsub
    | succ d ihd =>
      have := hy j
      rw [dite_eq_left (by omega), ihd ⟨j + 1, by omega⟩ (by simp only; omega), add_zero] at this
      exact (mul_eq_zero.1 this).resolve_left hsub

theorem IsJordanBasis.mem_ker_iff (h : IsJordanBasis f μ n b) (c : K) (k : ℕ) (x : V) :
    x ∈ LinearMap.ker ((f - algebraMap K (End K V) c) ^ k) ↔
      ∀ p : Σ i, Fin (n i), ¬ (μ p.1 = c ∧ (p.2 : ℕ) < k) → b.repr x p = 0 := by
  rw [LinearMap.mem_ker, ← b.repr.map_eq_zero_iff, Finsupp.ext_iff]
  constructor
  · rintro hx ⟨i, j⟩ hp
    by_cases hi : μ i = c
    · subst hi
      have hk : k ≤ j := by simpa using hp
      have := hx ⟨i, ⟨j - k, by omega⟩⟩
      rw [h.pow_repr_eq, dite_eq_left (by simp only; omega)] at this
      simpa [Nat.sub_add_cancel hk] using this
    · exact h.repr_eq_zero_of_pow c k x i hi (fun j => by simpa using hx ⟨i, j⟩) j
  · rintro hx ⟨i, j⟩
    by_cases hi : μ i = c
    · subst hi
      rw [h.pow_repr_eq]
      split_ifs with h1
      · exact hx _ (by simp)
      · rfl
    · have h0 : ∀ j, b.repr x ⟨i, j⟩ = 0 := fun j => hx _ (by simp [hi])
      have hz : ∀ k j, b.repr (((f - algebraMap K (End K V) c) ^ k) x) ⟨i, j⟩ = 0 := by
        intro k
        induction k with
        | zero => simpa using h0
        | succ k ih =>
          intro j
          rw [pow_succ', mul_apply_eq_comp, h.sub_repr_apply, ih]
          simp [ih]
      exact hz k j

theorem IsJordanBasis.finrank_ker (h : IsJordanBasis f μ n b) (c : K) (k : ℕ) :
    finrank K (LinearMap.ker ((f - algebraMap K (End K V) c) ^ k)) =
      Nat.card {p : Σ i, Fin (n i) // μ p.1 = c ∧ (p.2 : ℕ) < k} := by
  have h1 : LinearMap.ker ((f - algebraMap K (End K V) c) ^ k) = Submodule.span K
      (Set.range fun p : {p : Σ i, Fin (n i) // μ p.1 = c ∧ (p.2 : ℕ) < k} => b p) := by
    ext x
    have h2 : (Set.range fun p : {p : Σ i, Fin (n i) // μ p.1 = c ∧ (p.2 : ℕ) < k} => b p) =
        b '' {p | μ p.1 = c ∧ (p.2 : ℕ) < k} := by
      ext; simp
    rw [h.mem_ker_iff, h2, Basis.mem_span_image]
    constructor
    · intro hx p hp
      by_contra h3
      exact (Finsupp.mem_support_iff.1 hp) (hx p h3)
    · intro hx p hp
      by_contra h3
      exact hp (hx (Finsupp.mem_support_iff.2 h3))
  classical
  rw [h1, finrank_span_eq_card (b := fun p : {p : Σ i, Fin (n i) // μ p.1 = c ∧ (p.2 : ℕ) < k} => b p)
    (b.linearIndependent.comp _ Subtype.val_injective),
    Nat.card_eq_fintype_card]

theorem card_succ (μ : Fin m → K) (n : Fin m → ℕ) (c : K) (k : ℕ) :
    Nat.card {p : Σ i, Fin (n i) // μ p.1 = c ∧ (p.2 : ℕ) < k + 1} =
      Nat.card {p : Σ i, Fin (n i) // μ p.1 = c ∧ (p.2 : ℕ) < k} +
        Nat.card {i // μ i = c ∧ k < n i} := by
  rw [← Nat.card_sum]
  refine Nat.card_congr ⟨fun p => if h : (p.1.2 : ℕ) < k then .inl ⟨p.1, p.2.1, h⟩ else
    .inr ⟨p.1.1, p.2.1, by have := p.1.2.2; have := p.2.2; omega⟩,
    Sum.elim (fun p => ⟨p.1, p.2.1, by have := p.2.2; omega⟩)
      (fun i => ⟨⟨i.1, ⟨k, i.2.2⟩⟩, i.2.1, Nat.lt_succ_self k⟩), ?_, ?_⟩
  · rintro ⟨⟨i, j⟩, h1, h2⟩
    by_cases h : (j : ℕ) < k
    · simp [h]
    · have : (j : ℕ) = k := by simp only at h2; omega
      simp only [h, dite_eq_right, not_false_iff, Sum.elim_inr, Subtype.mk.injEq, Sigma.mk.injEq,
        heq_eq_eq, true_and]
      exact Fin.ext this.symm
  · rintro (⟨p, h1, h2⟩ | ⟨i, h1, h2⟩)
    · simp [h2]
    · simp

theorem card_gt (μ : Fin m → K) (n : Fin m → ℕ) (c : K) (k : ℕ) :
    Nat.card {i // μ i = c ∧ k < n i} =
      Nat.card {i // μ i = c ∧ k + 1 < n i} + Nat.card {i // (μ i, n i) = (c, k + 1)} := by
  classical
  rw [← Nat.card_sum]
  refine Nat.card_congr ((Equiv.sumCompl fun x : {i // μ i = c ∧ k < n i} => k + 1 < n x).symm.trans
    (Equiv.sumCongr ?_ ?_))
  · exact ⟨fun x => ⟨x.1.1, x.1.2.1, x.2⟩, fun x => ⟨⟨x.1, x.2.1, by have := x.2.2; omega⟩, x.2.2⟩,
      fun _ => rfl, fun _ => rfl⟩
  · exact ⟨fun x => ⟨x.1.1, by
      have h1 := x.1.2; have h2 : ¬ (k + 1 < n x.1.1) := x.2; rw [h1.1, show n x.1.1 = k + 1 by omega]⟩,
      fun x => ⟨⟨x.1, by have := Prod.ext_iff.1 x.2; exact ⟨this.1, Nat.lt_of_lt_of_eq (Nat.lt_succ_self k) this.2.symm⟩⟩, by
        have := Prod.ext_iff.1 x.2; simp only at this ⊢; omega⟩, fun _ => rfl, fun _ => rfl⟩

/-- **Entry 8, Jordan normal form (uniqueness).** If the matrices of `f` in two bases are both block
diagonal with Jordan blocks of positive size, then the blocks are the same up to a permutation. -/
theorem jordan_unique [FiniteDimensional K V] (h : IsJordanBasis f μ n b) (hn : ∀ i, 0 < n i)
    {m' : ℕ} {μ' : Fin m' → K} {n' : Fin m' → ℕ} {b' : Basis (Σ i, Fin (n' i)) K V}
    (h' : IsJordanBasis f μ' n' b') (hn' : ∀ i, 0 < n' i) :
    ∃ σ : Fin m ≃ Fin m', ∀ i, μ' (σ i) = μ i ∧ n' (σ i) = n i := by
  have h1 : ∀ c k, Nat.card {i // μ i = c ∧ k < n i} = Nat.card {i // μ' i = c ∧ k < n' i} := by
    intro c k
    have e1 := card_succ μ n c k
    have e2 := card_succ μ' n' c k
    rw [← h.finrank_ker, ← h.finrank_ker] at e1
    rw [← h'.finrank_ker, ← h'.finrank_ker] at e2
    omega
  have h2 : ∀ q : K × ℕ, Nat.card {i // (μ i, n i) = q} = Nat.card {i // (μ' i, n' i) = q} := by
    rintro ⟨c, k⟩
    rcases k with _ | k
    · have e1 : IsEmpty {i // (μ i, n i) = (c, 0)} :=
        ⟨fun x => (hn x.1).ne' (Prod.ext_iff.1 x.2).2⟩
      have e2 : IsEmpty {i // (μ' i, n' i) = (c, 0)} :=
        ⟨fun x => (hn' x.1).ne' (Prod.ext_iff.1 x.2).2⟩
      rw [Nat.card_of_isEmpty, Nat.card_of_isEmpty]
    · have e1 := card_gt μ n c k
      have e2 := card_gt μ' n' c k
      rw [h1, h1 c (k + 1)] at e1
      omega
  let e : ∀ q : K × ℕ, {i // (μ i, n i) = q} ≃ {i // (μ' i, n' i) = q} := fun q =>
    (Finite.card_eq.1 (h2 q)).some
  refine ⟨Equiv.ofFiberEquiv e, fun i => ?_⟩
  have := Equiv.ofFiberEquiv_map e i
  exact Prod.ext_iff.1 this

end Uniqueness

end Undergrad.Jordan

namespace Undergrad.Reduction

open Undergrad.Jordan

universe u v

variable {K : Type u} {V : Type v} [Field K] [AddCommGroup V] [Module K V] [FiniteDimensional K V]

/-- **Entry 6.** An endomorphism of a finite-dimensional space is triangularizable if its matrix in
some (ordered) basis is upper triangular. -/
def IsTriangularizable (f : End K V) : Prop :=
  ∃ b : Basis (Fin (finrank K V)) K V, (LinearMap.toMatrix b b f).IsUpperTriangular

/-- **Entry 5.** An endomorphism of a finite-dimensional space is diagonalizable if its matrix in
some basis is diagonal. -/
def IsDiagonalizable (f : End K V) : Prop :=
  ∃ b : Basis (Fin (finrank K V)) K V, (LinearMap.toMatrix b b f).IsDiag

/-- **Entry 6, triangularization.** An endomorphism of a finite-dimensional vector space is
triangularizable if and only if its characteristic polynomial splits into linear factors. -/
theorem isTriangularizable_iff_charpoly_splits (f : End K V) :
    IsTriangularizable f ↔ f.charpoly.Splits := by
  constructor
  · rintro ⟨b, hb⟩
    rw [← LinearMap.charpoly_toMatrix f b, Matrix.charpoly_of_isUpperTriangular _ hb]
    exact Splits.prod fun i _ => Splits.X_sub_C _
  · intro hf
    obtain ⟨m, μ, n, -, b, hb⟩ := exists_jordan_basis f hf
    let e : Fin (finrank K V) ≃o Σₗ i, Fin (n i) :=
      Fintype.orderIsoFinOfCardEq _ (by rw [finrank_eq_card_basis b]; rfl)
    refine ⟨b.reindex (toLex.trans e.symm.toEquiv), fun i j hij => ?_⟩
    have h1 : ∀ i, b.reindex (toLex.trans e.symm.toEquiv) i = b (ofLex (e i)) := fun i => by
      simp
    rw [LinearMap.toMatrix_apply, h1, Basis.repr_reindex_apply]
    have h2 : b.repr (f (b (ofLex (e j)))) (ofLex (e i)) =
        LinearMap.toMatrix b b f (ofLex (e i)) (ofLex (e j)) := by
      rw [LinearMap.toMatrix_apply]
    have h3 : e j < e i := e.strictMono hij
    refine Eq.trans ?_ (h2.trans ?_)
    · rfl
    rw [show LinearMap.toMatrix b b f = _ from hb]
    generalize e i = p at h3
    generalize e j = q at h3
    obtain ⟨i, k⟩ := p
    obtain ⟨j, l⟩ := q
    change Matrix.blockDiagonal' (fun i => jordanBlock (μ i) (n i)) ⟨i, k⟩ ⟨j, l⟩ = 0
    by_cases h : i = j
    · subst h
      have h4 : l < k := by
        rcases Sigma.Lex.lt_def.1 h3 with h5 | ⟨_, h5⟩
        · exact absurd h5 (lt_irrefl _)
        · exact h5
      rw [Matrix.blockDiagonal'_apply_eq, jordanBlock, Matrix.of_apply, ite_eq_right h4.ne', ite_eq_right]
      have : (l : ℕ) < k := h4
      omega
    · rw [Matrix.blockDiagonal'_apply_ne _ _ _ h]

/-- **Entry 6.** Over an algebraically closed field every endomorphism is triangularizable. -/
theorem isTriangularizable_of_isAlgClosed [IsAlgClosed K] (f : End K V) : IsTriangularizable f :=
  (isTriangularizable_iff_charpoly_splits f).2 (IsAlgClosed.splits _)

/-- **Entry 5, diagonalization.** For an endomorphism `f` of a finite-dimensional vector space the
following are equivalent: `f` is diagonalizable; `f` has a basis of eigenvectors; `V` is the sum of
the eigenspaces of `f`; the minimal polynomial of `f` splits with simple roots; some polynomial
which splits with simple roots annihilates `f`. -/
theorem isDiagonalizable_tfae (f : End K V) : List.TFAE
    [IsDiagonalizable f,
      ∃ b : Basis (Fin (finrank K V)) K V, ∀ i, ∃ μ, f.HasEigenvector μ (b i),
      ⨆ μ, f.eigenspace μ = ⊤,
      (minpoly K f).Splits ∧ (minpoly K f).Separable,
      ∃ p : K[X], p.Splits ∧ p.Separable ∧ aeval f p = 0] := by
  classical
  tfae_have 1 → 2 := by
    rintro ⟨b, hb⟩
    refine ⟨b, fun i => ⟨LinearMap.toMatrix b b f i i, Module.End.mem_eigenspace_iff.2 ?_,
      b.ne_zero i⟩⟩
    rw [← b.sum_repr (f (b i)), Finset.sum_eq_single i]
    · rw [LinearMap.toMatrix_apply]
    · intro j _ hj
      have : LinearMap.toMatrix b b f j i = 0 := hb hj
      rw [LinearMap.toMatrix_apply] at this
      rw [this, zero_smul]
    · simp
  tfae_have 2 → 1 := by
    rintro ⟨b, hb⟩
    refine ⟨b, fun i j hij => ?_⟩
    obtain ⟨μ, hμ⟩ := hb j
    rw [LinearMap.toMatrix_apply, hμ.apply_eq_smul]
    simp [Finsupp.single_apply, hij.symm]
  tfae_have 2 → 3 := by
    rintro ⟨b, hb⟩
    rw [eq_top_iff, ← b.span_eq, Submodule.span_le]
    rintro _ ⟨i, rfl⟩
    obtain ⟨μ, hμ⟩ := hb i
    exact Submodule.mem_iSup_of_mem μ hμ.1
  tfae_have 3 → 2 := by
    intro h
    have hint : DirectSum.IsInternal f.eigenspace := by
      rw [DirectSum.isInternal_submodule_iff_iSupIndep_and_iSup_eq_top]
      exact ⟨f.eigenspaces_iSupIndep, h⟩
    let B := hint.collectedBasis fun μ => finBasis K (f.eigenspace μ)
    have := FiniteDimensional.fintypeBasisIndex B
    let e := Fintype.equivFinOfCardEq (finrank_eq_card_basis B).symm
    refine ⟨B.reindex e, fun i => ⟨(e.symm i).1, ?_, Basis.ne_zero _ _⟩⟩
    rw [Basis.reindex_apply]
    exact hint.collectedBasis_mem _ _
  tfae_have 2 → 5 := by
    rintro ⟨b, hb⟩
    choose μ hμ using hb
    let s := Finset.univ.image μ
    refine ⟨∏ c ∈ s, (X - C c), Splits.prod fun i _ => Splits.X_sub_C _,
      separable_prod_X_sub_C_iff'.2 fun _ _ _ _ h => h, ?_⟩
    refine b.ext fun i => ?_
    rw [← Finset.prod_erase_mul s _ (Finset.mem_image_of_mem μ (Finset.mem_univ i)), map_mul,
      mul_apply_eq_comp]
    have : (aeval f (X - C (μ i))) (b i) = 0 := by
      simp [(hμ i).apply_eq_smul]
    rw [this, map_zero, LinearMap.zero_apply]
  tfae_have 5 → 4 := by
    rintro ⟨p, h1, h2, h3⟩
    have := minpoly.dvd K f h3
    exact ⟨h1.of_dvd h2.ne_zero this, h2.of_dvd this⟩
  tfae_have 4 → 3 := by
    rintro ⟨h1, h2⟩
    have hmon := minpoly.monic (Algebra.IsIntegral.isIntegral (R := K) f)
    have h0 := hmon.ne_zero
    have h3 : minpoly K f = ∏ c ∈ (minpoly K f).roots.toFinset, (X - C c) := by
      conv_lhs => rw [h1.eq_prod_roots_of_monic hmon]
      rw [Finset.prod, Multiset.toFinset_val, ((nodup_roots_iff_of_splits h0 h1).2 h2).dedup]
    have h4 : ∀ s : Finset K, LinearMap.ker (aeval f (∏ c ∈ s, (X - C c))) ≤
        ⨆ μ, f.eigenspace μ := by
      intro s
      induction s using Finset.induction_on with
      | empty => simp [Module.End.one_eq_id]
      | insert a s ha ih =>
        rw [Finset.prod_insert ha, ← sup_ker_aeval_eq_ker_aeval_mul_of_coprime]
        · refine sup_le (le_iSup_of_le a ?_) ih
          intro x hx
          simpa [Module.End.mem_eigenspace_iff, sub_eq_zero] using hx
        · exact IsCoprime.prod_right fun c hc =>
            isCoprime_X_sub_C_of_isUnit_sub (sub_ne_zero.2 (by rintro rfl; exact ha hc)).isUnit
    have h5 := h4 (minpoly K f).roots.toFinset
    rw [← h3, minpoly.aeval, LinearMap.ker_zero] at h5
    exact top_le_iff.1 h5
  tfae_finish

end Undergrad.Reduction
