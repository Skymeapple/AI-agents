import Undergrad.AnalysisSubmanifold
import Mathlib.Geometry.Manifold.MFDeriv.Basic

/-! # The preimage theorem (regular value theorem) for manifolds -/

set_option autoImplicit false

open Set Filter Topology Module
open scoped Manifold ContDiff

namespace Thousand.Preimage

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]
  {M N : Type*} [TopologicalSpace M] [ChartedSpace E M] [TopologicalSpace N] [ChartedSpace F N]

/-- The value `y` is a regular value of `f`: at each point of the preimage of `y` the differential of `f` is surjective. -/
def IsRegularValue (f : M → N) (y : N) : Prop :=
  ∀ x, f x = y → Function.Surjective (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, F) f x)

/-- `S` is an embedded submanifold of class `C^k` and dimension `d` of the manifold `M`: near each point of `S` there is a chart
of the `C^k` structure of `M` with values in the model space `E` in which `S` corresponds to a linear subspace of dimension `d`. -/
def IsEmbeddedSubmanifold (k : WithTop ℕ∞) (d : ℕ) (S : Set M) : Prop :=
  ∀ x ∈ S, ∃ φ ∈ IsManifold.maximalAtlas 𝓘(ℝ, E) k M, x ∈ φ.source ∧ ∃ K : Submodule ℝ E, finrank ℝ K = d ∧
    ∀ z ∈ φ.source, z ∈ S ↔ φ z ∈ K

/-- The differential of `f` at `x`, as a linear map between the model spaces. -/
noncomputable def diff (f : M → N) (x : M) : E →L[ℝ] F := mfderiv 𝓘(ℝ, E) 𝓘(ℝ, F) f x

/-- The local form, with the kernel of the differential as subspace. -/
theorem exists_slice_chart {k : WithTop ℕ∞} (hk : k ≠ 0) [IsManifold 𝓘(ℝ, E) k M] [IsManifold 𝓘(ℝ, F) k N] {f : M → N}
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, F) k f) {x : M} (hs : Function.Surjective (mfderiv 𝓘(ℝ, E) 𝓘(ℝ, F) f x)) :
    ∃ φ ∈ IsManifold.maximalAtlas 𝓘(ℝ, E) k M, x ∈ φ.source ∧ φ x = 0 ∧
      ∀ z ∈ φ.source, f z = f x ↔ φ z ∈ LinearMap.ker (diff (E := E) (F := F) f x : E →ₗ[ℝ] F) := by
  set φ₀ := chartAt E x
  set ψ := chartAt F (f x)
  have hx : x ∈ φ₀.source := mem_chart_source E x
  set g : E → F := fun u => ψ (f (φ₀.symm u))
  set U : Set E := φ₀.target ∩ φ₀.symm ⁻¹' (f ⁻¹' ψ.source)
  have hU : IsOpen U := φ₀.symm.isOpen_inter_preimage (ψ.open_source.preimage hf.continuous)
  have hxU : φ₀ x ∈ U := ⟨φ₀.map_source hx, by simp [φ₀.left_inv hx, ψ]⟩
  have hg : ContDiffOn ℝ k g U := by
    have := (contMDiff_iff.1 hf).2 x (f x)
    simpa [g, U, mfld_simps, Function.comp_def, φ₀, ψ] using this
  obtain ⟨L, hL⟩ : ∃ L : E →L[ℝ] F, L = diff f x := ⟨_, rfl⟩
  have hLg : fderiv ℝ g (φ₀ x) = L := by
    rw [hL, diff, (hf.mdifferentiable hk x).mfderiv]
    simp [writtenInExtChartAt, mfld_simps, g, Function.comp_def, φ₀, ψ]
    rfl
  have hLs : Function.Surjective L := by rw [hL]; exact hs
  rw [← hL]
  obtain ⟨S, hS⟩ := (L : E →ₗ[ℝ] F).exists_rightInverse_of_surjective (LinearMap.range_eq_top.2 hLs)
  have hS' : ∀ v, L (S v) = v := fun v => LinearMap.congr_fun hS v
  let S' : F →L[ℝ] E := LinearMap.toContinuousLinearMap S
  let P : E →L[ℝ] E := ContinuousLinearMap.id ℝ E - S'.comp L
  let G : E → E := fun u => S' (g u - g (φ₀ x)) + P (u - φ₀ x)
  have hGk : ContDiffOn ℝ k G U :=
    (S'.contDiff.comp_contDiffOn (hg.sub contDiffOn_const)).add (P.contDiff.comp_contDiffOn (contDiffOn_id.sub contDiffOn_const))
  have hGd : fderiv ℝ G (φ₀ x) = ContinuousLinearMap.id ℝ E := by
    have h1 : HasFDerivAt g L (φ₀ x) := hLg ▸ ((hg.contDiffAt (hU.mem_nhds hxU)).differentiableAt hk).hasFDerivAt
    have h2 := (S'.hasFDerivAt.comp (φ₀ x) (h1.sub_const (g (φ₀ x)))).add
      (P.hasFDerivAt.comp (φ₀ x) ((hasFDerivAt_id (φ₀ x)).sub_const (φ₀ x)))
    refine h2.fderiv.trans ?_
    ext v; simp [P]
  obtain ⟨Φ, hΦx, hΦU, hΦ, hΦs⟩ := Undergrad.Submanifold.exists_localDiffeo hk hU hGk hxU
    (by rw [hGd]; exact Function.bijective_id)
  have hmem : Φ ∈ contDiffGroupoid k 𝓘(ℝ, E) := by
    refine mem_groupoid_of_pregroupoid.2 ⟨?_, ?_⟩
    · simpa [contDiffPregroupoid, mfld_simps] using (by rw [hΦ]; exact hGk.mono hΦU : ContDiffOn ℝ k Φ Φ.source)
    · simpa [contDiffPregroupoid, mfld_simps] using hΦs
  refine ⟨φ₀ ≫ₕ Φ, ?_, ?_, ?_, ?_⟩
  · refine (IsManifold.mem_maximalAtlas_iff).2 fun e' he' => ?_
    have h1 := IsManifold.chart_mem_maximalAtlas (I := 𝓘(ℝ, E)) (n := k) x
    have h2 := (IsManifold.mem_maximalAtlas_iff.1 h1) e' he'
    refine ⟨?_, ?_⟩
    · rw [OpenPartialHomeomorph.trans_symm_eq_symm_trans_symm, OpenPartialHomeomorph.trans_assoc]
      exact (contDiffGroupoid k 𝓘(ℝ, E)).trans ((contDiffGroupoid k 𝓘(ℝ, E)).symm hmem) h2.1
    · rw [← OpenPartialHomeomorph.trans_assoc]
      exact (contDiffGroupoid k 𝓘(ℝ, E)).trans h2.2 hmem
  · simp only [OpenPartialHomeomorph.trans_source]; exact ⟨hx, hΦx⟩
  · simp [hΦ, G]
  · intro z hz
    rw [OpenPartialHomeomorph.trans_source] at hz
    have hzU := hΦU hz.2
    have hgz : g (φ₀ z) = ψ (f z) := by simp [g, φ₀.left_inv hz.1]
    have hgx : g (φ₀ x) = ψ (f x) := by simp [g, φ₀.left_inv hx]
    have hfz : f z ∈ ψ.source := by have := hzU.2; simpa [φ₀.left_inv hz.1] using this
    have hval : L ((φ₀ ≫ₕ Φ) z) = ψ (f z) - ψ (f x) := by
      have : (φ₀ ≫ₕ Φ) z = S (ψ (f z) - ψ (f x)) + ((φ₀ z - φ₀ x) - S (L (φ₀ z - φ₀ x))) := by
        simp [hΦ, G, hgz, hgx, P, S']
      rw [this, map_add, map_sub L (φ₀ z - φ₀ x), hS', hS', sub_self, add_zero]
    rw [LinearMap.mem_ker, ContinuousLinearMap.coe_coe, hval, sub_eq_zero]
    exact ⟨fun h => by rw [h], fun h => ψ.injOn hfz (mem_chart_source F (f x)) h⟩

/-- Q7239984, **preimage theorem** (regular value theorem): let `f : M → N` be a `C^k` map, `k ≥ 1`, between manifolds without
boundary modelled on the finite-dimensional spaces `E` and `F`, and let `y` be a regular value of `f`. Then the preimage of `y`
is an embedded submanifold of `M` of class `C^k` of dimension `dim M - dim N`, and it is a closed set if the points of `N` are closed.
If the preimage is not empty then `dim N ≤ dim M`, so that the difference is meaningful. -/
theorem preimage {k : WithTop ℕ∞} (hk : k ≠ 0) [IsManifold 𝓘(ℝ, E) k M] [IsManifold 𝓘(ℝ, F) k N] {f : M → N}
    (hf : ContMDiff 𝓘(ℝ, E) 𝓘(ℝ, F) k f) {y : N} (hy : IsRegularValue (E := E) (F := F) f y) :
    IsEmbeddedSubmanifold (E := E) k (finrank ℝ E - finrank ℝ F) (f ⁻¹' {y}) ∧
      ((f ⁻¹' {y}).Nonempty → finrank ℝ F ≤ finrank ℝ E) ∧ (T1Space N → IsClosed (f ⁻¹' {y})) := by
  have hrk : ∀ x, f x = y → finrank ℝ (LinearMap.ker (diff (E := E) (F := F) f x : E →ₗ[ℝ] F)) + finrank ℝ F = finrank ℝ E := by
    intro x hx
    obtain ⟨L, hL⟩ : ∃ L : E →L[ℝ] F, L = diff f x := ⟨_, rfl⟩
    have hs : Function.Surjective L := by rw [hL]; exact hy x hx
    rw [← hL]
    have h1 := LinearMap.finrank_range_add_finrank_ker (L : E →ₗ[ℝ] F)
    rw [LinearMap.range_eq_top.2 hs, finrank_top] at h1
    exact (add_comm _ _).trans h1
  refine ⟨fun x hx => ?_, fun ⟨x, hx⟩ => by have := hrk x hx; omega, fun _ => isClosed_singleton.preimage hf.continuous⟩
  have hx' : f x = y := hx
  obtain ⟨φ, h1, h2, -, h4⟩ := exists_slice_chart hk hf (hy x hx')
  exact ⟨φ, h1, h2, LinearMap.ker (diff (E := E) (F := F) f x : E →ₗ[ℝ] F), by have := hrk x hx'; omega, fun z hz => by rw [← h4 z hz, hx']; rfl⟩

end Thousand.Preimage
