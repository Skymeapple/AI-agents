import Mathlib.MeasureTheory.Constructions.HaarToSphere
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.Complex.Exponential

/-!
# The optical theorem

Scattering of a particle with wave number `k` in three dimensions. The amplitude for the scattering from the direction `m` into the direction `n` is
`f n m`. The scattering operator acts on functions on the unit sphere by `S φ (n) = φ n + (i k / 2 π) ∫ f n m φ m dm`, and the conservation of probability means
that it preserves the norm of `L²`.
-/

set_option autoImplicit false

open MeasureTheory Set Metric Complex Filter Topology
open scoped ComplexConjugate

namespace Thousand.Optical

section General

variable {Y : Type*} [MetricSpace Y] [CompactSpace Y] [MeasurableSpace Y] [BorelSpace Y] (σ : Measure Y) [IsFiniteMeasure σ]

theorem cont_integrable {E : Type*} [NormedAddCommGroup E] {g : Y → E} (hg : Continuous g) : Integrable g σ :=
  hg.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace g)

variable [σ.IsOpenPosMeasure]

/-- There are non-negative continuous functions with integral one and with support in small balls. -/
theorem exists_bump (y : Y) {r : ℝ} (hr : 0 < r) : ∃ φ : Y → ℝ, Continuous φ ∧ (∀ x, 0 ≤ φ x) ∧ (∀ x, r ≤ dist x y → φ x = 0) ∧ ∫ x, φ x ∂σ = 1 := by
  let ψ : Y → ℝ := fun x => max 0 (r - dist x y)
  have hψ : Continuous ψ := by fun_prop
  have h1 : 0 < ∫ x, ψ x ∂σ := by
    refine hψ.integral_pos_of_hasCompactSupport_nonneg_nonzero (HasCompactSupport.of_compactSpace _) (fun x => le_max_left _ _) (x := y) ?_
    simp [ψ, hr.le, hr.ne']
  refine ⟨fun x => ψ x / ∫ x, ψ x ∂σ, by fun_prop, fun x => div_nonneg (le_max_left _ _) h1.le, fun x hx => ?_, ?_⟩
  · simp [ψ, hx]
  · rw [integral_div, div_self h1.ne']

/-- If `φ ↦ φ + c ∫ f (n, m) φ m dm` preserves the norm of `L²`, then `2 Re (c f (y, y)) + |c|² ∫ |f (n, y)|² dn = 0`. -/
theorem unitarity (c : ℂ) {f : Y → Y → ℂ} (hf : Continuous fun p : Y × Y => f p.1 p.2)
    (hS : ∀ φ : Y → ℂ, Continuous φ → ∫ n, ‖φ n + c * ∫ m, f n m * φ m ∂σ‖ ^ 2 ∂σ = ∫ n, ‖φ n‖ ^ 2 ∂σ) (y : Y) :
    2 * (c * f y y).re + ‖c‖ ^ 2 * ∫ n, ‖f n y‖ ^ 2 ∂σ = 0 := by
  obtain ⟨B, hB⟩ : ∃ B, ∀ p : Y × Y, ‖f p.1 p.2‖ ≤ B := by
    obtain ⟨B, hB⟩ := isCompact_univ.exists_bound_of_continuousOn hf.continuousOn
    exact ⟨B, fun p => hB p trivial⟩
  have hB0 : 0 ≤ B := (norm_nonneg _).trans (hB (y, y))
  have hfy : Continuous fun n => f n y := hf.comp (by fun_prop : Continuous fun n : Y => (n, y))
  set L := 2 * (c * f y y).re + ‖c‖ ^ 2 * ∫ n, ‖f n y‖ ^ 2 ∂σ
  set V := σ.real univ
  -- the error is small
  have key : ∀ ε : ℝ, 0 < ε → ε ≤ 1 → |L| ≤ (4 * ‖c‖ + ‖c‖ ^ 2 * ((2 * B + 1) * V)) * ε := by
    intro ε hε hε1
    obtain ⟨δ, hδ, hfδ⟩ := Metric.uniformContinuous_iff.1 (CompactSpace.uniformContinuous_of_continuous hf) ε hε
    obtain ⟨φ, hφ, hφ0, hφs, hφ1⟩ := exists_bump σ y hδ
    let g : Y → ℂ := fun n => ∫ m, f n m * φ m ∂σ
    have hg : Continuous g := by
      refine continuous_of_dominated (bound := fun m => B * φ m) (fun n => ?_) (fun n => .of_forall fun m => ?_) ((cont_integrable σ hφ).const_mul B)
        (.of_forall fun m => ?_)
      · exact ((hf.comp (by fun_prop : Continuous fun m : Y => (n, m))).mul (continuous_ofReal.comp hφ)).aestronglyMeasurable
      · rw [norm_mul, norm_real, Real.norm_of_nonneg (hφ0 m)]
        exact mul_le_mul_of_nonneg_right (hB (n, m)) (hφ0 m)
      · exact (hf.comp (by fun_prop : Continuous fun n : Y => (n, m))).mul continuous_const
    have hφc : ∫ x, (φ x : ℂ) ∂σ = 1 := (integral_ofReal (𝕜 := ℂ)).trans (by rw [hφ1]; simp)
    have hgn (n : Y) : ‖g n - f n y‖ ≤ ε := by
      have e : g n - f n y = ∫ m, (f n m - f n y) * φ m ∂σ := by
        have i1 : Integrable (fun m => f n m * (φ m : ℂ)) σ :=
          cont_integrable σ ((hf.comp (by fun_prop : Continuous fun m : Y => (n, m))).mul (continuous_ofReal.comp hφ))
        have i2 : Integrable (fun m => f n y * (φ m : ℂ)) σ := cont_integrable σ (continuous_const.mul (continuous_ofReal.comp hφ))
        have : ∫ m, (f n m - f n y) * φ m ∂σ = ∫ m, (f n m * φ m - f n y * φ m) ∂σ := by simp only [sub_mul]
        rw [this, integral_sub i1 i2, integral_const_mul, hφc, mul_one]
      rw [e]
      have h2 : ∫ m, ε * φ m ∂σ = ε := by rw [integral_const_mul, hφ1, mul_one]
      rw [← h2]
      refine norm_integral_le_of_norm_le ((cont_integrable σ hφ).const_mul ε) (.of_forall fun m => ?_)
      rw [norm_mul, norm_real, Real.norm_of_nonneg (hφ0 m)]
      by_cases hm : dist m y < δ
      · refine mul_le_mul_of_nonneg_right ?_ (hφ0 m)
        have := hfδ (a := (n, m)) (b := (n, y)) (by rw [Prod.dist_eq]; simpa [hδ] using hm)
        rw [dist_eq_norm] at this; exact this.le
      · rw [hφs m (not_lt.1 hm)]; simp
    -- expansion of the square
    have h1 := hS (fun n => (φ n : ℂ)) (continuous_ofReal.comp hφ)
    have h2 (n : Y) : ‖(φ n : ℂ) + c * g n‖ ^ 2 = ‖(φ n : ℂ)‖ ^ 2 + (φ n * (2 * (c * g n).re) + ‖c‖ ^ 2 * ‖g n‖ ^ 2) := by
      rw [← normSq_eq_norm_sq, normSq_add, normSq_eq_norm_sq, normSq_eq_norm_sq, norm_mul, mul_pow]
      have : ((φ n : ℂ) * conj (c * g n)).re = φ n * (c * g n).re := by rw [re_ofReal_mul, conj_re]
      rw [this]; ring
    have c1 : Continuous fun n => φ n * (2 * (c * g n).re) := hφ.mul (continuous_const.mul (continuous_re.comp (continuous_const.mul hg)))
    have c2 : Continuous fun n => ‖c‖ ^ 2 * ‖g n‖ ^ 2 := by fun_prop
    have c12 : Continuous fun n => φ n * (2 * (c * g n).re) + ‖c‖ ^ 2 * ‖g n‖ ^ 2 := c1.add c2
    have c3 : Continuous fun n => ‖(φ n : ℂ)‖ ^ 2 := (continuous_ofReal.comp hφ).norm.pow 2
    have h3 : ∫ n, φ n * (2 * (c * g n).re) ∂σ + ‖c‖ ^ 2 * ∫ n, ‖g n‖ ^ 2 ∂σ = 0 := by
      have h4 : ∫ n, ‖(φ n : ℂ) + c * g n‖ ^ 2 ∂σ = ∫ n, ‖(φ n : ℂ)‖ ^ 2 ∂σ := h1
      simp only [h2] at h4
      rw [integral_add (cont_integrable σ c3) (cont_integrable σ c12), integral_add (cont_integrable σ c1) (cont_integrable σ c2),
        integral_const_mul] at h4
      linarith
    -- the first term
    have h5 : |2 * (c * f y y).re - ∫ n, φ n * (2 * (c * g n).re) ∂σ| ≤ 4 * ‖c‖ * ε := by
      have e : 2 * (c * f y y).re - ∫ n, φ n * (2 * (c * g n).re) ∂σ = ∫ n, φ n * (2 * (c * (f y y - g n)).re) ∂σ := by
        have i1 : Integrable (fun n => φ n * (2 * (c * f y y).re)) σ := (cont_integrable σ hφ).mul_const _
        have : ∫ n, φ n * (2 * (c * (f y y - g n)).re) ∂σ = ∫ n, (φ n * (2 * (c * f y y).re) - φ n * (2 * (c * g n).re)) ∂σ := by
          refine integral_congr_ae (.of_forall fun n => ?_)
          simp only [mul_sub, sub_re]
        rw [this, integral_sub i1 (cont_integrable σ c1), integral_mul_const, hφ1, one_mul]
      rw [e]
      have h6 : ∫ m, (4 * ‖c‖ * ε) * φ m ∂σ = 4 * ‖c‖ * ε := by rw [integral_const_mul, hφ1, mul_one]
      rw [← h6, ← Real.norm_eq_abs]
      refine norm_integral_le_of_norm_le ((cont_integrable σ hφ).const_mul _) (.of_forall fun n => ?_)
      rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (hφ0 n), mul_comm]
      by_cases hn : dist n y < δ
      · refine mul_le_mul_of_nonneg_right ?_ (hφ0 n)
        have a1 : ‖f n y - f y y‖ ≤ ε := by
          have := hfδ (a := (n, y)) (b := (y, y)) (by rw [Prod.dist_eq]; simpa [hδ] using hn)
          rw [dist_eq_norm] at this; exact this.le
        have a2 : ‖f y y - g n‖ ≤ 2 * ε := by
          have : f y y - g n = -(f n y - f y y) - (g n - f n y) := by ring
          rw [this]
          refine (norm_sub_le _ _).trans ?_
          rw [norm_neg]; linarith [hgn n]
        rw [abs_mul, abs_two]
        have a3 := (abs_re_le_norm (c * (f y y - g n))).trans_eq (norm_mul _ _)
        have a4 := mul_le_mul_of_nonneg_left a2 (norm_nonneg c)
        linarith
      · rw [hφs n (not_lt.1 hn)]; simp
    -- the second term
    have h7 : |∫ n, ‖f n y‖ ^ 2 ∂σ - ∫ n, ‖g n‖ ^ 2 ∂σ| ≤ (2 * B + 1) * V * ε := by
      have d1 : Continuous fun n => ‖f n y‖ ^ 2 := hfy.norm.pow 2
      have d2 : Continuous fun n => ‖g n‖ ^ 2 := hg.norm.pow 2
      rw [← integral_sub (cont_integrable σ d1) (cont_integrable σ d2), ← Real.norm_eq_abs]
      have := norm_integral_le_of_norm_le_const (μ := σ) (f := fun n => ‖f n y‖ ^ 2 - ‖g n‖ ^ 2) (C := (2 * B + 1) * ε) (.of_forall fun n => by
        have b1 : |‖f n y‖ - ‖g n‖| ≤ ε := by
          refine (abs_norm_sub_norm_le _ _).trans ?_
          rw [norm_sub_rev]; exact hgn n
        have b2 : ‖f n y‖ ≤ B := hB (n, y)
        have b3 : ‖f n y‖ + ‖g n‖ ≤ 2 * B + 1 := by have := abs_le.1 b1; linarith
        have b4 : ‖f n y‖ ^ 2 - ‖g n‖ ^ 2 = (‖f n y‖ + ‖g n‖) * (‖f n y‖ - ‖g n‖) := by ring
        rw [b4, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by positivity : 0 ≤ ‖f n y‖ + ‖g n‖)]
        exact mul_le_mul b3 b1 (abs_nonneg _) (by positivity))
      refine this.trans_eq ?_
      ring
    have h8 : L = (2 * (c * f y y).re - ∫ n, φ n * (2 * (c * g n).re) ∂σ) + ‖c‖ ^ 2 * (∫ n, ‖f n y‖ ^ 2 ∂σ - ∫ n, ‖g n‖ ^ 2 ∂σ) := by
      simp only [L]; linarith
    rw [h8]
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_of_nonneg (by positivity : 0 ≤ ‖c‖ ^ 2)]
    have := mul_le_mul_of_nonneg_left h7 (by positivity : 0 ≤ ‖c‖ ^ 2)
    linarith
  by_contra hL
  have hL' : 0 < |L| := abs_pos.2 hL
  set K := 4 * ‖c‖ + ‖c‖ ^ 2 * ((2 * B + 1) * V)
  have hK : 0 ≤ K := by have : 0 ≤ V := measureReal_nonneg; positivity
  have h1 := key (min 1 (|L| / (2 * (K + 1)))) (lt_min one_pos (by positivity)) (min_le_left _ _)
  have h2 : K * min 1 (|L| / (2 * (K + 1))) ≤ |L| / 2 := by
    calc K * min 1 (|L| / (2 * (K + 1))) ≤ (K + 1) * (|L| / (2 * (K + 1))) :=
          mul_le_mul (by linarith) (min_le_right _ _) (le_min zero_le_one (by positivity)) (by linarith)
      _ = |L| / 2 := by field_simp
  linarith

end General

/-- The unit sphere of `ℝ³`, the space of directions. -/
noncomputable abbrev Directions := sphere (0 : EuclideanSpace ℝ (Fin 3)) 1

/-- The surface measure of the unit sphere. -/
noncomputable def dΩ : Measure Directions := (volume : Measure (EuclideanSpace ℝ (Fin 3))).toSphere

noncomputable instance : IsFiniteMeasure dΩ := by unfold dΩ; infer_instance
noncomputable instance : dΩ.IsOpenPosMeasure := by unfold dΩ; infer_instance

theorem area : dΩ.real univ = 4 * Real.pi := by
  rw [dΩ, Measure.toSphere_real_apply_univ]
  simp only [finrank_euclideanSpace, Fintype.card_fin, Measure.real, EuclideanSpace.volume_ball_fin_three]
  rw [ENNReal.toReal_mul]
  simp [ENNReal.toReal_ofReal (by positivity : 0 ≤ Real.pi * 4 / 3)]
  ring

/-- The scattering operator with wave number `k` and amplitude `f`. -/
noncomputable def scatter (k : ℝ) (f : Directions → Directions → ℂ) (φ : Directions → ℂ) (n : Directions) : ℂ :=
  φ n + I * k / (2 * Real.pi) * ∫ m, f n m * φ m ∂dΩ

/-- The scattering conserves probability: the scattering operator preserves the norm of `L²`. -/
def Conserves (k : ℝ) (f : Directions → Directions → ℂ) : Prop :=
  ∀ φ : Directions → ℂ, Continuous φ → ∫ n, ‖scatter k f φ n‖ ^ 2 ∂dΩ = ∫ n, ‖φ n‖ ^ 2 ∂dΩ

/-- The total cross section for a particle that comes from the direction `m`: the integral of the differential cross section `|f n m|²`. -/
noncomputable def totalCrossSection (f : Directions → Directions → ℂ) (m : Directions) : ℝ := ∫ n, ‖f n m‖ ^ 2 ∂dΩ

/-- Q1136262, **optical theorem**: if the scattering amplitude `f` is continuous and the scattering conserves probability, then the total cross section is
`σ = (4 π / k) Im f(m, m)`, where `f(m, m)` is the amplitude of the scattering in the forward direction. -/
theorem optical {k : ℝ} (hk : 0 < k) {f : Directions → Directions → ℂ} (hf : Continuous fun p : Directions × Directions => f p.1 p.2)
    (hS : Conserves k f) (m : Directions) : totalCrossSection f m = 4 * Real.pi / k * (f m m).im := by
  have h := unitarity dΩ (I * k / (2 * Real.pi)) hf hS m
  have e1 : I * k / (2 * Real.pi) = ((k / (2 * Real.pi) : ℝ) : ℂ) * I := by push_cast; ring
  have hp := Real.pi_pos
  have h0 : 0 < k / (2 * Real.pi) := by positivity
  rw [e1, norm_mul, norm_I, mul_one, norm_real, Real.norm_of_nonneg h0.le, mul_assoc, re_ofReal_mul, I_mul_re] at h
  have h2 : k / (2 * Real.pi) * (k / (2 * Real.pi) * totalCrossSection f m - 2 * (f m m).im) = 0 := by rw [totalCrossSection]; linarith
  have h3 := (mul_eq_zero.1 h2).resolve_left h0.ne'
  have h4 : k / (2 * Real.pi) * totalCrossSection f m = 2 * (f m m).im := by linarith
  field_simp at h4 ⊢
  linarith

/-- An example in which the conditions are satisfied: scattering of the `s`-wave with the phase shift `δ`, for which the amplitude is
`(exp (2 i δ) - 1) / (2 i k)`. -/
theorem conserves_sWave {k : ℝ} (hk : 0 < k) (δ : ℝ) : Conserves k fun _ _ => (exp (2 * δ * I) - 1) / (2 * I * k) := by
  intro φ hφ
  set u := exp (2 * δ * I)
  have hu : normSq u = 1 := by
    have : u = exp (((2 * δ : ℝ) : ℂ) * I) := by simp only [u]; push_cast; rfl
    rw [normSq_eq_norm_sq, this, norm_exp_ofReal_mul_I]; norm_num
  set Φ := ∫ m, φ m ∂dΩ
  have hp : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_pos.ne'
  have hk' : (k : ℂ) ≠ 0 := by exact_mod_cast hk.ne'
  set w := (u - 1) / (4 * Real.pi) * Φ
  have h1 (n : Directions) : scatter k (fun _ _ => (u - 1) / (2 * I * k)) φ n = φ n + w := by
    have hI := I_ne_zero
    simp only [scatter, integral_const_mul, w, Φ]
    congr 1
    field_simp
    ring
  have i1 : Integrable φ dΩ := cont_integrable dΩ hφ
  have i2 : Integrable (fun n => ‖φ n‖ ^ 2) dΩ := cont_integrable dΩ (hφ.norm.pow 2)
  have i3 : Integrable (fun n => φ n * conj w) dΩ := i1.mul_const _
  have h2 (n : Directions) : ‖φ n + w‖ ^ 2 = ‖φ n‖ ^ 2 + (2 * (φ n * conj w).re + ‖w‖ ^ 2) := by
    rw [← normSq_eq_norm_sq, normSq_add, normSq_eq_norm_sq, normSq_eq_norm_sq]; ring
  simp only [h1, h2]
  have i4 : Integrable (fun n => 2 * (φ n * conj w).re) dΩ := i3.re.const_mul 2
  have i5 : Integrable (fun n => 2 * (φ n * conj w).re + ‖w‖ ^ 2) dΩ := i4.add (integrable_const _)
  rw [integral_add i2 i5, integral_add i4 (integrable_const _), integral_const_mul,
    integral_const, area]
  have h3 : ∫ n, (φ n * conj w).re ∂dΩ = (Φ * conj w).re := by
    have := integral_re i3
    simp only [RCLike.re_to_complex] at this
    rw [this, integral_mul_const]
  rw [h3]
  have h4 : 2 * (Φ * conj w).re + 4 * Real.pi * ‖w‖ ^ 2 = 0 := by
    have hp' := Real.pi_pos
    have e1 : Φ * conj w = ((normSq Φ / (4 * Real.pi) : ℝ) : ℂ) * conj (u - 1) := by
      simp only [w, map_mul, map_div₀, conj_ofReal]
      have : (normSq Φ : ℂ) = Φ * conj Φ := (mul_conj Φ).symm
      push_cast
      rw [this, show conj (4 : ℂ) = 4 from conj_ofNat 4]; ring
    have e2 : ‖w‖ ^ 2 = normSq (u - 1) * normSq Φ / (4 * Real.pi) ^ 2 := by
      rw [← normSq_eq_norm_sq]
      simp only [w, normSq_mul, normSq_div, normSq_ofReal, normSq_ofNat]; ring
    have e3 : normSq (u - 1) = 2 - 2 * u.re := by
      rw [normSq_sub, hu]; simp; ring
    rw [e1, re_ofReal_mul, e2, e3]
    simp only [conj_re, sub_re, one_re]
    field_simp; ring
  rw [smul_eq_mul, h4, add_zero]

end Thousand.Optical
