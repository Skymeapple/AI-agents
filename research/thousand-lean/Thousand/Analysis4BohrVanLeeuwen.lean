import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.MeasureTheory.Measure.Haar.Unique
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.LinearAlgebra.CrossProduct
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! # The Bohr-van Leeuwen theorem -/

open MeasureTheory

namespace Thousand.BohrVanLeeuwen

/-- Physical space `ℝ³`. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

variable {n : ℕ}

/-- The velocities `v_i = (p_i - e_i A(x_i)) / m_i` of particles with charges `e i` and masses `m i` in the magnetic field `curl A`, as functions of positions and
canonical momenta. -/
noncomputable def velocity (m e : Fin n → ℝ) (A : Space → Space) (z : (Fin n → Space) × (Fin n → Space)) (i : Fin n) : Space :=
  (m i)⁻¹ • (z.2 i - e i • A (z.1 i))

/-- The Hamiltonian `∑ |p_i - e_i A(x_i)|² / (2 m_i) + U(x)` of charged particles in the magnetic field `curl A` with the potential energy `U` of all other
forces (interactions, walls, electric fields). -/
noncomputable def hamiltonian (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (A : Space → Space) (z : (Fin n → Space) × (Fin n → Space)) : ℝ :=
  ∑ i, ‖z.2 i - e i • A (z.1 i)‖ ^ 2 / (2 * m i) + U z.1

/-- The phase space integral of `g(x, v) exp(-β H)` over configurations in `Λ` (for example `Λ = V^n` for a vessel `V`) and all momenta; `g` is a function of positions and velocities. -/
noncomputable def boltzmannIntegral (β : ℝ) (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (Λ : Set (Fin n → Space)) (A : Space → Space)
    (g : (Fin n → Space) → (Fin n → Space) → ℝ) : ℝ :=
  ∫ z, g z.1 (velocity m e A z) * Real.exp (-β * hamiltonian m e U A z) ∂((volume.restrict Λ).prod volume)

/-- The partition function `Z = ∫ exp(-β H) dx dp`. -/
noncomputable def partition (β : ℝ) (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (Λ : Set (Fin n → Space)) (A : Space → Space) : ℝ :=
  boltzmannIntegral β m e U Λ A fun _ _ => 1

/-- The thermal average of a function of positions and velocities in the canonical ensemble. -/
noncomputable def average (β : ℝ) (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (Λ : Set (Fin n → Space)) (A : Space → Space)
    (g : (Fin n → Space) → (Fin n → Space) → ℝ) : ℝ :=
  boltzmannIntegral β m e U Λ A g / partition β m e U Λ A

/-- The free energy `F = -log Z / β`. -/
noncomputable def freeEnergy (β : ℝ) (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (Λ : Set (Fin n → Space)) (A : Space → Space) : ℝ :=
  -(Real.log (partition β m e U Λ A) / β)

/-- The component along the direction `w` of the magnetic moment `∑ e_i / 2 x_i × v_i` of the moving charges. -/
noncomputable def magneticMoment (e : Fin n → ℝ) (w : Fin 3 → ℝ) (x v : Fin n → Space) : ℝ :=
  ∑ i, e i / 2 * (w ⬝ᵥ crossProduct (x i).ofLp (v i).ofLp)

/-- The shift `p_i ↦ p_i + e_i A(x_i)` of the momenta. -/
noncomputable def shift (e : Fin n → ℝ) {A : Space → Space} (hA : Measurable A) :
    (Fin n → Space) × (Fin n → Space) ≃ᵐ (Fin n → Space) × (Fin n → Space) where
  toFun z := (z.1, fun i => z.2 i + e i • A (z.1 i))
  invFun z := (z.1, fun i => z.2 i - e i • A (z.1 i))
  left_inv z := by simp
  right_inv z := by simp
  measurable_toFun := by
    refine measurable_fst.prodMk (measurable_pi_iff.2 fun i => ?_)
    exact ((measurable_pi_apply i).comp measurable_snd).add ((hA.comp ((measurable_pi_apply i).comp measurable_fst)).const_smul (e i))
  measurable_invFun := by
    refine measurable_fst.prodMk (measurable_pi_iff.2 fun i => ?_)
    exact ((measurable_pi_apply i).comp measurable_snd).sub ((hA.comp ((measurable_pi_apply i).comp measurable_fst)).const_smul (e i))

lemma measurePreserving_shift (e : Fin n → ℝ) {A : Space → Space} (hA : Measurable A) (Λ : Set (Fin n → Space)) :
    MeasurePreserving (shift e hA) ((volume.restrict Λ).prod volume) ((volume.restrict Λ).prod volume) := by
  refine MeasurePreserving.skew_product (g := fun (x p : Fin n → Space) => fun i => p i + e i • A (x i)) (MeasurePreserving.id _) ?_ (.of_forall fun x => ?_)
  · exact (measurable_snd.comp (shift e hA).measurable_toFun)
  · exact (measurePreserving_add_right volume (fun i => e i • A (x i))).map_eq

/-- After the shift of the momenta the vector potential has disappeared from the Boltzmann integral. -/
lemma boltzmannIntegral_eq (β : ℝ) (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (Λ : Set (Fin n → Space)) {A : Space → Space} (hA : Measurable A)
    (g : (Fin n → Space) → (Fin n → Space) → ℝ) : boltzmannIntegral β m e U Λ A g = boltzmannIntegral β m e U Λ 0 g := by
  rw [boltzmannIntegral, ← (measurePreserving_shift e hA Λ).integral_comp (shift e hA).measurableEmbedding, boltzmannIntegral]
  refine integral_congr_ae (.of_forall fun z => ?_)
  have h1 : velocity m e A (shift e hA z) = velocity m e 0 z := by
    funext i; simp [velocity, shift]
  have h2 : hamiltonian m e U A (shift e hA z) = hamiltonian m e U 0 z := by
    simp [hamiltonian, shift]
  simp only [h1, h2]; rfl

/-- Q890875, **Bohr–van Leeuwen theorem**: in classical statistical mechanics there is no diamagnetism and no paramagnetism of moving charges. For finitely many particles with masses
`m i` and charges `e i`, with any potential energy `U` and any configuration region `Λ`, in the canonical ensemble at inverse temperature `β` in the
magnetic field with vector potential `A`:
the partition function and the free energy do not depend on the magnetic field, and so the magnetization, the derivative `-∂F/∂B` of the free energy in
any family of magnetic fields, vanishes; the thermal average of every function of positions and velocities is the same as without a field; and the
average of every component of the magnetic moment of the charges vanishes. -/
theorem bohr_van_leeuwen (β : ℝ) (m e : Fin n → ℝ) (U : (Fin n → Space) → ℝ) (Λ : Set (Fin n → Space)) :
    (∀ A : Space → Space, Measurable A → partition β m e U Λ A = partition β m e U Λ 0 ∧ freeEnergy β m e U Λ A = freeEnergy β m e U Λ 0) ∧
    (∀ A : Space → Space → Space, (∀ B, Measurable (A B)) → ∀ B, HasFDerivAt (fun B => -freeEnergy β m e U Λ (A B)) (0 : Space →L[ℝ] ℝ) B) ∧
    (∀ A : Space → Space, Measurable A → ∀ g, average β m e U Λ A g = average β m e U Λ 0 g) ∧
    ∀ A : Space → Space, Measurable A → ∀ w, average β m e U Λ A (magneticMoment e w) = 0 := by
  have h1 : ∀ A : Space → Space, Measurable A → partition β m e U Λ A = partition β m e U Λ 0 := fun A hA => boltzmannIntegral_eq β m e U Λ hA _
  have h2 : ∀ A : Space → Space, Measurable A → ∀ g, average β m e U Λ A g = average β m e U Λ 0 g := fun A hA g => by
    rw [average, average, h1 A hA, boltzmannIntegral_eq β m e U Λ hA]
  refine ⟨fun A hA => ⟨h1 A hA, by rw [freeEnergy, freeEnergy, h1 A hA]⟩, fun A hA B => ?_, h2, fun A hA w => ?_⟩
  · have : (fun B => -freeEnergy β m e U Λ (A B)) = fun _ => -freeEnergy β m e U Λ 0 := by
      funext B; rw [freeEnergy, freeEnergy, h1 _ (hA B)]
    rw [this]; exact hasFDerivAt_const _ _
  · rw [h2 A hA, average]
    suffices h : boltzmannIntegral β m e U Λ 0 (magneticMoment e w) = 0 by rw [h, zero_div]
    -- the moment is odd in the velocities
    have hneg : MeasurePreserving (fun z : (Fin n → Space) × (Fin n → Space) => (z.1, -z.2)) ((volume.restrict Λ).prod volume)
        ((volume.restrict Λ).prod volume) :=
      (MeasurePreserving.id _).prod (volume_preserving_pi fun _ => Measure.measurePreserving_neg (volume : Measure Space))
    have hemb : MeasurableEmbedding fun z : (Fin n → Space) × (Fin n → Space) => (z.1, -z.2) :=
      ((MeasurableEquiv.refl _).prodCongr (MeasurableEquiv.neg (Fin n → Space))).measurableEmbedding
    have h3 : boltzmannIntegral β m e U Λ 0 (magneticMoment e w) = -boltzmannIntegral β m e U Λ 0 (magneticMoment e w) := by
      conv_lhs => rw [boltzmannIntegral, ← hneg.integral_comp hemb]
      rw [boltzmannIntegral, ← integral_neg]
      refine integral_congr_ae (.of_forall fun z => ?_)
      have h4 : velocity m e 0 (z.1, -z.2) = -velocity m e 0 z := by funext i; simp [velocity]
      have h5 : hamiltonian m e U 0 (z.1, -z.2) = hamiltonian m e U 0 z := by simp [hamiltonian]
      have h6 : magneticMoment e w z.1 (-velocity m e 0 z) = -magneticMoment e w z.1 (velocity m e 0 z) := by
        simp only [magneticMoment, Pi.neg_apply, WithLp.ofLp_neg, map_neg, dotProduct_neg, mul_neg, Finset.sum_neg_distrib]
      simp only [h4, h5, h6, neg_mul]
    linarith

end Thousand.BohrVanLeeuwen
