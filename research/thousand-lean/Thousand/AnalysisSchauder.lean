import Discipline.EconomicsBrouwer
import Mathlib.Analysis.LocallyConvex.WithSeminorms
import Mathlib.Analysis.LocallyConvex.AbsConvex
import Mathlib.Analysis.LocallyConvex.AbsConvexOpen
import Mathlib.Analysis.Convex.StdSimplex

/-! # The fixed point theorems of Schauder and Tikhonov

The general statement is `fixed_point`: a continuous self-map of a nonempty convex subset `C` of a
Hausdorff locally convex space has a fixed point if its image lies in a compact subset of `C`. It follows
from Brouwer's theorem (proved in `Discipline.EconomicsBrouwer`) by Schauder's projections. -/

open Set Filter Topology NNReal

namespace Thousand.Schauder

variable {E : Type*} [AddCommGroup E] [Module ℝ E] [TopologicalSpace E]

/-- Schauder's projection argument: `f` moves some point of `C` by less than `1` in a given continuous
seminorm `p`. -/
lemma exists_approx [IsTopologicalAddGroup E] [ContinuousSMul ℝ E] {C L : Set E} (hC : Convex ℝ C)
    (hne : C.Nonempty) (hL : IsCompact L) (hLC : L ⊆ C)
    {f : E → E} (hf : ContinuousOn f C) (hm : MapsTo f C L) (p : Seminorm ℝ E) (hp : Continuous p) :
    ∃ x ∈ C, p (f x - x) < 1 := by
  -- a finite net of `L`
  obtain ⟨t, htL, ht⟩ := hL.elim_nhds_subcover (fun y => {z | p (z - y) < 1}) fun y _ =>
    (isOpen_lt (hp.comp (continuous_id.sub continuous_const)) continuous_const).mem_nhds (by simp)
  have hcov : ∀ z ∈ L, ∃ i : t, p (z - i) < 1 := by
    intro z hz
    obtain ⟨y, hy, hzy⟩ := mem_iUnion₂.1 (ht hz)
    exact ⟨⟨y, hy⟩, hzy⟩
  classical
  haveI : Nonempty t := by
    obtain ⟨c, hc⟩ := hne
    exact ⟨(hcov _ (hm hc)).choose⟩
  let g : t → E → ℝ := fun i z => max 0 (1 - p (z - i))
  have hg0 : ∀ i z, 0 ≤ g i z := fun i z => le_max_left _ _
  have hgc : ∀ i, Continuous (g i) := fun i => by
    have := hp.comp (continuous_id.sub (continuous_const (y := (i : E))))
    exact continuous_const.max (continuous_const.sub this)
  have hgpos : ∀ z ∈ L, 0 < ∑ i, g i z := by
    intro z hz
    obtain ⟨i, hi⟩ := hcov z hz
    exact Finset.sum_pos' (fun i _ => hg0 i z)
      ⟨i, Finset.mem_univ _, lt_max_of_lt_right (sub_pos.2 hi)⟩
  let Φ : (t → ℝ) → E := fun l => ∑ i, l i • (i : E)
  have hΦc : Continuous Φ := by fun_prop
  have hΦ : ∀ l ∈ stdSimplex ℝ t, Φ l ∈ C := fun l hl =>
    hC.sum_mem (fun i _ => hl.1 i) hl.2 fun i _ => hLC (htL i i.2)
  let G : (t → ℝ) → (t → ℝ) := fun l i => g i (f (Φ l)) / ∑ j, g j (f (Φ l))
  have hfΦ : ContinuousOn (fun l => f (Φ l)) (stdSimplex ℝ t) :=
    hf.comp hΦc.continuousOn hΦ
  have hGc : ContinuousOn G (stdSimplex ℝ t) := by
    refine continuousOn_pi.2 fun i => ContinuousOn.div ((hgc i).comp_continuousOn hfΦ)
      (continuousOn_finsetSum _ fun j _ => (hgc j).comp_continuousOn hfΦ) fun l hl => ?_
    exact (hgpos _ (hm (hΦ l hl))).ne'
  obtain ⟨l, hl, hfix⟩ := Discipline.Brouwer.brouwer (isCompact_stdSimplex ℝ t)
    (convex_stdSimplex ℝ t) ⟨_, single_mem_stdSimplex ℝ (Classical.arbitrary t)⟩ hGc fun l hl =>
      ⟨fun i => div_nonneg (hg0 _ _) (Finset.sum_nonneg fun j _ => hg0 j _), by
        rw [← Finset.sum_div]; exact div_self (hgpos _ (hm (hΦ l hl))).ne'⟩
  refine ⟨Φ l, hΦ l hl, ?_⟩
  set z := f (Φ l)
  -- `z - Φ l` is a convex combination of vectors `z - i` of seminorm less than 1
  have h1 : z - Φ l = ∑ i, l i • (z - (i : E)) := by
    simp only [smul_sub, Finset.sum_sub_distrib, ← Finset.sum_smul, hl.2, one_smul, Φ]
  have h2 : ∀ i, l i * p (z - i) ≤ l i := by
    intro i
    by_cases hi : p (z - i) < 1
    · exact mul_le_of_le_one_right (hl.1 i) hi.le
    · have : l i = 0 := by
        rw [← congrFun hfix i]
        simp only [G, g]
        rw [max_eq_left (by linarith [not_lt.1 hi]), zero_div]
      simp [this]
  obtain ⟨i, hi⟩ : ∃ i, 0 < l i := by
    by_contra hno
    push Not at hno
    have := Finset.sum_nonpos fun i (_ : i ∈ Finset.univ) => hno i
    linarith [hl.2]
  have h3 : p (z - i) < 1 := by
    by_contra h
    have : l i = 0 := by
      rw [← congrFun hfix i]
      simp only [G, g]
      rw [max_eq_left (by linarith [not_lt.1 h]), zero_div]
    linarith
  calc p (z - Φ l) ≤ ∑ i, p (l i • (z - (i : E))) := by
        rw [h1]; exact Finset.le_sum_of_subadditive p (map_zero p).le (map_add_le_add p) _ _
    _ = ∑ i, l i * p (z - i) := by
        simp only [map_smul_eq_mul, Real.norm_of_nonneg (hl.1 _)]
    _ < ∑ i, l i := Finset.sum_lt_sum (fun i _ => h2 i)
        ⟨i, Finset.mem_univ _, mul_lt_of_lt_one_right hi h3⟩
    _ = 1 := hl.2

/-- A continuous self-map `f` of a nonempty convex subset `C` of a Hausdorff locally convex space has a
fixed point if `f` maps `C` into a compact subset `L` of `C`. -/
theorem fixed_point [IsTopologicalAddGroup E] [ContinuousSMul ℝ E] [LocallyConvexSpace ℝ E] [T2Space E]
    {C L : Set E} (hC : Convex ℝ C) (hne : C.Nonempty) (hL : IsCompact L) (hLC : L ⊆ C)
    {f : E → E} (hf : ContinuousOn f C) (hm : MapsTo f C L) : ∃ x ∈ C, f x = x := by
  have happ : ∀ U ∈ 𝓝 (0 : E), ∃ x ∈ C, f x - x ∈ U := by
    intro U hU
    have hs := with_gaugeSeminormFamily (𝕜 := ℝ) (E := E)
    obtain ⟨s, r, hr, hsub⟩ := (hs.mem_nhds_iff 0 U).1 hU
    let c : ℝ≥0 := ⟨r⁻¹, (inv_pos.2 hr).le⟩
    obtain ⟨x, hx, hlt⟩ := exists_approx hC hne hL hLC hf hm
      ((c • s.sup (gaugeSeminormFamily ℝ E) : Seminorm ℝ E))
      ((hs.continuous_finsetSup_seminorm s).const_mul r⁻¹)
    refine ⟨x, hx, hsub ?_⟩
    rw [Seminorm.mem_ball_zero]
    have : r⁻¹ * s.sup (gaugeSeminormFamily ℝ E) (f x - x) < 1 := hlt
    rwa [inv_mul_lt_iff₀ hr, mul_one] at this
  haveI : NeBot (comap (fun x => f x - x) (𝓝 0) ⊓ 𝓟 C) := by
    rw [inf_principal_neBot_iff]
    rintro V ⟨U, hU, hUV⟩
    obtain ⟨x, hx, hxU⟩ := happ U hU
    exact ⟨x, hUV hxU, hx⟩
  obtain ⟨y, hy, hlim⟩ := hL.ultrafilter_le_nhds
    ((Ultrafilter.of (comap (fun x => f x - x) (𝓝 0) ⊓ 𝓟 C)).map f) (by
      refine tendsto_principal.2 ?_
      exact ((Ultrafilter.of_le _).trans inf_le_right) hm)
  set 𝒰 := Ultrafilter.of (comap (fun x => f x - x) (𝓝 0) ⊓ 𝓟 C)
  have h𝒰 : (𝒰 : Filter E) ≤ comap (fun x => f x - x) (𝓝 0) ⊓ 𝓟 C := Ultrafilter.of_le _
  have h1 : Tendsto f 𝒰 (𝓝 y) := hlim
  have h2 : Tendsto (fun x => f x - x) 𝒰 (𝓝 0) := tendsto_iff_comap.2 (h𝒰.trans inf_le_left)
  have h3 : Tendsto (fun x => x) 𝒰 (𝓝 y) := by simpa using h1.sub h2
  have h4 : Tendsto f 𝒰 (𝓝 (f y)) :=
    (hf y (hLC hy)).tendsto.comp (tendsto_nhdsWithin_iff.2 ⟨h3, h𝒰.trans inf_le_right (mem_principal_self C)⟩)
  exact ⟨y, hLC hy, tendsto_nhds_unique h4 h1⟩

/-- Q17089994X, **Tikhonov fixed-point theorem**: a continuous map of a nonempty compact convex subset of
a Hausdorff locally convex space into itself has a fixed point. -/
theorem tikhonov [IsTopologicalAddGroup E] [ContinuousSMul ℝ E] [LocallyConvexSpace ℝ E] [T2Space E]
    {K : Set E} (hK : IsCompact K) (hc : Convex ℝ K) (hne : K.Nonempty)
    {f : E → E} (hf : ContinuousOn f K) (hm : MapsTo f K K) : ∃ x ∈ K, f x = x :=
  fixed_point hc hne hK Subset.rfl hf hm

/-- Q656176, **Schauder fixed-point theorem**: let `C` be a nonempty closed convex subset of a real normed
space and `f : C → C` continuous with relatively compact image. Then `f` has a fixed point. In particular
every continuous self-map of a nonempty compact convex set has one. -/
theorem schauder {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {C : Set V} (hcl : IsClosed C)
    (hC : Convex ℝ C) (hne : C.Nonempty) {f : V → V} (hf : ContinuousOn f C) (hm : MapsTo f C C)
    (hcomp : IsCompact (closure (f '' C))) : ∃ x ∈ C, f x = x :=
  fixed_point hC hne hcomp (closure_minimal hm.image_subset hcl) hf
    fun _ hx => subset_closure (mem_image_of_mem f hx)

end Thousand.Schauder
