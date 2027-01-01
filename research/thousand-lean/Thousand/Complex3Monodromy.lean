import Mathlib.Analysis.Analytic.Uniqueness
import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.AlgebraicTopology.FundamentalGroupoid.SimplyConnected
import Mathlib.Tactic

/-!
# The monodromy theorem for analytic continuation
-/

set_option autoImplicit false

open Filter Topology Set unitInterval

namespace Thousand.Monodromy

/-- `F` is an **analytic continuation along** `γ` (a family of function elements): each `F t` is analytic at `γ t`, and
for `s` close to `t` the functions `F s` and `F t` agree near `γ s`. -/
def IsContinuation (γ : I → ℂ) (F : I → ℂ → ℂ) : Prop :=
  ∀ t, AnalyticAt ℂ (F t) (γ t) ∧ ∀ᶠ s in 𝓝 t, F s =ᶠ[𝓝 (γ s)] F t

theorem IsContinuation.comp {γ : I → ℂ} {F : I → ℂ → ℂ} (h : IsContinuation γ F) {φ : I → I} (hφ : Continuous φ) :
    IsContinuation (γ ∘ φ) (F ∘ φ) := fun t => ⟨(h (φ t)).1, hφ.continuousAt.eventually (h (φ t)).2⟩

/-- Near each point of the parameter, the agreement of a continuation with a fixed analytic function propagates. -/
theorem eventually_iff {γ : I → ℂ} (hγ : Continuous γ) {F : I → ℂ → ℂ} (hF : IsContinuation γ F) {g : ℂ → ℂ} {c : ℂ}
    {r : ℝ} (hg : AnalyticOnNhd ℂ g (Metric.ball c r)) {t : I} (ht : γ t ∈ Metric.ball c r) :
    ∀ᶠ s in 𝓝 t, (F s =ᶠ[𝓝 (γ s)] g ↔ F t =ᶠ[𝓝 (γ t)] g) := by
  obtain ⟨ρ, hρ, hρF⟩ := Metric.eventually_nhds_iff_ball.1 (hF t).1.eventually_analyticAt
  have h1 : ∀ᶠ s in 𝓝 t, γ s ∈ Metric.ball (γ t) ρ ∩ Metric.ball c r :=
    hγ.continuousAt.eventually_mem ((Metric.isOpen_ball.inter Metric.isOpen_ball).mem_nhds ⟨Metric.mem_ball_self hρ, ht⟩)
  have hpre : IsPreconnected (Metric.ball (γ t) ρ ∩ Metric.ball c r) :=
    ((convex_ball _ _).inter (convex_ball _ _)).isPreconnected
  have a1 : AnalyticOnNhd ℂ (F t) (Metric.ball (γ t) ρ ∩ Metric.ball c r) := fun z hz => hρF z hz.1
  have a2 : AnalyticOnNhd ℂ g (Metric.ball (γ t) ρ ∩ Metric.ball c r) := fun z hz => hg z hz.2
  have key {x y : ℂ} (hx : x ∈ Metric.ball (γ t) ρ ∩ Metric.ball c r) (hy : y ∈ Metric.ball (γ t) ρ ∩ Metric.ball c r)
      (h : F t =ᶠ[𝓝 x] g) : F t =ᶠ[𝓝 y] g :=
    (a1.eqOn_of_preconnected_of_eventuallyEq a2 hpre hx h).eventuallyEq_of_mem
      ((Metric.isOpen_ball.inter Metric.isOpen_ball).mem_nhds hy)
  filter_upwards [h1, (hF t).2] with s hs hst
  exact ⟨fun h => key hs ⟨Metric.mem_ball_self hρ, ht⟩ (hst.symm.trans h),
    fun h => hst.trans (key ⟨Metric.mem_ball_self hρ, ht⟩ hs h)⟩

/-- A property of the parameter that is locally constant on a preconnected set is constant there. -/
theorem constant_of_locally {X : Type*} [TopologicalSpace X] {J : Set X} (hJ : IsPreconnected J) {P : X → Prop}
    (h : ∀ t ∈ J, ∀ᶠ s in 𝓝 t, (P s ↔ P t)) {s t : X} (hs : s ∈ J) (ht : t ∈ J) : P s ↔ P t := by
  by_contra hne
  have hopen : ∀ c : Prop, ∀ x ∈ J, (P x ↔ c) → ∀ᶠ y in 𝓝 x, (P y ↔ c) := fun c x hx hxc =>
    (h x hx).mono fun y hy => hy.trans hxc
  obtain ⟨x, hxJ, hx1, hx2⟩ := hJ (interior {x | (P x ↔ P s)}) (interior {x | (P x ↔ ¬ P s)}) isOpen_interior isOpen_interior
    (fun x hx => by
      by_cases hc : P x ↔ P s
      · exact .inl (mem_interior_iff_mem_nhds.2 (hopen _ x hx hc))
      · exact .inr (mem_interior_iff_mem_nhds.2 (hopen _ x hx (by tauto))))
    ⟨s, hs, mem_interior_iff_mem_nhds.2 (hopen _ s hs .rfl)⟩
    ⟨t, ht, mem_interior_iff_mem_nhds.2 (hopen _ t ht (by tauto))⟩
  have a1 : P x ↔ P s := interior_subset hx1
  have a2 : P x ↔ ¬ P s := interior_subset hx2
  tauto

/-- If a path stays in a disc on a connected set of parameters, then a continuation agrees with a function that is
analytic on the disc at all parameters or at none. -/
theorem iff_of_ball {γ : I → ℂ} (hγ : Continuous γ) {F : I → ℂ → ℂ} (hF : IsContinuation γ F) {g : ℂ → ℂ} {c : ℂ}
    {r : ℝ} (hg : AnalyticOnNhd ℂ g (Metric.ball c r)) {J : Set I} (hJ : IsPreconnected J)
    (hJγ : ∀ t ∈ J, γ t ∈ Metric.ball c r) {s t : I} (hs : s ∈ J) (ht : t ∈ J) :
    F s =ᶠ[𝓝 (γ s)] g ↔ F t =ᶠ[𝓝 (γ t)] g :=
  constant_of_locally hJ (P := fun t => F t =ᶠ[𝓝 (γ t)] g) (fun t ht => eventually_iff hγ hF hg (hJγ t ht)) hs ht

/-- Two analytic continuations along the same path that agree at the start agree at each parameter. -/
theorem IsContinuation.unique {γ : I → ℂ} (hγ : Continuous γ) {F G : I → ℂ → ℂ} (hF : IsContinuation γ F)
    (hG : IsContinuation γ G) (h0 : F 0 =ᶠ[𝓝 (γ 0)] G 0) (t : I) : F t =ᶠ[𝓝 (γ t)] G t := by
  refine (constant_of_locally isPreconnected_univ (P := fun t => F t =ᶠ[𝓝 (γ t)] G t) (fun t _ => ?_) (mem_univ 0)
    (mem_univ t)).1 h0
  obtain ⟨ρ, hρ, hρG⟩ := Metric.eventually_nhds_iff_ball.1 (hG t).1.eventually_analyticAt
  filter_upwards [eventually_iff hγ hF hρG (Metric.mem_ball_self hρ), (hG t).2] with s hs hGs
  exact ⟨fun h => hs.1 (h.trans hGs), fun h => (hs.2 h).trans hGs.symm⟩

/-- Q4455046, **Monodromy theorem**: let `H` be a homotopy with fixed end points between two paths `p`, `q` from `a` to `b`
in the plane, and suppose that the function element `f₀` at `a` can be continued analytically along each path `H u` of the
homotopy. Then the analytic continuations of `f₀` along `p` and along `q` give the same function element at `b`. -/
theorem monodromy {a b : ℂ} {p q : Path a b} (H : p.Homotopy q) {f₀ : ℂ → ℂ}
    (hH : ∀ u, ∃ F : I → ℂ → ℂ, IsContinuation (fun t => H (u, t)) F ∧ F 0 =ᶠ[𝓝 a] f₀)
    {Fp Fq : I → ℂ → ℂ} (hp : IsContinuation p Fp) (hp0 : Fp 0 =ᶠ[𝓝 a] f₀) (hq : IsContinuation q Fq)
    (hq0 : Fq 0 =ᶠ[𝓝 a] f₀) : Fp 1 =ᶠ[𝓝 b] Fq 1 := by
  choose F hF hF0 using hH
  have hHc (u : I) : Continuous fun t => H (u, t) := by fun_prop
  have h0 (u : I) : H (u, 0) = a := by simp
  have h1 (u : I) : H (u, 1) = b := by simp
  -- near `u₀`, the continuations agree with the continuation for `u₀`
  have key (u₀ t : I) : ∀ᶠ u in 𝓝 u₀, F u t =ᶠ[𝓝 (H (u, t))] F u₀ t := by
    refine (constant_of_locally isPreconnected_univ (P := fun t => ∀ᶠ u in 𝓝 u₀, F u t =ᶠ[𝓝 (H (u, t))] F u₀ t)
      (fun t _ => ?_) (mem_univ 0) (mem_univ t)).1 (.of_forall fun u => by rw [h0]; exact (hF0 u).trans (hF0 u₀).symm)
    obtain ⟨ρ, hρ, hρF⟩ := Metric.eventually_nhds_iff_ball.1 (hF u₀ t).1.eventually_analyticAt
    have hc : ∀ᶠ z : I × I in 𝓝 (u₀, t), H z ∈ Metric.ball (H (u₀, t)) ρ :=
      H.continuous.continuousAt.eventually_mem (Metric.ball_mem_nhds _ hρ)
    obtain ⟨U, hU, J₀, hJ₀, hUJ⟩ := mem_nhds_prod_iff.1 hc
    obtain ⟨J, hJ, hJt, hJJ⟩ : ∃ J ∈ 𝓝 t, IsPreconnected J ∧ J ⊆ J₀ := by
      exact ⟨ordConnectedComponent J₀ t, ordConnectedComponent_mem_nhds.2 hJ₀, OrdConnected.isPreconnected inferInstance,
        ordConnectedComponent_subset⟩
    filter_upwards [hJ, (hF u₀ t).2] with s hs hst
    have h2 : ∀ᶠ u in 𝓝 u₀, F u₀ s =ᶠ[𝓝 (H (u, s))] F u₀ t := by
      have h3 : Tendsto (fun u => H (u, s)) (𝓝 u₀) (𝓝 (H (u₀, s))) :=
        (show Continuous fun u => H (u, s) by fun_prop).tendsto u₀
      exact h3.eventually hst.eventually_nhds
    have h4 : ∀ u ∈ U, (F u s =ᶠ[𝓝 (H (u, s))] F u₀ t ↔ F u t =ᶠ[𝓝 (H (u, t))] F u₀ t) := fun u hu =>
      iff_of_ball (hHc u) (hF u) hρF hJt (fun t' ht' => hUJ (mk_mem_prod hu (hJJ ht'))) hs (mem_of_mem_nhds hJ)
    constructor
    · intro h
      filter_upwards [h, h2, hU] with u a1 a2 a3 using (h4 u a3).1 (a1.trans a2)
    · intro h
      filter_upwards [h, h2, hU] with u a1 a2 a3 using ((h4 u a3).2 a1).trans a2.symm
  have hconst : F 0 1 =ᶠ[𝓝 b] F 1 1 := by
    refine ((constant_of_locally isPreconnected_univ (P := fun u => F 0 1 =ᶠ[𝓝 b] F u 1) (fun u _ => ?_) (mem_univ 0)
      (mem_univ 1)).1 .rfl)
    filter_upwards [key u 1] with v hv
    rw [h1] at hv
    exact ⟨fun h => h.trans hv, fun h => h.trans hv.symm⟩
  have e0 : Fp 1 =ᶠ[𝓝 (p 1)] F 0 1 := hp.unique p.continuous (by simpa using hF 0)
    (by rw [p.source]; exact hp0.trans (hF0 0).symm) 1
  have e1 : Fq 1 =ᶠ[𝓝 (q 1)] F 1 1 := hq.unique q.continuous (by simpa using hF 1)
    (by rw [q.source]; exact hq0.trans (hF0 1).symm) 1
  rw [p.target] at e0; rw [q.target] at e1
  exact e0.trans (hconst.trans e1.symm)

/-- The usual consequence of the **monodromy theorem**: let `U` be a simply connected domain and `f₀` a function element at
`z₀ ∈ U` that can be continued analytically along each path in `U` that starts at `z₀`. Then there is an analytic function on
`U` that agrees with `f₀` near `z₀`, and it is unique. -/
theorem monodromy_simply_connected {U : Set ℂ} (hU : IsOpen U) [SimplyConnectedSpace U] (z₀ : U) {f₀ : ℂ → ℂ}
    (hc : ∀ (z : U) (γ : Path z₀ z), ∃ F : I → ℂ → ℂ, IsContinuation (fun t => γ t) F ∧ F 0 =ᶠ[𝓝 (z₀ : ℂ)] f₀) :
    ∃ f : ℂ → ℂ, AnalyticOnNhd ℂ f U ∧ f =ᶠ[𝓝 (z₀ : ℂ)] f₀ ∧
      ∀ g : ℂ → ℂ, AnalyticOnNhd ℂ g U → g =ᶠ[𝓝 (z₀ : ℂ)] f₀ → EqOn g f U := by
  classical
  choose F hF hF0 using hc
  let P (z : U) : Path z₀ z := PathConnectedSpace.somePath z₀ z
  let E (z : U) : ℂ → ℂ := F z (P z) 1
  let f : ℂ → ℂ := fun z => if h : z ∈ U then E ⟨z, h⟩ z else 0
  have hfE (z : U) : f z = E z z := by simp only [f, dif_pos z.2]
  have path_ind (z : U) (γ γ' : Path z₀ z) : F z γ 1 =ᶠ[𝓝 (z : ℂ)] F z γ' 1 := by
    obtain ⟨H⟩ := SimplyConnectedSpace.paths_homotopic γ γ'
    have cont : Continuous (Subtype.val : U → ℂ) := continuous_subtype_val
    refine monodromy (p := γ.map cont) (q := γ'.map cont) (H.map ⟨Subtype.val, cont⟩) (f₀ := f₀) (fun u => ?_)
      (hF z γ) (hF0 z γ) (hF z γ') (hF0 z γ')
    exact ⟨F z (H.eval u), hF z (H.eval u), hF0 z (H.eval u)⟩
  have hEan (z : U) : AnalyticAt ℂ (E z) z := by
    have := (hF z (P z) 1).1
    simpa using this
  have hloc (z : U) : f =ᶠ[𝓝 (z : ℂ)] E z := by
    obtain ⟨ρ, hρ, hρE⟩ := Metric.eventually_nhds_iff_ball.1 ((hEan z).eventually_analyticAt.and (hU.mem_nhds z.2))
    filter_upwards [Metric.ball_mem_nhds (z : ℂ) hρ] with w hw
    have hwU : w ∈ U := (hρE w hw).2
    rw [show f w = E ⟨w, hwU⟩ w from hfE ⟨w, hwU⟩]
    -- the path to `z` followed by the segment to `w`
    let τ : Path z ⟨w, hwU⟩ :=
      { toFun := fun t => ⟨AffineMap.lineMap (z : ℂ) w (t : ℝ),
          (hρE _ ((convex_ball (z : ℂ) ρ).lineMap_mem (Metric.mem_ball_self hρ) hw t.2)).2⟩
        continuous_toFun := by
          refine Continuous.subtype_mk ?_ _
          exact AffineMap.lineMap_continuous.comp continuous_subtype_val
        source' := by simp
        target' := by simp }
    have hτ (t : I) : (τ t : ℂ) ∈ Metric.ball (z : ℂ) ρ :=
      (convex_ball (z : ℂ) ρ).lineMap_mem (Metric.mem_ball_self hρ) hw t.2
    set K := F ⟨w, hwU⟩ ((P z).trans τ) with hK
    have hKc := hF ⟨w, hwU⟩ ((P z).trans τ)
    let φ₁ : I → I := fun t => ⟨t / 2, by constructor <;> [linarith [t.2.1]; linarith [t.2.2]]⟩
    let φ₂ : I → I := fun t => ⟨(1 + t) / 2, by constructor <;> [linarith [t.2.1]; linarith [t.2.2]]⟩
    have cφ₁ : Continuous φ₁ := by refine Continuous.subtype_mk ?_ _; fun_prop
    have cφ₂ : Continuous φ₂ := by refine Continuous.subtype_mk ?_ _; fun_prop
    have t1 (t : I) : ((P z).trans τ) (φ₁ t) = P z t := by
      rw [Path.trans_apply, dif_pos (show (t : ℝ) / 2 ≤ 1 / 2 by linarith [t.2.2])]
      congr 1; ext; change 2 * ((t : ℝ) / 2) = t; ring
    have t2 (t : I) : ((P z).trans τ) (φ₂ t) = τ t := by
      by_cases h : (t : ℝ) = 0
      · have h' : t = 0 := Subtype.ext h
        subst h'
        rw [Path.trans_apply, dif_pos (show (1 + ((0 : I) : ℝ)) / 2 ≤ 1 / 2 by norm_num), τ.source]
        convert (P z).target using 2
        ext; change 2 * ((1 + (0 : ℝ)) / 2) = 1; norm_num
      · have : 0 < (t : ℝ) := lt_of_le_of_ne t.2.1 (Ne.symm h)
        rw [Path.trans_apply, dif_neg (show ¬ (1 + (t : ℝ)) / 2 ≤ 1 / 2 by linarith)]
        congr 1; ext; change 2 * ((1 + (t : ℝ)) / 2) - 1 = t; ring
    have k1 : IsContinuation (fun t => (P z t : ℂ)) (K ∘ φ₁) := by
      have := hKc.comp cφ₁
      simpa only [Function.comp_def, t1] using this
    have k2 : IsContinuation (fun t => (τ t : ℂ)) (K ∘ φ₂) := by
      have := hKc.comp cφ₂
      simpa only [Function.comp_def, t2] using this
    have e0 : φ₁ 0 = 0 := by ext; change (0 : ℝ) / 2 = 0; norm_num
    have e1 : φ₁ 1 = φ₂ 0 := by ext; change (1 : ℝ) / 2 = (1 + 0) / 2; norm_num
    have e2 : φ₂ 1 = 1 := by ext; change (1 + (1 : ℝ)) / 2 = 1; norm_num
    have m1 : K (φ₁ 1) =ᶠ[𝓝 ((P z 1 : U) : ℂ)] E z :=
      k1.unique (continuous_subtype_val.comp (P z).continuous) (hF z (P z)) (by
        change K (φ₁ 0) =ᶠ[𝓝 ((P z 0 : U) : ℂ)] F z (P z) 0
        rw [e0, (P z).source]
        exact (hF0 _ _).trans (hF0 _ _).symm) 1
    have m2 : K (φ₂ 1) =ᶠ[𝓝 ((τ 1 : U) : ℂ)] E z := by
      refine (iff_of_ball (continuous_subtype_val.comp τ.continuous) k2 (g := E z) (c := z) (r := ρ)
        (fun x hx => (hρE x hx).1) isPreconnected_univ (fun t _ => hτ t) (mem_univ 0) (mem_univ 1)).1 ?_
      have := m1
      rw [(P z).target, e1] at this
      change K (φ₂ 0) =ᶠ[𝓝 ((τ 0 : U) : ℂ)] E z
      rw [τ.source]; exact this
    rw [e2, τ.target] at m2
    exact ((path_ind ⟨w, hwU⟩ (P ⟨w, hwU⟩) ((P z).trans τ)).trans m2).self_of_nhds
  have hfan : AnalyticOnNhd ℂ f U := fun z hz => (hEan ⟨z, hz⟩).congr (hloc ⟨z, hz⟩).symm
  have hf0 : f =ᶠ[𝓝 (z₀ : ℂ)] f₀ := by
    refine (hloc z₀).trans ((path_ind z₀ (P z₀) (Path.refl z₀)).trans ?_)
    have h1 := hF z₀ (Path.refl z₀)
    have h2 : IsContinuation (fun _ => (z₀ : ℂ)) fun _ => F z₀ (Path.refl z₀) 0 := fun t => ⟨(h1 0).1, .of_forall fun _ => .rfl⟩
    exact (h1.unique continuous_const h2 .rfl 1).trans (hF0 _ _)
  refine ⟨f, hfan, hf0, fun g hg hg0 => ?_⟩
  exact hg.eqOn_of_preconnected_of_eventuallyEq hfan (isPreconnected_iff_preconnectedSpace.2 inferInstance) z₀.2
    (hg0.trans hf0.symm)

end Thousand.Monodromy
