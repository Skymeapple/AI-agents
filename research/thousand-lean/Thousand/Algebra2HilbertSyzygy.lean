import Mathlib.Algebra.Polynomial.Module.Basic
import Mathlib.Algebra.Polynomial.Module.TensorProduct
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.Algebra.MvPolynomial.Equiv
import Mathlib.LinearAlgebra.FreeModule.Finite.Basic
import Mathlib.Algebra.Module.Projective
import Mathlib.Tactic

/-! # Hilbert's syzygy theorem -/

open Module Polynomial

universe u v

namespace Thousand.Algebra2HilbertSyzygy

/-- `M` has a resolution of length at most `n` by finitely generated free modules. -/
def FR (R : Type u) [CommRing R] : ℕ → ∀ (M : Type u) [AddCommGroup M] [Module R M], Prop
  | 0, M, _, _ => Module.Free R M ∧ Module.Finite R M
  | n + 1, M, _, _ => ∃ (m : ℕ) (f : (Fin m → R) →ₗ[R] M), Function.Surjective f ∧ FR R n (LinearMap.ker f)

section general

variable {R : Type u} [CommRing R]

theorem FR.equiv {n : ℕ} : ∀ {M N : Type u} [AddCommGroup M] [Module R M] [AddCommGroup N] [Module R N]
    (_ : M ≃ₗ[R] N), FR R n M → FR R n N := by
  induction n with
  | zero =>
    rintro M N _ _ _ _ e ⟨h1, h2⟩
    exact ⟨Module.Free.of_equiv e, Module.Finite.equiv e⟩
  | succ n ih =>
    rintro M N _ _ _ _ e ⟨m, f, hf, h⟩
    refine ⟨m, e.toLinearMap ∘ₗ f, e.surjective.comp hf, ih (LinearEquiv.ofEq _ _ ?_) h⟩
    ext x; simp

theorem FR.step {n : ℕ} {M F : Type u} [AddCommGroup M] [Module R M] [AddCommGroup F] [Module R F]
    [Module.Free R F] [Module.Finite R F] (f : F →ₗ[R] M) (hf : Function.Surjective f)
    (h : FR R n (LinearMap.ker f)) : FR R (n + 1) M := by
  rcases subsingleton_or_nontrivial R with hR | hR
  · have := Module.subsingleton R M
    have := Module.subsingleton R F
    refine ⟨0, 0, fun x => ⟨0, Subsingleton.elim _ _⟩, h.equiv ?_⟩
    have := Module.subsingleton R (LinearMap.ker f)
    have := Module.subsingleton R (LinearMap.ker (0 : (Fin 0 → R) →ₗ[R] M))
    exact 0
  · let e := (Module.finBasis R F).equivFun
    refine ⟨_, f ∘ₗ e.symm.toLinearMap, hf.comp e.symm.surjective, h.equiv ?_⟩
    refine (e.submoduleMap (LinearMap.ker f)).trans (LinearEquiv.ofEq _ _ ?_)
    ext x
    simp only [Submodule.mem_map, LinearMap.mem_ker, LinearMap.comp_apply]
    constructor
    · rintro ⟨y, hy, rfl⟩; simpa using hy
    · intro h; exact ⟨e.symm x, h, by simp⟩

theorem FR.of_subsingleton (n : ℕ) : ∀ (M : Type u) [AddCommGroup M] [Module R M] [Subsingleton M], FR R n M := by
  induction n with
  | zero => intro M _ _ _; exact ⟨inferInstance, inferInstance⟩
  | succ n ih =>
    intro M _ _ _
    exact ⟨0, 0, fun x => ⟨0, Subsingleton.elim _ _⟩, ih _⟩

theorem FR.succ {n : ℕ} : ∀ {M : Type u} [AddCommGroup M] [Module R M], FR R n M → FR R (n + 1) M := by
  induction n with
  | zero =>
    rintro M _ _ ⟨h1, h2⟩
    refine FR.step (LinearMap.id : M →ₗ[R] M) Function.surjective_id ?_
    have : Subsingleton (LinearMap.ker (LinearMap.id : M →ₗ[R] M)) := by
      rw [LinearMap.ker_id]; infer_instance
    exact FR.of_subsingleton 0 _
  | succ n ih =>
    rintro M _ _ ⟨m, f, hf, h⟩
    exact ⟨m, f, hf, ih h⟩

/-- Extensions. -/
theorem FR.ext {n : ℕ} : ∀ {M₁ M₂ M₃ : Type u} [AddCommGroup M₁] [Module R M₁] [AddCommGroup M₂] [Module R M₂]
    [AddCommGroup M₃] [Module R M₃] (i : M₁ →ₗ[R] M₂) (p : M₂ →ₗ[R] M₃), Function.Injective i →
    Function.Surjective p → Function.Exact i p → FR R n M₁ → FR R n M₃ → FR R n M₂ := by
  induction n with
  | zero =>
    rintro M₁ M₂ M₃ _ _ _ _ _ _ i p hi hp he ⟨h1, h2⟩ ⟨h3, h4⟩
    obtain ⟨s, hs⟩ := Module.projective_lifting_property p LinearMap.id hp
    have h5 (x) : p (s x) = x := LinearMap.congr_fun hs x
    have hb : Function.Bijective (i.coprod s) := by
      constructor
      · rw [injective_iff_map_eq_zero]
        rintro ⟨a, b⟩ h
        rw [LinearMap.coprod_apply] at h
        have h6 : b = 0 := by
          have := congrArg p h
          rwa [map_add, he.apply_apply_eq_zero, zero_add, h5, map_zero] at this
        subst h6
        have h7 : i a = 0 := by simpa using h
        rw [hi (h7.trans (map_zero i).symm)]; rfl
      · intro x
        obtain ⟨a, ha⟩ := (he (x - s (p x))).1 (by rw [map_sub, h5, sub_self])
        exact ⟨(a, p x), by rw [LinearMap.coprod_apply, ha, sub_add_cancel]⟩
    exact ⟨Module.Free.of_equiv (LinearEquiv.ofBijective _ hb), Module.Finite.equiv (LinearEquiv.ofBijective _ hb)⟩
  | succ n ih =>
    rintro M₁ M₂ M₃ _ _ _ _ _ _ i p hi hp he ⟨a, f, hf, h1⟩ ⟨b, g, hg, h3⟩
    obtain ⟨s, hs⟩ := Module.projective_lifting_property p g hp
    have h5 (x) : p (s x) = g x := LinearMap.congr_fun hs x
    let q : (Fin a → R) × (Fin b → R) →ₗ[R] M₂ := (i ∘ₗ f).coprod s
    have hq (x y) : q (x, y) = i (f x) + s y := rfl
    have hpq (x y) : p (q (x, y)) = g y := by rw [hq, map_add, he.apply_apply_eq_zero, zero_add, h5]
    refine FR.step q ?_ ?_
    · intro x
      obtain ⟨y, hy⟩ := hg (p x)
      obtain ⟨z, hz⟩ := (he (x - s y)).1 (by rw [map_sub, h5, hy, sub_self])
      obtain ⟨w, rfl⟩ := hf z
      exact ⟨(w, y), by rw [hq, hz, sub_add_cancel]⟩
    · let i' : LinearMap.ker f →ₗ[R] LinearMap.ker q :=
        ((LinearMap.inl R _ _).comp (LinearMap.ker f).subtype).codRestrict _ fun x => by
          rw [LinearMap.mem_ker]
          refine (hq x.1 0).trans ?_
          rw [show f x.1 = 0 from x.2, map_zero, map_zero, add_zero]
      let p' : LinearMap.ker q →ₗ[R] LinearMap.ker g :=
        ((LinearMap.snd R _ _).comp (LinearMap.ker q).subtype).codRestrict _ fun x => by
          rw [LinearMap.mem_ker]
          refine (hpq x.1.1 x.1.2).symm.trans ?_
          rw [show q (x.1.1, x.1.2) = 0 from x.2, map_zero]
      refine ih i' p' ?_ ?_ ?_ h1 h3
      · intro x y h
        exact Subtype.ext (congrArg (fun z => z.1.1) h)
      · rintro ⟨y, hy⟩
        obtain ⟨z, hz⟩ := (he (s y)).1 (by rw [h5]; exact hy)
        obtain ⟨w, rfl⟩ := hf z
        exact ⟨⟨(-w, y), by rw [LinearMap.mem_ker, hq, map_neg, map_neg, hz, neg_add_cancel]⟩, rfl⟩
      · rintro ⟨⟨x, y⟩, hxy⟩
        constructor
        · intro h
          have hy : y = 0 := congrArg Subtype.val h
          subst hy
          rw [LinearMap.mem_ker, hq, map_zero, add_zero] at hxy
          exact ⟨⟨x, hi (hxy.trans (map_zero i).symm)⟩, rfl⟩
        · rintro ⟨z, hz⟩
          refine Subtype.ext ?_
          exact (congrArg (fun z => z.1.2) hz).symm

/-- Cokernels. -/
theorem FR.coker {n : ℕ} {M₁ M₂ M₃ : Type u} [AddCommGroup M₁] [Module R M₁] [AddCommGroup M₂] [Module R M₂]
    [AddCommGroup M₃] [Module R M₃] (i : M₁ →ₗ[R] M₂) (p : M₂ →ₗ[R] M₃) (hi : Function.Injective i)
    (hp : Function.Surjective p) (he : Function.Exact i p) (h1 : FR R n M₁) (h2 : FR R n M₂) :
    FR R (n + 1) M₃ := by
  obtain ⟨m, f, hf, h⟩ := h2.succ
  refine ⟨m, p ∘ₗ f, hp.comp hf, ?_⟩
  let e := LinearEquiv.ofInjective i hi
  have hr (x : LinearMap.ker (p ∘ₗ f)) : f x.1 ∈ LinearMap.range i := (he _).1 x.2
  let q : LinearMap.ker (p ∘ₗ f) →ₗ[R] M₁ :=
    e.symm.toLinearMap ∘ₗ (f ∘ₗ (LinearMap.ker (p ∘ₗ f)).subtype).codRestrict _ hr
  have hq (x) : i (q x) = f x.1 := congrArg Subtype.val (e.apply_symm_apply ⟨f x.1, hr x⟩)
  have hK : LinearMap.ker f ≤ LinearMap.ker (p ∘ₗ f) := LinearMap.ker_le_ker_comp f p
  refine FR.ext (Submodule.inclusion hK) q (Submodule.inclusion_injective hK) ?_ ?_ h h1
  · intro y
    obtain ⟨x, hx⟩ := hf (i y)
    have hx' : x ∈ LinearMap.ker (p ∘ₗ f) := by
      rw [LinearMap.mem_ker, LinearMap.comp_apply, hx, he.apply_apply_eq_zero]
    exact ⟨⟨x, hx'⟩, hi ((hq _).trans hx)⟩
  · intro x
    constructor
    · intro h
      have h3 : f x.1 = 0 := by rw [← hq, h, map_zero]
      exact ⟨⟨x.1, h3⟩, rfl⟩
    · rintro ⟨y, rfl⟩
      exact hi ((hq _).trans (y.2.trans (map_zero i).symm))

end general

section polynomial

variable {R : Type u} [CommRing R]

theorem poly_coeff_map {A B : Type u} [AddCommGroup A] [Module R A] [AddCommGroup B] [Module R B]
    (f : A →ₗ[R] B) (g : PolynomialModule R A) (n : ℕ) :
    (PolynomialModule.map R f g).coeff n = f (g.coeff n) := rfl

/-- The extension of a linear map to the polynomial modules. -/
noncomputable def pmap {A B : Type u} [AddCommGroup A] [Module R A] [AddCommGroup B] [Module R B]
    (f : A →ₗ[R] B) : PolynomialModule R A →ₗ[R[X]] PolynomialModule R B :=
  { PolynomialModule.map R f with
    map_smul' := fun p g => by
      refine (PolynomialModule.map_smul R f p g).trans ?_
      rw [Algebra.algebraMap_self, Polynomial.map_id]; rfl }

theorem pmap_coeff {A B : Type u} [AddCommGroup A] [Module R A] [AddCommGroup B] [Module R B]
    (f : A →ₗ[R] B) (g : PolynomialModule R A) (n : ℕ) : (pmap f g).coeff n = f (g.coeff n) := rfl

theorem pmap_surjective {A B : Type u} [AddCommGroup A] [Module R A] [AddCommGroup B] [Module R B]
    (f : A →ₗ[R] B) (hf : Function.Surjective f) : Function.Surjective (pmap f) := by
  intro g
  induction g using PolynomialModule.induction_linear with
  | zero => exact ⟨0, map_zero _⟩
  | add x y hx hy =>
    obtain ⟨a, rfl⟩ := hx
    obtain ⟨b, rfl⟩ := hy
    exact ⟨a + b, map_add _ _ _⟩
  | single n b =>
    obtain ⟨a, rfl⟩ := hf b
    exact ⟨PolynomialModule.single R n a, PolynomialModule.map_single R f n a⟩

theorem FR.poly {n : ℕ} : ∀ {M : Type u} [AddCommGroup M] [Module R M], FR R n M →
    FR R[X] n (PolynomialModule R M) := by
  have free (M : Type u) [AddCommGroup M] [Module R M] [Module.Free R M] [Module.Finite R M] :
      Module.Free R[X] (PolynomialModule R M) ∧ Module.Finite R[X] (PolynomialModule R M) :=
    ⟨Module.Free.of_equiv (PolynomialModule.polynomialTensorProductLEquivPolynomialModule R M),
      Module.Finite.equiv (PolynomialModule.polynomialTensorProductLEquivPolynomialModule R M)⟩
  induction n with
  | zero => rintro M _ _ ⟨_, _⟩; exact free M
  | succ n ih =>
    rintro M _ _ ⟨m, f, hf, h⟩
    obtain ⟨_, _⟩ := free (Fin m → R)
    refine FR.step (pmap f) (pmap_surjective f hf) ((ih h).equiv ?_)
    have hj (g : PolynomialModule R (LinearMap.ker f)) :
        pmap (LinearMap.ker f).subtype g ∈ LinearMap.ker (pmap f) := by
      refine PolynomialModule.coeff_injective (Finsupp.ext fun n => ?_)
      rw [pmap_coeff, pmap_coeff]; exact (g.coeff n).2
    refine LinearEquiv.ofBijective ((pmap (LinearMap.ker f).subtype).codRestrict _ hj) ⟨?_, ?_⟩
    · intro g g' h
      refine PolynomialModule.coeff_injective (Finsupp.ext fun n => Subtype.ext ?_)
      exact congrArg (fun z => z.1.coeff n) h
    · rintro ⟨g, hg⟩
      have hg' (n) : f (g.coeff n) = 0 := by rw [← pmap_coeff, show pmap f g = 0 from hg]; rfl
      refine ⟨PolynomialModule.ofCoeff R (Finsupp.onFinset g.coeff.support (fun n => ⟨g.coeff n, hg' n⟩)
        fun n hn => Finsupp.mem_support_iff.2 fun h => hn (Subtype.ext h)), Subtype.ext ?_⟩
      exact PolynomialModule.coeff_injective (Finsupp.ext fun n => rfl)

variable {M : Type u} [AddCommGroup M] [Module R[X] M] [Module R M] [IsScalarTower R R[X] M]

/-- Multiplication by `X ^ j`. -/
noncomputable def mulX (j : ℕ) : M →ₗ[R] M where
  toFun m := (X ^ j : R[X]) • m
  map_add' := smul_add _
  map_smul' c m := smul_algebra_smul_comm c _ m

theorem mulX_mulX (i j : ℕ) (m : M) : mulX (R := R) i (mulX (R := R) j m) = mulX (R := R) (i + j) m := by
  change (X ^ i : R[X]) • (X ^ j : R[X]) • m = (X ^ (i + j) : R[X]) • m
  rw [smul_smul, pow_add]

/-- The evaluation map from `B[X]` to `M` for a submodule `B` over `R`. -/
noncomputable def ev₀ (B : Submodule R M) : PolynomialModule R B →ₗ[R] M :=
  (Finsupp.lsum R fun j => (mulX j) ∘ₗ B.subtype) ∘ₗ (PolynomialModule.coeffLinearEquiv R R).toLinearMap

theorem ev₀_single (B : Submodule R M) (j : ℕ) (b : B) :
    ev₀ B (PolynomialModule.single R j b) = (X ^ j : R[X]) • (b : M) := by
  refine (Finsupp.sum_single_index ?_).trans rfl
  exact map_zero ((mulX j) ∘ₗ B.subtype)

/-- The same as a linear map over `R[X]`. -/
noncomputable def ev (B : Submodule R M) : PolynomialModule R B →ₗ[R[X]] M :=
  { ev₀ B with
    map_smul' := fun p g => by
      change ev₀ B (p • g) = p • ev₀ B g
      induction g using PolynomialModule.induction_linear with
      | zero => rw [smul_zero, map_zero, smul_zero]
      | add x y hx hy => rw [smul_add, map_add, map_add, smul_add, hx, hy]
      | single j b =>
        induction p using Polynomial.induction_on' with
        | add p q hp hq => rw [add_smul, add_smul, map_add, hp, hq]
        | monomial i c =>
          rw [PolynomialModule.monomial_smul_single, ev₀_single, ev₀_single, ← smul_X_eq_monomial,
            smul_assoc, smul_smul, ← pow_add, Submodule.coe_smul]
          exact smul_algebra_smul_comm c _ _ }

theorem ev_single (B : Submodule R M) (j : ℕ) (b : B) :
    ev B (PolynomialModule.single R j b) = (X ^ j : R[X]) • (b : M) := ev₀_single B j b

/-- The map `g ↦ X g - ξ g` where `ξ` is induced by the multiplication by `X` on `M`. -/
noncomputable def D {A B : Submodule R M} (h : A ≤ B) (h' : ∀ a ∈ A, mulX (R := R) 1 a ∈ B) :
    PolynomialModule R A →ₗ[R[X]] PolynomialModule R B :=
  (X : R[X]) • pmap (Submodule.inclusion h) - pmap ((mulX 1).restrict h')

theorem D_single {A B : Submodule R M} (h : A ≤ B) (h' : ∀ a ∈ A, mulX (R := R) 1 a ∈ B) (j : ℕ) (a : A) :
    D h h' (PolynomialModule.single R j a) =
      PolynomialModule.single R (j + 1) (Submodule.inclusion h a) -
        PolynomialModule.single R j ⟨mulX (R := R) 1 a, h' a a.2⟩ := by
  have h1 (f : A →ₗ[R] B) : pmap f (PolynomialModule.single R j a) = PolynomialModule.single R j (f a) :=
    PolynomialModule.map_single R f j a
  rw [D, LinearMap.sub_apply, LinearMap.smul_apply, h1, h1, ← monomial_one_one_eq_X,
    PolynomialModule.monomial_smul_single, one_smul, add_comm 1 j]
  rfl

theorem D_coeff {A B : Submodule R M} (h : A ≤ B) (h' : ∀ a ∈ A, mulX (R := R) 1 a ∈ B)
    (g : PolynomialModule R A) (n : ℕ) :
    ((D h h' g).coeff (n + 1) : M) = g.coeff n - mulX (R := R) 1 (g.coeff (n + 1) : M) := by
  rw [D, LinearMap.sub_apply, LinearMap.smul_apply, ← monomial_one_one_eq_X]
  have : ((monomial 1 (1 : R)) • pmap (Submodule.inclusion h) g).coeff (n + 1) =
      Submodule.inclusion h (g.coeff n) := by
    rw [PolynomialModule.monomial_smul_apply, if_pos (by omega), one_smul, pmap_coeff]; rfl
  change ((((monomial 1 (1 : R)) • pmap (Submodule.inclusion h) g).coeff (n + 1) : B) : M) - _ = _
  rw [this]; rfl

theorem D_injective {A B : Submodule R M} (h : A ≤ B) (h' : ∀ a ∈ A, mulX (R := R) 1 a ∈ B) :
    Function.Injective (D h h') := by
  rw [injective_iff_map_eq_zero]
  intro g hg
  have h1 (n) (hn : g.coeff (n + 1) = 0) : g.coeff n = 0 := by
    have := D_coeff h h' g n
    rw [hg, hn] at this
    refine Subtype.ext ?_
    simpa using this.symm
  obtain ⟨N, hN⟩ : ∃ N, ∀ n, N ≤ n → g.coeff n = 0 := by
    refine ⟨g.coeff.support.sup id + 1, fun n hn => Finsupp.notMem_support_iff.1 fun h => ?_⟩
    have := Finset.le_sup (f := id) h
    simp only [id] at this; omega
  have h2 (k) : ∀ n, N ≤ n + k → g.coeff n = 0 := by
    induction k with
    | zero => exact fun n hn => hN n hn
    | succ k ih => exact fun n hn => h1 n (ih (n + 1) (by omega))
  exact PolynomialModule.coeff_injective (Finsupp.ext fun n => h2 N n (by omega))

/-- If all finitely generated modules over the noetherian ring `R` have resolutions of length at most `n`,
then those over `R[X]` have resolutions of length at most `n + 1`. -/
theorem FR.polynomial_step [IsNoetherianRing R] {n : ℕ}
    (hR : ∀ (B : Type u) [AddCommGroup B] [Module R B] [Module.Finite R B], FR R n B)
    [Module.Finite R[X] M] : FR R[X] (n + 1) M := by
  obtain ⟨G, hG⟩ := (Module.Finite.fg_top : (⊤ : Submodule R[X] M).FG)
  let U : Submodule R M := Submodule.span R G
  obtain ⟨N, hN0, hN⟩ : ∃ N : ℕ → Submodule R M, N 0 = ⊥ ∧ ∀ j, N (j + 1) = N j ⊔ U.map (mulX j) :=
    ⟨fun j => Nat.rec ⊥ (fun j N => N ⊔ U.map (mulX j)) j, rfl, fun _ => rfl⟩
  have hmono : Monotone N := monotone_nat_of_le_succ fun j => hN j ▸ le_sup_left
  have hfin (j) : (N j).FG := by
    induction j with
    | zero => rw [hN0]; exact Submodule.fg_bot
    | succ j ih => rw [hN]; exact ih.sup ((Submodule.fg_span G.finite_toSet).map _)
  have hX1 (j) : ∀ m ∈ N j, mulX (R := R) 1 m ∈ N (j + 1) := by
    induction j with
    | zero => intro m hm; rw [hN0, Submodule.mem_bot] at hm; rw [hm, map_zero]; exact zero_mem _
    | succ j ih =>
      intro m hm
      obtain ⟨a, ha, b, hb, rfl⟩ := Submodule.mem_sup.1 (hN j ▸ hm)
      obtain ⟨u, hu, rfl⟩ := hb
      rw [map_add, mulX_mulX, hN (j + 1)]
      exact Submodule.add_mem_sup (ih a ha) ⟨u, hu, by rw [add_comm]⟩
  have hX (i j) : ∀ m ∈ N j, mulX (R := R) i m ∈ N (j + i) := by
    induction i with
    | zero => intro m hm; change (X ^ 0 : R[X]) • m ∈ _; rwa [pow_zero, one_smul]
    | succ i ih =>
      intro m hm
      rw [add_comm i 1, ← mulX_mulX, add_comm 1 i, ← add_assoc]
      exact hX1 _ _ (ih m hm)
  -- the filtration is strict from some point on
  have hUn : IsNoetherian R U := isNoetherian_of_fg_of_noetherian U (Submodule.fg_span G.finite_toSet)
  let K : ℕ →o Submodule R U :=
    ⟨fun j => (N j).comap ((mulX j) ∘ₗ U.subtype), monotone_nat_of_le_succ fun j u hu => by
      have := hX1 j _ hu
      change mulX (R := R) 1 (mulX (R := R) j u.1) ∈ N (j + 1) at this
      rw [mulX_mulX, add_comm 1 j] at this; exact this⟩
  obtain ⟨e, he⟩ := monotone_stabilizes_iff_noetherian.2 hUn K
  have hstar (i) (b) (hb : b ∈ N (e + 1)) (hb' : mulX (R := R) i b ∈ N (e + i)) : b ∈ N e := by
    obtain ⟨a, ha, c, ⟨u, hu, rfl⟩, rfl⟩ := Submodule.mem_sup.1 (hN e ▸ hb)
    rw [map_add, mulX_mulX] at hb'
    have h1 : (⟨u, hu⟩ : U) ∈ K (e + i) := by
      have := (Submodule.add_mem_iff_right _ (hX i e a ha)).1 hb'
      rwa [add_comm i e] at this
    rw [← he (e + i) (by omega)] at h1
    exact add_mem ha h1
  have hsurj : Function.Surjective (ev (N (e + 1))) := by
    rw [← LinearMap.range_eq_top, eq_top_iff, ← hG, Submodule.span_le]
    intro g hg
    have hg' : g ∈ N (e + 1) := by
      refine hmono (Nat.le_add_left 1 e) ?_
      rw [show N 1 = N 0 ⊔ U.map (mulX 0) from hN 0]
      refine Submodule.mem_sup_right ⟨g, Submodule.subset_span hg, ?_⟩
      change (X ^ 0 : R[X]) • g = g
      rw [pow_zero, one_smul]
    exact ⟨PolynomialModule.single R 0 ⟨g, hg'⟩, by rw [ev_single, pow_zero, one_smul]⟩
  have hle : N e ≤ N (e + 1) := hmono (Nat.le_succ e)
  have hcomp (g) : ev (N (e + 1)) (D hle (hX1 e) g) = 0 := by
    induction g using PolynomialModule.induction_linear with
    | zero => rw [map_zero, map_zero]
    | add x y hx hy => rw [map_add, map_add, hx, hy, add_zero]
    | single j a =>
      rw [D_single, map_sub, ev_single, ev_single, sub_eq_zero]
      change (X ^ (j + 1) : R[X]) • (a : M) = (X ^ j : R[X]) • (X ^ 1 : R[X]) • (a : M)
      rw [smul_smul, pow_add]
  have hexact : ∀ (m : ℕ) (z : PolynomialModule R (N (e + 1))), (∀ j, m < j → z.coeff j = 0) →
      ev (N (e + 1)) z = 0 → ∃ g, D hle (hX1 e) g = z := by
    intro m
    have hsum (z : PolynomialModule R (N (e + 1))) (m) (hz : ∀ j, m < j → z.coeff j = 0) :
        z = ∑ j ∈ Finset.range (m + 1), PolynomialModule.single R j (z.coeff j) := by
      refine PolynomialModule.coeff_injective (Finsupp.ext fun i => ?_)
      rw [PolynomialModule.coeff_sum, Finsupp.finsetSum_apply]
      simp only [PolynomialModule.coeff_single, Finsupp.single_apply]
      rw [Finset.sum_ite_eq]
      split_ifs with h
      · rfl
      · exact hz i (by simpa using h)
    induction m with
    | zero =>
      intro z hz h
      refine ⟨0, ?_⟩
      have h1 := hsum z 0 hz
      rw [Finset.sum_range_one] at h1
      rw [h1, ev_single, pow_zero, one_smul] at h
      rw [h1, map_zero, show z.coeff 0 = 0 from Subtype.ext h, PolynomialModule.single_zero]
    | succ m ih =>
      intro z hz h
      have h0 := h
      have h1 := hsum z (m + 1) hz
      rw [h1, map_sum, Finset.sum_range_succ] at h
      have h2 : ((z.coeff (m + 1)) : M) ∈ N e := by
        refine hstar (m + 1) _ (z.coeff (m + 1)).2 ?_
        have h3 := eq_neg_of_add_eq_zero_right h
        rw [ev_single] at h3
        rw [show mulX (R := R) (m + 1) (z.coeff (m + 1) : M) = (X ^ (m + 1) : R[X]) • (z.coeff (m + 1) : M) from rfl,
          h3]
        refine neg_mem (sum_mem fun j hj => ?_)
        rw [ev_single]
        have h5 : e + 1 + j ≤ e + (m + 1) := by have := Finset.mem_range.1 hj; omega
        exact hmono h5 (hX j (e + 1) _ (z.coeff j).2)
      let a : ↥(N e) := ⟨z.coeff (m + 1), h2⟩
      let s : PolynomialModule R ↥(N e) := PolynomialModule.single R m a
      let w : PolynomialModule R ↥(N (e + 1)) :=
        D (A := N e) (B := N (e + 1)) hle (hX1 e) s
      obtain ⟨g, hg⟩ := ih (z - w) (fun j hj => by
        have h4 : (z - w).coeff j =
            z.coeff j - (Finsupp.single (m + 1) (z.coeff (m + 1)) j - Finsupp.single m
              (⟨mulX (R := R) 1 (z.coeff (m + 1) : M), hX1 e _ h2⟩ : N (e + 1)) j) := by
          rw [show w = _ from D_single hle (hX1 e) m a]; rfl
        rw [h4, Finsupp.single_eq_of_ne (by omega : j ≠ m), sub_zero]
        rcases eq_or_ne j (m + 1) with rfl | h5
        · rw [Finsupp.single_eq_same, sub_self]
        · rw [Finsupp.single_eq_of_ne h5, sub_zero, hz j (by omega)])
        (by rw [map_sub, show ev (N (e + 1)) w = 0 from hcomp _, sub_zero, h0])
      exact ⟨g + s, by rw [map_add, hg, sub_add_cancel]⟩
  have hF (j) : FR R n ↥(N j) := by
    have : Module.Finite R ↥(N j) := Module.Finite.iff_fg.2 (hfin j)
    exact hR ↥(N j)
  refine FR.coker (D hle (hX1 e)) (ev (N (e + 1))) (D_injective _ _) hsurj (fun z => ⟨fun h => ?_, ?_⟩)
    (hF e).poly (hF (e + 1)).poly
  · refine hexact (z.coeff.support.sup id) z (fun j hj => Finsupp.notMem_support_iff.1 fun h' => ?_) h
    have := Finset.le_sup (f := id) h'
    simp only [id] at this; omega
  · rintro ⟨g, rfl⟩; exact hcomp g

end polynomial

section transport

/-- The property does not depend on the name of the ring. -/
theorem FR.transport {R S : Type u} [CommRing R] [CommRing S] (e : R ≃+* S) {n : ℕ} :
    ∀ {N : Type u} [AddCommGroup N] [Module R N] [Module S N] (_ : ∀ (r : R) (x : N), r • x = e r • x),
      FR R n N → FR S n N := by
  have h0 {N : Type u} [AddCommGroup N] [Module R N] [Module S N] (h : ∀ (r : R) (x : N), r • x = e r • x)
      (h' : FR R 0 N) : FR S 0 N := by
    obtain ⟨_, _⟩ := h'
    let b := (Module.Free.chooseBasis R N).mapCoeffs e fun c x => (h c x).symm
    exact ⟨Module.Free.of_basis b, Module.Finite.of_basis b⟩
  induction n with
  | zero => exact h0
  | succ n ih =>
    rintro N _ _ _ h ⟨m, f, hf, hK⟩
    letI : Module S (Fin m → R) := Module.compHom _ e.symm.toRingHom
    have h1 (r : R) (x : Fin m → R) : r • x = e r • x := by
      change r • x = e.symm (e r) • x; rw [e.symm_apply_apply]
    obtain ⟨_, _⟩ := h0 h1 ⟨inferInstance, inferInstance⟩
    let f' : (Fin m → R) →ₗ[S] N :=
      { f with
        map_smul' := fun s x => by
          obtain ⟨r, rfl⟩ := e.surjective s
          change f (e r • x) = e r • f x
          rw [← h1, map_smul, h] }
    refine FR.step f' hf ?_
    letI : Module R (LinearMap.ker f') := Module.compHom _ e.toRingHom
    refine ih (fun r x => rfl) (hK.equiv ?_)
    exact
      { toFun := fun x => ⟨x.1, x.2⟩
        invFun := fun x => ⟨x.1, x.2⟩
        map_add' := fun x y => rfl
        map_smul' := fun r x => Subtype.ext (h1 r x.1)
        left_inv := fun x => rfl
        right_inv := fun x => rfl }

/-- All finitely generated modules over `k[x₁, …, xₙ]` have resolutions of length at most `n`. -/
theorem FR.mvPolynomial (k : Type u) [Field k] (n : ℕ) :
    ∀ (M : Type u) [AddCommGroup M] [Module (MvPolynomial (Fin n) k) M]
      [Module.Finite (MvPolynomial (Fin n) k) M], FR (MvPolynomial (Fin n) k) n M := by
  induction n with
  | zero =>
    intro M _ _ _
    let e : k ≃+* MvPolynomial (Fin 0) k := (MvPolynomial.isEmptyAlgEquiv k (Fin 0)).symm.toRingEquiv
    letI : Module k M := Module.compHom _ e.toRingHom
    have : Module.Finite k M := by
      obtain ⟨G, hG⟩ := (Module.Finite.fg_top : (⊤ : Submodule (MvPolynomial (Fin 0) k) M).FG)
      refine ⟨⟨G, eq_top_iff.2 fun x _ => ?_⟩⟩
      have hx : x ∈ Submodule.span (MvPolynomial (Fin 0) k) (G : Set M) := hG ▸ Submodule.mem_top
      induction hx using Submodule.span_induction with
      | mem x hx => exact Submodule.subset_span hx
      | zero => exact zero_mem _
      | add x y _ _ hx hy => exact add_mem (hx trivial) (hy trivial)
      | smul s x _ hx =>
        obtain ⟨c, rfl⟩ := e.surjective s
        exact Submodule.smul_mem _ c (hx trivial)
    exact FR.transport e (fun r x => rfl) ⟨inferInstance, inferInstance⟩
  | succ n ih =>
    intro M _ _ _
    let e : (MvPolynomial (Fin n) k)[X] ≃+* MvPolynomial (Fin (n + 1)) k :=
      (MvPolynomial.finSuccEquiv k n).symm.toRingEquiv
    letI : Module (MvPolynomial (Fin n) k)[X] M := Module.compHom _ e.toRingHom
    letI : Module (MvPolynomial (Fin n) k) M :=
      Module.compHom M (C : MvPolynomial (Fin n) k →+* (MvPolynomial (Fin n) k)[X])
    have : IsScalarTower (MvPolynomial (Fin n) k) (MvPolynomial (Fin n) k)[X] M :=
      ⟨fun a p x => by
        change _ = (C a : (MvPolynomial (Fin n) k)[X]) • p • x
        rw [smul_smul, smul_eq_C_mul]⟩
    have : Module.Finite (MvPolynomial (Fin n) k)[X] M := by
      obtain ⟨G, hG⟩ := (Module.Finite.fg_top : (⊤ : Submodule (MvPolynomial (Fin (n + 1)) k) M).FG)
      refine ⟨⟨G, eq_top_iff.2 fun x _ => ?_⟩⟩
      have hx : x ∈ Submodule.span (MvPolynomial (Fin (n + 1)) k) (G : Set M) := hG ▸ Submodule.mem_top
      induction hx using Submodule.span_induction with
      | mem x hx => exact Submodule.subset_span hx
      | zero => exact zero_mem _
      | add x y _ _ hx hy => exact add_mem (hx trivial) (hy trivial)
      | smul s x _ hx =>
        obtain ⟨c, rfl⟩ := e.surjective s
        exact Submodule.smul_mem _ c (hx trivial)
    exact FR.transport e (fun r x => rfl) (FR.polynomial_step ih)

end transport

/-- The resolution as a sequence of matrices. -/
theorem FR.resolution {R : Type u} [CommRing R] {n : ℕ} : ∀ {M : Type u} [AddCommGroup M] [Module R M],
    FR R n M → ∃ (r : ℕ → ℕ) (d : ∀ i, (Fin (r (i + 1)) → R) →ₗ[R] (Fin (r i) → R))
      (ε : (Fin (r 0) → R) →ₗ[R] M), Function.Surjective ε ∧ Function.Exact (d 0) ε ∧
        (∀ i, Function.Exact (d (i + 1)) (d i)) ∧ ∀ i, n < i → r i = 0 := by
  induction n with
  | zero =>
    rintro M _ _ ⟨_, _⟩
    let e := ((Module.Free.chooseBasis R M).reindex (Fintype.equivFin _)).equivFun
    let ε : (Fin (Fintype.card (Module.Free.ChooseBasisIndex R M)) → R) →ₗ[R] M := e.symm.toLinearMap
    have hε : Function.Surjective ε := e.symm.surjective
    refine ⟨fun i => Nat.casesOn i (Fintype.card (Module.Free.ChooseBasisIndex R M)) fun _ => 0, fun i => 0, ?_⟩
    refine ⟨ε, hε,
      fun x => ⟨fun h => ⟨0, ?_⟩, ?_⟩, fun i x => ⟨fun _ => ⟨0, Subsingleton.elim _ _⟩, fun _ => rfl⟩,
      fun i hi => ?_⟩
    · exact (e.symm.injective (h.trans (map_zero _).symm)).symm
    · rintro ⟨y, rfl⟩; exact map_zero e.symm
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hi.ne'; rfl
  | succ n ih =>
    rintro M _ _ ⟨m, f, hf, h⟩
    obtain ⟨r, d, ε, h1, h2, h3, h4⟩ := ih h
    refine ⟨fun i => Nat.casesOn i m r, fun i => match i with
      | 0 => (LinearMap.ker f).subtype ∘ₗ ε
      | i + 1 => d i, f, hf, fun x => ⟨fun hx => ?_, ?_⟩, fun i => ?_, fun i hi => ?_⟩
    · obtain ⟨y, hy⟩ := h1 ⟨x, hx⟩
      exact ⟨y, congrArg Subtype.val hy⟩
    · rintro ⟨y, rfl⟩; exact (ε y).2
    · match i with
      | 0 =>
        intro x
        exact (Iff.trans ⟨fun h => Subtype.ext h, fun h => congrArg Subtype.val h⟩ (h2 x))
      | i + 1 => exact h3 i
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_zero_of_lt hi)
      exact h4 j (by omega)

/-- Q779220, **Hilbert's syzygy theorem**: every finitely generated module `M` over the polynomial ring
`A = k[x₁, …, xₙ]` over a field `k` has a free resolution of length at most `n`, that is, there is an exact
sequence `⋯ → A ^ r₂ → A ^ r₁ → A ^ r₀ → M → 0` with finite ranks `rᵢ` and with `rᵢ = 0` for `i > n`. -/
theorem hilbert_syzygy (k : Type u) [Field k] (n : ℕ) (M : Type v) [AddCommGroup M]
    [Module (MvPolynomial (Fin n) k) M] [Module.Finite (MvPolynomial (Fin n) k) M] :
    ∃ (r : ℕ → ℕ) (d : ∀ i, (Fin (r (i + 1)) → MvPolynomial (Fin n) k) →ₗ[MvPolynomial (Fin n) k]
        (Fin (r i) → MvPolynomial (Fin n) k))
      (ε : (Fin (r 0) → MvPolynomial (Fin n) k) →ₗ[MvPolynomial (Fin n) k] M),
      Function.Surjective ε ∧ Function.Exact (d 0) ε ∧ (∀ i, Function.Exact (d (i + 1)) (d i)) ∧
        ∀ i, n < i → r i = 0 := by
  obtain ⟨m, f, hf⟩ := Module.Finite.exists_fin' (MvPolynomial (Fin n) k) M
  let e := f.quotKerEquivOfSurjective hf
  obtain ⟨r, d, ε, h1, h2, h3, h4⟩ :=
    (FR.mvPolynomial k n ((Fin m → MvPolynomial (Fin n) k) ⧸ LinearMap.ker f)).resolution
  refine ⟨r, d, e.toLinearMap ∘ₗ ε, e.surjective.comp h1, fun x => ?_, h3, h4⟩
  rw [← h2 x]
  exact ⟨fun h => e.injective (h.trans (map_zero e).symm), fun h => (congrArg e h).trans (map_zero e)⟩

end Thousand.Algebra2HilbertSyzygy
