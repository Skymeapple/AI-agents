import Mathlib.Algebra.Module.Injective
import Mathlib.Algebra.Module.Projective
import Mathlib.RingTheory.PrincipalIdealDomain
import Mathlib.Algebra.Category.ModuleCat.EnoughInjectives
import Mathlib.Algebra.Category.ModuleCat.Ext.HasExt
import Mathlib.Algebra.Homology.DerivedCategory.Ext.ExactSequences
import Mathlib.Algebra.Homology.DerivedCategory.Ext.Linear
import Mathlib.Algebra.Homology.DerivedCategory.Ext.EnoughProjectives
import Mathlib.Algebra.Category.ModuleCat.Projective
import Mathlib.Algebra.Homology.ShortComplex.ModuleCat
import Mathlib.LinearAlgebra.TensorProduct.RightExactness
import Mathlib.LinearAlgebra.Finsupp.LinearCombination
import Mathlib.Tactic

/-! # The universal coefficient theorem -/

open CategoryTheory Abelian

universe u

namespace Thousand.Algebra4UniversalCoefficient

variable {R : Type u} [CommRing R] [IsDomain R] [IsPrincipalIdealRing R]

/-! ### Submodules of projective modules are projective -/

/-- Over a principal ideal domain the quotients of injective modules are injective. -/
theorem injective_of_surjective {E Q : Type u} [AddCommGroup E] [Module R E] [AddCommGroup Q] [Module R Q] (hE : Module.Injective R E) (p : E →ₗ[R] Q)
    (hp : Function.Surjective p) : Module.Injective R Q := by
  refine Module.Baer.injective fun I g => ?_
  obtain ⟨a, rfl⟩ := (IsPrincipalIdealRing.principal I).principal
  by_cases ha : a = 0
  · refine ⟨0, fun x hx => ?_⟩
    have h1 : x = 0 := by rw [ha] at hx; simpa using hx
    subst h1
    have : (⟨0, hx⟩ : (Submodule.span R {a} : Submodule R R)) = 0 := rfl
    rw [this]; simp
  · obtain ⟨e, he⟩ := hp (g ⟨a, Submodule.mem_span_singleton_self a⟩)
    let f : R →ₗ[R] (Submodule.span R {a} : Submodule R R) := LinearMap.toSpanSingleton R _ ⟨a, Submodule.mem_span_singleton_self a⟩
    have hf : Function.Bijective f := by
      constructor
      · intro x y h
        have := congrArg Subtype.val h
        exact mul_right_cancel₀ ha this
      · rintro ⟨x, hx⟩
        obtain ⟨c, rfl⟩ := Submodule.mem_span_singleton.1 hx
        exact ⟨c, rfl⟩
    obtain ⟨g', hg'⟩ := (Module.Baer.of_injective hE) _ ((LinearMap.toSpanSingleton R E e).comp (LinearEquiv.ofBijective f hf).symm.toLinearMap)
    refine ⟨p.comp g', fun x hx => ?_⟩
    obtain ⟨c, hc⟩ := hf.2 ⟨x, hx⟩
    have hfc : f c = c • (⟨a, Submodule.mem_span_singleton_self a⟩ : (Submodule.span R {a} : Submodule R R)) := rfl
    rw [LinearMap.comp_apply, hg' x hx, ← hc]
    have h1 : (LinearEquiv.ofBijective f hf).symm (f c) = c := (LinearEquiv.ofBijective f hf).symm_apply_apply c
    change p ((LinearEquiv.ofBijective f hf).symm (f c) • e) = g (f c)
    rw [h1, map_smul, he, hfc, map_smul]

/-- Submodules of projective modules over a principal ideal domain are projective. -/
theorem projective_submodule {P : Type u} [AddCommGroup P] [Module R P] [Module.Projective R P] (N : Submodule R P) : Module.Projective R N := by
  refine Module.Projective.of_lifting_property fun {X Y} _ _ _ _ f g hf => ?_
  let E := Injective.under (ModuleCat.of R X)
  have hE0 : Injective (ModuleCat.of R E) := Injective.injective_under (ModuleCat.of R X)
  have hE : Module.Injective R E := Module.injective_module_of_injective_object R E
  let i : X →ₗ[R] E := (Injective.ι (ModuleCat.of R X)).hom
  have hi : Function.Injective i := (ModuleCat.mono_iff_injective _).1 inferInstance
  let L : Submodule R E := (LinearMap.ker f).map i
  have hQ : Module.Injective R (E ⧸ L) := injective_of_surjective hE L.mkQ L.mkQ_surjective
  let j : Y →ₗ[R] E ⧸ L := ((LinearMap.ker f).mapQ L i (Submodule.le_comap_map _ _)).comp (f.quotKerEquivOfSurjective hf).symm.toLinearMap
  have hj (x : X) : j (f x) = L.mkQ (i x) := by
    have : (f.quotKerEquivOfSurjective hf).symm (f x) = (LinearMap.ker f).mkQ x := by
      rw [LinearEquiv.symm_apply_eq]; rfl
    simp only [j, LinearMap.comp_apply, LinearEquiv.coe_coe, this]; rfl
  obtain ⟨h, hh⟩ := hQ.out N.subtype N.injective_subtype (j.comp g)
  obtain ⟨h', hh'⟩ := Module.projective_lifting_property L.mkQ h L.mkQ_surjective
  have key (n : N) : ∃ x, i x = h' n ∧ f x = g n := by
    obtain ⟨x, hx⟩ := hf (g n)
    have h1 : L.mkQ (h' n) = L.mkQ (i x) := by
      rw [← hj, hx, ← LinearMap.comp_apply, hh']; exact hh n
    rw [← sub_eq_zero, ← map_sub, Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero] at h1
    obtain ⟨y, hy, e⟩ := h1
    exact ⟨x + y, by rw [map_add, e]; abel, by rw [map_add, hx, LinearMap.mem_ker.1 hy, add_zero]⟩
  choose k hk hk' using key
  refine ⟨{ toFun := k, map_add' := fun a b => hi ?_, map_smul' := fun c a => hi ?_ }, LinearMap.ext hk'⟩
  · rw [map_add, hk, hk, hk]; simp
  · rw [map_smul, hk, hk]; simp

/-! ### Chain complexes -/

/-- A chain complex of `R`-modules, with integer degrees. -/
structure Complex (R : Type u) [CommRing R] where
  /-- the modules -/
  X : ℤ → Type u
  [grp : ∀ n, AddCommGroup (X n)]
  [mod : ∀ n, Module R (X n)]
  /-- the differentials -/
  d : ∀ n, X (n + 1) →ₗ[R] X n
  d_comp : ∀ n, (d n).comp (d (n + 1)) = 0

attribute [instance] Complex.grp Complex.mod

namespace Complex

variable (C : Complex R) (M : Type u) [AddCommGroup M] [Module R M]

/-- The cycles of degree `n + 1`. -/
abbrev Z (n : ℤ) : Submodule R (C.X (n + 1)) := LinearMap.ker (C.d n)

/-- The boundaries of degree `n`. -/
abbrev B (n : ℤ) : Submodule R (C.X n) := LinearMap.range (C.d n)

theorem B_le (n : ℤ) : C.B (n + 1) ≤ C.Z n := by
  rintro _ ⟨x, rfl⟩; exact LinearMap.congr_fun (C.d_comp n) x

/-- The homology in the degree `n + 1`, cycles modulo boundaries. -/
abbrev H (n : ℤ) : Type u := C.Z n ⧸ (C.B (n + 1)).submoduleOf (C.Z n)

/-- A linear map on the cycles that vanishes on the boundaries gives a map on the homology. -/
def liftH {N : Type u} [AddCommGroup N] [Module R N] (n : ℤ) (f : C.Z n →ₗ[R] N) (hf : ∀ x, f ⟨C.d (n + 1) x, C.B_le n ⟨x, rfl⟩⟩ = 0) : C.H n →ₗ[R] N :=
  ((C.B (n + 1)).submoduleOf (C.Z n)).liftQ f (by rintro ⟨_, _⟩ ⟨x, rfl⟩; exact hf x)

/-- The coboundary map `Hom (C n, M) → Hom (C (n + 1), M)`, `f ↦ f ∘ d`. -/
abbrev δ (n : ℤ) : (C.X n →ₗ[R] M) →ₗ[R] (C.X (n + 1) →ₗ[R] M) := (C.d n).lcomp R M

/-- The cohomology with coefficients in `M` in the degree `n + 1`: cocycles modulo coboundaries. -/
abbrev coH (n : ℤ) : Type u := LinearMap.ker (C.δ M (n + 1)) ⧸ (LinearMap.range (C.δ M n)).submoduleOf (LinearMap.ker (C.δ M (n + 1)))

theorem δ_mem (n : ℤ) (f : C.X n →ₗ[R] M) : C.δ M n f ∈ LinearMap.ker (C.δ M (n + 1)) := by
  rw [LinearMap.mem_ker]
  refine LinearMap.ext fun x => ?_
  have := LinearMap.congr_fun (C.d_comp n) x
  change f (C.d n (C.d (n + 1) x)) = 0
  rw [show C.d n (C.d (n + 1) x) = 0 from this, map_zero]

/-- The evaluation of a cocycle on the homology classes. -/
def evalCocycle (n : ℤ) : LinearMap.ker (C.δ M (n + 1)) →ₗ[R] (C.H n →ₗ[R] M) where
  toFun f := ((C.B (n + 1)).submoduleOf (C.Z n)).liftQ (f.1.comp (C.Z n).subtype) (by
    rintro ⟨_, _⟩ ⟨x, rfl⟩; exact LinearMap.congr_fun f.2 x)
  map_add' f g := Submodule.linearMap_qext _ (LinearMap.ext fun _ => rfl)
  map_smul' c f := Submodule.linearMap_qext _ (LinearMap.ext fun _ => rfl)

/-- The natural map `h : Hⁿ(C; M) → Hom (Hₙ(C), M)`. -/
def h (n : ℤ) : C.coH M n →ₗ[R] (C.H n →ₗ[R] M) := Submodule.liftQ _ (C.evalCocycle M n) (by
  rintro ⟨_, _⟩ ⟨g, rfl⟩
  refine LinearMap.mem_ker.2 (Submodule.linearMap_qext _ (LinearMap.ext fun z => ?_))
  change g (C.d n z.1) = 0
  rw [LinearMap.mem_ker.1 z.2, map_zero])

/-- The cocycle `φ ∘ d` of a linear map `φ` on the boundaries of the degree `n`. -/
def ofB (n : ℤ) : (C.B n →ₗ[R] M) →ₗ[R] C.coH M n :=
  (Submodule.mkQ _).comp (((C.d n).rangeRestrict.lcomp R M).codRestrict _ fun f => by
    rw [LinearMap.mem_ker]
    refine LinearMap.ext fun x => ?_
    have h1 := LinearMap.congr_fun (C.d_comp n) x
    have h2 : (C.d n).rangeRestrict (C.d (n + 1) x) = 0 := Subtype.ext h1
    change f ((C.d n).rangeRestrict (C.d (n + 1) x)) = 0
    rw [h2, map_zero])

/-- The short exact sequence `0 → B → Z → H → 0`. -/
def seq (n : ℤ) : ShortComplex (ModuleCat.{u} R) :=
  ShortComplex.mk (ModuleCat.ofHom (Submodule.inclusion (C.B_le n))) (ModuleCat.ofHom ((C.B (n + 1)).submoduleOf (C.Z n)).mkQ) (by
    refine ModuleCat.hom_ext (LinearMap.ext fun x => ?_)
    exact (Submodule.Quotient.mk_eq_zero _).2 x.2)

theorem seq_exact (n : ℤ) : (C.seq n).ShortExact where
  exact := by
    rw [ShortComplex.moduleCat_exact_iff]
    intro x hx
    exact ⟨⟨x.1, (Submodule.Quotient.mk_eq_zero ((C.B (n + 1)).submoduleOf (C.Z n))).1 hx⟩, rfl⟩
  mono_f := (ModuleCat.mono_iff_injective _).2 (Submodule.inclusion_injective (C.B_le n))
  epi_g := (ModuleCat.epi_iff_surjective _).2 (Submodule.mkQ_surjective _)

/-- The connecting homomorphism `Hom (B, M) → Ext¹ (H, M)` of this sequence. -/
noncomputable def connecting (n : ℤ) : (C.B (n + 1) →ₗ[R] M) →ₗ[R] Ext (ModuleCat.of R (C.H n)) (ModuleCat.of R M) 1 :=
  ((C.seq_exact n).extClass.precompOfLinear R (ModuleCat.of R M) (a := 0) (b := 1) rfl).comp
    ((Ext.linearEquiv₀ (R := R) (X := ModuleCat.of R (C.B (n + 1))) (Y := ModuleCat.of R M)).symm.toLinearMap.comp
      (ModuleCat.homLinearEquiv (S := R) (M := ModuleCat.of R (C.B (n + 1))) (N := ModuleCat.of R M)).symm.toLinearMap)

theorem extClass_comp_mk₀ {S : ShortComplex (ModuleCat.{u} R)} (hS : S.ShortExact) {Y : ModuleCat.{u} R} (ψ : S.X₂ ⟶ Y) :
    hS.extClass.comp (Ext.mk₀ (S.f ≫ ψ)) (rfl : 1 + 0 = 1) = 0 := by
  rw [← Ext.mk₀_comp_mk₀]; exact hS.extClass_comp_assoc _

theorem connecting_eq_zero (n : ℤ) (φ : C.B (n + 1) →ₗ[R] M) : C.connecting M n φ = 0 ↔ ∃ ψ : C.Z n →ₗ[R] M, ψ.comp (Submodule.inclusion (C.B_le n)) = φ := by
  have e : C.connecting M n φ = (C.seq_exact n).extClass.comp (Ext.mk₀ (ModuleCat.ofHom φ : ModuleCat.of R (C.B (n + 1)) ⟶ ModuleCat.of R M)) rfl := rfl
  rw [e]
  constructor
  · intro h
    obtain ⟨x, hx⟩ := Ext.contravariant_sequence_exact₁ (C.seq_exact n) (ModuleCat.of R M) _ rfl h
    obtain ⟨g, rfl⟩ := (Ext.mk₀_bijective _ _).2 x
    rw [Ext.mk₀_comp_mk₀] at hx
    have := (Ext.mk₀_bijective _ _).1 hx
    exact ⟨g.hom, congrArg ModuleCat.Hom.hom this⟩
  · rintro ⟨ψ, rfl⟩
    exact extClass_comp_mk₀ (C.seq_exact n) (ModuleCat.ofHom ψ)

theorem connecting_surjective (n : ℤ) (hC : Module.Projective R (C.X (n + 1))) : Function.Surjective (C.connecting M n) := by
  intro x
  have hZ : Module.Projective R (C.Z n) := projective_submodule _
  have : Projective (C.seq n).X₂ := (IsProjective.iff_projective (C.Z n)).1 hZ
  obtain ⟨x₁, h⟩ := Ext.contravariant_sequence_exact₃ (C.seq_exact n) (ModuleCat.of R M) x (Ext.eq_zero_of_projective _) (n₀ := 0) rfl
  obtain ⟨g, rfl⟩ := (Ext.mk₀_bijective _ _).2 x₁
  exact ⟨g.hom, h⟩

/-- The cycles are a direct summand. -/
theorem exists_retraction (n : ℤ) (hC : Module.Projective R (C.X n)) : ∃ r : C.X (n + 1) →ₗ[R] C.Z n, ∀ z : C.Z n, r z = z := by
  have hB : Module.Projective R (C.B n) := projective_submodule _
  obtain ⟨s, hs⟩ := Module.projective_lifting_property (C.d n).rangeRestrict LinearMap.id (C.d n).surjective_rangeRestrict
  refine ⟨(LinearMap.id - s.comp (C.d n).rangeRestrict).codRestrict _ fun x => ?_, ?_⟩
  rotate_left
  · have := congrArg Subtype.val (LinearMap.congr_fun hs ((C.d n).rangeRestrict x))
    rw [LinearMap.mem_ker, LinearMap.sub_apply, map_sub, sub_eq_zero]; exact this.symm
  · intro z
    refine Subtype.ext ?_
    have : (C.d n).rangeRestrict z.1 = 0 := Subtype.ext z.2
    change z.1 - s ((C.d n).rangeRestrict z.1) = z.1
    rw [this, map_zero, sub_zero]

theorem ofB_eq_zero (n : ℤ) (hC : Module.Projective R (C.X n)) (φ : C.B (n + 1) →ₗ[R] M) :
    C.ofB M (n + 1) φ = 0 ↔ ∃ ψ : C.Z n →ₗ[R] M, ψ.comp (Submodule.inclusion (C.B_le n)) = φ := by
  change Submodule.Quotient.mk _ = 0 ↔ _
  rw [Submodule.Quotient.mk_eq_zero]
  constructor
  · rintro ⟨g, hg⟩
    refine ⟨g.comp (C.Z n).subtype, LinearMap.ext ?_⟩
    rintro ⟨_, x, rfl⟩
    exact LinearMap.congr_fun hg x
  · rintro ⟨ψ, rfl⟩
    obtain ⟨r, hr⟩ := C.exists_retraction n hC
    refine ⟨ψ.comp r, LinearMap.ext fun x => ?_⟩
    change ψ (r (C.d (n + 1) x)) = ψ (Submodule.inclusion (C.B_le n) ((C.d (n + 1)).rangeRestrict x))
    congr 1
    exact hr ⟨C.d (n + 1) x, C.B_le n ⟨x, rfl⟩⟩

theorem range_ofB (n : ℤ) : LinearMap.range (C.ofB M n) = LinearMap.ker (C.h M n) := by
  ext x
  constructor
  · rintro ⟨φ, rfl⟩
    refine LinearMap.mem_ker.2 (Submodule.linearMap_qext _ (LinearMap.ext fun z => ?_))
    change φ ((C.d n).rangeRestrict z.1) = 0
    rw [show (C.d n).rangeRestrict z.1 = 0 from Subtype.ext z.2, map_zero]
  · intro hx
    obtain ⟨f, rfl⟩ := Submodule.mkQ_surjective _ x
    have h1 : ∀ z ∈ LinearMap.ker (C.d n).rangeRestrict, z ∈ LinearMap.ker f.1 := by
      intro z hz
      have hz' : C.d n z = 0 := congrArg Subtype.val (LinearMap.mem_ker.1 hz)
      exact LinearMap.congr_fun (LinearMap.mem_ker.1 hx) (Submodule.Quotient.mk ⟨z, hz'⟩)
    let φ : C.B n →ₗ[R] M := ((LinearMap.ker (C.d n).rangeRestrict).liftQ f.1 h1).comp ((C.d n).rangeRestrict.quotKerEquivOfSurjective (C.d n).surjective_rangeRestrict).symm.toLinearMap
    refine ⟨φ, congrArg _ (Subtype.ext (LinearMap.ext fun x => ?_))⟩
    have h2 : ((C.d n).rangeRestrict.quotKerEquivOfSurjective (C.d n).surjective_rangeRestrict).symm ((C.d n).rangeRestrict x) = Submodule.Quotient.mk x := by
      rw [LinearEquiv.symm_apply_eq]; rfl
    change ((LinearMap.ker (C.d n).rangeRestrict).liftQ f.1 h1) (((C.d n).rangeRestrict.quotKerEquivOfSurjective (C.d n).surjective_rangeRestrict).symm ((C.d n).rangeRestrict x)) = f.1 x
    rw [h2]; rfl

theorem exists_section (n : ℤ) (hC : Module.Projective R (C.X n)) : ∃ s : (C.H n →ₗ[R] M) →ₗ[R] C.coH M n, (C.h M n).comp s = LinearMap.id := by
  obtain ⟨r, hr⟩ := C.exists_retraction n hC
  let q : C.X (n + 1) →ₗ[R] C.H n := (Submodule.mkQ _).comp r
  have hq (x) : q (C.d (n + 1) x) = 0 := by
    change Submodule.Quotient.mk (r _) = 0
    rw [show r (C.d (n + 1) x) = ⟨C.d (n + 1) x, C.B_le n ⟨x, rfl⟩⟩ from hr ⟨_, C.B_le n ⟨x, rfl⟩⟩, Submodule.Quotient.mk_eq_zero]
    exact ⟨x, rfl⟩
  refine ⟨(Submodule.mkQ _).comp ((q.lcomp R M).codRestrict _ fun f => LinearMap.mem_ker.2 (LinearMap.ext fun x => ?_)), LinearMap.ext fun ψ => ?_⟩
  · change f (q (C.d (n + 1) x)) = 0
    rw [hq, map_zero]
  · refine Submodule.linearMap_qext _ (LinearMap.ext fun z => ?_)
    change ψ (Submodule.Quotient.mk (r z.1)) = ψ (Submodule.Quotient.mk z)
    rw [hr]

end Complex

/-- Q2495664, **universal coefficient theorem** (for cohomology): let `C` be a chain complex of free modules over a principal ideal domain `R` and `M` an `R`-module.
Then there is an exact sequence `0 → Ext¹ (Hₙ₋₁(C), M) → Hⁿ(C; M) → Hom (Hₙ(C), M) → 0`, and it splits. The second map `C.h` is the evaluation of the
cocycles on the cycles. The first map `i` is natural: if `φ : Bₙ₋₁ → M` is a linear map on the boundaries, then it sends the image of `φ` under the connecting homomorphism
of `0 → Bₙ₋₁ → Zₙ₋₁ → Hₙ₋₁ → 0` to the class of the cocycle `φ ∘ d`. (Here the degree is `n + 2`, `n` any integer.) -/
theorem universal_coefficient (C : Complex R) [∀ n, Module.Free R (C.X n)] (M : Type u) [AddCommGroup M] [Module R M] (n : ℤ) :
    ∃ i : Ext (ModuleCat.of R (C.H n)) (ModuleCat.of R M) 1 →ₗ[R] C.coH M (n + 1),
      (∀ φ, i (C.connecting M n φ) = C.ofB M (n + 1) φ) ∧ Function.Injective i ∧ LinearMap.range i = LinearMap.ker (C.h M (n + 1)) ∧
      Function.Surjective (C.h M (n + 1)) ∧ ∃ s : (C.H (n + 1) →ₗ[R] M) →ₗ[R] C.coH M (n + 1), (C.h M (n + 1)).comp s = LinearMap.id := by
  have hs := C.connecting_surjective M n inferInstance
  have hk : LinearMap.ker (C.connecting M n) = LinearMap.ker (C.ofB M (n + 1)) := by
    ext φ; rw [LinearMap.mem_ker, LinearMap.mem_ker, C.connecting_eq_zero, C.ofB_eq_zero M n inferInstance]
  let e := (C.connecting M n).quotKerEquivOfSurjective hs
  let i := ((LinearMap.ker (C.connecting M n)).liftQ (C.ofB M (n + 1)) hk.le).comp e.symm.toLinearMap
  have hi (φ) : i (C.connecting M n φ) = C.ofB M (n + 1) φ := by
    have : e.symm (C.connecting M n φ) = Submodule.Quotient.mk φ := by rw [LinearEquiv.symm_apply_eq]; rfl
    change (LinearMap.ker (C.connecting M n)).liftQ (C.ofB M (n + 1)) hk.le (e.symm (C.connecting M n φ)) = _
    rw [this]; rfl
  obtain ⟨s, hsec⟩ := C.exists_section M (n + 1) inferInstance
  refine ⟨i, hi, ?_, ?_, fun ψ => ⟨s ψ, LinearMap.congr_fun hsec ψ⟩, s, hsec⟩
  · rw [injective_iff_map_eq_zero]
    intro x hx
    obtain ⟨φ, rfl⟩ := hs x
    rw [hi] at hx
    have : φ ∈ LinearMap.ker (C.ofB M (n + 1)) := hx
    rw [← hk] at this; exact this
  · rw [← C.range_ofB]
    ext x
    constructor
    · rintro ⟨y, rfl⟩
      obtain ⟨φ, rfl⟩ := hs y
      exact ⟨φ, (hi φ).symm⟩
    · rintro ⟨φ, rfl⟩; exact ⟨_, hi φ⟩

/-! ### Homology with coefficients -/

section Tor

open TensorProduct

variable {H P P' : Type u} [AddCommGroup H] [Module R H] [AddCommGroup P] [Module R P] [AddCommGroup P'] [Module R P'] (M : Type u) [AddCommGroup M] [Module R M]

/-- For a presentation `p : P → H` with the kernel `K` this is the kernel of `K ⊗ M → P ⊗ M`. -/
abbrev TorOf (p : P →ₗ[R] H) : Submodule R (LinearMap.ker p ⊗[R] M) := LinearMap.ker ((LinearMap.ker p).subtype.rTensor M)

variable (R H) in
/-- The module `Tor₁ (H, M)`, computed with the presentation of `H` by the free module on all elements of `H`. -/
abbrev Tor₁ : Type u := TorOf M (Finsupp.linearCombination R (id : H → H))

/-- The map on the kernels that is induced by a map of presentations. -/
def kerMap {p : P →ₗ[R] H} {p' : P' →ₗ[R] H} (f : P →ₗ[R] P') (hf : p'.comp f = p) : LinearMap.ker p →ₗ[R] LinearMap.ker p' :=
  f.restrict fun x hx => by
    rw [LinearMap.mem_ker] at hx ⊢; rw [← hx]; exact LinearMap.congr_fun hf x

theorem kerMap_mem {p : P →ₗ[R] H} {p' : P' →ₗ[R] H} (f : P →ₗ[R] P') (hf : p'.comp f = p) (x : LinearMap.ker p ⊗[R] M) (hx : x ∈ TorOf M p) :
    (kerMap f hf).rTensor M x ∈ TorOf M p' := by
  rw [LinearMap.mem_ker] at hx ⊢
  have h1 : (LinearMap.ker p').subtype.comp (kerMap f hf) = f.comp (LinearMap.ker p).subtype := rfl
  rw [← LinearMap.comp_apply, ← LinearMap.rTensor_comp, h1, LinearMap.rTensor_comp, LinearMap.comp_apply, hx, map_zero]

theorem kerMap_id {p : P →ₗ[R] H} (f : P →ₗ[R] P) (hf : p.comp f = p) (x : LinearMap.ker p ⊗[R] M) (hx : x ∈ TorOf M p) : (kerMap f hf).rTensor M x = x := by
  let s : P →ₗ[R] LinearMap.ker p := (f - LinearMap.id).codRestrict _ fun x => by
    have := LinearMap.congr_fun hf x
    rw [LinearMap.mem_ker, LinearMap.sub_apply, map_sub, sub_eq_zero]; exact this
  have h1 : kerMap f hf = s.comp (LinearMap.ker p).subtype + LinearMap.id := by
    refine LinearMap.ext fun x => Subtype.ext ?_
    change f x.1 = (f x.1 - x.1) + x.1
    abel
  rw [LinearMap.mem_ker] at hx
  rw [h1, LinearMap.rTensor_add, LinearMap.rTensor_comp, LinearMap.add_apply, LinearMap.comp_apply, hx, map_zero, zero_add, LinearMap.rTensor_id, LinearMap.id_apply]

/-- `Tor₁` can be computed with any projective presentation. -/
theorem exists_torEquiv [Module.Projective R P] [Module.Projective R P'] (p : P →ₗ[R] H) (hp : Function.Surjective p) (p' : P' →ₗ[R] H) (hp' : Function.Surjective p') :
    Nonempty (TorOf M p ≃ₗ[R] TorOf M p') := by
  obtain ⟨f, hf⟩ := Module.projective_lifting_property p' p hp'
  obtain ⟨g, hg⟩ := Module.projective_lifting_property p p' hp
  let F : TorOf M p →ₗ[R] TorOf M p' := ((kerMap f hf).rTensor M).restrict (kerMap_mem M f hf)
  let G : TorOf M p' →ₗ[R] TorOf M p := ((kerMap g hg).rTensor M).restrict (kerMap_mem M g hg)
  have h1 : p.comp (g.comp f) = p := by rw [← LinearMap.comp_assoc, hg, hf]
  have h2 : p'.comp (f.comp g) = p' := by rw [← LinearMap.comp_assoc, hf, hg]
  refine ⟨LinearEquiv.ofLinear F G (LinearMap.ext fun x => Subtype.ext ?_) (LinearMap.ext fun x => Subtype.ext ?_)⟩
  · refine Eq.trans ?_ (kerMap_id M (f.comp g) h2 x.1 x.2)
    exact (LinearMap.congr_fun (LinearMap.rTensor_comp M (kerMap f hf) (kerMap g hg)) x.1).symm
  · refine Eq.trans ?_ (kerMap_id M (g.comp f) h1 x.1 x.2)
    exact (LinearMap.congr_fun (LinearMap.rTensor_comp M (kerMap g hg) (kerMap f hf)) x.1).symm

theorem rTensor_zero_of_comp {f : P →ₗ[R] P'} {g : H →ₗ[R] P} (h : f.comp g = 0) (x : H ⊗[R] M) : f.rTensor M (g.rTensor M x) = 0 := by
  rw [← LinearMap.comp_apply, ← LinearMap.rTensor_comp, h, LinearMap.rTensor_zero, LinearMap.zero_apply]

end Tor

namespace Complex

open TensorProduct

variable (C : Complex R) (M : Type u) [AddCommGroup M] [Module R M]

/-- The complex `C ⊗ M`. -/
def tensor : Complex R where
  X n := C.X n ⊗[R] M
  d n := (C.d n).rTensor M
  d_comp n := by rw [← LinearMap.rTensor_comp, C.d_comp, LinearMap.rTensor_zero]

/-- The natural map `Hₙ(C) ⊗ M → Hₙ(C ⊗ M)`, `[z] ⊗ m ↦ [z ⊗ m]`. -/
def μ (n : ℤ) : C.H n ⊗[R] M →ₗ[R] (C.tensor M).H n :=
  TensorProduct.lift (((C.B (n + 1)).submoduleOf (C.Z n)).liftQ
    (LinearMap.mk₂ R (fun (z : C.Z n) (m : M) => (((C.tensor M).B (n + 1)).submoduleOf ((C.tensor M).Z n)).mkQ
        ⟨z.1 ⊗ₜ[R] m, by
          change (C.d n z.1) ⊗ₜ[R] m = 0
          rw [LinearMap.mem_ker.1 z.2, zero_tmul]⟩)
      (fun z z' m => by rw [← map_add]; exact congrArg _ (Subtype.ext (add_tmul z.1 z'.1 m)))
      (fun c z m => by rw [← map_smul]; exact congrArg _ (Subtype.ext (smul_tmul' c z.1 m).symm))
      (fun z m m' => by rw [← map_add]; exact congrArg _ (Subtype.ext (tmul_add z.1 m m')))
      (fun c z m => by rw [← map_smul]; exact congrArg _ (Subtype.ext (tmul_smul c z.1 m))))
    (by
      rintro ⟨_, _⟩ ⟨x, rfl⟩
      refine LinearMap.mem_ker.2 (LinearMap.ext fun m => ?_)
      exact (Submodule.Quotient.mk_eq_zero _).2 ⟨x ⊗ₜ[R] m, rfl⟩))

theorem subtype_mem (n : ℤ) (z : C.Z n ⊗[R] M) : (C.Z n).subtype.rTensor M z ∈ (C.tensor M).Z n := by
  have h1 : (C.d n).comp (C.Z n).subtype = 0 := LinearMap.ext fun z => z.2
  change (C.d n).rTensor M ((C.Z n).subtype.rTensor M z) = 0
  rw [← LinearMap.comp_apply, ← LinearMap.rTensor_comp, h1, LinearMap.rTensor_zero]; rfl

theorem μ_tmul (n : ℤ) (z : C.Z n ⊗[R] M) : C.μ M n ((((C.B (n + 1)).submoduleOf (C.Z n)).mkQ).rTensor M z) =
    (((C.tensor M).B (n + 1)).submoduleOf ((C.tensor M).Z n)).mkQ ⟨(C.Z n).subtype.rTensor M z, C.subtype_mem M n z⟩ := by
  induction z using TensorProduct.induction_on with
  | zero => simp only [map_zero]; exact (map_zero _).symm
  | tmul z m => rfl
  | add a b ha hb =>
    rw [map_add, map_add, ha, hb, ← map_add]
    exact congrArg _ (Subtype.ext (map_add _ a b).symm)

end Complex

set_option maxHeartbeats 2000000 in
open TensorProduct in
/-- Q2495664, **universal coefficient theorem** (for homology): let `C` be a chain complex of free modules over a principal ideal domain `R` and `M` an `R`-module.
Then there is an exact sequence `0 → Hₙ(C) ⊗ M → Hₙ(C ⊗ M) → Tor₁ (Hₙ₋₁(C), M) → 0`, and it splits. The first map is `[z] ⊗ m ↦ [z ⊗ m]`. (The degree is `n + 2`,
`n` any integer. `Tor₁` is defined with the presentation by the free module on all elements; `exists_torEquiv` is the independence from the presentation.) -/
theorem universal_coefficient_homology (C : Complex R) [∀ n, Module.Free R (C.X n)] (M : Type u) [AddCommGroup M] [Module R M] (n : ℤ) :
    ∃ τ : (C.tensor M).H (n + 1) →ₗ[R] Tor₁ R (C.H n) M, Function.Injective (C.μ M (n + 1)) ∧ LinearMap.range (C.μ M (n + 1)) = LinearMap.ker τ ∧ Function.Surjective τ ∧
      ∃ r : (C.tensor M).H (n + 1) →ₗ[R] C.H (n + 1) ⊗[R] M, r.comp (C.μ M (n + 1)) = LinearMap.id := by
  let q := ((C.B (n + 1)).submoduleOf (C.Z n)).mkQ
  have hZ : Module.Projective R (C.Z n) := projective_submodule _
  obtain ⟨e⟩ := exists_torEquiv M q (Submodule.mkQ_surjective _) (Finsupp.linearCombination R (id : C.H n → C.H n)) (Finsupp.linearCombination_id_surjective R _)
  have hq (x : C.X (n + 1 + 1)) : q ⟨C.d (n + 1) x, C.B_le n ⟨x, rfl⟩⟩ = 0 := (Submodule.Quotient.mk_eq_zero _).2 ⟨x, rfl⟩
  -- the map `C → ker q = B`
  let dd : C.X (n + 1 + 1) →ₗ[R] LinearMap.ker q := ((C.d (n + 1)).codRestrict (C.Z n) fun x => C.B_le n ⟨x, rfl⟩).codRestrict _ fun x => hq x
  have hdd : Function.Surjective dd := by
    rintro ⟨z, hz⟩
    obtain ⟨x, hx⟩ := (Submodule.Quotient.mk_eq_zero _).1 hz
    exact ⟨x, Subtype.ext (Subtype.ext hx)⟩
  have hdd' : (C.Z n).subtype.comp ((LinearMap.ker q).subtype.comp dd) = C.d (n + 1) := rfl
  obtain ⟨r0, hr0⟩ := C.exists_retraction n inferInstance
  obtain ⟨r1, hr1⟩ := C.exists_retraction (n + 1) inferInstance
  have hinj : Function.Injective ((C.Z n).subtype.rTensor M) := by
    have h1 : r0.comp (C.Z n).subtype = LinearMap.id := LinearMap.ext hr0
    refine Function.LeftInverse.injective (g := r0.rTensor M) fun x => ?_
    rw [← LinearMap.comp_apply, ← LinearMap.rTensor_comp, h1, LinearMap.rTensor_id, LinearMap.id_apply]
  have hmem (x : C.X (n + 1 + 1) ⊗[R] M) (hx : (C.d (n + 1)).rTensor M x = 0) : dd.rTensor M x ∈ TorOf M q := by
    rw [LinearMap.mem_ker]
    apply hinj
    rw [map_zero, ← hx, ← hdd', LinearMap.rTensor_comp, LinearMap.rTensor_comp]; rfl
  have hdd0 : dd.comp (C.d (n + 1 + 1)) = 0 := LinearMap.ext fun x => Subtype.ext (Subtype.ext (LinearMap.congr_fun (C.d_comp (n + 1)) x))
  let t1 : (C.tensor M).H (n + 1) →ₗ[R] LinearMap.ker q ⊗[R] M :=
    (C.tensor M).liftH (N := LinearMap.ker q ⊗[R] M) (n + 1) ((dd.rTensor M).comp ((C.tensor M).Z (n + 1)).subtype) fun x => rTensor_zero_of_comp M hdd0 x
  let t : (C.tensor M).H (n + 1) →ₗ[R] TorOf M q := t1.codRestrict _ fun y => by
    obtain ⟨⟨y, hy⟩, rfl⟩ := Submodule.mkQ_surjective _ y
    exact hmem y hy
  let q1 := ((C.B (n + 1 + 1)).submoduleOf (C.Z (n + 1))).mkQ
  have hrd : (q1.comp r1).comp (C.d (n + 1 + 1)) = 0 := LinearMap.ext fun x => by
    change q1 (r1 (C.d (n + 1 + 1) x)) = 0
    rw [show r1 (C.d (n + 1 + 1) x) = ⟨C.d (n + 1 + 1) x, C.B_le (n + 1) ⟨x, rfl⟩⟩ from hr1 ⟨_, C.B_le (n + 1) ⟨x, rfl⟩⟩]
    exact (Submodule.Quotient.mk_eq_zero _).2 ⟨x, rfl⟩
  let r : (C.tensor M).H (n + 1) →ₗ[R] C.H (n + 1) ⊗[R] M :=
    (C.tensor M).liftH (N := C.H (n + 1) ⊗[R] M) (n + 1) (((q1.comp r1).rTensor M).comp ((C.tensor M).Z (n + 1)).subtype) fun x => rTensor_zero_of_comp M hrd x
  have hqs : Function.Surjective (q1.rTensor M) := LinearMap.rTensor_surjective M (Submodule.mkQ_surjective _)
  have hr : r.comp (C.μ M (n + 1)) = LinearMap.id := by
    refine LinearMap.ext fun y => ?_
    obtain ⟨z, rfl⟩ := hqs y
    rw [LinearMap.comp_apply, C.μ_tmul M (n + 1) z]
    change (q1.comp r1).rTensor M ((C.Z (n + 1)).subtype.rTensor M z) = q1.rTensor M z
    have h1 : (q1.comp r1).comp (C.Z (n + 1)).subtype = q1 := LinearMap.ext fun z => congrArg q1 (hr1 z)
    rw [← LinearMap.comp_apply, ← LinearMap.rTensor_comp, h1]
  refine ⟨e.toLinearMap.comp t, ?_, ?_, ?_, r, hr⟩
  · exact Function.LeftInverse.injective (g := r) fun x => LinearMap.congr_fun hr x
  · ext y
    have h0 : y ∈ LinearMap.ker (e.toLinearMap.comp t) ↔ t y = 0 := by
      rw [LinearMap.mem_ker, LinearMap.comp_apply]; exact e.map_eq_zero_iff
    rw [h0]
    have hex : Function.Exact ((C.Z (n + 1)).subtype.rTensor M) (dd.rTensor M) := rTensor_exact M (fun x => by
      constructor
      · intro hx
        exact ⟨⟨x, congrArg (fun z : LinearMap.ker q => (z.1.1 : C.X (n + 1))) hx⟩, rfl⟩
      · rintro ⟨z, rfl⟩; exact Subtype.ext (Subtype.ext z.2)) hdd
    constructor
    · rintro ⟨x, rfl⟩
      obtain ⟨z, rfl⟩ := hqs x
      rw [C.μ_tmul M (n + 1) z]
      exact Subtype.ext ((hex _).2 ⟨z, rfl⟩)
    · intro hy
      obtain ⟨⟨y, hy'⟩, rfl⟩ := Submodule.mkQ_surjective _ y
      have h1 : dd.rTensor M y = 0 := congrArg Subtype.val hy
      obtain ⟨z, rfl⟩ := (hex _).1 h1
      exact ⟨_, C.μ_tmul M (n + 1) z⟩
  · refine e.surjective.comp ?_
    rintro ⟨x, hx⟩
    obtain ⟨y, rfl⟩ := LinearMap.rTensor_surjective M hdd x
    have hy : (C.d (n + 1)).rTensor M y = 0 := by
      rw [← hdd', LinearMap.rTensor_comp, LinearMap.rTensor_comp, LinearMap.comp_apply, LinearMap.comp_apply, LinearMap.mem_ker.1 hx, map_zero]
    exact ⟨Submodule.Quotient.mk ⟨y, hy⟩, rfl⟩

end Thousand.Algebra4UniversalCoefficient
