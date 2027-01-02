import Undergrad.ODEStability
import Undergrad.ODEInstability

/-! # The zero-dimensional energy balance model of the climate -/

namespace Discipline.EnergyBalance

open Set Undergrad.ODE Filter Topology

/-- Parameters of the model: heat capacity `C`, solar constant `S`, emissivity `e`, Stefan-Boltzmann
constant `sb`. -/
structure Params where
  /-- Heat capacity per unit area. -/
  C : ℝ
  /-- Solar constant. -/
  S : ℝ
  /-- Emissivity. -/
  e : ℝ
  /-- Stefan-Boltzmann constant. -/
  sb : ℝ
  C_pos : 0 < C
  S_pos : 0 < S
  e_pos : 0 < e
  sb_pos : 0 < sb

/-- Net flux: absorbed sunlight `(1 - α(T)) S / 4` minus emission `e sb T⁴`, for the albedo `α`. -/
noncomputable def Params.net (P : Params) (α : ℝ → ℝ) (T : ℝ) : ℝ :=
  (1 - α T) * P.S / 4 - P.e * P.sb * T ^ 4

/-- The right-hand side of the energy balance equation `C T' = (1 - α(T)) S / 4 - e sb T⁴`. -/
noncomputable def Params.rate (P : Params) (α : ℝ → ℝ) (T : ℝ) : ℝ := P.net α T / P.C

/-- The equilibrium temperature `((1 - a) S / (4 e sb)) ^ (1/4)` for a constant albedo `a`. -/
noncomputable def Params.Teq (P : Params) (a : ℝ) : ℝ :=
  ((1 - a) * P.S / (4 * P.e * P.sb)) ^ (1 / 4 : ℝ)

/-- `p` is an (exponentially) asymptotically stable equilibrium of `T' = f(T)`: maximal solutions that
start close to `p` exist for all future times and converge to `p` exponentially. -/
def AsympStable (f : ℝ → ℝ) (p : ℝ) : Prop :=
  f p = 0 ∧ ∃ δ > 0, ∃ K > 0, ∃ a > 0, ∀ x₀ J γ, |x₀ - p| < δ → AMax f univ 0 x₀ J γ →
    Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → |γ t - p| ≤ K * Real.exp (-a * t) * |x₀ - p|

/-- `p` is an unstable equilibrium of `T' = f(T)`: some solutions that start arbitrarily close to `p` do
not stay within a fixed distance `ε` of `p`. -/
def Unstable (f : ℝ → ℝ) (p : ℝ) : Prop :=
  f p = 0 ∧ ∃ ε > 0, ∀ δ > 0, ∃ x₀, |x₀ - p| < δ ∧ ∃ J γ, AMax f univ 0 x₀ J γ ∧
    ¬ (Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → |γ t - p| ≤ ε)

theorem field_of_locallyLipschitz {f : ℝ → ℝ} (hf : LocallyLipschitz f) :
    Field (fun _ => f) (univ ×ˢ (univ : Set ℝ)) where
  isOpen := by simp
  cont := (hf.continuous.comp continuous_snd).continuousOn
  lip p _ := by
    obtain ⟨K, t, ht, hK⟩ := hf p.2
    obtain ⟨ε, hε, hb⟩ := Metric.mem_nhds_iff.1 ht
    exact ⟨ε, hε, K, fun _ _ => hK.mono hb⟩

theorem charpoly_root (d : ℝ) (z : ℂ) : Polynomial.aeval z
    ((ContinuousLinearMap.toSpanSingleton ℝ d : ℝ →L[ℝ] ℝ) : ℝ →ₗ[ℝ] ℝ).charpoly = 0 ↔ z = d := by
  have h : ((ContinuousLinearMap.toSpanSingleton ℝ d : ℝ →L[ℝ] ℝ) : ℝ →ₗ[ℝ] ℝ).charpoly =
      Polynomial.X - Polynomial.C d := by
    rw [← LinearMap.charpoly_toMatrix _ (Module.Basis.singleton (Fin 1) ℝ), Matrix.charpoly,
      Matrix.det_fin_one]
    simp [LinearMap.toMatrix_apply]
  rw [h]; simp [sub_eq_zero]

/-- Stability from the sign of the derivative, for a scalar equation. -/
theorem stability {f : ℝ → ℝ} (hf : LocallyLipschitz f) {p d : ℝ} (hp : f p = 0) (hd : HasDerivAt f d p) :
    (d < 0 → AsympStable f p) ∧ (0 < d → Unstable f p) := by
  have hF := field_of_locallyLipschitz hf
  have hA := hd.hasFDerivAt
  constructor
  · intro h
    obtain ⟨δ, hδ, K, hK, a, ha, H⟩ := linearisation_stable hF isOpen_univ (mem_univ p) hp hA
      fun z hz => by rw [(charpoly_root d z).1 hz]; simpa using h
    refine ⟨hp, δ, hδ, K, hK, a, ha, fun x₀ J γ hx hm => ?_⟩
    obtain ⟨h1, h2⟩ := H 0 x₀ J γ hx hm
    refine ⟨h1, fun t ht => ?_⟩
    have h3 := h2 t ht
    rw [sub_zero] at h3; exact h3
  · intro h
    obtain ⟨ε, hε, H⟩ := linearisation_unstable hF isOpen_univ (mem_univ p) hp hA
      ((charpoly_root d d).2 rfl) (by simpa using h)
    exact ⟨hp, ε, hε, fun δ hδ => by
      obtain ⟨x₀, -, hx, J, γ, hm, hn⟩ := H δ hδ
      exact ⟨x₀, hx, J, γ, hm, hn⟩⟩

variable (P : Params)

theorem locallyLipschitz_rate {α : ℝ → ℝ} (hα : LocallyLipschitz α) : LocallyLipschitz (P.rate α) := by
  obtain ⟨g, hg⟩ : ∃ g : ℝ × ℝ → ℝ, g = fun q =>
    ((1 - q.1) * P.S / 4 - P.e * P.sb * q.2 ^ 4) / P.C := ⟨_, rfl⟩
  have h1 : ContDiff ℝ 1 g := by rw [hg]; fun_prop
  have h2 : LocallyLipschitz (g ∘ fun T => (α T, T)) :=
    h1.locallyLipschitz.comp (hα.prodMk LocallyLipschitz.id)
  have h3 : P.rate α = g ∘ fun T => (α T, T) := by
    funext T; rw [hg]; simp only [Params.rate, Params.net, Function.comp]
  rw [h3]; exact h2

theorem rate_eq_zero {α : ℝ → ℝ} {T : ℝ} : P.rate α T = 0 ↔ P.net α T = 0 := by
  rw [Params.rate, div_eq_zero_iff]; exact or_iff_left P.C_pos.ne'

theorem net_eq_zero_iff {α : ℝ → ℝ} {T : ℝ} (hT : 0 < T) (hα : α T < 1) :
    P.net α T = 0 ↔ T = P.Teq (α T) := by
  have h1 := P.S_pos
  have h2 := P.e_pos
  have h3 := P.sb_pos
  have hpos : 0 < (1 - α T) * P.S / (4 * P.e * P.sb) := by
    have : 0 < 1 - α T := by linarith
    positivity
  have h4 : T = P.Teq (α T) ↔ T ^ 4 = (1 - α T) * P.S / (4 * P.e * P.sb) := by
    rw [Params.Teq, one_div, Real.eq_rpow_inv hT.le hpos.le four_ne_zero,
      show (4 : ℝ) = ((4 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
  rw [h4, Params.net, sub_eq_zero, eq_div_iff (by positivity)]
  constructor <;> intro h <;> linarith

theorem net_hasDerivAt {α : ℝ → ℝ} {T d : ℝ} (hα : HasDerivAt α d T) :
    HasDerivAt (P.net α) (-d * P.S / 4 - 4 * P.e * P.sb * T ^ 3) T :=
  ((((hα.const_sub 1).mul_const P.S).div_const 4).fun_sub
    ((hasDerivAt_pow 4 T).const_mul (P.e * P.sb))).congr_deriv (by push_cast; ring)

/-- Entry 42, **equilibrium of the energy balance model** with constant albedo `a < 1`: the only positive
equilibrium temperature is `((1 - a) S / (4 e sb)) ^ (1/4)`, and it is asymptotically stable. -/
theorem constant_albedo {a : ℝ} (ha : a < 1) :
    0 < P.Teq a ∧ (∀ T > 0, P.rate (fun _ => a) T = 0 ↔ T = P.Teq a) ∧
      AsympStable (P.rate fun _ => a) (P.Teq a) := by
  have h1 := P.S_pos
  have h2 := P.e_pos
  have h3 := P.sb_pos
  have h0 : 0 < 1 - a := by linarith
  have hT : 0 < P.Teq a := by unfold Params.Teq; positivity
  have hiff : ∀ T > 0, P.rate (fun _ => a) T = 0 ↔ T = P.Teq a := fun T hT =>
    (rate_eq_zero P).trans (net_eq_zero_iff P (α := fun _ => a) hT ha)
  refine ⟨hT, hiff, ?_⟩
  refine (stability (locallyLipschitz_rate P (LocallyLipschitz.const a)) ((hiff _ hT).2 rfl)
    ((net_hasDerivAt P (hasDerivAt_const _ a)).div_const P.C)).1 (div_neg_of_neg_of_pos ?_ P.C_pos)
  have : 0 < 4 * P.e * P.sb * P.Teq a ^ 3 := by positivity
  simpa using this

/-- Entry 42, **stability criterion**: let the albedo `α(T)` be locally Lipschitz, and differentiable at the
equilibrium `T`. The equilibrium is stable if the emission grows faster with the temperature than the
absorbed sunlight, `-α'(T) S / 4 < 4 e sb T³`, and unstable if the absorbed sunlight grows faster. -/
theorem stability_criterion {α : ℝ → ℝ} (hα : LocallyLipschitz α) {T d : ℝ} (hT : P.rate α T = 0)
    (hd : HasDerivAt α d T) :
    (-d * P.S / 4 < 4 * P.e * P.sb * T ^ 3 → AsympStable (P.rate α) T) ∧
      (4 * P.e * P.sb * T ^ 3 < -d * P.S / 4 → Unstable (P.rate α) T) := by
  have h := stability (locallyLipschitz_rate P hα) hT ((net_hasDerivAt P hd).div_const P.C)
  exact ⟨fun h1 => h.1 (div_neg_of_neg_of_pos (by linarith) P.C_pos),
    fun h1 => h.2 (div_pos (by linarith) P.C_pos)⟩

/-- Albedo with ice-albedo feedback: `ai` (ice) below the temperature `T₁`, `aw` (water) above `T₂`, and
linear in between. -/
noncomputable def albedo (ai aw T₁ T₂ T : ℝ) : ℝ :=
  aw + (ai - aw) * max 0 (min 1 ((T₂ - T) / (T₂ - T₁)))

section Feedback

variable {ai aw T₁ T₂ : ℝ}

theorem albedo_cold (h : T₁ < T₂) {T : ℝ} (hT : T ≤ T₁) : albedo ai aw T₁ T₂ T = ai := by
  have : 1 ≤ (T₂ - T) / (T₂ - T₁) := by rw [le_div_iff₀ (by linarith)]; linarith
  rw [albedo, min_eq_left this, max_eq_right zero_le_one]; ring

theorem albedo_warm (h : T₁ < T₂) {T : ℝ} (hT : T₂ ≤ T) : albedo ai aw T₁ T₂ T = aw := by
  have : (T₂ - T) / (T₂ - T₁) ≤ 0 := div_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
  rw [albedo, max_eq_left ((min_le_right _ _).trans this)]; ring

theorem albedo_mid (h : T₁ < T₂) {T : ℝ} (hT : T ∈ Icc T₁ T₂) :
    albedo ai aw T₁ T₂ T = aw + (ai - aw) * ((T₂ - T) / (T₂ - T₁)) := by
  have h0 : 0 < T₂ - T₁ := by linarith
  have h1 : (T₂ - T) / (T₂ - T₁) ≤ 1 := by rw [div_le_iff₀ h0]; linarith [hT.1]
  have h2 : 0 ≤ (T₂ - T) / (T₂ - T₁) := div_nonneg (by linarith [hT.2]) h0.le
  rw [albedo, min_eq_right h1, max_eq_right h2]

theorem albedo_locallyLipschitz : LocallyLipschitz (albedo ai aw T₁ T₂) := by
  have h1 : LocallyLipschitz fun T : ℝ => (T₂ - T) / (T₂ - T₁) :=
    (by fun_prop : ContDiff ℝ 1 fun T : ℝ => (T₂ - T) / (T₂ - T₁)).locallyLipschitz
  have h2 : LocallyLipschitz fun T : ℝ => max 0 (min 1 ((T₂ - T) / (T₂ - T₁))) :=
    (h1.const_min 1).const_max 0
  exact (by fun_prop : ContDiff ℝ 1 fun y : ℝ => aw + (ai - aw) * y).locallyLipschitz.comp h2

/-- Entry 42, **bistability with ice-albedo feedback**. Let the albedo fall linearly from `ai` to `aw < ai`
between the temperatures `0 < T₁ < T₂`. If the absorbed sunlight is below the emission at `T₁` with the
albedo of ice and above the emission at `T₂` with the albedo of water, the model has exactly three
positive equilibria: a cold one below `T₁` and a warm one above `T₂`, both asymptotically stable, and an
unstable one in between. -/
theorem bistability (hw : aw < ai) (hi : ai < 1) (h1 : 0 < T₁) (h12 : T₁ < T₂)
    (hcold : (1 - ai) * P.S / 4 < P.e * P.sb * T₁ ^ 4)
    (hwarm : P.e * P.sb * T₂ ^ 4 < (1 - aw) * P.S / 4) :
    ∃ Tc Tm Tw : ℝ, 0 < Tc ∧ Tc < T₁ ∧ T₁ < Tm ∧ Tm < T₂ ∧ T₂ < Tw ∧
      (∀ T > 0, P.rate (albedo ai aw T₁ T₂) T = 0 ↔ T = Tc ∨ T = Tm ∨ T = Tw) ∧
      AsympStable (P.rate (albedo ai aw T₁ T₂)) Tc ∧ Unstable (P.rate (albedo ai aw T₁ T₂)) Tm ∧
      AsympStable (P.rate (albedo ai aw T₁ T₂)) Tw := by
  set α := albedo ai aw T₁ T₂ with hα
  have hS := P.S_pos
  have hk : 0 < P.e * P.sb := mul_pos P.e_pos P.sb_pos
  have hT₂ : 0 < T₂ := h1.trans h12
  have hlip : LocallyLipschitz α := albedo_locallyLipschitz
  obtain ⟨hc0, hc1, -⟩ := constant_albedo P hi
  obtain ⟨hw0, hw1, -⟩ := constant_albedo P (hw.trans hi)
  have hce := (rate_eq_zero P).1 ((hc1 _ hc0).2 rfl)
  have hwe := (rate_eq_zero P).1 ((hw1 _ hw0).2 rfl)
  have hTc : P.Teq ai < T₁ := by
    have : P.e * P.sb * P.Teq ai ^ 4 < P.e * P.sb * T₁ ^ 4 := by rw [Params.net] at hce; linarith
    exact lt_of_pow_lt_pow_left₀ 4 h1.le (lt_of_mul_lt_mul_left this hk.le)
  have hTw : T₂ < P.Teq aw := by
    have : P.e * P.sb * T₂ ^ 4 < P.e * P.sb * P.Teq aw ^ 4 := by rw [Params.net] at hwe; linarith
    exact lt_of_pow_lt_pow_left₀ 4 hw0.le (lt_of_mul_lt_mul_left this hk.le)
  -- the transition zone: the net flux lies below its tangents
  have hcont : Continuous (P.net α) := by
    have := hlip.continuous
    unfold Params.net; fun_prop
  set b := (ai - aw) / (T₂ - T₁) with hb
  have htan : ∀ x ∈ Icc T₁ T₂, ∀ m ∈ Icc T₁ T₂,
      P.net α x ≤ P.net α m + (b * P.S / 4 - 4 * P.e * P.sb * m ^ 3) * (x - m) := fun x hx m hm => by
    have h3 : 0 ≤ P.e * P.sb * ((x - m) ^ 2 * (x ^ 2 + 2 * m * x + 3 * m ^ 2)) := by
      have hx0 : 0 < x := h1.trans_le hx.1
      have hm0 : 0 < m := h1.trans_le hm.1
      positivity
    have h4 : P.net α m + (b * P.S / 4 - 4 * P.e * P.sb * m ^ 3) * (x - m) - P.net α x =
        P.e * P.sb * ((x - m) ^ 2 * (x ^ 2 + 2 * m * x + 3 * m ^ 2)) := by
      rw [Params.net, Params.net, hα, albedo_mid h12 hx, albedo_mid h12 hm, hb]
      have : T₂ - T₁ ≠ 0 := by linarith
      field_simp; ring
    linarith
  have hn1 : P.net α T₁ < 0 := by
    rw [Params.net, hα, albedo_cold h12 le_rfl]; linarith
  have hn2 : 0 < P.net α T₂ := by
    rw [Params.net, hα, albedo_warm h12 le_rfl]; linarith
  obtain ⟨m, hm, hm0⟩ := intermediate_value_Ioo h12.le hcont.continuousOn ⟨hn1, hn2⟩
  have hslope : ∀ m ∈ Ioo T₁ T₂, P.net α m = 0 → 0 < b * P.S / 4 - 4 * P.e * P.sb * m ^ 3 :=
    fun m hm h0 => by
      have h3 := htan T₂ (right_mem_Icc.2 h12.le) m (Ioo_subset_Icc_self hm)
      rw [h0, zero_add] at h3
      exact pos_of_mul_pos_left (hn2.trans_le h3) (by linarith [hm.2])
  have huniq : ∀ m ∈ Ioo T₁ T₂, ∀ m' ∈ Ioo T₁ T₂, P.net α m = 0 → P.net α m' = 0 → ¬ m < m' :=
    fun m hm m' hm' h0 h0' hlt => by
      have h3 := htan m (Ioo_subset_Icc_self hm) m' (Ioo_subset_Icc_self hm')
      rw [h0, h0', zero_add] at h3
      have := mul_neg_of_pos_of_neg (hslope m' hm' h0') (sub_neg.2 hlt)
      linarith
  have hneg : ∀ T > 0, -0 * P.S / 4 < 4 * P.e * P.sb * T ^ 3 := fun T hT => by
    have h3 := P.e_pos
    have h4 := P.sb_pos
    have : 0 < 4 * P.e * P.sb * T ^ 3 := by positivity
    simpa using this
  have hzc : P.rate α (P.Teq ai) = 0 := by
    rw [rate_eq_zero, Params.net, hα, albedo_cold h12 hTc.le]; exact hce
  have hzw : P.rate α (P.Teq aw) = 0 := by
    rw [rate_eq_zero, Params.net, hα, albedo_warm h12 hTw.le]; exact hwe
  refine ⟨P.Teq ai, m, P.Teq aw, hc0, hTc, hm.1, hm.2, hTw, fun T hT => ⟨fun h => ?_, ?_⟩, ?_, ?_, ?_⟩
  · rw [rate_eq_zero] at h
    rcases le_or_gt T T₁ with h3 | h3
    · left
      refine (hc1 T hT).1 ((rate_eq_zero P).2 ?_)
      rw [Params.net, hα, albedo_cold h12 h3] at h; exact h
    rcases le_or_gt T₂ T with h4 | h4
    · right; right
      refine (hw1 T hT).1 ((rate_eq_zero P).2 ?_)
      rw [Params.net, hα, albedo_warm h12 h4] at h; exact h
    · right; left
      rcases lt_trichotomy T m with h5 | h5 | h5
      · exact absurd h5 (huniq T ⟨h3, h4⟩ m hm h hm0)
      · exact h5
      · exact absurd h5 (huniq m hm T ⟨h3, h4⟩ hm0 h)
  · rintro (rfl | rfl | rfl)
    exacts [hzc, (rate_eq_zero P).2 hm0, hzw]
  · refine (stability_criterion P hlip hzc (d := 0) ?_).1 (hneg _ hc0)
    refine (hasDerivAt_const _ ai).congr_of_eventuallyEq ?_
    filter_upwards [Iio_mem_nhds hTc] with T hT using albedo_cold h12 (le_of_lt hT)
  · refine (stability_criterion P hlip ((rate_eq_zero P).2 hm0) (d := -b) ?_).2
      (by linarith [hslope m hm hm0])
    have h3 : HasDerivAt (fun T => aw + (ai - aw) * ((T₂ - T) / (T₂ - T₁))) (-b) m := by
      refine ((((hasDerivAt_id m).const_sub T₂).div_const (T₂ - T₁)).const_mul (ai - aw)
        |>.const_add aw).congr_deriv ?_
      rw [hb]; ring
    refine h3.congr_of_eventuallyEq ?_
    filter_upwards [Icc_mem_nhds hm.1 hm.2] with T hT using albedo_mid h12 hT
  · refine (stability_criterion P hlip hzw (d := 0) ?_).1 (hneg _ hw0)
    refine (hasDerivAt_const _ aw).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds hTw] with T hT using albedo_warm h12 (le_of_lt hT)

/-- The conditions of `bistability` can be met (in units with `e sb = 1`, `S = 4`). -/
example : let P : Params := ⟨1, 4, 1, 1, by norm_num, by norm_num, by norm_num, by norm_num⟩
    (1 - 9 / 10) * P.S / 4 < P.e * P.sb * (7 / 10) ^ 4 ∧
      P.e * P.sb * (9 / 10) ^ 4 < (1 - 0) * P.S / 4 := by
  norm_num

end Feedback

end Discipline.EnergyBalance
