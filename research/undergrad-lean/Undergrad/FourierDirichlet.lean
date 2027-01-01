import Mathlib

/-!
# Dirichlet's theorem on the pointwise convergence of Fourier series

Entry 98 of the undergraduate list. The proof divides by `e₁ - 1` and telescopes, so that it only
uses the Riemann-Lebesgue lemma.
-/

open MeasureTheory Set Filter Topology FourierTransform
open AddCircle (haarAddCircle)
open scoped ComplexConjugate

namespace Undergrad.Dirichlet

variable {T : ℝ} [hT : Fact (0 < T)]

/-- The Riemann-Lebesgue lemma for Fourier coefficients. -/
lemma tendsto_fourierCoeff (h : AddCircle T → ℂ) :
    Tendsto (AddCircle.fourierCoeff h) cofinite (𝓝 0) := by
  have hT0 : T ≠ 0 := hT.out.ne'
  have h1 : ∀ n : ℤ, AddCircle.fourierCoeff h n =
      (1 / T) • 𝓕 ((Ioc 0 T).indicator fun t : ℝ => h t) (n * T⁻¹) := by
    intro n
    rw [AddCircle.fourierCoeff_eq_intervalIntegral h n 0, zero_add,
      intervalIntegral.integral_of_le hT.out.le, Real.fourier_real_eq_integral_exp_smul,
      ← integral_indicator measurableSet_Ioc]
    congr 1
    refine integral_congr_ae (ae_of_all _ fun t => ?_)
    by_cases ht : t ∈ Ioc 0 T
    · simp only [indicator_of_mem ht, AddCircle.fourier_coe_apply]
      congr 2
      have : (T : ℂ) ≠ 0 := by exact_mod_cast hT0
      push_cast; field_simp
    · simp only [indicator_of_notMem ht, smul_zero]
  have h2 : Tendsto (fun n : ℤ => (n : ℝ) * T⁻¹) cofinite (cocompact ℝ) :=
    (Homeomorph.mulRight₀ T⁻¹ (inv_ne_zero hT0)).isClosedEmbedding.tendsto_cocompact.comp
      Int.tendsto_coe_cofinite
  have h3 := ((Real.zero_at_infty_fourier ((Ioc 0 T).indicator fun t : ℝ => h t)).comp
    h2).const_smul (1 / T)
  rw [smul_zero] at h3
  exact h3.congr fun n => (h1 n).symm

lemma integrableOn_point (f : ℝ → ℂ) (x : ℝ) : IntegrableOn f {x} := by
  rw [IntegrableOn, Measure.restrict_eq_zero.2 Real.volume_singleton]
  exact integrable_zero_measure

lemma ae_ne_zero : ∀ᵐ t ∂(haarAddCircle (T := T)), t ≠ 0 := by
  rw [ae_iff]
  simp

lemma fourier_one_ne {t : AddCircle T} (ht : t ≠ 0) : AddCircle.fourier 1 t - 1 ≠ 0 := by
  intro h
  apply ht
  rw [AddCircle.fourier_one, sub_eq_zero] at h
  refine AddCircle.injective_toCircle hT.out.ne' ?_
  rw [AddCircle.toCircle_zero]
  exact Subtype.ext h

lemma integral_fourier (n : ℤ) :
    ∫ t : AddCircle T, AddCircle.fourier n t ∂haarAddCircle = if n = 0 then 1 else 0 := by
  have h := orthonormal_iff_ite.1 (AddCircle.orthonormal_fourier (T := T)) 0 n
  rw [ContinuousMap.inner_toLp] at h
  simpa [eq_comm] using h

/-- If `(g - s) / (e₁ - 1)` is integrable, the Fourier series of `g` converges to `s` at `0`. -/
lemma tendsto_sum_coeff {g : AddCircle T → ℂ} (s : ℂ)
    (h : Integrable (fun t => (g t - s) / (AddCircle.fourier 1 t - 1)) haarAddCircle) :
    Tendsto (fun N : ℕ => ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourierCoeff g n) atTop
      (𝓝 s) := by
  set H := fun t : AddCircle T => (g t - s) / (AddCircle.fourier 1 t - 1)
  have hc : ∀ n : ℤ, AddCircle.fourierCoeff g n =
      (if n = 0 then s else 0) +
        (AddCircle.fourierCoeff H (n - 1) - AddCircle.fourierCoeff H n) := by
    intro n
    have e1 : ∫ t : AddCircle T, AddCircle.fourier (-n) t * s ∂haarAddCircle =
        if n = 0 then s else 0 := by
      rw [integral_mul_const, integral_fourier]; simp
    have i1 : Integrable (fun t : AddCircle T => AddCircle.fourier (-n) t * s) haarAddCircle := by
      simpa only [smul_eq_mul] using (integrable_const (μ := haarAddCircle (T := T)) s).fourier_smul (-n)
    rw [AddCircle.fourierCoeff, AddCircle.fourierCoeff, AddCircle.fourierCoeff, ← e1,
      ← integral_sub (h.fourier_smul _) (h.fourier_smul _),
      ← integral_add i1 (by exact (h.fourier_smul _).sub (h.fourier_smul _))]
    refine integral_congr_ae ?_
    filter_upwards [ae_ne_zero] with t ht
    have h1 := fourier_one_ne ht
    have h2 : AddCircle.fourier (-(n - 1)) t =
        AddCircle.fourier (-n) t * AddCircle.fourier 1 t := by
      rw [← AddCircle.fourier_add]; congr 2; ring
    simp only [smul_eq_mul, h2, H]
    field_simp
    ring
  have hsum : ∀ N : ℕ, ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourierCoeff g n =
      s + (AddCircle.fourierCoeff H (-(N : ℤ) - 1) - AddCircle.fourierCoeff H N) := by
    intro N
    induction N with
    | zero => simp [hc 0]
    | succ N ih =>
      have h : Finset.Icc (-((N + 1 : ℕ) : ℤ)) ((N + 1 : ℕ) : ℤ) =
          insert ((N : ℤ) + 1) (insert (-((N : ℤ) + 1)) (Finset.Icc (-(N : ℤ)) N)) := by
        ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; push_cast; omega
      have n1 : (N : ℤ) + 1 ≠ 0 := by omega
      have n2 : -((N : ℤ) + 1) ≠ 0 := by omega
      rw [h, Finset.sum_insert, Finset.sum_insert, ih, hc ((N : ℤ) + 1), hc (-((N : ℤ) + 1)),
        ite_eq_right n1, ite_eq_right n2, add_sub_cancel_right,
        show (-((N : ℤ) + 1)) = -(N : ℤ) - 1 by ring]
      · push_cast
        rw [show (-((N : ℤ) + 1)) = -(N : ℤ) - 1 by ring]
        ring
      · simp
      · simp only [Finset.mem_insert, Finset.mem_Icc]; omega
  have t1 : Tendsto (fun N : ℕ => (-(N : ℤ) - 1)) atTop cofinite := by
    rw [← Nat.cofinite_eq_atTop]
    exact Function.Injective.tendsto_cofinite fun a b hab => by simpa using hab
  have t2 : Tendsto (fun N : ℕ => (N : ℤ)) atTop cofinite := by
    rw [← Nat.cofinite_eq_atTop]
    exact Function.Injective.tendsto_cofinite Nat.cast_injective
  have := (((tendsto_fourierCoeff H).comp t1).sub ((tendsto_fourierCoeff H).comp t2)).const_add s
  rw [sub_zero, add_zero] at this
  exact this.congr fun N => (hsum N).symm

/-- The symmetric partial sums of the Fourier series of `F` at `x` are those at `0` of the
symmetrisation of `F` about `x`. -/
lemma partialSum_eq {F : AddCircle T → ℂ} (hF : Integrable F haarAddCircle) (x : AddCircle T)
    (N : ℕ) :
    ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourierCoeff F n * AddCircle.fourier n x =
      ∑ n ∈ Finset.Icc (-(N : ℤ)) N,
        AddCircle.fourierCoeff (fun t => (F (x + t) + F (x - t)) / 2) n := by
  have hm : ∀ (n : ℤ) (a b : AddCircle T), AddCircle.fourier n (a + b) =
      AddCircle.fourier n a * AddCircle.fourier n b := fun n a b => by
    rw [AddCircle.fourier_apply, AddCircle.fourier_apply, AddCircle.fourier_apply, zsmul_add,
      AddCircle.toCircle_add, Circle.coe_mul]
  have hneg : ∀ (n : ℤ) (a : AddCircle T), AddCircle.fourier (-n) (-a) =
      AddCircle.fourier n a := fun n a => by
    rw [AddCircle.fourier_apply, AddCircle.fourier_apply, neg_zsmul, zsmul_neg, neg_neg]
  have h1 : ∀ n : ℤ, ∫ t, AddCircle.fourier (-n) t * F (x + t) ∂haarAddCircle =
      AddCircle.fourierCoeff F n * AddCircle.fourier n x := by
    intro n
    rw [AddCircle.fourierCoeff, ← integral_mul_const,
      ← integral_add_left_eq_self (μ := haarAddCircle)
        (fun t => AddCircle.fourier (-n) t • F t * AddCircle.fourier n x) x]
    refine integral_congr_ae (ae_of_all _ fun t => ?_)
    have : AddCircle.fourier (-n) x * AddCircle.fourier n x = 1 := by
      rw [← AddCircle.fourier_add, neg_add_cancel, AddCircle.fourier_zero]
    simp only [hm, smul_eq_mul]
    linear_combination (-AddCircle.fourier (-n) t * F (x + t)) * this
  have h2 : ∀ n : ℤ, ∫ t, AddCircle.fourier (-n) t * F (x - t) ∂haarAddCircle =
      AddCircle.fourierCoeff F (-n) * AddCircle.fourier (-n) x := by
    intro n
    rw [← h1, neg_neg, ← integral_neg_eq_self (μ := haarAddCircle)]
    refine integral_congr_ae (ae_of_all _ fun t => ?_)
    simp only [hneg, sub_neg_eq_add]
  have i1 : ∀ n : ℤ, Integrable (fun t => AddCircle.fourier (-n) t * F (x + t)) haarAddCircle :=
    fun n => (hF.comp_add_left x).fourier_smul (-n)
  have i2 : ∀ n : ℤ, Integrable (fun t => AddCircle.fourier (-n) t * F (x - t)) haarAddCircle :=
    fun n => (hF.comp_sub_left x).fourier_smul (-n)
  have h3 : ∀ n : ℤ, AddCircle.fourierCoeff (fun t => (F (x + t) + F (x - t)) / 2) n =
      (AddCircle.fourierCoeff F n * AddCircle.fourier n x +
        AddCircle.fourierCoeff F (-n) * AddCircle.fourier (-n) x) / 2 := by
    intro n
    rw [← h1, ← h2, ← integral_add (i1 n) (i2 n), ← integral_div, AddCircle.fourierCoeff]
    refine integral_congr_ae (ae_of_all _ fun t => ?_)
    simp only [smul_eq_mul]; ring
  have h4 : ∑ n ∈ Finset.Icc (-(N : ℤ)) N,
      AddCircle.fourierCoeff F (-n) * AddCircle.fourier (-n) x =
      ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourierCoeff F n * AddCircle.fourier n x := by
    refine Finset.sum_equiv (Equiv.neg ℤ) (fun n => ?_) (fun n _ => rfl)
    simp only [Finset.mem_Icc, Equiv.neg_apply]; omega
  simp only [h3]
  rw [← Finset.sum_div, Finset.sum_add_distrib, h4]
  ring

lemma norm_fourier_one_sub {t : ℝ} (ht : |t| ≤ T / 2) :
    4 / T * |t| ≤ ‖AddCircle.fourier 1 (t : AddCircle T) - 1‖ := by
  have hT0 : 0 < T := hT.out
  have hpi := Real.pi_pos
  have h1 : AddCircle.fourier 1 (t : AddCircle T) =
      Complex.exp (Complex.I * ((2 * Real.pi * t / T : ℝ) : ℂ)) := by
    rw [AddCircle.fourier_coe_apply]; congr 1; push_cast; ring
  rw [h1, Complex.norm_exp_I_mul_ofReal_sub_one, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs]
  have e : |2 * Real.pi * t / T / 2| = Real.pi / T * |t| := by
    rw [show 2 * Real.pi * t / T / 2 = Real.pi / T * t by ring, abs_mul, abs_of_pos (by positivity)]
  have h2 : |2 * Real.pi * t / T / 2| ≤ Real.pi / 2 := by
    rw [e]
    calc Real.pi / T * |t| ≤ Real.pi / T * (T / 2) := by gcongr
      _ = Real.pi / 2 := by field_simp
  have h3 := Real.mul_abs_le_abs_sin h2
  rw [e] at h3
  rw [abs_two]
  calc 4 / T * |t| = 2 * (2 / Real.pi * (Real.pi / T * |t|)) := by field_simp; ring
    _ ≤ _ := by gcongr

/-- **Dini's criterion** on the circle. -/
lemma dini_circle {F : AddCircle T → ℂ} (hF : Integrable F haarAddCircle) (x : ℝ) (s : ℂ)
    {δ : ℝ} (hδ : 0 < δ) (h : IntegrableOn
      (fun t : ℝ => (F ((x + t : ℝ)) + F ((x - t : ℝ)) - 2 * s) / t) (Ioc 0 δ)) :
    Tendsto (fun N : ℕ => ∑ n ∈ Finset.Icc (-(N : ℤ)) N,
      AddCircle.fourierCoeff F n * AddCircle.fourier n (x : AddCircle T)) atTop (𝓝 s) := by
  have hT0 : 0 < T := hT.out
  set g : AddCircle T → ℂ := fun t => (F (x + t) + F (x - t)) / 2 with hgdef
  have hg : Integrable g haarAddCircle :=
    ((hF.comp_add_left (x : AddCircle T)).add (hF.comp_sub_left (x : AddCircle T))).div_const 2
  simp only [partialSum_eq hF]
  refine tendsto_sum_coeff s ?_
  have hvol : ∀ G : AddCircle T → ℂ, Integrable G haarAddCircle ↔ Integrable G := fun G => by
    rw [← memLp_one_iff_integrable, ← memLp_one_iff_integrable, memLp_haarAddCircle_iff]
  have hg' : Integrable g := (hvol g).1 hg
  have mp := AddCircle.measurePreserving_mk T (-(T / 2))
  have hE : -(T / 2) + T = T / 2 := by ring
  rw [hE] at mp
  have hgR : IntegrableOn (fun t : ℝ => g t) (Ioc (-(T / 2)) (T / 2)) :=
    (mp.integrable_comp hg'.1).2 hg'
  have hm : AEStronglyMeasurable (fun t => (g t - s) / (AddCircle.fourier 1 t - 1))
      (volume : Measure (AddCircle T)) := by
    refine (hg'.1.sub aestronglyMeasurable_const).div₀ ?_
    exact (by fun_prop : Continuous fun t : AddCircle T =>
      AddCircle.fourier 1 t - 1).aestronglyMeasurable
  rw [hvol, ← mp.integrable_comp hm]
  -- the function `k t = (g t - s) / t`
  set k : ℝ → ℂ := fun t => (g t - s) / t with hk
  have hk1 : IntegrableOn k (Ioc 0 δ) := by
    refine (h.div_const 2).congr (ae_of_all _ fun t => ?_)
    simp only [hk, hgdef, AddCircle.coe_add, AddCircle.coe_sub]
    ring
  have hk2 : IntegrableOn k (Ioc δ (T / 2)) := by
    have h0 : IntegrableOn (fun t : ℝ => g t - s) (Ioc δ (T / 2)) :=
      (hgR.mono_set (Ioc_subset_Ioc_left (by linarith))).sub (integrableOn_const (by simp))
    have : IntegrableOn (fun t : ℝ => ((t : ℂ))⁻¹ * (g t - s)) (Ioc δ (T / 2)) := by
      refine h0.bdd_mul (c := δ⁻¹) ?_ ?_
      · exact (Complex.measurable_ofReal.inv).aestronglyMeasurable
      · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
        rw [norm_inv, Complex.norm_real, Real.norm_of_nonneg (hδ.trans ht.1).le]
        exact inv_anti₀ hδ ht.1.le
    exact this.congr (ae_of_all _ fun t => by simp only [hk]; ring)
  have hk3 : IntegrableOn k (Ioc 0 (T / 2)) :=
    (hk1.union hk2).mono_set Ioc_subset_Ioc_union_Ioc
  have hkodd : ∀ t : ℝ, k (-t) = -k t := fun t => by
    simp only [hk, hgdef]
    rw [AddCircle.coe_neg, Complex.ofReal_neg, sub_neg_eq_add, ← sub_eq_add_neg,
      add_comm (F (↑x - ↑t)), div_neg]
  have hk4 : IntegrableOn k (Ico (-(T / 2)) 0) := by
    have := hk3.neg
    have h5 : IntegrableOn (fun t => k (-t)) (Ioc 0 (T / 2)) :=
      this.congr (ae_of_all _ fun t => (hkodd t).symm)
    refine ((Measure.measurePreserving_neg volume).integrableOn_comp_preimage
      (Homeomorph.neg ℝ).measurableEmbedding).1 ?_
    have hs : Neg.neg ⁻¹' Ico (-(T / 2)) 0 = Ioc 0 (T / 2) := by
     ext t
     change (-(T / 2) ≤ -t ∧ -t < 0) ↔ (0 < t ∧ t ≤ T / 2)
     constructor <;> rintro ⟨h1, h2⟩ <;> constructor <;> linarith
    rw [hs]; exact h5
  have hk5 : IntegrableOn k (Ioc (-(T / 2)) (T / 2)) := by
    refine ((hk4.union (integrableOn_point k 0)).union hk3).mono_set
      fun t ht => ?_
    rcases lt_trichotomy t 0 with h | h | h
    · exact Or.inl (Or.inl ⟨ht.1.le, h⟩)
    · exact Or.inl (Or.inr h)
    · exact Or.inr ⟨h, ht.2⟩
  refine (hk5.const_mul ((T / 4 : ℝ) : ℂ)).mono (hm.comp_measurePreserving mp) ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioc,
    ae_restrict_of_ae (compl_mem_ae_iff.2 (Real.volume_singleton (a := 0)))] with t ht h0
  have h0 : t ≠ 0 := h0
  have ht' : |t| ≤ T / 2 := abs_le.2 ⟨ht.1.le, ht.2⟩
  have hpos : 0 < |t| := abs_pos.2 h0
  have h6 := norm_fourier_one_sub ht'
  simp only [Function.comp, hk, norm_mul, norm_div, Complex.norm_real, Real.norm_eq_abs]
  rw [abs_of_pos hT0, show |(4 : ℝ)| = 4 by norm_num]
  calc ‖g t - s‖ / ‖AddCircle.fourier 1 (t : AddCircle T) - 1‖
      ≤ ‖g t - s‖ / (4 / T * |t|) := by gcongr
    _ = T / 4 * (‖g t - s‖ / |t|) := by field_simp

/-- The Fourier partial sum `S_N f(x) = ∑_{|n| ≤ N} cₙ(f) exp (2πi n x / T)` of a `T`-periodic
function `f` on `ℝ`; `cₙ(f) = T⁻¹ ∫₀ᵀ f(t) exp (-2πi n t / T) dt`. -/
noncomputable def partialSum {f : ℝ → ℂ} (hf : Function.Periodic f T) (N : ℕ) (x : ℝ) : ℂ :=
  ∑ n ∈ Finset.Icc (-(N : ℤ)) N,
    AddCircle.fourierCoeff hf.lift n * Complex.exp (2 * Real.pi * Complex.I * n * x / T)

/-- Entry 98, **Dini's criterion**: let `f` be `T`-periodic and integrable over a period. If
`t ↦ (f(x + t) + f(x - t) - 2s) / t` is integrable near `0⁺`, then the Fourier series of `f`
converges to `s` at `x`. -/
theorem dini {f : ℝ → ℂ} (hf : Function.Periodic f T) (hi : IntegrableOn f (Ioc 0 T)) (x : ℝ)
    (s : ℂ) {δ : ℝ} (hδ : 0 < δ)
    (h : IntegrableOn (fun t : ℝ => (f (x + t) + f (x - t) - 2 * s) / t) (Ioc 0 δ)) :
    Tendsto (fun N => partialSum hf N x) atTop (𝓝 s) := by
  have hF : Integrable hf.lift (haarAddCircle (T := T)) := by
    rw [← memLp_one_iff_integrable, memLp_haarAddCircle_iff]
    have := (memLp_one_iff_integrable.2 hi)
    have e := MemLp.memLp_liftIoc (T := T) (t := 0) (f := f) (p := 1) (by simpa using this)
    convert e using 1
    ext z
    induction z using QuotientAddGroup.induction_on with
    | H z =>
      obtain ⟨y, hy, hyz⟩ := (AddCircle.coe_image_Ioc_eq T 0).symm ▸ mem_univ (z : AddCircle T)
      change hf.lift (z : AddCircle T) = AddCircle.liftIoc T 0 f (z : AddCircle T)
      rw [← hyz, AddCircle.liftIoc_coe_apply hy]; rfl
  have := dini_circle hF x s hδ h
  simpa only [partialSum, AddCircle.fourier_coe_apply] using this

/-- A function on `ℝ` is **piecewise `C¹`** if near every point `x` it coincides with a `C¹`
function on the left of `x` and with a `C¹` function on the right of `x`. By compactness this is
the usual notion: every bounded interval has a finite subdivision such that on each open piece `f`
is the restriction of a `C¹` function on the closed piece. The values at the division points are
arbitrary. -/
def PiecewiseC1 (f : ℝ → ℂ) : Prop :=
  ∀ x : ℝ, ∃ δ > 0, ∃ g₁ g₂ : ℝ → ℂ, ContDiff ℝ 1 g₁ ∧ ContDiff ℝ 1 g₂ ∧
    (∀ t ∈ Ioo (x - δ) x, f t = g₁ t) ∧ ∀ t ∈ Ioo x (x + δ), f t = g₂ t

lemma PiecewiseC1.locallyIntegrable {f : ℝ → ℂ} (hf : PiecewiseC1 f) : LocallyIntegrable f := by
  intro x
  obtain ⟨δ, hδ, g₁, g₂, h1, h2, e1, e2⟩ := hf x
  refine ⟨Ioo (x - δ) (x + δ), Ioo_mem_nhds (by linarith) (by linarith), ?_⟩
  have i1 : IntegrableOn f (Ioo (x - δ) x) :=
    ((h1.continuous.integrableOn_Icc (a := x - δ) (b := x)).mono_set Ioo_subset_Icc_self).congr_fun
      (fun t ht => (e1 t ht).symm) measurableSet_Ioo
  have i2 : IntegrableOn f (Ioo x (x + δ)) :=
    ((h2.continuous.integrableOn_Icc (a := x) (b := x + δ)).mono_set Ioo_subset_Icc_self).congr_fun
      (fun t ht => (e2 t ht).symm) measurableSet_Ioo
  refine ((i1.union (integrableOn_point f x)).union i2).mono_set
    fun t ht => ?_
  rcases lt_trichotomy t x with h | h | h
  · exact Or.inl (Or.inl ⟨ht.1, h⟩)
  · exact Or.inl (Or.inr h)
  · exact Or.inr ⟨h, ht.2⟩

/-- Entry 98: a piecewise `C¹` function has a left and a right limit at every point. -/
lemma PiecewiseC1.exists_limits {f : ℝ → ℂ} (hp : PiecewiseC1 f) (x : ℝ) :
    ∃ l r : ℂ, Tendsto f (𝓝[<] x) (𝓝 l) ∧ Tendsto f (𝓝[>] x) (𝓝 r) := by
  obtain ⟨δ, hδ, g₁, g₂, h1, h2, e1, e2⟩ := hp x
  refine ⟨g₁ x, g₂ x, ((h1.continuous.tendsto x).mono_left nhdsWithin_le_nhds).congr' ?_,
    ((h2.continuous.tendsto x).mono_left nhdsWithin_le_nhds).congr' ?_⟩
  · filter_upwards [Ioo_mem_nhdsLT (show x - δ < x by linarith)] with t ht using (e1 t ht).symm
  · filter_upwards [Ioo_mem_nhdsGT (show x < x + δ by linarith)] with t ht using (e2 t ht).symm

/-- Entry 98, **Dirichlet's theorem**: let `f` be a `T`-periodic piecewise `C¹` function. At every
point `x`, the Fourier series of `f` converges to `(f(x⁻) + f(x⁺)) / 2`, the half-sum of the left
and right limits `l`, `r` of `f` at `x`. -/
theorem dirichlet {f : ℝ → ℂ} (hf : Function.Periodic f T) (hp : PiecewiseC1 f) (x : ℝ) {l r : ℂ}
    (hl : Tendsto f (𝓝[<] x) (𝓝 l)) (hr : Tendsto f (𝓝[>] x) (𝓝 r)) :
    Tendsto (fun N => partialSum hf N x) atTop (𝓝 ((l + r) / 2)) := by
  have hi : IntegrableOn f (Ioc 0 T) :=
    (hp.locallyIntegrable.integrableOn_isCompact isCompact_Icc).mono_set Ioc_subset_Icc_self
  obtain ⟨δ, hδ, g₁, g₂, h1, h2, e1, e2⟩ := hp x
  have hl' : l = g₁ x := by
    refine tendsto_nhds_unique hl (((h1.continuous.tendsto x).mono_left
      nhdsWithin_le_nhds).congr' ?_)
    filter_upwards [Ioo_mem_nhdsLT (show x - δ < x by linarith)] with t ht using (e1 t ht).symm
  have hr' : r = g₂ x := by
    refine tendsto_nhds_unique hr (((h2.continuous.tendsto x).mono_left
      nhdsWithin_le_nhds).congr' ?_)
    filter_upwards [Ioo_mem_nhdsGT (show x < x + δ by linarith)] with t ht using (e2 t ht).symm
  obtain ⟨K₁, U₁, hU₁, hK₁⟩ := h1.locallyLipschitz x
  obtain ⟨K₂, U₂, hU₂, hK₂⟩ := h2.locallyLipschitz x
  obtain ⟨ε, hε, hεU⟩ := Metric.mem_nhds_iff.1 (inter_mem hU₁ hU₂)
  set η := min (δ / 2) (ε / 2) with hη
  have hη0 : 0 < η := by positivity
  have hη1 : η < δ := (min_le_left _ _).trans_lt (by linarith)
  have hη2 : η < ε := (min_le_right _ _).trans_lt (by linarith)
  refine dini hf hi x _ hη0 ?_
  have hG : IntegrableOn (fun t : ℝ => (g₂ (x + t) + g₁ (x - t) - 2 * ((l + r) / 2)) / t)
      (Ioc 0 η) := by
    refine Measure.integrableOn_of_bounded (M := K₁ + K₂) (by simp) ?_ ?_
    · refine Measurable.aestronglyMeasurable (Measurable.div ?_ Complex.measurable_ofReal)
      have := h1.continuous; have := h2.continuous
      exact (by fun_prop : Continuous fun t : ℝ =>
        g₂ (x + t) + g₁ (x - t) - 2 * ((l + r) / 2)).measurable
    · filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
      have ht0 : 0 < t := ht.1
      have hx : x ∈ U₁ ∩ U₂ := hεU (Metric.mem_ball_self hε)
      have hxp : x + t ∈ U₁ ∩ U₂ := hεU (by
        rw [Metric.mem_ball, Real.dist_eq, add_sub_cancel_left, abs_of_pos ht0]
        linarith [ht.2])
      have hxm : x - t ∈ U₁ ∩ U₂ := hεU (by
        rw [Metric.mem_ball, Real.dist_eq, show x - t - x = -t by ring, abs_neg, abs_of_pos ht0]
        linarith [ht.2])
      have b1 := hK₁.dist_le_mul _ hxm.1 _ hx.1
      have b2 := hK₂.dist_le_mul _ hxp.2 _ hx.2
      rw [dist_eq_norm, Real.dist_eq, show x - t - x = -t by ring, abs_neg, abs_of_pos ht0] at b1
      rw [dist_eq_norm, Real.dist_eq, add_sub_cancel_left, abs_of_pos ht0] at b2
      rw [norm_div, Complex.norm_real, Real.norm_of_nonneg ht0.le, div_le_iff₀ ht0, hl', hr']
      calc ‖g₂ (x + t) + g₁ (x - t) - 2 * ((g₁ x + g₂ x) / 2)‖
          = ‖(g₁ (x - t) - g₁ x) + (g₂ (x + t) - g₂ x)‖ := by congr 1; ring
        _ ≤ _ := (norm_add_le _ _).trans (by linarith)
  refine hG.congr_fun (fun t ht => ?_) measurableSet_Ioc
  have h3 : t < δ := ht.2.trans_lt hη1
  simp only [e1 (x - t) ⟨by linarith, by linarith [ht.1]⟩,
    e2 (x + t) ⟨by linarith [ht.1], by linarith⟩]

/-- Entry 98: at a point of continuity, the Fourier series of a periodic piecewise `C¹` function `f`
converges to `f x`. -/
theorem dirichlet_of_continuousAt {f : ℝ → ℂ} (hf : Function.Periodic f T) (hp : PiecewiseC1 f)
    {x : ℝ} (hx : ContinuousAt f x) : Tendsto (fun N => partialSum hf N x) atTop (𝓝 (f x)) := by
  have := dirichlet hf hp x (hx.tendsto.mono_left nhdsWithin_le_nhds)
    (hx.tendsto.mono_left nhdsWithin_le_nhds)
  rwa [add_self_div_two] at this

end Undergrad.Dirichlet
