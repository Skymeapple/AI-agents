import Thousand.ComplexRunge
import Mathlib.Analysis.Meromorphic.Basic
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Algebra.Polynomial
import Mathlib.Tactic

/-!
# Mittag-Leffler's theorem
-/

open Set Filter Topology Polynomial Metric Thousand.Runge

namespace Thousand.MittagLeffler

/-- The standard exhaustion of the open set `U` by compact sets. -/
def exh (U : Set ℂ) (n : ℕ) : Set ℂ := {z | ‖z‖ ≤ n ∧ ∀ w ∉ U, 1 / ((n : ℝ) + 1) ≤ dist z w}

variable {U : Set ℂ}

theorem isCompact_exh (n : ℕ) : IsCompact (exh U n) := by
  refine (isCompact_closedBall (0 : ℂ) n).of_isClosed_subset ?_ fun z hz => by simpa using hz.1
  have e : exh U n = {z | ‖z‖ ≤ n} ∩ ⋂ w ∈ Uᶜ, {z | 1 / ((n : ℝ) + 1) ≤ dist z w} := by
    ext z; simp [exh]
  rw [e]
  exact (isClosed_le continuous_norm continuous_const).inter
    (isClosed_biInter fun w _ => isClosed_le continuous_const (by fun_prop))

theorem exh_subset (n : ℕ) : exh U n ⊆ U := fun z hz => by
  by_contra h
  have := hz.2 z h
  rw [dist_self] at this
  have h2 : 0 < 1 / ((n : ℝ) + 1) := by positivity
  linarith

theorem exh_mono {m n : ℕ} (h : m ≤ n) : exh U m ⊆ exh U n := fun z hz => by
  have h' : (m : ℝ) ≤ n := by exact_mod_cast h
  exact ⟨hz.1.trans h', fun w hw => (one_div_le_one_div_of_le (by positivity) (by linarith)).trans (hz.2 w hw)⟩

theorem exists_mem_interior (hU : IsOpen U) {z : ℂ} (hz : z ∈ U) : ∃ n, z ∈ interior (exh U n) := by
  obtain ⟨δ, hδ, hball⟩ := Metric.isOpen_iff.1 hU z hz
  obtain ⟨n₁, h₁⟩ := exists_nat_ge (‖z‖ + 1)
  obtain ⟨n₂, h₂⟩ := exists_nat_one_div_lt (half_pos hδ)
  refine ⟨max n₁ n₂, mem_interior.2 ⟨ball z (min 1 (δ / 2)), fun w hw => ?_, isOpen_ball,
    mem_ball_self (by positivity)⟩⟩
  rw [mem_ball, lt_min_iff] at hw
  have h3 : ((n₁ : ℝ)) ≤ (max n₁ n₂ : ℕ) := by exact_mod_cast le_max_left _ _
  have h4 : ((n₂ : ℝ)) ≤ (max n₁ n₂ : ℕ) := by exact_mod_cast le_max_right _ _
  constructor
  · have := norm_le_norm_add_norm_sub' w z
    rw [← dist_eq_norm] at this
    linarith [hw.1]
  · intro v hv
    have h5 : δ ≤ dist z v := by
      by_contra h
      rw [not_le, dist_comm] at h
      exact hv (hball h)
    have h6 := dist_triangle z w v
    rw [dist_comm z w] at h6
    have h7 : 1 / (((max n₁ n₂ : ℕ) : ℝ) + 1) ≤ 1 / ((n₂ : ℝ) + 1) :=
      one_div_le_one_div_of_le (by positivity) (by linarith)
    linarith [hw.2]

theorem isPreconnected_compl_closedBall {r : ℝ} (hr : 0 ≤ r) :
    IsPreconnected (closedBall (0 : ℂ) r)ᶜ := by
  have e : (closedBall (0 : ℂ) r)ᶜ = Complex.exp '' (Complex.reLm ⁻¹' {x : ℝ | r < Real.exp x}) := by
    ext z
    simp only [mem_compl_iff, mem_closedBall_zero_iff, not_le, mem_image]
    constructor
    · intro hz
      have hz0 : z ≠ 0 := norm_pos_iff.1 (hr.trans_lt hz)
      refine ⟨Complex.log z, ?_, Complex.exp_log hz0⟩
      show r < Real.exp (Complex.log z).re
      rwa [← Complex.norm_exp, Complex.exp_log hz0]
    · rintro ⟨w, hw, rfl⟩
      rw [Complex.norm_exp]; exact hw
  have hc : OrdConnected {x : ℝ | r < Real.exp x} :=
    ⟨fun x hx y _ z hz => lt_of_lt_of_le hx (Real.exp_le_exp.2 hz.1)⟩
  rw [e]
  exact (hc.convex.linear_preimage Complex.reLm).isPreconnected.image _
    Complex.continuous_exp.continuousOn

/-- Each bounded component of the complement of a set of the exhaustion contains a point outside `U`. -/
theorem exh_components (n : ℕ) : ∀ z ∉ exh U n, Bornology.IsBounded (connectedComponentIn (exh U n)ᶜ z) →
    (connectedComponentIn (exh U n)ᶜ z ∩ Uᶜ).Nonempty := by
  intro z hz hb
  by_cases h : ‖z‖ ≤ n
  · obtain ⟨w, hw, hzw⟩ : ∃ w ∉ U, dist z w < 1 / ((n : ℝ) + 1) := by
      by_contra! hcon; exact hz ⟨h, hcon⟩
    have hsub : ball w (1 / ((n : ℝ) + 1)) ⊆ (exh U n)ᶜ := fun v hv hv' =>
      not_lt.2 (hv'.2 w hw) hv
    exact ⟨w, (convex_ball w _).isPreconnected.subset_connectedComponentIn (mem_ball.2 hzw) hsub
      (mem_ball_self (show (0 : ℝ) < 1 / ((n : ℝ) + 1) by positivity)), hw⟩
  · exfalso
    have hsub : (closedBall (0 : ℂ) n)ᶜ ⊆ (exh U n)ᶜ :=
      compl_subset_compl.2 fun v hv => by simpa using hv.1
    have hconn : IsPreconnected (closedBall (0 : ℂ) n)ᶜ :=
      isPreconnected_compl_closedBall (Nat.cast_nonneg n)
    have h1 := hconn.subset_connectedComponentIn (x := z) (by simpa using h) hsub
    have h2 := (hb.subset h1).union (isBounded_closedBall (x := (0 : ℂ)) (r := (n : ℝ)))
    rw [compl_union_self] at h2
    exact NormedSpace.unbounded_univ ℂ ℂ h2

variable {E : Set ℂ} {p : ℂ → ℂ[X]}

/-- The principal part `p (1 / (z - a))`. -/
noncomputable def part (p : ℂ → ℂ[X]) (a z : ℂ) : ℂ := (p a).eval (1 / (z - a))

theorem analyticAt_part {a z : ℂ} (h : z ≠ a) : AnalyticAt ℂ (part p a) z := by
  have h1 : z - a ≠ 0 := sub_ne_zero.2 h
  have h2 : AnalyticAt ℂ (fun z => 1 / (z - a)) z := by fun_prop (disch := assumption)
  exact ((p a).differentiable.analyticAt _).comp h2

/-- The main construction: near each point of `U` the function is a finite sum of principal parts plus a
holomorphic function. -/
theorem exists_fun (hU : IsOpen U) (hE : ∀ z ∈ U, ¬ AccPt z (𝓟 E)) (p : ℂ → ℂ[X]) :
    ∃ f : ℂ → ℂ, ∀ z ∈ U, ∃ (S : Finset ℂ) (H : ℂ → ℂ), (↑S ⊆ E) ∧ (∀ᶠ w in 𝓝 z, w ∈ E → w ∈ S) ∧
      AnalyticAt ℂ H z ∧ ∀ᶠ w in 𝓝 z, f w = ∑ b ∈ S, part p b w + H w := by
  classical
  have hfin (n : ℕ) : (E ∩ exh U n).Finite := by
    by_contra h
    obtain ⟨z, hz, hacc⟩ := Set.Infinite.exists_accPt_of_subset_isCompact h (isCompact_exh n)
      inter_subset_right
    exact hE z (exh_subset n hz) (hacc.mono (principal_mono.2 inter_subset_left))
  set S : ℕ → Finset ℂ := fun n => (hfin n).toFinset with hSdef
  have hS {n : ℕ} {b : ℂ} : b ∈ S n ↔ b ∈ E ∧ b ∈ exh U n := by simp [S]
  have hSmono (n : ℕ) : S n ⊆ S (n + 1) := fun b hb =>
    hS.2 ⟨(hS.1 hb).1, exh_mono n.le_succ (hS.1 hb).2⟩
  set Q : ℕ → ℂ → ℂ := fun n z => ∑ b ∈ S n, part p b z with hQ
  have hQs (n : ℕ) (z : ℂ) : Q (n + 1) z - Q n z = ∑ b ∈ S (n + 1) \ S n, part p b z := by
    rw [hQ, sub_eq_iff_eq_add]; exact (Finset.sum_sdiff (hSmono n)).symm
  have hQd (n : ℕ) : DifferentiableOn ℂ (fun z => Q (n + 1) z - Q n z) (↑(S (n + 1) \ S n) : Set ℂ)ᶜ := by
    simp only [hQs]
    refine DifferentiableOn.fun_sum fun b hb z hz => ?_
    exact (analyticAt_part (p := p) (a := b) (z := z) fun h => hz (h ▸ hb)).differentiableAt.differentiableWithinAt
  have hKS (n : ℕ) : exh U n ⊆ (↑(S (n + 1) \ S n) : Set ℂ)ᶜ := fun z hz hz' => by
    rw [Finset.mem_coe, Finset.mem_sdiff] at hz'
    exact hz'.2 (hS.2 ⟨(hS.1 hz'.1).1, hz⟩)
  -- approximation by functions holomorphic on `U`
  have hr (n : ℕ) : ∃ r : ℂ → ℂ, DifferentiableOn ℂ r U ∧
      ∀ z ∈ exh U n, ‖Q (n + 1) z - Q n z - r z‖ ≤ (1 / 2) ^ n := by
    obtain ⟨P, D, hPD, h⟩ := runge (isCompact_exh (U := U) n)
      (S (n + 1) \ S n).finite_toSet.isClosed.isOpen_compl (hKS n) (hQd n) (exh_components n)
      ((1 / 2) ^ n) (by positivity)
    refine ⟨fun z => P.eval z / D.eval z, fun z hz => ?_, fun z hz => (h z hz).le⟩
    exact (P.differentiable.differentiableAt.div D.differentiable.differentiableAt
      fun h0 => (hPD.2 z h0).1 hz).differentiableWithinAt
  choose r hrd hrb using hr
  set h : ℕ → ℂ → ℂ := fun n z => Q (n + 1) z - Q n z - r n z
  refine ⟨fun z => Q 0 z + ∑' n, h n z, fun z hz => ?_⟩
  obtain ⟨m, hm⟩ := exists_mem_interior hU hz
  have hW : interior (exh U m) ∈ 𝓝 z := isOpen_interior.mem_nhds hm
  have hgeom : Summable fun n : ℕ => (1 / 2 : ℝ) ^ (n + m) :=
    (summable_nat_add_iff m).2 (summable_geometric_of_lt_one (by norm_num) (by norm_num))
  have hb (n : ℕ) : ∀ w ∈ interior (exh U m), ‖h (n + m) w‖ ≤ (1 / 2) ^ (n + m) := fun w hw =>
    hrb _ w (exh_mono (Nat.le_add_left m n) (interior_subset hw))
  have hT : DifferentiableOn ℂ (fun w => ∑' n, h (n + m) w) (interior (exh U m)) := by
    refine Complex.differentiableOn_tsum_of_summable_norm hgeom (fun n => ?_) isOpen_interior hb
    have h1 : interior (exh U m) ⊆ exh U (n + m) :=
      interior_subset.trans (exh_mono (Nat.le_add_left m n))
    exact ((hQd _).mono (h1.trans (hKS _))).sub ((hrd _).mono (h1.trans (exh_subset _)))
  have hR : DifferentiableOn ℂ (fun w => ∑ k ∈ Finset.range m, r k w) U :=
    DifferentiableOn.fun_sum fun k _ => hrd k
  refine ⟨S m, fun w => (∑' n, h (n + m) w) - ∑ k ∈ Finset.range m, r k w,
    fun b hb => (hS.1 hb).1, ?_, (hT.analyticAt hW).sub (hR.analyticAt (hU.mem_nhds hz)), ?_⟩
  · filter_upwards [hW] with w hw hwE
    exact hS.2 ⟨hwE, interior_subset hw⟩
  · filter_upwards [hW] with w hw
    have h1 : Summable fun n => h (n + m) w := Summable.of_norm_bounded hgeom fun n => hb n w hw
    have h2 : Summable fun n => h n w := (summable_nat_add_iff m).1 h1
    have h3 : ∑ k ∈ Finset.range m, h k w = Q m w - Q 0 w - ∑ k ∈ Finset.range m, r k w := by
      simp only [h]
      rw [Finset.sum_sub_distrib, Finset.sum_range_sub (fun k => Q k w)]
    rw [← h2.sum_add_tsum_nat_add m, h3]
    simp only [Q]; ring

/-- `f` has the principal part `p a (1 / (z - a))` at `a`: the difference has a removable singularity. -/
def HasPrincipalPart (f : ℂ → ℂ) (p : ℂ → ℂ[X]) (a : ℂ) : Prop :=
  ∃ g : ℂ → ℂ, AnalyticAt ℂ g a ∧ ∀ᶠ z in 𝓝[≠] a, f z - (p a).eval (1 / (z - a)) = g z

/-- Q1315949, **Mittag-Leffler's theorem**: let `U` be an open set of the complex plane and `E ⊆ U` a set
without limit points in `U`. For each `a ∈ E` let `p a` be a polynomial without constant coefficient, and
consider `p a (1 / (z - a))`. Then there is a function `f`, meromorphic on `U` and holomorphic on `U \ E`, such that
for each `a ∈ E` the difference `f z - p a (1 / (z - a))` has a removable singularity at `a`. In particular
`f` has a pole at each `a ∈ E` with `p a ≠ 0` (it tends to infinity there). Furthermore, a function `g`
has these properties if and only if it differs from `f` on `U \ E` by a function holomorphic on `U`. -/
theorem mittag_leffler (hU : IsOpen U) (hEU : E ⊆ U) (hE : ∀ z ∈ U, ¬ AccPt z (𝓟 E)) (p : ℂ → ℂ[X])
    (hp : ∀ a ∈ E, (p a).coeff 0 = 0) :
    ∃ f : ℂ → ℂ, MeromorphicOn f U ∧ DifferentiableOn ℂ f (U \ E) ∧
      (∀ a ∈ E, HasPrincipalPart f p a) ∧
      (∀ a ∈ E, p a ≠ 0 → Tendsto f (𝓝[≠] a) (Bornology.cobounded ℂ)) ∧
      ∀ g : ℂ → ℂ, (DifferentiableOn ℂ g (U \ E) ∧ ∀ a ∈ E, HasPrincipalPart g p a) ↔
        ∃ h : ℂ → ℂ, DifferentiableOn ℂ h U ∧ ∀ z ∈ U \ E, g z = f z + h z := by
  classical
  obtain ⟨f, hf⟩ := exists_fun hU hE p
  have hd : ∀ z ∈ U \ E, DifferentiableAt ℂ f z := by
    intro z hz
    obtain ⟨S, H, hSE, -, hH, hfz⟩ := hf z hz.1
    refine DifferentiableAt.congr_of_eventuallyEq ?_ hfz
    refine (DifferentiableAt.fun_sum fun b hb => ?_).add hH.differentiableAt
    exact (analyticAt_part (p := p) (a := b) (z := z) fun h => hz.2 (h ▸ hSE hb)).differentiableAt
  have hpp : ∀ a ∈ E, HasPrincipalPart f p a := by
    intro a ha
    obtain ⟨S, H, hSE, hS, hH, hfz⟩ := hf a (hEU ha)
    have haS := hS.self_of_nhds ha
    refine ⟨fun z => ∑ b ∈ S.erase a, part p b z + H z, ?_, ?_⟩
    · refine (Finset.analyticAt_fun_sum _ fun b hb => ?_).add hH
      exact analyticAt_part (Finset.ne_of_mem_erase hb).symm
    · filter_upwards [hfz.filter_mono nhdsWithin_le_nhds] with z hz
      rw [hz, ← Finset.add_sum_erase _ _ haS, part]; ring
  have hEd {a : ℂ} (ha : a ∈ E) : ∀ᶠ z in 𝓝[≠] a, z ∈ U \ E := by
    have h1 := hE a (hEU ha)
    rw [accPt_iff_frequently_nhdsNE, not_frequently] at h1
    filter_upwards [h1, mem_nhdsWithin_of_mem_nhds (hU.mem_nhds (hEU ha))] with w h2 h3 using ⟨h3, h2⟩
  have hnhds {z : ℂ} (hz : z ∈ U \ E) : ∀ᶠ w in 𝓝 z, w ∈ U \ E := by
    have h1 := hE z hz.1
    rw [accPt_iff_frequently_nhdsNE, not_frequently, eventually_nhdsWithin_iff] at h1
    filter_upwards [h1, hU.mem_nhds hz.1] with w h2 h3
    refine ⟨h3, ?_⟩
    rcases eq_or_ne w z with rfl | hne
    · exact hz.2
    · exact h2 hne
  refine ⟨f, fun z hz => ?_, fun z hz => (hd z hz).differentiableWithinAt, hpp, fun a ha hpa => ?_,
    fun g => ⟨fun ⟨hg, hgp⟩ => ?_, fun ⟨h, hh, hgf⟩ => ⟨fun z hz => ?_, fun a ha => ?_⟩⟩⟩
  · by_cases hzE : z ∈ E
    · obtain ⟨g, hg, hfg⟩ := hpp z hzE
      have h1 : MeromorphicAt (fun w => (p z).eval (1 / (w - z))) z := by
        have h2 : MeromorphicAt (fun w : ℂ => 1 / (w - z)) z := by fun_prop
        simp only [eval_eq_sum_range]
        fun_prop
      refine (h1.add hg.meromorphicAt).congr ?_
      filter_upwards [hfg] with w hw
      rw [Pi.add_apply, ← hw]; ring
    · refine AnalyticAt.meromorphicAt (Complex.analyticAt_iff_eventually_differentiableAt.2 ?_)
      filter_upwards [hnhds ⟨hz, hzE⟩] with w hw using hd w hw
  · obtain ⟨g, hg, hfg⟩ := hpp a ha
    have hdeg : 0 < (p a).degree := by
      by_contra h0
      have := eq_C_of_degree_le_zero (not_lt.1 h0)
      rw [hp a ha, C_0] at this
      exact hpa this
    have h1 : Tendsto (fun z => ‖1 / (z - a)‖) (𝓝[≠] a) atTop := by
      have h2 : Tendsto (fun z : ℂ => z - a) (𝓝[≠] a) (𝓝[≠] 0) := by
        refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
        · have : Tendsto (fun z : ℂ => z - a) (𝓝 a) (𝓝 (a - a)) :=
            (continuous_id.sub continuous_const).tendsto a
          rw [sub_self] at this
          exact this.mono_left nhdsWithin_le_nhds
        · filter_upwards [self_mem_nhdsWithin] with z hz using sub_ne_zero.2 hz
      simpa [Function.comp_def, one_div] using
        tendsto_norm_cobounded_atTop.comp (tendsto_inv₀_nhdsNE_zero.comp h2)
    have h3 := (p a).tendsto_norm_atTop hdeg h1
    rw [← tendsto_norm_atTop_iff_cobounded]
    have h4 : Tendsto (fun z => ‖(p a).eval (1 / (z - a))‖ + -(‖g a‖ + 1)) (𝓝[≠] a) atTop :=
      tendsto_atTop_add_const_right _ _ h3
    refine tendsto_atTop_mono' _ ?_ h4
    filter_upwards [hfg, (hg.continuousAt.norm.eventually_lt_const (lt_add_one ‖g a‖)).filter_mono
      nhdsWithin_le_nhds] with z h5 h6
    have h7 : (p a).eval (1 / (z - a)) = f z - g z := by rw [← h5]; ring
    rw [h7]
    linarith [norm_sub_le (f z) (g z)]
  · -- the difference of two solutions extends holomorphically
    have hloc : ∀ z ∈ U, ∃ q : ℂ → ℂ, AnalyticAt ℂ q z ∧ ∀ᶠ w in 𝓝[≠] z, g w - f w = q w := by
      intro z hz
      by_cases hzE : z ∈ E
      · obtain ⟨g₁, hg₁, h₁⟩ := hgp z hzE
        obtain ⟨g₂, hg₂, h₂⟩ := hpp z hzE
        refine ⟨fun w => g₁ w - g₂ w, hg₁.sub hg₂, ?_⟩
        filter_upwards [h₁, h₂] with w h3 h4
        rw [← h3, ← h4]; ring
      · refine ⟨fun w => g w - f w, ?_, Eventually.of_forall fun _ => rfl⟩
        refine Complex.analyticAt_iff_eventually_differentiableAt.2 ?_
        filter_upwards [(hnhds ⟨hz, hzE⟩).eventually_nhds] with w hw
        exact (hg.differentiableAt hw).sub (hd w hw.self_of_nhds)
    choose! q hq hqe using hloc
    set h : ℂ → ℂ := fun z => if z ∈ E then q z z else g z - f z
    refine ⟨h, fun z hz => ?_, fun z hz => by simp [h, hz.2]⟩
    have h1 : h =ᶠ[𝓝 z] q z := by
      have h2 : ∀ᶠ w in 𝓝[≠] z, h w = q z w := by
        by_cases hzE : z ∈ E
        · filter_upwards [hqe z hz, hEd hzE] with w h3 h4
          simp [h, h4.2, h3]
        · filter_upwards [hqe z hz, (hnhds ⟨hz, hzE⟩).filter_mono nhdsWithin_le_nhds] with w h3 h4
          simp [h, h4.2, h3]
      have h5 : h z = q z z := by
        by_cases hzE : z ∈ E
        · simp [h, hzE]
        · have hc1 : ContinuousAt h z := by
            have : h =ᶠ[𝓝 z] fun w => g w - f w := by
              filter_upwards [hnhds ⟨hz, hzE⟩] with w hw
              simp [h, hw.2]
            exact (((hg.differentiableAt (hnhds ⟨hz, hzE⟩)).sub
              (hd z ⟨hz, hzE⟩)).continuousAt).congr this.symm
          exact tendsto_nhds_unique_of_eventuallyEq (hc1.tendsto.mono_left nhdsWithin_le_nhds)
            ((hq z hz).continuousAt.tendsto.mono_left nhdsWithin_le_nhds) h2
      filter_upwards [eventually_nhdsWithin_iff.1 h2] with w hw
      rcases eq_or_ne w z with rfl | hne
      · exact h5
      · exact hw hne
    exact ((hq z hz).differentiableAt.congr_of_eventuallyEq h1).differentiableWithinAt
  · have h1 : g =ᶠ[𝓝 z] fun w => f w + h w := by
      filter_upwards [hnhds hz] with w hw using hgf w hw
    exact (((hd z hz).add (hh.differentiableAt (hU.mem_nhds hz.1))).congr_of_eventuallyEq
      h1).differentiableWithinAt
  · obtain ⟨g₂, hg₂, h₂⟩ := hpp a ha
    refine ⟨fun w => g₂ w + h w, hg₂.add (hh.analyticAt (hU.mem_nhds (hEU ha))), ?_⟩
    filter_upwards [h₂, hEd ha] with w h3 h4
    rw [hgf w h4, ← h3]; ring

end Thousand.MittagLeffler
