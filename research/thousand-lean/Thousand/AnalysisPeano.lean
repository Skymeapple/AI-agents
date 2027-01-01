import Thousand.AnalysisSchauder
import Mathlib.Topology.ContinuousMap.Bounded.ArzelaAscoli
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Topology.TietzeExtension
import Mathlib.Analysis.Complex.Tietze
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-! # The Peano existence theorem -/

open Set Metric Filter Topology

namespace Thousand.Peano

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- Peano's theorem for a globally continuous right hand side bounded by `M` on a box: existence on the
time interval `[t₀ - ε, t₀ + ε]` if `M ε ≤ r`. -/
lemma exists_solution_of_continuous {G : ℝ × E → E} (hG : Continuous G) {t₀ : ℝ} {x₀ : E} {r ε M : ℝ}
    (hr : 0 ≤ r) (hε : 0 < ε) (hM : 0 ≤ M) (hMr : M * ε ≤ r)
    (hb : ∀ t ∈ Icc (t₀ - ε) (t₀ + ε), ∀ x ∈ closedBall x₀ r, ‖G (t, x)‖ ≤ M) :
    ∃ y : ℝ → E, y t₀ = x₀ ∧ ∀ t ∈ Ioo (t₀ - ε) (t₀ + ε), y t ∈ closedBall x₀ r ∧
      HasDerivAt y (G (t, y t)) t := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  have hle : t₀ - ε ≤ t₀ + ε := by linarith
  let I := Icc (t₀ - ε) (t₀ + ε)
  let π : ℝ → I := projIcc (t₀ - ε) (t₀ + ε) hle
  have hπ : Continuous π := continuous_projIcc
  -- the integral operator
  let h : C(I, E) → ℝ → E := fun u s => G (π s, u (π s))
  have hh : Continuous (Function.uncurry h) := by
    refine hG.comp ((continuous_subtype_val.comp (hπ.comp continuous_snd)).prodMk ?_)
    exact ContinuousEval.continuous_eval.comp (continuous_fst.prodMk (hπ.comp continuous_snd))
  have hhu : ∀ u, Continuous (h u) := fun u => hh.comp (continuous_const.prodMk continuous_id)
  let Φ : C(C(I, E) × I, E) := ⟨fun p => x₀ + ∫ s in t₀..p.2, h p.1 s, by
    refine continuous_const.add ?_
    exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous
      (f := fun (p : C(I, E) × I) s => h p.1 s)
      (hh.comp ((continuous_fst.comp continuous_fst).prodMk continuous_snd))
      (continuous_subtype_val.comp continuous_snd)⟩
  let F : C(I, E) → C(I, E) := Φ.curry
  have hF : Continuous F := Φ.curry.continuous
  have hFa : ∀ u (t : I), F u t = x₀ + ∫ s in t₀..t, h u s := fun u t => rfl
  -- the compact convex set
  let K : Set C(I, E) := {u | (∀ t, u t ∈ closedBall x₀ r) ∧ ∀ s t, ‖u s - u t‖ ≤ M * |(s : ℝ) - t|}
  have hKcl : IsClosed K := by
    simp only [K, setOf_and, setOf_forall]
    refine (isClosed_iInter fun t => isClosed_closedBall.preimage (ContinuousEvalConst.continuous_eval_const t)).inter
      (isClosed_iInter fun s => isClosed_iInter fun t => isClosed_le ?_ continuous_const)
    exact ((ContinuousEvalConst.continuous_eval_const s).sub (ContinuousEvalConst.continuous_eval_const t)).norm
  have hKconv : Convex ℝ K := by
    intro u hu v hv a b ha hb hab
    refine ⟨fun t => convex_closedBall x₀ r (hu.1 t) (hv.1 t) ha hb hab, fun s t => ?_⟩
    have h1 : (a • u + b • v) s - (a • u + b • v) t = a • (u s - u t) + b • (v s - v t) := by
      simp only [ContinuousMap.add_apply, ContinuousMap.smul_apply, smul_sub]; abel
    rw [h1]
    refine (norm_add_le _ _).trans ?_
    rw [norm_smul, norm_smul, Real.norm_of_nonneg ha, Real.norm_of_nonneg hb]
    calc _ ≤ a * (M * |(s : ℝ) - t|) + b * (M * |(s : ℝ) - t|) :=
          add_le_add (mul_le_mul_of_nonneg_left (hu.2 s t) ha) (mul_le_mul_of_nonneg_left (hv.2 s t) hb)
      _ = _ := by rw [← add_mul, hab, one_mul]
  have hKne : K.Nonempty := ⟨ContinuousMap.const _ x₀, fun t => by simpa using hr,
    fun s t => by simpa using mul_nonneg hM (abs_nonneg _)⟩
  have hKc : IsCompact K := by
    have h1 := BoundedContinuousFunction.arzela_ascoli₂ (closedBall x₀ r) (isCompact_closedBall x₀ r)
      (ContinuousMap.equivBoundedOfCompact I E '' K)
      ((ContinuousMap.isometryEquivBoundedOfCompact I E).toHomeomorph.isClosed_image.2 hKcl)
      (by rintro _ t ⟨u, hu, rfl⟩; exact hu.1 t) (by
        refine (UniformEquicontinuous.equicontinuous ?_)
        refine LipschitzWith.uniformEquicontinuous _ ⟨M, hM⟩ ?_
        rintro ⟨_, u, hu, rfl⟩
        refine LipschitzWith.of_dist_le_mul fun s t => ?_
        rw [dist_eq_norm]
        exact hu.2 s t)
    have h2 := h1.image (ContinuousMap.isometryEquivBoundedOfCompact I E).symm.continuous
    have h3 : (ContinuousMap.isometryEquivBoundedOfCompact I E).symm ''
        (ContinuousMap.equivBoundedOfCompact I E '' K) = K := by
      rw [image_image]
      refine (image_congr fun u _ => ?_).trans (image_id K)
      exact (ContinuousMap.isometryEquivBoundedOfCompact I E).symm_apply_apply u
    rwa [h3] at h2
  have hbound : ∀ u ∈ K, ∀ s, ‖h u s‖ ≤ M := fun u hu s => hb _ (π s).2 _ (hu.1 _)
  have hmaps : MapsTo F K K := by
    intro u hu
    have hi : ∀ a b, IntervalIntegrable (h u) MeasureTheory.volume a b :=
      fun a b => (hhu u).intervalIntegrable a b
    refine ⟨fun t => ?_, fun s t => ?_⟩
    · rw [mem_closedBall_iff_norm, hFa, add_sub_cancel_left]
      refine (intervalIntegral.norm_integral_le_of_norm_le_const fun s _ => hbound u hu s).trans ?_
      refine (mul_le_mul_of_nonneg_left ?_ hM).trans hMr
      rw [abs_le]; constructor <;> linarith [t.2.1, t.2.2]
    · rw [hFa, hFa, add_sub_add_left_eq_sub, intervalIntegral.integral_interval_sub_left (hi _ _) (hi _ _)]
      exact intervalIntegral.norm_integral_le_of_norm_le_const fun s _ => hbound u hu s
  obtain ⟨u, hu, hfix⟩ := Schauder.tikhonov hKc hKconv hKne hF.continuousOn hmaps
  refine ⟨fun t => x₀ + ∫ s in t₀..t, h u s, by simp, fun t ht => ?_⟩
  have htI : t ∈ I := Ioo_subset_Icc_self ht
  have h1 : x₀ + ∫ s in t₀..t, h u s = u ⟨t, htI⟩ := by
    conv_rhs => rw [← hfix]
    exact (hFa u ⟨t, htI⟩).symm
  have h2 : h u t = G (t, x₀ + ∫ s in t₀..t, h u s) := by
    rw [h1]
    simp only [h, π, projIcc_of_mem hle htI]
  refine ⟨?_, ?_⟩
  · change x₀ + ∫ s in t₀..t, h u s ∈ _
    rw [h1]; exact hu.1 _
  change HasDerivAt _ (G (t, x₀ + ∫ s in t₀..t, h u s)) t
  rw [← h2]
  exact ((hhu u).integral_hasStrictDerivAt t₀ t).hasDerivAt.const_add x₀

/-- Q740093, **Peano existence theorem**: let `D` be an open subset of `ℝ × E` (`E` a finite-dimensional
real normed space), `f : D → E` continuous and `(t₀, x₀) ∈ D`. Then the initial value problem
`y' = f (t, y)`, `y t₀ = x₀` has a solution on an interval `(t₀ - ε, t₀ + ε)` with `ε > 0`. -/
theorem peano {D : Set (ℝ × E)} (hD : IsOpen D) {f : ℝ × E → E} (hf : ContinuousOn f D) {t₀ : ℝ}
    {x₀ : E} (h₀ : (t₀, x₀) ∈ D) :
    ∃ ε > 0, ∃ y : ℝ → E, y t₀ = x₀ ∧ ∀ t ∈ Ioo (t₀ - ε) (t₀ + ε), (t, y t) ∈ D ∧
      HasDerivAt y (f (t, y t)) t := by
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨r, hr, hrD⟩ := nhds_basis_closedBall.mem_iff.1 (hD.mem_nhds h₀)
  have hBc : IsCompact (closedBall (t₀, x₀) r) := isCompact_closedBall _ _
  have hBm : ∀ t x, |t - t₀| ≤ r → x ∈ closedBall x₀ r → (t, x) ∈ closedBall (t₀, x₀) r := by
    intro t x ht hx
    rw [← closedBall_prod_same]
    exact ⟨by rwa [mem_closedBall, Real.dist_eq], hx⟩
  obtain ⟨M, hM⟩ := hBc.exists_bound_of_continuousOn (hf.mono hrD)
  -- extend `f` from the box to a continuous function
  obtain ⟨G, hG⟩ := ContinuousMap.exists_restrict_eq (Y := E) hBc.isClosed
    ⟨(closedBall (t₀, x₀) r).domRestrict f, continuousOn_iff_continuous_domRestrict.1 (hf.mono hrD)⟩
  have hGf : ∀ p ∈ closedBall (t₀, x₀) r, G p = f p := fun p hp => DFunLike.congr_fun hG ⟨p, hp⟩
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM _ (mem_closedBall_self hr.le))
  set ε := r / (M + 1) with hε
  have hε0 : 0 < ε := by positivity
  have hεr : ε ≤ r := div_le_self hr.le (by linarith)
  have hMε : M * ε ≤ r := by
    rw [hε, mul_div_assoc', div_le_iff₀ (by positivity)]
    nlinarith
  have habs : ∀ t ∈ Icc (t₀ - ε) (t₀ + ε), |t - t₀| ≤ r := fun t ht => by
    rw [abs_le]; constructor <;> linarith [ht.1, ht.2]
  obtain ⟨y, hy0, hy⟩ := exists_solution_of_continuous G.continuous (t₀ := t₀) (x₀ := x₀) hr.le hε0 hM0 hMε
    fun t ht x hx => by
      have := hBm t x (habs t ht) hx
      rw [hGf _ this]; exact hM _ this
  refine ⟨ε, hε0, y, hy0, fun t ht => ?_⟩
  obtain ⟨h1, h2⟩ := hy t ht
  have h3 := hBm t (y t) (habs t (Ioo_subset_Icc_self ht)) h1
  exact ⟨hrD h3, hGf _ h3 ▸ h2⟩

end Thousand.Peano
