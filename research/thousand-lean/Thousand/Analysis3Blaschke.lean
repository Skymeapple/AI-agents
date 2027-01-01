import Mathlib.Topology.MetricSpace.Closeds
import Mathlib.Topology.UniformSpace.Closeds
import Mathlib.Analysis.Convex.Topology
import Mathlib.Analysis.Normed.Module.FiniteDimension

/-! # Blaschke's selection theorem -/

open Filter Topology Set Metric TopologicalSpace

namespace Thousand.Blaschke

/-- A limit of convex sets in the Hausdorff metric is convex. -/
lemma convex_limit {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {K : ℕ → Set E} {L : Set E}
    (hne : ∀ n, (K n).Nonempty) (hb : ∀ n, Bornology.IsBounded (K n)) (hconv : ∀ n, Convex ℝ (K n))
    (hL : L.Nonempty) (hLc : IsCompact L) (hd : Tendsto (fun n => hausdorffDist (K n) L) atTop (𝓝 0)) :
    Convex ℝ L := by
  have hfin : ∀ n, hausdorffEDist (K n) L ≠ ⊤ := fun n =>
    hausdorffEDist_ne_top_of_nonempty_of_bounded (hne _) hL (hb n) hLc.isBounded
  intro x hx y hy a b ha hb hab
  refine (hLc.isClosed.mem_iff_infDist_zero hL).2 (le_antisymm ?_ infDist_nonneg)
  refine le_of_forall_pos_le_add fun ε hε => ?_
  obtain ⟨n, hn⟩ := (hd.eventually (gt_mem_nhds (show 0 < ε / 2 by positivity))).exists
  have hn' : hausdorffDist L (K n) < ε / 2 := by rw [hausdorffDist_comm]; exact hn
  have hfin' : hausdorffEDist L (K n) ≠ ⊤ := by rw [hausdorffEDist_comm]; exact hfin n
  obtain ⟨x', hx', hxx⟩ := exists_dist_lt_of_hausdorffDist_lt hx hn' hfin'
  obtain ⟨y', hy', hyy⟩ := exists_dist_lt_of_hausdorffDist_lt hy hn' hfin'
  obtain ⟨z, hz, hzz⟩ := exists_dist_lt_of_hausdorffDist_lt (hconv _ hx' hy' ha hb hab) hn (hfin n)
  have h1 : dist (a • x + b • y) (a • x' + b • y') ≤ a * (ε / 2) + b * (ε / 2) := by
    refine (dist_add_add_le _ _ _ _).trans ?_
    rw [dist_smul₀, dist_smul₀, Real.norm_of_nonneg ha, Real.norm_of_nonneg hb]
    gcongr
  have h2 := infDist_le_dist_of_mem (x := a • x + b • y) hz
  have h3 := dist_triangle (a • x + b • y) (a • x' + b • y') z
  rw [← add_mul, hab, one_mul] at h1
  linarith

/-- Nonempty compact subsets of a totally bounded subset of a complete space have convergent subsequences. -/
lemma exists_subseq {α : Type*} [MetricSpace α] [CompleteSpace α] {B : Set α} (hB : TotallyBounded B)
    (k : ℕ → NonemptyCompacts α) (hk : ∀ n, (k n : Set α) ⊆ B) :
    ∃ (φ : ℕ → ℕ) (L : NonemptyCompacts α), StrictMono φ ∧ Tendsto (fun n => dist (k (φ n)) L) atTop (𝓝 0) := by
  have hS := NonemptyCompacts.totallyBounded_subsets_of_totallyBounded hB
  have hcl := hS.closure.isCompact_of_isClosed isClosed_closure
  obtain ⟨L, -, φ, hφ, hL⟩ := hcl.tendsto_subseq (x := k) fun n => subset_closure (hk n)
  exact ⟨φ, L, hφ, tendsto_iff_dist_tendsto_zero.1 hL⟩

/-- Q784049, **Blaschke selection theorem**: let `K n` be a sequence of nonempty compact convex sets contained in a bounded
subset of a finite-dimensional real normed space. Then some subsequence converges, in the Hausdorff metric, to a nonempty
compact convex set. -/
theorem blaschke {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E] {K : ℕ → Set E}
    {B : Set E} (hB : Bornology.IsBounded B) (hKB : ∀ n, K n ⊆ B) (hne : ∀ n, (K n).Nonempty)
    (hc : ∀ n, IsCompact (K n)) (hconv : ∀ n, Convex ℝ (K n)) :
    ∃ (φ : ℕ → ℕ) (L : Set E), StrictMono φ ∧ L.Nonempty ∧ IsCompact L ∧ Convex ℝ L ∧
      Tendsto (fun n => hausdorffDist (K (φ n)) L) atTop (𝓝 0) := by
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨φ, L, hφ, hL⟩ := exists_subseq (hB.isCompact_closure.totallyBounded.subset subset_closure)
    (fun n => ⟨⟨K n, hc n⟩, hne n⟩) hKB
  have hd : Tendsto (fun n => hausdorffDist (K (φ n)) (L : Set E)) atTop (𝓝 0) := hL
  exact ⟨φ, L, hφ, L.nonempty, L.isCompact, convex_limit (fun n => hne (φ n)) (fun n => (hc _).isBounded)
    (fun n => hconv _) L.nonempty L.isCompact hd, hd⟩

end Thousand.Blaschke
