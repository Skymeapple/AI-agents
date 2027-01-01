import Mathlib

/-!
# Fejér's theorem

Entry 99 of the undergraduate list.
-/

open MeasureTheory Set Filter Topology
open AddCircle (haarAddCircle)
open scoped ComplexConjugate

namespace Undergrad.Fourier

variable {T : ℝ} [hT : Fact (0 < T)]

/-- The symmetric partial sum `S_N f = ∑_{|n| ≤ N} cₙ(f) eₙ` of the Fourier series of `f`, where
`eₙ(x) = exp (2πi n x / T)`. -/
noncomputable def partialSum (f : AddCircle T → ℂ) (N : ℕ) : C(AddCircle T, ℂ) :=
  ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourierCoeff f n • AddCircle.fourier n

lemma partialSum_apply (f : AddCircle T → ℂ) (N : ℕ) (x : AddCircle T) :
    partialSum f N x =
      ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourierCoeff f n * AddCircle.fourier n x := by
  simp [partialSum]

/-- The **Fejér mean** `σ_N f = (S_0 f + ⋯ + S_{N-1} f) / N`. -/
noncomputable def fejerMean (f : AddCircle T → ℂ) (N : ℕ) : C(AddCircle T, ℂ) :=
  (N : ℝ)⁻¹ • ∑ k ∈ Finset.range N, partialSum f k

/-- The Dirichlet kernel. -/
noncomputable def dirichletKernel (T : ℝ) (N : ℕ) : C(AddCircle T, ℂ) :=
  ∑ n ∈ Finset.Icc (-(N : ℤ)) N, AddCircle.fourier n

omit hT in
lemma dirichletKernel_succ (N : ℕ) : dirichletKernel T (N + 1) = dirichletKernel T N +
    AddCircle.fourier ((N : ℤ) + 1) + AddCircle.fourier (-((N : ℤ) + 1)) := by
  have h : Finset.Icc (-((N + 1 : ℕ) : ℤ)) ((N + 1 : ℕ) : ℤ) =
      insert ((N : ℤ) + 1) (insert (-((N : ℤ) + 1)) (Finset.Icc (-(N : ℤ)) N)) := by
    ext k; simp only [Finset.mem_Icc, Finset.mem_insert]; push_cast; omega
  rw [dirichletKernel, h, Finset.sum_insert, Finset.sum_insert, dirichletKernel]
  · abel
  · simp
  · simp only [Finset.mem_insert, Finset.mem_Icc]; omega

omit hT in
lemma fourier_mul_conj (m n : ℤ) (x : AddCircle T) :
    AddCircle.fourier m x * conj (AddCircle.fourier n x) = AddCircle.fourier (m - n) x :=
  AddCircle.fourier_sub.symm

omit hT in
lemma dirichletKernel_eq (N : ℕ) (x : AddCircle T) :
    dirichletKernel T N x = 1 + ∑ j ∈ Finset.range N,
      (AddCircle.fourier ((j : ℤ) + 1) x + AddCircle.fourier (-((j : ℤ) + 1)) x) := by
  induction N with
  | zero => simp [dirichletKernel]
  | succ N ih =>
    rw [dirichletKernel_succ, Finset.sum_range_succ, add_apply,
      add_apply, ih]
    ring

omit hT in
/-- The sum of the first Dirichlet kernels is the square of a modulus. -/
lemma sum_dirichletKernel (N : ℕ) (x : AddCircle T) :
    ∑ k ∈ Finset.range N, dirichletKernel T k x =
      ((‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) x‖ ^ 2 : ℝ) : ℂ) := by
  have key : ∀ z : ℂ, ((‖z‖ ^ 2 : ℝ) : ℂ) = z * conj z := fun z => by
    rw [Complex.mul_conj, Complex.normSq_eq_norm_sq]
  rw [key]
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Finset.sum_range_succ, ih, Finset.sum_range_succ, map_add, add_mul, mul_add, mul_add,
      fourier_mul_conj, sub_self, AddCircle.fourier_zero, dirichletKernel_eq]
    have h1 : (∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) x) *
        conj (AddCircle.fourier (N : ℤ) x) =
        ∑ j ∈ Finset.range N, AddCircle.fourier (-((j : ℤ) + 1)) x := by
      rw [Finset.sum_mul, ← Finset.sum_range_reflect]
      refine Finset.sum_congr rfl fun j hj => ?_
      rw [fourier_mul_conj]
      have := Finset.mem_range.1 hj
      congr 2; omega
    have h2 : AddCircle.fourier (N : ℤ) x *
        conj (∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) x) =
        ∑ j ∈ Finset.range N, AddCircle.fourier ((j : ℤ) + 1) x := by
      rw [map_sum, Finset.mul_sum, ← Finset.sum_range_reflect]
      refine Finset.sum_congr rfl fun j hj => ?_
      rw [fourier_mul_conj]
      have := Finset.mem_range.1 hj
      congr 2; omega
    rw [h1, h2, Finset.sum_add_distrib]
    ring

lemma integral_fourier (n : ℤ) :
    ∫ t : AddCircle T, AddCircle.fourier n t ∂haarAddCircle = if n = 0 then 1 else 0 := by
  have h := orthonormal_iff_ite.1 (AddCircle.orthonormal_fourier (T := T)) 0 n
  rw [ContinuousMap.inner_toLp] at h
  simpa [eq_comm] using h

lemma partialSum_eq_integral (f : C(AddCircle T, ℂ)) (N : ℕ) (x : AddCircle T) :
    partialSum f N x = ∫ t, dirichletKernel T N (x - t) * f t ∂haarAddCircle := by
  have hi : ∀ n : ℤ, Integrable (fun t => AddCircle.fourier n (x - t) * f t)
      (haarAddCircle (T := T)) := fun n =>
    (by fun_prop : Continuous fun t => AddCircle.fourier n (x - t) * f t).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)
  simp only [dirichletKernel, sum_apply, Finset.sum_mul]
  rw [integral_finsetSum _ fun n _ => hi n, partialSum_apply]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [AddCircle.fourierCoeff, ← integral_mul_const]
  refine integral_congr_ae (ae_of_all _ fun t => ?_)
  have : AddCircle.fourier n (x - t) = AddCircle.fourier (-n) t * AddCircle.fourier n x := by
    rw [AddCircle.fourier_apply, AddCircle.fourier_apply, AddCircle.fourier_apply,
      ← Circle.coe_mul, ← AddCircle.toCircle_add, neg_zsmul, zsmul_sub, neg_add_eq_sub]
  simp only [this, smul_eq_mul]
  ring

omit hT in
lemma continuous_sq (N : ℕ) : Continuous fun x : AddCircle T =>
    ‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) x‖ ^ 2 := by fun_prop

lemma integral_sq (N : ℕ) : ∫ t : AddCircle T,
    ‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) t‖ ^ 2 ∂haarAddCircle = N := by
  have hi : ∀ g : C(AddCircle T, ℂ), Integrable g haarAddCircle := fun g =>
    g.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have h : ((∫ t : AddCircle T,
      ‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) t‖ ^ 2 ∂haarAddCircle : ℝ) : ℂ) = N := by
    rw [← integral_complex_ofReal]
    change ∫ t : AddCircle T, ((‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) t‖ ^ 2 : ℝ) : ℂ)
      ∂haarAddCircle = N
    simp_rw [← sum_dirichletKernel]
    rw [integral_finsetSum _ fun k _ => hi _]
    have : ∀ k : ℕ, ∫ t, dirichletKernel T k t ∂haarAddCircle = 1 := fun k => by
      simp only [dirichletKernel, sum_apply]
      rw [integral_finsetSum _ fun n _ => hi _]
      simp only [integral_fourier, Finset.sum_ite_eq']
      rw [ite_eq_left]
      simp
    simp [this]
  exact_mod_cast h

/-- The Fejér means do not increase the uniform norm: the Fejér kernel is nonnegative with mean
`1`. -/
lemma norm_fejerMean_le (f : C(AddCircle T, ℂ)) (N : ℕ) : ‖fejerMean f N‖ ≤ ‖f‖ := by
  refine (ContinuousMap.norm_le _ (norm_nonneg f)).2 fun x => ?_
  rcases Nat.eq_zero_or_pos N with rfl | hN
  · simp [fejerMean]
  have hN' : (0 : ℝ) < N := by exact_mod_cast hN
  have h1 : (∑ k ∈ Finset.range N, partialSum f k) x = ∫ t,
      ((‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) (x - t)‖ ^ 2 : ℝ) : ℂ) * f t
        ∂haarAddCircle := by
    simp_rw [← sum_dirichletKernel, sum_apply, partialSum_eq_integral, Finset.sum_mul]
    rw [integral_finsetSum]
    exact fun k _ => (by fun_prop : Continuous fun t => dirichletKernel T k (x - t) *
      f t).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [fejerMean, smul_apply, norm_smul, norm_inv, Real.norm_natCast,
    inv_mul_le_iff₀ hN', h1]
  refine (norm_integral_le_of_norm_le (g := fun t =>
    ‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) (x - t)‖ ^ 2 * ‖f‖) ?_
    (ae_of_all _ fun t => ?_)).trans ?_
  · exact (by fun_prop : Continuous fun t =>
      ‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) (x - t)‖ ^ 2 *
        ‖f‖).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  · rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (by positivity)]
    gcongr
    exact f.norm_coe_le_norm t
  · rw [integral_mul_const, integral_sub_left_eq_self (fun t : AddCircle T =>
      ‖∑ j ∈ Finset.range N, AddCircle.fourier (j : ℤ) t‖ ^ 2), integral_sq]

lemma integrable_cont (f : C(AddCircle T, ℂ)) : Integrable f haarAddCircle :=
  f.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

lemma partialSum_add (f g : C(AddCircle T, ℂ)) (N : ℕ) :
    partialSum (f + g : C(AddCircle T, ℂ)) N = partialSum f N + partialSum g N := by
  simp only [partialSum, ← Finset.sum_add_distrib, ← add_smul]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [FunLike.coe_add, AddCircle.fourierCoeff_add (integrable_cont f) (integrable_cont g)]
  rfl

lemma partialSum_smul (c : ℂ) (f : C(AddCircle T, ℂ)) (N : ℕ) :
    partialSum (c • f : C(AddCircle T, ℂ)) N = c • partialSum f N := by
  simp only [partialSum, Finset.smul_sum, smul_smul]
  refine Finset.sum_congr rfl fun n _ => ?_
  rw [FunLike.coe_smul, AddCircle.fourierCoeff_const_smul]; rfl

lemma fourierCoeff_fourier (m n : ℤ) :
    AddCircle.fourierCoeff (AddCircle.fourier m : C(AddCircle T, ℂ)) n =
      if m = n then 1 else 0 := by
  have : ∀ t : AddCircle T, AddCircle.fourier (-n) t • AddCircle.fourier m t =
      AddCircle.fourier (m - n) t := fun t => by
    rw [smul_eq_mul, ← AddCircle.fourier_add]; congr 2; ring
  simp only [AddCircle.fourierCoeff, this, integral_fourier, sub_eq_zero]

lemma tendsto_partialSum_of_mem_span {g : C(AddCircle T, ℂ)}
    (hg : g ∈ Submodule.span ℂ (range (AddCircle.fourier (T := T)))) :
    Tendsto (partialSum g) atTop (𝓝 g) := by
  induction hg using Submodule.span_induction with
  | mem g hg =>
    obtain ⟨m, rfl⟩ := hg
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_ge_atTop m.natAbs] with N hN
    rw [partialSum]
    simp only [fourierCoeff_fourier, ite_smul, one_smul, zero_smul, Finset.sum_ite_eq]
    rw [ite_eq_left]
    rw [Finset.mem_Icc]; omega
  | zero =>
    have : partialSum (0 : C(AddCircle T, ℂ)) = fun _ => 0 := by
      ext N x; simp [partialSum, AddCircle.fourierCoeff]
    rw [this]; exact tendsto_const_nhds
  | add f g _ _ hf hg => simpa only [← partialSum_add] using hf.add hg
  | smul c f _ hf => simpa only [← partialSum_smul] using hf.const_smul c

/-- Entry 99, **Fejér's theorem**: for every continuous `T`-periodic function `f` (a continuous
function on the circle `ℝ / Tℤ`), the Cesàro means `(S_0 f + ⋯ + S_{N-1} f) / N` of the partial
sums of its Fourier series converge to `f` uniformly, that is, in the uniform norm of
`C(ℝ / Tℤ, ℂ)`. -/
theorem fejer (f : C(AddCircle T, ℂ)) : Tendsto (fejerMean f) atTop (𝓝 f) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  have hf : f ∈ (Submodule.span ℂ (range (AddCircle.fourier (T := T)))).topologicalClosure := by
    rw [AddCircle.span_fourier_closure_eq_top]; trivial
  obtain ⟨g, hg, hfg⟩ := Metric.mem_closure_iff.1 hf (ε / 3) (by positivity)
  have hgc : Tendsto (fejerMean g) atTop (𝓝 g) := (tendsto_partialSum_of_mem_span hg).cesaro_smul
  obtain ⟨N₀, hN₀⟩ := Metric.tendsto_atTop.1 hgc (ε / 3) (by positivity)
  refine ⟨N₀, fun N hN => ?_⟩
  have h1 := hN₀ N hN
  have h2 : fejerMean f N - fejerMean g N = fejerMean (f - g : C(AddCircle T, ℂ)) N := by
    rw [sub_eq_iff_eq_add]
    simp only [fejerMean, ← smul_add, ← Finset.sum_add_distrib, ← partialSum_add, sub_add_cancel]
  have h3 : dist (fejerMean f N) (fejerMean g N) ≤ dist f g := by
    rw [dist_eq_norm, h2, dist_eq_norm]; exact norm_fejerMean_le _ _
  have h4 := dist_triangle4 (fejerMean f N) (fejerMean g N) g f
  rw [dist_comm g f] at h4
  linarith

/-- Entry 99: Fejér's theorem for a continuous `T`-periodic function on `ℝ`, with uniform
convergence on `ℝ` stated explicitly. -/
theorem fejer_periodic {f : ℝ → ℂ} (hf : Function.Periodic f T) (hc : Continuous f) :
    TendstoUniformly (fun (N : ℕ) (x : ℝ) => (N : ℂ)⁻¹ * ∑ k ∈ Finset.range N,
      ∑ n ∈ Finset.Icc (-(k : ℤ)) k, AddCircle.fourierCoeff hf.lift n *
        Complex.exp (2 * Real.pi * Complex.I * n * x / T)) f atTop := by
  let F : C(AddCircle T, ℂ) := ⟨hf.lift, continuous_coinduced_dom.2 hc⟩
  have h := (ContinuousMap.tendsto_iff_tendstoUniformly.1 (fejer F)).comp
    (fun x : ℝ => (x : AddCircle T))
  have h2 : TendstoUniformly (fun (N : ℕ) (x : ℝ) => fejerMean F N (x : AddCircle T)) f atTop := h
  convert h2 using 3 with N x
  simp only [fejerMean, smul_apply, sum_apply, partialSum_apply, AddCircle.fourier_coe_apply,
    Complex.real_smul]
  push_cast
  rfl

end Undergrad.Fourier
