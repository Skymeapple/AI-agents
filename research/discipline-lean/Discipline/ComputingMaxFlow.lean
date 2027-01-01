import Mathlib

/-! # Max-flow min-cut (73) -/

namespace Discipline.MaxFlow

open Finset Filter Topology

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- `f` is a flow from `s` to `t` in the network with capacities `c`: it respects the capacities, and at
each vertex other than `s` and `t` as much flows out as in. No edge from `u` to `v` means `c u v = 0`. -/
structure IsFlow (c : V → V → ℝ) (s t : V) (f : V → V → ℝ) : Prop where
  nonneg : ∀ u v, 0 ≤ f u v
  le_cap : ∀ u v, f u v ≤ c u v
  conserve : ∀ v, v ≠ s → v ≠ t → ∑ u, f v u = ∑ u, f u v

/-- The net flow out of a vertex. -/
def net (f : V → V → ℝ) (v : V) : ℝ := ∑ u, f v u - ∑ u, f u v

/-- The value of a flow: the net flow out of the source. -/
def value (f : V → V → ℝ) (s : V) : ℝ := net f s

/-- The capacity of the cut `S`: the total capacity of the edges that leave `S`. -/
def cutCapacity (c : V → V → ℝ) (S : Finset V) : ℝ := ∑ u ∈ S, ∑ v ∈ Sᶜ, c u v

/-- The net flow out of a set of vertices is the flow across its boundary. -/
theorem sum_net (f : V → V → ℝ) (S : Finset V) :
    ∑ v ∈ S, net f v = ∑ u ∈ S, ∑ v ∈ Sᶜ, f u v - ∑ u ∈ S, ∑ v ∈ Sᶜ, f v u := by
  have h1 : ∀ v, ∑ u, f v u = ∑ u ∈ S, f v u + ∑ u ∈ Sᶜ, f v u := fun v => (sum_add_sum_compl S _).symm
  have h2 : ∀ v, ∑ u, f u v = ∑ u ∈ S, f u v + ∑ u ∈ Sᶜ, f u v := fun v => (sum_add_sum_compl S _).symm
  simp only [net, h1, h2, sum_sub_distrib, sum_add_distrib]
  rw [sum_comm (s := S) (t := S)]
  ring

theorem IsFlow.value_eq {c : V → V → ℝ} {s t : V} {f : V → V → ℝ} (hf : IsFlow c s t f) {S : Finset V}
    (hs : s ∈ S) (ht : t ∉ S) :
    value f s = ∑ u ∈ S, ∑ v ∈ Sᶜ, f u v - ∑ u ∈ S, ∑ v ∈ Sᶜ, f v u := by
  rw [← sum_net, value, Finset.sum_eq_single_of_mem s hs]
  intro v hv hvs
  rw [net, hf.conserve v hvs (fun e => ht (e ▸ hv)), sub_self]

/-- Weak duality: the value of a flow is at most the capacity of a cut. -/
theorem IsFlow.value_le {c : V → V → ℝ} {s t : V} {f : V → V → ℝ} (hf : IsFlow c s t f) {S : Finset V}
    (hs : s ∈ S) (ht : t ∉ S) : value f s ≤ cutCapacity c S := by
  rw [hf.value_eq hs ht]
  have h1 : ∑ u ∈ S, ∑ v ∈ Sᶜ, f u v ≤ cutCapacity c S :=
    sum_le_sum fun u _ => sum_le_sum fun v _ => hf.le_cap u v
  have h2 : 0 ≤ ∑ u ∈ S, ∑ v ∈ Sᶜ, f v u := sum_nonneg fun u _ => sum_nonneg fun v _ => hf.nonneg v u
  linarith

/-- Vertices that can be reached from `s` in the residual network of `f`. -/
inductive Residual (c f : V → V → ℝ) (s : V) : V → Prop
  | source : Residual c f s s
  | forward {u v : V} : Residual c f s u → f u v < c u v → Residual c f s v
  | backward {u v : V} : Residual c f s u → 0 < f v u → Residual c f s v

/-- One unit on the edge from `a` to `b`. -/
def unit (a b : V) : V → V → ℝ := fun x y => if x = a ∧ y = b then 1 else 0

theorem net_unit (a b v : V) :
    net (unit a b) v = (if v = a then 1 else 0) - (if v = b then 1 else 0) := by
  simp only [net, unit, ite_and]
  congr 1
  · split_ifs <;> simp
  · simp

theorem net_add_smul (f g : V → V → ℝ) (ε : ℝ) (v : V) :
    net (fun x y => f x y + ε * g x y) v = net f v + ε * net g v := by
  simp only [net, sum_add_distrib, ← mul_sum]
  ring

/-- Along residual edges one unit can be sent from `s` to `v`, in a direction that leads to no edge over
its capacity and to no negative edge. -/
theorem Residual.exists_direction {c f : V → V → ℝ} {s v : V} (h : Residual c f s v) :
    ∃ g : V → V → ℝ, (∀ x y, f x y = c x y → g x y ≤ 0) ∧ (∀ x y, f x y = 0 → 0 ≤ g x y) ∧
      ∀ x, net g x = (if x = s then 1 else 0) - (if x = v then 1 else 0) := by
  induction h with
  | source => exact ⟨fun _ _ => 0, by simp, by simp, by simp [net]⟩
  | @forward u v _ hlt ih =>
    obtain ⟨g, h1, h2, h3⟩ := ih
    refine ⟨fun x y => g x y + 1 * unit u v x y, fun x y e => ?_, fun x y e => ?_, fun x => ?_⟩
    · have : ¬ (x = u ∧ y = v) := by rintro ⟨rfl, rfl⟩; exact hlt.ne e
      simpa [unit, this] using h1 x y e
    · have : 0 ≤ unit u v x y := by unfold unit; split_ifs <;> norm_num
      linarith [h2 x y e]
    · rw [net_add_smul, h3, net_unit]; ring
  | @backward u v _ hpos ih =>
    obtain ⟨g, h1, h2, h3⟩ := ih
    refine ⟨fun x y => g x y + (-1) * unit v u x y, fun x y e => ?_, fun x y e => ?_, fun x => ?_⟩
    · have : 0 ≤ unit v u x y := by unfold unit; split_ifs <;> norm_num
      linarith [h1 x y e]
    · have : ¬ (x = v ∧ y = u) := by rintro ⟨rfl, rfl⟩; exact hpos.ne' e
      simpa [unit, this] using h2 x y e
    · rw [net_add_smul, h3, net_unit]; ring

/-- If `t` can be reached in the residual network, the flow can be improved. -/
theorem IsFlow.exists_better {c : V → V → ℝ} {s t : V} (hst : s ≠ t) {f : V → V → ℝ}
    (hf : IsFlow c s t f) (h : Residual c f s t) : ∃ f', IsFlow c s t f' ∧ value f s < value f' s := by
  obtain ⟨g, h1, h2, h3⟩ := h.exists_direction
  have key : ∀ᶠ ε : ℝ in 𝓝[>] 0, ∀ x y, 0 ≤ f x y + ε * g x y ∧ f x y + ε * g x y ≤ c x y := by
    rw [eventually_all]; intro x
    rw [eventually_all]; intro y
    have hlim : Tendsto (fun ε : ℝ => f x y + ε * g x y) (𝓝[>] 0) (𝓝 (f x y)) := by
      have : Continuous fun ε : ℝ => f x y + ε * g x y := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    have hpos : ∀ᶠ ε : ℝ in 𝓝[>] 0, 0 < ε := self_mem_nhdsWithin
    refine Filter.Eventually.and ?_ ?_
    · rcases (hf.nonneg x y).eq_or_lt with e | e
      · filter_upwards [hpos] with ε hε
        rw [← e, zero_add]; exact mul_nonneg hε.le (h2 x y e.symm)
      · filter_upwards [hlim.eventually (lt_mem_nhds e)] with ε hε using hε.le
    · rcases (hf.le_cap x y).eq_or_lt with e | e
      · filter_upwards [hpos] with ε hε
        rw [← e]; linarith [mul_nonneg hε.le (neg_nonneg.2 (h1 x y e))]
      · filter_upwards [hlim.eventually (gt_mem_nhds e)] with ε hε using hε.le
  obtain ⟨ε, hε, hpos⟩ := (key.and (self_mem_nhdsWithin : ∀ᶠ ε : ℝ in 𝓝[>] 0, 0 < ε)).exists
  refine ⟨fun x y => f x y + ε * g x y, ⟨fun x y => (hε x y).1, fun x y => (hε x y).2,
    fun v hvs hvt => ?_⟩, ?_⟩
  · have := net_add_smul f g ε v
    rw [h3, if_neg hvs, if_neg hvt, net, net, hf.conserve v hvs hvt] at this
    linarith
  · rw [value, value, net_add_smul, h3, if_pos rfl, if_neg hst]
    linarith

/-- There is a flow of maximal value. -/
theorem exists_max_flow {c : V → V → ℝ} (hc : ∀ u v, 0 ≤ c u v) (s t : V) :
    ∃ f, IsFlow c s t f ∧ ∀ f', IsFlow c s t f' → value f' s ≤ value f s := by
  have hK : IsCompact {f : V → V → ℝ | IsFlow c s t f} := by
    have hbox : IsCompact (Set.Icc (0 : V → V → ℝ) c) := isCompact_Icc
    refine hbox.of_isClosed_subset ?_ fun f hf => ⟨fun u v => hf.nonneg u v, fun u v => hf.le_cap u v⟩
    have e : {f : V → V → ℝ | IsFlow c s t f} =
        (⋂ u, ⋂ v, {f | 0 ≤ f u v}) ∩ (⋂ u, ⋂ v, {f | f u v ≤ c u v}) ∩
          ⋂ v, ⋂ (_ : v ≠ s), ⋂ (_ : v ≠ t), {f | ∑ u, f v u = ∑ u, f u v} := by
      ext f
      simp only [Set.mem_inter_iff, Set.mem_iInter, Set.mem_setOf_eq]
      exact ⟨fun h => ⟨⟨h.1, h.2⟩, h.3⟩, fun h => ⟨h.1.1, h.1.2, h.2⟩⟩
    rw [e]
    refine ((isClosed_iInter fun u => isClosed_iInter fun v => ?_).inter
      (isClosed_iInter fun u => isClosed_iInter fun v => ?_)).inter
      (isClosed_iInter fun v => isClosed_iInter fun _ => isClosed_iInter fun _ => ?_)
    · exact isClosed_le (by fun_prop) (by fun_prop)
    · exact isClosed_le (by fun_prop) (by fun_prop)
    · exact isClosed_eq (by fun_prop) (by fun_prop)
  have hcont : Continuous fun f : V → V → ℝ => value f s := by unfold value net; fun_prop
  exact hK.exists_isMaxOn ⟨fun _ _ => 0, fun _ _ => le_rfl, hc, by simp⟩ hcont.continuousOn

/-- Entry 73, **max-flow min-cut**: in a finite network with nonnegative real capacities there are a flow
`f` of maximal value and a cut `S` of minimal capacity among all sets of vertices that contain the
source but not the sink, and the value of `f` equals the capacity of `S`. -/
theorem max_flow_min_cut {c : V → V → ℝ} (hc : ∀ u v, 0 ≤ c u v) {s t : V} (hst : s ≠ t) :
    ∃ f : V → V → ℝ, ∃ S : Finset V,
      (IsFlow c s t f ∧ ∀ f', IsFlow c s t f' → value f' s ≤ value f s) ∧
      ((s ∈ S ∧ t ∉ S) ∧ ∀ S' : Finset V, s ∈ S' → t ∉ S' → cutCapacity c S ≤ cutCapacity c S') ∧
      value f s = cutCapacity c S := by
  classical
  obtain ⟨f, hf, hmax⟩ := exists_max_flow hc s t
  let S : Finset V := univ.filter (Residual c f s)
  have hs : s ∈ S := by simpa [S] using Residual.source
  have ht : t ∉ S := fun h => by
    obtain ⟨f', hf', hlt⟩ := hf.exists_better hst (mem_filter.1 h).2
    exact (hmax f' hf').not_gt hlt
  have hval : value f s = cutCapacity c S := by
    have h1 : ∀ u ∈ S, ∀ v ∈ Sᶜ, f u v = c u v := fun u hu v hv => by
      by_contra hne
      refine (mem_compl.1 hv) (mem_filter.2 ⟨mem_univ _, ?_⟩)
      exact .forward (mem_filter.1 hu).2 (lt_of_le_of_ne (hf.le_cap u v) hne)
    have h2 : ∀ u ∈ S, ∀ v ∈ Sᶜ, f v u = 0 := fun u hu v hv => by
      by_contra hne
      refine (mem_compl.1 hv) (mem_filter.2 ⟨mem_univ _, ?_⟩)
      exact .backward (mem_filter.1 hu).2 (lt_of_le_of_ne (hf.nonneg v u) (Ne.symm hne))
    rw [hf.value_eq hs ht, cutCapacity, sum_congr rfl fun u hu => sum_congr rfl (h1 u hu),
      sum_congr rfl fun u hu => sum_eq_zero (h2 u hu)]
    simp
  exact ⟨f, S, ⟨hf, hmax⟩, ⟨⟨hs, ht⟩, fun S' hs' ht' => hval ▸ hf.value_le hs' ht'⟩, hval⟩

end Discipline.MaxFlow
