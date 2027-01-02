import Undergrad.AlgebraCharacters

/-! # Burnside's theorem on groups of order `p ^ a * q ^ b` -/

open Module Representation
open Undergrad.Characters

namespace Thousand.AlgebraBurnside

/-- If the average of finitely many roots of unity is an algebraic integer, then it is zero or all the
roots of unity are equal. -/
theorem average_integral {ι : Type*} [Fintype ι] [Nonempty ι] {N : ℕ} (hN : 0 < N) (μ : ι → ℂ)
    (hμ : ∀ i, μ i ^ N = 1) (h : IsIntegral ℤ ((∑ i, μ i) / Fintype.card ι)) :
    (∑ i, μ i) = 0 ∨ ∀ i j, μ i = μ j := by
  have hc : (0 : ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  have hint (i : ι) : IsIntegral ℚ (μ i) :=
    IsIntegral.of_pow hN (by rw [hμ]; exact isIntegral_one)
  let K := IntermediateField.adjoin ℚ (Set.range μ)
  have hfd : FiniteDimensional ℚ K := by
    have : Finite (Set.range μ) := Set.finite_range μ
    refine IntermediateField.finiteDimensional_adjoin ?_
    rintro _ ⟨i, rfl⟩; exact hint i
  have hnf : NumberField K := { to_charZero := inferInstance, to_finiteDimensional := hfd }
  let m (i : ι) : K := ⟨μ i, IntermediateField.subset_adjoin ℚ _ ⟨i, rfl⟩⟩
  have hm (i : ι) : m i ^ N = 1 := Subtype.ext (hμ i)
  let a : K := (∑ i, m i) / Fintype.card ι
  have ha : (a : ℂ) = (∑ i, μ i) / Fintype.card ι := by
    simp only [a, m]
    push_cast
    rfl
  have hai : IsIntegral ℤ a := by
    rw [← ha] at h
    exact (isIntegral_algHom_iff (K.val.restrictScalars ℤ) K.val.injective).1 h
  have hbound (φ : K →+* ℂ) : ‖φ a‖ ≤ 1 := by
    have h1 (i : ι) : ‖φ (m i)‖ = 1 :=
      Complex.norm_eq_one_of_pow_eq_one (n := N) (by rw [← map_pow, hm, map_one]) hN.ne'
    rw [map_div₀, map_natCast, norm_div, Complex.norm_natCast, div_le_one hc, map_sum]
    exact (norm_sum_le _ _).trans (by simp [h1])
  by_cases ha0 : a = 0
  · left
    rw [ha0] at ha
    have h2 := (div_eq_zero_iff.1 ha.symm)
    exact h2.resolve_right (by exact_mod_cast Fintype.card_ne_zero)
  right
  obtain ⟨k, hk, hak⟩ := NumberField.Embeddings.pow_eq_one_of_norm_le_one K ℂ ha0 hai hbound
  set α : ℂ := (a : ℂ) with hα
  have hα1 : ‖α‖ = 1 := Complex.norm_eq_one_of_pow_eq_one (n := k)
    (by rw [hα]; exact_mod_cast congrArg (Subtype.val : K → ℂ) hak) hk.ne'
  have hαα : (starRingEnd ℂ) α * α = 1 := by
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hα1]; simp
  have hn (i : ι) : ‖(starRingEnd ℂ) α * μ i‖ = 1 := by
    rw [norm_mul, RCLike.norm_conj, hα1, one_mul]
    exact Complex.norm_eq_one_of_pow_eq_one (hμ i) hN.ne'
  have hsum : ∑ i, ((starRingEnd ℂ) α * μ i).re = ∑ _i : ι, (1 : ℝ) := by
    rw [← Complex.re_sum, ← Finset.mul_sum]
    have h3 : ∑ i, μ i = Fintype.card ι * α := by
      rw [ha]; field_simp
    rw [h3, mul_left_comm, hαα]; simp
  have hle : ∀ i ∈ Finset.univ, ((starRingEnd ℂ) α * μ i).re ≤ 1 := fun i _ =>
    (Complex.re_le_norm _).trans (hn i).le
  have hre := (Finset.sum_eq_sum_iff_of_le hle).1 hsum
  have hall (i : ι) : μ i = α := by
    have h4 := hre i (Finset.mem_univ _)
    have h5 := hn i
    have h6 : (starRingEnd ℂ) α * μ i = 1 := by
      have h7 : Complex.normSq ((starRingEnd ℂ) α * μ i) = 1 := by
        rw [Complex.normSq_eq_norm_sq, h5]; norm_num
      rw [Complex.normSq_apply, h4] at h7
      refine Complex.ext (by simpa using h4) ?_
      have : ((starRingEnd ℂ) α * μ i).im * ((starRingEnd ℂ) α * μ i).im = 0 := by linarith
      simpa using this
    calc μ i = ((starRingEnd ℂ) α * α) * μ i := by rw [hαα, one_mul]
      _ = α * ((starRingEnd ℂ) α * μ i) := by ring
      _ = α := by rw [h6, mul_one]
  exact fun i j => by rw [hall i, hall j]

section Rep

variable {G : Type*} [Group G] [Fintype G] {V : Type*} [AddCommGroup V] [Module ℂ V]
  [FiniteDimensional ℂ V]

/-- Every `ρ g` is diagonalizable with roots of unity as eigenvalues. -/
theorem diagonal (ρ : Representation ℂ G V) (g : G) :
    ∃ (b : Basis (Fin (finrank ℂ V)) ℂ V) (μ : Fin (finrank ℂ V) → ℂ),
      (∀ i, ρ g (b i) = μ i • b i) ∧ ∀ i, μ i ^ orderOf g = 1 := by
  have hN : 0 < orderOf g := orderOf_pos g
  have h5 : ∃ p : Polynomial ℂ, p.Splits ∧ p.Separable ∧ Polynomial.aeval (ρ g) p = 0 := by
    refine ⟨Polynomial.X ^ orderOf g - Polynomial.C 1, IsAlgClosed.splits _,
      Polynomial.separable_X_pow_sub_C 1 (by exact_mod_cast hN.ne') one_ne_zero, ?_⟩
    rw [map_sub, map_pow, Polynomial.aeval_X, ← map_pow, pow_orderOf_eq_one]; simp
  obtain ⟨b, hb⟩ := ((Undergrad.Reduction.isDiagonalizable_tfae (ρ g)).out 5 2).1 h5
  choose μ hμ using hb
  refine ⟨b, μ, fun i => (hμ i).apply_eq_smul, fun i => ?_⟩
  have h := (hμ i).pow_apply (orderOf g)
  rw [← map_pow, pow_orderOf_eq_one, map_one, Module.End.one_apply] at h
  by_contra h2
  have h3 : (1 - μ i ^ orderOf g) • b i = 0 := by rw [sub_smul, ← h, one_smul, sub_self]
  rcases smul_eq_zero.1 h3 with h4 | h4
  · exact h2 (sub_eq_zero.1 h4).symm
  · exact b.ne_zero i h4

/-- For an irreducible representation of degree `n` and a conjugacy class with `c` elements that contains
`g`, the number `c * χ(g) / n` is an algebraic integer. -/
theorem class_integral (ρ : Representation ℂ G V) (hρ : ρ.IsIrreducible) (g : G) (s : Finset G)
    (hs : ∀ x, x ∈ s ↔ IsConj g x) :
    IsIntegral ℤ ((s.card : ℂ) * ρ.character g / finrank ℂ V) := by
  have hnt : Nontrivial V := by
    have : Nontrivial ρ.asModule := IsSimpleModule.nontrivial (MonoidAlgebra ℂ G) _
    exact this
  have hpos : (finrank ℂ V : ℂ) ≠ 0 := by exact_mod_cast (finrank_pos (R := ℂ) (M := V)).ne'
  let T : Module.End ℂ V := ∑ x ∈ s, ρ x
  have hT : IsIntegral ℤ T := by
    let Φ : MonoidAlgebra ℤ G →ₐ[ℤ] Module.End ℂ V := MonoidAlgebra.lift ℤ _ G ρ
    have h1 : Φ (∑ x ∈ s, MonoidAlgebra.single x 1) = T := by simp [Φ, T]
    rw [← h1]
    exact (IsIntegral.of_finite ℤ _).map Φ
  have hcomm (h : G) : T * ρ h = ρ h * T := by
    simp only [T, Finset.sum_mul, Finset.mul_sum, ← map_mul]
    refine Finset.sum_bij' (fun x _ => h⁻¹ * x * h) (fun x _ => h * x * h⁻¹) ?_ ?_ ?_ ?_ ?_
    · intro x hx
      rw [hs] at hx ⊢
      exact hx.trans (isConj_iff.2 ⟨h⁻¹, by group⟩)
    · intro x hx
      rw [hs] at hx ⊢
      exact hx.trans (isConj_iff.2 ⟨h, rfl⟩)
    · intro x _; group
    · intro x _; group
    · intro x _; congr 1; group
  let I : IntertwiningMap ρ ρ := ⟨T, fun h => hcomm h⟩
  obtain ⟨c, hc⟩ := (IsIrreducible.algebraMap_intertwiningMap_bijective_of_isAlgClosed (ρ := ρ)).2 I
  have hc' : T = algebraMap ℂ (Module.End ℂ V) c := by
    ext v
    exact (congrArg (fun J : IntertwiningMap ρ ρ => J.toLinearMap v) hc).symm
  have htr : (s.card : ℂ) * ρ.character g = finrank ℂ V * c := by
    have h1 := congrArg (LinearMap.trace ℂ V) hc'
    rw [Algebra.algebraMap_eq_smul_one, map_smul, LinearMap.trace_one, map_sum] at h1
    rw [smul_eq_mul, mul_comm] at h1
    rw [← h1, ← nsmul_eq_mul, ← Finset.sum_const]
    refine Finset.sum_congr rfl fun x hx => ?_
    obtain ⟨k, rfl⟩ := isConj_iff.1 ((hs x).1 hx)
    exact (ρ.char_conj g k).symm
  rw [htr, mul_div_cancel_left₀ _ hpos]
  rw [hc'] at hT
  exact (isIntegral_algHom_iff ((Algebra.ofId ℂ (Module.End ℂ V)).restrictScalars ℤ)
    (algebraMap ℂ (Module.End ℂ V)).injective).1 hT

/-- If the degree of an irreducible representation is coprime to the size of the class of `g`, then
`χ(g) = 0` or `ρ g` is a scalar. -/
theorem zero_or_scalar (ρ : Representation ℂ G V) (hρ : ρ.IsIrreducible) (g : G) (s : Finset G)
    (hs : ∀ x, x ∈ s ↔ IsConj g x) (hcop : Nat.Coprime s.card (finrank ℂ V)) :
    ρ.character g = 0 ∨ ∃ c : ℂ, ρ g = algebraMap ℂ (Module.End ℂ V) c := by
  have hnt : Nontrivial V := by
    have : Nontrivial ρ.asModule := IsSimpleModule.nontrivial (MonoidAlgebra ℂ G) _
    exact this
  have hnpos := finrank_pos (R := ℂ) (M := V)
  have hpos : (finrank ℂ V : ℂ) ≠ 0 := by exact_mod_cast hnpos.ne'
  have h1 : IsIntegral ℤ (ρ.character g / finrank ℂ V) := by
    have h2 := Nat.gcd_eq_gcd_ab s.card (finrank ℂ V)
    rw [hcop] at h2
    have h3 : (1 : ℂ) = s.card * (s.card.gcdA (finrank ℂ V) : ℤ) +
        finrank ℂ V * (s.card.gcdB (finrank ℂ V) : ℤ) := by exact_mod_cast h2
    have h4 : ρ.character g / finrank ℂ V =
        (s.card.gcdA (finrank ℂ V) : ℤ) * (s.card * ρ.character g / finrank ℂ V) +
        (s.card.gcdB (finrank ℂ V) : ℤ) * ρ.character g := by
      calc ρ.character g / finrank ℂ V = (1 : ℂ) * ρ.character g / finrank ℂ V := by rw [one_mul]
        _ = _ := by rw [h3]; field_simp
    rw [h4]
    exact ((isIntegral_algebraMap (x := (_ : ℤ))).mul (class_integral ρ hρ g s hs)).add
      ((isIntegral_algebraMap (x := (_ : ℤ))).mul (ρ.isIntegral_character g))
  obtain ⟨b, μ, hb, hμ⟩ := diagonal ρ g
  have htr : ρ.character g = ∑ i, μ i := by
    simp only [character, LinearMap.trace_eq_matrix_trace ℂ b, Matrix.trace, Matrix.diag_apply,
      LinearMap.toMatrix_apply, hb]
    simp
  have : Nonempty (Fin (finrank ℂ V)) := ⟨⟨0, hnpos⟩⟩
  rw [htr] at h1 ⊢
  refine (average_integral (orderOf_pos g) μ hμ (by simpa using h1)).imp id fun h => ?_
  refine ⟨μ ⟨0, hnpos⟩, b.ext fun i => ?_⟩
  rw [hb, h i ⟨0, hnpos⟩]; rfl

end Rep

section Class

variable {G : Type*} [Group G] [Fintype G]

/-- The constant function `1` is an irreducible character. -/
theorem isIrrChar_one : IsIrrChar (1 : G → ℂ) := by
  let ρ : Representation ℂ G ℂ := 1
  have h : ρ.character = 1 := by
    ext g; simp [ρ, character]
  rw [← h]
  refine isIrrChar_character ρ ((irreducible_iff_norm ρ).2 ?_)
  rw [h]; simp

/-- Column orthogonality for the first column: `∑ χ, χ(1) χ(g) = 0` for `g ≠ 1`. -/
theorem column [Fintype {χ : G → ℂ // IsIrrChar χ}] {g : G} (hg : g ≠ 1) :
    ∑ χ : {χ : G → ℂ // IsIrrChar χ}, χ.1 1 * χ.1 g = 0 := by
  classical
  let f : G → ℂ := fun x => if x = 1 then (Fintype.card G : ℂ) else 0
  let p : G → ℂ := ∑ χ : {χ : G → ℂ // IsIrrChar χ}, χ.1 1 • χ.1
  have hreal {χ : G → ℂ} (h : IsIrrChar χ) : (starRingEnd ℂ) (χ 1) = χ 1 := by
    obtain ⟨d, ρ, -, rfl⟩ := h
    rw [← character_inv, inv_one]
  have hf : f ∈ Undergrad.ClassFunctions.classFunction G ℂ := fun x h => by
    have : h * x * h⁻¹ = 1 ↔ x = 1 := by
      rw [mul_inv_eq_one, mul_eq_left]
    simp only [f, this]
  have hp : p ∈ Undergrad.ClassFunctions.classFunction G ℂ := Submodule.sum_mem _ fun χ _ =>
    Submodule.smul_mem _ _
      (by obtain ⟨_, d, ρ, -, rfl⟩ := χ; exact Undergrad.ClassFunctions.character_mem ρ)
  have h3 : f - p = 0 := eq_zero_of_orthogonal (Submodule.sub_mem _ hf hp) fun χ hχ => by
    have h4 : charInner χ f = χ 1 := by
      simp only [charInner, f, mul_ite, mul_zero, Finset.sum_ite_eq', Finset.mem_univ, if_true]
      rw [hreal hχ]
      have : (Fintype.card G : ℂ) ≠ 0 := by simp
      field_simp
    have h5 : charInner χ p = ∑ ψ : {χ : G → ℂ // IsIrrChar χ}, ψ.1 1 * charInner χ ψ.1 := by
      simp only [charInner, p, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun ψ _ => Finset.sum_congr rfl fun x _ => by ring
    have h6 : charInner χ (f - p) = charInner χ f - charInner χ p := by
      simp only [charInner, Pi.sub_apply, mul_sub, Finset.sum_sub_distrib]
    rw [h6, h4, h5]
    have h7 (ψ : {χ : G → ℂ // IsIrrChar χ}) : ψ.1 1 * charInner χ ψ.1 =
        if (⟨χ, hχ⟩ : {χ : G → ℂ // IsIrrChar χ}) = ψ then χ 1 else 0 := by
      rw [charInner_irr hχ ψ.2]
      by_cases h : χ = ψ.1
      · subst h; simp
      · rw [if_neg h, if_neg (fun h' => h (congrArg Subtype.val h')), mul_zero]
    simp [h7]
  have h8 := congrFun (sub_eq_zero.1 h3) g
  simp only [f, hg, if_false, p, Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at h8
  exact h8.symm

/-- In a finite simple group an element whose conjugacy class has prime power order is central. -/
theorem central_of_class_prime_pow [IsSimpleGroup G] {p k : ℕ} (hp : p.Prime) (g : G)
    (s : Finset G) (hs : ∀ x, x ∈ s ↔ IsConj g x) (hcard : s.card = p ^ k) :
    g ∈ Subgroup.center G := by
  classical
  by_cases hg : g = 1
  · rw [hg]; exact one_mem _
  have hfin : Finite {χ : G → ℂ // IsIrrChar χ} :=
    (irreducible_characters_orthonormal_basis (G := G)).2.1.finite
  have := Fintype.ofFinite {χ : G → ℂ // IsIrrChar χ}
  -- some nontrivial irreducible character has degree prime to `p` and does not vanish at `g`
  obtain ⟨χ, hχ, hχ1, hχg, hdeg⟩ : ∃ χ : G → ℂ, IsIrrChar χ ∧ χ ≠ 1 ∧ χ g ≠ 0 ∧
      ∀ m : ℕ, χ 1 ≠ p * m := by
    by_contra hc
    push Not at hc
    have h1 := column hg
    let o : {χ : G → ℂ // IsIrrChar χ} := ⟨1, isIrrChar_one⟩
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ o)] at h1
    have h2 (χ : {χ : G → ℂ // IsIrrChar χ}) : ∃ β : ℂ, IsIntegral ℤ β ∧
        (χ ≠ o → χ.1 1 * χ.1 g = p * β) := by
      obtain ⟨χ, hχ⟩ := χ
      by_cases h3 : χ = 1
      · exact ⟨0, isIntegral_zero, fun h => absurd (Subtype.ext h3) h⟩
      by_cases h4 : χ g = 0
      · exact ⟨0, isIntegral_zero, fun _ => by simp [h4]⟩
      obtain ⟨m, hm⟩ := hc χ hχ h3 h4
      refine ⟨m * χ g, ?_, fun _ => by simp only [hm]; ring⟩
      obtain ⟨d, ρ, -, rfl⟩ := hχ
      exact (isIntegral_natCast m).mul (ρ.isIntegral_character g)
    choose β hβ hβ' using h2
    have h3 : ∑ χ ∈ Finset.univ.erase o, χ.1 1 * χ.1 g = p * ∑ χ ∈ Finset.univ.erase o, β χ := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun χ h => hβ' χ (Finset.ne_of_mem_erase h)
    rw [h3] at h1
    have h4 : IsIntegral ℤ (∑ χ ∈ Finset.univ.erase o, β χ) := IsIntegral.sum _ fun χ _ => hβ χ
    have hp0 : (p : ℂ) ≠ 0 := by exact_mod_cast hp.ne_zero
    have h5 : ∑ χ ∈ Finset.univ.erase o, β χ = ((-1 / p : ℚ) : ℂ) := by
      have h6 : (1 : ℂ) + p * ∑ χ ∈ Finset.univ.erase o, β χ = 0 := by simpa [o] using h1
      push_cast
      field_simp
      linear_combination h6
    rw [h5, isIntegral_ratCast_iff] at h4
    obtain ⟨z, hz⟩ := IsIntegrallyClosed.isIntegral_iff.1 h4
    have hp0' : (p : ℚ) ≠ 0 := by exact_mod_cast hp.ne_zero
    have h6 : (z : ℚ) * p = -1 := by
      have : (z : ℚ) = -1 / p := by simpa using hz
      rw [this]; field_simp
    have h7 : z * p = -1 := by exact_mod_cast h6
    have h8 : (p : ℤ) ∣ 1 := ⟨-z, by linarith⟩
    exact hp.one_lt.ne' (by exact_mod_cast Int.eq_one_of_dvd_one (by positivity) h8)
  obtain ⟨d, ρ, hρ, rfl⟩ := hχ
  have hd1 : ρ.character 1 = d := by simp
  have hcop : Nat.Coprime s.card (finrank ℂ (Fin d → ℂ)) := by
    rw [hcard, finrank_fin_fun]
    refine Nat.Coprime.pow_left _ ((Nat.Prime.coprime_iff_not_dvd hp).2 ?_)
    rintro ⟨m, rfl⟩
    exact hdeg m (by rw [hd1]; push_cast; ring)
  obtain ⟨c, hc⟩ := (zero_or_scalar ρ hρ g s hs hcop).resolve_left hχg
  have hker : ρ.ker = ⊥ := by
    refine (IsSimpleGroup.eq_bot_or_eq_top_of_normal ρ.ker).resolve_right fun htop => ?_
    have h1 (x : G) : ρ x = 1 := by
      have : x ∈ ρ.ker := htop ▸ Subgroup.mem_top x
      exact MonoidHom.mem_ker.1 this
    have h2 (x : G) : ρ.character x = d := by rw [← hd1, character, character, h1, h1]
    have h3 := (irreducible_iff_norm ρ).1 hρ
    simp only [h2, Finset.sum_const, Finset.card_univ, nsmul_eq_mul] at h3
    have h4 : (Fintype.card G : ℂ) ≠ 0 := by simp
    have h5 : (d : ℂ) * d = 1 := mul_left_cancel₀ h4 (by rw [h3, mul_one])
    have h6 : d * d = 1 := by exact_mod_cast h5
    have h7 : d = 1 := Nat.eq_one_of_mul_eq_one_left h6
    exact hχ1 (funext fun x => by rw [h2, h7]; simp)
  rw [Subgroup.mem_center_iff]
  intro h
  have hinj := (MonoidHom.ker_eq_bot_iff ρ).1 hker
  apply hinj
  rw [map_mul, map_mul, hc]
  exact (Algebra.commutes c (ρ h)).symm

end Class

/-- The number of conjugates of `g` is the index of its centralizer. -/
theorem card_class {G : Type*} [Group G] [Fintype G] (g : G) (s : Finset G)
    (hs : ∀ x, x ∈ s ↔ IsConj g x) : s.card = (Subgroup.centralizer {g}).index := by
  have h1 : MulAction.orbit (ConjAct G) g = ↑s := Set.ext fun x => by
    rw [ConjAct.mem_orbit_conjAct, isConj_comm, ← hs]; rfl
  have h2 := MulAction.index_stabilizer (ConjAct G) g
  rw [h1, Set.ncard_coe_finset] at h2
  have h3 := (Subgroup.centralizer {g}).index_mul_card
  have h4 := (MulAction.stabilizer (ConjAct G) g).index_mul_card
  rw [Subgroup.nat_card_centralizer_nat_card_stabilizer] at h3
  rw [h2] at h4
  exact Nat.eq_of_mul_eq_mul_right Nat.card_pos (h4.trans h3.symm)

universe u

/-- Q1996305, **Burnside's theorem**: every finite group of order `p ^ a * q ^ b`, where `p` and `q` are
prime numbers, is solvable. -/
theorem burnside {p q : ℕ} (hp : p.Prime) (hq : q.Prime) (a b : ℕ) (G : Type u) [Group G] [Finite G]
    (hG : Nat.card G = p ^ a * q ^ b) : Group.IsSolvable G := by
  suffices H : ∀ n : ℕ, ∀ (G : Type u) [Group G] [Finite G], Nat.card G = n → n ∣ p ^ a * q ^ b →
      Group.IsSolvable G from H _ G rfl (by rw [hG])
  clear hG
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro G _ _ hn hdvd
  have hpf : Fact p.Prime := ⟨hp⟩
  have hqf : Fact q.Prime := ⟨hq⟩
  rcases subsingleton_or_nontrivial G with hsub | hnt
  · infer_instance
  by_cases hsimple : IsSimpleGroup G
  swap
  · -- a proper nontrivial normal subgroup
    obtain ⟨N, hN, hN0, hN1⟩ : ∃ N : Subgroup G, N.Normal ∧ N ≠ ⊥ ∧ N ≠ ⊤ := by
      by_contra hc
      push Not at hc
      exact hsimple { eq_bot_or_eq_top_of_normal := fun N hN => or_iff_not_imp_left.2 (hc N hN) }
    have hmul := N.card_mul_index
    have h1 : Nat.card N < n := by
      rw [← hn]
      exact lt_of_le_of_ne (Nat.le_of_dvd Nat.card_pos N.card_subgroup_dvd_card)
        fun h => hN1 (Subgroup.eq_top_of_card_eq N h)
    have h2 : Nat.card (G ⧸ N) < n := by
      rw [← hn, ← hmul]
      change N.index < _
      have h3 : 1 < Nat.card N := by
        have := (Subgroup.one_lt_card_iff_ne_bot N).2 hN0
        exact this
      have h4 : 0 < N.index := Nat.pos_of_ne_zero Subgroup.index_ne_zero_of_finite
      nlinarith
    have h3 := ih _ h1 N rfl ((N.card_subgroup_dvd_card.trans hn.dvd).trans hdvd)
    have h4 := ih _ h2 (G ⧸ N) rfl ((N.index_dvd_card.trans hn.dvd).trans hdvd)
    exact Group.isSolvable_of_subgroup_quotient N
  by_cases hqd : q ∣ n
  swap
  · have h1 : n ∣ p ^ a := (((Nat.Prime.coprime_iff_not_dvd hq).2 hqd).symm.pow_right b).dvd_of_dvd_mul_right hdvd
    obtain ⟨k, -, hk⟩ := (Nat.dvd_prime_pow hp).1 h1
    have h2 : IsPGroup p G := IsPGroup.of_card (hn.trans hk)
    have := h2.isNilpotent
    infer_instance
  let Q : Sylow q G := default
  have hQ : Nontrivial Q := by
    have : Nontrivial (Q : Subgroup G) := by
      rw [Subgroup.nontrivial_iff_ne_bot]
      exact Q.ne_bot_of_dvd_card (hn ▸ hqd)
    exact this
  obtain ⟨⟨z, hz⟩, hz1⟩ := @exists_ne _ Q.isPGroup'.center_nontrivial (1 : Subgroup.center Q)
  let g : G := (z : (Q : Subgroup G))
  have hg1 : g ≠ 1 := fun h => hz1 (Subtype.ext (Subtype.ext h))
  have hle : (Q : Subgroup G) ≤ Subgroup.centralizer {g} := by
    intro x hx
    rw [Subgroup.mem_centralizer_singleton_iff]
    exact congrArg Subtype.val (Subgroup.mem_center_iff.1 hz ⟨x, hx⟩)
  have hidx : (Subgroup.centralizer {g}).index ∣ p ^ a := by
    refine (Subgroup.index_dvd_of_le hle).trans ?_
    have h1 : (Q : Subgroup G).index ∣ p ^ a * q ^ b :=
      ((Q : Subgroup G).index_dvd_card.trans hn.dvd).trans hdvd
    exact (((Nat.Prime.coprime_iff_not_dvd hq).2 Q.not_dvd_index).symm.pow_right b).dvd_of_dvd_mul_right h1
  obtain ⟨k, -, hk⟩ := (Nat.dvd_prime_pow hp).1 hidx
  classical
  have := Fintype.ofFinite G
  have hs : ∀ x, x ∈ Finset.univ.filter (IsConj g) ↔ IsConj g x := by simp
  have hcen := central_of_class_prime_pow hp g _ hs ((card_class g _ hs).trans hk)
  have htop : Subgroup.center G = ⊤ :=
    (IsSimpleGroup.eq_bot_or_eq_top_of_normal (Subgroup.center G)).resolve_left fun h => by
      rw [h] at hcen; exact hg1 (Subgroup.mem_bot.1 hcen)
  refine Group.isSolvable_of_comm fun x y => ?_
  exact Subgroup.mem_center_iff.1 (htop ▸ Subgroup.mem_top y) x

end Thousand.AlgebraBurnside
