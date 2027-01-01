import Mathlib

/-! # Partial fraction decomposition in `ℂ(X)` and `ℝ(X)` (entries 20 and 19) -/

open Polynomial

namespace Undergrad.PartialFractions

section General

variable {K ι : Type*} [Field K] [Fintype ι]

/-- A monic polynomial is the product of its monic irreducible factors `g i`, with multiplicity. -/
theorem eq_prod_pow_multiplicity {D : K[X]} (hD : D.Monic) {g : ι → K[X]}
    (hinj : Function.Injective g) (hmon : ∀ i, (g i).Monic) (hirr : ∀ i, Irreducible (g i))
    (hdvd : ∀ i, g i ∣ D) (hall : ∀ p : K[X], p.Monic → Irreducible p → p ∣ D → ∃ i, g i = p) :
    D = ∏ i, g i ^ multiplicity (g i) D := by
  classical
  have h0 := hD.ne_zero
  have h1 : (UniqueFactorizationMonoid.normalizedFactors D).prod = D := by
    rw [UniqueFactorizationMonoid.prod_normalizedFactors_eq h0, hD.normalize_eq_self]
  conv_lhs => rw [← h1, Finset.prod_multiset_count]
  symm
  refine Finset.prod_bij (fun i _ => g i) ?_ (fun _ _ _ _ h => hinj h) ?_ ?_
  · intro i _
    rw [Multiset.mem_toFinset, UniqueFactorizationMonoid.mem_normalizedFactors_iff' h0]
    exact ⟨hirr i, (hmon i).normalize_eq_self, hdvd i⟩
  · intro p hp
    rw [Multiset.mem_toFinset, UniqueFactorizationMonoid.mem_normalizedFactors_iff' h0] at hp
    have h2 : p.Monic := by
      rw [← hp.2.1]; exact monic_normalize hp.1.ne_zero
    obtain ⟨i, hi⟩ := hall p h2 hp.1 hp.2.2
    exact ⟨i, Finset.mem_univ _, hi⟩
  · intro i _
    rw [UniqueFactorizationMonoid.multiplicity_eq_count_normalizedFactors (hirr i),
      (hmon i).normalize_eq_self]

/-- Partial fraction decomposition over any field: existence and uniqueness, for the family `g i` of
all monic irreducible factors of the denominator, with multiplicities `n i`. -/
theorem existsUnique_general (F : RatFunc K) {g : ι → K[X]}
    (hinj : Function.Injective g) (hmon : ∀ i, (g i).Monic) (hirr : ∀ i, Irreducible (g i))
    (hdvd : ∀ i, g i ∣ F.denom)
    (hall : ∀ p : K[X], p.Monic → Irreducible p → p ∣ F.denom → ∃ i, g i = p)
    (n : ι → ℕ) (hn : ∀ i, n i = multiplicity (g i) F.denom) :
    ∃! d : K[X] × ((i : ι) → Fin (n i) → K[X]),
      (∀ i j, (d.2 i j).degree < (g i).degree) ∧
      F = algebraMap K[X] (RatFunc K) d.1 + ∑ i, ∑ j, algebraMap K[X] (RatFunc K) (d.2 i j) /
        algebraMap K[X] (RatFunc K) (g i) ^ ((j : ℕ) + 1) := by
  classical
  have hcop : Set.Pairwise ((Finset.univ : Finset ι) : Set ι) fun i j => IsCoprime (g i) (g j) := by
    intro i _ j _ hij
    refine (hirr i).isCoprime_or_dvd (g j) |>.resolve_right fun h => hij (hinj ?_)
    exact eq_of_monic_of_associated (hmon i) (hmon j) ((hirr i).associated_of_dvd (hirr j) h)
  have hgi : ∀ i ∈ (Finset.univ : Finset ι), (algebraMap K[X] (RatFunc K) (g i))⁻¹ *
      algebraMap K[X] (RatFunc K) (g i) = 1 := fun i _ =>
    inv_mul_cancel₀ (RatFunc.algebraMap_ne_zero (hmon i).ne_zero)
  have hF : F = algebraMap K[X] (RatFunc K) F.num *
      ∏ i, (algebraMap K[X] (RatFunc K) (g i))⁻¹ ^ n i := by
    conv_lhs => rw [← RatFunc.num_div_denom F]
    rw [div_eq_mul_inv]
    congr 1
    conv_lhs => rw [eq_prod_pow_multiplicity F.monic_denom hinj hmon hirr hdvd hall]
    simp [hn]
  obtain ⟨q, r, hr, hqr⟩ := mul_prod_pow_inverse_eq_quo_add_sum_rem_mul_pow_inverse
    F.num (fun i _ => hmon i) hcop n hgi
  rw [← hF] at hqr
  refine ⟨(q, r), ⟨fun i j => hr i (Finset.mem_univ _) j, ?_⟩, ?_⟩
  · simpa [div_eq_mul_inv] using hqr
  · rintro ⟨q', r'⟩ ⟨h1, h2⟩
    have h3 := quo_add_sum_rem_mul_pow_inverse_unique (K := RatFunc K) (fun i _ => hmon i) hcop hgi
      (q₁ := q') (q₂ := q) (r₁ := r') (r₂ := r) (fun i _ j => h1 i j) hr (by
        refine Eq.trans ?_ (h2.symm.trans hqr); simp [div_eq_mul_inv])
    exact Prod.ext h3.1 (funext fun i => h3.2 i (Finset.mem_univ _))

end General

theorem eq_C_of_degree_lt_one {K : Type*} [Field K] {p : K[X]} (h : p.degree < 1) :
    p = C (p.coeff 0) := by
  by_cases hp : p = 0
  · simp [hp]
  · refine eq_C_of_natDegree_eq_zero ?_
    rw [degree_eq_natDegree hp] at h
    exact Nat.lt_one_iff.1 (by exact_mod_cast h)

theorem multiplicity_X_sub_C {K : Type*} [Field K] {D : K[X]} (hD : D ≠ 0) (a : K) :
    D.rootMultiplicity a = multiplicity (X - C a) D := by
  classical
  rw [rootMultiplicity_eq_multiplicity, ite_eq_right hD]

/-- **Entry 20, partial fractions in `ℂ(X)`.** Let `F` be a complex rational function with denominator
`D` (in lowest terms). Then `F` can be written in exactly one way as
`F = q + ∑ a, ∑ j, c a j / (X - a) ^ (j + 1)`
where `q` is a polynomial, `a` runs over the roots of `D`, `0 ≤ j < m a` with `m a` the multiplicity
of `a`, and the `c a j` are complex constants. -/
theorem existsUnique_complex (F : RatFunc ℂ) :
    ∃! d : ℂ[X] × ((a : {a : ℂ // a ∈ F.denom.roots.toFinset}) →
        Fin (F.denom.rootMultiplicity a.1) → ℂ),
      F = algebraMap ℂ[X] (RatFunc ℂ) d.1 +
        ∑ a, ∑ j, RatFunc.C (d.2 a j) / (RatFunc.X - RatFunc.C a.1) ^ ((j : ℕ) + 1) := by
  have h0 := F.denom_ne_zero
  have key := existsUnique_general (ι := {a : ℂ // a ∈ F.denom.roots.toFinset}) F
    (g := fun a => X - C a.1)
    (fun a b h => Subtype.ext (by simpa using h)) (fun a => monic_X_sub_C _)
    (fun a => irreducible_X_sub_C _)
    (fun a => dvd_iff_isRoot.2 (mem_roots'.1 (Multiset.mem_toFinset.1 a.2)).2)
    (fun p hp hirr hdvd => by
      have hdeg := IsAlgClosed.degree_eq_one_of_irreducible ℂ hirr
      have h1 := hp.eq_X_add_C (natDegree_eq_of_degree_eq_some hdeg)
      have h2 : p = X - C (-p.coeff 0) := by rw [C_neg, sub_neg_eq_add]; exact h1
      refine ⟨⟨-p.coeff 0, ?_⟩, h2.symm⟩
      rw [h2] at hdvd
      simpa [h0] using dvd_iff_isRoot.1 hdvd)
    (fun a => F.denom.rootMultiplicity a.1) (fun a => multiplicity_X_sub_C h0 _)
  obtain ⟨⟨q, r⟩, ⟨h1, h2⟩, h3⟩ := key
  have hr : ∀ a j, r a j = C ((r a j).coeff 0) := fun a j => by
    refine eq_C_of_degree_lt_one ?_
    simpa using h1 a j
  refine ⟨(q, fun a j => (r a j).coeff 0), ?_, ?_⟩
  · have e : ∀ a j, algebraMap ℂ[X] (RatFunc ℂ) (r a j) /
        algebraMap ℂ[X] (RatFunc ℂ) (X - C a.1) ^ ((j : ℕ) + 1) =
        RatFunc.C ((r a j).coeff 0) / (RatFunc.X - RatFunc.C a.1) ^ ((j : ℕ) + 1) := fun a j => by
      conv_lhs => rw [hr a j]
      simp
    simp only [e] at h2
    exact h2
  · rintro ⟨q', c⟩ h
    have h4 := h3 (q', fun a j => C (c a j)) ⟨fun a j => by
      rw [degree_X_sub_C]; exact degree_C_lt, by
        simp only [map_sub, RatFunc.algebraMap_C, RatFunc.algebraMap_X]
        exact h⟩
    obtain ⟨rfl, h5⟩ := Prod.ext_iff.1 h4
    refine Prod.ext rfl ?_
    funext a j
    have := congrFun (congrFun h5 a) j
    dsimp only at this ⊢
    rw [← this, coeff_C_zero]

/-- The monic real quadratic polynomial `X² + b X + c`. -/
noncomputable def quad (p : ℝ × ℝ) : ℝ[X] := X ^ 2 + C p.1 * X + C p.2

theorem quad_monic (p : ℝ × ℝ) : (quad p).Monic := by unfold quad; monicity!

theorem quad_natDegree (p : ℝ × ℝ) : (quad p).natDegree = 2 := by unfold quad; compute_degree!

theorem quad_injective : Function.Injective quad := by
  intro p q h
  have h1 := congrArg (fun f : ℝ[X] => f.coeff 1) h
  have h0 := congrArg (fun f : ℝ[X] => f.coeff 0) h
  simp [quad, coeff_X, coeff_C] at h1 h0
  exact Prod.ext h1 h0

/-- `X² + b X + c` is irreducible over `ℝ` iff its discriminant is negative. -/
theorem quad_irreducible_iff (p : ℝ × ℝ) : Irreducible (quad p) ↔ p.1 ^ 2 < 4 * p.2 := by
  have h2 := quad_natDegree p
  constructor
  · intro h
    by_contra hd
    rw [not_lt] at hd
    have hs := Real.sq_sqrt (sub_nonneg.2 hd)
    have hroot : (quad p).IsRoot ((-p.1 + √(p.1 ^ 2 - 4 * p.2)) / 2) := by
      simp only [IsRoot, quad, eval_add, eval_pow, eval_X, eval_mul, eval_C]
      nlinarith
    have := natDegree_eq_of_degree_eq_some (degree_eq_one_of_irreducible_of_root h hroot)
    exact absurd (h2.symm.trans this) (by norm_num)
  · intro hd
    rw [(quad_monic p).irreducible_iff_roots_eq_zero_of_degree_le_three h2.ge (h2.le.trans (by norm_num))]
    rw [Multiset.eq_zero_iff_forall_notMem]
    intro x hx
    have := (mem_roots'.1 hx).2
    simp only [IsRoot, quad, eval_add, eval_pow, eval_X, eval_mul, eval_C] at this
    nlinarith [sq_nonneg (2 * x + p.1)]

theorem eq_quad_of_monic {g : ℝ[X]} (hg : g.Monic) (h : g.natDegree = 2) :
    g = quad (g.coeff 1, g.coeff 0) := by
  have h1 := g.as_sum_range_C_mul_X_pow
  have h2 : g.coeff 2 = 1 := by rw [← h]; exact hg
  rw [h] at h1
  conv_lhs => rw [h1]
  simp [Finset.sum_range_succ, h2, quad]
  ring

/-- The irreducible quadratic factors `X² + b X + c` of the denominator of `F` form a finite set. -/
noncomputable instance (F : RatFunc ℝ) :
    Fintype {p : ℝ × ℝ // p.1 ^ 2 < 4 * p.2 ∧ quad p ∣ F.denom} := by
  classical
  refine @Fintype.ofFinite _ (Finite.of_injective
    (β := {q // q ∈ (UniqueFactorizationMonoid.normalizedFactors F.denom).toFinset})
    (fun p => ⟨quad p.1, ?_⟩) ?_)
  · rw [Multiset.mem_toFinset,
      UniqueFactorizationMonoid.mem_normalizedFactors_iff' F.denom_ne_zero]
    exact ⟨(quad_irreducible_iff _).2 p.2.1, (quad_monic _).normalize_eq_self, p.2.2⟩
  · intro p q h
    exact Subtype.ext (quad_injective (congrArg Subtype.val h))

/-- **Entry 19, partial fractions in `ℝ(X)`.** Let `F` be a real rational function with denominator
`D` (in lowest terms). Then `F` can be written in exactly one way as
`F = q + ∑ a, ∑ j, c a j / (X - a) ^ (j + 1) + ∑ p, ∑ j, (u p j X + v p j) / (X² + b X + c) ^ (j + 1)`
where `q` is a polynomial, `a` runs over the real roots of `D`, `p = (b, c)` runs over the irreducible
quadratic factors `X² + b X + c` of `D` (`b² < 4c`), the exponents go up to the multiplicities of these
factors in `D`, and `c a j`, `u p j`, `v p j` are real constants. -/
theorem existsUnique_real (F : RatFunc ℝ) :
    ∃! d : ℝ[X] × ((a : {a : ℝ // a ∈ F.denom.roots.toFinset}) →
        Fin (F.denom.rootMultiplicity a.1) → ℝ) ×
        ((p : {p : ℝ × ℝ // p.1 ^ 2 < 4 * p.2 ∧ quad p ∣ F.denom}) →
          Fin (multiplicity (quad p.1) F.denom) → ℝ × ℝ),
      F = algebraMap ℝ[X] (RatFunc ℝ) d.1 +
        ∑ a, ∑ j, RatFunc.C (d.2.1 a j) / (RatFunc.X - RatFunc.C a.1) ^ ((j : ℕ) + 1) +
        ∑ p, ∑ j, (RatFunc.C (d.2.2 p j).1 * RatFunc.X + RatFunc.C (d.2.2 p j).2) /
          (RatFunc.X ^ 2 + RatFunc.C p.1.1 * RatFunc.X + RatFunc.C p.1.2) ^ ((j : ℕ) + 1) := by
  have h0 := F.denom_ne_zero
  let ι := {a : ℝ // a ∈ F.denom.roots.toFinset} ⊕
    {p : ℝ × ℝ // p.1 ^ 2 < 4 * p.2 ∧ quad p ∣ F.denom}
  let g : ι → ℝ[X] := Sum.elim (fun a => X - C a.1) (fun p => quad p.1)
  let n : ι → ℕ := Sum.elim (fun a => F.denom.rootMultiplicity a.1)
    (fun p => multiplicity (quad p.1) F.denom)
  have key := existsUnique_general (ι := ι) F (g := g)
    (by
      rintro (a | p) (b | q) h
      · exact congrArg _ (Subtype.ext (by simpa [g] using h))
      · have := congrArg natDegree h
        simp [g, quad_natDegree] at this
      · have := congrArg natDegree h
        simp [g, quad_natDegree] at this
      · exact congrArg _ (Subtype.ext (quad_injective h)))
    (by rintro (a | p); exacts [monic_X_sub_C _, quad_monic _])
    (by rintro (a | p); exacts [irreducible_X_sub_C _, (quad_irreducible_iff _).2 p.2.1])
    (by rintro (a | p); exacts [dvd_iff_isRoot.2 (mem_roots'.1 (Multiset.mem_toFinset.1 a.2)).2, p.2.2])
    (fun p hp hirr hdvd => by
      have h1 : p.natDegree = 1 ∨ p.natDegree = 2 := by
        have h2 := hirr.natDegree_le_two
        have h3 := hirr.natDegree_pos
        omega
      rcases h1 with h1 | h1
      · have h1 := hp.eq_X_add_C h1
        have h2 : p = X - C (-p.coeff 0) := by rw [C_neg, sub_neg_eq_add]; exact h1
        refine ⟨.inl ⟨-p.coeff 0, ?_⟩, h2.symm⟩
        rw [h2] at hdvd
        simpa [h0] using dvd_iff_isRoot.1 hdvd
      · have h2 := eq_quad_of_monic hp h1
        refine ⟨.inr ⟨(p.coeff 1, p.coeff 0), ?_, ?_⟩, h2.symm⟩
        · rw [← quad_irreducible_iff, ← h2]; exact hirr
        · rw [← h2]; exact hdvd)
    n (by rintro (a | p); exacts [multiplicity_X_sub_C h0 _, rfl])
  obtain ⟨⟨q, r⟩, ⟨h1, h2⟩, h3⟩ := key
  have hr : ∀ a j, r (.inl a) j = C ((r (.inl a) j).coeff 0) := fun a j => by
    refine eq_C_of_degree_lt_one ?_
    simpa [g] using h1 (.inl a) j
  have hr' : ∀ p j, r (.inr p) j = C ((r (.inr p) j).coeff 1) * X + C ((r (.inr p) j).coeff 0) :=
    fun p j => by
      refine eq_X_add_C_of_degree_le_one (Order.lt_succ_iff.1 ?_)
      have := h1 (.inr p) j
      rwa [show g (.inr p) = quad p.1 from rfl, degree_eq_natDegree (quad_monic _).ne_zero,
        quad_natDegree] at this
  rw [Fintype.sum_sum_type, ← add_assoc] at h2
  refine ⟨(q, fun a j => (r (.inl a) j).coeff 0,
    fun p j => ((r (.inr p) j).coeff 1, (r (.inr p) j).coeff 0)), ?_, ?_⟩
  · have e1 : ∀ a j, algebraMap ℝ[X] (RatFunc ℝ) (r (.inl a) j) /
        algebraMap ℝ[X] (RatFunc ℝ) (g (.inl a)) ^ ((j : ℕ) + 1) =
        RatFunc.C ((r (.inl a) j).coeff 0) / (RatFunc.X - RatFunc.C a.1) ^ ((j : ℕ) + 1) :=
      fun a j => by
        conv_lhs => rw [hr a j]
        simp [g]
    have e2 : ∀ p j, algebraMap ℝ[X] (RatFunc ℝ) (r (.inr p) j) /
        algebraMap ℝ[X] (RatFunc ℝ) (g (.inr p)) ^ ((j : ℕ) + 1) =
        (RatFunc.C ((r (.inr p) j).coeff 1) * RatFunc.X + RatFunc.C ((r (.inr p) j).coeff 0)) /
          (RatFunc.X ^ 2 + RatFunc.C p.1.1 * RatFunc.X + RatFunc.C p.1.2) ^ ((j : ℕ) + 1) :=
      fun p j => by
        conv_lhs => rw [hr' p j, show g (.inr p) = quad p.1 from rfl]
        simp [quad]
    simp only [e1, e2] at h2
    exact h2
  · rintro ⟨q', c, e⟩ h
    have h4 := h3 (q', fun i => match i with
      | .inl a => fun j => C (c a j)
      | .inr p => fun j => C (e p j).1 * X + C (e p j).2) ⟨by
        rintro (a | p) j
        · change (C (c a j)).degree < (X - C a.1).degree
          rw [degree_X_sub_C]; exact degree_C_lt
        · change (C (e p j).1 * X + C (e p j).2).degree < (quad p.1).degree
          rw [degree_eq_natDegree (quad_monic _).ne_zero, quad_natDegree]
          exact degree_linear_lt, by
        rw [Fintype.sum_sum_type, ← add_assoc]
        simp only [g, quad, Sum.elim_inl, Sum.elim_inr, map_sub, map_add, map_mul, map_pow,
          RatFunc.algebraMap_C, RatFunc.algebraMap_X]
        exact h⟩
    obtain ⟨rfl, h5⟩ := Prod.ext_iff.1 h4
    refine Prod.ext rfl (Prod.ext ?_ ?_)
    · funext a j
      have := congrFun (congrFun h5 (.inl a)) j
      dsimp only at this ⊢
      rw [← this, coeff_C_zero]
    · funext p j
      have := congrFun (congrFun h5 (.inr p)) j
      dsimp only at this ⊢
      rw [← this]
      simp [coeff_X, coeff_C]

end Undergrad.PartialFractions
