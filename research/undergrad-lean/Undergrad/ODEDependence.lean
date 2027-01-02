import Undergrad.ODEAutonomous

/-! # Dependence of the solution on the initial value (entries 77 and 79)

In finite dimension, for a field that is continuous and locally Lipschitz in space, the maximal solution through a nearby
initial value exists at least on any given compact interval of the reference solution, and depends
on the initial value in a Lipschitz way, uniformly on this interval. In particular the domain of the
flow is open and the flow is continuous. -/

namespace Undergrad.ODE

open Set Filter Topology Metric

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {v : ℝ → E → E} {D : Set (ℝ × E)} {t₀ : ℝ} {x₀ : E} {J J' : Set ℝ} {γ γ' : ℝ → E}

/-- Along a compact piece of a solution there is a tube of constant radius inside `D` on which the
field is Lipschitz with a single constant. -/
theorem exists_tube (hv : Field v D) (h : Sol v D t₀ x₀ J γ) {C : Set ℝ} (hC : IsCompact C)
    (hCJ : C ⊆ J) : ∃ ε > 0, ∃ K : NNReal, ∀ t ∈ C, LipschitzOnWith K (v t) (ball (γ t) ε) ∧
      ∀ y ∈ ball (γ t) ε, (t, y) ∈ D := by
  refine hC.induction_on (p := fun C => ∃ ε > 0, ∃ K : NNReal, ∀ t ∈ C,
    LipschitzOnWith K (v t) (ball (γ t) ε) ∧ ∀ y ∈ ball (γ t) ε, (t, y) ∈ D)
    ⟨1, one_pos, 0, by simp⟩ (fun s t hst ⟨ε, hε, K, hK⟩ => ⟨ε, hε, K, fun u hu => hK u (hst hu)⟩)
    ?_ ?_
  · rintro s t ⟨ε₁, h₁, K₁, hK₁⟩ ⟨ε₂, h₂, K₂, hK₂⟩
    refine ⟨min ε₁ ε₂, lt_min h₁ h₂, max K₁ K₂, fun u hu => ?_⟩
    rcases hu with hu | hu
    · have hs : ball (γ u) (min ε₁ ε₂) ⊆ ball (γ u) ε₁ := ball_subset_ball (min_le_left _ _)
      exact ⟨((hK₁ u hu).1.mono hs).weaken (le_max_left _ _), fun y hy => (hK₁ u hu).2 y (hs hy)⟩
    · have hs : ball (γ u) (min ε₁ ε₂) ⊆ ball (γ u) ε₂ := ball_subset_ball (min_le_right _ _)
      exact ⟨((hK₂ u hu).1.mono hs).weaken (le_max_right _ _), fun y hy => (hK₂ u hu).2 y (hs hy)⟩
  · intro s hs
    have hp := h.graph s (hCJ hs)
    obtain ⟨ε₁, h₁, K, hK⟩ := hv.lip _ hp
    obtain ⟨ε₂, h₂, hD⟩ := Metric.isOpen_iff.1 hv.isOpen _ hp
    set ε := min ε₁ ε₂ with hεd
    have hε : 0 < ε := lt_min h₁ h₂
    have hc := (h.continuousAt (hCJ hs)).eventually (ball_mem_nhds (γ s) (half_pos hε))
    refine ⟨{t | γ t ∈ ball (γ s) (ε / 2)} ∩ ball s ε,
      mem_nhdsWithin_of_mem_nhds (inter_mem hc (ball_mem_nhds s hε)),
      ε / 2, half_pos hε, K, fun t ht => ?_⟩
    have hsub : ball (γ t) (ε / 2) ⊆ ball (γ s) ε := fun y hy => by
      have h3 := mem_ball.1 hy
      have h4 : dist (γ t) (γ s) < ε / 2 := ht.1
      exact mem_ball.2 ((dist_triangle _ _ _).trans_lt (by linarith))
    refine ⟨(hK t (ball_subset_ball (min_le_left _ _) ht.2)).mono
      (hsub.trans (ball_subset_ball (min_le_left _ _))), fun y hy => hD ?_⟩
    rw [mem_ball, Prod.dist_eq, max_lt_iff]
    exact ⟨(mem_ball.1 ht.2).trans_le (min_le_right _ _),
      (mem_ball.1 (hsub hy)).trans_le (min_le_right _ _)⟩

/-- As long as both solutions exist, the nearby one stays in the tube, with Gronwall's bound. -/
theorem tube_bound (h : Sol v D t₀ x₀ J γ) {x : E} (h' : Sol v D t₀ x J' γ') {b ε : ℝ} {K : NNReal}
    (hJ : Icc t₀ b ⊆ J) (hJ' : Icc t₀ b ⊆ J')
    (hK : ∀ t ∈ Icc t₀ b, LipschitzOnWith K (v t) (ball (γ t) ε))
    (hx : dist x x₀ * Real.exp (K * (b - t₀)) < ε) :
    ∀ t ∈ Icc t₀ b, dist (γ' t) (γ t) ≤ dist x x₀ * Real.exp (K * (t - t₀)) := by
  have hcγ : ContinuousOn γ (Icc t₀ b) := fun t ht => (h.continuousAt (hJ ht)).continuousWithinAt
  have hcγ' : ContinuousOn γ' (Icc t₀ b) :=
    fun t ht => (h'.continuousAt (hJ' ht)).continuousWithinAt
  have hsmall : ∀ t ≤ b, dist x x₀ * Real.exp (K * (t - t₀)) < ε := fun t ht =>
    (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (mul_le_mul_of_nonneg_left (by linarith)
      K.coe_nonneg)) dist_nonneg).trans_lt hx
  intro t ht
  have hab : t₀ ≤ b := ht.1.trans ht.2
  refine IsClosed.Icc_subset_of_forall_mem_nhdsWithin
    (s := {t | dist (γ' t) (γ t) ≤ dist x x₀ * Real.exp (K * (t - t₀))}) ?_ ?_ ?_ ht
  · rw [inter_comm]
    exact (isClosed_Icc.isClosed_le (f := fun t => dist (γ' t) (γ t))
      (g := fun t => dist x x₀ * Real.exp (K * (t - t₀)))
      (continuous_dist.comp_continuousOn (hcγ'.prodMk hcγ)) (by fun_prop))
  · simp [h.init, h'.init]
  · rintro s ⟨hs, hsb⟩
    have hsI : s ∈ Icc t₀ b := Ico_subset_Icc_self hsb
    have h1 : dist (γ' s) (γ s) < ε := lt_of_le_of_lt hs (hsmall s hsb.2.le)
    have h2 : ∀ᶠ t in 𝓝 s, dist (γ' t) (γ t) < ε :=
      ((h'.continuousAt (hJ' hsI)).dist (h.continuousAt (hJ hsI))).eventually (gt_mem_nhds h1)
    obtain ⟨θ, hθ, hθ'⟩ := Metric.eventually_nhds_iff_ball.1 h2
    filter_upwards [Ioo_mem_nhdsGT (show s < min (s + θ) b from lt_min (by linarith) hsb.2)]
      with t ht
    have ht1 : t < s + θ := ht.2.trans_le (min_le_left _ _)
    have ht2 : t < b := ht.2.trans_le (min_le_right _ _)
    have hsub : Icc s t ⊆ Icc t₀ b := Icc_subset_Icc hsI.1 ht2.le
    have hin : ∀ r ∈ Ico s t, dist (γ' r) (γ r) < ε := fun r hr => hθ' r (by
      rw [mem_ball, Real.dist_eq, abs_of_nonneg (by linarith [hr.1])]; linarith [hr.2])
    have hε : 0 < ε := dist_nonneg.trans_lt h1
    have h3 := dist_le_of_trajectories_ODE_of_mem (v := v) (s := fun r => ball (γ r) ε) (K := K)
      (f := γ') (g := γ) (a := s) (b := t) (δ := dist (γ' s) (γ s))
      (fun r hr => hK r (hsub (Ico_subset_Icc_self hr))) (hcγ'.mono hsub)
      (fun r hr => (h'.deriv r (hJ' (hsub (Ico_subset_Icc_self hr)))).hasDerivWithinAt)
      (fun r hr => mem_ball.2 (hin r hr)) (hcγ.mono hsub)
      (fun r hr => (h.deriv r (hJ (hsub (Ico_subset_Icc_self hr)))).hasDerivWithinAt)
      (fun r _ => mem_ball_self hε) le_rfl t ⟨ht.1.le, le_rfl⟩
    refine h3.trans ((mul_le_mul_of_nonneg_right hs (Real.exp_pos _).le).trans_eq ?_)
    rw [mul_assoc, ← Real.exp_add]; congr 2; ring

/-- **Continuous dependence, to the right of the initial time.** -/
theorem dependence_right [FiniteDimensional ℝ E] (hv : Field v D) (h : Maximal v D t₀ x₀ J γ)
    {b : ℝ} (hb : b ∈ J) : ∃ δ > 0, ∃ L : ℝ, ∀ x J' γ', dist x x₀ < δ → Maximal v D t₀ x J' γ' →
      Icc t₀ b ⊆ J' ∧ ∀ t ∈ Icc t₀ b, dist (γ' t) (γ t) ≤ L * dist x x₀ := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  have hJ : Icc t₀ b ⊆ J := h.1.conn.out h.1.mem hb
  obtain ⟨ε, hε, K, hK⟩ := exists_tube hv h.1 isCompact_Icc hJ
  set M := Real.exp (K * (b - t₀)) with hM
  have hM0 : 0 < M := Real.exp_pos _
  refine ⟨ε / 2 / M, by positivity, M, fun x J' γ' hx h' => ?_⟩
  have hx' : dist x x₀ * M < ε / 2 := (lt_div_iff₀ hM0).1 hx
  have key : ∀ c ∈ J', c ≤ b → ∀ t ∈ Icc t₀ c, dist (γ' t) (γ t) ≤ dist x x₀ * M := by
    intro c hc hcb t ht
    have h1 : Icc t₀ c ⊆ Icc t₀ b := Icc_subset_Icc_right hcb
    have h2 : dist x x₀ * Real.exp (K * (c - t₀)) < ε := by
      refine (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (mul_le_mul_of_nonneg_left
        (by linarith) K.coe_nonneg)) dist_nonneg).trans_lt (hx'.trans (by linarith))
    refine (tube_bound h.1 h'.1 (h1.trans hJ) (h'.1.conn.out h'.1.mem hc)
      (fun t ht => (hK t (h1 ht)).1) h2 t ht).trans ?_
    exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 (mul_le_mul_of_nonneg_left
      (by linarith [ht.2]) K.coe_nonneg)) dist_nonneg
  have hbJ' : Icc t₀ b ⊆ J' := by
    by_contra hcon
    obtain ⟨c, hc, hcJ⟩ := not_subset.1 hcon
    have hlt : ∀ t ∈ J', t < c := fun t ht => by
      by_contra hle
      exact hcJ (h'.1.conn.out h'.1.mem ht ⟨hc.1, not_lt.1 hle⟩)
    have hcγ : ContinuousOn γ (Icc t₀ b) :=
      fun t ht => (h.1.continuousAt (hJ ht)).continuousWithinAt
    let C : Set (ℝ × E) := (fun p : ℝ × E => (p.1, γ p.1 + p.2)) '' (Icc t₀ b ×ˢ closedBall 0 (ε / 2))
    have hC : IsCompact C := (isCompact_Icc.prod (isCompact_closedBall _ _)).image_of_continuousOn
      (continuousOn_fst.prodMk ((hcγ.comp continuousOn_fst fun (p : ℝ × E) (hp : p ∈ Icc t₀ b ×ˢ closedBall 0 (ε / 2)) => hp.1).add continuousOn_snd))
    have hCD : C ⊆ D := by
      rintro _ ⟨⟨t, y⟩, ⟨ht, hy⟩, rfl⟩
      refine (hK t ht).2 _ ?_
      rw [mem_ball, dist_eq_norm, add_sub_cancel_left]
      have := mem_closedBall_zero_iff.1 hy
      change ‖y‖ < ε; linarith
    obtain ⟨d, hd, hout⟩ := exit_compact_right hv h' ⟨c, fun t ht => (hlt t ht).le⟩ hC hCD
    -- a time of `J'` after both `d` and `t₀`
    obtain ⟨e, he, hde⟩ : ∃ e ∈ J', max d t₀ < e := by
      have hm : max d t₀ ∈ J' := by rcases max_choice d t₀ with h | h <;> rw [h]; exacts [hd, h'.1.mem]
      obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.1 h'.1.isOpen _ hm
      exact ⟨max d t₀ + r / 2, hball (by
        rw [mem_ball, Real.dist_eq, add_sub_cancel_left, abs_of_pos (half_pos hr)]; linarith),
        by linarith⟩
    have he0 : t₀ ≤ e := (le_max_right _ _).trans hde.le
    have heb : e ≤ b := (hlt e he).le.trans hc.2
    refine hout e he ((le_max_left _ _).trans_lt hde) ⟨(e, γ' e - γ e), ⟨⟨he0, heb⟩, ?_⟩, ?_⟩
    · rw [mem_closedBall_zero_iff, ← dist_eq_norm]
      exact (key e he heb e ⟨he0, le_rfl⟩).trans hx'.le
    · simp
  exact ⟨hbJ', fun t ht => by
    rw [mul_comm]; exact key b (hbJ' ⟨ht.1.trans ht.2, le_rfl⟩) le_rfl t ht⟩

/-! ### Time reversal -/

/-- The reversed field. -/
def rev (v : ℝ → E → E) : ℝ → E → E := fun t x => -v (-t) x

theorem Field.rev (hv : Field v D) :
    Field (rev v) ((fun p : ℝ × E => (-p.1, p.2)) ⁻¹' D) where
  isOpen := hv.isOpen.preimage (by fun_prop)
  cont := (hv.cont.comp (f := fun p : ℝ × E => (-p.1, p.2)) (by fun_prop) fun _ hp => hp).neg
  lip := fun p hp => by
    obtain ⟨ε, hε, K, hK⟩ := hv.lip _ hp
    refine ⟨ε, hε, K, fun t ht => (hK (-t) ?_).neg⟩
    rw [mem_ball, dist_neg_neg]; exact ht

theorem Sol.rev (h : Sol v D t₀ x₀ J γ) :
    Sol (rev v) ((fun p : ℝ × E => (-p.1, p.2)) ⁻¹' D) (-t₀) x₀ (Neg.neg ⁻¹' J) (fun t => γ (-t)) where
  isOpen := h.isOpen.preimage continuous_neg
  conn := ⟨fun a ha b hb t ht => h.conn.out hb ha ⟨neg_le_neg ht.2, neg_le_neg ht.1⟩⟩
  mem := by simpa using h.mem
  init := by simpa using h.init
  graph := fun t ht => h.graph (-t) ht
  deriv := fun t ht => by
    simpa [ODE.rev, Function.comp_def] using (h.deriv (-t) ht).scomp t (hasDerivAt_neg t)

theorem rev_rev (v : ℝ → E → E) : rev (rev v) = v := by funext t x; simp [rev]

theorem Maximal.rev (h : Maximal v D t₀ x₀ J γ) : Maximal (rev v)
    ((fun p : ℝ × E => (-p.1, p.2)) ⁻¹' D) (-t₀) x₀ (Neg.neg ⁻¹' J) (fun t => γ (-t)) := by
  refine ⟨h.1.rev, fun J' γ' h' => ?_⟩
  have h1 := h'.rev
  rw [rev_rev, neg_neg, ← preimage_comp] at h1
  have hD : ((fun p : ℝ × E => (-p.1, p.2)) ∘ fun p : ℝ × E => (-p.1, p.2)) ⁻¹' D = D := by
    ext p; simp
  rw [hD] at h1
  obtain ⟨h2, h3⟩ := h.2 _ _ h1
  refine ⟨fun t ht => h2 (by simpa using ht), fun t ht => ?_⟩
  simpa using h3 (show -t ∈ Neg.neg ⁻¹' J' by simpa using ht)

/-- Entries 77 and 79, **dependence on the initial value**: let `γ` be the maximal solution of
`x' = v(t, x)`, `x(t₀) = x₀`, on `J`, and let `[a, b] ⊆ J` contain `t₀`. The maximal solutions through
all initial values `x` near `x₀` are defined on `[a, b]` (they exist by `exists_maximal`), and there `|γₓ(t) - γ(t)| ≤ L |x - x₀|`. -/
theorem continuous_dependence [FiniteDimensional ℝ E] (hv : Field v D) (h : Maximal v D t₀ x₀ J γ)
    {a b : ℝ} (ha : a ∈ J) (hb : b ∈ J) :
    ∃ δ > 0, ∃ L : ℝ, ∀ x J' γ', dist x x₀ < δ → Maximal v D t₀ x J' γ' →
      Icc a b ⊆ J' ∧ ∀ t ∈ Icc a b, dist (γ' t) (γ t) ≤ L * dist x x₀ := by
  obtain ⟨δ₁, h₁, L₁, H₁⟩ := dependence_right hv h hb
  obtain ⟨δ₂, h₂, L₂, H₂⟩ := dependence_right hv.rev h.rev (b := -a) (by simpa using ha)
  refine ⟨min δ₁ δ₂, lt_min h₁ h₂, max L₁ L₂, fun x J' γ' hx h' => ?_⟩
  obtain ⟨A₁, B₁⟩ := H₁ x J' γ' (hx.trans_le (min_le_left _ _)) h'
  obtain ⟨A₂, B₂⟩ := H₂ x _ _ (hx.trans_le (min_le_right _ _)) h'.rev
  have key : ∀ t ∈ Icc a b, t ∈ J' ∧ dist (γ' t) (γ t) ≤ max L₁ L₂ * dist x x₀ := fun t ht => by
    rcases le_total t₀ t with h3 | h3
    · exact ⟨A₁ ⟨h3, ht.2⟩, (B₁ t ⟨h3, ht.2⟩).trans
        (mul_le_mul_of_nonneg_right (le_max_left _ _) dist_nonneg)⟩
    · have h4 : -t ∈ Icc (-t₀) (-a) := ⟨neg_le_neg h3, neg_le_neg ht.1⟩
      have h5 := A₂ h4
      have h6 := B₂ _ h4
      simp only [mem_preimage, neg_neg] at h5 h6
      exact ⟨h5, h6.trans (mul_le_mul_of_nonneg_right (le_max_right _ _) dist_nonneg)⟩
  exact ⟨fun t ht => (key t ht).1, fun t ht => (key t ht).2⟩

/-- Entry 79, **the flow is continuous on an open domain**: let `Φ x` be, for each `x ∈ Ω`, the
maximal solution of `y' = f y`, `y(0) = x`, with interval `I x`. Then `{(t, x) | x ∈ Ω, t ∈ I x}` is
open and `(t, x) ↦ Φ x t` is continuous on it. -/
theorem flow_continuous [FiniteDimensional ℝ E] {f : E → E} {Ω : Set E}
    (hf : Field (fun _ => f) (univ ×ˢ Ω)) {I : E → Set ℝ} {Φ : E → ℝ → E}
    (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) :
    IsOpen {p : ℝ × E | p.2 ∈ Ω ∧ p.1 ∈ I p.2} ∧
      ContinuousOn (fun p : ℝ × E => Φ p.2 p.1) {p : ℝ × E | p.2 ∈ Ω ∧ p.1 ∈ I p.2} := by
  have hΩ : IsOpen Ω := by
    have : Ω = (fun x : E => ((0 : ℝ), x)) ⁻¹' (univ ×ˢ Ω) := by ext; simp
    rw [this]; exact hf.isOpen.preimage (by fun_prop)
  have key : ∀ p : ℝ × E, p.2 ∈ Ω → p.1 ∈ I p.2 → ∃ r > 0, ∃ L : ℝ, ∀ q : ℝ × E, dist q p < r →
      (q.2 ∈ Ω ∧ q.1 ∈ I q.2) ∧ q.1 ∈ I p.2 ∧ dist (Φ q.2 q.1) (Φ p.2 q.1) ≤ L * dist q.2 p.2 := by
    rintro ⟨t, x⟩ hx ht
    obtain ⟨r, hr, hI⟩ := Metric.isOpen_iff.1 (hΦ x hx).1.isOpen t ht
    obtain ⟨r', hr', hΩ'⟩ := Metric.isOpen_iff.1 hΩ x hx
    have hmem : ∀ s, |s - t| ≤ r / 2 → s ∈ I x := fun s hs => hI (by
      rw [mem_ball, Real.dist_eq]; linarith)
    obtain ⟨δ, hδ, L, H⟩ := continuous_dependence hf (hΦ x hx) (a := t - r / 2) (b := t + r / 2)
      (hmem _ (by rw [sub_sub_cancel_left, abs_neg, abs_of_pos (half_pos hr)]))
      (hmem _ (by rw [add_sub_cancel_left, abs_of_pos (half_pos hr)]))
    refine ⟨min (min δ r') (r / 2), by positivity, L, fun q hq => ?_⟩
    rw [Prod.dist_eq, max_lt_iff, lt_min_iff, lt_min_iff, lt_min_iff, lt_min_iff] at hq
    have h1 : |q.1 - t| < r / 2 := hq.1.2
    have h2 : q.2 ∈ Ω := hΩ' hq.2.1.2
    obtain ⟨h3, h4⟩ := H q.2 _ _ hq.2.1.1 (hΦ _ h2)
    have h5 : q.1 ∈ Icc (t - r / 2) (t + r / 2) := by
      rw [abs_lt] at h1; exact ⟨by linarith [h1.1], by linarith [h1.2]⟩
    exact ⟨⟨h2, h3 h5⟩, hmem _ h1.le, h4 _ h5⟩
  constructor
  · rw [Metric.isOpen_iff]
    rintro p ⟨hp, hp'⟩
    obtain ⟨r, hr, L, H⟩ := key p hp hp'
    exact ⟨r, hr, fun q hq => (H q hq).1⟩
  · rintro p ⟨hp, hp'⟩
    obtain ⟨r, hr, L, H⟩ := key p hp hp'
    refine ContinuousAt.continuousWithinAt ?_
    have h1 : Tendsto (fun q : ℝ × E => L * dist q.2 p.2 + dist (Φ p.2 q.1) (Φ p.2 p.1)) (𝓝 p)
        (𝓝 0) := by
      have h2 : ContinuousAt (fun q : ℝ × E => Φ p.2 q.1) p :=
        ((hΦ _ hp).1.continuousAt hp').comp continuousAt_fst
      have h3 : ContinuousAt (fun q : ℝ × E => L * dist q.2 p.2 + dist (Φ p.2 q.1) (Φ p.2 p.1)) p :=
        (continuousAt_const.mul (continuousAt_snd.dist continuousAt_const)).add
          (h2.dist continuousAt_const)
      simpa [ContinuousAt] using h3
    refine tendsto_iff_dist_tendsto_zero.2 (squeeze_zero' (.of_forall fun _ => dist_nonneg) ?_ h1)
    filter_upwards [ball_mem_nhds p hr] with q hq
    exact (dist_triangle _ (Φ p.2 q.1) _).trans (add_le_add_left (H q hq).2.2 _)

end Undergrad.ODE
