import Mathlib
import Undergrad.ODEDifferentiable

/-!
# The flow of a `C^k` field is of class `C^k` (entry 79)

Notation: for `x ∈ Ω`, `Φ x` is the maximal solution of `x' = f x` in `Ω` with `Φ x 0 = x`, defined on `I x`. The
domain of the flow is `{(t, x) | x ∈ Ω, t ∈ I x}`, an open set.
-/

open Set Filter Topology Metric
open scoped ContDiff

namespace Undergrad.ODE

section Gronwall

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- If `D 0 = 0` and `‖D'‖ ≤ K ‖D‖ + ε` between `0` and `t`, then `‖D t‖ ≤ (ε / K) (e^{K |t|} - 1)`. -/
theorem gronwall_two_sided {D D' : ℝ → V} {K ε t : ℝ} (hK : 0 < K) (h0 : D 0 = 0)
    (hD : ∀ s ∈ uIcc 0 t, HasDerivAt D (D' s) s) (hb : ∀ s ∈ uIcc 0 t, ‖D' s‖ ≤ K * ‖D s‖ + ε) :
    ‖D t‖ ≤ ε / K * (Real.exp (K * |t|) - 1) := by
  have key : ∀ {D D' : ℝ → V} {t : ℝ}, 0 ≤ t → D 0 = 0 → (∀ s ∈ Icc 0 t, HasDerivAt D (D' s) s) →
      (∀ s ∈ Icc 0 t, ‖D' s‖ ≤ K * ‖D s‖ + ε) → ‖D t‖ ≤ ε / K * (Real.exp (K * t) - 1) := by
    intro D D' t ht h0 hD hb
    have h := norm_le_gronwallBound_of_norm_deriv_right_le (f := D) (f' := D') (δ := 0) (K := K) (ε := ε)
      (a := 0) (b := t) (fun s hs => (hD s hs).continuousAt.continuousWithinAt)
      (fun s hs => (hD s (Ico_subset_Icc_self hs)).hasDerivWithinAt) (by simp [h0])
      (fun s hs => hb s (Ico_subset_Icc_self hs)) t (right_mem_Icc.2 ht)
    rw [gronwallBound_of_K_ne_0 hK.ne'] at h
    simpa using h
  rcases le_total 0 t with ht | ht
  · rw [uIcc_of_le ht] at hD hb
    rw [abs_of_nonneg ht]
    exact key ht h0 hD hb
  · rw [uIcc_of_ge ht] at hD hb
    rw [abs_of_nonpos ht]
    have hm : ∀ s ∈ Icc 0 (-t), -s ∈ Icc t 0 := fun s hs => ⟨by linarith [hs.2], by linarith [hs.1]⟩
    have h := key (D := fun s => D (-s)) (D' := fun s => -D' (-s)) (t := -t) (by linarith) (by simpa)
      (fun s hs => by
        have := (hD (-s) (hm s hs)).scomp s (hasDerivAt_neg s)
        simpa [Function.comp_def] using this)
      (fun s hs => by simpa using hb (-s) (hm s hs))
    simpa using h

end Gronwall

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : E → E} {Ω : Set E}
  {I : E → Set ℝ} {Φ : E → ℝ → E}

/-- The domain of the flow. -/
def flowDomain (Ω : Set E) (I : E → Set ℝ) : Set (ℝ × E) := {p | p.2 ∈ Ω ∧ p.1 ∈ I p.2}

/-- The solution of the variational equation is jointly continuous in time and initial point. -/
theorem variational_continuousOn [FiniteDimensional ℝ E] (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω)
    (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) {W : E → ℝ → E →L[ℝ] E} (hW0 : ∀ x ∈ Ω, W x 0 = 1)
    (hW : ∀ x ∈ Ω, ∀ t ∈ I x, HasDerivAt (W x) ((fderiv ℝ f (Φ x t)).comp (W x t)) t) :
    ContinuousOn (fun p : ℝ × E => W p.2 p.1) (flowDomain Ω I) := by
  obtain ⟨hopen, hcont⟩ := flow_continuous (Field.of_contDiffOn hΩ hf) hΦ
  have hA : ContinuousOn (fun p : ℝ × E => fderiv ℝ f (Φ p.2 p.1)) (flowDomain Ω I) :=
    (hf.continuousOn_fderiv_of_isOpen hΩ le_rfl).comp hcont fun p hp => ((hΦ _ hp.1).1.graph _ hp.2).2
  rintro ⟨t₀, x₀⟩ ⟨hx₀, ht₀⟩
  refine ContinuousAt.continuousWithinAt ?_
  have h := (hΦ x₀ hx₀).1
  obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.1 h.isOpen t₀ ht₀
  -- a compact interval around `0` and `t₀`
  set a := min 0 (t₀ - r / 2)
  set b := max 0 (t₀ + r / 2)
  have hr2 : ∀ s, |s - t₀| ≤ r / 2 → s ∈ I x₀ := fun s hs => hball (by
    rw [mem_ball, Real.dist_eq]; linarith)
  have ha : a ∈ I x₀ := by
    rcases min_choice 0 (t₀ - r / 2) with e | e <;> simp only [a, e]
    · exact h.mem
    · exact hr2 _ (by rw [abs_le]; constructor <;> linarith)
  have hb : b ∈ I x₀ := by
    rcases max_choice 0 (t₀ + r / 2) with e | e <;> simp only [b, e]
    · exact h.mem
    · exact hr2 _ (by rw [abs_le]; constructor <;> linarith)
  have h0 : (0 : ℝ) ∈ Icc a b := ⟨min_le_left _ _, le_max_left _ _⟩
  have hab : Icc a b ⊆ I x₀ := h.conn.out ha hb
  have hcW : ContinuousOn (W x₀) (Icc a b) := fun s hs =>
    (hW x₀ hx₀ s (hab hs)).continuousAt.continuousWithinAt
  obtain ⟨C, hC⟩ := isCompact_Icc.exists_bound_of_continuousOn hcW
  have hcA : ContinuousOn (fun s => fderiv ℝ f (Φ x₀ s)) (Icc a b) :=
    hA.comp (f := fun s => (s, x₀)) (by fun_prop) fun s hs => ⟨hx₀, hab hs⟩
  obtain ⟨M, hM⟩ := isCompact_Icc.exists_bound_of_continuousOn hcA
  have hC0 : 0 ≤ C := (norm_nonneg _).trans (hC 0 h0)
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0 h0)
  set K := M + 1
  have hK : 0 < K := by positivity
  set R := max |a| |b|
  have hR : ∀ s ∈ Icc a b, |s| ≤ R := fun s hs => abs_le_max_abs_abs hs.1 hs.2
  set L := Real.exp (K * R)
  have hL : 0 < L := Real.exp_pos _
  rw [ContinuousAt, Metric.tendsto_nhds]
  intro ε hε
  -- size of the perturbation of the linear equation
  obtain ⟨η, hη, hη1, hη2⟩ : ∃ η > 0, η ≤ 1 ∧ η * C / K * L < ε / 2 := by
    have h1 : Tendsto (fun η : ℝ => η * C / K * L) (𝓝[>] 0) (𝓝 0) := by
      have : Continuous fun η : ℝ => η * C / K * L := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    obtain ⟨η, h2, h3, h4⟩ := ((h1.eventually (gt_mem_nhds (half_pos hε))).and
      ((eventually_mem_nhdsWithin (a := (0 : ℝ)) (s := Ioi 0)).and
        (nhdsWithin_le_nhds (ge_mem_nhds (zero_lt_one (α := ℝ)))))).exists
    exact ⟨η, h3, h4, h2⟩
  have htube : ∀ᶠ x in 𝓝 x₀, ∀ s ∈ Icc a b, (s, x) ∈ flowDomain Ω I ∧
      ‖fderiv ℝ f (Φ x s) - fderiv ℝ f (Φ x₀ s)‖ < η := by
    refine isCompact_Icc.eventually_forall_of_forall_eventually fun s hs => ?_
    have hp : (s, x₀) ∈ flowDomain Ω I := ⟨hx₀, hab hs⟩
    have hsw : Tendsto (Prod.swap : E × ℝ → ℝ × E) (𝓝 (x₀, s)) (𝓝 (s, x₀)) :=
      continuous_swap.tendsto _
    have h1 : ContinuousAt (fun p : ℝ × E => fderiv ℝ f (Φ p.2 p.1) - fderiv ℝ f (Φ x₀ p.1)) (s, x₀) := by
      have e := hA.continuousAt (hopen.mem_nhds hp)
      exact e.sub (ContinuousAt.comp (f := fun p : ℝ × E => (p.1, x₀)) (x := (s, x₀)) e (by fun_prop))
    have h2 := h1.norm.eventually (gt_mem_nhds (show ‖fderiv ℝ f (Φ x₀ s) - fderiv ℝ f (Φ x₀ s)‖ < η by
      simpa using hη))
    exact (hsw.eventually (hopen.mem_nhds hp)).and (hsw.eventually h2)
  have hclose : ∀ᶠ x in 𝓝 x₀, ∀ s ∈ Icc a b, ‖W x s - W x₀ s‖ < ε / 2 := by
    filter_upwards [htube] with x hx s hs
    have hxΩ : x ∈ Ω := (hx 0 h0).1.1
    have hsub : uIcc 0 s ⊆ Icc a b := uIcc_subset_Icc h0 hs
    have h1 := gronwall_two_sided (D := fun s => W x s - W x₀ s)
      (D' := fun s => (fderiv ℝ f (Φ x s)).comp (W x s) - (fderiv ℝ f (Φ x₀ s)).comp (W x₀ s))
      (K := K) (ε := η * C) (t := s) hK (by simp [hW0 x hxΩ, hW0 x₀ hx₀])
      (fun u hu => (hW x hxΩ u (hx u (hsub hu)).1.2).sub (hW x₀ hx₀ u (hab (hsub hu)))) fun u hu => by
        have hu' := hsub hu
        have e : (fderiv ℝ f (Φ x u)).comp (W x u) - (fderiv ℝ f (Φ x₀ u)).comp (W x₀ u) =
            (fderiv ℝ f (Φ x u)).comp (W x u - W x₀ u) +
              (fderiv ℝ f (Φ x u) - fderiv ℝ f (Φ x₀ u)).comp (W x₀ u) := by
          ext v; simp
        have e1 : ‖fderiv ℝ f (Φ x u)‖ ≤ K := by
          have := norm_le_norm_add_norm_sub (fderiv ℝ f (Φ x₀ u)) (fderiv ℝ f (Φ x u))
          have h3 := (hx u hu').2
          rw [norm_sub_rev] at h3
          linarith [hM u hu']
        rw [e]
        refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
        · exact (ContinuousLinearMap.opNorm_comp_le _ _).trans
            (mul_le_mul_of_nonneg_right e1 (norm_nonneg _))
        · exact (ContinuousLinearMap.opNorm_comp_le _ _).trans
            (mul_le_mul (hx u hu').2.le (hC u hu') (norm_nonneg _) hη.le)
    refine h1.trans_lt (lt_of_le_of_lt ?_ hη2)
    refine mul_le_mul_of_nonneg_left ?_ (by positivity)
    have : Real.exp (K * |s|) ≤ L := Real.exp_le_exp.2 (mul_le_mul_of_nonneg_left (hR s hs) hK.le)
    linarith
  have ht1 : ∀ᶠ t in 𝓝 t₀, t ∈ Icc a b :=
    Icc_mem_nhds ((min_le_right _ _).trans_lt (by linarith)) (lt_of_lt_of_le (by linarith) (le_max_right _ _))
  have ht2 : ∀ᶠ t in 𝓝 t₀, ‖W x₀ t - W x₀ t₀‖ < ε / 2 := by
    have := (hW x₀ hx₀ t₀ ht₀).continuousAt
    simpa [dist_eq_norm] using Metric.tendsto_nhds.1 this (ε / 2) (half_pos hε)
  filter_upwards [(ht1.and ht2).prod_nhds hclose] with p hp
  have h1 := hp.2 p.1 hp.1.1
  have h2 := hp.1.2
  rw [dist_eq_norm]
  calc ‖W p.2 p.1 - W x₀ t₀‖ ≤ ‖W p.2 p.1 - W x₀ p.1‖ + ‖W x₀ p.1 - W x₀ t₀‖ :=
        norm_sub_le_norm_sub_add_norm_sub _ _ _
    _ < ε := by linarith

/-- The differential of the flow in `(t, x)`. -/
theorem flow_hasFDerivAt_prod [FiniteDimensional ℝ E] (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω)
    (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) {W : E → ℝ → E →L[ℝ] E} (hW0 : ∀ x ∈ Ω, W x 0 = 1)
    (hW : ∀ x ∈ Ω, ∀ t ∈ I x, HasDerivAt (W x) ((fderiv ℝ f (Φ x t)).comp (W x t)) t)
    (hWd : ∀ x ∈ Ω, ∀ t ∈ I x, HasFDerivAt (fun y => Φ y t) (W x t) x) {p : ℝ × E}
    (hp : p ∈ flowDomain Ω I) : HasFDerivAt (fun p : ℝ × E => Φ p.2 p.1)
      ((ContinuousLinearMap.toSpanSingleton ℝ (f (Φ p.2 p.1))).coprod (W p.2 p.1)) p := by
  obtain ⟨hopen, hcont⟩ := flow_continuous (Field.of_contDiffOn hΩ hf) hΦ
  have hn : flowDomain Ω I ∈ 𝓝 p := hopen.mem_nhds hp
  have hfc : ContinuousOn (fun p : ℝ × E => f (Φ p.2 p.1)) (flowDomain Ω I) :=
    hf.continuousOn.comp hcont fun p hp => ((hΦ _ hp.1).1.graph _ hp.2).2
  exact (hasStrictFDerivAt_uncurry_coprod (u := p) (f := fun t x => Φ x t)
    (f₁ := fun t x => ContinuousLinearMap.toSpanSingleton ℝ (f (Φ x t))) (f₂ := fun t x => W x t)
    (by filter_upwards [hn] with q hq using ((hΦ _ hq.1).1.deriv _ hq.2).hasFDerivAt)
    (by filter_upwards [hn] with q hq using hWd _ hq.1 _ hq.2)
    (((ContinuousLinearMap.toSpanSingletonCLE (𝕜 := ℝ) (E := E)).continuous.comp_continuousOn hfc).continuousAt hn)
    ((variational_continuousOn hΩ hf hΦ hW0 hW).continuousAt hn)).hasFDerivAt

/-- The flow of the field `(x, L) ↦ (f x, f'(x) ∘ L)` is `(Φ x t, W x t ∘ L)`. -/
theorem variational_maximal (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) {W : E → ℝ → E →L[ℝ] E} (hW0 : ∀ x ∈ Ω, W x 0 = 1)
    (hW : ∀ x ∈ Ω, ∀ t ∈ I x, HasDerivAt (W x) ((fderiv ℝ f (Φ x t)).comp (W x t)) t)
    (hg : Field (fun _ (z : E × (E →L[ℝ] E)) => (f z.1, (fderiv ℝ f z.1).comp z.2))
      (univ ×ˢ (Ω ×ˢ univ))) (z : E × (E →L[ℝ] E)) (hz : z ∈ Ω ×ˢ univ) :
    AMax (fun z : E × (E →L[ℝ] E) => (f z.1, (fderiv ℝ f z.1).comp z.2)) (Ω ×ˢ univ) 0 z (I z.1)
      (fun t => (Φ z.1 t, (W z.1 t).comp z.2)) := by
  have h := hΦ z.1 hz.1
  have hS : Sol (fun _ (z : E × (E →L[ℝ] E)) => (f z.1, (fderiv ℝ f z.1).comp z.2))
      (univ ×ˢ (Ω ×ˢ univ)) 0 z (I z.1) (fun t => (Φ z.1 t, (W z.1 t).comp z.2)) := by
    refine ⟨h.1.isOpen, h.1.conn, h.1.mem, ?_, fun t ht => ⟨mem_univ _, (h.1.graph t ht).2, mem_univ _⟩,
      fun t ht => ?_⟩
    · refine Prod.ext h.1.init ?_
      simp only [hW0 z.1 hz.1]
      ext v; rfl
    · have h1 := ((ContinuousLinearMap.compL ℝ E E E).flip z.2).hasFDerivAt.comp_hasDerivAt t
        (hW z.1 hz.1 t ht)
      exact (h.1.deriv t ht).prodMk h1
  refine ⟨hS, fun J' γ' h' => ?_⟩
  have h1 : Sol (fun _ => f) (univ ×ˢ Ω) 0 z.1 J' (fun t => (γ' t).1) :=
    ⟨h'.isOpen, h'.conn, h'.mem, by rw [h'.init], fun t ht => ⟨mem_univ _, (h'.graph t ht).2.1⟩,
      fun t ht => (h'.deriv t ht).fst⟩
  have hsub := (h.2 _ _ h1).1
  exact ⟨hsub, fun t ht => h'.eqOn hg hS ⟨ht, hsub ht⟩⟩

theorem coprod_contDiffOn {X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X] {n : ℕ∞ω} {s : Set X}
    {a : X → E} {W : X → E →L[ℝ] E} (ha : ContDiffOn ℝ n a s) (hW : ContDiffOn ℝ n W s) :
    ContDiffOn ℝ n (fun p => (ContinuousLinearMap.toSpanSingleton ℝ (a p)).coprod (W p)) s := by
  have h1 : ContDiffOn ℝ n (fun p => ContinuousLinearMap.toSpanSingleton ℝ (a p)) s :=
    (ContinuousLinearMap.toSpanSingletonCLE (𝕜 := ℝ) (E := E)).contDiff.comp_contDiffOn ha
  have e : (fun p => (ContinuousLinearMap.toSpanSingleton ℝ (a p)).coprod (W p)) = fun p =>
      (ContinuousLinearMap.toSpanSingleton ℝ (a p)).comp (ContinuousLinearMap.fst ℝ ℝ E) +
        (W p).comp (ContinuousLinearMap.snd ℝ ℝ E) := by
    funext p; ext <;> simp
  rw [e]
  exact (h1.clm_comp contDiffOn_const).add (hW.clm_comp contDiffOn_const)

theorem flow_contDiffOn_nat (n : ℕ) : ∀ {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] {f : E → E} {Ω : Set E} {I : E → Set ℝ} {Φ : E → ℝ → E}, IsOpen Ω →
    ContDiffOn ℝ (n + 1) f Ω → (∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) →
    ContDiffOn ℝ (n + 1) (fun p : ℝ × E => Φ p.2 p.1) (flowDomain Ω I) := by
  induction n with
  | zero =>
    intro E _ _ _ f Ω I Φ hΩ hf hΦ
    have hf1 : ContDiffOn ℝ 1 f Ω := by simpa using hf
    obtain ⟨hopen, hcont⟩ := flow_continuous (Field.of_contDiffOn hΩ hf1) hΦ
    choose! W hW0 hW hWd using fun x (hx : x ∈ Ω) => flow_hasFDerivAt hΩ hf1 hΦ hx
    rw [contDiffOn_succ_iff_hasFDerivWithinAt_of_uniqueDiffOn hopen.uniqueDiffOn]
    refine ⟨fun h => by simp at h, _, ?_, fun p hp =>
      (flow_hasFDerivAt_prod hΩ hf1 hΦ hW0 hW hWd hp).hasFDerivWithinAt⟩
    rw [Nat.cast_zero, contDiffOn_zero]
    have hfc : ContinuousOn (fun p : ℝ × E => f (Φ p.2 p.1)) (flowDomain Ω I) :=
      hf.continuousOn.comp hcont fun p hp => ((hΦ _ hp.1).1.graph _ hp.2).2
    exact contDiffOn_zero.1 (coprod_contDiffOn (contDiffOn_zero.2 hfc)
      (contDiffOn_zero.2 (variational_continuousOn hΩ hf1 hΦ hW0 hW)))
  | succ n ih =>
    intro E _ _ _ f Ω I Φ hΩ hf hΦ
    have hf1 : ContDiffOn ℝ 1 f Ω := hf.of_le (by norm_num)
    have hopen := (flow_continuous (Field.of_contDiffOn hΩ hf1) hΦ).1
    choose! W hW0 hW hWd using fun x (hx : x ∈ Ω) => flow_hasFDerivAt hΩ hf1 hΦ hx
    have hfd : ContDiffOn ℝ (n + 1) (fderiv ℝ f) Ω := hf.fderiv_of_isOpen hΩ (by push_cast; exact le_rfl)
    have hf' : ContDiffOn ℝ (n + 1) f Ω := hf.of_le (by push_cast; exact le_self_add)
    have hg : ContDiffOn ℝ (n + 1) (fun z : E × (E →L[ℝ] E) => (f z.1, (fderiv ℝ f z.1).comp z.2))
        (Ω ×ˢ univ) :=
      (hf'.comp contDiffOn_fst fun z (hz : z ∈ Ω ×ˢ univ) => hz.1).prodMk
        ((hfd.comp contDiffOn_fst fun z (hz : z ∈ Ω ×ˢ univ) => hz.1).clm_comp contDiffOn_snd)
    have hgF := Field.of_contDiffOn (hΩ.prod isOpen_univ) (hg.of_le le_add_self)
    have h1 := ih (hΩ.prod isOpen_univ) hg (variational_maximal hΦ hW0 hW hgF)
    have h2 : ContDiffOn ℝ (n + 1) (fun p : ℝ × E => (Φ p.2 p.1, W p.2 p.1)) (flowDomain Ω I) := by
      have h3 := h1.comp (s := flowDomain Ω I)
        (g := fun p : ℝ × (E × (E →L[ℝ] E)) => (Φ p.2.1 p.1, (W p.2.1 p.1).comp p.2.2))
        (f := fun p : ℝ × E => (p.1, (p.2, (1 : E →L[ℝ] E))))
        ((contDiff_fst.prodMk (contDiff_snd.prodMk contDiff_const)).contDiffOn)
        fun p hp => ⟨⟨hp.1, mem_univ _⟩, hp.2⟩
      refine h3.congr fun p _ => ?_
      refine Prod.ext rfl ?_
      ext v; rfl
    have hΦn : ContDiffOn ℝ (n + 1) (fun p : ℝ × E => Φ p.2 p.1) (flowDomain Ω I) :=
      contDiff_fst.comp_contDiffOn h2
    have hWn : ContDiffOn ℝ (n + 1) (fun p : ℝ × E => W p.2 p.1) (flowDomain Ω I) :=
      contDiff_snd.comp_contDiffOn h2
    have hfn : ContDiffOn ℝ (n + 1) (fun p : ℝ × E => f (Φ p.2 p.1)) (flowDomain Ω I) :=
      hf'.comp hΦn fun p hp => ((hΦ _ hp.1).1.graph _ hp.2).2
    rw [contDiffOn_succ_iff_hasFDerivWithinAt_of_uniqueDiffOn hopen.uniqueDiffOn]
    refine ⟨fun h => by simp at h, _, ?_, fun p hp =>
      (flow_hasFDerivAt_prod hΩ hf1 hΦ hW0 hW hWd hp).hasFDerivWithinAt⟩
    push_cast
    exact coprod_contDiffOn hfn hWn

/-- Entry 79. **The flow of a `C^k` field is `C^k`** jointly in the time and the initial point, on its open domain
`{(t, x) | x ∈ Ω, t ∈ I x}`, for `1 ≤ k ≤ ∞`. Here `Φ x`, defined on `I x`, is the maximal solution with initial value
`x` at time `0`. -/
theorem flow_contDiffOn [FiniteDimensional ℝ E] {k : ℕ∞} (hk : 1 ≤ k) (hΩ : IsOpen Ω)
    (hf : ContDiffOn ℝ k f Ω) (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) :
    IsOpen (flowDomain Ω I) ∧ ContDiffOn ℝ k (fun p : ℝ × E => Φ p.2 p.1) (flowDomain Ω I) := by
  refine ⟨(flow_continuous (Field.of_contDiffOn hΩ (hf.of_le (by exact_mod_cast hk))) hΦ).1, ?_⟩
  rw [contDiffOn_iff_forall_nat_le]
  intro m hm
  rcases m with _ | m
  · have h1 := flow_contDiffOn_nat 0 hΩ (hf.of_le (by simpa using (by exact_mod_cast hk))) hΦ
    exact h1.of_le (by simp)
  · exact_mod_cast flow_contDiffOn_nat m hΩ (hf.of_le (by exact_mod_cast hm)) hΦ

/-- Entry 79. For fixed `t`, the map `x ↦ Φ x t` is of class `C^k` on the open set of the points `x` whose solution
is defined at time `t`. -/
theorem flow_contDiffOn_initial [FiniteDimensional ℝ E] {k : ℕ∞} (hk : 1 ≤ k) (hΩ : IsOpen Ω)
    (hf : ContDiffOn ℝ k f Ω) (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) (t : ℝ) :
    IsOpen {x | x ∈ Ω ∧ t ∈ I x} ∧ ContDiffOn ℝ k (fun x => Φ x t) {x | x ∈ Ω ∧ t ∈ I x} := by
  obtain ⟨h1, h2⟩ := flow_contDiffOn hk hΩ hf hΦ
  exact ⟨h1.preimage (f := fun x : E => (t, x)) (by fun_prop),
    h2.comp (f := fun x : E => (t, x)) (contDiff_const.prodMk contDiff_id).contDiffOn fun x hx => hx⟩

end Undergrad.ODE
