import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.WithDensity
import Mathlib.MeasureTheory.Integral.Bochner.Set

/-!
# The Hohenberg–Kohn theorems

`N` particles move in a space `R` (for example `ℝ³`) with the Hamiltonian `H₀ + ∑ v (x_i)`, where `H₀` contains the kinetic energy and the interaction of
the particles and is the same for all systems, and `v` is the external potential. The particle density of the ground state determines the potential up to
a constant, and the ground state energy is the minimum of a functional `F[ρ] + ∫ v ρ` of the density with a universal functional `F`.
-/

set_option autoImplicit false

open MeasureTheory Filter
open scoped ComplexInnerProductSpace ENNReal

namespace Thousand.HohenbergKohn

variable {R : Type*} [MeasurableSpace R] (m : Measure R) [SigmaFinite m] (N : ℕ)

/-- The space `L²` of the configurations of `N` particles. -/
noncomputable abbrev States := Lp ℂ 2 (Measure.pi fun _ : Fin N => m)

/-- The internal part of the Hamiltonian: a symmetric operator `H₀` on a domain `D` of wave functions. The closure of `D` is the space of the states of the
system, for example the space of the antisymmetric functions; `H₀` maps into this space. -/
structure Internal where
  D : Submodule ℂ (States m N)
  H₀ : D →ₗ[ℂ] States m N
  symm : ∀ φ χ : D, ⟪H₀ φ, (χ : States m N)⟫ = ⟪(φ : States m N), H₀ χ⟫
  mem : ∀ φ : D, H₀ φ ∈ D.topologicalClosure

variable {m N} (𝓢 : Internal m N)

/-- The external potential `v` is admissible: the multiplication by `v (x_i)` maps the domain to `L²`, and the multiplication by `∑ v (x_i)` maps it to the
space of the states. -/
structure Admissible (v : R → ℝ) : Prop where
  meas : Measurable v
  memLp : ∀ (φ : 𝓢.D) (i : Fin N), MemLp (fun x => (v (x i) : ℂ) * (φ : States m N) x) 2 (Measure.pi fun _ : Fin N => m)
  mem : ∀ φ : 𝓢.D, ∑ i, (memLp φ i).toLp ∈ 𝓢.D.topologicalClosure

variable {𝓢} {v v' : R → ℝ}

/-- The multiplication by the potential `v (x_i)` of one particle. -/
noncomputable def term (hv : Admissible 𝓢 v) (φ : 𝓢.D) (i : Fin N) : States m N := (hv.memLp φ i).toLp

theorem term_coe (hv : Admissible 𝓢 v) (φ : 𝓢.D) (i : Fin N) :
    ∀ᵐ x ∂(Measure.pi fun _ : Fin N => m), term hv φ i x = (v (x i) : ℂ) * (φ : States m N) x := (hv.memLp φ i).coeFn_toLp

/-- The multiplication by the potential `∑ v (x_i)`. -/
noncomputable def mult (hv : Admissible 𝓢 v) : 𝓢.D →ₗ[ℂ] States m N where
  toFun φ := ∑ i, (hv.memLp φ i).toLp
  map_add' φ χ := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← MemLp.toLp_add]
    refine MemLp.toLp_congr _ _ ?_
    filter_upwards [Lp.coeFn_add (φ : States m N) χ] with x hx
    rw [Submodule.coe_add, hx]; simp only [Pi.add_apply]; ring
  map_smul' c φ := by
    rw [Finset.smul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [RingHom.id_apply, ← MemLp.toLp_const_smul]
    refine MemLp.toLp_congr _ _ ?_
    filter_upwards [Lp.coeFn_smul c (φ : States m N)] with x hx
    rw [Submodule.coe_smul, hx]; simp only [Pi.smul_apply, smul_eq_mul]; ring

/-- The Hamiltonian `H₀ + ∑ v (x_i)`. -/
noncomputable def hamiltonian (hv : Admissible 𝓢 v) : 𝓢.D →ₗ[ℂ] States m N := 𝓢.H₀ + mult hv

/-- `ψ` is a ground state with the energy `E`: a normalized eigenfunction, and no state has a smaller mean energy. -/
structure IsGroundState (hv : Admissible 𝓢 v) (ψ : 𝓢.D) (E : ℝ) : Prop where
  norm : ‖(ψ : States m N)‖ = 1
  eigen : hamiltonian hv ψ = (E : ℂ) • (ψ : States m N)
  le : ∀ φ : 𝓢.D, ‖(φ : States m N)‖ = 1 → E ≤ (⟪(φ : States m N), hamiltonian hv φ⟫).re

/-- The particle density of the state `φ`, as a measure on the space `R`: the sum of the distributions of the `N` particles. -/
noncomputable def density (φ : States m N) : Measure R :=
  Measure.sum fun i : Fin N => ((Measure.pi fun _ : Fin N => m).withDensity fun x => ‖φ x‖ₑ ^ 2).map fun x => x i

theorem inner_mul_self (r : ℝ) (z : ℂ) : ⟪z, (r : ℂ) * z⟫ = ((r * ‖z‖ ^ 2 : ℝ) : ℂ) := by
  rw [RCLike.inner_apply, mul_assoc, Complex.mul_conj, Complex.normSq_eq_norm_sq]; push_cast; ring

/-- The distribution of the particle `i` in the state `φ`. -/
noncomputable def oneDensity (φ : States m N) (i : Fin N) : Measure R :=
  ((Measure.pi fun _ : Fin N => m).withDensity fun x => ‖φ x‖ₑ ^ 2).map fun x => x i

theorem density_eq (φ : States m N) : density φ = ∑ i, oneDensity φ i := by rw [density, Measure.sum_fintype]; rfl

theorem inner_term (hv : Admissible 𝓢 v) (φ : 𝓢.D) (i : Fin N) :
    Integrable v (oneDensity (φ : States m N) i) ∧ ⟪(φ : States m N), term hv φ i⟫ = ((∫ r, v r ∂oneDensity (φ : States m N) i : ℝ) : ℂ) := by
  have h1 : ∀ᵐ x ∂(Measure.pi fun _ : Fin N => m), ⟪(φ : States m N) x, term hv φ i x⟫ = ((v (x i) * ‖(φ : States m N) x‖ ^ 2 : ℝ) : ℂ) := by
    filter_upwards [term_coe hv φ i] with x hx
    rw [hx, inner_mul_self]
  have hint : Integrable (fun x => v (x i) * ‖(φ : States m N) x‖ ^ 2) (Measure.pi fun _ : Fin N => m) := by
    have h2 := L2.integrable_inner (𝕜 := ℂ) (φ : States m N) (term hv φ i)
    exact ((h2.congr h1).re).congr (.of_forall fun x => by simp only [RCLike.re_to_complex, Complex.ofReal_re])
  have hmφ : Measurable fun x => ‖(φ : States m N) x‖ₑ ^ 2 := ((Lp.stronglyMeasurable (φ : States m N)).measurable.enorm).pow_const 2
  have hfin : ∀ᵐ x ∂(Measure.pi fun _ : Fin N => m), ‖(φ : States m N) x‖ₑ ^ 2 < ∞ := .of_forall fun x => ENNReal.pow_lt_top enorm_lt_top
  have hsm (x : Fin N → R) (r : ℝ) : (‖(φ : States m N) x‖ₑ ^ 2).toReal • r = r * ‖(φ : States m N) x‖ ^ 2 := by
    rw [ENNReal.toReal_pow, toReal_enorm, smul_eq_mul, mul_comm]
  have hmi : Measurable fun x : Fin N → R => x i := measurable_pi_apply i
  constructor
  · rw [oneDensity, integrable_map_measure hv.meas.aestronglyMeasurable hmi.aemeasurable, integrable_withDensity_iff_integrable_smul' hmφ hfin]
    exact hint.congr (.of_forall fun x => (hsm x _).symm)
  · rw [oneDensity, integral_map hmi.aemeasurable hv.meas.aestronglyMeasurable, integral_withDensity_eq_integral_toReal_smul hmφ hfin,
      L2.inner_def, integral_congr_ae h1]
    refine (integral_ofReal (𝕜 := ℂ)).trans ?_
    congr 1
    exact integral_congr_ae (.of_forall fun x => (hsm x _).symm)

theorem mult_eq (hv : Admissible 𝓢 v) (φ : 𝓢.D) : mult hv φ = ∑ i, term hv φ i := rfl

/-- The mean energy in the external potential is `∫ v ρ`. -/
theorem inner_mult (hv : Admissible 𝓢 v) (φ : 𝓢.D) : ⟪(φ : States m N), mult hv φ⟫ = ((∫ r, v r ∂density (φ : States m N) : ℝ) : ℂ) := by
  rw [mult_eq, inner_sum, density_eq, integral_finsetSum_measure fun i _ => (inner_term hv φ i).1, Complex.ofReal_sum]
  exact Finset.sum_congr rfl fun i _ => (inner_term hv φ i).2

theorem energy_eq (hv : Admissible 𝓢 v) (φ : 𝓢.D) :
    (⟪(φ : States m N), hamiltonian hv φ⟫).re = (⟪(φ : States m N), 𝓢.H₀ φ⟫).re + ∫ r, v r ∂density (φ : States m N) := by
  rw [hamiltonian, LinearMap.add_apply, inner_add_right, inner_mult, Complex.add_re, Complex.ofReal_re]

theorem mult_symm (hv : Admissible 𝓢 v) (φ χ : 𝓢.D) : ⟪mult hv φ, (χ : States m N)⟫ = ⟪(φ : States m N), mult hv χ⟫ := by
  rw [mult_eq, mult_eq, sum_inner, inner_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [L2.inner_def, L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [term_coe hv φ i, term_coe hv χ i] with x h1 h2
  rw [h1, h2]
  simp only [RCLike.inner_apply, map_mul, Complex.conj_ofReal]; ring

theorem hamiltonian_symm (hv : Admissible 𝓢 v) (φ χ : 𝓢.D) : ⟪hamiltonian hv φ, (χ : States m N)⟫ = ⟪(φ : States m N), hamiltonian hv χ⟫ := by
  simp only [hamiltonian, LinearMap.add_apply, inner_add_left, inner_add_right, 𝓢.symm, mult_symm]

/-- A state with minimal mean energy satisfies the Schrödinger equation. -/
theorem eigen_of_min (hv : Admissible 𝓢 v) {E : ℝ} (hE : ∀ φ : 𝓢.D, ‖(φ : States m N)‖ = 1 → E ≤ (⟪(φ : States m N), hamiltonian hv φ⟫).re) {ψ : 𝓢.D}
    (hψ : ‖(ψ : States m N)‖ = 1) (h : (⟪(ψ : States m N), hamiltonian hv ψ⟫).re = E) : hamiltonian hv ψ = (E : ℂ) • (ψ : States m N) := by
  have hE' (φ : 𝓢.D) : E * ‖(φ : States m N)‖ ^ 2 ≤ (⟪(φ : States m N), hamiltonian hv φ⟫).re := by
    rcases eq_or_ne φ 0 with rfl | h0
    · simp
    have hn : 0 < ‖(φ : States m N)‖ := norm_pos_iff.2 fun h => h0 (Subtype.ext h)
    have h1 := hE ((‖(φ : States m N)‖⁻¹ : ℂ) • φ) (by
      rw [Submodule.coe_smul, norm_smul, norm_inv, Complex.norm_real, norm_norm, inv_mul_cancel₀ hn.ne'])
    rw [map_smul, Submodule.coe_smul, inner_smul_left, inner_smul_right, map_inv₀, Complex.conj_ofReal, ← mul_assoc, ← Complex.ofReal_inv,
      ← Complex.ofReal_mul, Complex.re_ofReal_mul] at h1
    have h2 := mul_le_mul_of_nonneg_right h1 (by positivity : 0 ≤ ‖(φ : States m N)‖ ^ 2)
    refine h2.trans_eq ?_
    field_simp
  set u : States m N := hamiltonian hv ψ - (E : ℂ) • (ψ : States m N)
  have hu (η : 𝓢.D) : (⟪(η : States m N), u⟫).re = 0 := by
    have hq (t : ℝ) : 0 ≤ (((⟪(η : States m N), hamiltonian hv η⟫).re - E * ‖(η : States m N)‖ ^ 2)) * (t * t) + 2 * (⟪(η : States m N), u⟫).re * t + 0 := by
      have h1 := hE' (ψ + (t : ℂ) • η)
      have h2 : ‖((ψ + (t : ℂ) • η : 𝓢.D) : States m N)‖ ^ 2 = 1 + 2 * t * (⟪(η : States m N), (ψ : States m N)⟫).re + t ^ 2 * ‖(η : States m N)‖ ^ 2 := by
        rw [Submodule.coe_add, Submodule.coe_smul, @norm_add_sq ℂ, hψ, inner_smul_right, ← inner_conj_symm, norm_smul, Complex.norm_real, mul_pow,
          Real.norm_eq_abs, sq_abs, RCLike.re_to_complex, Complex.re_ofReal_mul, Complex.conj_re]
        ring
      have h3 : (⟪((ψ + (t : ℂ) • η : 𝓢.D) : States m N), hamiltonian hv (ψ + (t : ℂ) • η)⟫).re =
          E + 2 * t * (⟪(η : States m N), hamiltonian hv ψ⟫).re + t ^ 2 * (⟪(η : States m N), hamiltonian hv η⟫).re := by
        have e1 : (⟪(ψ : States m N), hamiltonian hv η⟫).re = (⟪(η : States m N), hamiltonian hv ψ⟫).re := by
          rw [← hamiltonian_symm, ← inner_conj_symm, Complex.conj_re]
        rw [map_add, map_smul, Submodule.coe_add, Submodule.coe_smul, inner_add_left, inner_add_right, inner_add_right, inner_smul_left, inner_smul_left,
          inner_smul_right, inner_smul_right, Complex.conj_ofReal]
        simp only [Complex.add_re, Complex.re_ofReal_mul, h, e1]; ring
      have h4 : (⟪(η : States m N), u⟫).re = (⟪(η : States m N), hamiltonian hv ψ⟫).re - E * (⟪(η : States m N), (ψ : States m N)⟫).re := by
        simp only [u]
        rw [inner_sub_right, inner_smul_right, Complex.sub_re, Complex.re_ofReal_mul]
      rw [h2, h3] at h1
      rw [h4]; linarith
    have := discrim_le_zero hq
    rw [discrim] at this
    nlinarith [sq_nonneg (⟪(η : States m N), u⟫).re]
  have hmem : u ∈ 𝓢.D.topologicalClosure :=
    Submodule.sub_mem _ (Submodule.add_mem _ (𝓢.mem ψ) (hv.mem ψ)) (Submodule.smul_mem _ _ (𝓢.D.le_topologicalClosure ψ.2))
  have hclosed : IsClosed {w : States m N | (⟪w, u⟫).re = 0} := isClosed_eq (Complex.continuous_re.comp (by fun_prop)) continuous_const
  have h0 : (⟪u, u⟫).re = 0 := by
    have : (𝓢.D.topologicalClosure : Set (States m N)) ⊆ {w : States m N | (⟪w, u⟫).re = 0} := by
      rw [Submodule.topologicalClosure_coe]
      exact closure_minimal (fun w hw => hu ⟨w, hw⟩) hclosed
    exact this hmem
  have h1 : u = 0 := by
    have := @inner_self_eq_norm_sq ℂ _ _ _ _ u
    rw [RCLike.re_to_complex, h0] at this
    exact norm_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 this.symm)
  exact sub_eq_zero.1 h1

theorem eq_zero_of_pow_eq_zero' {a : ℝ≥0∞} {n : ℕ} (h : a ^ n = 0) : a = 0 := by
  by_contra h0; exact pow_ne_zero n h0 h

/-- If `∑ w (x_i)` is almost everywhere constant, then `w` is almost everywhere constant. -/
theorem const_of_sum {n : ℕ} {w : R → ℝ} {c : ℝ} (h : ∀ᵐ x ∂(Measure.pi fun _ : Fin (n + 1) => m), ∑ i, w (x i) = c) : ∃ c', ∀ᵐ r ∂m, w r = c' := by
  by_cases hm : m = 0
  · exact ⟨0, by rw [hm, ae_zero]; trivial⟩
  have h1 := (measurePreserving_piFinSuccAbove (fun _ : Fin (n + 1) => m) 0).symm.quasiMeasurePreserving.ae h
  have h2 := Measure.ae_ae_of_ae_prod (Measure.measurePreserving_swap.quasiMeasurePreserving.ae h1)
  haveI : NeZero (Measure.pi fun _ : Fin n => m) := ⟨fun h => by
    have := congrArg (fun μ => μ Set.univ) h
    simp only [Measure.pi_univ, Measure.coe_zero, Pi.zero_apply, Finset.prod_const] at this
    exact hm (Measure.measure_univ_eq_zero.1 (eq_zero_of_pow_eq_zero' this))⟩
  obtain ⟨y, hy⟩ := h2.exists
  refine ⟨c - ∑ i, w (y i), ?_⟩
  filter_upwards [hy] with r hr
  rw [Fin.sum_univ_succ] at hr
  simp [MeasurableEquiv.piFinSuccAbove] at hr
  linarith

/-- If the multiplication by two potentials differs by a factor only, the potentials differ by a constant where the function does not vanish. -/
theorem ae_sum_eq (hv : Admissible 𝓢 v) (hv' : Admissible 𝓢 v') (ψ : 𝓢.D) {e : ℝ} (h : mult hv ψ - mult hv' ψ = (e : ℂ) • (ψ : States m N))
    (hne : ∀ᵐ x ∂(Measure.pi fun _ : Fin N => m), (ψ : States m N) x ≠ 0) :
    ∀ᵐ x ∂(Measure.pi fun _ : Fin N => m), ∑ i, (fun r => v r - v' r) (x i) = e := by
  have h8 : ∑ i, (term hv ψ i - term hv' ψ i) = (e : ℂ) • (ψ : States m N) := by rw [← h, Finset.sum_sub_distrib]; rfl
  have a1 := Lp.coeFn_finsetSum Finset.univ fun i => term hv ψ i - term hv' ψ i
  have a2 := Lp.coeFn_smul (e : ℂ) (ψ : States m N)
  have a3 : ∀ᵐ x ∂(Measure.pi fun _ : Fin N => m), ∀ i, (term hv ψ i - term hv' ψ i : States m N) x =
      (v (x i) : ℂ) * (ψ : States m N) x - (v' (x i) : ℂ) * (ψ : States m N) x := by
    refine ae_all_iff.2 fun i => ?_
    filter_upwards [Lp.coeFn_sub (term hv ψ i) (term hv' ψ i), term_coe hv ψ i, term_coe hv' ψ i] with x b1 b2 b3
    rw [b1, Pi.sub_apply, b2, b3]
  rw [h8] at a1
  filter_upwards [a1, a2, a3, hne] with x b1 b2 b3 b4
  rw [b2] at b1
  simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, b3, ← sub_mul, ← Finset.sum_mul] at b1
  have b5 := mul_right_cancel₀ b4 b1
  have : ((∑ i, (v (x i) - v' (x i)) : ℝ) : ℂ) = (e : ℂ) := by rw [b5]; push_cast; rfl
  exact_mod_cast this

/-- The universal functional of the density (Levy's form): the smallest mean value of `H₀` in the states with the density `ρ`. -/
noncomputable def F (𝓢 : Internal m N) (ρ : Measure R) : ℝ :=
  sInf {e | ∃ φ : 𝓢.D, ‖(φ : States m N)‖ = 1 ∧ density (φ : States m N) = ρ ∧ e = (⟪(φ : States m N), 𝓢.H₀ φ⟫).re}

theorem IsGroundState.energy {hv : Admissible 𝓢 v} {ψ : 𝓢.D} {E : ℝ} (h : IsGroundState hv ψ E) :
    (⟪(ψ : States m N), 𝓢.H₀ ψ⟫).re + ∫ r, v r ∂density (ψ : States m N) = E := by
  rw [← energy_eq hv, h.eigen, inner_smul_right, inner_self_eq_norm_sq_to_K, h.norm]; simp

/-- Two Hamiltonians with a common eigenfunction. -/
theorem mult_sub (hv : Admissible 𝓢 v) (hv' : Admissible 𝓢 v') {ψ : 𝓢.D} {E E' : ℝ} (h : hamiltonian hv ψ = (E : ℂ) • (ψ : States m N))
    (h' : hamiltonian hv' ψ = (E' : ℂ) • (ψ : States m N)) : mult hv ψ - mult hv' ψ = ((E - E' : ℝ) : ℂ) • (ψ : States m N) := by
  have e1 : hamiltonian hv ψ = 𝓢.H₀ ψ + mult hv ψ := rfl
  have e2 : hamiltonian hv' ψ = 𝓢.H₀ ψ + mult hv' ψ := rfl
  have : mult hv ψ - mult hv' ψ = hamiltonian hv ψ - hamiltonian hv' ψ := by rw [e1, e2]; abel
  rw [this, h, h', ← sub_smul, Complex.ofReal_sub]

/-- A ground state for `v'` with the density of a ground state for `v` satisfies the Schrödinger equation for `v`. -/
theorem eigen_of_density {hv : Admissible 𝓢 v} {hv' : Admissible 𝓢 v'} {ψ ψ' : 𝓢.D} {E E' : ℝ} (h : IsGroundState hv ψ E) (h' : IsGroundState hv' ψ' E')
    (hρ : density (ψ : States m N) = density (ψ' : States m N)) : hamiltonian hv ψ' = (E : ℂ) • (ψ' : States m N) := by
  have h1 := h.energy
  have h2 := h'.energy
  have h3 := h.le ψ' h'.norm
  have h4 := h'.le ψ h.norm
  rw [energy_eq] at h3 h4
  rw [hρ] at h1 h4
  exact eigen_of_min hv h.le h'.norm (by rw [energy_eq]; linarith)

theorem second {N : ℕ} (𝓢 : Internal m N) (v : R → ℝ) (hv : Admissible 𝓢 v) (ψ : 𝓢.D) (E : ℝ) (h : IsGroundState hv ψ E) :
    (∀ φ : 𝓢.D, ‖(φ : States m N)‖ = 1 → E ≤ F 𝓢 (density (φ : States m N)) + ∫ r, v r ∂density (φ : States m N)) ∧
      F 𝓢 (density (ψ : States m N)) + ∫ r, v r ∂density (ψ : States m N) = E := by
  have hlow (φ : 𝓢.D) (e : ℝ) (he : e ∈ {e | ∃ χ : 𝓢.D, ‖(χ : States m N)‖ = 1 ∧ density (χ : States m N) = density (φ : States m N) ∧
      e = (⟪(χ : States m N), 𝓢.H₀ χ⟫).re}) : E - ∫ r, v r ∂density (φ : States m N) ≤ e := by
    obtain ⟨χ, h1, h2, rfl⟩ := he
    have h3 := h.le χ h1
    rw [energy_eq, h2] at h3; linarith
  have hge (φ : 𝓢.D) (hφ : ‖(φ : States m N)‖ = 1) : E ≤ F 𝓢 (density (φ : States m N)) + ∫ r, v r ∂density (φ : States m N) := by
    have : E - ∫ r, v r ∂density (φ : States m N) ≤ F 𝓢 (density (φ : States m N)) := le_csInf ⟨_, φ, hφ, rfl, rfl⟩ (hlow φ)
    linarith
  refine ⟨hge, le_antisymm ?_ (hge ψ h.norm)⟩
  have h1 : F 𝓢 (density (ψ : States m N)) ≤ (⟪(ψ : States m N), 𝓢.H₀ ψ⟫).re := csInf_le ⟨_, hlow ψ⟩ ⟨ψ, h.norm, rfl, rfl⟩
  have h2 := h.energy
  linarith

/-- Q1048589, **Hohenberg–Kohn theorems**. First theorem: let `ψ` and `ψ'` be ground states of systems of `N ≥ 1` particles with the same internal
Hamiltonian in the external potentials `v` and `v'`. If they have the same particle density, and `ψ'` vanishes almost nowhere, then `v` and `v'`
differ by a constant almost everywhere. Second theorem: there is a functional `F` of the density that does not depend on the external potential, such that
for every admissible potential `v` with a ground state the energy functional `F[ρ] + ∫ v ρ` is at least the ground state energy for the density `ρ` of
every state, with equality for the density of the ground state. -/
theorem hohenberg_kohn {n : ℕ} (𝓢 : Internal m (n + 1)) :
    (∀ (v v' : R → ℝ) (hv : Admissible 𝓢 v) (hv' : Admissible 𝓢 v') (ψ ψ' : 𝓢.D) (E E' : ℝ), IsGroundState hv ψ E → IsGroundState hv' ψ' E' →
      density (ψ : States m (n + 1)) = density (ψ' : States m (n + 1)) →
      (∀ᵐ x ∂(Measure.pi fun _ : Fin (n + 1) => m), (ψ' : States m (n + 1)) x ≠ 0) → ∃ c, ∀ᵐ r ∂m, v r = v' r + c) ∧
    (∀ (v : R → ℝ) (hv : Admissible 𝓢 v) (ψ : 𝓢.D) (E : ℝ), IsGroundState hv ψ E →
      (∀ φ : 𝓢.D, ‖(φ : States m (n + 1))‖ = 1 → E ≤ F 𝓢 (density (φ : States m (n + 1))) + ∫ r, v r ∂density (φ : States m (n + 1))) ∧
      F 𝓢 (density (ψ : States m (n + 1))) + ∫ r, v r ∂density (ψ : States m (n + 1)) = E) := by
  constructor
  · intro v v' hv hv' ψ ψ' E E' h h' hρ hne
    have h1 := eigen_of_density h h' hρ
    have h2 := mult_sub hv hv' h1 h'.eigen
    have h3 := ae_sum_eq hv hv' ψ' h2 hne
    obtain ⟨c, hc⟩ := const_of_sum (m := m) (n := n) (w := fun r => v r - v' r) (c := E - E') h3
    refine ⟨c, ?_⟩
    filter_upwards [hc] with r hr
    linarith
  · intro v hv ψ E h
    exact second 𝓢 v hv ψ E h

end Thousand.HohenbergKohn
