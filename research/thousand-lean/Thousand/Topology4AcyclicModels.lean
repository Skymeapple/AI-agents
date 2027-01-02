import Mathlib.Algebra.Homology.Homotopy
import Mathlib.Algebra.Homology.Additive
import Mathlib.Algebra.Homology.HomotopyCategory
import Mathlib.Algebra.Homology.ShortComplex.ModuleCat
import Mathlib.Algebra.Homology.ShortComplex.HomologicalComplex
import Mathlib.Algebra.Category.ModuleCat.Abelian
import Mathlib.CategoryTheory.Abelian.FunctorCategory
import Mathlib.CategoryTheory.Limits.FunctorCategory.Finite
import Mathlib.Tactic

/-! # The theorem on acyclic models -/

open CategoryTheory CategoryTheory.Limits

universe w v u

namespace Thousand.Topology4AcyclicModels

variable {C : Type u} [Category.{v} C] {R : Type*} [CommRing R] {J : Type*} (M : J → C)

/-- The functor `F` is free with the models `M j`: there are elements `e i ∈ F (M (m i))` such that for every object `X` the elements
`F f (e i)`, for all `i` and all morphisms `f : M (m i) ⟶ X`, are a basis of `F X`. -/
def FreeOn (F : C ⥤ ModuleCat.{max u v w} R) : Prop :=
  ∃ (I : Type (max u v w)) (m : I → J) (e : ∀ i, F.obj (M (m i))), ∀ X : C,
    LinearIndependent R (fun p : Σ i, (M (m i) ⟶ X) => (F.map p.2).hom (e p.1)) ∧
      ⊤ ≤ Submodule.span R (Set.range fun p : Σ i, (M (m i) ⟶ X) => (F.map p.2).hom (e p.1))

/-- The evaluation of a complex of functors at an object. -/
noncomputable abbrev at' (L : ChainComplex (C ⥤ ModuleCat.{max u v w} R) ℕ) (X : C) : ChainComplex (ModuleCat.{max u v w} R) ℕ :=
  (((evaluation C (ModuleCat.{max u v w} R)).obj X).mapHomologicalComplex _).obj L

/-- The complex `L` is acyclic on the models: the homology of `L (M j)` vanishes in the positive degrees. -/
def AcyclicOn (L : ChainComplex (C ⥤ ModuleCat.{max u v w} R) ℕ) : Prop := ∀ (j : J) (n : ℕ), 0 < n → (at' L (M j)).ExactAt n

variable {M}

/-- Natural maps from free functors can be lifted along sequences that are exact on the models. -/
theorem FreeOn.lift {F : C ⥤ ModuleCat.{max u v w} R} (hF : FreeOn M F) {G₁ G₂ G₃ : C ⥤ ModuleCat.{max u v w} R} (d : G₁ ⟶ G₂) (d' : G₂ ⟶ G₃)
    (h : ∀ j (x : G₂.obj (M j)), (d'.app (M j)).hom x = 0 → ∃ y, (d.app (M j)).hom y = x) (φ : F ⟶ G₂) (hφ : φ ≫ d' = 0) : ∃ ψ : F ⟶ G₁, ψ ≫ d = φ := by
  obtain ⟨I, m, e, hb⟩ := hF
  have h1 (i) : ∃ y, (d.app (M (m i))).hom y = (φ.app (M (m i))).hom (e i) := by
    refine h _ _ ?_
    have := congrArg (fun t : F ⟶ G₃ => (NatTrans.app t (M (m i))).hom (e i)) hφ
    simpa using this
  choose y hy using h1
  let b (X : C) := Module.Basis.mk (hb X).1 (hb X).2
  have hb' (X : C) (p) : b X p = (F.map p.2).hom (e p.1) := Module.Basis.mk_apply _ _ _
  let ψ (X : C) : F.obj X →ₗ[R] G₁.obj X := (b X).constr R fun p => (G₁.map p.2).hom (y p.1)
  have hψ (X : C) (p : Σ i, (M (m i) ⟶ X)) : ψ X ((F.map p.2).hom (e p.1)) = (G₁.map p.2).hom (y p.1) := by
    rw [← hb', Module.Basis.constr_basis]
  refine ⟨{ app := fun X => ModuleCat.ofHom (ψ X), naturality := fun X Y f => ?_ }, ?_⟩
  · refine ModuleCat.hom_ext ((b X).ext fun p => ?_)
    have h2 := hψ Y ⟨p.1, p.2 ≫ f⟩
    simp only [Functor.map_comp, ModuleCat.hom_comp, LinearMap.comp_apply] at h2
    simp only [ModuleCat.hom_comp, LinearMap.comp_apply, ModuleCat.hom_ofHom, hb', hψ, h2]
  · refine NatTrans.ext (funext fun X => ModuleCat.hom_ext ((b X).ext fun p => ?_))
    have h3 := congrArg (fun t => (ModuleCat.Hom.hom t) (y p.1)) (d.naturality p.2)
    have h4 := congrArg (fun t => (ModuleCat.Hom.hom t) (e p.1)) (φ.naturality p.2)
    simp only [ModuleCat.hom_comp, LinearMap.comp_apply] at h3 h4
    simp only [NatTrans.comp_app, ModuleCat.hom_comp, LinearMap.comp_apply, ModuleCat.hom_ofHom, hb', hψ, h3, h4, hy]

variable {K L : ChainComplex (C ⥤ ModuleCat.{max u v w} R) ℕ}

theorem AcyclicOn.exact (hL : AcyclicOn M L) (n : ℕ) (j : J) (x : (L.X (n + 1)).obj (M j)) (hx : ((L.d (n + 1) n).app (M j)).hom x = 0) :
    ∃ y, ((L.d (n + 2) (n + 1)).app (M j)).hom y = x := by
  have h1 := hL j (n + 1) (Nat.succ_pos n)
  rw [HomologicalComplex.exactAt_iff' _ (n + 2) (n + 1) n (by simp) (by simp), ShortComplex.moduleCat_exact_iff] at h1
  exact h1 x hx

theorem exact_zero (X : C) (x : (L.X 0).obj X) (hx : ((L.pOpcycles 0).app X).hom x = 0) : ∃ y, ((L.d 1 0).app X).hom y = x := by
  have h1 := (ShortComplex.exact_of_g_is_cokernel (ShortComplex.mk _ _ (L.d_pOpcycles 1 0)) (L.opcyclesIsCokernel 1 0 (by simp))).map ((evaluation C (ModuleCat.{max u v w} R)).obj X)
  rw [ShortComplex.moduleCat_exact_iff] at h1
  exact h1 x hx

theorem surj_zero (X : C) (x : (L.opcycles 0).obj X) : ∃ y, ((L.pOpcycles 0).app X).hom y = x := by
  have : Epi ((L.pOpcycles 0).app X) := inferInstanceAs (Epi (((evaluation C (ModuleCat.{max u v w} R)).obj X).map (L.pOpcycles 0)))
  exact (ModuleCat.epi_iff_surjective _).1 this x

theorem homologyMap_eq_iff (f : K ⟶ L) (φ : K.homology 0 ⟶ L.homology 0) :
    HomologicalComplex.homologyMap f 0 = φ ↔ f.f 0 ≫ L.pOpcycles 0 = K.pOpcycles 0 ≫ K.isoHomologyι₀.inv ≫ φ ≫ L.isoHomologyι₀.hom := by
  have h1 : HomologicalComplex.opcyclesMap f 0 = K.isoHomologyι₀.inv ≫ HomologicalComplex.homologyMap f 0 ≫ L.isoHomologyι₀.hom := by
    rw [← Category.assoc, ChainComplex.isoHomologyι₀_inv_naturality, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  rw [← HomologicalComplex.p_opcyclesMap, cancel_epi, h1, cancel_epi, cancel_mono]

/-- Q4677985, **acyclic models theorem**: let `K` and `L` be chain complexes, in degrees `≥ 0`, of functors from a category `C` to the `R`-modules (so the morphisms
between them are the natural chain maps). If all `K n` are free with models `M` and if `L` is acyclic on the models in positive degrees, then every
natural transformation `φ : H₀ K ⟶ H₀ L` is induced by a natural chain map `f : K ⟶ L`, and `f` is unique up to natural chain homotopy. -/
theorem acyclic_models (hK : ∀ n, FreeOn M (K.X n)) (hL : AcyclicOn M L) (φ : K.homology 0 ⟶ L.homology 0) :
    ∃ f : K ⟶ L, HomologicalComplex.homologyMap f 0 = φ ∧ ∀ g : K ⟶ L, HomologicalComplex.homologyMap g 0 = φ → Nonempty (Homotopy g f) := by
  have lift_d (n) (h : K.X (n + 2) ⟶ L.X (n + 1)) (hh : h ≫ L.d (n + 1) n = 0) : ∃ ψ : K.X (n + 2) ⟶ L.X (n + 2), ψ ≫ L.d (n + 2) (n + 1) = h :=
    (hK _).lift _ _ (fun j => hL.exact n j) h hh
  have lift_d' (n) (h : K.X (n + 1) ⟶ L.X (n + 1)) (hh : h ≫ L.d (n + 1) n = 0) : ∃ ψ : K.X (n + 1) ⟶ L.X (n + 2), ψ ≫ L.d (n + 2) (n + 1) = h :=
    (hK _).lift _ _ (fun j => hL.exact n j) h hh
  obtain ⟨f0, h0⟩ := (hK 0).lift (L.pOpcycles 0) (0 : _ ⟶ L.opcycles 0) (fun j x _ => surj_zero _ x)
    (K.pOpcycles 0 ≫ K.isoHomologyι₀.inv ≫ φ ≫ L.isoHomologyι₀.hom) comp_zero
  obtain ⟨f1, h1⟩ := (hK 1).lift (L.d 1 0) (L.pOpcycles 0) (fun j => exact_zero _) (K.d 1 0 ≫ f0) (by
    rw [Category.assoc, h0, ← Category.assoc, K.d_pOpcycles, zero_comp])
  have hsucc (n : ℕ) (p : Σ' (f : K.X n ⟶ L.X n) (f' : K.X (n + 1) ⟶ L.X (n + 1)), f' ≫ L.d (n + 1) n = K.d (n + 1) n ≫ f) :
      ∃ f'' : K.X (n + 2) ⟶ L.X (n + 2), f'' ≫ L.d (n + 2) (n + 1) = K.d (n + 2) (n + 1) ≫ p.2.1 :=
    lift_d n _ (by rw [Category.assoc, p.2.2, ← Category.assoc, K.d_comp_d, zero_comp])
  let f : K ⟶ L := ChainComplex.mkHom K L f0 f1 h1 fun n p => ⟨(hsucc n p).choose, (hsucc n p).choose_spec⟩
  have hf : HomologicalComplex.homologyMap f 0 = φ := by
    rw [homologyMap_eq_iff]; simpa [f] using h0
  refine ⟨f, hf, fun g hg => ?_⟩
  have he : (g - f).f 0 ≫ L.pOpcycles 0 = 0 := by
    rw [HomologicalComplex.sub_f_apply, Preadditive.sub_comp, (homologyMap_eq_iff g φ).1 hg, (homologyMap_eq_iff f φ).1 hf, sub_self]
  obtain ⟨s0, hs0⟩ := (hK 0).lift (L.d 1 0) (L.pOpcycles 0) (fun j => exact_zero _) _ he
  obtain ⟨s1, hs1⟩ := lift_d' 0 ((g - f).f 1 - K.d 1 0 ≫ s0) (by
    rw [Preadditive.sub_comp, Category.assoc, hs0, (g - f).comm, sub_self])
  have hsucc' (n : ℕ) (p : Σ' (s : K.X n ⟶ L.X (n + 1)) (s' : K.X (n + 1) ⟶ L.X (n + 2)), (g - f).f (n + 1) = K.d (n + 1) n ≫ s + s' ≫ L.d (n + 2) (n + 1)) :
      ∃ s'' : K.X (n + 2) ⟶ L.X (n + 3), (g - f).f (n + 2) = K.d (n + 2) (n + 1) ≫ p.2.1 + s'' ≫ L.d (n + 3) (n + 2) := by
    obtain ⟨s'', h⟩ := lift_d' (n + 1) ((g - f).f (n + 2) - K.d (n + 2) (n + 1) ≫ p.2.1) (by
      have h1 : p.2.1 ≫ L.d (n + 2) (n + 1) = (g - f).f (n + 1) - K.d (n + 1) n ≫ p.1 := eq_sub_of_add_eq' p.2.2.symm
      rw [Preadditive.sub_comp, Category.assoc, h1, (g - f).comm, Preadditive.comp_sub, ← Category.assoc, K.d_comp_d, zero_comp, sub_zero, sub_self])
    exact ⟨s'', by rw [h]; abel⟩
  exact ⟨Homotopy.equivSubZero.symm (Homotopy.mkInductive (g - f) s0 hs0.symm s1 (by rw [hs1]; abel) fun n p => ⟨(hsucc' n p).choose, (hsucc' n p).choose_spec⟩)⟩

/-- The usual corollary: two complexes that are free with models and acyclic on the models and have isomorphic homology in degree `0` are
naturally homotopy equivalent. -/
theorem homotopyEquiv (hK : ∀ n, FreeOn M (K.X n)) (hL : ∀ n, FreeOn M (L.X n)) (hK' : AcyclicOn M K) (hL' : AcyclicOn M L) (φ : K.homology 0 ≅ L.homology 0) :
    Nonempty (HomotopyEquiv K L) := by
  obtain ⟨f, hf, -⟩ := acyclic_models hK hL' φ.hom
  obtain ⟨g, hg, -⟩ := acyclic_models hL hK' φ.inv
  obtain ⟨a, -, ha⟩ := acyclic_models hK hK' (𝟙 _)
  obtain ⟨b, -, hb⟩ := acyclic_models hL hL' (𝟙 _)
  obtain ⟨h1⟩ := ha (f ≫ g) (by rw [HomologicalComplex.homologyMap_comp, hf, hg, Iso.hom_inv_id])
  obtain ⟨h2⟩ := ha (𝟙 _) (HomologicalComplex.homologyMap_id _ _)
  obtain ⟨h3⟩ := hb (g ≫ f) (by rw [HomologicalComplex.homologyMap_comp, hf, hg, Iso.inv_hom_id])
  obtain ⟨h4⟩ := hb (𝟙 _) (HomologicalComplex.homologyMap_id _ _)
  exact ⟨⟨f, g, h1.trans h2.symm, h3.trans h4.symm⟩⟩

end Thousand.Topology4AcyclicModels
