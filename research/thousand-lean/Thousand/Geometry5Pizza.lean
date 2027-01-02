import Mathlib.Analysis.SpecialFunctions.PolarCoord
import Mathlib.Analysis.Complex.Circle
import Mathlib.Analysis.Complex.Isometry
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.MeasureTheory.Measure.Lebesgue.Complex
import Mathlib.Algebra.Field.GeomSum
import Mathlib.Tactic

/-! # The pizza theorem -/

namespace Thousand.Pizza

open MeasureTheory Finset Complex

/-- The slice of the disc with the centre `c` and the radius `R` that is seen from the point `p` between the directions `a` and `b`. -/
def slice (c p : ℂ) (R a b : ℝ) : Set ℂ := {x | ‖x - c‖ ≤ R ∧ ∃ ρ : ℝ, 0 < ρ ∧ ∃ θ ∈ Set.Ioo a b, x = p + ρ * exp (θ * I)}

/-- The component of `p - c` in the direction `θ`. -/
noncomputable def comp (c p : ℂ) (θ : ℝ) : ℝ := (p - c).re * Real.cos θ + (p - c).im * Real.sin θ

/-- The distance from `p` to the circle in the direction `θ`. -/
noncomputable def ray (c p : ℂ) (R θ : ℝ) : ℝ := -comp c p θ + Real.sqrt (comp c p θ ^ 2 + (R ^ 2 - normSq (p - c)))

theorem exp_eq (θ : ℝ) : exp (θ * I) = ⟨Real.cos θ, Real.sin θ⟩ := by
  apply Complex.ext
  · rw [exp_ofReal_mul_I_re]
  · rw [exp_ofReal_mul_I_im]

theorem mem_disc {c p : ℂ} {R ρ θ : ℝ} (hR : 0 ≤ R) (hp : ‖p - c‖ ≤ R) (hρ : 0 < ρ) : ‖p + ρ * exp (θ * I) - c‖ ≤ R ↔ ρ ≤ ray c p R θ := by
  have h0 : 0 ≤ R ^ 2 - normSq (p - c) := by rw [normSq_eq_norm_sq]; nlinarith [norm_nonneg (p - c)]
  have e : ‖p + ρ * exp (θ * I) - c‖ ^ 2 = ρ ^ 2 + 2 * ρ * comp c p θ + normSq (p - c) := by
    rw [← normSq_eq_norm_sq, exp_eq, normSq_apply, normSq_apply, comp]
    simp only [add_re, sub_re, mul_re, add_im, sub_im, mul_im, ofReal_re, ofReal_im]
    linear_combination ρ ^ 2 * Real.cos_sq_add_sin_sq θ
  have hs := Real.sq_sqrt (show 0 ≤ comp c p θ ^ 2 + (R ^ 2 - normSq (p - c)) by positivity)
  have hs0 := Real.sqrt_nonneg (comp c p θ ^ 2 + (R ^ 2 - normSq (p - c)))
  rw [ray, ← sq_le_sq₀ (norm_nonneg _) hR, e]
  set r := Real.sqrt (comp c p θ ^ 2 + (R ^ 2 - normSq (p - c)))
  constructor
  · intro h; by_contra h1; push Not at h1; nlinarith
  · intro h
    have h1 : 0 ≤ r - comp c p θ - ρ := by linarith
    have h2 : 0 ≤ r + comp c p θ := by
      by_contra h2; push Not at h2; nlinarith
    nlinarith

theorem ray_nonneg {c p : ℂ} {R : ℝ} (hp : ‖p - c‖ ≤ R) (θ : ℝ) : 0 ≤ ray c p R θ := by
  have h0 : 0 ≤ R ^ 2 - normSq (p - c) := by rw [normSq_eq_norm_sq]; nlinarith [norm_nonneg (p - c)]
  have := Real.abs_le_sqrt (show comp c p θ ^ 2 ≤ comp c p θ ^ 2 + (R ^ 2 - normSq (p - c)) by linarith)
  unfold ray; linarith [le_abs_self (comp c p θ)]

theorem ray_continuous (c p : ℂ) (R : ℝ) : Continuous (ray c p R) := by unfold ray comp; fun_prop

theorem ray_add_pi (c p : ℂ) (R θ : ℝ) (h0 : 0 ≤ R ^ 2 - normSq (p - c)) : ray c p R θ ^ 2 + ray c p R (θ + Real.pi) ^ 2 = 2 * (R ^ 2 - normSq (p - c)) + 4 * comp c p θ ^ 2 := by
  have e : comp c p (θ + Real.pi) = -comp c p θ := by simp only [comp, Real.cos_add_pi, Real.sin_add_pi]; ring
  have hs := Real.sq_sqrt (show 0 ≤ comp c p θ ^ 2 + (R ^ 2 - normSq (p - c)) by positivity)
  simp only [ray, e, neg_sq]; linear_combination 2 * hs

theorem arg_polar {ρ θ : ℝ} (hρ : 0 < ρ) (hθ : θ ∈ Set.Ioc (-Real.pi) Real.pi) : arg (ρ * exp (θ * I)) = θ := by
  rw [exp_mul_I]; exact arg_mul_cos_add_sin_mul_I hρ hθ

/-- The area of a slice. -/
theorem volume_slice {c p : ℂ} {R : ℝ} (hp : ‖p - c‖ ≤ R) (a : ℝ) {δ : ℝ} (hδ : 0 ≤ δ) (hδ' : δ < Real.pi) :
    volume.real (slice c p R a (a + δ)) = ∫ θ in (0 : ℝ)..δ, ray c p R (a + θ) ^ 2 / 2 := by
  have hR : 0 ≤ R := (norm_nonneg _).trans hp
  let S' : Set ℂ := {z | ‖p + exp (a * I) * z - c‖ ≤ R} ∩ ({0}ᶜ ∩ arg ⁻¹' Set.Ioo 0 δ)
  have hS' : MeasurableSet S' := by
    refine (isClosed_le (by fun_prop) continuous_const).measurableSet.inter ((measurableSet_singleton _).compl.inter (measurable_arg measurableSet_Ioo))
  let U : ℂ → ℂ := fun x => exp (-(a * I)) * (x - p)
  have hU : MeasurePreserving U := by
    have h1 : MeasurePreserving (fun x : ℂ => x - p) := measurePreserving_sub_right volume p
    have h2 := (rotation (Circle.exp (-a))).measurePreserving.comp h1
    have e : U = (fun z => rotation (Circle.exp (-a)) z) ∘ fun x : ℂ => x - p := by
      funext x
      rw [Function.comp_apply, rotation_apply, Circle.coe_exp]
      simp only [U]; push_cast; rw [neg_mul]
    rw [e]; exact h2
  have hee : exp (a * I) * exp (-(a * I)) = 1 := by rw [← exp_add]; simp
  have hpre : slice c p R a (a + δ) = U ⁻¹' S' := by
    ext x
    have hx : p + exp (a * I) * U x = x := by simp only [U]; rw [← mul_assoc, hee]; ring
    simp only [slice, S', Set.mem_setOf_eq, Set.mem_preimage, Set.mem_inter_iff, hx]
    refine and_congr_right fun _ => ⟨?_, ?_⟩
    · rintro ⟨ρ, hρ, θ, hθ, rfl⟩
      have e : U (p + ρ * exp (θ * I)) = ρ * exp ((θ - a : ℝ) * I) := by
        simp only [U]; rw [show ((θ - a : ℝ) : ℂ) * I = -(a * I) + θ * I by push_cast; ring, exp_add]; ring
      have h1 := hθ.1; have h2 := hθ.2
      refine ⟨?_, ?_⟩
      · rw [e]; simp [hρ.ne', exp_ne_zero]
      · change arg (U _) ∈ _
        rw [e, arg_polar hρ ⟨by linarith [Real.pi_pos], by linarith⟩]
        exact ⟨by linarith, by linarith⟩
    · rintro ⟨h0, h1⟩
      refine ⟨‖U x‖, norm_pos_iff.2 h0, arg (U x) + a, ⟨by linarith [h1.1], by linarith [h1.2]⟩, ?_⟩
      conv_lhs => rw [← hx, ← norm_mul_exp_arg_mul_I (U x)]
      push_cast; rw [add_mul, exp_add]; ring
  rw [measureReal_def, hpre, hU.measure_preimage hS'.nullMeasurableSet, ← lintegral_indicator_one hS', ← Complex.lintegral_comp_polarCoord_symm]
  let W : Set (ℝ × ℝ) := {x | 0 < x.1 ∧ x.1 ≤ ray c p R (a + x.2) ∧ x.2 ∈ Set.Ioo 0 δ}
  have hc : Continuous fun x : ℝ × ℝ => ray c p R (a + x.2) := (ray_continuous c p R).comp (by fun_prop)
  have hm1 : Measurable fun x : ℝ × ℝ => ENNReal.ofReal x.1 := ENNReal.measurable_ofReal.comp measurable_fst
  have hW : MeasurableSet W := by
    change MeasurableSet ({x : ℝ × ℝ | 0 < x.1} ∩ ({x : ℝ × ℝ | x.1 ≤ ray c p R (a + x.2)} ∩ Prod.snd ⁻¹' Set.Ioo 0 δ))
    exact (isOpen_lt continuous_const continuous_fst).measurableSet.inter ((isClosed_le continuous_fst hc).measurableSet.inter (measurable_snd measurableSet_Ioo))
  have e1 : ∫⁻ x in polarCoord.target, ENNReal.ofReal x.1 • S'.indicator (1 : ℂ → ENNReal) (Complex.polarCoord.symm x) = ∫⁻ x : ℝ × ℝ, W.indicator (fun x => ENNReal.ofReal x.1) x := by
    rw [← lintegral_indicator polarCoord.open_target.measurableSet]
    refine lintegral_congr fun x => ?_
    obtain ⟨ρ, θ⟩ := x
    by_cases ht : (ρ, θ) ∈ polarCoord.target
    · rw [Set.indicator_of_mem ht]
      rw [polarCoord_target, Set.mem_prod] at ht
      have hρ : 0 < ρ := ht.1
      have hpt : Complex.polarCoord.symm (ρ, θ) = ρ * exp (θ * I) := by
        rw [Complex.polarCoord_symm_apply, exp_mul_I]; push_cast; rfl
      have key : Complex.polarCoord.symm (ρ, θ) ∈ S' ↔ (ρ, θ) ∈ W := by
        rw [hpt]
        have harg : arg (ρ * exp (θ * I)) = θ := arg_polar hρ ⟨ht.2.1, ht.2.2.le⟩
        simp only [S', W, Set.mem_inter_iff, Set.mem_setOf_eq, Set.mem_preimage, harg]
        have : p + exp (a * I) * (ρ * exp (θ * I)) - c = p + ρ * exp ((a + θ : ℝ) * I) - c := by
          rw [show ((a + θ : ℝ) : ℂ) * I = a * I + θ * I by push_cast; ring, exp_add]; ring
        rw [this, mem_disc hR hp hρ]
        have h0 : (ρ * exp (θ * I) : ℂ) ∈ ({0}ᶜ : Set ℂ) := by simp [hρ.ne', exp_ne_zero]
        tauto
      by_cases h : (ρ, θ) ∈ W
      · rw [Set.indicator_of_mem h, Set.indicator_of_mem (key.2 h)]; simp
      · rw [Set.indicator_of_notMem h, Set.indicator_of_notMem (key.not.2 h)]; simp
    · rw [Set.indicator_of_notMem ht, Set.indicator_of_notMem]
      rintro ⟨h1, -, h2⟩
      refine ht ?_
      rw [polarCoord_target]
      exact ⟨h1, by have := h2.1; have := Real.pi_pos; simp only at *; linarith, h2.2.trans hδ'⟩
  have e2 : ∫⁻ x : ℝ × ℝ, W.indicator (fun x => ENNReal.ofReal x.1) x = ∫⁻ θ in Set.Ioc 0 δ, ENNReal.ofReal (ray c p R (a + θ) ^ 2 / 2) := by
    rw [Measure.volume_eq_prod, lintegral_prod_symm _ (hm1.indicator hW).aemeasurable, restrict_Ioo_eq_restrict_Ioc.symm,
      ← lintegral_indicator measurableSet_Ioo]
    refine lintegral_congr fun θ => ?_
    by_cases hθ : θ ∈ Set.Ioo 0 δ
    · rw [Set.indicator_of_mem hθ]
      have h1 : ∀ ρ, W.indicator (fun x => ENNReal.ofReal x.1) (ρ, θ) = (Set.Ioc 0 (ray c p R (a + θ))).indicator (fun ρ => ENNReal.ofReal ρ) ρ := by
        intro ρ
        by_cases h : ρ ∈ Set.Ioc 0 (ray c p R (a + θ))
        · rw [Set.indicator_of_mem h, Set.indicator_of_mem (show (ρ, θ) ∈ W from ⟨h.1, h.2, hθ⟩)]
        · rw [Set.indicator_of_notMem h, Set.indicator_of_notMem]; rintro ⟨h1, h2, -⟩; exact h ⟨h1, h2⟩
      simp_rw [h1]
      rw [lintegral_indicator measurableSet_Ioc, ← ofReal_integral_eq_lintegral_ofReal, ← intervalIntegral.integral_of_le (ray_nonneg hp _), integral_id]
      · congr 1; ring
      · exact (continuous_id.integrableOn_Icc).mono_set Set.Ioc_subset_Icc_self
      · exact (ae_restrict_iff' measurableSet_Ioc).2 (Filter.Eventually.of_forall fun x hx => hx.1.le)
    · rw [Set.indicator_of_notMem hθ]
      refine (lintegral_congr fun ρ => ?_).trans lintegral_zero
      rw [Set.indicator_of_notMem]; rintro ⟨-, -, h⟩; exact hθ h
  have hf : Continuous fun θ => ray c p R (a + θ) ^ 2 / 2 := (((ray_continuous c p R).comp (by fun_prop)).pow 2).div_const 2
  rw [e1, e2, ← ofReal_integral_eq_lintegral_ofReal ((hf.integrableOn_Icc).mono_set Set.Ioc_subset_Icc_self) (Filter.Eventually.of_forall fun x => by positivity),
    ENNReal.toReal_ofReal (integral_nonneg fun x => by positivity), ← intervalIntegral.integral_of_le hδ]

/-- The alternating sum of the squares of the `4 m` rays in directions with equal distances is zero. -/
theorem alternating {c p : ℂ} {R : ℝ} (hp : ‖p - c‖ ≤ R) {m : ℕ} (hm : 2 ≤ m) (x : ℝ) : ∑ k ∈ range (4 * m), (-1 : ℝ) ^ k * ray c p R (x + k * (Real.pi / (2 * m))) ^ 2 = 0 := by
  have h0 : 0 ≤ R ^ 2 - normSq (p - c) := by rw [normSq_eq_norm_sq]; nlinarith [norm_nonneg (p - c)]
  have hm' : (m : ℝ) ≠ 0 := by positivity
  have hmc : (m : ℂ) ≠ 0 := by exact_mod_cast hm'
  rw [show 4 * m = 2 * m + 2 * m by ring, sum_range_add, ← sum_add_distrib]
  have h1 : ∀ k ∈ range (2 * m), (-1 : ℝ) ^ k * ray c p R (x + k * (Real.pi / (2 * m))) ^ 2 + (-1 : ℝ) ^ (2 * m + k) * ray c p R (x + ((2 * m + k : ℕ) : ℝ) * (Real.pi / (2 * m))) ^ 2 =
      (-1 : ℝ) ^ k * (2 * (R ^ 2 - normSq (p - c)) + 4 * comp c p (x + k * (Real.pi / (2 * m))) ^ 2) := by
    intro k _
    have ha : x + ((2 * m + k : ℕ) : ℝ) * (Real.pi / (2 * m)) = x + k * (Real.pi / (2 * m)) + Real.pi := by push_cast; field_simp; ring
    rw [ha, pow_add, pow_mul, neg_one_sq, one_pow, one_mul, ← mul_add, ← ray_add_pi c p R _ h0]
  rw [sum_congr rfl h1]
  -- the sums of geometric series
  let w : ℂ := -exp (Real.pi / m * I)
  have hw1 : w ≠ 1 := by
    intro h
    have h2 : exp (Real.pi / m * I) = exp (Real.pi * I) := by rw [exp_pi_mul_I, ← h, neg_neg]
    obtain ⟨n, hn⟩ := exp_eq_exp_iff_exists_int.1 h2
    have h3 : (Real.pi / m : ℂ) = Real.pi + n * (2 * Real.pi) := by
      have := mul_right_cancel₀ I_ne_zero (show (Real.pi / m : ℂ) * I = (Real.pi + n * (2 * Real.pi)) * I by rw [hn]; ring); exact this
    have hpi : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    have h4 : (1 : ℂ) = m * (1 + 2 * n) := by field_simp at h3; linear_combination h3
    have h5 : (1 : ℤ) = m * (1 + 2 * n) := by exact_mod_cast h4
    have h6 : (m : ℤ) ∣ 1 := ⟨_, h5⟩
    have := Int.le_of_dvd one_pos h6
    omega
  have hw2 : w ^ (2 * m) = 1 := by
    simp only [w]
    rw [pow_mul, neg_sq, ← pow_mul, ← exp_nat_mul]
    rw [show ((2 * m : ℕ) : ℂ) * (Real.pi / m * I) = 2 * Real.pi * I by push_cast; field_simp, exp_two_pi_mul_I]
  have geo : ∑ k ∈ range (2 * m), w ^ k = 0 := by rw [geom_sum_eq hw1, hw2, sub_self, zero_div]
  have alt : ∑ k ∈ range (2 * m), (-1 : ℝ) ^ k = 0 := by rw [geom_sum_eq (by norm_num), pow_mul]; norm_num
  let q : ℂ := (starRingEnd ℂ) (p - c) ^ 2 * exp (2 * x * I)
  have h2 : ∀ k ∈ range (2 * m), (-1 : ℝ) ^ k * (2 * (R ^ 2 - normSq (p - c)) + 4 * comp c p (x + k * (Real.pi / (2 * m))) ^ 2) =
      (-1 : ℝ) ^ k * (2 * (R ^ 2 - normSq (p - c)) + 2 * normSq (p - c)) + 2 * (q * w ^ k).re := by
    intro k _
    have e1 : w ^ k = (((-1 : ℝ) ^ k : ℝ) : ℂ) * exp ((k * (Real.pi / m) : ℝ) * I) := by
      simp only [w]; rw [neg_pow, ← exp_nat_mul]; push_cast; congr 2; ring
    have e2 : q * w ^ k = (((-1 : ℝ) ^ k : ℝ) : ℂ) * ((starRingEnd ℂ) (p - c) ^ 2 * exp ((x + k * (Real.pi / (2 * m)) : ℝ) * I) ^ 2) := by
      rw [e1, ← exp_nat_mul]; simp only [q]
      rw [show ((2 : ℕ) : ℂ) * (((x + k * (Real.pi / (2 * m)) : ℝ) : ℂ) * I) = 2 * x * I + (k * (Real.pi / m) : ℝ) * I by push_cast; field_simp, exp_add]; ring
    rw [e2, re_ofReal_mul, exp_eq, comp]
    set θ := x + k * (Real.pi / (2 * m))
    have e3 : ((starRingEnd ℂ) (p - c) ^ 2 * (⟨Real.cos θ, Real.sin θ⟩ : ℂ) ^ 2).re = 2 * ((p - c).re * Real.cos θ + (p - c).im * Real.sin θ) ^ 2 - normSq (p - c) := by
      rw [normSq_apply]; simp only [pow_two, mul_re, mul_im, conj_re, conj_im]
      linear_combination (-((p - c).re ^ 2 + (p - c).im ^ 2)) * Real.cos_sq_add_sin_sq θ
    rw [e3]; ring
  rw [sum_congr rfl h2, sum_add_distrib, ← sum_mul, alt, ← mul_sum, ← re_sum, ← mul_sum, geo]; simp

/-- Q1809539, **Pizza theorem**: a disc with the centre `c` and the radius `R` is cut into `n = 4 m ≥ 8` slices by lines through a point `p` of the disc, such that neighbouring lines meet at equal angles `2 π / n`. If the slices are numbered `0, …, n - 1` in the order around `p`, then the slices with even numbers have
together the same area as the slices with odd numbers. (The cuts themselves, which have the area zero, are not counted to the slices.) -/
theorem pizza {c p : ℂ} {R : ℝ} (hp : ‖p - c‖ ≤ R) {n m : ℕ} (hn : n = 4 * m) (h8 : 8 ≤ n) (α : ℝ) :
    ∑ k ∈ (range n).filter Even, volume.real (slice c p R (α + k * (2 * Real.pi / n)) (α + (k + 1) * (2 * Real.pi / n))) =
      ∑ k ∈ (range n).filter Odd, volume.real (slice c p R (α + k * (2 * Real.pi / n)) (α + (k + 1) * (2 * Real.pi / n))) := by
  have hm : 2 ≤ m := by omega
  have hm0 : (0 : ℝ) < m := by positivity
  have hm2 : (2 : ℝ) ≤ m := by exact_mod_cast hm
  set δ := Real.pi / (2 * m) with hδ
  have hδ0 : 0 ≤ δ := by positivity
  have hδ1 : δ < Real.pi := by rw [hδ, div_lt_iff₀ (by positivity)]; nlinarith [Real.pi_pos]
  have hstep : 2 * Real.pi / (n : ℝ) = δ := by rw [hn, hδ]; push_cast; field_simp; ring
  rw [hstep]
  have vol : ∀ k : ℕ, volume.real (slice c p R (α + k * δ) (α + (k + 1) * δ)) = ∫ θ in (0 : ℝ)..δ, ray c p R (α + k * δ + θ) ^ 2 / 2 := by
    intro k; rw [← volume_slice hp _ hδ0 hδ1]; congr 2; ring
  simp_rw [vol]
  rw [← sub_eq_zero]
  have h1 : ∀ f : ℕ → ℝ, ∑ k ∈ (range n).filter Even, f k - ∑ k ∈ (range n).filter Odd, f k = ∑ k ∈ range n, (-1 : ℝ) ^ k * f k := by
    intro f
    rw [sum_filter, sum_filter, ← sum_sub_distrib]
    refine sum_congr rfl fun k _ => ?_
    rcases Nat.even_or_odd k with h | h
    · rw [if_pos h, if_neg (Nat.not_odd_iff_even.2 h), h.neg_one_pow]; ring
    · rw [if_neg (Nat.not_even_iff_odd.2 h), if_pos h, h.neg_one_pow]; ring
  rw [h1]
  have hf : ∀ k : ℕ, Continuous fun θ => ray c p R (α + k * δ + θ) ^ 2 / 2 := fun k => (((ray_continuous c p R).comp (by fun_prop)).pow 2).div_const 2
  simp_rw [← intervalIntegral.integral_const_mul]
  rw [← intervalIntegral.integral_finsetSum fun k _ => ((hf k).const_mul _).intervalIntegrable _ _]
  refine (intervalIntegral.integral_congr fun θ _ => ?_).trans intervalIntegral.integral_zero
  have := alternating hp hm (α + θ)
  rw [← hn, ← hδ] at this
  rw [show (0 : ℝ) = (∑ k ∈ range n, (-1 : ℝ) ^ k * ray c p R (α + θ + k * δ) ^ 2) / 2 by rw [this, zero_div], sum_div]
  refine sum_congr rfl fun k _ => ?_
  rw [show α + k * δ + θ = α + θ + k * δ by ring]; ring

end Thousand.Pizza
