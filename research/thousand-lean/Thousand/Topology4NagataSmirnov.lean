import Mathlib.Topology.Metrizable.Urysohn
import Mathlib.Topology.UrysohnsLemma
import Mathlib.Topology.ContinuousMap.Bounded.Basic
import Mathlib.Topology.MetricSpace.Thickening
import Mathlib.Order.CompletePartialOrder
import Mathlib.Tactic

/-! # The metrization theorems of Nagata–Smirnov and Bing -/

open Set Topology TopologicalSpace Filter

namespace Thousand.Topology4NagataSmirnov

universe u

variable {X : Type u} [TopologicalSpace X]

/-- A locally finite family of sets: every point has a neighbourhood that meets only finitely many members. -/
def IsLocallyFinite (𝓑 : Set (Set X)) : Prop := ∀ x, ∃ t ∈ 𝓝 x, {s ∈ 𝓑 | (s ∩ t).Nonempty}.Finite

/-- A discrete family of sets: every point has a neighbourhood that meets at most one member. -/
def IsDiscreteFamily (𝓑 : Set (Set X)) : Prop := ∀ x, ∃ t ∈ 𝓝 x, {s ∈ 𝓑 | (s ∩ t).Nonempty}.Subsingleton

theorem IsDiscreteFamily.isLocallyFinite {𝓑 : Set (Set X)} (h : IsDiscreteFamily 𝓑) : IsLocallyFinite 𝓑 := fun x => by
  obtain ⟨t, ht, h⟩ := h x; exact ⟨t, ht, h.finite⟩

theorem IsLocallyFinite.coe {𝓑 : Set (Set X)} (h : IsLocallyFinite 𝓑) (𝓢 : Set (Set X)) (hS : 𝓢 ⊆ 𝓑) :
    LocallyFinite fun s : 𝓢 => (s : Set X) := fun x => by
  obtain ⟨t, ht, h⟩ := h x
  refine ⟨t, ht, ?_⟩
  refine Set.Finite.of_finite_image (h.subset ?_) (Subtype.val_injective.injOn)
  rintro _ ⟨s, hs, rfl⟩
  exact ⟨hS s.2, hs⟩

/-- The union of the members of `𝓑` whose closure is in `U`. -/
def W (𝓑 : Set (Set X)) (U : Set X) : Set X := ⋃ s : {s ∈ 𝓑 | closure s ⊆ U}, (s : Set X)

theorem closure_W {𝓑 : Set (Set X)} (h : IsLocallyFinite 𝓑) (U : Set X) : closure (W 𝓑 U) ⊆ U := by
  rw [W, (h.coe _ (sep_subset _ _)).closure_iUnion]
  exact iUnion_subset fun s => s.2.2

section main

variable {𝓑 : ℕ → Set (Set X)} (hb : IsTopologicalBasis (⋃ n, 𝓑 n)) (hl : ∀ n, IsLocallyFinite (𝓑 n))

include hb in
theorem isOpen_mem {n : ℕ} {s : Set X} (hs : s ∈ 𝓑 n) : IsOpen s := hb.isOpen (mem_iUnion.2 ⟨n, hs⟩)

include hb in
theorem exists_W [RegularSpace X] {U : Set X} (hU : IsOpen U) {x : X} (hx : x ∈ U) : ∃ n, x ∈ W (𝓑 n) U := by
  obtain ⟨s, hs, hxs, hsU⟩ := hb.exists_closure_subset (hU.mem_nhds hx)
  obtain ⟨n, hn⟩ := mem_iUnion.1 hs
  exact ⟨n, mem_iUnion.2 ⟨⟨s, hn, hsU⟩, hxs⟩⟩

include hb hl in
theorem normal [RegularSpace X] : NormalSpace X := by
  have h (s t : Set X) (ht : IsClosed t) (hst : Disjoint s t) : HasSeparatingCover s t := by
    refine ⟨fun n => W (𝓑 n) tᶜ, fun x hx => ?_, fun n => ⟨?_, ?_⟩⟩
    · obtain ⟨n, hn⟩ := exists_W hb ht.isOpen_compl (x := x) (disjoint_left.1 hst hx)
      exact mem_iUnion.2 ⟨n, hn⟩
    · exact isOpen_iUnion fun s => isOpen_mem hb s.2.1
    · exact disjoint_left.2 fun x hx => closure_W (hl n) _ hx
  exact ⟨fun s t hs ht hst => hasSeparatingCovers_iff_separatedNhds.1 ⟨h s t ht hst, h t s hs hst.symm⟩⟩

include hb hl in
theorem exists_map [RegularSpace X] (n m : ℕ) : ∃ (Y : Type u) (_ : PseudoMetricSpace Y) (F : X → Y), Continuous F ∧
    ∀ U ∈ 𝓑 n, ∀ x ∈ W (𝓑 m) U, ∀ y, dist (F y) (F x) < 1 → y ∈ U := by
  have := normal hb hl
  let _ : TopologicalSpace (𝓑 n) := ⊥
  have : DiscreteTopology (𝓑 n) := ⟨rfl⟩
  have h1 (U : 𝓑 n) : ∃ f : C(X, ℝ), EqOn f 0 (U : Set X)ᶜ ∧ EqOn f 1 (closure (W (𝓑 m) U)) ∧ ∀ x, f x ∈ Icc (0 : ℝ) 1 :=
    exists_continuous_zero_one_of_isClosed (isOpen_mem hb U.2).isClosed_compl isClosed_closure
      (disjoint_left.2 fun _ hx h => hx (closure_W (hl m) _ h))
  choose f hf0 hf1 hf using h1
  let F : X → BoundedContinuousFunction (𝓑 n) ℝ := fun x =>
    ⟨⟨fun U => f U x, continuous_of_discreteTopology⟩, 1, fun U V => Real.dist_le_of_mem_Icc_01 (hf _ _) (hf _ _)⟩
  refine ⟨_, inferInstance, F, ?_, fun U hU x hx y hy => ?_⟩
  · refine continuous_iff_continuousAt.2 fun x => Metric.tendsto_nhds.2 fun ε hε => ?_
    obtain ⟨t, ht, hfin⟩ := (hl n).coe _ subset_rfl x
    have h2 : ∀ᶠ y in 𝓝 x, ∀ U ∈ {U : 𝓑 n | ((U : Set X) ∩ t).Nonempty}, dist (f U y) (f U x) < ε / 2 :=
      (eventually_all_finite hfin).2 fun U _ => (f U).continuous.tendsto x (Metric.ball_mem_nhds _ (half_pos hε))
    filter_upwards [h2, ht] with y hy hyt
    refine lt_of_le_of_lt ((BoundedContinuousFunction.dist_le (half_pos hε).le).2 fun U => ?_) (half_lt_self hε)
    by_cases hU : ((U : Set X) ∩ t).Nonempty
    · exact (hy U hU).le
    · have h3 (z) (hz : z ∈ t) : f U z = 0 := hf0 U fun h => hU ⟨z, h, hz⟩
      change dist (f U y) (f U x) ≤ ε / 2
      rw [h3 y hyt, h3 x (mem_of_mem_nhds ht), dist_self]; exact (half_pos hε).le
  · by_contra hyU
    have h2 := (BoundedContinuousFunction.dist_coe_le_dist (f := F y) (g := F x) ⟨U, hU⟩).trans_lt hy
    have h3 : f ⟨U, hU⟩ y = 0 := hf0 ⟨U, hU⟩ hyU
    have h4 : f ⟨U, hU⟩ x = 1 := hf1 ⟨U, hU⟩ (subset_closure hx)
    change dist (f ⟨U, hU⟩ y) (f ⟨U, hU⟩ x) < 1 at h2
    rw [h3, h4] at h2; norm_num at h2

include hb hl in
theorem metrizable_of_basis [T3Space X] : MetrizableSpace X := by
  choose Y hY F hF h using exists_map hb hl
  let G : X → ∀ q : ℕ × ℕ, Y q.1 q.2 := fun x q => F q.1 q.2 x
  have hG : IsInducing G := by
    refine isInducing_iff_nhds.2 fun x => le_antisymm ?_ ?_
    · exact (continuous_pi fun q => hF q.1 q.2).continuousAt.tendsto.le_comap
    · refine hb.nhds_hasBasis.ge_iff.2 fun U hU => ?_
      obtain ⟨n, hn⟩ := mem_iUnion.1 hU.1
      obtain ⟨m, hm⟩ := exists_W hb (isOpen_mem hb hn) hU.2
      refine mem_comap.2 ⟨{g | dist (g (n, m)) (G x (n, m)) < 1}, ?_, fun y hy => h n m U hn x hm y hy⟩
      exact (isOpen_lt ((continuous_apply (n, m)).dist continuous_const) continuous_const).mem_nhds
        (show dist (G x (n, m)) (G x (n, m)) < 1 by rw [dist_self]; exact zero_lt_one)
  have := hG.pseudoMetrizableSpace
  exact inferInstance

end main

/-! ### Bases of metric spaces -/

/-- A refinement of Stone's theorem: every cover of a metric space by open sets has an open refinement that is a countable union
of discrete families. -/
theorem exists_discrete_refinement {Y : Type*} [PseudoMetricSpace Y] {ι : Type*} (U : ι → Set Y) (hU : ∀ i, IsOpen (U i)) (hc : ⋃ i, U i = univ) :
    ∃ 𝓓 : ℕ → Set (Set Y), (∀ n, IsDiscreteFamily (𝓓 n)) ∧ (∀ n, ∀ s ∈ 𝓓 n, IsOpen s ∧ ∃ i, s ⊆ U i) ∧ ∀ x, ∃ n, ∃ s ∈ 𝓓 n, x ∈ s := by
  classical
  let r : ι → ι → Prop := WellOrderingRel
  have hr : IsWellOrder ι r := WellOrderingRel.isWellOrder
  let δ : ℕ → ℝ := fun n => 1 / (n + 1)
  have hδ (n) : 0 < δ n := Nat.one_div_pos_of_nat
  let T : ℕ → ι → Set Y := fun n i => {x | Metric.ball x (δ n) ⊆ U i ∧ ∀ j, r j i → x ∉ U j}
  let E : ℕ → ι → Set Y := fun n i => Metric.thickening (δ n / 3) (T n i)
  have key (n i j x y) (hx : x ∈ E n i) (hy : y ∈ E n j) (hxy : dist x y < δ n / 3) : i = j := by
    obtain ⟨x', hx', h1⟩ := Metric.mem_thickening_iff.1 hx
    obtain ⟨y', hy', h2⟩ := Metric.mem_thickening_iff.1 hy
    have h3 : dist x' y' < δ n := by
      have := dist_triangle4 x' x y y'
      rw [dist_comm x' x] at this; linarith
    rcases trichotomous_of r i j with h | h | h
    · exact absurd (hx'.1 (by rw [Metric.mem_ball, dist_comm]; exact h3)) (hy'.2 i h)
    · exact h
    · exact absurd (hy'.1 (Metric.mem_ball.2 h3)) (hx'.2 j h)
  refine ⟨fun n => range (E n), fun n x => ?_, ?_, fun x => ?_⟩
  · refine ⟨Metric.ball x (δ n / 6), Metric.ball_mem_nhds _ (by have := hδ n; linarith), ?_⟩
    rintro _ ⟨⟨i, rfl⟩, y, hy, hyx⟩ _ ⟨⟨j, rfl⟩, z, hz, hzx⟩
    rw [key n i j y z hy hz (by
      have := dist_triangle_right y z x
      rw [Metric.mem_ball] at hyx hzx; linarith)]
  · rintro n _ ⟨i, rfl⟩
    refine ⟨Metric.isOpen_thickening, i, fun x hx => ?_⟩
    obtain ⟨y, hy, h⟩ := Metric.mem_thickening_iff.1 hx
    exact hy.1 (Metric.mem_ball.2 (h.trans (by have := hδ n; linarith)))
  · have hne : {i | x ∈ U i}.Nonempty := by
      have : x ∈ ⋃ i, U i := by rw [hc]; trivial
      exact mem_iUnion.1 this
    have hwf : WellFounded r := hr.wf
    let i := hwf.min _ hne
    obtain ⟨ε, hε, h1⟩ := Metric.isOpen_iff.1 (hU i) x (hwf.min_mem _ hne)
    obtain ⟨n, hn⟩ := exists_nat_one_div_lt hε
    refine ⟨n, E n i, ⟨i, rfl⟩, Metric.self_subset_thickening (by have := hδ n; linarith) _ ?_⟩
    exact ⟨(Metric.ball_subset_ball hn.le).trans h1, fun j hj hx => hwf.not_lt_min _ hx hj⟩

theorem exists_basis [MetrizableSpace X] : ∃ 𝓑 : ℕ → Set (Set X), IsTopologicalBasis (⋃ n, 𝓑 n) ∧ ∀ n, IsDiscreteFamily (𝓑 n) := by
  letI := metrizableSpaceMetric X
  have h1 (k : ℕ) := exists_discrete_refinement (fun x : X => Metric.ball x (1 / (k + 1 : ℝ))) (fun x => Metric.isOpen_ball)
    (eq_univ_of_forall fun x => mem_iUnion.2 ⟨x, Metric.mem_ball_self Nat.one_div_pos_of_nat⟩)
  choose 𝓓 h1 h2 h3 using h1
  refine ⟨fun n => 𝓓 n.unpair.1 n.unpair.2, isTopologicalBasis_of_isOpen_of_nhds ?_ ?_, fun n => h1 _ _⟩
  · intro s hs
    obtain ⟨n, hn⟩ := mem_iUnion.1 hs
    exact (h2 _ _ s hn).1
  · intro x U hx hU
    obtain ⟨ε, hε, hεU⟩ := Metric.isOpen_iff.1 hU x hx
    obtain ⟨k, hk⟩ := exists_nat_one_div_lt (half_pos hε)
    obtain ⟨n, s, hs, hxs⟩ := h3 k x
    obtain ⟨-, y, hy⟩ := h2 k n s hs
    refine ⟨s, mem_iUnion.2 ⟨Nat.pair k n, by simpa using hs⟩, hxs, fun z hz => hεU ?_⟩
    have h4 := Metric.mem_ball.1 (hy hxs)
    have h5 := Metric.mem_ball.1 (hy hz)
    have := dist_triangle_right z x y
    exact Metric.mem_ball.2 (by linarith)

/-- Q2621667, **Nagata–Smirnov metrization theorem**: a topological space is metrizable iff it is regular and Hausdorff and has a
basis that is a countable union of locally finite families of sets. -/
theorem nagata_smirnov : MetrizableSpace X ↔
    T3Space X ∧ ∃ 𝓑 : ℕ → Set (Set X), IsTopologicalBasis (⋃ n, 𝓑 n) ∧ ∀ n, IsLocallyFinite (𝓑 n) := by
  refine ⟨fun _ => ⟨inferInstance, ?_⟩, fun ⟨_, 𝓑, hb, hl⟩ => metrizable_of_basis hb hl⟩
  obtain ⟨𝓑, h1, h2⟩ := exists_basis (X := X)
  exact ⟨𝓑, h1, fun n => (h2 n).isLocallyFinite⟩

/-- Q17081508, **Bing metrization theorem**: a topological space is metrizable iff it is regular and Hausdorff and has a
basis that is a countable union of discrete families of sets. -/
theorem bing : MetrizableSpace X ↔
    T3Space X ∧ ∃ 𝓑 : ℕ → Set (Set X), IsTopologicalBasis (⋃ n, 𝓑 n) ∧ ∀ n, IsDiscreteFamily (𝓑 n) :=
  ⟨fun _ => ⟨inferInstance, exists_basis⟩, fun ⟨_, _, hb, hl⟩ => metrizable_of_basis hb fun n => (hl n).isLocallyFinite⟩

end Thousand.Topology4NagataSmirnov
