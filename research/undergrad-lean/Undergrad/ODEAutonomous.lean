import Undergrad.ODEMaximal

/-! # Autonomous equations `x' = f x` (79-81) -/

namespace Undergrad.ODE

open Set Filter Topology Metric

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {f : E → E} {Ω : Set E} {t₀ : ℝ} {x₀ : E} {J J' : Set ℝ} {γ γ' : ℝ → E}

/-- Maximal solution of `x' = f x` in `Ω`. -/
abbrev AMax (f : E → E) (Ω : Set E) (t₀ : ℝ) (x₀ : E) (J : Set ℝ) (γ : ℝ → E) : Prop :=
  Maximal (fun _ => f) (univ ×ˢ Ω) t₀ x₀ J γ

theorem Sol.shift (h : Sol (fun _ => f) (univ ×ˢ Ω) t₀ x₀ J γ) (c : ℝ) :
    Sol (fun _ => f) (univ ×ˢ Ω) (t₀ - c) x₀ ((· + c) ⁻¹' J) (fun t => γ (t + c)) where
  isOpen := h.isOpen.preimage (by fun_prop)
  conn := ⟨fun _ ha _ hb _ ht => h.conn.out ha hb ⟨by linarith [ht.1], by linarith [ht.2]⟩⟩
  mem := by simpa using h.mem
  init := by simpa using h.init
  graph := fun t ht => ⟨mem_univ _, (h.graph _ ht).2⟩
  deriv := fun t ht => (h.deriv _ ht).comp_add_const t c

/-- Entry 79, translates in time of maximal solutions are maximal solutions. -/
theorem Maximal.shift (h : AMax f Ω t₀ x₀ J γ) (c : ℝ) :
    AMax f Ω (t₀ - c) x₀ ((· + c) ⁻¹' J) (fun t => γ (t + c)) := by
  refine ⟨h.1.shift c, fun J' γ' h' => ?_⟩
  have h1 := h'.shift (-c)
  rw [sub_neg_eq_add, sub_add_cancel] at h1
  obtain ⟨hJ, he⟩ := h.2 _ _ h1
  refine ⟨fun t ht => hJ (by simpa using ht), fun t ht => ?_⟩
  simpa using he (show t + c ∈ (· + -c) ⁻¹' J' by simpa using ht)

/-- Entries 79 and 80, **distinct orbits do not meet**: two maximal solutions of an autonomous
equation that pass through a common point are translates of each other in time, domains included. -/
theorem orbit_translate (hf : Field (fun _ => f) (univ ×ˢ Ω)) {t₀' : ℝ} {x₀' : E}
    (h : AMax f Ω t₀ x₀ J γ) (h' : AMax f Ω t₀' x₀' J' γ') {s s' : ℝ} (hs : s ∈ J) (hs' : s' ∈ J')
    (he : γ s = γ' s') (t : ℝ) :
    (t + s ∈ J ↔ t + s' ∈ J') ∧ (t + s ∈ J → γ (t + s) = γ' (t + s')) := by
  have h1 := (h.restart hf hs).shift s
  have h2 := (h'.restart hf hs').shift s'
  rw [sub_self] at h1 h2
  rw [he] at h1
  obtain ⟨hJ, hg⟩ := h1.unique h2
  exact ⟨Set.ext_iff.1 hJ t, fun ht => hg ht⟩

/-- Entry 79, the **flow property** `φ_{t + s}(x) = φ_t(φ_s(x))`, where `φ_t(x)` is the value at `t` of
the maximal solution started at `x` at time `0`. -/
theorem flow_add (hf : Field (fun _ => f) (univ ×ˢ Ω)) (h : AMax f Ω 0 x₀ J γ) {s : ℝ} (hs : s ∈ J)
    (h' : AMax f Ω 0 (γ s) J' γ') (t : ℝ) :
    (t + s ∈ J ↔ t ∈ J') ∧ (t + s ∈ J → γ (t + s) = γ' t) := by
  simpa using orbit_translate hf h h' hs h'.1.mem h'.1.init.symm t

/-- Equilibria are exactly the constant orbits: a maximal solution that meets a zero of `f` is
constant and defined for all times. -/
theorem equilibrium_const (hf : Field (fun _ => f) (univ ×ˢ Ω)) (h : AMax f Ω t₀ x₀ J γ) {s : ℝ}
    (hs : s ∈ J) (h0 : f (γ s) = 0) : J = univ ∧ ∀ t, γ t = x₀ := by
  have hc : Sol (fun _ => f) (univ ×ˢ Ω) s (γ s) univ (fun _ => γ s) :=
    ⟨isOpen_univ, ordConnected_univ, mem_univ _, rfl, fun _ _ => ⟨mem_univ _, (h.1.graph s hs).2⟩,
      fun t _ => by rw [h0]; exact hasDerivAt_const t _⟩
  obtain ⟨hJ, he⟩ := (h.restart hf hs).2 _ _ hc
  have he' : ∀ t, γ t = γ s := fun t => (he (mem_univ t)).symm
  exact ⟨univ_subset_iff.1 hJ, fun t => by rw [he' t, ← he' t₀, h.1.init]⟩

/-- Entry 80, **the orbits of a phase portrait**. A maximal solution of an autonomous equation is
either constant (an equilibrium), or periodic and injective over one period (a simple closed
orbit, defined for all times), or injective (an orbit without self-intersection). Together with
`orbit_translate`, the phase space is partitioned into these three kinds of orbits. -/
theorem orbit_trichotomy (hf : Field (fun _ => f) (univ ×ˢ Ω)) (h : AMax f Ω t₀ x₀ J γ) :
    (J = univ ∧ f x₀ = 0 ∧ ∀ t, γ t = x₀) ∨
    (J = univ ∧ ∃ T > 0, Function.Periodic γ T ∧ InjOn γ (Ico 0 T)) ∨ InjOn γ J := by
  by_cases hinj : InjOn γ J
  · exact Or.inr (Or.inr hinj)
  have hper : ∀ a ∈ J, ∀ b ∈ J, γ a = γ b → ∀ t, (t ∈ J ↔ t + (b - a) ∈ J) ∧
      (t ∈ J → γ (t + (b - a)) = γ t) := fun a ha b hb hab t => by
    obtain ⟨h1, h2⟩ := orbit_translate hf h h ha hb hab (t - a)
    rw [sub_add_cancel, show t - a + b = t + (b - a) by ring] at h1 h2
    exact ⟨h1, fun ht => (h2 ht).symm⟩
  rw [InjOn] at hinj
  push Not at hinj
  obtain ⟨a, ha, b, hb, hab, hne⟩ := hinj
  -- the interval is invariant under a nonzero translation, so it is the whole line
  obtain ⟨T, hT, hJT⟩ : ∃ T > 0, ∀ t, t ∈ J ↔ t + T ∈ J := by
    rcases lt_or_gt_of_ne hne with hlt | hlt
    · exact ⟨b - a, sub_pos.2 hlt, fun t => (hper a ha b hb hab t).1⟩
    · exact ⟨a - b, sub_pos.2 hlt, fun t => (hper b hb a ha hab.symm t).1⟩
  have hup : ∀ n : ℕ, t₀ + n * T ∈ J := fun n => by
    induction n with
    | zero => simpa using h.1.mem
    | succ n ih => have := (hJT _).1 ih; convert this using 1; push_cast; ring
  have hdown : ∀ n : ℕ, t₀ - n * T ∈ J := fun n => by
    induction n with
    | zero => simpa using h.1.mem
    | succ n ih =>
      refine (hJT _).2 ?_
      convert ih using 1; push_cast; ring
  have hJ : J = univ := eq_univ_of_forall fun t => by
    obtain ⟨n, hn⟩ := exists_nat_gt (|t - t₀| / T)
    rw [div_lt_iff₀ hT, abs_lt] at hn
    exact h.1.conn.out (hdown n) (hup n) ⟨by linarith [hn.1], by linarith [hn.2]⟩
  have hcont : Continuous γ := continuous_iff_continuousAt.2 fun t =>
    h.1.continuousAt (hJ ▸ mem_univ t)
  -- the group of periods
  let P : AddSubgroup ℝ :=
    { carrier := {c | Function.Periodic γ c}
      add_mem' := fun ha hb => ha.add_period hb
      zero_mem' := fun t => by rw [add_zero]
      neg_mem' := fun ha => ha.neg }
  have hP : ∀ c d, γ c = γ d → d - c ∈ P := fun c d hcd t =>
    (hper c (hJ ▸ mem_univ c) d (hJ ▸ mem_univ d) hcd t).2 (hJ ▸ mem_univ t)
  have hcases : Dense (P : Set ℝ) ∨ ∃ g ∈ P, ∀ x ∈ P, ∃ n : ℤ, n • g = x := by
    rcases AddSubgroup.dense_or_isCyclic P with hd | ⟨⟨g, hgP⟩, hg⟩
    · exact Or.inl hd
    · refine Or.inr ⟨g, hgP, fun x hx => ?_⟩
      obtain ⟨n, hn⟩ := hg ⟨x, hx⟩
      exact ⟨n, congrArg Subtype.val hn⟩
  rcases hcases with hd | ⟨g, hgP, hg⟩
  · left
    have hconst : ∀ t, γ t = x₀ := fun t => by
      have h1 : IsClosed {c | γ (t₀ + c) = γ t₀} := isClosed_eq (by fun_prop) continuous_const
      have h2 : (P : Set ℝ) ⊆ {c | γ (t₀ + c) = γ t₀} := fun c hc => hc t₀
      have h3 : t - t₀ ∈ {c | γ (t₀ + c) = γ t₀} := h1.closure_subset_iff.2 h2 (hd _)
      have h4 : γ (t₀ + (t - t₀)) = γ t₀ := h3
      rw [add_sub_cancel, h.1.init] at h4; exact h4
    refine ⟨hJ, ?_, hconst⟩
    have h1 := h.1.deriv t₀ h.1.mem
    have h2 : HasDerivAt γ 0 t₀ := by
      rw [show γ = fun _ => x₀ from funext hconst]; exact hasDerivAt_const _ _
    rw [h.1.init] at h1
    exact h1.unique h2
  · right; left
    have hg0 : g ≠ 0 := fun h0 => by
      obtain ⟨n, hn⟩ := hg _ (hP a b hab)
      rw [h0, smul_zero] at hn
      exact hne (sub_eq_zero.1 hn.symm).symm
    refine ⟨hJ, |g|, abs_pos.2 hg0, ?_, fun c hc d hd hcd => ?_⟩
    · rcases abs_choice g with e | e <;> rw [e]
      exacts [hgP, P.neg_mem hgP]
    · obtain ⟨n, hn⟩ := hg _ (hP c d hcd)
      have h2 : |d - c| < |g| := by rw [abs_lt]; constructor <;> linarith [hc.1, hc.2, hd.1, hd.2]
      rw [← hn, zsmul_eq_mul, abs_mul] at h2
      have h3 : |(n : ℝ)| < 1 := by
        by_contra hcon
        push Not at hcon
        nlinarith [abs_nonneg g]
      have h4 : n = 0 := by
        rw [← Int.cast_abs] at h3
        have h5 : |n| < 1 := by exact_mod_cast h3
        exact Int.abs_lt_one_iff.1 h5
      rw [h4, zero_smul] at hn
      linarith

/-! ## Qualitative behaviour (81) -/

/-- Entry 81, a solution that stays in a compact subset of `Ω` in the future exists for all
future times. -/
theorem global_of_compact [CompleteSpace E] (hf : Field (fun _ => f) (univ ×ˢ Ω))
    (h : AMax f Ω t₀ x₀ J γ) {C : Set E} (hC : IsCompact C) (hCΩ : C ⊆ Ω)
    (hstay : ∀ t ∈ J, t₀ ≤ t → γ t ∈ C) : Ici t₀ ⊆ J := by
  by_cases hb : BddAbove J
  · exfalso
    obtain ⟨c, hc, h1⟩ := exit_compact_right hf h hb
      ((isCompact_Icc (a := t₀) (b := sSup J)).prod hC) (prod_mono (subset_univ _) hCΩ)
    have hm : max c t₀ ∈ J := by
      rcases max_choice c t₀ with e | e <;> rw [e]
      exacts [hc, h.1.mem]
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 h.1.isOpen _ hm
    have h2 : max c t₀ + ε / 2 ∈ J := hball (by
      rw [mem_ball, Real.dist_eq, add_sub_cancel_left, abs_of_pos (half_pos hε)]; linarith)
    have h3 := le_max_left c t₀
    have h4 := le_max_right c t₀
    exact h1 _ h2 (by linarith) ⟨⟨by linarith, le_csSup hb h2⟩, hstay _ h2 (by linarith)⟩
  · intro t ht
    rw [not_bddAbove_iff] at hb
    obtain ⟨s, hs, hts⟩ := hb t
    exact h.1.conn.out h.1.mem hs ⟨ht, hts.le⟩

/-- Entry 81, if a solution converges as `t → ∞` to a point of `Ω`, that point is an equilibrium. -/
theorem limit_equilibrium (hf : Field (fun _ => f) (univ ×ˢ Ω)) (h : AMax f Ω t₀ x₀ J γ)
    (hJ : Ici t₀ ⊆ J) {p : E} (hp : p ∈ Ω) (hlim : Tendsto γ atTop (𝓝 p)) : f p = 0 := by
  have hcf : ContinuousAt f p := by
    have h1 := hf.cont.continuousAt (hf.isOpen.mem_nhds (show ((0 : ℝ), p) ∈ univ ×ˢ Ω from ⟨mem_univ _, hp⟩))
    exact h1.comp (f := fun x : E => ((0 : ℝ), x)) (by fun_prop)
  have hfl : Tendsto (fun t => f (γ t)) atTop (𝓝 (f p)) := hcf.tendsto.comp hlim
  -- increments over unit time tend both to `0` and to `f p`
  have hinc : Tendsto (fun t => γ (t + 1) - γ t) atTop (𝓝 0) := by
    simpa using (hlim.comp (tendsto_atTop_add_const_right _ 1 tendsto_id)).sub hlim
  by_contra hne
  have hpos : 0 < ‖f p‖ / 3 := by have := norm_pos_iff.2 hne; positivity
  obtain ⟨S, hS⟩ := (eventually_atTop.1 (hfl.eventually (ball_mem_nhds _ hpos)))
  obtain ⟨S', hS'⟩ := (eventually_atTop.1 (hinc.eventually (ball_mem_nhds _ hpos)))
  set t := max t₀ (max S S')
  have ht0 : t₀ ≤ t := le_max_left _ _
  have htS : S ≤ t := (le_max_left _ _).trans (le_max_right _ _)
  have htS' : S' ≤ t := (le_max_right _ _).trans (le_max_right _ _)
  have h1 := (convex_Icc t (t + 1)).norm_image_sub_le_of_norm_hasDerivWithin_le
    (f := fun s => γ s - s • f p) (f' := fun s => f (γ s) - f p) (C := ‖f p‖ / 3)
    (fun s hs => by
      have h2 : HasDerivAt (fun s : ℝ => s • f p) (f p) s := by
        simpa using (hasDerivAt_id s).smul_const (f p)
      exact ((h.1.deriv s (hJ (ht0.trans hs.1))).sub h2).hasDerivWithinAt)
    (fun s hs => by
      have := hS s (htS.trans hs.1)
      rw [← dist_eq_norm]; exact this.le)
    (left_mem_Icc.2 (by linarith)) (right_mem_Icc.2 (by linarith))
  have h3 := hS' t htS'
  rw [dist_zero_right] at h3
  have h4 : γ (t + 1) - (t + 1) • f p - (γ t - t • f p) = (γ (t + 1) - γ t) - f p := by
    rw [add_smul, one_smul]; abel
  rw [h4, add_sub_cancel_left, norm_one, mul_one] at h1
  have h5 : ‖f p‖ ≤ ‖γ (t + 1) - γ t‖ + ‖γ (t + 1) - γ t - f p‖ := by
    calc ‖f p‖ = ‖(γ (t + 1) - γ t) - (γ (t + 1) - γ t - f p)‖ := by congr 1; abel
      _ ≤ _ := norm_sub_le _ _
  linarith [norm_pos_iff.2 hne]

/-- Entry 81, a function with nonpositive derivative along `f` decreases along solutions. -/
theorem antitone_along (h : AMax f Ω t₀ x₀ J γ) {V : E → ℝ} {V' : E → E →L[ℝ] ℝ}
    (hV : ∀ x ∈ Ω, HasFDerivAt V (V' x) x) (hV' : ∀ x ∈ Ω, V' x (f x) ≤ 0) :
    AntitoneOn (V ∘ γ) J := by
  have hd : ∀ t ∈ J, HasDerivAt (V ∘ γ) (V' (γ t) (f (γ t))) t := fun t ht =>
    (hV _ (h.1.graph t ht).2).comp_hasDerivAt t (h.1.deriv t ht)
  refine antitoneOn_of_deriv_nonpos h.1.conn.convex
    (fun t ht => (hd t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hd t (interior_subset ht)).differentiableAt.differentiableWithinAt)
    fun t ht => ?_
  rw [(hd t (interior_subset ht)).deriv]
  exact hV' _ (h.1.graph t (interior_subset ht)).2

/-- Entry 81, **first integrals** are constant along solutions. -/
theorem first_integral (h : AMax f Ω t₀ x₀ J γ) {V : E → ℝ} {V' : E → E →L[ℝ] ℝ}
    (hV : ∀ x ∈ Ω, HasFDerivAt V (V' x) x) (hV' : ∀ x ∈ Ω, V' x (f x) = 0) {t : ℝ} (ht : t ∈ J) :
    V (γ t) = V x₀ := by
  have h1 := antitone_along h hV fun x hx => (hV' x hx).le
  have h2 := antitone_along (V := fun x => -V x) (V' := fun x => -V' x) h (fun x hx => (hV x hx).neg)
    fun x hx => by simp [hV' x hx]
  rw [← h.1.init]
  rcases le_total t t₀ with hle | hle
  · have a := h1 ht h.1.mem hle
    have b := h2 ht h.1.mem hle
    simp only [Function.comp] at a b; linarith
  · have a := h1 h.1.mem ht hle
    have b := h2 h.1.mem ht hle
    simp only [Function.comp] at a b; linarith

/-- Entry 81, **Lyapunov's stability theorem**. Let `p ∈ Ω` and let `V` be differentiable on `Ω` with
`V p = 0`, `V > 0` elsewhere on `Ω`, and `V' x (f x) ≤ 0`. Then `p` is stable: for each `ε > 0`
there is `δ > 0` such that maximal solutions starting `δ`-close to `p` exist for all future times and
stay `ε`-close to `p`. -/
theorem lyapunov_stability [FiniteDimensional ℝ E] (hf : Field (fun _ => f) (univ ×ˢ Ω))
    (hΩ : IsOpen Ω) {p : E} (hp : p ∈ Ω) {V : E → ℝ} {V' : E → E →L[ℝ] ℝ}
    (hV : ∀ x ∈ Ω, HasFDerivAt V (V' x) x) (hV0 : V p = 0) (hVpos : ∀ x ∈ Ω, x ≠ p → 0 < V x)
    (hV' : ∀ x ∈ Ω, V' x (f x) ≤ 0) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ t₀ x₀ J γ, ‖x₀ - p‖ < δ → AMax f Ω t₀ x₀ J γ →
      Ici t₀ ⊆ J ∧ ∀ t, t₀ ≤ t → ‖γ t - p‖ < ε := by
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  obtain ⟨r₀, hr₀, hball⟩ := Metric.isOpen_iff.1 hΩ p hp
  set r := min (r₀ / 2) (ε / 2) with hr
  have hr0 : 0 < r := by positivity
  have hrΩ : closedBall p r ⊆ Ω := (closedBall_subset_ball (by
    have := min_le_left (r₀ / 2) (ε / 2); linarith)).trans hball
  have hrε : r < ε := by have := min_le_right (r₀ / 2) (ε / 2); linarith
  have hcV : ContinuousOn V Ω := fun x hx => (hV x hx).continuousAt.continuousWithinAt
  -- `V` is at least some `m > 0` on the sphere of radius `r`
  obtain ⟨m, hm, hmV⟩ : ∃ m > 0, ∀ x ∈ sphere p r, m ≤ V x := by
    rcases (sphere p r).eq_empty_or_nonempty with he | hne
    · exact ⟨1, one_pos, by simp [he]⟩
    · obtain ⟨y, hy, hmin⟩ := (isCompact_sphere p r).exists_isMinOn hne
        (hcV.mono (sphere_subset_closedBall.trans hrΩ))
      refine ⟨V y, hVpos y (hrΩ (sphere_subset_closedBall hy)) ?_, fun x hx => hmin hx⟩
      rintro rfl
      rw [mem_sphere, dist_self] at hy; exact hr0.ne hy
  have hnear : ∀ᶠ x in 𝓝 p, V x < m :=
    (hV p hp).continuousAt.eventually (gt_mem_nhds (by rwa [hV0]))
  obtain ⟨δ₁, hδ₁, hδV⟩ := Metric.eventually_nhds_iff_ball.1 hnear
  refine ⟨min δ₁ r, by positivity, fun t₀ x₀ J γ hx₀ h => ?_⟩
  have hx1 : V x₀ < m := hδV _ (by rw [mem_ball, dist_eq_norm]; exact hx₀.trans_le (min_le_left _ _))
  have hx2 : ‖x₀ - p‖ < r := hx₀.trans_le (min_le_right _ _)
  have hdec := antitone_along h hV hV'
  have hstay : ∀ t ∈ J, t₀ ≤ t → ‖γ t - p‖ < r := fun t ht htt => by
    by_contra hcon
    push Not at hcon
    have hsub : Icc t₀ t ⊆ J := h.1.conn.out h.1.mem ht
    have hc : ContinuousOn (fun s => ‖γ s - p‖) (Icc t₀ t) := fun s hs =>
      ((h.1.continuousAt (hsub hs)).sub continuousAt_const).norm.continuousWithinAt
    obtain ⟨s, hs, hsr⟩ := intermediate_value_Icc htt hc
      (show r ∈ Icc ‖γ t₀ - p‖ ‖γ t - p‖ from ⟨by rw [h.1.init]; exact hx2.le, hcon⟩)
    have h1 := hmV (γ s) (by rw [mem_sphere, dist_eq_norm]; exact hsr)
    have h2 := hdec h.1.mem (hsub hs) hs.1
    simp only [Function.comp, h.1.init] at h2
    linarith
  have hglob := global_of_compact hf h (isCompact_closedBall p r) hrΩ fun t ht htt => by
    rw [mem_closedBall, dist_eq_norm]; exact (hstay t ht htt).le
  exact ⟨hglob, fun t ht => (hstay t (hglob ht) ht).trans hrε⟩

end Undergrad.ODE
