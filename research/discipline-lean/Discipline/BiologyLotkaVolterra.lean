import Discipline.FlowTools

/-! # The Lotka-Volterra predator-prey system (31) -/

namespace Discipline.LotkaVolterra

open Set Filter Topology Discipline.Flow Undergrad.ODE

/-- The vector field `x' = x (a - b y)`, `y' = y (-c + d x)` (prey `x`, predator `y`). -/
def field (a b c d : ℝ) (p : ℝ × ℝ) : ℝ × ℝ := (p.1 * (a - b * p.2), p.2 * (-c + d * p.1))

/-- The conserved quantity `d x - c log x + b y - a log y`. -/
noncomputable def energy (a b c d : ℝ) (p : ℝ × ℝ) : ℝ :=
  (d * p.1 - c * Real.log p.1) + (b * p.2 - a * Real.log p.2)

theorem field_contDiff (a b c d : ℝ) : ContDiff ℝ 1 (field a b c d) := by
  unfold field; fun_prop

/-! ### The one-variable function `d x - c log x` -/

theorem potential_hasDerivAt {c d x : ℝ} (hx : 0 < x) :
    HasDerivAt (fun x => d * x - c * Real.log x) (d - c / x) x := by
  have := ((hasDerivAt_id x).const_mul d).sub ((Real.hasDerivAt_log hx.ne').const_mul c)
  exact this.congr_deriv (by rw [mul_one, div_eq_mul_inv])

theorem potential_strictMono {c d : ℝ} (hc : 0 < c) (hd : 0 < d) :
    StrictMonoOn (fun x => d * x - c * Real.log x) (Ici (c / d)) := by
  have h0 : 0 < c / d := div_pos hc hd
  refine strictMonoOn_of_deriv_pos (convex_Ici _) (fun x hx =>
    (potential_hasDerivAt (h0.trans_le hx)).continuousAt.continuousWithinAt) fun x hx => ?_
  rw [interior_Ici] at hx
  have hx0 : 0 < x := h0.trans hx
  rw [(potential_hasDerivAt hx0).deriv, sub_pos, div_lt_iff₀ hx0]
  have : c / d < x := hx
  rwa [div_lt_iff₀' hd] at this

theorem potential_strictAnti {c d : ℝ} (hc : 0 < c) (hd : 0 < d) :
    StrictAntiOn (fun x => d * x - c * Real.log x) (Ioc 0 (c / d)) := by
  refine strictAntiOn_of_deriv_neg (convex_Ioc _ _) (fun x hx =>
    (potential_hasDerivAt hx.1).continuousAt.continuousWithinAt) fun x hx => ?_
  rw [interior_Ioc] at hx
  rw [(potential_hasDerivAt hx.1).deriv, sub_neg, lt_div_iff₀ hx.1]
  have := hx.2
  rwa [lt_div_iff₀' hd] at this

theorem potential_min {c d x : ℝ} (hc : 0 < c) (hd : 0 < d) (hx : 0 < x) (hne : x ≠ c / d) :
    d * (c / d) - c * Real.log (c / d) < d * x - c * Real.log x := by
  rcases lt_or_gt_of_ne hne with h | h
  · exact potential_strictAnti hc hd ⟨hx, h.le⟩ ⟨div_pos hc hd, le_rfl⟩ h
  · exact potential_strictMono hc hd (mem_Ici.2 le_rfl) (mem_Ici.2 h.le) h

/-- Sublevel sets of the potential are bounded and bounded away from `0`. -/
theorem potential_bounds {c d : ℝ} (hc : 0 < c) (hd : 0 < d) (M : ℝ) :
    ∃ ε > 0, ∃ R, ∀ x, 0 < x → d * x - c * Real.log x ≤ M → ε ≤ x ∧ x ≤ R := by
  refine ⟨Real.exp (-M / c), Real.exp_pos _, 2 * (M - c - c * Real.log (d / (2 * c))) / d,
    fun x hx h => ⟨?_, ?_⟩⟩
  · rw [← Real.le_log_iff_exp_le hx, div_le_iff₀ hc]
    nlinarith [mul_pos hd hx]
  · have h1 := Real.log_le_sub_one_of_pos (show 0 < d / (2 * c) * x by positivity)
    rw [Real.log_mul (by positivity) hx.ne'] at h1
    have h2 : c * (d / (2 * c) * x - 1) = d * x / 2 - c := by field_simp
    have h3 := mul_le_mul_of_nonneg_left h1 hc.le
    rw [h2] at h3
    rw [le_div_iff₀ hd]
    linarith

/-! ### Solutions -/

variable {a b c d : ℝ}

/-- `γ` is a solution on the whole time axis. -/
def IsSolution (a b c d : ℝ) (γ : ℝ → ℝ × ℝ) : Prop := ∀ t, HasDerivAt γ (field a b c d (γ t)) t

theorem IsSolution.fst {γ : ℝ → ℝ × ℝ} (h : IsSolution a b c d γ) (t : ℝ) :
    HasDerivAt (fun t => (γ t).1) ((γ t).1 * (a - b * (γ t).2)) t :=
  (hasFDerivAt_fst (𝕜 := ℝ) (E := ℝ) (F := ℝ)).comp_hasDerivAt t (h t)

theorem IsSolution.snd {γ : ℝ → ℝ × ℝ} (h : IsSolution a b c d γ) (t : ℝ) :
    HasDerivAt (fun t => (γ t).2) ((γ t).2 * (-c + d * (γ t).1)) t :=
  (hasFDerivAt_snd (𝕜 := ℝ) (E := ℝ) (F := ℝ)).comp_hasDerivAt t (h t)

theorem IsSolution.continuous {γ : ℝ → ℝ × ℝ} (h : IsSolution a b c d γ) : Continuous γ :=
  continuous_iff_continuousAt.2 fun t => (h t).continuousAt

/-- Entry 31, **Lotka-Volterra, positivity**: a solution that is positive at time `0` is positive at
all times. -/
theorem positive {γ : ℝ → ℝ × ℝ} (h : IsSolution a b c d γ) (h1 : 0 < (γ 0).1) (h2 : 0 < (γ 0).2)
    (t : ℝ) : 0 < (γ t).1 ∧ 0 < (γ t).2 := by
  have hc := h.continuous
  have e1 := exp_form_univ (x := fun t => (γ t).1) (g := fun t => a - b * (γ t).2) (by fun_prop) h.fst t
  have e2 := exp_form_univ (x := fun t => (γ t).2) (g := fun t => -c + d * (γ t).1) (by fun_prop) h.snd t
  rw [e1, e2]
  constructor <;> positivity

theorem energy_deriv {p : ℝ × ℝ} (h1 : 0 < p.1) (h2 : 0 < p.2) :
    ∃ L : ℝ × ℝ →L[ℝ] ℝ, HasFDerivAt (energy a b c d) L p ∧ L (field a b c d p) = 0 := by
  have h := ((potential_hasDerivAt (c := c) (d := d) h1).comp_hasFDerivAt p (hasFDerivAt_fst (𝕜 := ℝ)
    (E := ℝ) (F := ℝ))).add ((potential_hasDerivAt (c := a) (d := b) h2).comp_hasFDerivAt p
    (hasFDerivAt_snd (𝕜 := ℝ) (E := ℝ) (F := ℝ)))
  refine ⟨_, h, ?_⟩
  change (d - c / p.1) * (p.1 * (a - b * p.2)) + (b - a / p.2) * (p.2 * (-c + d * p.1)) = 0
  have := h1.ne'
  have := h2.ne'
  field_simp
  ring

/-- Entry 31, **Lotka-Volterra, the conserved quantity**: `d x - c log x + b y - a log y` is constant
along positive solutions. -/
theorem energy_const {γ : ℝ → ℝ × ℝ} (h : IsSolution a b c d γ) (h1 : 0 < (γ 0).1)
    (h2 : 0 < (γ 0).2) (t : ℝ) : energy a b c d (γ t) = energy a b c d (γ 0) := by
  have hd : ∀ t, HasDerivAt (fun t => energy a b c d (γ t)) 0 t := fun t => by
    obtain ⟨L, hL, h0⟩ := energy_deriv (a := a) (b := b) (c := c) (d := d)
      (positive h h1 h2 t).1 (positive h h1 h2 t).2
    exact (hL.comp_hasDerivAt t (h t)).congr_deriv h0
  exact is_const_of_deriv_eq_zero (fun t => (hd t).differentiableAt) (fun t => (hd t).deriv) t 0

/-- A level set of the energy in the open quadrant lies in a compact box of the quadrant. -/
theorem exists_box (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) (M : ℝ) :
    ∃ ε > 0, ∃ R, ∀ p : ℝ × ℝ, 0 < p.1 → 0 < p.2 → energy a b c d p ≤ M →
      p ∈ Icc ε R ×ˢ Icc ε R := by
  have m1 : ∀ x, 0 < x → d * (c / d) - c * Real.log (c / d) ≤ d * x - c * Real.log x := fun x hx => by
    by_cases h : x = c / d
    · rw [h]
    · exact (potential_min hc hd hx h).le
  have m2 : ∀ x, 0 < x → b * (a / b) - a * Real.log (a / b) ≤ b * x - a * Real.log x := fun x hx => by
    by_cases h : x = a / b
    · rw [h]
    · exact (potential_min ha hb hx h).le
  obtain ⟨ε₁, he₁, R₁, h₁⟩ := potential_bounds hc hd (M - (b * (a / b) - a * Real.log (a / b)))
  obtain ⟨ε₂, he₂, R₂, h₂⟩ := potential_bounds ha hb (M - (d * (c / d) - c * Real.log (c / d)))
  refine ⟨min ε₁ ε₂, lt_min he₁ he₂, max R₁ R₂, fun p p1 p2 hp => ?_⟩
  rw [energy] at hp
  have a1 := h₁ p.1 p1 (by linarith [m2 p.2 p2])
  have a2 := h₂ p.2 p2 (by linarith [m1 p.1 p1])
  exact ⟨⟨(min_le_left _ _).trans a1.1, a1.2.trans (le_max_left _ _)⟩,
    ⟨(min_le_right _ _).trans a2.1, a2.2.trans (le_max_right _ _)⟩⟩

/-- Entry 31, **Lotka-Volterra, existence and uniqueness**: through each point of the open quadrant
there is exactly one solution defined on the whole time axis. -/
theorem existsUnique (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) {p : ℝ × ℝ}
    (h1 : 0 < p.1) (h2 : 0 < p.2) : ∃! γ, IsSolution a b c d γ ∧ γ 0 = p := by
  let Ω : Set (ℝ × ℝ) := Ioi 0 ×ˢ Ioi 0
  have hΩ : IsOpen Ω := isOpen_Ioi.prod isOpen_Ioi
  have hF : Field (fun _ => field a b c d) (univ ×ˢ Ω) :=
    Field.of_contDiffOn hΩ (field_contDiff a b c d).contDiffOn
  obtain ⟨J, γ, hm⟩ := exists_maximal hF (t₀ := 0) (x₀ := p) ⟨mem_univ _, h1, h2⟩
  obtain ⟨ε, hε, R, hbox⟩ := exists_box ha hb hc hd (energy a b c d p)
  have hmem : ∀ t ∈ J, γ t ∈ Ω := fun t ht => (hm.1.graph t ht).2
  choose! V' hV' using fun (q : ℝ × ℝ) (hq : q ∈ Ω) =>
    energy_deriv (a := a) (b := b) (c := c) (d := d) hq.1 hq.2
  have hJ : J = univ := maximal_univ hF hm (isCompact_Icc.prod isCompact_Icc)
    (fun q hq => ⟨hε.trans_le hq.1.1, hε.trans_le hq.2.1⟩) fun t ht =>
      hbox _ (hmem t ht).1 (hmem t ht).2
        (first_integral hm (fun q hq => (hV' q hq).1) (fun q hq => (hV' q hq).2) ht).le
  subst hJ
  refine ⟨γ, ⟨fun t => hm.1.deriv t (mem_univ t), hm.1.init⟩, fun η hη => ?_⟩
  exact unique_univ (field_contDiff a b c d) hη.1 (fun t => hm.1.deriv t (mem_univ t)) (s := 0)
    (by rw [hη.2, hm.1.init])

/-- A continuous function without zeros on `[T, ∞)` has a constant sign there. -/
theorem sign_const {g : ℝ → ℝ} (hg : Continuous g) {T : ℝ} (h : ∀ t ≥ T, g t ≠ 0) :
    (∀ t ≥ T, 0 ≤ g t) ∨ ∀ t ≥ T, g t ≤ 0 := by
  by_contra hcon
  push Not at hcon
  obtain ⟨⟨s, hs, hs'⟩, t, ht, ht'⟩ := hcon
  have := (isPreconnected_Ici (a := T)).intermediate_value (mem_Ici.2 hs) (mem_Ici.2 ht)
    hg.continuousOn ⟨hs'.le, ht'.le⟩
  obtain ⟨u, hu, hu'⟩ := this
  exact h u hu hu'

/-- A positive solution that is not the equilibrium crosses the line `y = a / b` at arbitrarily late
times: otherwise it would converge, and its limit would be the equilibrium, where the energy has its
strict minimum. -/
theorem crosses (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) {γ : ℝ → ℝ × ℝ}
    (h : IsSolution a b c d γ) (h1 : 0 < (γ 0).1) (h2 : 0 < (γ 0).2) (hne : γ 0 ≠ (c / d, a / b))
    (T : ℝ) : ∃ t ≥ T, (γ t).2 = a / b := by
  by_contra hcon
  push Not at hcon
  obtain ⟨ε, hε, R, hbox⟩ := exists_box ha hb hc hd (energy a b c d (γ 0))
  have pos := positive h h1 h2
  have box : ∀ t, γ t ∈ Icc ε R ×ˢ Icc ε R := fun t =>
    hbox _ (pos t).1 (pos t).2 (energy_const h h1 h2 t).le
  have hcont := h.continuous
  have bx : ∀ t ≥ T, |(γ t).1| ≤ R := fun t _ => by rw [abs_of_pos (pos t).1]; exact (box t).1.2
  have bdy : ∀ t ≥ T, |(γ t).2| ≤ R := fun t _ => by rw [abs_of_pos (pos t).2]; exact (box t).2.2
  -- `x` is monotone, hence converges
  have s1 := sign_const (g := fun t => a - b * (γ t).2) (by fun_prop) (T := T) fun t ht h0 =>
    hcon t ht (by rw [eq_div_iff hb.ne']; linarith)
  obtain ⟨xl, hxl, sx⟩ := exists_limit (fun t _ => h.fst t) bx (s1.imp
    (fun s t ht => mul_nonneg (pos t).1.le (s t ht))
    (fun s t ht => mul_nonpos_of_nonneg_of_nonpos (pos t).1.le (s t ht)))
  have hxl0 : ε ≤ xl := ge_of_tendsto' hxl fun t => (box t).1.1
  -- its limit is `c / d`, since otherwise `log y` would be unbounded
  have hlog : ∀ t ≥ T, HasDerivAt (fun t => Real.log (γ t).2) (-c + d * (γ t).1) t := fun t _ =>
    ((h.snd t).log (pos t).2.ne').congr_deriv (by rw [mul_div_cancel_left₀ _ (pos t).2.ne'])
  have hlim : Tendsto (fun t => -c + d * (γ t).1) atTop (𝓝 (-c + d * xl)) :=
    (hxl.const_mul d).const_add _
  have hxd : -c + d * xl = 0 := by
    rcases lt_trichotomy (-c + d * xl) 0 with hL | hL | hL
    · exfalso
      obtain ⟨S, hS⟩ := eventually_atTop.1 (hlim.eventually (gt_mem_nhds
        (show -c + d * xl < (-c + d * xl) / 2 by linarith)))
      have := tendsto_atTop_of_deriv_ge (T := max S T) (δ := -(-c + d * xl) / 2) (by linarith)
        (fun t ht => (hlog t ((le_max_right _ _).trans ht)).neg)
        (fun t ht => by have := hS t ((le_max_left _ _).trans ht); linarith)
      obtain ⟨t, ht⟩ := (this.eventually_gt_atTop (-Real.log ε)).exists
      have ht : -Real.log ε < -Real.log (γ t).2 := ht
      have := Real.log_le_log hε (box t).2.1
      linarith
    · exact hL
    · exfalso
      obtain ⟨S, hS⟩ := eventually_atTop.1 (hlim.eventually (lt_mem_nhds
        (show (-c + d * xl) / 2 < -c + d * xl by linarith)))
      have := tendsto_atTop_of_deriv_ge (T := max S T) (δ := (-c + d * xl) / 2) (by linarith)
        (fun t ht => hlog t ((le_max_right _ _).trans ht))
        (fun t ht => (hS t ((le_max_left _ _).trans ht)).le)
      obtain ⟨t, ht⟩ := (this.eventually_gt_atTop (Real.log R)).exists
      have := Real.log_le_log (pos t).2 (box t).2.2
      linarith
  -- so `y` is monotone too, and converges
  have s2 : (∀ t ≥ T, 0 ≤ (γ t).2 * (-c + d * (γ t).1)) ∨
      ∀ t ≥ T, (γ t).2 * (-c + d * (γ t).1) ≤ 0 := by
    rcases sx with s | s
    · exact Or.inr fun t ht => mul_nonpos_of_nonneg_of_nonpos (pos t).2.le (by nlinarith [s t ht])
    · exact Or.inl fun t ht => mul_nonneg (pos t).2.le (by nlinarith [s t ht])
  obtain ⟨yl, hyl, -⟩ := exists_limit (fun t _ => h.snd t) bdy s2
  have hyl0 : ε ≤ yl := ge_of_tendsto' hyl fun t => (box t).2.1
  have hyb : xl * (a - b * yl) = 0 := deriv_limit_zero (T := T) (fun t _ => h.fst t) hxl
    (hxl.mul ((hyl.const_mul b).const_sub a))
  have ex : xl = c / d := by rw [eq_div_iff hd.ne']; linarith
  have ey : yl = a / b := by
    rw [eq_div_iff hb.ne']
    have := (mul_eq_zero.1 hyb).resolve_left (hε.trans_le hxl0).ne'
    linarith
  -- energy passes to the limit
  have hE : Tendsto (fun t => energy a b c d (γ t)) atTop (𝓝 (energy a b c d (xl, yl))) :=
    ((hxl.const_mul d).sub ((hxl.log (hε.trans_le hxl0).ne').const_mul c)).add
      ((hyl.const_mul b).sub ((hyl.log (hε.trans_le hyl0).ne').const_mul a))
  have hE2 : energy a b c d (γ 0) = energy a b c d (xl, yl) :=
    tendsto_nhds_unique (tendsto_const_nhds.congr fun t => (energy_const h h1 h2 t).symm) hE
  rw [ex, ey, energy, energy] at hE2
  apply hne
  by_contra hne'
  have : (γ 0).1 ≠ c / d ∨ (γ 0).2 ≠ a / b := by
    by_contra hh
    push Not at hh
    exact hne' (Prod.ext hh.1 hh.2)
  have m1 : d * (c / d) - c * Real.log (c / d) ≤ d * (γ 0).1 - c * Real.log (γ 0).1 := by
    by_cases h : (γ 0).1 = c / d
    · rw [h]
    · exact (potential_min hc hd h1 h).le
  have m2 : b * (a / b) - a * Real.log (a / b) ≤ b * (γ 0).2 - a * Real.log (γ 0).2 := by
    by_cases h : (γ 0).2 = a / b
    · rw [h]
    · exact (potential_min ha hb h2 h).le
  simp only at hE2
  rcases this with h | h
  · linarith [potential_min hc hd h1 h]
  · linarith [potential_min ha hb h2 h]

/-- Entry 31, **Lotka-Volterra, periodicity**: every positive solution other than the equilibrium
`(c / d, a / b)` is periodic. -/
theorem periodic (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d) {γ : ℝ → ℝ × ℝ}
    (h : IsSolution a b c d γ) (h1 : 0 < (γ 0).1) (h2 : 0 < (γ 0).2)
    (hne : γ 0 ≠ (c / d, a / b)) : ∃ T > 0, Function.Periodic γ T := by
  have pos := positive h h1 h2
  have cr := crosses ha hb hc hd h h1 h2 hne
  obtain ⟨t₁, -, e₁⟩ := cr 0
  obtain ⟨t₂, h₂, e₂⟩ := cr (t₁ + 1)
  obtain ⟨t₃, h₃, e₃⟩ := cr (t₂ + 1)
  have pot : ∀ s t, (γ s).2 = a / b → (γ t).2 = a / b →
      d * (γ s).1 - c * Real.log (γ s).1 = d * (γ t).1 - c * Real.log (γ t).1 := fun s t hs ht => by
    have := (energy_const h h1 h2 s).trans (energy_const h h1 h2 t).symm
    rw [energy, energy, hs, ht] at this
    linarith
  -- two crossings on the same side of `c / d` are the same point
  have same : ∀ s t, s < t → (γ s).2 = a / b → (γ t).2 = a / b →
      ((γ s).1 ≤ c / d ∧ (γ t).1 ≤ c / d ∨ c / d ≤ (γ s).1 ∧ c / d ≤ (γ t).1) →
      ∃ T > 0, Function.Periodic γ T := by
    intro s t hst hs ht hside
    have hx : (γ s).1 = (γ t).1 := by
      rcases hside with ⟨a1, a2⟩ | ⟨a1, a2⟩
      · exact (potential_strictAnti hc hd).injOn ⟨(pos s).1, a1⟩ ⟨(pos t).1, a2⟩ (pot s t hs ht)
      · exact (potential_strictMono hc hd).injOn (mem_Ici.2 a1) (mem_Ici.2 a2) (pot s t hs ht)
    refine ⟨t - s, sub_pos.2 hst, fun u => ?_⟩
    have := unique_univ (field_contDiff a b c d) (x := fun u => γ (u + (t - s))) (y := γ)
      (fun u => (h (u + (t - s))).comp_add_const u (t - s)) h (s := s)
      (by rw [add_sub_cancel]; exact Prod.ext hx.symm (ht.trans hs.symm))
    exact congrFun this u
  rcases le_total (γ t₁).1 (c / d) with c₁ | c₁ <;> rcases le_total (γ t₂).1 (c / d) with c₂ | c₂ <;>
    rcases le_total (γ t₃).1 (c / d) with c₃ | c₃
  · exact same t₁ t₂ (by linarith) e₁ e₂ (Or.inl ⟨c₁, c₂⟩)
  · exact same t₁ t₂ (by linarith) e₁ e₂ (Or.inl ⟨c₁, c₂⟩)
  · exact same t₁ t₃ (by linarith) e₁ e₃ (Or.inl ⟨c₁, c₃⟩)
  · exact same t₂ t₃ (by linarith) e₂ e₃ (Or.inr ⟨c₂, c₃⟩)
  · exact same t₂ t₃ (by linarith) e₂ e₃ (Or.inl ⟨c₂, c₃⟩)
  · exact same t₁ t₃ (by linarith) e₁ e₃ (Or.inr ⟨c₁, c₃⟩)
  · exact same t₁ t₂ (by linarith) e₁ e₂ (Or.inr ⟨c₁, c₂⟩)
  · exact same t₁ t₂ (by linarith) e₁ e₂ (Or.inr ⟨c₁, c₂⟩)

/-- Entry 31, **Lotka-Volterra, periodicity**, in the words of the statement: every non-constant
positive solution is periodic. -/
theorem periodic_of_nonconstant (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) (hd : 0 < d)
    {γ : ℝ → ℝ × ℝ} (h : IsSolution a b c d γ) (h1 : 0 < (γ 0).1) (h2 : 0 < (γ 0).2)
    (hne : ∃ t, γ t ≠ γ 0) : ∃ T > 0, Function.Periodic γ T := by
  refine periodic ha hb hc hd h h1 h2 fun h0 => ?_
  have hconst : IsSolution a b c d fun _ => (c / d, a / b) := fun t => by
    have e : field a b c d (c / d, a / b) = 0 := by
      simp only [field, mul_div_cancel₀ _ hb.ne', mul_div_cancel₀ _ hd.ne', sub_self, neg_add_cancel,
        mul_zero]
      rfl
    rw [e]; exact hasDerivAt_const _ _
  obtain ⟨t, ht⟩ := hne
  have := unique_univ (field_contDiff a b c d) h hconst (s := 0) h0
  exact ht (by rw [this])

/-- Entry 31, **Lotka-Volterra, Volterra's law of averages**: over any period `T` of a positive
solution, the time averages of prey and predator are the equilibrium values `c / d` and `a / b`. -/
theorem time_average (hb : 0 < b) (hd : 0 < d) {γ : ℝ → ℝ × ℝ}
    (h : IsSolution a b c d γ) (h1 : 0 < (γ 0).1) (h2 : 0 < (γ 0).2) {T : ℝ} (hT : 0 < T)
    (hper : Function.Periodic γ T) :
    (1 / T) * ∫ t in (0 : ℝ)..T, (γ t).1 = c / d ∧ (1 / T) * ∫ t in (0 : ℝ)..T, (γ t).2 = a / b := by
  have pos := positive h h1 h2
  have hcont := h.continuous
  have c1 : Continuous fun t => (γ t).1 := by fun_prop
  have c2 : Continuous fun t => (γ t).2 := by fun_prop
  have hT0 : γ T = γ 0 := by simpa using hper 0
  have i1 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := T)
    (f := fun t => Real.log (γ t).2) (f' := fun t => -c + d * (γ t).1)
    (fun t _ => ((h.snd t).log (pos t).2.ne').congr_deriv (mul_div_cancel_left₀ _ (pos t).2.ne'))
    (by apply Continuous.intervalIntegrable; fun_prop)
  have i2 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := T)
    (f := fun t => Real.log (γ t).1) (f' := fun t => a - b * (γ t).2)
    (fun t _ => ((h.fst t).log (pos t).1.ne').congr_deriv (mul_div_cancel_left₀ _ (pos t).1.ne'))
    (by apply Continuous.intervalIntegrable; fun_prop)
  rw [intervalIntegral.integral_add (by simp) ((c1.const_mul d).intervalIntegrable _ _),
    intervalIntegral.integral_const_mul, hT0] at i1
  rw [intervalIntegral.integral_sub (by simp) ((c2.const_mul b).intervalIntegrable _ _),
    intervalIntegral.integral_const_mul, hT0] at i2
  simp only [intervalIntegral.integral_const, smul_eq_mul, sub_self, sub_zero] at i1 i2
  constructor
  · rw [one_div, inv_mul_eq_div, div_eq_div_iff hT.ne' hd.ne']; linarith
  · rw [one_div, inv_mul_eq_div, div_eq_div_iff hT.ne' hb.ne']; linarith

end Discipline.LotkaVolterra
