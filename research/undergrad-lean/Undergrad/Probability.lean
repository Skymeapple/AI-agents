import Mathlib

/-!
# Probability: total probability, generating functions, weak law of large numbers

Entries 100, 105, 106, 107 and 108 of the undergraduate list.
-/

open MeasureTheory ProbabilityTheory Filter Topology Set
open scoped ENNReal NNReal unitInterval

namespace Undergrad.Probability

variable {Ω Ω' : Type*} [MeasurableSpace Ω] [MeasurableSpace Ω']

/-- Entry 100, **law of total probability**: if the events `B i`, `i` in a countable index type,
are measurable, pairwise disjoint and cover `Ω` up to a null set, then
`P(A) = ∑ᵢ P(A | Bᵢ) P(Bᵢ)` for every event `A`.
Terms with `P(Bᵢ) = 0` contribute `0`. -/
theorem total_probability {ι : Type*} [Countable ι] (P : Measure Ω) [IsProbabilityMeasure P]
    {B : ι → Set Ω} (hB : ∀ i, MeasurableSet (B i)) (hd : Pairwise (Function.onFun Disjoint B))
    (hcover : ∀ᵐ ω ∂P, ω ∈ ⋃ i, B i) {A : Set Ω} (hA : MeasurableSet A) :
    P A = ∑' i, P[A | B i] * P (B i) := by
  simp_rw [cond_mul_eq_inter (hB _) A P]
  rw [← measure_iUnion (fun i j h => (hd h).mono inter_subset_left inter_subset_left)
    (fun i => (hB i).inter hA), ← iUnion_inter]
  refine measure_congr ?_
  filter_upwards [hcover] with ω h
  exact ⟨fun ha => ⟨h, ha⟩, fun ha => ha.2⟩

/-- Entry 105: the **probability generating function** `s ↦ E[s ^ X]` of a random variable `X`
with values in `ℕ`. -/
noncomputable def pgf (X : Ω → ℕ) (P : Measure Ω) (s : ℝ) : ℝ := ∫ ω, s ^ X ω ∂P

set_option linter.unusedSectionVars false

variable {P : Measure Ω} [IsProbabilityMeasure P] {P' : Measure Ω'} [IsProbabilityMeasure P']
  {X Y : Ω → ℕ}

lemma integrable_pow (hX : AEMeasurable X P) {s : ℝ} (hs : |s| ≤ 1) :
    Integrable (fun ω => s ^ X ω) P := by
  refine Integrable.of_bound (C := 1) ?_ ?_
  · exact ((measurable_of_countable fun n : ℕ => s ^ n).comp_aemeasurable hX).aestronglyMeasurable
  · exact ae_of_all _ fun ω => by
      rw [norm_pow, Real.norm_eq_abs]; exact pow_le_one₀ (abs_nonneg _) hs

lemma pgf_eq_integral_map (hX : AEMeasurable X P) (s : ℝ) :
    pgf X P s = ∫ n, s ^ n ∂(P.map X) := by
  rw [integral_map hX (measurable_of_countable _).aestronglyMeasurable]; rfl

/-- Entry 105: for `|s| ≤ 1` the generating function is the sum of the power series
`∑ₙ P(X = n) sⁿ`. -/
theorem hasSum_pgf (hX : AEMeasurable X P) {s : ℝ} (hs : |s| ≤ 1) :
    HasSum (fun n : ℕ => (P.map X).real {n} * s ^ n) (pgf X P s) := by
  have hi : Integrable (fun n : ℕ => s ^ n) (P.map X) :=
    (integrable_map_measure (measurable_of_countable _).aestronglyMeasurable hX).2
      (integrable_pow hX hs)
  rw [pgf_eq_integral_map hX]
  have := hasSum_integral_iUnion (μ := P.map X) (f := fun n : ℕ => s ^ n)
    (s := fun n : ℕ => ({n} : Set ℕ)) (fun n => measurableSet_singleton n)
    (fun i j h => by simpa using h) hi.integrableOn
  rw [iUnion_of_singleton, setIntegral_univ] at this
  simpa [measureReal_def, mul_comm] using this

/-- Entry 105: `G_X(1) = 1`. -/
theorem pgf_one (X : Ω → ℕ) : pgf X P 1 = 1 := by simp [pgf]

lemma hasFPowerSeriesOnBall_pgf (hX : AEMeasurable X P) :
    HasFPowerSeriesOnBall (pgf X P)
      (FormalMultilinearSeries.ofScalars ℝ fun n => (P.map X).real {n}) 0 1 := by
  refine ⟨?_, by simp, fun {y} hy => ?_⟩
  · refine ENNReal.le_of_forall_nnreal_lt fun r hr => ?_
    refine FormalMultilinearSeries.le_radius_of_bound _ 1 fun n => ?_
    have h1 : ‖FormalMultilinearSeries.ofScalars ℝ (fun n => (P.map X).real {n}) n‖ ≤ 1 := by
      have := (Measure.isProbabilityMeasure_map_iff hX).2 ‹IsProbabilityMeasure P›
      rw [FormalMultilinearSeries.norm_apply_eq_norm_coef, FormalMultilinearSeries.coeff_ofScalars,
        Real.norm_eq_abs, abs_of_nonneg measureReal_nonneg]
      exact measureReal_le_one
    have hr' : (r : ℝ) ≤ 1 := by exact_mod_cast hr.le
    exact (mul_le_mul h1 (pow_le_one₀ r.2 hr') (pow_nonneg r.2 _) zero_le_one).trans_eq (one_mul 1)
  · have hy' : |y| ≤ 1 := by
      have : ‖y‖ₑ < 1 := by simpa [edist_zero_right] using hy
      have h2 : ‖y‖₊ < 1 := by rwa [eNorm_eq_nnNorm, ← ENNReal.coe_one, ENNReal.coe_lt_coe] at this
      exact (show ‖y‖ < 1 from h2).le
    simpa [FormalMultilinearSeries.ofScalars_apply_eq, mul_comm] using hasSum_pgf hX hy'

/-- Entry 105: the generating function gives back the law, `P(X = n) = G_X⁽ⁿ⁾(0) / n!`. -/
theorem prob_eq_iteratedDeriv_pgf (hX : AEMeasurable X P) (n : ℕ) :
    (P.map X).real {n} = iteratedDeriv n (pgf X P) 0 / n.factorial := by
  have h := (hasFPowerSeriesOnBall_pgf hX).factorial_smul (1 : ℝ) n
  rw [← iteratedDeriv_eq_iteratedFDeriv, FormalMultilinearSeries.apply_eq_prod_smul_coeff,
    FormalMultilinearSeries.coeff_ofScalars] at h
  rw [← h]
  have : (n.factorial : ℝ) ≠ 0 := by positivity
  simp [field]

/-- Entry 105: **the generating function determines the law**. If `G_X = G_Y` on `[0, 1]`, then
`X` and `Y` have the same law. -/
theorem map_eq_of_pgf_eq {Y : Ω' → ℕ} (hX : AEMeasurable X P) (hY : AEMeasurable Y P')
    (h : ∀ s ∈ Icc (0 : ℝ) 1, pgf X P s = pgf Y P' s) : P.map X = P'.map Y := by
  have hpX := hasFPowerSeriesOnBall_pgf hX
  have hpY := hasFPowerSeriesOnBall_pgf hY
  have hev : pgf X P =ᶠ[𝓝 0] pgf Y P' := by
    refine (hpX.analyticAt.frequently_eq_iff_eventually_eq hpY.analyticAt).1 ?_
    have : ∀ᶠ s in 𝓝[>] (0 : ℝ), pgf X P s = pgf Y P' s := by
      filter_upwards [Ioo_mem_nhdsGT (show (0 : ℝ) < 1 by norm_num)] with s hs
      exact h s ⟨hs.1.le, hs.2.le⟩
    exact this.frequently.filter_mono (nhdsWithin_mono _ fun x hx => ne_of_gt hx)
  have := (Measure.isProbabilityMeasure_map_iff hX).2 ‹IsProbabilityMeasure P›
  have := (Measure.isProbabilityMeasure_map_iff hY).2 ‹IsProbabilityMeasure P'›
  refine Measure.ext_of_singleton fun n => ?_
  rw [← measureReal_eq_measureReal_iff, prob_eq_iteratedDeriv_pgf hX,
    prob_eq_iteratedDeriv_pgf hY, hev.iteratedDeriv_eq]

/-- Entry 105: if `X` has finite mean, the left derivative of `G_X` at `1` is `E[X]`. -/
theorem hasDerivWithinAt_pgf_one (hX : AEMeasurable X P) (hi : Integrable (fun ω => (X ω : ℝ)) P) :
    HasDerivWithinAt (pgf X P) (∫ ω, (X ω : ℝ) ∂P) (Iic 1) 1 := by
  rw [hasDerivWithinAt_iff_tendsto_slope]
  have hmem : ∀ᶠ s in 𝓝[Iic 1 \ {1}] (1 : ℝ), s ∈ Ico (0 : ℝ) 1 := by
    have h1 : ∀ᶠ s in 𝓝[Iic 1 \ {1}] (1 : ℝ), (0 : ℝ) < s :=
      nhdsWithin_le_nhds (lt_mem_nhds one_pos)
    filter_upwards [h1, self_mem_nhdsWithin] with s h0 hs
    exact ⟨h0.le, lt_of_le_of_ne hs.1 hs.2⟩
  have key : Tendsto (fun s : ℝ => ∫ ω, slope (fun s : ℝ => s ^ X ω) 1 s ∂P)
      (𝓝[Iic 1 \ {1}] 1) (𝓝 (∫ ω, (X ω : ℝ) ∂P)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun ω => (X ω : ℝ)) ?_ ?_ hi ?_
    · exact Eventually.of_forall fun s =>
        ((measurable_of_countable fun n : ℕ => slope (fun s : ℝ => s ^ n) 1 s).comp_aemeasurable
          hX).aestronglyMeasurable
    · filter_upwards [hmem] with s hs
      refine ae_of_all _ fun ω => ?_
      have hs1 : s - 1 ≠ 0 := by linarith [hs.2]
      have : slope (fun s : ℝ => s ^ X ω) 1 s = ∑ i ∈ Finset.range (X ω), s ^ i := by
        rw [slope_def_field, geom_sum_eq (by linarith [hs.2])]; simp
      rw [this]
      calc ‖∑ i ∈ Finset.range (X ω), s ^ i‖ ≤ ∑ i ∈ Finset.range (X ω), (1 : ℝ) := by
            refine norm_sum_le_of_le _ fun i _ => ?_
            rw [norm_pow, Real.norm_eq_abs, abs_of_nonneg hs.1]
            exact pow_le_one₀ hs.1 hs.2.le
        _ = X ω := by simp
    · refine ae_of_all _ fun ω => ?_
      have := (hasDerivAt_pow (X ω) (1 : ℝ)).hasDerivWithinAt (s := Iic 1)
      rw [hasDerivWithinAt_iff_tendsto_slope] at this
      simpa using this
  refine key.congr' ?_
  filter_upwards [hmem] with s hs
  have hs' : |s| ≤ 1 := by rw [abs_of_nonneg hs.1]; exact hs.2.le
  simp_rw [slope_def_field]
  rw [integral_div, integral_sub (integrable_pow hX hs') (integrable_pow hX (by simp))]
  rfl

/-- Entry 106: for independent `X` and `Y`, `G_{X+Y} = G_X G_Y`. -/
theorem pgf_add (hX : AEMeasurable X P) (hY : AEMeasurable Y P) (h : IndepFun X Y P) (s : ℝ) :
    pgf (X + Y) P s = pgf X P s * pgf Y P s := by
  simp only [pgf, Pi.add_apply, pow_add]
  exact h.integral_fun_comp_mul_comp hX hY
    (measurable_of_countable fun n : ℕ => s ^ n).aestronglyMeasurable
    (measurable_of_countable fun n : ℕ => s ^ n).aestronglyMeasurable

/-- Entry 106: the generating function of a finite sum of independent variables is the product of
their generating functions. -/
theorem pgf_sum {ι : Type*} [Fintype ι] {X : ι → Ω → ℕ} (hX : ∀ i, AEMeasurable (X i) P)
    (h : iIndepFun X P) (s : ℝ) :
    pgf (∑ i, X i) P s = ∏ i, pgf (X i) P s := by
  simp only [pgf, Finset.sum_apply, ← Finset.prod_pow_eq_pow_sum]
  exact h.integral_fun_prod_comp hX
    (fun i => (measurable_of_countable fun n : ℕ => s ^ n).aestronglyMeasurable)

/-- The generating function of the Poisson law is `exp (r (s - 1))`. -/
theorem pgf_poisson {r : ℝ≥0} (hX : HasLaw X (poissonMeasure r) P) {s : ℝ} (hs : |s| ≤ 1) :
    pgf X P s = Real.exp (r * (s - 1)) := by
  have h := hasSum_pgf hX.aemeasurable hs
  rw [hX.map_eq] at h
  refine h.unique ?_
  have h2 := (NormedSpace.expSeries_div_hasSum_exp ((r : ℝ) * s)).mul_left (Real.exp (-r))
  rw [← Real.exp_eq_exp_ℝ, ← Real.exp_add] at h2
  convert h2 using 2 with n
  · rw [poissonMeasure_real_singleton]; ring
  · ring

/-- The generating function of the binomial law is `(1 - p + p s) ^ n`. -/
theorem pgf_binomial {n : ℕ} {p : I} (hX : HasLaw X (binomial n p) P) (s : ℝ) :
    pgf X P s = (1 - p + p * s) ^ n := by
  rw [pgf_eq_integral_map hX.aemeasurable, hX.map_eq, integral_binomial, add_comm, add_pow]
  refine Finset.sum_congr ?_ fun k _ => ?_ <;> simp [Nat.range_succ_eq_Iic]
  ring

/-- Entry 106, application: a finite sum of independent Poisson variables is Poisson, with the sum
of the parameters. The proof goes through generating functions. -/
theorem hasLaw_sum_poisson {ι : Type*} [Fintype ι] {X : ι → Ω → ℕ} {r : ι → ℝ≥0}
    (hX : ∀ i, HasLaw (X i) (poissonMeasure (r i)) P) (h : iIndepFun X P) :
    HasLaw (∑ i, X i) (poissonMeasure (∑ i, r i)) P := by
  have hm : AEMeasurable (∑ i, X i) P :=
    Finset.aemeasurable_sum _ fun i _ => (hX i).aemeasurable
  refine ⟨hm, ?_⟩
  have hid : HasLaw (id : ℕ → ℕ) (poissonMeasure (∑ i, r i)) (poissonMeasure (∑ i, r i)) :=
    HasLaw.id
  rw [← Measure.map_id (μ := poissonMeasure (∑ i, r i))]
  refine map_eq_of_pgf_eq hm aemeasurable_id fun s hs => ?_
  have hs' : |s| ≤ 1 := by rw [abs_of_nonneg hs.1]; exact hs.2
  rw [pgf_sum (fun i => (hX i).aemeasurable) h, pgf_poisson hid hs']
  simp_rw [fun i => pgf_poisson (hX i) hs', ← Real.exp_sum, ← Finset.sum_mul]
  push_cast; rfl

/-- Entry 106, application: a finite sum of independent binomial variables with the same success
probability is binomial. With all `n i = 1` this says that the number of successes in independent
Bernoulli trials is binomial. -/
theorem hasLaw_sum_binomial {ι : Type*} [Fintype ι] {X : ι → Ω → ℕ} {n : ι → ℕ} {p : I}
    (hX : ∀ i, HasLaw (X i) (binomial (n i) p) P) (h : iIndepFun X P) :
    HasLaw (∑ i, X i) (binomial (∑ i, n i) p) P := by
  have hm : AEMeasurable (∑ i, X i) P :=
    Finset.aemeasurable_sum _ fun i _ => (hX i).aemeasurable
  refine ⟨hm, ?_⟩
  have hid : HasLaw (id : ℕ → ℕ) (binomial (∑ i, n i) p) (binomial (∑ i, n i) p) := HasLaw.id
  rw [← Measure.map_id (μ := binomial (∑ i, n i) p)]
  refine map_eq_of_pgf_eq hm aemeasurable_id fun s _ => ?_
  rw [pgf_sum (fun i => (hX i).aemeasurable) h, pgf_binomial hid]
  simp_rw [fun i => pgf_binomial (hX i) s, Finset.prod_pow_eq_pow_sum]

/-- Entry 108, **weak law of large numbers**: if the `Xₙ` are integrable, pairwise independent and
identically distributed, then the empirical means converge in probability to the common mean. No
second moment is needed. -/
theorem weak_law {X : ℕ → Ω → ℝ} (hint : Integrable (X 0) P)
    (hindep : Pairwise (Function.onFun (fun f g => IndepFun f g P) X))
    (hident : ∀ i, IdentDistrib (X i) (X 0) P P) :
    TendstoInMeasure P (fun (n : ℕ) ω => (∑ i ∈ Finset.range n, X i ω) / n) atTop
      (fun _ => ∫ ω, X 0 ω ∂P) := by
  refine tendstoInMeasure_of_tendsto_ae (fun n => ?_) (strong_law_ae_real X hint hindep hident)
  have : AEStronglyMeasurable (∑ i ∈ Finset.range n, X i) P :=
    Finset.aestronglyMeasurable_sum _ fun i _ => (hident i).aemeasurable_fst.aestronglyMeasurable
  simpa [div_eq_mul_inv, Finset.sum_apply] using this.mul_const ((n : ℝ)⁻¹)

section Levy

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- Entry 107, **Lévy's continuity theorem**, in the strong form: let `μₙ` be probability laws on a
Euclidean space whose characteristic functions converge pointwise to a function `f` that is
continuous at `0`. Then `f` is the characteristic function of a probability law `μ`, and `μₙ`
converges weakly to `μ`. The existence of the limit law is a conclusion, not a hypothesis. -/
theorem levy_continuity {μ : ℕ → ProbabilityMeasure E} {f : E → ℂ} (hf : ContinuousAt f 0)
    (h : ∀ t, Tendsto (fun n => charFun (μ n : Measure E) t) atTop (𝓝 (f t))) :
    ∃ ν : ProbabilityMeasure E, charFun (ν : Measure E) = f ∧ Tendsto μ atTop (𝓝 ν) := by
  have h_tight := isTightMeasureSet_of_tendsto_charFun (μ := fun n => (μ n : Measure E)) hf h
  have h_compact : IsCompact (closure (range μ)) := by
    refine isCompact_closure_of_isTightMeasureSet (h_tight.subset ?_)
    rintro _ ⟨_, ⟨n, rfl⟩, rfl⟩
    exact ⟨n, rfl⟩
  let U : Ultrafilter ℕ := Ultrafilter.of atTop
  have hU : (U : Filter ℕ) ≤ atTop := Ultrafilter.of_le _
  obtain ⟨ν, -, hν⟩ := h_compact.ultrafilter_le_nhds (U.map μ)
    (le_trans (by simp) (Filter.monotone_principal subset_closure))
  have hν' : Tendsto μ U (𝓝 ν) := hν
  have hchar : charFun (ν : Measure E) = f := by
    funext t
    refine tendsto_nhds_unique ?_ ((h t).mono_left hU)
    rw [ProbabilityMeasure.tendsto_iff_forall_integral_rclike_tendsto ℂ] at hν'
    simp_rw [charFun_eq_integral_innerProbChar]
    exact hν' (BoundedContinuousFunction.innerProbChar t)
  refine ⟨ν, hchar, ProbabilityMeasure.tendsto_iff_tendsto_charFun.2 fun t => ?_⟩
  rw [hchar]; exact h t

end Levy

end Undergrad.Probability
