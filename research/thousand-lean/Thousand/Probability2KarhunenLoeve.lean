import Thousand.AnalysisMercer
import Mathlib.MeasureTheory.Integral.Prod

/-!
# The Karhunen–Loève theorem

A centred square integrable process with continuous covariance on a compact space has an expansion
`X_t = ∑ Z_i e_i(t)` with uncorrelated coefficients `Z_i`, where the `e_i` are the eigenfunctions of the covariance
operator. The expansion of the covariance is Mercer's theorem.
-/

set_option autoImplicit false

open MeasureTheory Filter Topology

namespace Thousand.KarhunenLoeve

universe u

variable {T : Type u} [TopologicalSpace T] [CompactSpace T] [MeasurableSpace T] [BorelSpace T]
variable {μ : Measure T} [IsFiniteMeasure μ]
variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]

/-- The **Cauchy–Schwarz inequality** for integrals. -/
theorem cauchy_schwarz {α : Type*} [MeasurableSpace α] {ν : Measure α} {f g : α → ℝ} (hf : MemLp f 2 ν)
    (hg : MemLp g 2 ν) : (∫ x, f x * g x ∂ν) ^ 2 ≤ (∫ x, f x ^ 2 ∂ν) * ∫ x, g x ^ 2 ∂ν := by
  have h1 (f g : α → ℝ) (hf : MemLp f 2 ν) (hg : MemLp g 2 ν) :
      inner ℝ (hf.toLp f) (hg.toLp g) = ∫ x, f x * g x ∂ν := by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [hf.coeFn_toLp, hg.coeFn_toLp] with x h1 h2
    rw [h1, h2]; simp [mul_comm]
  have h2 := real_inner_mul_inner_self_le (hf.toLp f) (hg.toLp g)
  rw [h1 _ _ hf hg, h1 _ _ hf hf, h1 _ _ hg hg] at h2
  simp only [sq]; exact h2

/-- The covariance function of a centred process. -/
noncomputable def cov (X : T → Ω → ℝ) (P : Measure Ω) (s t : T) : ℝ := ∫ ω, X s ω * X t ω ∂P

section
variable {X : T → Ω → ℝ} (hX : Measurable (Function.uncurry X)) (hL2 : ∀ t, MemLp (X t) 2 P)
  (hcov : Continuous fun p : T × T => cov X P p.1 p.2)
include hX hL2 hcov

theorem memLp_process : MemLp (Function.uncurry X) 2 (μ.prod P) := by
  refine (memLp_two_iff_integrable_sq hX.aestronglyMeasurable).2 ?_
  rw [integrable_prod_iff (hX.pow_const 2).aestronglyMeasurable]
  refine ⟨.of_forall fun t => (hL2 t).integrable_sq, ?_⟩
  have h1 (t : T) : ∫ ω, ‖Function.uncurry X (t, ω) ^ 2‖ ∂P = cov X P t t := by
    refine integral_congr_ae (.of_forall fun ω => ?_)
    simp only [Function.uncurry_apply_pair]
    rw [Real.norm_of_nonneg (sq_nonneg _), sq]
  simp_rw [h1]
  have hc : Continuous fun t => cov X P t t :=
    hcov.comp (continuous_id.prodMk continuous_id : Continuous fun t : T => (t, t))
  exact hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

/-- The coefficient `∫ X_t g(t) dμ(t)` is square integrable. -/
theorem memLp_coeff {g : T → ℝ} (hg : MemLp g 2 μ) : MemLp (fun ω => ∫ t, X t ω * g t ∂μ) 2 P := by
  have hXL := memLp_process (μ := μ) hX hL2 hcov
  have hm : AEStronglyMeasurable (fun ω => ∫ t, X t ω * g t ∂μ) P := by
    have h1 : AEStronglyMeasurable (fun p : Ω × T => X p.2 p.1 * g p.2) (P.prod μ) :=
      (hX.comp measurable_swap).aestronglyMeasurable.mul hg.aestronglyMeasurable.comp_snd
    exact h1.integral_prod_right'
  refine (memLp_two_iff_integrable_sq hm).2 ?_
  have h2 : Integrable (fun p : Ω × T => X p.2 p.1 ^ 2) (P.prod μ) := by
    have := (hXL.integrable_sq).swap
    exact this
  refine Integrable.mono' (h2.integral_prod_left.mul_const (∫ t, g t ^ 2 ∂μ)) (hm.pow 2) ?_
  filter_upwards [h2.prod_right_ae] with ω hω
  rw [Real.norm_of_nonneg (sq_nonneg _)]
  exact cauchy_schwarz ((memLp_two_iff_integrable_sq (by
    exact (hX.comp (measurable_id.prodMk measurable_const)).aestronglyMeasurable)).2 hω) hg

/-- Fubini's theorem for the coefficients. -/
theorem integral_mul_coeff {g : T → ℝ} (hg : MemLp g 2 μ) {W : Ω → ℝ} (hW : MemLp W 2 P) :
    ∫ ω, W ω * ∫ t, X t ω * g t ∂μ ∂P = ∫ t, (∫ ω, W ω * X t ω ∂P) * g t ∂μ := by
  have hXL := memLp_process (μ := μ) hX hL2 hcov
  have h1 : MemLp (fun p : T × Ω => g p.1 * W p.2) 2 (μ.prod P) := by
    refine (memLp_two_iff_integrable_sq (hg.aestronglyMeasurable.comp_fst.mul hW.aestronglyMeasurable.comp_snd)).2 ?_
    have := hg.integrable_sq.mul_prod hW.integrable_sq
    refine this.congr (.of_forall fun p => ?_)
    simp only [Pi.mul_apply]; ring
  have h2 : Integrable (fun p : T × Ω => W p.2 * (X p.1 p.2 * g p.1)) (μ.prod P) := by
    refine (hXL.integrable_mul h1).congr (.of_forall fun p => ?_)
    simp only [Pi.mul_apply, Function.uncurry]; ring
  simp_rw [← integral_const_mul, ← integral_mul_const]
  rw [integral_integral_swap (f := fun ω t => W ω * (X t ω * g t)) h2.swap]
  simp only [mul_assoc]

theorem integral_coeff {g : T → ℝ} (hg : MemLp g 2 μ) (hmean : ∀ t, ∫ ω, X t ω ∂P = 0) :
    ∫ ω, ∫ t, X t ω * g t ∂μ ∂P = 0 := by
  have h := integral_mul_coeff (μ := μ) hX hL2 hcov hg (W := fun _ => 1) (memLp_const 1)
  simpa [hmean] using h

end

theorem cov_posSemidef {X : T → Ω → ℝ} (hL2 : ∀ t, MemLp (X t) 2 P) :
    Mercer.IsPosSemidefKernel (𝕜 := ℝ) (cov X P) := by
  refine ⟨fun x y => ?_, fun n x c => ?_⟩
  · simp only [cov, conj_trivial]
    exact integral_congr_ae (.of_forall fun ω => mul_comm _ _)
  · have hi (i j : Fin n) : Integrable (fun ω => c i * c j * (X (x i) ω * X (x j) ω)) P :=
      ((hL2 _).integrable_mul (hL2 _)).const_mul _
    have h1 : ∑ i, ∑ j, c i * c j * cov X P (x i) (x j) = ∫ ω, (∑ i, c i * X (x i) ω) ^ 2 ∂P := by
      have h2 (ω : Ω) : (∑ i, c i * X (x i) ω) ^ 2 = ∑ i, ∑ j, c i * c j * (X (x i) ω * X (x j) ω) := by
        rw [sq, Finset.sum_mul_sum]
        exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
      simp_rw [h2]
      rw [integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hi i j]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [integral_finsetSum _ fun j _ => hi i j]
      exact Finset.sum_congr rfl fun j _ => by rw [integral_const_mul]; rfl
    simp only [conj_trivial, RCLike.re_to_real]
    rw [h1]; exact integral_nonneg fun _ => sq_nonneg _

/-- Q2046647, **Karhunen–Loève theorem**: let `X_t`, `t ∈ T`, be a centred, square integrable and (jointly)
measurable real process with continuous covariance function `K(s,t) = E X_s X_t`, where `T` is a compact space with a
finite Borel measure `μ` which is positive on nonempty open sets (for example `T = [a, b]` with Lebesgue measure).
Then `L²(μ)` has an orthonormal basis `b_i` of eigenfunctions of the integral operator with the kernel `K`, with
eigenvalues `l_i ≥ 0` and continuous representatives `e_i` of the `b_i` with `l_i ≠ 0`, such that the random variables
`Z_i = ∫ X_t b_i(t) dμ(t)` are square integrable, centred and uncorrelated with `E Z_i² = l_i`, and
`X_t = ∑ Z_i e_i(t)`, where the series converges in mean square, uniformly in `t`.
(If `l_i = 0`, then `Z_i = 0` almost surely and the corresponding term plays no role.) -/
theorem karhunen_loeve [μ.IsOpenPosMeasure] {X : T → Ω → ℝ} (hX : Measurable (Function.uncurry X))
    (hL2 : ∀ t, MemLp (X t) 2 P) (hmean : ∀ t, ∫ ω, X t ω ∂P = 0)
    (hcov : Continuous fun p : T × T => ∫ ω, X p.1 ω * X p.2 ω ∂P) :
    ∃ (ι : Type u) (b : HilbertBasis ι ℝ (Lp ℝ 2 μ)) (l : ι → ℝ) (e : ι → C(T, ℝ)) (Z : ι → Ω → ℝ),
      (∀ i, 0 ≤ l i) ∧
      (∀ i, ∀ᵐ s ∂μ, ∫ t, (∫ ω, X s ω * X t ω ∂P) * b i t ∂μ = l i * b i s) ∧
      (∀ i, l i ≠ 0 → b i =ᵐ[μ] e i) ∧
      (∀ i ω, Z i ω = ∫ t, X t ω * b i t ∂μ) ∧
      (∀ i, MemLp (Z i) 2 P) ∧ (∀ i, ∫ ω, Z i ω ∂P = 0) ∧
      (∀ i, ∫ ω, Z i ω ^ 2 ∂P = l i) ∧ (∀ i j, i ≠ j → ∫ ω, Z i ω * Z j ω ∂P = 0) ∧
      TendstoUniformly (fun (s : Finset ι) (t : T) => ∫ ω, (X t ω - ∑ i ∈ s, Z i ω * e i t) ^ 2 ∂P)
        (fun _ => 0) atTop := by
  have hcov' : Continuous fun p : T × T => cov X P p.1 p.2 := hcov
  obtain ⟨ι, b, l, e, hl, hb, hbe, he, hsum, -, hunif⟩ := Mercer.mercer (𝕜 := ℝ) μ hcov' (cov_posSemidef hL2)
  simp only [RCLike.ofReal_real_eq_id, id] at hb he
  have hbL (i : ι) : MemLp (b i) 2 μ := Lp.memLp _
  set Z : ι → Ω → ℝ := fun i ω => ∫ t, X t ω * b i t ∂μ with hZ
  have hZL (i : ι) : MemLp (Z i) 2 P := memLp_coeff hX hL2 hcov' (hbL i)
  have hXZ (t : T) (i : ι) : ∫ ω, X t ω * Z i ω ∂P = ∫ s, cov X P t s * b i s ∂μ :=
    integral_mul_coeff hX hL2 hcov' (hbL i) (hL2 t)
  have hZZ (i j : ι) : ∫ ω, Z i ω * Z j ω ∂P = l i * ∫ t, b i t * b j t ∂μ := by
    have h1 := integral_mul_coeff (μ := μ) hX hL2 hcov' (hbL j) (hZL i)
    rw [show ∫ ω, Z i ω * Z j ω ∂P = ∫ ω, Z i ω * ∫ t, X t ω * b j t ∂μ ∂P from rfl, h1, ← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [hb i] with t ht
    have h2 : ∫ ω, Z i ω * X t ω ∂P = l i * b i t := by
      rw [← ht]
      simp_rw [mul_comm (Z i _)]
      exact hXZ t i
    rw [h2, mul_assoc]
  have hbb (i j : ι) : ∫ t, b i t * b j t ∂μ = inner ℝ (b i) (b j) := by
    rw [L2.inner_def]
    exact integral_congr_ae (.of_forall fun t => by simp [mul_comm])
  have hZ2 (i : ι) : ∫ ω, Z i ω ^ 2 ∂P = l i := by
    simp_rw [sq]
    rw [hZZ, hbb, real_inner_self_eq_norm_sq, b.orthonormal.1 i]; simp
  have hZ0 (i j : ι) (hij : i ≠ j) : ∫ ω, Z i ω * Z j ω ∂P = 0 := by
    rw [hZZ, hbb, b.orthonormal.2 hij, mul_zero]
  have hXZ' (t : T) (i : ι) : ∫ ω, X t ω * Z i ω ∂P = l i * e i t := by
    by_cases hi : l i = 0
    · have h1 := cauchy_schwarz (hL2 t) (hZL i)
      rw [hZ2, hi, mul_zero] at h1
      rw [hi, zero_mul]
      exact pow_eq_zero_iff two_ne_zero |>.1 (le_antisymm h1 (sq_nonneg _))
    · rw [hXZ, ← he i hi t]
      refine integral_congr_ae ?_
      filter_upwards [hbe i hi] with s hs
      rw [hs]
  refine ⟨ι, b, l, e, Z, hl, hb, hbe, fun _ _ => rfl, hZL, fun i => ?_, hZ2, hZ0, ?_⟩
  · exact integral_coeff hX hL2 hcov' (hbL i) hmean
  · -- the error is the remainder of Mercer's series on the diagonal
    have herr (s : Finset ι) (t : T) : ∫ ω, (X t ω - ∑ i ∈ s, Z i ω * e i t) ^ 2 ∂P =
        cov X P t t - ∑ i ∈ s, l i * e i t * e i t := by
      classical
      have hi1 : Integrable (fun ω => X t ω * X t ω) P := (hL2 t).integrable_mul (hL2 t)
      have hi2 (i : ι) : Integrable (fun ω => 2 * e i t * (X t ω * Z i ω)) P :=
        ((hL2 t).integrable_mul (hZL i)).const_mul _
      have hi3 (i j : ι) : Integrable (fun ω => e i t * e j t * (Z i ω * Z j ω)) P :=
        ((hZL i).integrable_mul (hZL j)).const_mul _
      have h1 (ω : Ω) : (X t ω - ∑ i ∈ s, Z i ω * e i t) ^ 2 = X t ω * X t ω -
          ∑ i ∈ s, 2 * e i t * (X t ω * Z i ω) + ∑ i ∈ s, ∑ j ∈ s, e i t * e j t * (Z i ω * Z j ω) := by
        have h2 : (∑ i ∈ s, Z i ω * e i t) * (∑ i ∈ s, Z i ω * e i t) =
            ∑ i ∈ s, ∑ j ∈ s, e i t * e j t * (Z i ω * Z j ω) := by
          rw [Finset.sum_mul_sum]
          exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
        have h3 : 2 * X t ω * (∑ i ∈ s, Z i ω * e i t) = ∑ i ∈ s, 2 * e i t * (X t ω * Z i ω) := by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun i _ => by ring
        rw [← h2, ← h3]; ring
      simp_rw [h1]
      have e1 := integral_add (hi1.sub (integrable_finsetSum s fun i _ => hi2 i))
          (integrable_finsetSum s fun i _ => integrable_finsetSum s fun j _ => hi3 i j)
      simp only [Pi.sub_apply] at e1
      rw [e1, integral_sub hi1 (integrable_finsetSum _ fun i _ => hi2 i),
        integral_finsetSum _ fun i _ => hi2 i,
        integral_finsetSum _ fun i _ => integrable_finsetSum _ fun j _ => hi3 i j]
      have h4 : ∑ i ∈ s, ∫ ω, 2 * e i t * (X t ω * Z i ω) ∂P = 2 * ∑ i ∈ s, l i * e i t * e i t := by
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [integral_const_mul, hXZ']; ring
      have h5 : ∑ i ∈ s, ∫ ω, ∑ j ∈ s, e i t * e j t * (Z i ω * Z j ω) ∂P = ∑ i ∈ s, l i * e i t * e i t := by
        refine Finset.sum_congr rfl fun i hi => ?_
        rw [integral_finsetSum _ fun j _ => hi3 i j, Finset.sum_eq_single i]
        · rw [integral_const_mul]
          have := hZ2 i
          simp_rw [sq] at this
          rw [this]; ring
        · intro j _ hj
          rw [integral_const_mul, hZ0 i j hj.symm, mul_zero]
        · exact fun h => absurd hi h
      rw [h4, h5]
      show cov X P t t - _ + _ = _
      ring
    simp_rw [herr]
    rw [Metric.tendstoUniformly_iff] at hunif ⊢
    intro ε hε
    filter_upwards [hunif ε hε] with s hs t
    have := hs (t, t)
    simp only [conj_trivial, RCLike.ofReal_real_eq_id, id] at this
    rw [dist_comm, Real.dist_eq, sub_zero]
    rwa [Real.dist_eq] at this

/-- The conditions on the measure space are satisfied by `[a, b]` with Lebesgue measure, if `a < b`. -/
theorem interval_conditions {a b : ℝ} (hab : a < b) :
    IsFiniteMeasure ((volume : Measure ℝ).comap (Subtype.val : Set.Icc a b → ℝ)) ∧
      ((volume : Measure ℝ).comap (Subtype.val : Set.Icc a b → ℝ)).IsOpenPosMeasure := by
  have he : MeasurableEmbedding (Subtype.val : Set.Icc a b → ℝ) := .subtype_coe measurableSet_Icc
  refine ⟨⟨?_⟩, ⟨fun U hU hne => ?_⟩⟩
  · rw [he.comap_apply]
    exact (measure_mono (by rintro _ ⟨x, -, rfl⟩; exact x.2)).trans_lt (isCompact_Icc (a := a) (b := b)).measure_lt_top
  · obtain ⟨V, hV, rfl⟩ := isOpen_induced_iff.1 hU
    obtain ⟨x, hx⟩ := hne
    have hcl : (x : ℝ) ∈ closure (Set.Ioo a b) := by rw [closure_Ioo hab.ne]; exact x.2
    have h1 : (V ∩ Set.Ioo a b).Nonempty := mem_closure_iff.1 hcl V hV hx
    rw [he.comap_apply]
    refine ((hV.inter isOpen_Ioo).measure_pos volume h1 |>.trans_le (measure_mono ?_)).ne'
    exact fun y hy => ⟨⟨y, Set.Ioo_subset_Icc_self hy.2⟩, hy.1, rfl⟩

end Thousand.KarhunenLoeve
