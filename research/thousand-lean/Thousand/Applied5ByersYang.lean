import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.Calculus.LineDeriv.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Tactic

/-! # The Byers–Yang theorem -/

namespace Thousand.ByersYang

open Finset Complex

/-- The space `ℝ³` with the coordinates `p 0, p 1, p 2`. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- The configurations of `N` particles. -/
abbrev Conf (N : ℕ) := Fin N → Space

variable {N : ℕ}

/-- The unit vector of the configuration space that moves the particle `i` in the direction `k`. -/
noncomputable def dir (i : Fin N) (k : Fin 3) : Conf N := Pi.single i (EuclideanSpace.single k 1)

/-- The gradient of the angle around the axis `p 0 = p 1 = 0`. Its circulation around the axis is `2 π`, and it has no curl outside of the axis. -/
noncomputable def angleField (p : Space) (k : Fin 3) : ℝ := ![-p 1, p 0, 0] k / (p 0 ^ 2 + p 1 ^ 2)

/-- The vector potential `A` together with the potential of a magnetic flux `Φ` that is concentrated on the axis. -/
noncomputable def withFlux (A : Space → Fin 3 → ℝ) (Φ : ℝ) (p : Space) (k : Fin 3) : ℝ := A p k + Φ / (2 * Real.pi) * angleField p k

/-- The component `k` of the kinetic momentum `-i ħ ∇ - q A` of the particle `i`. -/
noncomputable def momentum (ħ q : ℝ) (A : Space → Fin 3 → ℝ) (i : Fin N) (k : Fin 3) (ψ : Conf N → ℂ) (x : Conf N) : ℂ :=
  -I * ħ * fderiv ℝ ψ x (dir i k) - q * A (x i) k * ψ x

/-- The Hamilton operator of `N` particles with the charge `q` and the masses `m i` in the vector potential `A`, with an arbitrary potential energy `V` that also contains the interaction of the particles. -/
noncomputable def hamiltonian (ħ q : ℝ) (m : Fin N → ℝ) (V : Conf N → ℝ) (A : Space → Fin 3 → ℝ) (ψ : Conf N → ℂ) (x : Conf N) : ℂ :=
  ∑ i, ∑ k, 1 / (2 * (m i : ℂ)) * momentum ħ q A i k (momentum ħ q A i k ψ) x + V x * ψ x

/-- The configurations with all the particles in the body `U`. -/
def region (N : ℕ) (U : Set Space) : Set (Conf N) := {x | ∀ i, x i ∈ U}

/-- `ψ` solves the stationary Schrödinger equation with the energy `E` in the body `U`: it is a square integrable continuous function, twice continuously differentiable inside, and zero outside of the body. -/
structure IsSolution (ħ q : ℝ) (m : Fin N → ℝ) (V : Conf N → ℝ) (U : Set Space) (A : Space → Fin 3 → ℝ) (E : ℝ) (ψ : Conf N → ℂ) : Prop where
  continuous : Continuous ψ
  smooth : ContDiffOn ℝ 2 ψ (region N U)
  zero : ∀ x ∉ region N U, ψ x = 0
  integrable : MeasureTheory.MemLp ψ 2 MeasureTheory.volume
  eq : ∀ x ∈ region N U, hamiltonian ħ q m V A ψ x = E * ψ x

theorem isOpen_region {U : Set Space} (hU : IsOpen U) : IsOpen (region N U) := by
  simp only [region, Set.setOf_forall]
  exact isOpen_iInter_of_finite fun i => hU.preimage (continuous_apply i)

theorem momentum_congr {ħ q : ℝ} {A : Space → Fin 3 → ℝ} {i : Fin N} {k : Fin 3} {φ ψ : Conf N → ℂ} {x : Conf N} (h : φ =ᶠ[nhds x] ψ) : momentum ħ q A i k φ x = momentum ħ q A i k ψ x := by
  rw [momentum, momentum, h.fderiv_eq, h.eq_of_nhds]

/-- A gauge transformation `γ` with the gradient `i a γ` changes the vector potential by `(ħ / q) a`. -/
theorem IsSolution.gauge {ħ q : ℝ} (hq : q ≠ 0) {m : Fin N → ℝ} {V : Conf N → ℝ} {U : Set Space} (hU : IsOpen U) {A B a : Space → Fin 3 → ℝ} (hA : ∀ k, DifferentiableOn ℝ (fun p => A p k) U)
    {γ : Conf N → ℂ} (hγ : ContDiffOn ℝ 2 γ (region N U)) (hn : ∀ x, ‖γ x‖ = 1) (hd : ∀ x ∈ region N U, ∀ i k, fderiv ℝ γ x (dir i k) = I * a (x i) k * γ x)
    (hB : ∀ p k, B p k = A p k + ħ / q * a p k) {E : ℝ} {ψ : Conf N → ℂ} (h : IsSolution ħ q m V U A E ψ) : IsSolution ħ q m V U B E fun x => γ x * ψ x := by
  have hR := isOpen_region (N := N) hU
  have hq' : (q : ℂ) ≠ 0 := by exact_mod_cast hq
  -- the momentum operators are covariant
  have cov : ∀ i k, ∀ φ : Conf N → ℂ, ∀ x ∈ region N U, DifferentiableAt ℝ φ x → momentum ħ q B i k (fun x => γ x * φ x) x = γ x * momentum ħ q A i k φ x := by
    intro i k φ x hx hφ
    have hγx : DifferentiableAt ℝ γ x := (hγ.contDiffAt (hR.mem_nhds hx)).differentiableAt (by norm_num)
    have e : fderiv ℝ (fun x => γ x * φ x) x (dir i k) = γ x * fderiv ℝ φ x (dir i k) + φ x * (I * a (x i) k * γ x) := by
      rw [fderiv_fun_mul hγx hφ]
      change γ x * fderiv ℝ φ x (dir i k) + φ x * fderiv ℝ γ x (dir i k) = _
      rw [hd x hx]
    simp only [momentum]
    rw [e, hB]; push_cast
    field_simp
    linear_combination (-(ħ : ℂ) * φ x * γ x * a (x i) k) * I_sq
  have dif : ∀ i k, ∀ x ∈ region N U, DifferentiableAt ℝ (momentum ħ q A i k ψ) x := by
    intro i k x hx
    have h1 : ContDiffAt ℝ 2 ψ x := h.smooth.contDiffAt (hR.mem_nhds hx)
    have h2 : DifferentiableAt ℝ (fderiv ℝ ψ) x := (h1.fderiv_right (m := 1) (by norm_num)).differentiableAt (by norm_num)
    have h3 : DifferentiableAt ℝ (fun x : Conf N => A (x i) k) x := (((hA k).differentiableAt (hU.mem_nhds (hx i))).comp x (differentiableAt_apply i x) :)
    have h4 : DifferentiableAt ℝ (fun x : Conf N => ((A (x i) k : ℝ) : ℂ)) x := (Complex.ofRealCLM.differentiableAt.comp x h3 :)
    have h5 : DifferentiableAt ℝ (fun x => fderiv ℝ ψ x (dir i k)) x := h2.clm_apply (differentiableAt_const _)
    unfold momentum
    exact (h5.const_mul _).sub ((h4.const_mul _).mul (h1.differentiableAt (by norm_num)))
  have hcont : Continuous fun x => γ x * ψ x := by
    rw [continuous_iff_continuousAt]
    intro x
    by_cases hx : x ∈ region N U
    · exact (hγ.contDiffAt (hR.mem_nhds hx)).continuousAt.mul h.continuous.continuousAt
    · rw [ContinuousAt, h.zero x hx, mul_zero, tendsto_zero_iff_norm_tendsto_zero]
      have := (h.continuous.tendsto x).norm
      rw [h.zero x hx, norm_zero] at this
      refine this.congr fun y => ?_
      rw [norm_mul, hn, one_mul]
  refine ⟨hcont, hγ.mul h.smooth, fun x hx => by rw [h.zero x hx, mul_zero], ?_, fun x hx => ?_⟩
  · refine h.integrable.of_le hcont.aestronglyMeasurable (Filter.Eventually.of_forall fun x => ?_)
    rw [norm_mul, hn, one_mul]
  · have two : ∀ i k, momentum ħ q B i k (momentum ħ q B i k fun x => γ x * ψ x) x = γ x * momentum ħ q A i k (momentum ħ q A i k ψ) x := by
      intro i k
      rw [← cov i k _ x hx (dif i k x hx)]
      have ev : momentum ħ q B i k (fun x => γ x * ψ x) =ᶠ[nhds x] fun x => γ x * momentum ħ q A i k ψ x := by
        filter_upwards [hR.mem_nhds hx] with y hy
        exact cov i k ψ y hy ((h.smooth.contDiffAt (hR.mem_nhds hy)).differentiableAt (by norm_num))
      exact momentum_congr ev
    have h3 := h.eq x hx
    simp only [hamiltonian] at h3 ⊢
    simp_rw [two]
    rw [mul_left_comm (E : ℂ), ← h3, mul_add, mul_sum]
    congr 1
    · refine sum_congr rfl fun i _ => ?_
      rw [mul_sum]; exact sum_congr rfl fun k _ => by ring
    · ring

/-- The point of the plane orthogonal to the axis as a complex number. -/
noncomputable def planar (p : Space) : ℂ := ⟨p 0, p 1⟩

/-- `exp (i θ)` for the angle `θ` around the axis. -/
noncomputable def phase (p : Space) : ℂ := exp (arg (planar p) * I)

theorem phase_eq {p : Space} (h : planar p ≠ 0) : phase p = planar p * ((Real.sqrt (p 0 ^ 2 + p 1 ^ 2))⁻¹ : ℝ) := by
  have h1 := norm_mul_exp_arg_mul_I (planar p)
  have h2 : ‖planar p‖ = Real.sqrt (p 0 ^ 2 + p 1 ^ 2) := by rw [Complex.norm_def, normSq_apply]; simp only [planar]; congr 1; ring
  have h3 : (‖planar p‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.2 h
  rw [← h2, phase, ofReal_inv, eq_mul_inv_iff_mul_eq₀ h3, mul_comm]; exact h1

theorem planar_ne {p : Space} : planar p ≠ 0 ↔ 0 < p 0 ^ 2 + p 1 ^ 2 := by
  rw [Ne, Complex.ext_iff]
  simp only [planar, zero_re, zero_im]
  constructor
  · intro h
    by_contra h'
    exact h ⟨by nlinarith [sq_nonneg (p 0), sq_nonneg (p 1)], by nlinarith [sq_nonneg (p 0), sq_nonneg (p 1)]⟩
  · rintro h ⟨a, b⟩; rw [a, b] at h; simp at h

theorem contDiff_coord (k : Fin 3) : ContDiff ℝ 2 fun p : Space => p k := (EuclideanSpace.proj (𝕜 := ℝ) k).contDiff

theorem contDiff_planar : ContDiff ℝ 2 planar := by
  have : planar = fun p => ((p 0 : ℝ) : ℂ) + ((p 1 : ℝ) : ℂ) * I := by funext p; exact (Complex.mk_eq_add_mul_I _ _)
  rw [this]
  exact (Complex.ofRealCLM.contDiff.comp (contDiff_coord 0)).add ((Complex.ofRealCLM.contDiff.comp (contDiff_coord 1)).mul contDiff_const)

theorem phase_contDiffAt {p : Space} (h : planar p ≠ 0) : ContDiffAt ℝ 2 phase p := by
  have hs := planar_ne.1 h
  have h1 : ContDiffAt ℝ 2 (fun p : Space => planar p * (((Real.sqrt (p 0 ^ 2 + p 1 ^ 2))⁻¹ : ℝ) : ℂ)) p := by
    refine contDiff_planar.contDiffAt.mul (Complex.ofRealCLM.contDiff.contDiffAt.comp p ?_)
    have h2 : ContDiffAt ℝ 2 (fun p : Space => p 0 ^ 2 + p 1 ^ 2) p := (((contDiff_coord 0).pow 2).add ((contDiff_coord 1).pow 2)).contDiffAt
    exact (h2.sqrt hs.ne').inv (Real.sqrt_pos.2 hs).ne'
  refine h1.congr_of_eventuallyEq ?_
  filter_upwards [(isOpen_ne.preimage contDiff_planar.continuous).mem_nhds h] with y hy
  exact phase_eq hy

theorem phase_deriv {p : Space} (h : planar p ≠ 0) (k : Fin 3) : HasDerivAt (fun t : ℝ => phase (p + t • EuclideanSpace.single k 1)) (I * angleField p k * phase p) 0 := by
  have hs := planar_ne.1 h
  have hD : DifferentiableAt ℝ phase p := (phase_contDiffAt h).differentiableAt (by norm_num)
  obtain ⟨u, hu⟩ : ∃ u : Fin 3 → ℝ, ∀ j, u j = if j = k then 1 else 0 := ⟨_, fun _ => rfl⟩
  have co : ∀ (t : ℝ) j, (p + t • EuclideanSpace.single k (1 : ℝ)) j = p j + t * u j := fun t j => by simp [hu, Pi.single_apply]
  have hcd : ∀ j, HasDerivAt (fun t : ℝ => p j + t * u j) (u j) 0 := fun j => by simpa using ((hasDerivAt_id (0 : ℝ)).mul_const (u j)).const_add (p j)
  have hz : HasDerivAt (fun t : ℝ => planar (p + t • EuclideanSpace.single k 1)) (u 0 + u 1 * I) 0 := by
    have : (fun t : ℝ => planar (p + t • EuclideanSpace.single k 1)) = fun t : ℝ => ((p 0 + t * u 0 : ℝ) : ℂ) + ((p 1 + t * u 1 : ℝ) : ℂ) * I := by
      funext t; rw [planar, co, co]; exact Complex.mk_eq_add_mul_I _ _
    rw [this]; exact (hcd 0).ofReal_comp.add ((hcd 1).ofReal_comp.mul_const I)
  have hr : HasDerivAt (fun t : ℝ => (Real.sqrt ((p 0 + t * u 0) ^ 2 + (p 1 + t * u 1) ^ 2))⁻¹) (-(p 0 * u 0 + p 1 * u 1) / ((p 0 ^ 2 + p 1 ^ 2) * Real.sqrt (p 0 ^ 2 + p 1 ^ 2))) 0 := by
    have h1 := (((hcd 0).pow 2).add ((hcd 1).pow 2)).sqrt (by simpa using hs.ne')
    have h2 := h1.inv (by simpa using (Real.sqrt_pos.2 hs).ne')
    convert h2 using 1
    have h3 := Real.sq_sqrt hs.le
    have h4 := (Real.sqrt_pos.2 hs).ne'
    simp only [Pi.add_apply, Pi.pow_apply, zero_mul, add_zero]
    rw [h3]; push_cast; field_simp
  have hm := hz.mul hr.ofReal_comp
  have ev : (fun t : ℝ => phase (p + t • EuclideanSpace.single k 1)) =ᶠ[nhds 0] (fun t : ℝ => planar (p + t • EuclideanSpace.single k 1)) * fun t : ℝ => (((Real.sqrt ((p 0 + t * u 0) ^ 2 + (p 1 + t * u 1) ^ 2))⁻¹ : ℝ) : ℂ) := by
    have hc : ContinuousAt (fun t : ℝ => planar (p + t • EuclideanSpace.single k 1)) 0 := hz.continuousAt
    filter_upwards [hc.eventually_ne (by simpa using h)] with t ht
    rw [phase_eq ht, co, co]; rfl
  refine (hm.congr_of_eventuallyEq ev).congr_deriv ?_
  have h4 : ((Real.sqrt (p 0 ^ 2 + p 1 ^ 2) : ℝ) : ℂ) ≠ 0 := by exact_mod_cast (Real.sqrt_pos.2 hs).ne'
  have h5 : ((p 0 : ℂ) ^ 2 + (p 1 : ℂ) ^ 2) ≠ 0 := by exact_mod_cast hs.ne'
  have h6 : planar p = p 0 + p 1 * I := Complex.mk_eq_add_mul_I _ _
  have h7 : angleField p k = (-p 1 * u 0 + p 0 * u 1) / (p 0 ^ 2 + p 1 ^ 2) := by
    rw [angleField, hu, hu]; congr 1; fin_cases k <;> simp
  simp only [zero_smul, add_zero, zero_mul]
  rw [phase_eq h, h6, h7]
  push_cast
  field_simp
  linear_combination ((p 1 : ℂ) * u 0 * p 1 - p 0 * p 1 * u 1) * I_sq

/-- The gauge factor `∏ exp (i θ j)` of a configuration, where `θ j` is the angle of the particle `j`. -/
noncomputable def factor (x : Conf N) : ℂ := ∏ j, phase (x j)

theorem norm_factor (x : Conf N) : ‖factor x‖ = 1 := by
  rw [factor, norm_prod]; exact prod_eq_one fun j _ => norm_exp_ofReal_mul_I _

theorem dir_self (x : Conf N) (t : ℝ) (i : Fin N) (k : Fin 3) : (x + t • dir i k) i = x i + t • EuclideanSpace.single k 1 := by
  rw [Pi.add_apply, Pi.smul_apply, dir, Pi.single_eq_same]

theorem dir_ne (x : Conf N) (t : ℝ) {i j : Fin N} (h : j ≠ i) (k : Fin 3) : (x + t • dir i k) j = x j := by
  rw [Pi.add_apply, Pi.smul_apply, dir, Pi.single_eq_of_ne h, smul_zero, add_zero]

theorem factor_contDiffAt {x : Conf N} (h : ∀ j, planar (x j) ≠ 0) : ContDiffAt ℝ 2 (factor (N := N)) x := by
  unfold factor
  exact contDiffAt_prod fun j _ => ContDiffAt.comp (g := phase) (f := fun x : Conf N => x j) x (phase_contDiffAt (h j)) (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin N => Space) j).contDiff.contDiffAt

theorem factor_deriv {x : Conf N} (h : ∀ j, planar (x j) ≠ 0) (i : Fin N) (k : Fin 3) : fderiv ℝ (factor (N := N)) x (dir i k) = I * angleField (x i) k * factor x := by
  have h1 : DifferentiableAt ℝ (factor (N := N)) x := (factor_contDiffAt h).differentiableAt (by norm_num)
  have h2 := (phase_deriv (h i) k).mul_const (∏ j ∈ univ.erase i, phase (x j))
  have h3 : (fun t : ℝ => phase (x i + t • EuclideanSpace.single k 1) * ∏ j ∈ univ.erase i, phase (x j)) = fun t : ℝ => factor (x + t • dir i k) := by
    funext t
    have e1 : factor (x + t • dir i k) = phase ((x + t • dir i k) i) * ∏ j ∈ univ.erase i, phase ((x + t • dir i k) j) := (mul_prod_erase univ (fun j => phase ((x + t • dir i k) j)) (mem_univ i)).symm
    have e2 : ∏ j ∈ univ.erase i, phase ((x + t • dir i k) j) = ∏ j ∈ univ.erase i, phase (x j) := prod_congr rfl fun j hj => by rw [dir_ne x t (mem_erase.1 hj).1]
    rw [e1, e2, dir_self]
  have h5 : factor x = phase (x i) * ∏ j ∈ univ.erase i, phase (x j) := (mul_prod_erase univ (fun j => phase (x j)) (mem_univ i)).symm
  rw [h3] at h2
  have h4 : HasLineDerivAt ℝ factor _ x (dir i k) := h2
  rw [← h1.lineDeriv_eq_fderiv, h4.lineDeriv, h5, mul_assoc]

/-- Q18205730, **Byers–Yang theorem**: let a body `U` (an open set in space) not meet the axis `p 0 = p 1 = 0`, so that a magnetic flux `Φ` can go through its opening along the axis, and consider `N` interacting particles with the charge `q` in `U`, with an arbitrary potential energy `V` and an
arbitrary further vector potential `A`. Then the physics is periodic in `Φ` with the period `h / q`, the flux quantum, `h = 2 π ħ`: there is a linear bijection `T` of the wave functions that keeps the probability density `|ψ|²` and the symmetry under permutations of the particles and that takes the
solutions of the Schrödinger equation with the energy `E` and the flux `Φ` to the solutions with the same energy and the flux `Φ + h / q`. So the energy levels and their multiplicities, and with them the thermodynamic quantities, are the same. -/
theorem byers_yang {ħ q : ℝ} (hq : q ≠ 0) (m : Fin N → ℝ) (V : Conf N → ℝ) {U : Set Space} (hU : IsOpen U) (haxis : ∀ p ∈ U, p 0 ≠ 0 ∨ p 1 ≠ 0) {A : Space → Fin 3 → ℝ}
    (hA : ∀ k, DifferentiableOn ℝ (fun p => A p k) U) (Φ : ℝ) :
    ∃ T : (Conf N → ℂ) ≃ₗ[ℂ] (Conf N → ℂ), (∀ ψ x, ‖T ψ x‖ = ‖ψ x‖) ∧ (∀ (σ : Equiv.Perm (Fin N)) ψ, T (fun x => ψ (x ∘ σ)) = fun x => T ψ (x ∘ σ)) ∧
      ∀ E ψ, IsSolution ħ q m V U (withFlux A Φ) E ψ ↔ IsSolution ħ q m V U (withFlux A (Φ + 2 * Real.pi * ħ / q)) E (T ψ) := by
  have hne : ∀ p ∈ U, planar p ≠ 0 := fun p hp h => by
    have := Complex.ext_iff.1 h; simp only [planar, zero_re, zero_im] at this
    rcases haxis p hp with h1 | h1; exacts [h1 this.1, h1 this.2]
  have hc : ContDiffOn ℝ 2 (factor (N := N)) (region N U) := fun x hx => (factor_contDiffAt fun j => hne _ (hx j)).contDiffWithinAt
  have hd : ∀ x ∈ region N U, ∀ i k, fderiv ℝ (factor (N := N)) x (dir i k) = I * angleField (x i) k * factor x := fun x hx => factor_deriv fun j => hne _ (hx j)
  have hinv : ∀ x : Conf N, (starRingEnd ℂ) (factor x) * factor x = 1 := fun x => by
    rw [mul_comm, Complex.mul_conj, normSq_eq_norm_sq, norm_factor]; norm_num
  have hang : ∀ k, DifferentiableOn ℝ (fun p => angleField p k) U := by
    intro k p hp
    refine DifferentiableAt.differentiableWithinAt ?_
    have c : ∀ j, DifferentiableAt ℝ (fun p : Space => p j) p := fun j => (contDiff_coord j).contDiffAt.differentiableAt (by norm_num)
    unfold angleField
    have c2 : DifferentiableAt ℝ (fun p : Space => p 0 ^ 2 + p 1 ^ 2) p := ((c 0).pow 2).add ((c 1).pow 2)
    have c3 : DifferentiableAt ℝ (fun p : Space => (p 0 ^ 2 + p 1 ^ 2)⁻¹) p := c2.inv (planar_ne.1 (hne p hp)).ne'
    simp_rw [div_eq_mul_inv]
    refine DifferentiableAt.mul ?_ c3
    fin_cases k
    · exact (c 1).neg
    · exact c 0
    · exact differentiableAt_const _
  have hF : ∀ Φ k, DifferentiableOn ℝ (fun p => withFlux A Φ p k) U := fun Φ k => (hA k).add ((hang k).const_mul _)
  let T : (Conf N → ℂ) ≃ₗ[ℂ] (Conf N → ℂ) :=
    { toFun := fun ψ x => factor x * ψ x
      invFun := fun ψ x => (starRingEnd ℂ) (factor x) * ψ x
      map_add' := fun ψ φ => by funext x; simp only [Pi.add_apply]; ring
      map_smul' := fun c ψ => by funext x; simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring
      left_inv := fun ψ => by funext x; beta_reduce; rw [← mul_assoc, hinv, one_mul]
      right_inv := fun ψ => by funext x; beta_reduce; rw [← mul_assoc, mul_comm (factor x), hinv, one_mul] }
  refine ⟨T, fun ψ x => ?_, fun σ ψ => ?_, fun E ψ => ⟨fun h => ?_, fun h => ?_⟩⟩
  · change ‖factor x * ψ x‖ = _; rw [norm_mul, norm_factor, one_mul]
  · funext x
    change factor x * _ = factor (x ∘ σ) * _
    congr 1
    exact (Equiv.prod_comp σ fun j => phase (x j)).symm
  · refine h.gauge hq hU (a := angleField) (hF Φ) hc norm_factor hd fun p k => ?_
    simp only [withFlux]; field_simp; ring
  · have := h.gauge hq hU (a := fun p k => -angleField p k) (B := withFlux A Φ) (γ := fun x => (starRingEnd ℂ) (factor x)) (hF _)
      (Complex.conjCLE.contDiff.comp_contDiffOn hc) (fun x => by rw [RCLike.norm_conj, norm_factor]) (fun x hx i k => ?_) (fun p k => ?_)
    · have e : (fun x => (starRingEnd ℂ) (factor x) * T ψ x) = ψ := T.left_inv ψ
      rwa [e] at this
    · have h1 : DifferentiableAt ℝ (factor (N := N)) x := (hc.contDiffAt ((isOpen_region hU).mem_nhds hx)).differentiableAt (by norm_num)
      have h2 := (Complex.conjCLE.toContinuousLinearMap.hasFDerivAt.comp x h1.hasFDerivAt).fderiv
      change fderiv ℝ (Complex.conjCLE ∘ factor) x (dir i k) = _
      refine (congrArg (fun L => L (dir i k)) h2).trans ?_
      change (starRingEnd ℂ) (fderiv ℝ factor x (dir i k)) = _
      rw [hd x hx]; simp
    · simp only [withFlux]; field_simp; ring

end Thousand.ByersYang
