import Mathlib

/-!
# Convergence of sequences of distributions

Entry 120 of the undergraduate list. We show that the spaces `𝓓_K` are complete, hence Baire, that
`𝓓(Ω)` is barrelled, and deduce from the Banach-Steinhaus theorem that a sequence of distributions
converges in `𝓓'(Ω)` if and only if it converges on every test function, and that a pointwise limit
of distributions is a distribution.
-/

open MeasureTheory Filter Topology Set TopologicalSpace
open scoped Distributions ENNReal NNReal ContDiff BoundedContinuousFunction

namespace Undergrad.Distributions

set_option linter.unusedSectionVars false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F] [CompleteSpace F]

lemma isCountablyGenerated_uniformity (K : Compacts E) :
    (uniformity 𝓓_{K}(E, F)).IsCountablyGenerated := by
  have h := (ContDiffMapSupportedIn.isUniformEmbedding_pi_structureMapCLM
    (𝕜 := ℝ) (n := ⊤) (K := K) (E := E) (F := F)).isUniformInducing
  rw [← h.comap_uniformity]
  infer_instance

omit [CompleteSpace F] in
/-- If all the derivatives of a sequence of smooth functions converge uniformly, the limits are the
derivatives of the limit function. -/
lemma hasFTaylorSeriesUpTo_of_tendstoUniformly {u : ℕ → E → F}
    (hu : ∀ j, ContDiff ℝ (⊤ : ℕ∞) (u j)) {g : (i : ℕ) → E → E [×i]→L[ℝ] F}
    (hc : ∀ i, Continuous (g i))
    (hun : ∀ i, TendstoUniformly (fun j x => iteratedFDeriv ℝ i (u j) x) (g i) atTop) :
    HasFTaylorSeriesUpTo (𝕜 := ℝ) (⊤ : ℕ∞) (fun x => (g 0 x).curry0) (fun x i => g i x) := by
  refine ⟨fun x => rfl, fun m _ x => ?_, fun m _ => hc m⟩
  have h1 : TendstoUniformly (fun j x => (iteratedFDeriv ℝ (m + 1) (u j) x).curryLeft)
      (fun x => (g (m + 1) x).curryLeft) atTop :=
    (continuousMultilinearCurryLeftEquiv ℝ (fun _ : Fin (m + 1) => E)
      F).isometry.uniformContinuous.comp_tendstoUniformly (hun (m + 1))
  refine hasFDerivAt_of_tendstoUniformly h1 (f := fun j x => iteratedFDeriv ℝ m (u j) x)
    (fun j x => ?_) (fun x => (hun m).tendsto_at x) x
  have := ((hu j).differentiable_iteratedFDeriv (m := m)
    (mod_cast ENat.natCast_lt_top m) x).hasFDerivAt
  rwa [fderiv_iteratedFDeriv] at this

lemma exists_limit {K : Compacts E} {u : ℕ → 𝓓_{K}(E, F)}
    {g : (i : ℕ) → E →ᵇ E [×i]→L[ℝ] F}
    (hun : ∀ i, TendstoUniformly (fun j x => iteratedFDeriv ℝ i (u j) x) (g i) atTop) :
    ∃ w : 𝓓_{K}(E, F), ∀ i x, iteratedFDeriv ℝ i w x = g i x := by
  have hT := hasFTaylorSeriesUpTo_of_tendstoUniformly (fun j => (u j).contDiff)
    (fun i => (g i).continuous) hun
  refine ⟨⟨fun x => (g 0 x).curry0, hT.contDiff, fun x hx => ?_⟩, fun i x =>
    (hT.eq_iteratedFDeriv (mod_cast le_top) x).symm⟩
  have h1 := (hun 0).tendsto_at x
  have h2 : ∀ j, iteratedFDeriv ℝ 0 (u j) x = 0 := fun j => by
    ext m
    simpa using (u j).zero_on_compl hx
  simp_rw [h2] at h1
  simp [← tendsto_nhds_unique tendsto_const_nhds h1]

lemma tendsto_of_structureMap {K : Compacts E} {u : ℕ → 𝓓_{K}(E, F)} {w : 𝓓_{K}(E, F)}
    (h : ∀ i, Tendsto (fun j => ContDiffMapSupportedIn.structureMapCLM ℝ ⊤ i (u j)) atTop
      (𝓝 (ContDiffMapSupportedIn.structureMapCLM ℝ ⊤ i w))) : Tendsto u atTop (𝓝 w) :=
  (ContDiffMapSupportedIn.isUniformEmbedding_pi_structureMapCLM
    (𝕜 := ℝ) (n := ⊤) (K := K) (E := E) (F := F)).isEmbedding.tendsto_nhds_iff.2
      (tendsto_pi_nhds.2 h)

lemma exists_limit_structureMap {K : Compacts E} {u : ℕ → 𝓓_{K}(E, F)} (hu : CauchySeq u)
    (i : ℕ) : ∃ g, Tendsto
      (fun j => ContDiffMapSupportedIn.structureMapCLM ℝ ⊤ i (u j)) atTop (𝓝 g) := by
  have h : CauchySeq (fun j => ContDiffMapSupportedIn.structureMapCLM ℝ ⊤ i (u j)) :=
    (((Pi.uniformContinuous_proj _ i).comp
      (ContDiffMapSupportedIn.isUniformEmbedding_pi_structureMapCLM (𝕜 := ℝ) (n := ⊤) (K := K)
        (E := E) (F := F)).uniformContinuous).comp_cauchySeq hu :)
  exact cauchySeq_tendsto_of_complete h

lemma exists_tendsto_of_cauchySeq {K : Compacts E} {u : ℕ → 𝓓_{K}(E, F)} (hu : CauchySeq u) :
    ∃ w, Tendsto u atTop (𝓝 w) := by
  choose g hg using exists_limit_structureMap hu
  have hun : ∀ i : ℕ, TendstoUniformly (fun j x => iteratedFDeriv ℝ i (u j) x) (g i) atTop := by
    intro i
    have := BoundedContinuousFunction.tendsto_iff_tendstoUniformly.1 (hg i)
    simpa only [ContDiffMapSupportedIn.structureMapCLM_top_apply] using this
  obtain ⟨w, hw⟩ := exists_limit hun
  refine ⟨w, tendsto_of_structureMap fun i => ?_⟩
  have : ContDiffMapSupportedIn.structureMapCLM ℝ ⊤ i w = g i := by
    ext1 x
    rw [ContDiffMapSupportedIn.structureMapCLM_top_apply, hw]
  rw [this]
  exact hg i

/-- The Fréchet space `𝓓_K` of smooth functions supported in the compact `K` is complete. -/
theorem completeSpace_contDiffMapSupportedIn (K : Compacts E) : CompleteSpace 𝓓_{K}(E, F) := by
  have := isCountablyGenerated_uniformity (F := F) K
  exact UniformSpace.complete_of_cauchySeq_tendsto fun u hu => exists_tendsto_of_cauchySeq hu

instance baireSpace_contDiffMapSupportedIn (K : Compacts E) : BaireSpace 𝓓_{K}(E, F) := by
  have := isCountablyGenerated_uniformity (F := F) K
  have := completeSpace_contDiffMapSupportedIn (F := F) K
  have : IsCompletelyPseudoMetrizableSpace 𝓓_{K}(E, F) := inferInstance
  infer_instance

/-- A real vector space with the topology of one seminorm. -/
def SeminormSpace {X : Type*} [AddCommGroup X] [Module ℝ X] (_ : Seminorm ℝ X) : Type _ := X

noncomputable instance {X : Type*} [AddCommGroup X] [Module ℝ X] (p : Seminorm ℝ X) :
    SeminormedAddCommGroup (SeminormSpace p) := p.toSeminormedAddCommGroup

noncomputable instance {X : Type*} [AddCommGroup X] [Module ℝ X] (p : Seminorm ℝ X) :
    NormedSpace ℝ (SeminormSpace p) :=
  { (inferInstance : Module ℝ X) with
    norm_smul_le := fun a x => (map_smul_eq_mul p a x).le }

/-- The space `𝓓(Ω)` of test functions is barrelled. -/
instance barrelledSpace_testFunction (Ω : Opens E) : BarrelledSpace ℝ 𝓓(Ω, F) := by
  refine ⟨fun p hp => ?_⟩
  let j : 𝓓(Ω, F) →ₗ[ℝ] SeminormSpace p :=
    { toFun := fun x => x, map_add' := fun _ _ => rfl, map_smul' := fun _ _ => rfl }
  have hj : Continuous j := by
    rw [TestFunction.continuous_iff_continuous_comp]
    intro K hK
    let q : Seminorm ℝ 𝓓_{K}(E, F) := p.comp (TestFunction.ofSupportedInCLM ℝ hK).toLinearMap
    have hq' : LowerSemicontinuous (p ∘ TestFunction.ofSupportedIn hK) :=
      LowerSemicontinuous.comp hp (TestFunction.continuous_ofSupportedIn hK)
    have hq : Continuous q := Seminorm.continuous_of_lowerSemicontinuous q hq'
    rw [continuous_iff_continuousAt]
    intro x
    rw [ContinuousAt, tendsto_iff_norm_sub_tendsto_zero]
    have h : Tendsto (fun y => q (y - x)) (𝓝 x) (𝓝 (q (x - x))) :=
      (hq.comp (continuous_id.sub continuous_const)).tendsto x
    rw [sub_self, map_zero] at h
    refine h.congr fun y => ?_
    change p _ = p _
    congr 1
  exact (continuous_norm.comp hj : Continuous fun x => ‖j x‖)

variable {Ω : Opens E}

lemma equicontinuous_of_bounded {ι : Type*} {T : ι → 𝓓'(Ω, F)}
    (h : ∀ φ : 𝓓(Ω, ℝ), ∃ C, ∀ i, ‖T i φ‖ ≤ C) :
    Equicontinuous (fun i (φ : 𝓓(Ω, ℝ)) => T i φ) := by
  have := (norm_withSeminorms ℝ F).banach_steinhaus (𝓕 := fun i => (T i : 𝓓(Ω, ℝ) →L[ℝ] F))
    (fun _ φ => by
      obtain ⟨C, hC⟩ := h φ
      exact ⟨C, by rintro _ ⟨i, rfl⟩; exact hC i⟩)
  exact this.equicontinuous

/-- Entry 120, **convergence of sequences of distributions**: a sequence `T n` converges to `T` in
the space `𝓓'(Ω)` if and only if `⟨T n, φ⟩ → ⟨T, φ⟩` for every test function `φ`. -/
theorem tendsto_distribution_iff {T : ℕ → 𝓓'(Ω, F)} {T₀ : 𝓓'(Ω, F)} :
    Tendsto T atTop (𝓝 T₀) ↔ ∀ φ : 𝓓(Ω, ℝ), Tendsto (fun n => T n φ) atTop (𝓝 (T₀ φ)) := by
  constructor
  · intro h φ
    rw [UniformConvergenceCLM.tendsto_iff_tendstoUniformlyOn] at h
    exact (h {φ} isCompact_singleton).tendsto_at (mem_singleton φ)
  · intro h
    have heq : Equicontinuous (fun n (φ : 𝓓(Ω, ℝ)) => T n φ) := by
      refine equicontinuous_of_bounded fun φ => ?_
      obtain ⟨C, hC⟩ := (h φ).norm.bddAbove_range
      exact ⟨C, fun i => hC ⟨i, rfl⟩⟩
    have h2 := (EquicontinuousOn.tendsto_uniformOnFun_iff_pi
      (𝔖 := {K : Set 𝓓(Ω, ℝ) | IsCompact K}) (fun K hK => hK)
      (eq_univ_of_forall fun φ => mem_sUnion.2 ⟨{φ}, isCompact_singleton, rfl⟩)
      (fun K _ => heq.equicontinuousOn K) atTop (T₀ : 𝓓(Ω, ℝ) → F)).2 (tendsto_pi_nhds.2 h)
    rw [UniformConvergenceCLM.tendsto_iff_tendstoUniformlyOn]
    exact UniformOnFun.tendsto_iff_tendstoUniformlyOn.1 h2

/-- Entry 120: if `⟨T n, φ⟩` has a limit for every test function `φ`, then the limit is a
distribution and `T n` converges to it in `𝓓'(Ω)`. -/
theorem exists_tendsto_distribution {T : ℕ → 𝓓'(Ω, F)}
    (h : ∀ φ : 𝓓(Ω, ℝ), ∃ c, Tendsto (fun n => T n φ) atTop (𝓝 c)) :
    ∃ T₀ : 𝓓'(Ω, F), Tendsto T atTop (𝓝 T₀) := by
  choose f hf using h
  let T₀ : 𝓓(Ω, ℝ) →L[ℝ] F := continuousLinearMapOfTendsto (𝕜₁ := ℝ) (𝕜₂ := ℝ) (l := atTop)
    (fun n => (T n : 𝓓(Ω, ℝ) →L[ℝ] F)) (f := f) (tendsto_pi_nhds.2 hf)
  exact ⟨T₀, tendsto_distribution_iff.2 hf⟩

end Undergrad.Distributions
