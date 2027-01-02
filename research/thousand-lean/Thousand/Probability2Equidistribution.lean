import Mathlib.Analysis.Fourier.AddCircle
import Mathlib.MeasureTheory.Measure.Portmanteau
import Mathlib.Tactic

/-!
# The equidistribution theorem
-/

set_option autoImplicit false

open MeasureTheory Filter Topology Set Finset

namespace Thousand.Equidistribution

variable {α : ℝ}

/-- The circle `ℝ / ℤ`. -/
local notation "𝕋" => AddCircle (1 : ℝ)

instance : IsProbabilityMeasure (volume : Measure 𝕋) := ⟨by rw [AddCircle.measure_univ]; simp⟩

theorem volume_singleton (x : 𝕋) : (volume : Measure 𝕋) {x} = 0 := by
  rw [← (AddCircle.measurePreserving_mk 1 0).measure_preimage
      (measurableSet_singleton x).nullMeasurableSet]
  refine le_antisymm (Measure.restrict_apply_le _ _ |>.trans ?_) zero_le
  obtain ⟨y, rfl⟩ := QuotientAddGroup.mk_surjective x
  refine (Set.Countable.measure_zero ?_ _).le
  refine (Set.countable_range fun n : ℤ => y + n).mono fun z hz => ?_
  obtain ⟨n, hn⟩ := (AddCircle.coe_eq_zero_iff (p := (1 : ℝ)) (x := z - y)).1
    (by rw [AddCircle.coe_sub, sub_eq_zero]; exact hz)
  exact ⟨n, by simp at hn; simp [hn]⟩

theorem measure_finite_zero {s : Set 𝕋} (hs : s.Finite) : (volume : Measure 𝕋) s = 0 := by
  rw [← biUnion_of_singleton s]
  exact (measure_biUnion_null_iff hs.countable).2 fun x _ => volume_singleton x

theorem ne_one (hα : Irrational α) {k : ℤ} (hk : k ≠ 0) : AddCircle.fourier k (α : 𝕋) ≠ 1 := by
  intro h
  rw [AddCircle.fourier_coe_apply, Complex.exp_eq_one_iff] at h
  obtain ⟨n, hn⟩ := h
  have h1 : (k * α : ℂ) = n := by
    have := Complex.two_pi_I_ne_zero
    refine mul_right_cancel₀ this ?_
    rw [← hn]; push_cast; ring
  have h2 : (k : ℝ) * α = n := by exact_mod_cast h1
  exact (hα.intCast_mul hk).ne_int n h2

theorem fourier_nat_mul (k : ℤ) (n : ℕ) :
    AddCircle.fourier k (((n : ℝ) * α : ℝ) : 𝕋) = (AddCircle.fourier k (α : 𝕋)) ^ n := by
  rw [AddCircle.fourier_coe_apply, AddCircle.fourier_coe_apply, ← Complex.exp_nat_mul]
  congr 1; push_cast; ring

/-- The averages along the orbit. -/
noncomputable def avg (α : ℝ) (N : ℕ) (f : 𝕋 → ℂ) : ℂ :=
  (N : ℂ)⁻¹ * ∑ n ∈ Icc 1 N, f (((n : ℝ) * α : ℝ) : 𝕋)

theorem tendsto_avg_fourier (hα : Irrational α) (k : ℤ) :
    Tendsto (fun N => avg α N (AddCircle.fourier k)) atTop (𝓝 (∫ x : 𝕋, AddCircle.fourier k x)) := by
  by_cases hk : k = 0
  · subst hk
    simp only [avg, AddCircle.fourier_zero, sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul, mul_one]
    have : ∫ x : 𝕋, (1 : ℂ) = 1 := by rw [integral_const, probReal_univ, one_smul]
    rw [this]
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_gt_atTop 0] with N hN
    rw [inv_mul_cancel₀ (by exact_mod_cast hN.ne')]
  · set q := AddCircle.fourier k (α : 𝕋) with hq
    have hq1 : q ≠ 1 := ne_one hα hk
    have hqn : ‖q‖ = 1 := by
      have := norm_eq_of_mem_sphere (AddCircle.toCircle (k • (α : 𝕋)))
      rwa [hq, AddCircle.fourier_apply]
    have h0 : ∫ x : 𝕋, AddCircle.fourier k x = 0 := by
      have h1 := integral_add_right_eq_self (μ := (volume : Measure 𝕋)) (AddCircle.fourier k) (α : 𝕋)
      have h2 (x : 𝕋) : AddCircle.fourier k (x + (α : 𝕋)) = AddCircle.fourier k x * q := by
        simp only [hq, AddCircle.fourier_apply, smul_add, AddCircle.toCircle_add, Circle.coe_mul]
      simp only [h2, integral_mul_const] at h1
      have h3 : (∫ x : 𝕋, AddCircle.fourier k x) * (q - 1) = 0 := by rw [mul_sub, h1]; ring
      exact (mul_eq_zero.1 h3).resolve_right (sub_ne_zero.2 hq1)
    rw [h0]
    refine squeeze_zero_norm (a := fun N : ℕ => 2 / ‖q - 1‖ * (N : ℝ)⁻¹) (fun N => ?_) ?_
    · simp only [avg, fourier_nat_mul, ← hq]
      have h1 : ∑ n ∈ Icc 1 N, q ^ n = q * ((q ^ N - 1) / (q - 1)) := by
        rw [← geom_sum_eq hq1, mul_sum]
        simp only [← pow_succ']
        rw [← Finset.sum_image (s := range N) (g := fun n => n + 1) (f := fun n => q ^ n) (by simp)]
        · congr 1; ext n; simp only [Finset.mem_Icc, Finset.mem_image, Finset.mem_range]
          constructor
          · rintro ⟨h1, h2⟩; exact ⟨n - 1, by omega, by omega⟩
          · rintro ⟨m, h1, rfl⟩; omega
      rw [h1, norm_mul, norm_mul, hqn, one_mul, norm_div, norm_inv, Complex.norm_natCast, mul_comm]
      gcongr
      refine (norm_sub_le _ _).trans ?_
      rw [norm_pow, hqn]; norm_num
    · simpa using (tendsto_inv_atTop_zero.comp tendsto_natCast_atTop_atTop).const_mul (2 / ‖q - 1‖)

theorem norm_avg_le (N : ℕ) (f : C(𝕋, ℂ)) : ‖avg α N f‖ ≤ ‖f‖ := by
  rw [avg, norm_mul, norm_inv, Complex.norm_natCast]
  rcases N.eq_zero_or_pos with rfl | hN
  · simp
  · have h1 : ‖∑ n ∈ Icc 1 N, f (((n : ℝ) * α : ℝ) : 𝕋)‖ ≤ N * ‖f‖ := by
      refine (norm_sum_le_of_le _ fun n _ => f.norm_coe_le_norm _).trans ?_
      simp
    have hN' : (0 : ℝ) < N := by exact_mod_cast hN
    rw [inv_mul_le_iff₀ hN']; exact h1

/-- **Weyl's equidistribution** for continuous functions: the averages of `f` over `α, 2α, …, Nα` modulo `1`
tend to the integral of `f`. -/
theorem tendsto_avg (hα : Irrational α) (f : C(𝕋, ℂ)) :
    Tendsto (fun N => avg α N f) atTop (𝓝 (∫ x : 𝕋, f x)) := by
  have hint (g : C(𝕋, ℂ)) : Integrable g (volume : Measure 𝕋) :=
    g.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  let V : Submodule ℂ C(𝕋, ℂ) :=
    { carrier := {g | Tendsto (fun N => avg α N g) atTop (𝓝 (∫ x : 𝕋, g x))}
      add_mem' := fun {g h} hg hh => by
        have := hg.add hh
        simp only [Set.mem_ofPred_eq, ContinuousMap.coe_add, Pi.add_apply]
        rw [integral_add (hint g) (hint h)]
        refine this.congr fun N => ?_
        simp only [avg, Pi.add_apply, sum_add_distrib]; ring
      zero_mem' := by simp [avg]
      smul_mem' := fun c g hg => by
        have := hg.const_mul c
        simp only [Set.mem_ofPred_eq, ContinuousMap.coe_smul, Pi.smul_apply, smul_eq_mul]
        rw [integral_const_mul]
        refine this.congr fun N => ?_
        simp only [avg, Pi.smul_apply, smul_eq_mul, ← mul_sum]; ring }
  have hV : V = ⊤ := by
    have hcl : IsClosed (V : Set C(𝕋, ℂ)) := by
      refine isClosed_of_closure_subset fun g hg => ?_
      refine Metric.tendsto_atTop.2 fun ε hε => ?_
      obtain ⟨h, hh, hgh⟩ := Metric.mem_closure_iff.1 hg (ε / 3) (by linarith)
      obtain ⟨N₀, hN₀⟩ := Metric.tendsto_atTop.1 (show Tendsto _ _ _ from hh) (ε / 3) (by linarith)
      refine ⟨N₀, fun N hN => ?_⟩
      have h1 : dist (avg α N g) (avg α N h) ≤ dist g h := by
        rw [dist_eq_norm, dist_eq_norm]
        have : avg α N g - avg α N h = avg α N ((g - h : C(𝕋, ℂ))) := by
          simp only [avg, ContinuousMap.coe_sub, Pi.sub_apply, sum_sub_distrib]; ring
        rw [this]; exact norm_avg_le N _
      have h2 : dist (∫ x : 𝕋, h x) (∫ x : 𝕋, g x) ≤ dist g h := by
        rw [dist_comm, dist_eq_norm, ← integral_sub (hint g) (hint h), dist_eq_norm]
        refine (norm_integral_le_of_norm_le_const (C := ‖g - h‖)
          (ae_of_all _ fun x => (g - h).norm_coe_le_norm x)).trans ?_
        rw [probReal_univ, mul_one]
      calc dist (avg α N g) _ ≤ dist (avg α N g) (avg α N h) + dist (avg α N h) (∫ x : 𝕋, h x) +
            dist (∫ x : 𝕋, h x) (∫ x : 𝕋, g x) := dist_triangle4 _ _ _ _
        _ < ε := by linarith [hN₀ N hN]
    rw [eq_top_iff, ← AddCircle.span_fourier_closure_eq_top]
    refine Submodule.topologicalClosure_minimal _ (Submodule.span_le.2 ?_) hcl
    rintro _ ⟨k, rfl⟩
    exact tendsto_avg_fourier hα k
  have : f ∈ V := hV ▸ Submodule.mem_top
  exact this

/-- The uniform distribution on the first `N + 1` points of the orbit. -/
noncomputable def empirical (α : ℝ) (N : ℕ) : Measure 𝕋 :=
  ((N + 1 : ℕ) : ENNReal)⁻¹ • ∑ n ∈ Icc 1 (N + 1), Measure.dirac (((n : ℝ) * α : ℝ) : 𝕋)

instance (N : ℕ) : IsProbabilityMeasure (empirical α N) := ⟨by
  simp only [empirical, Measure.smul_apply, Measure.coe_finsetSum, Finset.sum_apply, measure_univ,
    sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul, mul_one, smul_eq_mul]
  exact ENNReal.inv_mul_cancel (by simp) (by simp)⟩

theorem integral_empirical (N : ℕ) (f : 𝕋 → ℂ) :
    ∫ x, f x ∂(empirical α N) = avg α (N + 1) f := by
  rw [empirical, integral_smul_measure, integral_finsetSum_measure fun n _ => integrable_dirac (by simp), avg,
    ENNReal.toReal_inv, ENNReal.toReal_natCast]
  simp only [integral_dirac, Complex.real_smul, Complex.ofReal_inv, Complex.ofReal_natCast]

/-- Q3984052, **equidistribution theorem**: if `α` is irrational, the sequence `α, 2α, 3α, …` is
uniformly distributed modulo `1`: for each interval `I` with end points `0 ≤ a ≤ b ≤ 1` (open, closed or
half open) the proportion of the `n ∈ {1, …, N}` for which the fractional part of `n α` lies in
`I` tends to the length `b - a`. -/
theorem equidistribution (hα : Irrational α) {a b : ℝ} (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 1) {I : Set ℝ}
    (h1 : Set.Ioo a b ⊆ I) (h2 : I ⊆ Set.Icc a b) :
    Tendsto (fun N : ℕ => (Nat.card {n : ℕ | n ∈ Finset.Icc 1 N ∧ Int.fract (n * α) ∈ I} : ℝ) / N) atTop
      (𝓝 (b - a)) := by
  classical
  let M : ℕ → ProbabilityMeasure 𝕋 := fun N => ⟨empirical α N, inferInstance⟩
  let V : ProbabilityMeasure 𝕋 := ⟨volume, inferInstance⟩
  have hM : Tendsto M atTop (𝓝 V) := by
    rw [ProbabilityMeasure.tendsto_iff_forall_integral_tendsto]
    intro f
    let g : C(𝕋, ℂ) := ⟨fun x => (f x : ℂ), by fun_prop⟩
    have h := (tendsto_avg hα g).comp (tendsto_add_atTop_nat 1)
    have h3 := (Complex.continuous_re.tendsto _).comp h
    have e (ρ : Measure 𝕋) : (∫ x, g x ∂ρ).re = ∫ x, f x ∂ρ := by
      show (∫ x, ((f x : ℝ) : ℂ) ∂ρ).re = _
      rw [integral_complex_ofReal, Complex.ofReal_re]
    rw [e] at h3
    refine h3.congr fun N => ?_
    show (avg α (N + 1) g).re = ∫ x, f x ∂(empirical α N)
    rw [← integral_empirical, e]
  set E : Set 𝕋 := (fun x : ℝ => (x : 𝕋)) '' I with hE
  have hfin : ((fun x : ℝ => (x : 𝕋)) '' {a, b}).Finite := (Set.toFinite _).image _
  have hopen : IsOpen ((fun x : ℝ => (x : 𝕋)) '' Set.Ioo a b) :=
    QuotientAddGroup.isOpenMap_coe _ isOpen_Ioo
  have hsplit : (fun x : ℝ => (x : 𝕋)) '' Set.Icc a b ⊆
      (fun x : ℝ => (x : 𝕋)) '' Set.Ioo a b ∪ (fun x : ℝ => (x : 𝕋)) '' {a, b} := by
    rw [← Set.image_union]
    refine image_mono fun x hx => ?_
    rcases hx.1.eq_or_lt with h | h
    · exact Or.inr (Or.inl h.symm)
    · rcases hx.2.eq_or_lt with h' | h'
      · exact Or.inr (Or.inr h')
      · exact Or.inl ⟨h, h'⟩
  have hfr : frontier E ⊆ (fun x : ℝ => (x : 𝕋)) '' {a, b} := by
    intro x hx
    have h3 : x ∈ (fun x : ℝ => (x : 𝕋)) '' Set.Icc a b := by
      refine closure_minimal (image_mono h2) ?_ hx.1
      exact (isCompact_Icc.image (AddCircle.continuous_mk' _)).isClosed
    refine (hsplit h3).resolve_left fun h4 => hx.2 ?_
    exact interior_maximal (image_mono h1) hopen h4
  have hlim := ProbabilityMeasure.tendsto_measure_of_null_frontier_of_tendsto' hM (E := E)
    (measure_mono_null hfr (measure_finite_zero hfin))
  have hint {x y : ℝ} (hxy : (x : 𝕋) = y) : ∃ n : ℤ, x = y + n := by
    obtain ⟨n, hn⟩ := (AddCircle.coe_eq_zero_iff (p := (1 : ℝ)) (x := x - y)).1
      (by rw [AddCircle.coe_sub, sub_eq_zero]; exact hxy)
    exact ⟨n, by simp at hn; linarith⟩
  have hvol : (volume : Measure 𝕋) E = ENNReal.ofReal (b - a) := by
    have h3 : (volume : Measure 𝕋) ((fun x : ℝ => (x : 𝕋)) '' Set.Ioo a b) =
        ENNReal.ofReal (b - a) := by
      rw [← (AddCircle.measurePreserving_mk 1 0).measure_preimage hopen.measurableSet.nullMeasurableSet,
        Measure.restrict_apply' measurableSet_Ioc, zero_add, ← Real.volume_Ioo]
      congr 1
      ext x
      constructor
      · rintro ⟨⟨y, hy, hyx⟩, hx⟩
        obtain ⟨n, hn⟩ := hint hyx
        have h4 : n = 0 := by
          have h5 : (-1 : ℝ) < n := by linarith [hy.1, hx.2]
          have h6 : (n : ℝ) < 1 := by linarith [hy.2, hx.1]
          have h7 : -1 < n := by exact_mod_cast h5
          have h8 : n < 1 := by exact_mod_cast h6
          omega
        rw [h4, Int.cast_zero, add_zero] at hn
        exact hn ▸ hy
      · intro hx
        exact ⟨⟨x, hx, rfl⟩, by linarith [hx.1], by linarith [hx.2]⟩
    refine le_antisymm ?_ (h3 ▸ measure_mono (image_mono h1))
    refine (measure_mono ((image_mono h2).trans hsplit)).trans ((measure_union_le _ _).trans ?_)
    rw [h3, measure_finite_zero hfin, add_zero]
  have hmem {n : ℕ} (hn : 1 ≤ n) : (((n : ℝ) * α : ℝ) : 𝕋) ∈ E ↔ Int.fract ((n : ℝ) * α) ∈ I := by
    constructor
    · rintro ⟨y, hy, hyn⟩
      obtain ⟨k, hk⟩ := hint hyn
      have hirr : Irrational ((n : ℝ) * α) := hα.natCast_mul (by omega)
      have hy1 : y < 1 := lt_of_le_of_ne ((h2 hy).2.trans hb) fun h => by
        refine hirr.ne_int (1 - k) ?_
        push_cast; linarith
      have : Int.fract ((n : ℝ) * α) = y := by
        rw [Int.fract_eq_iff]
        exact ⟨ha.trans (h2 hy).1, hy1, -k, by push_cast; linarith⟩
      rwa [this]
    · intro h
      exact ⟨_, h, by simp⟩
  have hcount (N : ℕ) : ((M N : ProbabilityMeasure 𝕋) : Measure 𝕋).real E =
      (Nat.card {n : ℕ | n ∈ Finset.Icc 1 (N + 1) ∧ Int.fract (n * α) ∈ I} : ℝ) / ((N + 1 : ℕ) : ℝ) := by
    have h3 : ({n : ℕ | n ∈ Finset.Icc 1 (N + 1) ∧ Int.fract (n * α) ∈ I} : Set ℕ) =
        ((Finset.Icc 1 (N + 1)).filter fun n : ℕ => Int.fract (n * α) ∈ I : Finset ℕ) := by
      ext n; simp
    rw [h3, Nat.card_coe_set_eq, Set.ncard_coe_finset]
    show (empirical α N E).toReal = _
    simp only [empirical, Measure.smul_apply, Measure.coe_finsetSum, Finset.sum_apply, smul_eq_mul,
      Measure.dirac_apply]
    have h4 : ∑ n ∈ Finset.Icc 1 (N + 1), E.indicator (1 : 𝕋 → ENNReal) (((n : ℝ) * α : ℝ) : 𝕋) =
        ((Finset.Icc 1 (N + 1)).filter fun n : ℕ => Int.fract (n * α) ∈ I).card := by
      rw [Finset.card_filter]; push_cast
      refine Finset.sum_congr rfl fun n hn => ?_
      have := hmem (Finset.mem_Icc.1 hn).1
      by_cases h5 : (((n : ℝ) * α : ℝ) : 𝕋) ∈ E
      · rw [indicator_of_mem h5, if_pos (this.1 h5)]; rfl
      · rw [indicator_of_notMem h5, if_neg fun h => h5 (this.2 h)]
    rw [h4, ENNReal.toReal_mul, ENNReal.toReal_inv, ENNReal.toReal_natCast, ENNReal.toReal_natCast,
      inv_mul_eq_div]
  have hfinal := (ENNReal.tendsto_toReal (measure_ne_top _ _)).comp hlim
  change Tendsto (fun N => ((M N : ProbabilityMeasure 𝕋) : Measure 𝕋).real E) atTop
    (𝓝 ((volume : Measure 𝕋) E).toReal) at hfinal
  rw [hvol, ENNReal.toReal_ofReal (by linarith)] at hfinal
  simp only [hcount] at hfinal
  exact (tendsto_add_atTop_iff_nat 1).1 hfinal

end Thousand.Equidistribution
