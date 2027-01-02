import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.LeftRightNhds
import Mathlib.Topology.Order.Monotone

/-! # Froda's theorem -/

open Filter Topology Set

namespace Thousand.Froda

/-- `f` has a discontinuity of the first kind at the point `x` of `I`: it is discontinuous at `x` (within `I`), and the
limits from the left and from the right exist. At an end point of `I` the limit from outside is no condition. -/
structure FirstKind {E : Type*} [TopologicalSpace E] (f : ℝ → E) (I : Set ℝ) (x : ℝ) : Prop where
  mem : x ∈ I
  not_cont : ¬ ContinuousWithinAt f I x
  left : ∃ l, Tendsto f (𝓝[I ∩ Iio x] x) (𝓝 l)
  right : ∃ l, Tendsto f (𝓝[I ∩ Ioi x] x) (𝓝 l)

variable {E : Type*} [PseudoMetricSpace E]

/-- The points of `I` at which `f` oscillates by at least `ε`. -/
def Osc (f : ℝ → E) (I : Set ℝ) (ε : ℝ) : Set ℝ :=
  {x | x ∈ I ∧ ¬ ∃ a, ∀ᶠ y in 𝓝[I] x, dist (f y) a < ε}

lemma not_osc_side {f : ℝ → E} {I S : Set ℝ} {x : ℝ} {ε : ℝ} (hε : 0 < ε) (hS : IsOpen S)
    (h : ∃ l, Tendsto f (𝓝[I ∩ S] x) (𝓝 l)) : ∀ᶠ y in 𝓝[I ∩ S] x, y ∉ Osc f I ε := by
  obtain ⟨l, hl⟩ := h
  have h1 := eventually_eventually_nhdsWithin.2 (hl.eventually (Metric.ball_mem_nhds l hε))
  filter_upwards [h1, self_mem_nhdsWithin] with y hy hyS hO
  rw [inter_comm, nhdsWithin_inter_of_mem (mem_nhdsWithin_of_mem_nhds (hS.mem_nhds hyS.2))] at hy
  exact hO.2 ⟨l, hy⟩

lemma countable_osc (f : ℝ → E) (I : Set ℝ) {ε : ℝ} (hε : 0 < ε) :
    {x | FirstKind f I x ∧ x ∈ Osc f I ε}.Countable := by
  set D := {x | FirstKind f I x ∧ x ∈ Osc f I ε} with hD
  have : DiscreteTopology D := by
    rw [discreteTopology_subtype_iff]
    intro x hx
    have h1 := not_osc_side hε isOpen_Iio hx.1.left
    have h2 := not_osc_side hε isOpen_Ioi hx.1.right
    rw [inf_principal_eq_bot, mem_nhdsWithin_iff_eventually]
    have h3 := eventually_nhdsWithin_iff.1 h1
    have h4 := eventually_nhdsWithin_iff.1 h2
    filter_upwards [h3, h4] with y h5 h6 hne hyD
    rcases lt_or_gt_of_ne (show y ≠ x from hne) with h | h
    · exact h5 ⟨hyD.1.mem, h⟩ hyD.2
    · exact h6 ⟨hyD.1.mem, h⟩ hyD.2
  exact Set.countable_coe_iff.1 (TopologicalSpace.separableSpace_iff_countable.1 inferInstance)

/-- Q5505114, **Froda's theorem**: the set of discontinuities of the first kind of a function `f` on an interval `I` (or
on any set of real numbers) is at most countable. -/
theorem froda (f : ℝ → E) (I : Set ℝ) : {x | FirstKind f I x}.Countable := by
  refine (countable_iUnion fun n : ℕ => countable_osc f I (ε := 1 / ((n : ℝ) + 1)) (by positivity)).mono ?_
  intro x hx
  by_contra hcon
  simp only [mem_iUnion, not_exists] at hcon
  refine hx.not_cont (Metric.tendsto_nhds.2 fun ε hε => ?_)
  obtain ⟨n, hn⟩ := exists_nat_one_div_lt (show 0 < ε / 2 by positivity)
  have h1 : x ∉ Osc f I (1 / ((n : ℝ) + 1)) := fun h => hcon n ⟨hx, h⟩
  have h2 : ∃ a, ∀ᶠ y in 𝓝[I] x, dist (f y) a < 1 / ((n : ℝ) + 1) := by
    by_contra h; exact h1 ⟨hx.mem, h⟩
  obtain ⟨a, ha⟩ := h2
  have h3 := ha.self_of_nhdsWithin hx.mem
  filter_upwards [ha] with y hy
  linarith [dist_triangle_right (f y) (f x) a]

/-- The form for monotone functions: a monotone real function on an interval has at most countably many
discontinuities. -/
theorem froda_monotone {f : ℝ → ℝ} {I : Set ℝ} (hf : MonotoneOn f I) :
    {x ∈ I | ¬ ContinuousWithinAt f I x}.Countable :=
  hf.countable_not_continuousWithinAt

end Thousand.Froda
