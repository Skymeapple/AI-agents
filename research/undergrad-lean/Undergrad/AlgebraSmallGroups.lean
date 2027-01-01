import Mathlib
import Undergrad.AlgebraCharacters

/-! # Character tables of small groups (entry 17): `S₃`, `D₄`, `Q₈`

The groups of order at most `8` with non-commutative multiplication. (For abelian groups the
irreducible characters are the homomorphisms to `ℂ*`, see entries 11 and 12.) -/

open Module Representation Undergrad.Characters

namespace Undergrad.SmallGroups

variable {G : Type*} [Group G] [Fintype G]

/-- If `M` is a matrix representation with entries in `ℤ[i]` and integer character `f` of norm `1`,
then `f` is an irreducible character. -/
theorem isIrrChar_of_matrix {d : ℕ} (M : G →* Matrix (Fin d) (Fin d) GaussianInt) (f : G → ℤ)
    (hf : ∀ g, (M g).trace = f g) (hn : ∑ g, f g * f g⁻¹ = Fintype.card G) :
    IsIrrChar fun g => (f g : ℂ) := by
  let φ : G →* Matrix (Fin d) (Fin d) ℂ := (GaussianInt.toComplex.mapMatrix : _ →+* _).toMonoidHom.comp M
  let ρ : Representation ℂ G (Fin d → ℂ) := (MonoidHomClass.toMonoidHom (Matrix.toLinAlgEquiv' (R := ℂ) (n := Fin d))).comp φ
  have h1 : ρ.character = fun g => (f g : ℂ) := by
    ext g
    have h2 : ρ.character g = (φ g).trace := by
      change LinearMap.trace ℂ _ (Matrix.toLin' (φ g)) = _
      rw [Matrix.trace_toLin'_eq]
    have h3 : (φ g).trace = GaussianInt.toComplex ((M g).trace) :=
      (AddMonoidHom.map_trace GaussianInt.toComplex (M g)).symm
    rw [h2, h3, hf]; simp
  refine ⟨d, ρ, ?_, h1⟩
  rw [irreducible_iff_norm, h1]
  show ∑ g, ((f g : ℤ) : ℂ) * (f g⁻¹ : ℤ) = _
  exact_mod_cast hn

/-- If a finite set of irreducible characters has as many elements as there are conjugacy classes, it
contains all irreducible characters. -/
theorem classification (S : Finset (G → ℤ)) (hS : ∀ f ∈ S, IsIrrChar fun g => (f g : ℂ))
    (hcard : S.card = Nat.card (ConjClasses G)) (χ : G → ℂ) :
    IsIrrChar χ ↔ ∃ f ∈ S, χ = fun g => (f g : ℂ) := by
  have hinj : Function.Injective fun (f : S) => (⟨_, hS f.1 f.2⟩ : {χ : G → ℂ // IsIrrChar χ}) := by
    intro f f' h
    ext g
    have : ((f.1 g : ℤ) : ℂ) = f'.1 g := congrFun (congrArg Subtype.val h) g
    exact_mod_cast this
  have : Finite {χ : G → ℂ // IsIrrChar χ} :=
    irreducible_characters_orthonormal_basis.2.1.finite
  have hbij := (Nat.bijective_iff_injective_and_card _).2 ⟨hinj, by
    rw [card_irreducible_characters, ← hcard, Nat.card_eq_fintype_card, Fintype.card_coe]⟩
  constructor
  · intro h
    obtain ⟨f, hf⟩ := hbij.2 ⟨χ, h⟩
    exact ⟨f.1, f.2, (congrArg Subtype.val hf).symm⟩
  · rintro ⟨f, hf, rfl⟩
    exact hS f hf

section S3

/-- The standard two-dimensional representation of `S₃`. -/
def stdS3 : Equiv.Perm (Fin 3) →* Matrix (Fin 2) (Fin 2) GaussianInt where
  toFun σ := Matrix.of fun i j =>
    (if σ j.castSucc = i.castSucc then 1 else 0) - (if σ 2 = i.castSucc then 1 else 0)
  map_one' := by decide +kernel
  map_mul' := by decide +kernel

/-- **Entry 17, character table of `S₃`.** The irreducible characters of the symmetric group `S₃` are
exactly three: the trivial character, the signature, and `σ ↦ (number of fixed points of σ) - 1`. -/
theorem irreducible_characters_S3 (χ : Equiv.Perm (Fin 3) → ℂ) :
    IsIrrChar χ ↔ χ = (fun _ => 1) ∨ χ = (fun σ => ((Equiv.Perm.sign σ : ℤ) : ℂ)) ∨
      χ = fun σ => ((Finset.univ.filter fun i => σ i = i).card : ℂ) - 1 := by
  have h := classification (G := Equiv.Perm (Fin 3))
    {fun _ => 1, fun σ => (Equiv.Perm.sign σ : ℤ),
      fun σ => ((Finset.univ.filter fun i => σ i = i).card : ℤ) - 1} ?_ ?_ χ
  · rw [h]; simp
  · intro f hf
    simp only [Finset.mem_insert, Finset.mem_singleton] at hf
    rcases hf with rfl | rfl | rfl
    · exact isIrrChar_of_matrix (d := 1) 1 _ (by decide +kernel) (by decide +kernel)
    · exact isIrrChar_of_matrix (d := 1)
        { toFun := fun σ => Matrix.of fun _ _ => ((Equiv.Perm.sign σ : ℤ) : GaussianInt)
          map_one' := by decide +kernel
          map_mul' := by decide +kernel } _ (by decide +kernel) (by decide +kernel)
    · exact isIrrChar_of_matrix stdS3 _ (by decide +kernel) (by decide +kernel)
  · rw [Nat.card_eq_fintype_card]; decide +kernel

end S3

section D4

open DihedralGroup

/-- The four linear characters of `D₄`, for `ε, δ = ±1`: `r ↦ ε`, `s ↦ δ`. -/
def linD4 (ε δ : ℤ) : DihedralGroup 4 → ℤ
  | r i => ε ^ i.val
  | sr i => δ * ε ^ i.val

/-- The character of degree two of `D₄`: `2` at the identity, `-2` at the central rotation `r 2`, and
`0` elsewhere. -/
def chiD4 : DihedralGroup 4 → ℤ
  | r i => if i = 0 then 2 else if i = 2 then -2 else 0
  | sr _ => 0

/-- The symmetries of the square as matrices. -/
def matD4 : DihedralGroup 4 → Matrix (Fin 2) (Fin 2) GaussianInt
  | r i => !![0, -1; 1, 0] ^ i.val
  | sr i => !![1, 0; 0, -1] * !![0, -1; 1, 0] ^ i.val

/-- **Entry 17, character table of `D₄`.** The dihedral group of order `8` has exactly five
irreducible characters: four linear ones, given by `r ↦ ±1`, `s ↦ ±1`, and `chiD4` of degree `2`,
afforded by the symmetries of the square. -/
theorem irreducible_characters_D4 (χ : DihedralGroup 4 → ℂ) :
    IsIrrChar χ ↔ ∃ f ∈ ({linD4 1 1, linD4 1 (-1), linD4 (-1) 1, linD4 (-1) (-1), chiD4} :
      Finset (DihedralGroup 4 → ℤ)), χ = fun g => (f g : ℂ) := by
  have hlin : ∀ ε ∈ ({1, -1} : Finset ℤ), ∀ δ ∈ ({1, -1} : Finset ℤ),
      IsIrrChar fun g => (linD4 ε δ g : ℂ) := by
    intro ε hε δ hδ
    refine isIrrChar_of_matrix (d := 1)
        { toFun := fun g => Matrix.of fun _ _ => ((linD4 ε δ g : ℤ) : GaussianInt)
          map_one' := ?_
          map_mul' := ?_ } _ ?_ ?_ <;>
      (revert ε δ; decide +kernel)
  refine classification _ ?_ ?_ χ
  · intro f hf
    simp only [Finset.mem_insert, Finset.mem_singleton] at hf
    rcases hf with rfl | rfl | rfl | rfl | rfl
    · exact hlin _ (by simp) _ (by simp)
    · exact hlin _ (by simp) _ (by simp)
    · exact hlin _ (by simp) _ (by simp)
    · exact hlin _ (by simp) _ (by simp)
    · exact isIrrChar_of_matrix ⟨⟨matD4, by decide +kernel⟩, by decide +kernel⟩ _ (by decide +kernel)
        (by decide +kernel)
  · rw [Nat.card_eq_fintype_card]; decide +kernel

end D4

section Q8

open QuaternionGroup

/-- The four linear characters of `Q₈`, for `ε, δ = ±1`: `a ↦ ε`, `x ↦ δ`. -/
def linQ8 (ε δ : ℤ) : QuaternionGroup 2 → ℤ
  | a i => ε ^ i.val
  | xa i => δ * ε ^ i.val

/-- The character of degree two of `Q₈`: `2` at `1`, `-2` at `-1 = a 2`, and `0` elsewhere. -/
def chiQ8 : QuaternionGroup 2 → ℤ
  | a i => if i = 0 then 2 else if i = 2 then -2 else 0
  | xa _ => 0

/-- The quaternion units as complex matrices. -/
def matQ8 : QuaternionGroup 2 → Matrix (Fin 2) (Fin 2) GaussianInt
  | a i => !![⟨0, 1⟩, 0; 0, ⟨0, -1⟩] ^ i.val
  | xa i => !![0, -1; 1, 0] * !![⟨0, 1⟩, 0; 0, ⟨0, -1⟩] ^ i.val

/-- **Entry 17, character table of `Q₈`.** The quaternion group of order `8` has exactly five
irreducible characters: four linear ones, and `chiQ8` of degree `2`. Its character table is the same
as that of `D₄`. -/
theorem irreducible_characters_Q8 (χ : QuaternionGroup 2 → ℂ) :
    IsIrrChar χ ↔ ∃ f ∈ ({linQ8 1 1, linQ8 1 (-1), linQ8 (-1) 1, linQ8 (-1) (-1), chiQ8} :
      Finset (QuaternionGroup 2 → ℤ)), χ = fun g => (f g : ℂ) := by
  have hlin : ∀ ε ∈ ({1, -1} : Finset ℤ), ∀ δ ∈ ({1, -1} : Finset ℤ),
      IsIrrChar fun g => (linQ8 ε δ g : ℂ) := by
    intro ε hε δ hδ
    refine isIrrChar_of_matrix (d := 1)
        { toFun := fun g => Matrix.of fun _ _ => ((linQ8 ε δ g : ℤ) : GaussianInt)
          map_one' := ?_
          map_mul' := ?_ } _ ?_ ?_ <;>
      (revert ε δ; decide +kernel)
  refine classification _ ?_ ?_ χ
  · intro f hf
    simp only [Finset.mem_insert, Finset.mem_singleton] at hf
    rcases hf with rfl | rfl | rfl | rfl | rfl
    · exact hlin _ (by simp) _ (by simp)
    · exact hlin _ (by simp) _ (by simp)
    · exact hlin _ (by simp) _ (by simp)
    · exact hlin _ (by simp) _ (by simp)
    · exact isIrrChar_of_matrix ⟨⟨matQ8, by decide +kernel⟩, by decide +kernel⟩ _ (by decide +kernel)
        (by decide +kernel)
  · rw [Nat.card_eq_fintype_card]; decide +kernel

end Q8

end Undergrad.SmallGroups
