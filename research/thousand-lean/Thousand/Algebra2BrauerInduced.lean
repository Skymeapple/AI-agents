import Undergrad.AlgebraCharacters

/-! # Brauer's theorem on induced characters

The proof of Goldschmidt and Isaacs: the span of the induced characters over a ring that contains the roots of
unity contains the constant function `1`. Characters of nilpotent groups are induced from linear ones. -/

open Module Representation Undergrad.ClassFunctions Undergrad.Characters
open scoped ComplexConjugate commutatorElement

universe u

namespace Thousand.Algebra2BrauerInduced

section induction

variable {G K L : Type u} [Group G] [Group K] [Group L] [Fintype G] [Fintype K] [Fintype L]

open scoped Classical in
/-- Induction of functions along a homomorphism. -/
noncomputable def ind (φ : K →* G) (f : K → ℂ) (g : G) : ℂ :=
  (Fintype.card K : ℂ)⁻¹ * ∑ x : G, ∑ k : K, if φ k = x⁻¹ * g * x then f k else 0

theorem ind_zero (φ : K →* G) : ind φ 0 = 0 := by
  funext g; simp [ind]

theorem ind_add (φ : K →* G) (f f' : K → ℂ) : ind φ (f + f') = ind φ f + ind φ f' := by
  funext g
  simp only [ind, Pi.add_apply, ← mul_add, ← Finset.sum_add_distrib]
  congr 1
  refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun k _ => ?_
  split_ifs <;> simp

theorem ind_smul (φ : K →* G) (c : ℂ) (f : K → ℂ) : ind φ (c • f) = c • ind φ f := by
  funext g
  simp only [ind, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun k _ => ?_
  split_ifs
  · ring
  · simp

theorem class_conj {h : G → ℂ} (hh : h ∈ classFunction G ℂ) (x g : G) : h (x⁻¹ * g * x) = h g := by
  have := hh g x⁻¹
  rwa [inv_inv] at this

theorem ind_mul (φ : K →* G) (f : K → ℂ) {h : G → ℂ} (hh : h ∈ classFunction G ℂ) :
    h * ind φ f = ind φ ((h ∘ φ) * f) := by
  funext g
  simp only [ind, Pi.mul_apply, Function.comp_apply]
  rw [mul_left_comm, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  split_ifs with hk
  · rw [hk, class_conj hh]
  · rw [mul_zero]

theorem ind_class (φ : K →* G) (f : K → ℂ) : ind φ f ∈ classFunction G ℂ := by
  intro g h
  simp only [ind]
  congr 1
  rw [← Equiv.sum_comp (Equiv.mulLeft h)]
  refine Finset.sum_congr rfl fun x _ => Finset.sum_congr rfl fun k _ => ?_
  rw [Equiv.coe_mulLeft, show (h * x)⁻¹ * (h * g * h⁻¹) * (h * x) = x⁻¹ * g * x by group]

theorem card_ne (K : Type*) [Group K] [Fintype K] : (Fintype.card K : ℂ) ≠ 0 := by
  exact_mod_cast Fintype.card_ne_zero

/-- Induction in stages. -/
theorem ind_ind (φ : K →* G) (ψ : L →* K) (f : L → ℂ) : ind φ (ind ψ f) = ind (φ.comp ψ) f := by
  classical
  funext g
  have h1 (y : K) : ∑ x : G, ∑ k : K, ∑ l : L, (if φ k = x⁻¹ * g * x then
      (if ψ l = y⁻¹ * k * y then f l else 0) else 0) =
      ∑ x : G, ∑ l : L, if φ (ψ l) = x⁻¹ * g * x then f l else 0 := by
    rw [← Equiv.sum_comp (Equiv.mulRight (φ y)⁻¹)]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun l _ => ?_
    rw [Finset.sum_eq_single (y * ψ l * y⁻¹)]
    · rw [if_pos (c := ψ l = _) (by group)]
      refine if_congr ?_ rfl rfl
      rw [Equiv.coe_mulRight, map_mul, map_mul, map_inv]
      change _ = (x * (φ y)⁻¹)⁻¹ * g * (x * (φ y)⁻¹) ↔ _
      rw [show (x * (φ y)⁻¹)⁻¹ * g * (x * (φ y)⁻¹) = φ y * (x⁻¹ * g * x) * (φ y)⁻¹ by group]
      rw [mul_left_inj, mul_right_inj]
    · intro k _ hk
      rw [if_neg (c := ψ l = _), ite_self]
      rintro h
      exact hk (by rw [h]; group)
    · simp
  simp only [ind, MonoidHom.comp_apply]
  have h2 : ∑ x : G, ∑ k : K, (if φ k = x⁻¹ * g * x then
      (Fintype.card L : ℂ)⁻¹ * ∑ y : K, ∑ l : L, (if ψ l = y⁻¹ * k * y then f l else 0) else 0) =
      (Fintype.card L : ℂ)⁻¹ * ∑ y : K, ∑ x : G, ∑ k : K, ∑ l : L, (if φ k = x⁻¹ * g * x then
      (if ψ l = y⁻¹ * k * y then f l else 0) else 0) := by
    rw [Finset.sum_comm (s := (Finset.univ : Finset K)) (t := (Finset.univ : Finset G)), Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.sum_comm, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    split_ifs
    · rfl
    · simp
  rw [h2, Finset.sum_congr rfl fun y _ => h1 y, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  have := card_ne K
  field_simp

theorem ind_equiv (φ : K →* G) (e : L ≃* K) (f : K → ℂ) : ind (φ.comp e.toMonoidHom) (f ∘ e) = ind φ f := by
  classical
  funext g
  simp only [ind, Fintype.card_congr e.toEquiv]
  congr 1
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [← Equiv.sum_comp e.toEquiv]
  rfl

/-- Frobenius reciprocity. -/
theorem frobenius (φ : K →* G) (f : K → ℂ) {h : G → ℂ} (hh : h ∈ classFunction G ℂ) :
    charInner h (ind φ f) = charInner (h ∘ φ) f := by
  classical
  have h1 : ∑ g, conj (h g) * ∑ x : G, ∑ k : K, (if φ k = x⁻¹ * g * x then f k else 0) =
      ∑ x : G, ∑ k : K, conj (h (φ k)) * f k := by
    simp only [Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun x _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Finset.sum_eq_single (x * φ k * x⁻¹)]
    · rw [if_pos (by group), hh]
    · intro g _ hg
      rw [if_neg, mul_zero]
      rintro h; exact hg (by rw [h]; group)
    · simp
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul] at h1
  simp only [charInner, ind, Function.comp_apply]
  have h2 : ∑ g, conj (h g) * ((Fintype.card K : ℂ)⁻¹ * ∑ x : G, ∑ k : K, (if φ k = x⁻¹ * g * x then f k else 0)) =
      (Fintype.card K : ℂ)⁻¹ * ∑ g, conj (h g) * ∑ x : G, ∑ k : K, (if φ k = x⁻¹ * g * x then f k else 0) := by
    rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun g _ => by ring
  rw [h2, h1]
  have := card_ne G
  field_simp

end induction

section characters

variable {G : Type u} [Group G] [Fintype G]

/-- The characters of finite-dimensional complex representations. -/
def Ch (G : Type u) [Group G] : Set (G → ℂ) :=
  {χ | ∃ (d : ℕ) (ρ : Representation ℂ G (Fin d → ℂ)), ρ.character = χ}

theorem character_mem_Ch {V : Type*} [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : Representation ℂ G V) : ρ.character ∈ Ch G := by
  let e : V ≃ₗ[ℂ] (Fin (finrank ℂ V) → ℂ) := (finBasis ℂ V).equivFun
  refine ⟨_, (e.conjAlgEquiv ℂ : End ℂ V →* End ℂ (Fin (finrank ℂ V) → ℂ)).comp ρ, ?_⟩
  ext g
  exact LinearMap.trace_conj' (ρ g) e

theorem ch_class {χ : G → ℂ} (h : χ ∈ Ch G) : χ ∈ classFunction G ℂ := by
  obtain ⟨d, ρ, rfl⟩ := h; exact character_mem ρ

theorem irr_ch {χ : G → ℂ} (h : IsIrrChar χ) : χ ∈ Ch G := by
  obtain ⟨d, ρ, -, rfl⟩ := h; exact ⟨d, ρ, rfl⟩

theorem Ch.comp {K : Type u} [Group K] [Fintype K] {χ : G → ℂ} (h : χ ∈ Ch G) (φ : K →* G) : χ ∘ φ ∈ Ch K := by
  obtain ⟨d, ρ, rfl⟩ := h; exact ⟨d, ρ.comp φ, rfl⟩

theorem Ch.mul {χ ψ : G → ℂ} (h : χ ∈ Ch G) (h' : ψ ∈ Ch G) : χ * ψ ∈ Ch G := by
  obtain ⟨d, ρ, rfl⟩ := h
  obtain ⟨d', σ, rfl⟩ := h'
  rw [← char_tensor]; exact character_mem_Ch _

theorem Ch.add {χ ψ : G → ℂ} (h : χ ∈ Ch G) (h' : ψ ∈ Ch G) : χ + ψ ∈ Ch G := by
  obtain ⟨d, ρ, rfl⟩ := h
  obtain ⟨d', σ, rfl⟩ := h'
  let τ : Representation ℂ G ((Fin d → ℂ) × (Fin d' → ℂ)) :=
    { toFun := fun g => LinearMap.prodMap (ρ g) (σ g)
      map_one' := by ext <;> simp
      map_mul' := fun g h => by ext <;> simp }
  have : τ.character = ρ.character + σ.character := by
    funext g; exact LinearMap.trace_prodMap' _ _
  rw [← this]; exact character_mem_Ch _

theorem Ch.zero : (0 : G → ℂ) ∈ Ch G :=
  ⟨0, 1, by funext g; simp [character, LinearMap.trace_eq_matrix_trace ℂ (Pi.basisFun ℂ (Fin 0)), Matrix.trace]⟩

/-- Linear characters. -/
theorem linear_mem (l : G →* ℂˣ) : (fun g => (l g : ℂ)) ∈ Ch G := by
  let τ : Representation ℂ G ℂ :=
    { toFun := fun g => (l g : ℂ) • LinearMap.id
      map_one' := by ext; simp
      map_mul' := fun g h => by ext; simp [mul_comm] }
  have : τ.character = fun g => (l g : ℂ) := by
    funext g; simp [character, τ]
  rw [← this]; exact character_mem_Ch _

theorem one_mem_Ch : (1 : G → ℂ) ∈ Ch G := by
  have := linear_mem (1 : G →* ℂˣ)
  exact this

/-- The inner products of characters are natural numbers. -/
theorem inner_nat {χ ψ : G → ℂ} (h : χ ∈ Ch G) (h' : ψ ∈ Ch G) : ∃ n : ℕ, charInner χ ψ = n := by
  obtain ⟨d, ρ, rfl⟩ := h
  obtain ⟨d', σ, rfl⟩ := h'
  have h0 : (Nat.card G : ℂ) ≠ 0 := by simp
  have : Invertible (Nat.card G : ℂ) := invertibleOfNonzero h0
  refine ⟨_, Eq.trans ?_ (card_inv_mul_sum_char_mul_char_eq_finrank ρ σ)⟩
  rw [charInner, Nat.card_eq_fintype_card]
  congr 1
  exact Finset.sum_congr rfl fun g _ => by rw [character_inv, mul_comm]

/-- The inner product as a linear map. -/
noncomputable def innerL (f : G → ℂ) : (G → ℂ) →ₗ[ℂ] ℂ where
  toFun := charInner f
  map_add' g h := by simp only [charInner, Pi.add_apply, mul_add, Finset.sum_add_distrib]
  map_smul' c g := by
    simp only [charInner, Pi.smul_apply, smul_eq_mul, Finset.mul_sum, RingHom.id_apply]
    exact Finset.sum_congr rfl fun x _ => by ring

theorem innerL_apply (f g : G → ℂ) : innerL f g = charInner f g := rfl

/-- Class functions are determined by the inner products with the irreducible characters. -/
theorem class_ext {f f' : G → ℂ} (hf : f ∈ classFunction G ℂ) (hf' : f' ∈ classFunction G ℂ)
    (h : ∀ χ, IsIrrChar χ → charInner χ f = charInner χ f') : f = f' := by
  refine sub_eq_zero.1 (eq_zero_of_orthogonal (Submodule.sub_mem _ hf hf') fun χ hχ => ?_)
  rw [← innerL_apply, map_sub, innerL_apply, innerL_apply, h χ hχ, sub_self]

/-- A class function with natural numbers as inner products is a sum of irreducible characters. -/
theorem mem_closure_irr {f : G → ℂ} (hf : f ∈ classFunction G ℂ)
    (h : ∀ χ, IsIrrChar χ → ∃ n : ℕ, charInner χ f = n) :
    f ∈ AddSubmonoid.closure {χ : G → ℂ | IsIrrChar χ} := by
  classical
  obtain ⟨horth, hli, -⟩ := irreducible_characters_orthonormal_basis (G := G)
  have : Finite {χ : G → ℂ // IsIrrChar χ} := hli.finite
  have := Fintype.ofFinite {χ : G → ℂ // IsIrrChar χ}
  choose! n hn using h
  have h1 : f = ∑ χ : {χ : G → ℂ // IsIrrChar χ}, n χ.1 • χ.1 := by
    refine class_ext hf (Submodule.sum_mem _ fun χ _ => Submodule.smul_of_tower_mem _ _ (ch_class (irr_ch χ.2))) fun χ hχ => ?_
    rw [← innerL_apply χ (∑ _, _), map_sum]
    simp only [map_nsmul, innerL_apply, horth ⟨χ, hχ⟩, hn χ hχ]
    simp
  rw [h1]
  exact sum_mem fun χ _ => nsmul_mem (AddSubmonoid.subset_closure χ.2) _

theorem closure_irr_le : AddSubmonoid.closure {χ : G → ℂ | IsIrrChar χ} ≤
    { carrier := Ch G, zero_mem' := Ch.zero, add_mem' := Ch.add } :=
  AddSubmonoid.closure_le.2 fun _ h => irr_ch h

theorem ch_mem_closure_irr {χ : G → ℂ} (h : χ ∈ Ch G) : χ ∈ AddSubmonoid.closure {χ : G → ℂ | IsIrrChar χ} :=
  mem_closure_irr (ch_class h) fun _ hψ => inner_nat (irr_ch hψ) h

/-- Induced characters are characters. -/
theorem Ch.ind {K : Type u} [Group K] [Fintype K] (φ : K →* G) {ψ : K → ℂ} (h : ψ ∈ Ch K) : ind φ ψ ∈ Ch G :=
  closure_irr_le (mem_closure_irr (ind_class _ _) fun χ hχ => by
    rw [frobenius φ ψ (ch_class (irr_ch hχ))]; exact inner_nat (Ch.comp (irr_ch hχ) φ) h)

end characters

section monomial

/-- The functions induced from linear characters. -/
def Mon (G : Type u) [Group G] [Fintype G] : Set (G → ℂ) :=
  {F | ∃ (K : Type u) (_ : Group K) (_ : Fintype K) (φ : K →* G) (_ : Function.Injective φ) (l : K →* ℂˣ),
    F = ind φ fun k => (l k : ℂ)}

variable {G : Type u} [Group G] [Fintype G]

theorem ind_mon {K : Type u} [Group K] [Fintype K] {φ : K →* G} (hφ : Function.Injective φ) {ψ : K → ℂ}
    (h : ψ ∈ AddSubmonoid.closure (Mon K)) : ind φ ψ ∈ AddSubmonoid.closure (Mon G) := by
  induction h using AddSubmonoid.closure_induction with
  | mem ψ h =>
    obtain ⟨L, _, _, φ', hφ', l, rfl⟩ := h
    rw [ind_ind]
    exact AddSubmonoid.subset_closure ⟨L, _, _, _, hφ.comp hφ', l, rfl⟩
  | zero => rw [ind_zero]; exact zero_mem _
  | add _ _ _ _ h h' => rw [ind_add]; exact add_mem h h'

/-- Schur's lemma. -/
theorem schur {V : Type*} [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V] {ρ : Representation ℂ G V}
    (hρ : ρ.IsIrreducible) (T : End ℂ V) (hT : ∀ g, T * ρ g = ρ g * T) : ∃ c : ℂ, T = c • 1 := by
  let T' : IntertwiningMap ρ ρ := ⟨T, hT⟩
  obtain ⟨c, hc⟩ := (IsIrreducible.algebraMap_intertwiningMap_bijective_of_isAlgClosed (ρ := ρ)).2 T'
  refine ⟨c, ?_⟩
  ext v
  exact (congrArg (fun S : IntertwiningMap ρ ρ => S v) hc).symm

theorem nontrivial_of_irr {V : Type*} [AddCommGroup V] [Module ℂ V] {ρ : Representation ℂ G V}
    (hρ : ρ.IsIrreducible) : Nontrivial V := by
  by_contra h
  rw [not_nontrivial_iff_subsingleton] at h
  exact (bot_ne_top (α := Subrepresentation ρ)) (Subrepresentation.toSubmodule_injective (Subsingleton.elim _ _))

/-- An element that commutes with the others up to scalars, if the representation is not commutative. -/
theorem exists_almost_central [Group.IsNilpotent G] {V : Type*} [AddCommGroup V] [Module ℂ V]
    (ρ : Representation ℂ G V) : (∀ g h, ρ g * ρ h = ρ h * ρ g) ∨
      ∃ a, (∃ h, ρ a * ρ h ≠ ρ h * ρ a) ∧ ∀ g h, ρ ⁅a, g⁆ * ρ h = ρ h * ρ ⁅a, g⁆ := by
  by_cases hex : ∃ n, ∃ a ∈ Subgroup.upperCentralSeries G n, ∃ h, ρ a * ρ h ≠ ρ h * ρ a
  · classical
    right
    obtain ⟨a, ha, h⟩ := Nat.find_spec hex
    refine ⟨a, h, fun g h' => ?_⟩
    obtain ⟨n, hn⟩ : ∃ n, Nat.find hex = n := ⟨_, rfl⟩
    rw [hn] at ha
    match n with
    | 0 =>
      rw [Subgroup.upperCentralSeries_zero, Subgroup.mem_bot] at ha
      subst ha
      obtain ⟨h, hh⟩ := h
      exact absurd (by rw [map_one, one_mul, mul_one]) hh
    | n + 1 =>
      have h1 := Nat.find_min hex (m := n) (by omega)
      push Not at h1
      exact h1 _ (Subgroup.mem_upperCentralSeries_succ_iff.1 ha g) h'
  · left
    push Not at hex
    obtain ⟨n, hn⟩ := Group.IsNilpotent.nilpotent G
    intro g h
    exact hex n g (hn ▸ Subgroup.mem_top g) h

/-- The one-dimensional case. -/
theorem linear_of_comm {V : Type*} [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    {ρ : Representation ℂ G V} (hρ : ρ.IsIrreducible) (h : ∀ g h, ρ g * ρ h = ρ h * ρ g) :
    ∃ l : G →* ℂˣ, ρ.character = fun g => (l g : ℂ) := by
  choose c hc using fun g => schur hρ (ρ g) fun h' => h g h'
  have hd0 : finrank ℂ V ≠ 0 := by
    have := nontrivial_of_irr hρ
    exact (finrank_pos (R := ℂ) (M := V)).ne'
  have hχ (g) : ρ.character g = c g * finrank ℂ V := by
    change LinearMap.trace ℂ V (ρ g) = _
    rw [hc, map_smul, LinearMap.trace_one, smul_eq_mul]
  have hmul (g h) : c (g * h) = c g * c h := by
    have h1 := hχ (g * h)
    have h2 : ρ.character (g * h) = c g * c h * finrank ℂ V := by
      change LinearMap.trace ℂ V (ρ (g * h)) = _
      rw [map_mul, hc, hc h, smul_mul_smul_comm, one_mul, map_smul, LinearMap.trace_one, smul_eq_mul]
    rw [h2] at h1
    exact (mul_right_cancel₀ (by exact_mod_cast hd0) h1).symm
  have hone : c 1 = 1 := by
    have h1 := hχ 1
    rw [char_one] at h1
    refine (mul_right_cancel₀ (b := (finrank ℂ V : ℂ)) (by exact_mod_cast hd0) ?_).symm
    rw [one_mul]; exact h1
  have hd : finrank ℂ V = 1 := by
    have h1 := (irreducible_iff_norm ρ).1 hρ
    have h2 : ∀ g, ρ.character g * ρ.character g⁻¹ = (finrank ℂ V : ℂ) ^ 2 := by
      intro g
      have : c g * c g⁻¹ = 1 := by rw [← hmul, mul_inv_cancel, hone]
      rw [hχ, hχ]; linear_combination (finrank ℂ V : ℂ) ^ 2 * this
    rw [Finset.sum_congr rfl fun g _ => h2 g, Finset.sum_const, Finset.card_univ, nsmul_eq_mul] at h1
    have h3 : (finrank ℂ V : ℂ) ^ 2 = 1 := mul_left_cancel₀ (card_ne G) (by rw [h1, mul_one])
    have h4 : finrank ℂ V ^ 2 = 1 := by exact_mod_cast h3
    nlinarith [Nat.pos_of_ne_zero hd0]
  refine ⟨MonoidHom.toHomUnits { toFun := c, map_one' := hone, map_mul' := hmul }, ?_⟩
  funext g
  rw [hχ, hd]; simp

/-- The other case: the representation is induced from a proper subgroup. -/
theorem induced_of_not_comm {V : Type*} [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    {ρ : Representation ℂ G V} (hρ : ρ.IsIrreducible) {a h : G} (hah : ρ a * ρ h ≠ ρ h * ρ a)
    (ha : ∀ g h, ρ ⁅a, g⁆ * ρ h = ρ h * ρ ⁅a, g⁆) :
    ∃ (K : Subgroup G) (_ : Fintype K) (ψ : K → ℂ), K ≠ ⊤ ∧ ψ ∈ Ch K ∧ ρ.character = ind K.subtype ψ := by
  classical
  have hV := nontrivial_of_irr hρ
  choose m hm using fun g => schur hρ (ρ ⁅a, g⁆) (ha g)
  have hm1 (g) : ρ a * ρ g = m g • (ρ g * ρ a) := by
    rw [← map_mul, show a * g = ⁅a, g⁆ * (g * a) by rw [commutatorElement_def]; group, map_mul, hm,
      smul_mul_assoc, one_mul, map_mul]
  have hinj (g) : Function.Injective (ρ g) := fun v w hvw => by
    have := congrArg (ρ g⁻¹) hvw
    rwa [← Module.End.mul_apply, ← Module.End.mul_apply, ← map_mul, inv_mul_cancel, map_one] at this
  have hcancel (g : G) (c d : ℂ) (h : c • ρ g = d • ρ g) : c = d := by
    obtain ⟨v, hv⟩ := exists_ne (0 : V)
    have h1 := LinearMap.congr_fun h v
    rw [LinearMap.smul_apply, LinearMap.smul_apply] at h1
    exact smul_left_injective ℂ (fun h => hv (hinj g (by rw [h, map_zero]))) h1
  have hmul (g h) : m (g * h) = m g * m h := by
    refine hcancel (g * h * a) _ _ ?_
    rw [map_mul, ← hm1, map_mul, ← mul_assoc, hm1, smul_mul_assoc, mul_assoc, hm1, mul_smul_comm, smul_smul,
      ← mul_assoc]
  have hone : m 1 = 1 := by
    refine hcancel (1 * a) _ _ ?_
    rw [map_mul, ← hm1, map_one, one_mul, mul_one, one_smul]
  let μ : G →* ℂˣ := MonoidHom.toHomUnits { toFun := m, map_one' := hone, map_mul' := hmul }
  have hμ (g) : ((μ g : ℂˣ) : ℂ) = m g := rfl
  obtain ⟨e, he⟩ := Module.End.exists_eigenvalue (ρ a)
  have he0 : e ≠ 0 := by
    rintro rfl
    obtain ⟨v, hv⟩ := he.exists_hasEigenvector
    refine hv.2 (hinj a ?_)
    rw [hv.apply_eq_smul, zero_smul, map_zero]
  have hmaps (g : G) (c : ℂ) (v : V) (hv : v ∈ Module.End.eigenspace (ρ a) c) : ρ g v ∈ Module.End.eigenspace (ρ a) (m g * c) := by
    rw [Module.End.mem_eigenspace_iff] at hv ⊢
    have := LinearMap.congr_fun (hm1 g) v
    rw [LinearMap.smul_apply, Module.End.mul_apply, Module.End.mul_apply, hv, map_smul, smul_smul] at this
    exact this
  let N : μ.range → Submodule ℂ V := fun c => Module.End.eigenspace (ρ a) ((c : ℂˣ) * e)
  have hint : DirectSum.IsInternal N := by
    rw [DirectSum.isInternal_submodule_iff_iSupIndep_and_iSup_eq_top]
    constructor
    · refine (Module.End.eigenspaces_iSupIndep (ρ a)).comp (f := fun c : μ.range => ((c : ℂˣ) : ℂ) * e) ?_
      intro c d h
      exact Subtype.ext (Units.ext (mul_right_cancel₀ he0 h))
    · let S : Subrepresentation ρ :=
        { toSubmodule := ⨆ c, N c
          apply_mem_toSubmodule := fun g v hv => by
            have : (⨆ c, N c) ≤ (⨆ c, N c).comap (ρ g) := by
              refine iSup_le fun c v hv => ?_
              obtain ⟨_, x, rfl⟩ := c
              have h1 := hmaps g _ v hv
              refine Submodule.mem_iSup_of_mem ⟨μ (g * x), g * x, rfl⟩ ?_
              change ρ g v ∈ Module.End.eigenspace (ρ a) (m (g * x) * e)
              rw [hmul, mul_assoc]; exact h1
            exact this hv }
      rcases hρ.eq_bot_or_eq_top S with h | h
      · exfalso
        obtain ⟨v, hv⟩ := he.exists_hasEigenvector
        have h1 : v ∈ S.toSubmodule := by
          refine Submodule.mem_iSup_of_mem ⟨1, 1, map_one _⟩ ?_
          change v ∈ Module.End.eigenspace (ρ a) (((1 : ℂˣ) : ℂ) * e)
          rw [Units.val_one, one_mul]; exact hv.1
        rw [h] at h1
        exact hv.2 h1
      · exact congrArg Subrepresentation.toSubmodule h
  -- the representation of the kernel on the eigenspace
  let E := Module.End.eigenspace (ρ a) e
  let σ : Representation ℂ μ.ker E :=
    { toFun := fun k => (ρ k).restrict (p := E) (q := E) fun v hv => by
        have h1 := hmaps k _ v hv
        have h2 : m k = 1 := by rw [← hμ, MonoidHom.mem_ker.1 k.2]; rfl
        rwa [h2, one_mul] at h1
      map_one' := by ext v; simp
      map_mul' := fun g h => by ext v; simp }
  have hconj (x : G) (k : G) (hk : k ∈ μ.ker) (hk' : x⁻¹ * k * x ∈ μ.ker)
      (hr : Set.MapsTo (ρ k) (N ⟨μ x, x, rfl⟩) (N ⟨μ x, x, rfl⟩)) :
      σ.character ⟨x⁻¹ * k * x, hk'⟩ = LinearMap.trace ℂ (N ⟨μ x, x, rfl⟩) ((ρ k).restrict hr) := by
    let f : E →ₗ[ℂ] N ⟨μ x, x, rfl⟩ := (ρ x).restrict fun v hv => hmaps x _ v hv
    have hf : Function.Bijective f := by
      refine ⟨fun v w h => Subtype.ext (hinj x (congrArg Subtype.val h)), fun w => ?_⟩
      have h1 := hmaps x⁻¹ _ w.1 w.2
      have h2 : m x⁻¹ * (((μ x : ℂˣ) : ℂ) * e) = e := by
        rw [hμ, ← mul_assoc, ← hmul, inv_mul_cancel, hone, one_mul]
      change ρ x⁻¹ w.1 ∈ Module.End.eigenspace (ρ a) (m x⁻¹ * (((μ x : ℂˣ) : ℂ) * e)) at h1
      rw [h2] at h1
      refine ⟨⟨ρ x⁻¹ w.1, h1⟩, Subtype.ext ?_⟩
      change ρ x (ρ x⁻¹ w.1) = w.1
      rw [← Module.End.mul_apply, ← map_mul, mul_inv_cancel, map_one]; rfl
    let F := LinearEquiv.ofBijective f hf
    have h3 : (ρ k).restrict hr = F.conj (σ ⟨x⁻¹ * k * x, hk'⟩) := by
      refine LinearMap.ext fun w => ?_
      obtain ⟨v, rfl⟩ := F.surjective w
      rw [LinearEquiv.conj_apply_apply, F.symm_apply_apply]
      refine Subtype.ext ?_
      change ρ k (ρ x v.1) = ρ x (ρ (x⁻¹ * k * x) v.1)
      rw [← Module.End.mul_apply, ← Module.End.mul_apply, ← map_mul, ← map_mul]
      congr 2; group
    rw [h3, LinearMap.trace_conj']; rfl
  refine ⟨μ.ker, Fintype.ofFinite _, σ.character, ?_, character_mem_Ch σ, ?_⟩
  · intro htop
    refine hah ?_
    have h1 : h ∈ μ.ker := htop ▸ Subgroup.mem_top h
    have h2 : m h = 1 := by rw [← hμ, MonoidHom.mem_ker.1 h1]; rfl
    rw [hm1, h2, one_smul]
  · funext g
    letI : Fintype μ.ker := Fintype.ofFinite _
    by_cases hg : g ∈ μ.ker
    · have hr (c : μ.range) : Set.MapsTo (ρ g) (N c) (N c) := fun v hv => by
        have h1 := hmaps g _ v hv
        have h2 : m g = 1 := by rw [← hμ, MonoidHom.mem_ker.1 hg]; rfl
        rwa [h2, one_mul] at h1
      have h1 : ρ.character g = ∑ c, LinearMap.trace ℂ (N c) ((ρ g).restrict (hr c)) :=
        LinearMap.trace_eq_sum_trace_restrict hint hr
      have hk (x : G) : x⁻¹ * g * x ∈ μ.ker := by
        rw [MonoidHom.mem_ker, map_mul, map_mul, MonoidHom.mem_ker.1 hg, mul_one, ← map_mul, inv_mul_cancel,
          map_one]
      have h2 (x : G) : (∑ k : μ.ker, if μ.ker.subtype k = x⁻¹ * g * x then σ.character k else 0) =
          LinearMap.trace ℂ (N (μ.rangeRestrict x)) ((ρ g).restrict (hr _)) := by
        rw [Finset.sum_eq_single ⟨x⁻¹ * g * x, hk x⟩]
        · exact (if_pos rfl).trans (hconj x g hg (hk x) (hr _))
        · intro k _ hk
          rw [if_neg]; exact fun h => hk (Subtype.ext h)
        · simp
      have hcard (c : μ.range) : (Finset.univ.filter fun x => μ.rangeRestrict x = c).card = Fintype.card μ.ker := by
        rw [MonoidHom.card_fiber_eq_of_mem_range μ.rangeRestrict (y := 1) (μ.rangeRestrict_surjective c) ⟨1, map_one _⟩,
          ← Fintype.card_subtype]
        refine Fintype.card_congr (Equiv.subtypeEquivRight fun x => ?_)
        rw [MonoidHom.mem_ker]
        exact ⟨fun h => congrArg Subtype.val h, fun h => Subtype.ext h⟩
      rw [h1, ind, Finset.sum_congr rfl fun x _ => h2 x,
        ← Finset.sum_fiberwise (s := Finset.univ) (g := μ.rangeRestrict)]
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun c _ => ?_
      rw [Finset.sum_congr (s₂ := Finset.univ.filter fun x => μ.rangeRestrict x = c)
        (g := fun _ => LinearMap.trace ℂ (N c) ((ρ g).restrict (hr c))) rfl (fun x hx => by
          obtain rfl := (Finset.mem_filter.1 hx).2; rfl),
        Finset.sum_const, hcard, nsmul_eq_mul, inv_mul_cancel_left₀ (card_ne _)]
    · have h1 : ρ.character g = m g * ρ.character g := by
        have h2 : ρ.character (a * g * a⁻¹) = m g * ρ.character g := by
          change LinearMap.trace ℂ V (ρ (a * g * a⁻¹)) = m g * LinearMap.trace ℂ V (ρ g)
          rw [map_mul ρ, map_mul ρ, hm1, smul_mul_assoc, mul_assoc, ← map_mul ρ a, mul_inv_cancel, map_one ρ, mul_one,
            map_smul, smul_eq_mul]
        rw [← h2, char_conj]
      have h2 : ρ.character g = 0 := by
        by_contra h0
        refine hg (MonoidHom.mem_ker.2 (Units.ext ?_))
        rw [hμ]
        exact mul_right_cancel₀ h0 (by rw [← h1, Units.val_one, one_mul])
      rw [h2, ind, Finset.sum_eq_zero, mul_zero]
      intro x _
      refine Finset.sum_eq_zero fun k _ => if_neg fun h => hg ?_
      have h3 := MonoidHom.mem_ker.1 k.2
      change (k : G) = _ at h
      rw [h, map_mul, map_mul, map_inv, mul_comm, ← mul_assoc, mul_inv_cancel, one_mul] at h3
      exact h3

/-- Characters of nilpotent groups are sums of characters that are induced from linear characters. -/
theorem nilpotent_monomial (n : ℕ) : ∀ (G : Type u) [Group G] [Fintype G] [Group.IsNilpotent G], Fintype.card G = n →
    ∀ χ ∈ Ch G, χ ∈ AddSubmonoid.closure (Mon G) := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro G _ _ _ hn χ hχ
  refine (AddSubmonoid.closure_le (S := AddSubmonoid.closure (Mon G))).2 ?_ (ch_mem_closure_irr hχ)
  rintro _ ⟨d, ρ, hρ, rfl⟩
  rcases exists_almost_central ρ with h | ⟨a, ⟨h, hah⟩, ha⟩
  · obtain ⟨l, hl⟩ := linear_of_comm hρ h
    refine AddSubmonoid.subset_closure ⟨G, inferInstance, inferInstance, MonoidHom.id G, Function.injective_id, l, ?_⟩
    rw [hl]
    classical
    have hc := ch_class (linear_mem l)
    funext g
    have h1 (x : G) : (∑ k : G, if MonoidHom.id G k = x⁻¹ * g * x then (l k : ℂ) else 0) = l g := by
      rw [Finset.sum_eq_single (x⁻¹ * g * x)]
      · exact (if_pos rfl).trans (class_conj hc x g)
      · intro k _ hk; exact if_neg hk
      · simp
    rw [ind, Finset.sum_congr rfl fun x _ => h1 x, Finset.sum_const, Finset.card_univ, nsmul_eq_mul,
      inv_mul_cancel_left₀ (card_ne G)]
  · obtain ⟨K, _, ψ, hK, hψ, h1⟩ := induced_of_not_comm hρ hah ha
    rw [h1]
    refine ind_mon K.subtype_injective (ih _ ?_ K rfl ψ hψ)
    rw [← hn, ← Nat.card_eq_fintype_card, ← Nat.card_eq_fintype_card]
    refine lt_of_le_of_ne (Subgroup.card_le_card_group K) fun h => hK (Subgroup.eq_top_of_card_eq K h)

end monomial

section elementary

variable {G : Type u} [Group G]

/-- Elementary subgroups: products of a cyclic subgroup `C` and of a `p`-subgroup `P` that centralize each
other, for a prime number `p` that does not divide the order of `C`. -/
def IsElementary (H : Subgroup G) : Prop :=
  ∃ p : ℕ, p.Prime ∧ ∃ C P : Subgroup G, IsCyclic C ∧ (Nat.card C).Coprime p ∧ IsPGroup p P ∧
    (∀ c ∈ C, ∀ u ∈ P, c * u = u * c) ∧ H = C ⊔ P

/-- The product map. -/
def prodHom (C P : Subgroup G) (h : ∀ c ∈ C, ∀ u ∈ P, c * u = u * c) : C × P →* G :=
  MonoidHom.noncommCoprod C.subtype P.subtype fun c u => h c c.2 u u.2

theorem prodHom_apply {C P : Subgroup G} (h : ∀ c ∈ C, ∀ u ∈ P, c * u = u * c) (k : C × P) :
    prodHom C P h k = k.1 * k.2 := rfl

theorem range_prodHom {C P : Subgroup G} (h : ∀ c ∈ C, ∀ u ∈ P, c * u = u * c) :
    (prodHom C P h).range = C ⊔ P := by
  refine (MonoidHom.noncommCoprod_range C.subtype P.subtype fun c u => h c c.2 u u.2).trans ?_
  rw [Subgroup.range_subtype, Subgroup.range_subtype]

theorem comm_mul_pow {a b : G} (h : a * b = b * a) (n : ℕ) : (a * b) ^ n = a ^ n * b ^ n := Commute.mul_pow h n

theorem comm_zpow {a b : G} (h : a * b = b * a) (n : ℤ) : a ^ n * b = b * a ^ n :=
  Commute.zpow_left (show Commute a b from h) n

/-- A power that is the projection to `C`. -/
theorem exists_proj [Finite G] {p : ℕ} (hp : p.Prime) {C P : Subgroup G} (hC : (Nat.card C).Coprime p)
    (hP : IsPGroup p P) (h : ∀ c ∈ C, ∀ u ∈ P, c * u = u * c) :
    ∃ N : ℕ, ∀ c ∈ C, ∀ u ∈ P, (c * u) ^ N = c := by
  haveI := Fact.mk hp
  obtain ⟨n, hn⟩ := IsPGroup.iff_card.1 hP
  have hco : Nat.Coprime (Nat.card C) (Nat.card P) := by rw [hn]; exact hC.pow_right n
  obtain ⟨N, h1, h2⟩ := Nat.chineseRemainder hco 1 0
  refine ⟨N, fun c hc u hu => ?_⟩
  rw [comm_mul_pow (h c hc u hu)]
  have h3 : c ^ N = c ^ 1 := by
    refine pow_eq_pow_iff_modEq.2 (h1.of_dvd ?_)
    exact Subgroup.orderOf_dvd_natCard C hc
  have h4 : u ^ N = u ^ 0 := by
    refine pow_eq_pow_iff_modEq.2 (h2.of_dvd ?_)
    exact Subgroup.orderOf_dvd_natCard P hu
  rw [h3, h4, pow_one, pow_zero, mul_one]

theorem prodHom_injective [Finite G] {p : ℕ} (hp : p.Prime) {C P : Subgroup G} (hC : (Nat.card C).Coprime p)
    (hP : IsPGroup p P) (h : ∀ c ∈ C, ∀ u ∈ P, c * u = u * c) : Function.Injective (prodHom C P h) := by
  obtain ⟨N, hN⟩ := exists_proj hp hC hP h
  rintro ⟨c, u⟩ ⟨c', u'⟩ hcu
  rw [prodHom_apply, prodHom_apply] at hcu
  simp only at hcu
  have h1 : (c : G) = c' := by rw [← hN c c.2 u u.2, hcu, hN c' c'.2 u' u'.2]
  rw [h1] at hcu
  exact Prod.ext (Subtype.ext h1) (Subtype.ext (mul_left_cancel hcu))

theorem IsElementary.mono [Finite G] {H K : Subgroup G} (hH : IsElementary H) (hK : K ≤ H) : IsElementary K := by
  obtain ⟨p, hp, C, P, hC, hCp, hP, h, rfl⟩ := hH
  obtain ⟨N, hN⟩ := exists_proj hp hCp hP h
  refine ⟨p, hp, K ⊓ C, K ⊓ P, Subgroup.isCyclic_of_le (inf_le_right : K ⊓ C ≤ C),
    Nat.Coprime.coprime_dvd_left (Subgroup.card_dvd_of_le (inf_le_right : K ⊓ C ≤ C)) hCp,
    hP.to_le inf_le_right, fun c hc u hu => h c hc.2 u hu.2, le_antisymm ?_ (sup_le inf_le_left inf_le_left)⟩
  intro k hk
  have h1 := hK hk
  rw [← range_prodHom h] at h1
  obtain ⟨⟨c, u⟩, rfl⟩ := h1
  rw [prodHom_apply] at hk ⊢
  simp only at hk ⊢
  have hc : (c : G) ∈ K := by rw [← hN c c.2 u u.2]; exact K.pow_mem hk N
  have hu : (u : G) ∈ K := by
    have := K.mul_mem (K.inv_mem hc) hk
    rwa [inv_mul_cancel_left] at this
  exact Subgroup.mul_mem _ ((le_sup_left : K ⊓ C ≤ _) ⟨hc, c.2⟩) ((le_sup_right : K ⊓ P ≤ _) ⟨hu, u.2⟩)

theorem IsElementary.isNilpotent [Finite G] {H : Subgroup G} (hH : IsElementary H) : Group.IsNilpotent H := by
  obtain ⟨p, hp, C, P, hC, hCp, hP, h, rfl⟩ := hH
  haveI := Fact.mk hp
  haveI := hP.isNilpotent
  rw [← range_prodHom h]
  exact Group.nilpotent_of_surjective (prodHom C P h).rangeRestrict (prodHom C P h).rangeRestrict_surjective

end elementary

section counting

variable {G : Type u} [Group G] [Fintype G]

/-- The number of `y` in the centralizer of `r` with `y⁻¹ u y ∈ P`. -/
theorem count {p : ℕ} (hp : p.Prime) {r u : G} (hru : r * u = u * r) (hu : ∃ k, u ^ p ^ k = 1) :
    ∃ (P : Subgroup G) (n : ℕ), IsPGroup p P ∧ (∀ v ∈ P, r * v = v * r) ∧ ¬p ∣ n ∧
      Nat.card {y : G // y * r = r * y ∧ y⁻¹ * u * y ∈ P} = Nat.card P * n := by
  haveI := Fact.mk hp
  let Z := Subgroup.centralizer ({r} : Set G)
  have hZ (y : G) : y ∈ Z ↔ y * r = r * y := by
    rw [Subgroup.mem_centralizer_singleton_iff]; rfl
  let u' : Z := ⟨u, (hZ u).2 hru.symm⟩
  have hU : IsPGroup p (Subgroup.zpowers u') := by
    obtain ⟨k, hk⟩ := hu
    rintro ⟨_, j, rfl⟩
    refine ⟨k, Subtype.ext ?_⟩
    have : u' ^ p ^ k = 1 := Subtype.ext hk
    change (u' ^ j) ^ p ^ k = 1
    rw [← zpow_natCast, ← zpow_mul, mul_comm, zpow_mul, zpow_natCast, this, one_zpow]
  obtain ⟨S⟩ : Nonempty (Sylow p Z) := inferInstance
  let F : Set (Z ⧸ (S : Subgroup Z)) := MulAction.fixedPoints (Subgroup.zpowers u') (Z ⧸ (S : Subgroup Z))
  refine ⟨(S : Subgroup Z).map Z.subtype, Nat.card F, S.isPGroup.map _, ?_, ?_, ?_⟩
  · rintro _ ⟨v, -, rfl⟩
    exact ((hZ v).1 v.2).symm
  · intro h
    have h1 := hU.card_modEq_card_fixedPoints (Z ⧸ (S : Subgroup Z))
    exact S.not_dvd_index ((Nat.modEq_zero_iff_dvd).1 (h1.trans ((Nat.modEq_zero_iff_dvd).2 h)))
  · have h1 : Nat.card ((S : Subgroup Z).map Z.subtype) = Nat.card S :=
      (Nat.card_congr ((S : Subgroup Z).equivMapOfInjective Z.subtype Z.subtype_injective).toEquiv).symm
    rw [h1]
    have h2 := Nat.card_congr (QuotientGroup.preimageMkEquivSubgroupProdSet (S : Subgroup Z) F)
    rw [Nat.card_prod] at h2
    refine Eq.trans ?_ h2
    have hF (z : Z) : (z : Z ⧸ (S : Subgroup Z)) ∈ F ↔ z⁻¹ * u' * z ∈ (S : Subgroup Z) := by
      have h3 : (z : Z ⧸ (S : Subgroup Z)) ∈ F ↔ u' ∈ MulAction.stabilizer Z (z : Z ⧸ (S : Subgroup Z)) := by
        rw [← Subgroup.zpowers_le]
        constructor
        · intro h g hg; exact h ⟨g, hg⟩
        · rintro h ⟨g, hg⟩; exact h hg
      rw [h3, MulAction.mem_stabilizer_iff, eq_comm]
      change ((z : Z ⧸ (S : Subgroup Z)) = ((u' * z : Z) : Z ⧸ (S : Subgroup Z))) ↔ _
      rw [QuotientGroup.eq, mul_assoc]
    refine Nat.card_congr
      { toFun := fun y => ⟨⟨y.1, (hZ _).2 y.2.1⟩, (hF _).2 ?_⟩
        invFun := fun z => ⟨z.1.1, (hZ _).1 z.1.2, ⟨_, (hF _).1 z.2, rfl⟩⟩
        left_inv := fun _ => rfl
        right_inv := fun _ => rfl }
    obtain ⟨v, hv, h4⟩ := y.2.2
    have h5 : v = (⟨y.1, (hZ _).2 y.2.1⟩ : Z)⁻¹ * u' * ⟨y.1, (hZ _).2 y.2.1⟩ := Subtype.ext h4
    rw [← h5]; exact hv

end counting

section main

variable {G : Type u} [Group G] [Fintype G]

/-- The functions that are induced from characters of elementary subgroups. -/
def El (G : Type u) [Group G] [Fintype G] : Set (G → ℂ) :=
  {F | ∃ (H : Subgroup G) (_ : Fintype H) (_ : IsElementary H) (ψ : H → ℂ), ψ ∈ Ch H ∧ F = ind H.subtype ψ}

/-- The ring generated by the roots of unity of order `|G|`. -/
noncomputable def A (G : Type u) [Group G] [Fintype G] : Subalgebra ℤ ℂ :=
  Algebra.adjoin ℤ {z | z ^ Fintype.card G = 1}

theorem El.ch {F : G → ℂ} (h : F ∈ El G) : F ∈ Ch G := by
  obtain ⟨H, _, -, ψ, hψ, rfl⟩ := h; exact Ch.ind _ hψ

theorem El.mul {F χ : G → ℂ} (h : F ∈ El G) (hχ : χ ∈ Ch G) : χ * F ∈ El G := by
  obtain ⟨H, _, hH, ψ, hψ, rfl⟩ := h
  exact ⟨H, _, hH, _, Ch.mul (Ch.comp hχ H.subtype) hψ, ind_mul _ _ (ch_class hχ)⟩

/-- The span of `El G` over `A`. -/
noncomputable def W (G : Type u) [Group G] [Fintype G] : Submodule (A G) (G → ℂ) := Submodule.span (A G) (El G)

theorem W_mul {f g : G → ℂ} (hf : f ∈ W G) (hg : g ∈ W G) : f * g ∈ W G := by
  induction hf using Submodule.span_induction with
  | mem f hf =>
    induction hg using Submodule.span_induction with
    | mem g hg => exact Submodule.subset_span (El.mul hg (El.ch hf))
    | zero => rw [mul_zero]; exact zero_mem _
    | add _ _ _ _ h h' => rw [mul_add]; exact add_mem h h'
    | smul a _ _ h => rw [mul_smul_comm]; exact Submodule.smul_mem _ _ h
  | zero => rw [zero_mul]; exact zero_mem _
  | add _ _ _ _ h h' => rw [add_mul]; exact add_mem h h'
  | smul a _ _ h => rw [smul_mul_assoc]; exact Submodule.smul_mem _ _ h

/-- At every point there is a function in `W` whose value is an integer prime to `p`. -/
theorem exists_local {p : ℕ} (hp : p.Prime) (x : G) : ∃ n : ℕ, ¬p ∣ n ∧ ∃ F ∈ W G, F x = n := by
  classical
  haveI := Fact.mk hp
  obtain ⟨k, q, hq, hG⟩ := Nat.exists_eq_pow_mul_and_not_dvd (Fintype.card_ne_zero (α := G)) p hp.ne_one
  have hco : Nat.Coprime q (p ^ k) := (((Nat.Prime.coprime_iff_not_dvd hp).2 hq).pow_left k).symm
  obtain ⟨N, hN1, hN2⟩ := Nat.chineseRemainder hco 1 0
  have hxG (y : G) : y ^ (p ^ k * q) = 1 := by rw [← hG]; exact pow_card_eq_one
  obtain ⟨r, hr⟩ : ∃ r, r = x ^ N := ⟨_, rfl⟩
  have hrq : r ^ q = 1 := by
    obtain ⟨j, hj⟩ := (Nat.modEq_zero_iff_dvd).1 hN2
    rw [hr, hj, ← pow_mul, show p ^ k * j * q = p ^ k * q * j by ring, pow_mul, hxG, one_pow]
  have hxr : x * r = r * x := by rw [hr]; exact ((Commute.refl x).pow_right N).eq
  have hrN : r ^ N = r := by
    have : r ^ N = r ^ 1 := pow_eq_pow_iff_modEq.2 (hN1.of_dvd (orderOf_dvd_of_pow_eq_one hrq))
    rw [this, pow_one]
  obtain ⟨u, hu⟩ : ∃ u, u = r⁻¹ * x := ⟨_, rfl⟩
  have hxu : x = r * u := by rw [hu, mul_inv_cancel_left]
  have hru : r * u = u * r := by rw [hu, mul_inv_cancel_left, mul_assoc, hxr, inv_mul_cancel_left]
  have huN : u ^ N = 1 := by
    have h1 : x ^ N = r ^ N * u ^ N := by rw [hxu]; exact comm_mul_pow hru N
    rw [← hr, hrN] at h1
    exact (mul_left_cancel (a := r) (by rw [mul_one]; exact h1)).symm
  have hupk : u ^ p ^ k = 1 := by
    have h1 : orderOf u ∣ N := orderOf_dvd_of_pow_eq_one huN
    have h2 : orderOf u ∣ p ^ k * q := orderOf_dvd_of_pow_eq_one (hxG u)
    have h3 : Nat.Coprime (orderOf u) q := by
      refine Nat.Coprime.coprime_dvd_left h1 ?_
      rw [Nat.coprime_iff_gcd_eq_one, hN1.gcd_eq, Nat.gcd_one_left]
    exact orderOf_dvd_iff_pow_eq_one.1 (h3.dvd_of_dvd_mul_right h2)
  obtain ⟨P, n, hP, hrP, hn, hcount⟩ := count hp hru ⟨k, hupk⟩
  let C := Subgroup.zpowers r
  have hCr : r ∈ C := Subgroup.mem_zpowers r
  have hcomm : ∀ c ∈ C, ∀ v ∈ P, c * v = v * c := by
    rintro _ ⟨j, rfl⟩ v hv
    exact comm_zpow (hrP v hv) j
  have hCp : (Nat.card C).Coprime p := by
    rw [Nat.card_zpowers]
    exact Nat.Coprime.coprime_dvd_left (orderOf_dvd_of_pow_eq_one hrq) ((Nat.Prime.coprime_iff_not_dvd hp).2 hq).symm
  let φ := prodHom C P hcomm
  have hφ : Function.Injective φ := prodHom_injective hp hCp hP hcomm
  -- the `p'`-part of a product
  have hproj (c v : G) (hc : c ∈ C) (hv : v ∈ P) : (c * v) ^ N = c := by
    rw [comm_mul_pow (hcomm c hc v hv)]
    have h1 : c ^ N = c := by
      obtain ⟨j, rfl⟩ := hc
      change (r ^ j) ^ N = r ^ j
      rw [← zpow_natCast, ← zpow_mul, mul_comm, zpow_mul, zpow_natCast, hrN]
    have h2 : v ^ N = 1 := by
      obtain ⟨j, hj⟩ := (Nat.modEq_zero_iff_dvd).1 hN2
      obtain ⟨i, hi⟩ := hP ⟨v, hv⟩
      have h3 : v ^ p ^ i = 1 := congrArg Subtype.val hi
      have h4 : orderOf v ∣ p ^ k := by
        have h5 : Nat.Coprime (orderOf v) q :=
          Nat.Coprime.coprime_dvd_left (orderOf_dvd_of_pow_eq_one h3) (((Nat.Prime.coprime_iff_not_dvd hp).2 hq).pow_left i)
        exact h5.dvd_of_dvd_mul_right (orderOf_dvd_of_pow_eq_one (hxG v))
      rw [hj, pow_mul, orderOf_dvd_iff_pow_eq_one.1 h4, one_pow]
    rw [h1, h2, mul_one]
  letI : CommGroup C :=
    { (inferInstance : Group C) with mul_comm := fun a b => Subtype.ext (by
        obtain ⟨_, i, rfl⟩ := a
        obtain ⟨_, j, rfl⟩ := b
        exact (Commute.refl r).zpow_zpow i j) }
  let lin : AddChar (Additive C) ℂ → (C × P →* ℂˣ) := fun χ =>
    MonoidHom.toHomUnits
      { toFun := fun k => χ (Additive.ofMul k.1)
        map_one' := by rw [Prod.fst_one, ofMul_one, AddChar.map_zero_eq_one]
        map_mul' := fun a b => by rw [Prod.fst_mul, ofMul_mul, AddChar.map_add_eq_mul] }
  have hlin (χ) (k : C × P) : ((lin χ k : ℂˣ) : ℂ) = χ (Additive.ofMul k.1) := rfl
  let r' : C := ⟨r, hCr⟩
  let F : G → ℂ := ∑ χ : AddChar (Additive C) ℂ, χ (Additive.ofMul r'⁻¹) • ind φ fun k => (lin χ k : ℂ)
  have hFW : F ∈ W G := by
    refine sum_mem fun χ _ => ?_
    have h1 : χ (Additive.ofMul r'⁻¹) ∈ A G := by
      refine Algebra.subset_adjoin ?_
      change χ (Additive.ofMul r'⁻¹) ^ Fintype.card G = 1
      rw [← AddChar.map_nsmul_eq_pow, ← ofMul_pow, show r'⁻¹ ^ Fintype.card G = 1 from
        Subtype.ext (pow_card_eq_one (x := r⁻¹)), ofMul_one, AddChar.map_zero_eq_one]
    change (⟨_, h1⟩ : A G) • _ ∈ W G
    refine Submodule.smul_mem _ _ (Submodule.subset_span ?_)
    let e : C × P ≃* φ.range := MonoidHom.ofInjective hφ
    have h2 := ind_equiv φ.range.subtype e ((fun k => (lin χ k : ℂ)) ∘ e.symm)
    rw [show ((fun k => (lin χ k : ℂ)) ∘ e.symm) ∘ e = fun k => (lin χ k : ℂ) by funext k; simp] at h2
    refine ⟨φ.range, inferInstance, ⟨p, hp, C, P, inferInstance, hCp, hP, hcomm, range_prodHom hcomm⟩, _, ?_, h2⟩
    exact Ch.comp (linear_mem (lin χ)) e.symm.toMonoidHom
  refine ⟨n, hn, F, hFW, ?_⟩
  -- the value at `x`
  have hsum (k : C × P) : ∑ χ : AddChar (Additive C) ℂ, χ (Additive.ofMul r'⁻¹) * (lin χ k : ℂ) =
      if k.1 = r' then (Fintype.card C : ℂ) else 0 := by
    have h1 := AddChar.sum_apply_eq_ite (Additive.ofMul (r'⁻¹ * k.1))
    rw [Finset.sum_congr rfl fun χ _ => show χ (Additive.ofMul r'⁻¹) * (lin χ k : ℂ) =
      χ (Additive.ofMul (r'⁻¹ * k.1)) by rw [hlin, ofMul_mul, AddChar.map_add_eq_mul], h1]
    refine if_congr ?_ (congrArg _ (Fintype.card_congr Additive.toMul)) rfl
    rw [ofMul_eq_zero, inv_mul_eq_one, eq_comm]
  have hinner (y : G) : (∑ k : C × P, if φ k = y⁻¹ * x * y then (if k.1 = r' then (Fintype.card C : ℂ) else 0) else 0) =
      if y * r = r * y ∧ y⁻¹ * u * y ∈ P then (Fintype.card C : ℂ) else 0 := by
    split_ifs with h
    · rw [Finset.sum_eq_single (r', ⟨_, h.2⟩)]
      · rw [if_pos, if_pos rfl]
        change r * (y⁻¹ * u * y) = _
        have h1 : r = y⁻¹ * r * y := by rw [mul_assoc, ← h.1, inv_mul_cancel_left]
        conv_lhs => rw [h1]
        rw [hxu]; group
      · rintro ⟨c, v⟩ _ hk
        by_cases hc : c = r'
        · rw [if_neg]
          intro h2
          refine hk (Prod.ext hc (Subtype.ext ?_))
          rw [hc] at h2
          change r * (v : G) = _ at h2
          have h1 : r = y⁻¹ * r * y := by rw [mul_assoc, ← h.1, inv_mul_cancel_left]
          refine mul_left_cancel (a := r) (h2.trans ?_)
          change _ = r * (y⁻¹ * u * y)
          conv_rhs => rw [h1]
          rw [hxu]; group
        · rw [if_neg (c := c = r') hc, ite_self]
      · simp
    · refine Finset.sum_eq_zero ?_
      rintro ⟨c, v⟩ _
      by_cases hc : c = r'
      · rw [if_neg]
        intro h2
        rw [hc] at h2
        change r * (v : G) = _ at h2
        have h3 := hproj r v hCr v.2
        rw [h2] at h3
        have h4 : (y⁻¹ * x * y) ^ N = y⁻¹ * r * y := by
          have := conj_pow (i := N) (a := y⁻¹) (b := x)
          rw [inv_inv] at this
          rw [this, hr]
        rw [h4] at h3
        have h5 : y * r = r * y := by
          conv_lhs => rw [← h3]
          group
        refine h ⟨h5, ?_⟩
        have h6 : y⁻¹ * u * y = v := by
          refine mul_left_cancel (a := r) (Eq.trans ?_ h2.symm)
          conv_lhs => rw [← h3]
          rw [hxu]; group
        rw [h6]; exact v.2
      · rw [if_neg (c := c = r') hc, ite_self]
  have hval : F x = (Fintype.card (C × P) : ℂ)⁻¹ * ∑ y : G, ∑ k : C × P,
      if φ k = y⁻¹ * x * y then (if k.1 = r' then (Fintype.card C : ℂ) else 0) else 0 := by
    simp only [F, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, ind]
    simp only [← hsum]
    rw [Finset.sum_congr rfl fun χ _ => mul_left_comm _ _ _, ← Finset.mul_sum]
    congr 1
    simp only [Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun y _ => ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ => ?_
    split_ifs
    · rfl
    · simp
  rw [hval, Finset.sum_congr rfl fun y _ => hinner y, ← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul,
    ← Fintype.card_subtype, ← Nat.card_eq_fintype_card (α := {y // _}), hcount, Fintype.card_prod,
    Nat.card_eq_fintype_card]
  have h1 := card_ne C
  have h2 := card_ne P
  push_cast
  field_simp

/-- There is a function in `W` with the value `1` at a given point. -/
theorem exists_one (x : G) : ∃ F ∈ W G, F x = 1 := by
  let J : Ideal ℤ :=
    { carrier := {a | ∃ F ∈ W G, F x = a}
      zero_mem' := ⟨0, zero_mem _, by simp⟩
      add_mem' := by
        rintro a b ⟨F, hF, h⟩ ⟨F', hF', h'⟩
        exact ⟨F + F', add_mem hF hF', by rw [Pi.add_apply, h, h']; push_cast; rfl⟩
      smul_mem' := by
        rintro c a ⟨F, hF, h⟩
        exact ⟨c • F, zsmul_mem hF c, by rw [Pi.smul_apply, h, zsmul_eq_mul, smul_eq_mul]; push_cast; rfl⟩ }
  have hJ : J = ⊤ := by
    obtain ⟨d, hd⟩ := (IsPrincipalIdealRing.principal J).1
    by_contra hne
    have h1 : d.natAbs ≠ 1 := fun h => hne (by
      rw [hd]; exact Ideal.span_singleton_eq_top.2 (Int.isUnit_iff_natAbs_eq.2 h))
    obtain ⟨p, hp, hpd⟩ := Nat.exists_prime_and_dvd h1
    obtain ⟨n, hn, F, hF, h⟩ := exists_local hp x
    have h2 : (n : ℤ) ∈ J := ⟨F, hF, by rw [h]; push_cast; rfl⟩
    rw [hd] at h2
    have h3 := Ideal.mem_span_singleton.1 h2
    exact hn (Int.natCast_dvd_natCast.1 ((Int.natCast_dvd.2 hpd).trans h3))
  obtain ⟨F, hF, h⟩ : (1 : ℤ) ∈ J := hJ ▸ Submodule.mem_top
  exact ⟨F, hF, by simpa using h⟩

theorem one_mem_W : (1 : G → ℂ) ∈ W G := by
  classical
  choose F hF h1 using exists_one (G := G)
  have h (s : Finset G) : 1 - ∏ x ∈ s, (1 - F x) ∈ W G := by
    induction s using Finset.induction_on with
    | empty => simp
    | insert x s hx ih =>
      rw [Finset.prod_insert hx]
      have : 1 - (1 - F x) * ∏ x ∈ s, (1 - F x) =
        F x + (1 - ∏ x ∈ s, (1 - F x)) - F x * (1 - ∏ x ∈ s, (1 - F x)) := by ring
      rw [this]
      exact sub_mem (add_mem (hF x) ih) (W_mul (hF x) ih)
  have h2 : ∏ x : G, (1 - F x) = 0 := by
    funext y
    rw [Finset.prod_apply]
    exact Finset.prod_eq_zero (Finset.mem_univ y) (by simp [h1])
  have := h Finset.univ
  rwa [h2, sub_zero] at this

theorem A_finite : Module.Finite ℤ (A G) := by
  have h1 : {z : ℂ | z ^ Fintype.card G = 1}.Finite := by
    have h2 : (Polynomial.X ^ Fintype.card G - Polynomial.C (1 : ℂ)) ≠ 0 :=
      Polynomial.X_pow_sub_C_ne_zero Fintype.card_pos 1
    refine (Polynomial.finite_setOf_isRoot h2).subset fun z hz => ?_
    have hz' : z ^ Fintype.card G = 1 := hz
    simp [hz']
  refine Module.Finite.iff_fg.2 (fg_adjoin_of_finite h1 fun z hz => ?_)
  have hz' : z ^ Fintype.card G = 1 := hz
  exact IsIntegral.of_pow Fintype.card_pos (hz' ▸ isIntegral_one)

/-- A linear retraction to the integers. -/
theorem exists_retraction : ∃ π : A G →ₗ[ℤ] ℤ, π 1 = 1 := by
  haveI := A_finite (G := G)
  let f : ℤ →ₗ[ℤ] A G := LinearMap.toSpanSingleton ℤ (A G) 1
  have hf (n : ℤ) : f n = n := by simp [f]
  have hfinj : Function.Injective f := fun m n h => by
    rw [hf, hf] at h
    have := congrArg (Subtype.val : A G → ℂ) h
    push_cast at this
    exact_mod_cast this
  haveI : Module.IsTorsionFree ℤ (A G ⧸ LinearMap.range f) := by
    refine Module.IsTorsionFree.of_smul_eq_zero fun n q h => ?_
    obtain ⟨a, rfl⟩ := Submodule.mkQ_surjective _ q
    by_cases hn : n = 0
    · exact .inl hn
    right
    rw [← map_smul, Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero] at h
    obtain ⟨m, hm⟩ := h
    rw [hf] at hm
    have h1 : (m : ℂ) = n * (a : ℂ) := by
      have := congrArg (Subtype.val : A G → ℂ) hm
      push_cast at this
      rw [this, zsmul_eq_mul]
    have hn' : (n : ℂ) ≠ 0 := by exact_mod_cast hn
    have h2 : (a : ℂ) = algebraMap ℚ ℂ (m / n) := by
      rw [map_div₀, eq_div_iff (by simpa using hn')]; simp [h1, mul_comm]
    have h3 : IsIntegral ℤ (a : ℂ) := by
      have := IsIntegral.of_finite ℤ a
      exact this.map (A G).val
    rw [h2, isIntegral_algebraMap_iff] at h3
    obtain ⟨j, hj⟩ := IsIntegrallyClosed.isIntegral_iff.1 h3
    rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]
    refine ⟨j, ?_⟩
    rw [hf]
    refine Subtype.ext ?_
    rw [h2, ← hj]; simp
  obtain ⟨s, hs⟩ := Module.projective_lifting_property (LinearMap.range f).mkQ LinearMap.id
    (Submodule.mkQ_surjective _)
  have hs' (q) : (LinearMap.range f).mkQ (s q) = q := LinearMap.congr_fun hs q
  let e : ℤ ≃ₗ[ℤ] LinearMap.range f := LinearEquiv.ofInjective f hfinj
  let g : A G →ₗ[ℤ] LinearMap.range f :=
    (LinearMap.id - s ∘ₗ (LinearMap.range f).mkQ).codRestrict _ fun a => by
      refine (Submodule.Quotient.mk_eq_zero (LinearMap.range f)).1 ?_
      change (LinearMap.range f).mkQ (a - s ((LinearMap.range f).mkQ a)) = 0
      rw [map_sub, hs', sub_self]
  refine ⟨e.symm.toLinearMap ∘ₗ g, ?_⟩
  rw [LinearMap.comp_apply]
  refine (LinearEquiv.symm_apply_eq e).2 (Subtype.ext ?_)
  have h1 : (1 : A G) ∈ LinearMap.range f := ⟨1, by rw [hf]; simp⟩
  have h2 : (LinearMap.range f).mkQ 1 = 0 := by
    rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero]; exact h1
  change 1 - s ((LinearMap.range f).mkQ 1) = f 1
  rw [h2, map_zero, sub_zero, hf]; simp

/-- The constant function is an integral combination of functions in `El G`. -/
theorem one_mem_closure : (1 : G → ℂ) ∈ AddSubgroup.closure (El G) := by
  have hcl {F : G → ℂ} (h : F ∈ AddSubgroup.closure (El G)) : F ∈ classFunction G ℂ :=
    (AddSubgroup.closure_le (K := (classFunction G ℂ).toAddSubgroup)).2 (fun F h => ch_class (El.ch h)) h
  have key {F : G → ℂ} (hF : F ∈ W G) : ∀ π : A G →ₗ[ℤ] ℤ, ∃ F' ∈ AddSubgroup.closure (El G),
      ∀ χ, IsIrrChar χ → ∃ a : A G, charInner χ F = a ∧ charInner χ F' = π a := by
    induction hF using Submodule.span_induction with
    | mem F h =>
      intro π
      refine ⟨π 1 • F, zsmul_mem (AddSubgroup.subset_closure h) _, fun χ hχ => ?_⟩
      obtain ⟨n, hn⟩ := inner_nat (irr_ch hχ) (El.ch h)
      refine ⟨n, by rw [hn]; simp, ?_⟩
      rw [← innerL_apply, map_zsmul, innerL_apply, hn, show ((n : ℕ) : A G) = (n : ℤ) • 1 by simp, map_smul]
      simp [mul_comm]
    | zero => exact fun π => ⟨0, zero_mem _, fun χ _ => ⟨0, by rw [← innerL_apply]; simp, by rw [← innerL_apply]; simp⟩⟩
    | add F₁ F₂ _ _ h₁ h₂ =>
      intro π
      obtain ⟨F₁', h1, h1'⟩ := h₁ π
      obtain ⟨F₂', h2, h2'⟩ := h₂ π
      refine ⟨F₁' + F₂', add_mem h1 h2, fun χ hχ => ?_⟩
      obtain ⟨a, ha, ha'⟩ := h1' χ hχ
      obtain ⟨b, hb, hb'⟩ := h2' χ hχ
      refine ⟨a + b, ?_, ?_⟩
      · rw [← innerL_apply, map_add, innerL_apply, innerL_apply, ha, hb]; rfl
      · rw [← innerL_apply, map_add, innerL_apply, innerL_apply, ha', hb', map_add]; push_cast; rfl
    | smul b F _ h =>
      intro π
      obtain ⟨F', h1, h1'⟩ := h (π ∘ₗ LinearMap.mulLeft ℤ b)
      refine ⟨F', h1, fun χ hχ => ?_⟩
      obtain ⟨a, ha, ha'⟩ := h1' χ hχ
      refine ⟨b * a, ?_, ha'⟩
      change charInner χ ((b : ℂ) • F) = (b : ℂ) * (a : ℂ)
      rw [← innerL_apply, map_smul, innerL_apply, ha, smul_eq_mul]
  obtain ⟨π, hπ⟩ := exists_retraction (G := G)
  obtain ⟨F', h1, h2⟩ := key one_mem_W π
  suffices h : (1 : G → ℂ) = F' by rw [h]; exact h1
  refine class_ext (ch_class one_mem_Ch) (hcl h1) fun χ hχ => ?_
  obtain ⟨a, ha, ha'⟩ := h2 χ hχ
  obtain ⟨n, hn⟩ := inner_nat (irr_ch hχ) one_mem_Ch
  have h3 : a = (n : ℤ) • 1 := Subtype.ext (by rw [← ha, hn]; simp)
  rw [ha', hn, h3, map_smul, hπ]; simp

open scoped Classical in
/-- The function on `G` that is induced from the function `f` on the subgroup `H`:
`g ↦ |H|⁻¹ ∑ f (x⁻¹ g x)`, where the sum is over the `x` in `G` with `x⁻¹ g x ∈ H`. -/
noncomputable def induced (H : Subgroup G) (f : H → ℂ) (g : G) : ℂ :=
  (Nat.card H : ℂ)⁻¹ * ∑ x : G, if h : x⁻¹ * g * x ∈ H then f ⟨x⁻¹ * g * x, h⟩ else 0

theorem induced_eq (H : Subgroup G) [Fintype H] (f : H → ℂ) : induced H f = ind H.subtype f := by
  classical
  funext g
  rw [induced, ind, Nat.card_eq_fintype_card]
  congr 1
  refine Finset.sum_congr rfl fun x _ => ?_
  split_ifs with h
  · rw [Finset.sum_eq_single ⟨_, h⟩]
    · exact (if_pos rfl).symm
    · intro k _ hk
      rw [if_neg]; exact fun h => hk (Subtype.ext h)
    · simp
  · refine (Finset.sum_eq_zero fun k _ => if_neg fun h' => h ?_).symm
    rw [← h']; exact k.2

/-- Q4958218, **Brauer's theorem on induced characters**: every character of a finite group `G` is a linear
combination with integer coefficients of functions that are induced from linear characters (homomorphisms to
the multiplicative group of `ℂ`) of elementary subgroups of `G`. -/
theorem brauer_induced {V : Type*} [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]
    (ρ : Representation ℂ G V) : ρ.character ∈ AddSubgroup.closure
      {F | ∃ H : Subgroup G, IsElementary H ∧ ∃ l : H →* ℂˣ, F = induced H fun h => (l h : ℂ)} := by
  have h1 : ρ.character ∈ AddSubgroup.closure (El G) := by
    have hχ := character_mem_Ch ρ
    have h2 : ∀ F ∈ AddSubgroup.closure (El G), ρ.character * F ∈ AddSubgroup.closure (El G) := by
      intro F hF
      induction hF using AddSubgroup.closure_induction with
      | mem F h => exact AddSubgroup.subset_closure (El.mul h hχ)
      | zero => rw [mul_zero]; exact zero_mem _
      | add _ _ _ _ h h' => rw [mul_add]; exact add_mem h h'
      | neg _ _ h => rw [mul_neg]; exact neg_mem h
    have := h2 1 one_mem_closure
    rwa [mul_one] at this
  refine (AddSubgroup.closure_le _).2 ?_ h1
  rintro _ ⟨H, _, hH, ψ, hψ, rfl⟩
  haveI := hH.isNilpotent
  have h2 := nilpotent_monomial _ H rfl ψ hψ
  change ind H.subtype ψ ∈ AddSubgroup.closure _
  clear hψ
  induction h2 using AddSubmonoid.closure_induction with
  | mem ψ h =>
    classical
    obtain ⟨K, _, _, φ, hφ, l, rfl⟩ := h
    rw [ind_ind]
    have hinj : Function.Injective (H.subtype.comp φ) := H.subtype_injective.comp hφ
    let e : K ≃* (H.subtype.comp φ).range := MonoidHom.ofInjective hinj
    have h2 := ind_equiv (H.subtype.comp φ).range.subtype e ((fun k => (l k : ℂ)) ∘ e.symm)
    rw [show ((fun k => (l k : ℂ)) ∘ e.symm) ∘ e = fun k => (l k : ℂ) by funext k; simp, ← induced_eq] at h2
    refine AddSubgroup.subset_closure ⟨_, hH.mono ?_, l.comp e.symm.toMonoidHom, h2⟩
    rintro _ ⟨k, rfl⟩
    exact (φ k).2
  | zero => rw [ind_zero]; exact zero_mem _
  | add _ _ _ _ h h' => rw [ind_add]; exact add_mem h h'

end main

end Thousand.Algebra2BrauerInduced
