import Mathlib

/-! # Maximal solutions of differential equations (77-79)

The setting is the usual one for the Cauchy-Lipschitz theorem: `v : ℝ → E → E` is continuous on an
open set `D ⊆ ℝ × E` and locally Lipschitz in the space variable there. -/

namespace Undergrad.ODE

open Set Filter Topology Metric

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `v` is continuous on the open set `D` and locally Lipschitz there in the space variable. -/
structure Field (v : ℝ → E → E) (D : Set (ℝ × E)) : Prop where
  isOpen : IsOpen D
  cont : ContinuousOn (Function.uncurry v) D
  lip : ∀ p ∈ D, ∃ ε > 0, ∃ K : NNReal, ∀ t ∈ ball p.1 ε, LipschitzOnWith K (v t) (ball p.2 ε)

/-- `γ` solves `γ' = v(t, γ)`, `γ t₀ = x₀` on the open interval `J ∋ t₀`, with graph in `D`. -/
structure Sol (v : ℝ → E → E) (D : Set (ℝ × E)) (t₀ : ℝ) (x₀ : E) (J : Set ℝ) (γ : ℝ → E) :
    Prop where
  isOpen : IsOpen J
  conn : J.OrdConnected
  mem : t₀ ∈ J
  init : γ t₀ = x₀
  graph : ∀ t ∈ J, (t, γ t) ∈ D
  deriv : ∀ t ∈ J, HasDerivAt γ (v t (γ t)) t

/-- A solution is maximal if it extends every solution of the same initial value problem. -/
def Maximal (v : ℝ → E → E) (D : Set (ℝ × E)) (t₀ : ℝ) (x₀ : E) (J : Set ℝ) (γ : ℝ → E) : Prop :=
  Sol v D t₀ x₀ J γ ∧ ∀ J' γ', Sol v D t₀ x₀ J' γ' → J' ⊆ J ∧ EqOn γ' γ J'

variable {v : ℝ → E → E} {D : Set (ℝ × E)} {t₀ : ℝ} {x₀ : E} {J J' : Set ℝ} {γ γ' : ℝ → E}

theorem Sol.restart (h : Sol v D t₀ x₀ J γ) {s : ℝ} (hs : s ∈ J) : Sol v D s (γ s) J γ :=
  ⟨h.isOpen, h.conn, hs, rfl, h.graph, h.deriv⟩

theorem Sol.continuousAt (h : Sol v D t₀ x₀ J γ) {t : ℝ} (ht : t ∈ J) : ContinuousAt γ t :=
  (h.deriv t ht).continuousAt

/-- Uniqueness on the whole common interval of definition. -/
theorem Sol.eqOn (hv : Field v D) (h : Sol v D t₀ x₀ J γ) (h' : Sol v D t₀ x₀ J' γ') :
    EqOn γ γ' (J ∩ J') := by
  have hconn : IsPreconnected (J ∩ J') := (h.conn.inter h'.conn).isPreconnected
  have hopen : IsOpen (J ∩ J') := h.isOpen.inter h'.isOpen
  -- both the agreement set and its complement are open in the common interval
  let U := {t | t ∈ J ∩ J' ∧ γ t = γ' t}
  let V := {t | t ∈ J ∩ J' ∧ γ t ≠ γ' t}
  have hU : IsOpen U := by
    rw [isOpen_iff_mem_nhds]
    rintro t ⟨ht, he⟩
    obtain ⟨ε, hε, K, hK⟩ := hv.lip _ (h.graph t ht.1)
    have hn := ODE_solution_unique_of_eventually (v := v) (s := fun _ => ball (γ t) ε) (K := K)
      (f := γ) (g := γ') (t₀ := t)
      (by filter_upwards [ball_mem_nhds t hε] with s hs using hK s hs)
      (by
        filter_upwards [h.isOpen.mem_nhds ht.1,
          (h.continuousAt ht.1).preimage_mem_nhds (ball_mem_nhds _ hε)] with s hs hs'
        exact ⟨h.deriv s hs, hs'⟩)
      (by
        filter_upwards [h'.isOpen.mem_nhds ht.2,
          (h'.continuousAt ht.2).preimage_mem_nhds
            (show ball (γ t) ε ∈ 𝓝 (γ' t) by rw [he]; exact ball_mem_nhds _ hε)] with s hs hs'
        exact ⟨h'.deriv s hs, hs'⟩) he
    filter_upwards [hn, hopen.mem_nhds ht] with s hs hs' using ⟨hs', hs⟩
  have hV : IsOpen V := by
    rw [isOpen_iff_mem_nhds]
    rintro t ⟨ht, he⟩
    filter_upwards [hopen.mem_nhds ht,
      ((h.continuousAt ht.1).ne_iff_eventually_ne (h'.continuousAt ht.2)).1 he] with s hs hs'
      using ⟨hs, hs'⟩
  intro t ht
  by_contra hne
  obtain ⟨s, -, hs⟩ := hconn U V hU hV
    (fun s hs => (em (γ s = γ' s)).imp (fun e => ⟨hs, e⟩) (fun e => ⟨hs, e⟩))
    ⟨t₀, ⟨h.mem, h'.mem⟩, ⟨h.mem, h'.mem⟩, h.init.trans h'.init.symm⟩ ⟨t, ht, ht, hne⟩
  exact hs.2.2 hs.1.2

/-- Two solutions that agree at one time glue to a solution on the union of the intervals. -/
theorem Sol.glue (hv : Field v D) (h : Sol v D t₀ x₀ J γ) {s : ℝ} (hs : s ∈ J)
    (h' : Sol v D s (γ s) J' γ') : ∃ η, Sol v D t₀ x₀ (J ∪ J') η := by
  classical
  have he : EqOn γ γ' (J ∩ J') := (h.restart hs).eqOn hv h'
  let η : ℝ → E := fun t => if t ∈ J then γ t else γ' t
  have e1 : EqOn η γ J := fun t ht => if_pos ht
  have e2 : EqOn η γ' J' := fun t ht => by
    by_cases hJ : t ∈ J
    · rw [e1 hJ]; exact he ⟨hJ, ht⟩
    · exact if_neg hJ
  refine ⟨η, h.isOpen.union h'.isOpen, ?_, Or.inl h.mem, (e1 h.mem).trans h.init, ?_, ?_⟩
  · exact (h.conn.isPreconnected.union s hs h'.mem h'.conn.isPreconnected).ordConnected
  · rintro t (ht | ht)
    · rw [e1 ht]; exact h.graph t ht
    · rw [e2 ht]; exact h'.graph t ht
  · rintro t (ht | ht)
    · rw [e1 ht]
      exact (h.deriv t ht).congr_of_eventuallyEq (e1.eventuallyEq_of_mem (h.isOpen.mem_nhds ht))
    · rw [e2 ht]
      exact (h'.deriv t ht).congr_of_eventuallyEq (e2.eventuallyEq_of_mem (h'.isOpen.mem_nhds ht))

/-- Picard-Lindelöf, recording that the solution stays in the ball where the field is controlled. -/
theorem picard_stay [CompleteSpace E] {f : ℝ → E → E} {tmin tmax : ℝ} {τ : Icc tmin tmax}
    {x y : E} {a r L K : NNReal} (hf : IsPicardLindelof f τ x a r L K) (hy : y ∈ closedBall x r) :
    ∃ α : ℝ → E, α τ = y ∧
      (∀ t ∈ Icc tmin tmax, HasDerivWithinAt α (f t (α t)) (Icc tmin tmax) t) ∧
      ∀ t, α t ∈ closedBall x a := by
  obtain ⟨α, hα⟩ := ODE.FunSpace.exists_isFixedPt_next hf hy
  refine ⟨α.compProj, by rw [ODE.FunSpace.compProj_val, ← hα, ODE.FunSpace.next_apply₀],
    fun t ht => ?_, fun t => α.compProj_mem_closedBall hf.mul_max_le⟩
  apply ODE.hasDerivWithinAt_picard_Icc τ.property hf.continuousOn_uncurry
    α.continuous_compProj.continuousOn (fun _ _ => α.compProj_mem_closedBall hf.mul_max_le)
    y ht |>.congr_of_mem _ ht
  intro t' ht'
  nth_rw 1 [← hα]
  rw [ODE.FunSpace.compProj_of_mem ht', ODE.FunSpace.next_apply]

/-- Local existence with an interval length that is uniform near a given point of `D`. -/
theorem Field.exists_local [CompleteSpace E] (hv : Field v D) {p : ℝ × E} (hp : p ∈ D) :
    ∃ ε > 0, ∀ s ∈ ball p.1 ε, ∀ x ∈ ball p.2 ε,
      ∃ γ, Sol v D s x (Ioo (s - ε) (s + ε)) γ := by
  obtain ⟨ε₁, hε₁, K, hK⟩ := hv.lip p hp
  obtain ⟨ε₂, hε₂, hD⟩ := Metric.isOpen_iff.1 hv.isOpen p hp
  obtain ⟨ε₃, hε₃, hB⟩ : ∃ ε₃ > 0, ∀ q ∈ ball p ε₃, q ∈ D → ‖v q.1 q.2‖ ≤ ‖v p.1 p.2‖ + 1 := by
    have h1 := (hv.cont.continuousAt (hv.isOpen.mem_nhds hp)).norm.eventually
      (gt_mem_nhds (lt_add_one _))
    obtain ⟨ε₃, hε₃, h⟩ := Metric.eventually_nhds_iff_ball.1 h1
    exact ⟨ε₃, hε₃, fun q hq _ => (h q hq).le⟩
  set ρ := min ε₁ (min ε₂ ε₃) / 2 with hρ
  have hρ0 : 0 < ρ := by positivity
  have hρ1 : ρ < ε₁ := by
    have := min_le_left ε₁ (min ε₂ ε₃); linarith
  have hρ2 : ρ < ε₂ := by
    have := (min_le_right ε₁ (min ε₂ ε₃)).trans (min_le_left _ _); linarith
  have hρ3 : ρ < ε₃ := by
    have := (min_le_right ε₁ (min ε₂ ε₃)).trans (min_le_right _ _); linarith
  set L : ℝ := ‖v p.1 p.2‖ + 1 with hL
  have hL0 : 0 < L := by positivity
  -- work in the product of closed balls of radius `ρ`
  have hmem : ∀ t ∈ closedBall p.1 ρ, ∀ y ∈ closedBall p.2 ρ, (t, y) ∈ D := fun t ht y hy =>
    hD (by
      rw [← ball_prod_same]
      exact ⟨closedBall_subset_ball hρ2 ht, closedBall_subset_ball hρ2 hy⟩)
  have hnorm : ∀ t ∈ closedBall p.1 ρ, ∀ y ∈ closedBall p.2 ρ, ‖v t y‖ ≤ L := fun t ht y hy =>
    hB (t, y) (by
      rw [← ball_prod_same]
      exact ⟨closedBall_subset_ball hρ3 ht, closedBall_subset_ball hρ3 hy⟩) (hmem t ht y hy)
  set ε := min (ρ / 4) (ρ / (4 * L)) with hε
  have hε0 : 0 < ε := by positivity
  have hε4 : ε ≤ ρ / 4 := min_le_left _ _
  have hεL : L * ε ≤ ρ / 4 := by
    calc L * ε ≤ L * (ρ / (4 * L)) := mul_le_mul_of_nonneg_left (min_le_right _ _) hL0.le
      _ = ρ / 4 := by field_simp
  refine ⟨ε, hε0, fun s hs x hx => ?_⟩
  have hs' : |s - p.1| < ε := by simpa [Real.dist_eq] using hs
  have hx' : dist x p.2 < ε := hx
  have htime : ∀ t ∈ Icc (s - ε) (s + ε), t ∈ closedBall p.1 ρ := fun t ht => by
    rw [mem_closedBall, Real.dist_eq, abs_le]
    rw [abs_lt] at hs'
    constructor <;> linarith [ht.1, ht.2, hs'.1, hs'.2]
  have hspace : closedBall x (ρ / 2) ⊆ closedBall p.2 ρ :=
    closedBall_subset_closedBall' (by linarith)
  have hpl : IsPicardLindelof v (tmin := s - ε) (tmax := s + ε) ⟨s, by constructor <;> linarith⟩ x
      (⟨ρ / 2, by positivity⟩ : NNReal) 0 (⟨L, hL0.le⟩ : NNReal) K :=
    { lipschitzOnWith := fun t ht => (hK t (closedBall_subset_ball hρ1 (htime t ht))).mono
        (hspace.trans (closedBall_subset_ball hρ1))
      continuousOn := fun y hy => by
        refine ContinuousOn.comp (g := Function.uncurry v) (f := fun t => (t, y)) hv.cont
          (by fun_prop) fun t ht => hmem t (htime t ht) y (hspace hy)
      norm_le := fun t ht y hy => hnorm t (htime t ht) y (hspace hy)
      mul_max_le := by
        simp only [add_sub_cancel_left, sub_sub_cancel, max_self, NNReal.coe_mk, NNReal.coe_zero,
          sub_zero]
        show L * ε ≤ ρ / 2
        linarith }
  obtain ⟨γ, hγ0, hγ, hstay⟩ : ∃ γ : ℝ → E, γ s = x ∧
      (∀ t ∈ Icc (s - ε) (s + ε), HasDerivWithinAt γ (v t (γ t)) (Icc (s - ε) (s + ε)) t) ∧
      ∀ t ∈ Icc (s - ε) (s + ε), γ t ∈ closedBall p.2 ρ := by
    obtain ⟨γ, h1, h2, h3⟩ := picard_stay hpl (mem_closedBall_self le_rfl)
    exact ⟨γ, h1, h2, fun t _ => hspace (h3 t)⟩
  exact ⟨γ, isOpen_Ioo, ordConnected_Ioo, ⟨by linarith, by linarith⟩, hγ0,
    fun t ht => hmem t (htime t (Ioo_subset_Icc_self ht)) _ (hstay t (Ioo_subset_Icc_self ht)),
    fun t ht => (hγ t (Ioo_subset_Icc_self ht)).hasDerivAt (Icc_mem_nhds ht.1 ht.2)⟩

/-- Entry 77, **existence and uniqueness of the maximal solution**. Through every point of `D` there
is a maximal solution: it is defined on an open interval and extends every other solution of
the same initial value problem. -/
theorem exists_maximal [CompleteSpace E] (hv : Field v D) (h₀ : (t₀, x₀) ∈ D) :
    ∃ J γ, Maximal v D t₀ x₀ J γ := by
  classical
  let I : Set ℝ := {t | ∃ J γ, Sol v D t₀ x₀ J γ ∧ t ∈ J}
  choose! J γ hS hJ using fun t (ht : t ∈ I) => ht
  let η : ℝ → E := fun t => γ t t
  have key : ∀ J' γ', Sol v D t₀ x₀ J' γ' → J' ⊆ I ∧ EqOn γ' η J' := fun J' γ' h =>
    ⟨fun t ht => ⟨J', γ', h, ht⟩, fun t ht => by
      have hI : t ∈ I := ⟨J', γ', h, ht⟩
      exact h.eqOn hv (hS t hI) ⟨ht, hJ t hI⟩⟩
  obtain ⟨ε, hε, hloc⟩ := hv.exists_local h₀
  obtain ⟨γ₀, h0⟩ := hloc t₀ (mem_ball_self hε) x₀ (mem_ball_self hε)
  refine ⟨I, η, ⟨?_, ?_, (key _ _ h0).1 h0.mem, ?_, ?_, ?_⟩, key⟩
  · rw [isOpen_iff_mem_nhds]
    exact fun t ht => mem_of_superset ((hS t ht).isOpen.mem_nhds (hJ t ht)) (key _ _ (hS t ht)).1
  · have : I = ⋃ t : I, J t := by
      ext t
      simp only [mem_iUnion]
      exact ⟨fun ht => ⟨⟨t, ht⟩, hJ t ht⟩, fun ⟨s, hs⟩ => (key _ _ (hS s s.2)).1 hs⟩
    rw [this]
    exact (isPreconnected_iUnion ⟨t₀, mem_iInter.2 fun t : I => (hS t t.2).mem⟩
      fun t : I => (hS t t.2).conn.isPreconnected).ordConnected
  · exact ((key _ _ h0).2 h0.mem).symm.trans h0.init
  · exact fun t ht => (hS t ht).graph t (hJ t ht)
  · exact fun t ht => ((hS t ht).deriv t (hJ t ht)).congr_of_eventuallyEq
      ((key _ _ (hS t ht)).2.symm.eventuallyEq_of_mem ((hS t ht).isOpen.mem_nhds (hJ t ht)))

/-- Two maximal solutions of the same problem coincide. -/
theorem Maximal.unique (h : Maximal v D t₀ x₀ J γ) (h' : Maximal v D t₀ x₀ J' γ') :
    J = J' ∧ EqOn γ γ' J :=
  ⟨(h'.2 _ _ h.1).1.antisymm (h.2 _ _ h'.1).1, (h'.2 _ _ h.1).2⟩

/-- A maximal solution is also maximal for the initial value problem at any later or earlier time. -/
theorem Maximal.restart (hv : Field v D) (h : Maximal v D t₀ x₀ J γ) {s : ℝ} (hs : s ∈ J) :
    Maximal v D s (γ s) J γ := by
  refine ⟨h.1.restart hs, fun J' γ' h' => ?_⟩
  obtain ⟨η, hη⟩ := h.1.glue hv hs h'
  have hsub := (h.2 _ _ hη).1
  exact ⟨fun t ht => hsub (Or.inr ht),
    fun t ht => h'.eqOn hv (h.1.restart hs) ⟨ht, hsub (Or.inr ht)⟩⟩

/-- Entry 78, **exit theorem**: let `b` be a finite end of the interval `J` of a maximal solution
(a point of the closure of `J` outside `J`). Then the graph `(t, γ t)` leaves every compact
subset `C` of `D` for good as `t → b` in `J`. -/
theorem exit_compact [CompleteSpace E] (hv : Field v D) (h : Maximal v D t₀ x₀ J γ) {b : ℝ}
    (hb : b ∈ closure J) (hbJ : b ∉ J) {C : Set (ℝ × E)} (hC : IsCompact C) (hCD : C ⊆ D) :
    ∀ᶠ t in 𝓝[J] b, (t, γ t) ∉ C := by
  by_contra hcon
  have hfreq : ∃ᶠ t in 𝓝[J] b, (t, γ t) ∈ C := by
    rw [Filter.Frequently]; exact hcon
  -- the graph accumulates at some point `(b, y)` of `C`
  obtain ⟨p, hpC, hp⟩ := hC.exists_mapClusterPt_of_frequently hfreq
  have hpb : p.1 = b := by
    have h1 : MapClusterPt p.1 (𝓝[J] b) (fun t : ℝ => t) := hp.continuousAt_comp continuousAt_fst
    have h2 : Tendsto (fun t : ℝ => t) (𝓝[J] b) (𝓝 b) := tendsto_id.mono_left nhdsWithin_le_nhds
    have h3 : ClusterPt p.1 (𝓝 b) := h1.clusterPt.mono h2
    exact (t2_iff_nhds.1 inferInstance h3)
  obtain ⟨ε, hε, hloc⟩ := hv.exists_local (hCD hpC)
  have hnear : ∃ᶠ t in 𝓝[J] b, (t, γ t) ∈ ball p ε := hp.frequently (ball_mem_nhds p hε)
  obtain ⟨s, hsp, hsJ⟩ := (hnear.and_eventually self_mem_nhdsWithin).exists
  rw [← ball_prod_same] at hsp
  obtain ⟨γ', h'⟩ := hloc s hsp.1 (γ s) hsp.2
  have hsub := ((h.restart hv hsJ).2 _ _ h').1
  apply hbJ
  apply hsub
  have h4 : |s - b| < ε := by rw [← hpb]; simpa [Real.dist_eq] using hsp.1
  rw [abs_lt] at h4
  exact ⟨by linarith, by linarith⟩

/-- Entry 78 on the right: if the interval of a maximal solution is bounded above, the solution
leaves every compact subset of `D` after some time. -/
theorem exit_compact_right [CompleteSpace E] (hv : Field v D) (h : Maximal v D t₀ x₀ J γ)
    (hb : BddAbove J) {C : Set (ℝ × E)} (hC : IsCompact C) (hCD : C ⊆ D) :
    ∃ c ∈ J, ∀ t ∈ J, c < t → (t, γ t) ∉ C := by
  have hne : J.Nonempty := ⟨t₀, h.1.mem⟩
  have hbJ : sSup J ∉ J := fun hmem => by
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 h.1.isOpen _ hmem
    have h1 : sSup J + ε / 2 ∈ J := hball (by
      rw [mem_ball, Real.dist_eq, add_sub_cancel_left, abs_of_pos (half_pos hε)]; linarith)
    linarith [le_csSup hb h1]
  have h1 := exit_compact hv h (csSup_mem_closure hne hb) hbJ hC hCD
  rw [eventually_nhdsWithin_iff, Metric.eventually_nhds_iff_ball] at h1
  obtain ⟨ε, hε, h2⟩ := h1
  obtain ⟨c, hcJ, hc⟩ := exists_lt_of_lt_csSup hne (sub_lt_self (sSup J) hε)
  refine ⟨c, hcJ, fun t ht hct => h2 t ?_ ht⟩
  rw [mem_ball, Real.dist_eq, abs_lt]
  constructor <;> linarith [le_csSup hb ht]

/-- Entry 78, consequence: in finite dimension, a maximal solution that stays bounded on a bounded
interval, for a field defined on all of `ℝ × E`, does not end there. So if `J` is bounded above,
the solution is unbounded near the end. -/
theorem blow_up [FiniteDimensional ℝ E] [CompleteSpace E] (hv : Field v univ)
    (h : Maximal v univ t₀ x₀ J γ) (hb : BddAbove J) (R : ℝ) :
    ∃ c ∈ J, ∀ t ∈ J, c < t → R < ‖γ t‖ := by
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨c, hc, h1⟩ := exit_compact_right hv h hb
    ((isCompact_Icc (a := t₀) (b := sSup J)).prod (isCompact_closedBall (0 : E) R)) (subset_univ _)
  refine ⟨max c t₀, ?_, fun t ht hct => ?_⟩
  · rcases max_choice c t₀ with e | e <;> rw [e]
    exacts [hc, h.1.mem]
  · by_contra hcon
    push Not at hcon
    exact h1 t ht ((le_max_left _ _).trans_lt hct)
      ⟨⟨((le_max_right _ _).trans_lt hct).le, le_csSup hb ht⟩, by simpa using hcon⟩

/-- A `C¹` vector field on an open set satisfies the standing hypothesis `Field`. -/
theorem Field.of_contDiffOn {f : E → E} {Ω : Set E} (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) :
    Field (fun _ => f) (univ ×ˢ Ω) where
  isOpen := isOpen_univ.prod hΩ
  cont := hf.continuousOn.comp continuousOn_snd fun _ hp => hp.2
  lip := fun p hp => by
    obtain ⟨K, s, hs, hK⟩ := (hf.contDiffAt (hΩ.mem_nhds hp.2)).exists_lipschitzOnWith
    obtain ⟨ε, hε, hsub⟩ := Metric.mem_nhds_iff.1 hs
    exact ⟨ε, hε, K, fun _ _ => hK.mono hsub⟩

end Undergrad.ODE
