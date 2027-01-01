import Discipline.FlowTools

/-! # Chemical kinetics: integrated rate laws, Michaelis-Menten, Langmuir, Nernst (17, 18, 20, 21) -/

namespace Discipline.Kinetics

open Set Filter Topology Discipline.Flow

/-! ## Integrated rate laws -/

/-- Entry 17, **integrated rate laws, first order**: the concentration `x` solves `x' = -k x` on
`[0, ∞)` with `x 0 = a` exactly when `x t = a e^{-k t}` for `t ≥ 0`. -/
theorem first_order (k a : ℝ) (x : ℝ → ℝ) :
    (IsSol (fun x => -k * x) x ∧ x 0 = a) ↔ ∀ t, 0 ≤ t → x t = a * Real.exp (-k * t) := by
  have hs : IsSol (fun x => -k * x) (fun t => a * Real.exp (-k * t)) := fun t _ => by
    have := (((hasDerivAt_id t).const_mul (-k)).exp.const_mul a).hasDerivWithinAt (s := Ici 0)
    exact this.congr_deriv (by simp only [id]; ring)
  constructor
  · rintro ⟨h, h0⟩
    exact h.unique (by fun_prop) hs (by simp [h0])
  · intro h
    refine ⟨fun t ht => ?_, by simpa using h 0 le_rfl⟩
    rw [h t ht]
    exact (hs t ht).congr (fun s hs => h s hs) (h t ht)

/-- Entry 17, **half-life of first order kinetics**: `x t = a / 2` exactly at `t = log 2 / k`,
whatever the initial concentration `a`. -/
theorem first_order_half_life {k a : ℝ} (hk : 0 < k) (ha : 0 < a) (t : ℝ) :
    a * Real.exp (-k * t) = a / 2 ↔ t = Real.log 2 / k := by
  rw [div_eq_mul_inv a, mul_right_inj' ha.ne', ← Real.exp_log (by norm_num : (0 : ℝ) < 2⁻¹),
    Real.exp_eq_exp, Real.log_inv, eq_div_iff hk.ne']
  constructor <;> intro h <;> linarith

/-- Entry 17, **integrated rate laws, second order**: for `k, a > 0`, `x` solves `x' = -k x²` on
`[0, ∞)` with `x 0 = a` exactly when `1 / x t = 1 / a + k t`, that is `x t = a / (1 + a k t)`. -/
theorem second_order {k a : ℝ} (hk : 0 < k) (ha : 0 < a) (x : ℝ → ℝ) :
    (IsSol (fun x => -k * x ^ 2) x ∧ x 0 = a) ↔ ∀ t, 0 ≤ t → x t = a / (1 + a * k * t) := by
  have hs : IsSol (fun x => -k * x ^ 2) (fun t => a / (1 + a * k * t)) := fun t ht => by
    have hp : 1 + a * k * t ≠ 0 := by positivity
    have := ((((hasDerivAt_id t).const_mul (a * k)).const_add 1).inv hp).const_mul a
    have h2 := this.hasDerivWithinAt (s := Ici 0)
    simp only [id, Pi.inv_apply] at h2
    refine (h2.congr_deriv ?_)
    field_simp
  constructor
  · rintro ⟨h, h0⟩
    exact h.unique (by fun_prop) hs (by simp [h0])
  · intro h
    refine ⟨fun t ht => ?_, by simpa using h 0 le_rfl⟩
    rw [h t ht]
    exact (hs t ht).congr (fun s hs => h s hs) (h t ht)

/-- Entry 17, **half-life of second order kinetics**: `x t = a / 2` exactly at `t = 1 / (k a)`. -/
theorem second_order_half_life {k a t : ℝ} (hk : 0 < k) (ha : 0 < a) (ht : 0 ≤ t) :
    a / (1 + a * k * t) = a / 2 ↔ t = 1 / (k * a) := by
  have hp : 0 < 1 + a * k * t := by positivity
  rw [div_eq_div_iff hp.ne' two_ne_zero, mul_right_inj' ha.ne', eq_div_iff (by positivity)]
  constructor <;> intro h <;> linarith

/-- Entry 17, **integrated rate laws, second order with two reactants** `A + B → P`, `a ≠ b`: the
concentrations `x, y` of `A, B`, with `x' = y' = -k x y`, satisfy
`log (y a / (x b)) = (b - a) k t`, and `y - x = b - a`. -/
theorem second_order_mixed {k a b : ℝ} (ha : 0 < a) (hb : 0 < b) {x y : ℝ → ℝ}
    (hx : ∀ t, 0 ≤ t → HasDerivWithinAt x (-k * x t * y t) (Ici 0) t)
    (hy : ∀ t, 0 ≤ t → HasDerivWithinAt y (-k * x t * y t) (Ici 0) t) (hx0 : x 0 = a)
    (hy0 : y 0 = b) {t : ℝ} (ht : 0 ≤ t) :
    0 < x t ∧ 0 < y t ∧ y t - x t = b - a ∧
      Real.log (y t * a / (x t * b)) = (b - a) * k * t := by
  have cx : ContinuousOn x (Ici 0) := fun t ht => (hx t ht).continuousWithinAt
  have cy : ContinuousOn y (Ici 0) := fun t ht => (hy t ht).continuousWithinAt
  have px := pos_of_exp_form (x := x) (g := fun t => -k * y t) (by fun_prop)
    (fun t ht => (hx t ht).congr_deriv (by ring)) (by rw [hx0]; exact ha)
  have py := pos_of_exp_form (x := y) (g := fun t => -k * x t) (by fun_prop)
    (fun t ht => (hy t ht).congr_deriv (by ring)) (by rw [hy0]; exact hb)
  have mono : ∀ s ∈ Ico 0 t, Ici s ⊆ Ici (0 : ℝ) := fun s hs => Ici_subset_Ici.2 hs.1
  have hd : ∀ t, 0 ≤ t → y t - x t = b - a := fun t ht => by
    have := constant_of_has_deriv_right_zero (f := fun t => y t - x t) (a := 0) (b := t)
      ((cy.sub cx).mono Icc_subset_Ici_self)
      (fun s hs => (((hy s hs.1).sub (hx s hs.1)).congr_deriv (by ring)).mono
        (Ici_subset_Ici.2 hs.1)) t ⟨ht, le_rfl⟩
    simpa [hx0, hy0] using this
  refine ⟨px t ht, py t ht, hd t ht, ?_⟩
  have := constant_of_has_deriv_right_zero (a := 0) (b := t)
    (f := fun t => Real.log (y t) - Real.log (x t) - (b - a) * k * t)
    (by
      have hc : ContinuousOn (fun t => Real.log (y t) - Real.log (x t) - (b - a) * k * t) (Ici 0) :=
        ((cy.log fun t ht => (py t ht).ne').sub (cx.log fun t ht => (px t ht).ne')).sub (by fun_prop)
      exact hc.mono Icc_subset_Ici_self)
    (fun s hs => by
      have h1 := (((hy s hs.1).log (py s hs.1).ne').sub ((hx s hs.1).log (px s hs.1).ne')).sub
        (((hasDerivAt_id s).const_mul ((b - a) * k)).hasDerivWithinAt (s := Ici 0))
      refine (h1.congr_deriv ?_).mono (Ici_subset_Ici.2 hs.1)
      have h1 := (px s hs.1).ne'
      have h2 := (py s hs.1).ne'
      rw [← hd s hs.1]
      field_simp
      ring) t ⟨ht, le_rfl⟩
  simp only [hx0, hy0, mul_zero, sub_zero] at this
  rw [Real.log_div (mul_pos (py t ht) ha).ne' (mul_pos (px t ht) hb).ne',
    Real.log_mul (py t ht).ne' ha.ne', Real.log_mul (px t ht).ne' hb.ne']
  linarith

/-! ## Michaelis-Menten -/

/-- The mechanism `E + S ⇌ C → E + P` with rate constants `k₁, km, k₂` and mass action kinetics. -/
structure Mechanism (k₁ km k₂ : ℝ) (e s c p : ℝ → ℝ) : Prop where
  enzyme : ∀ t, 0 ≤ t → HasDerivWithinAt e (-k₁ * e t * s t + (km + k₂) * c t) (Ici 0) t
  substrate : ∀ t, 0 ≤ t → HasDerivWithinAt s (-k₁ * e t * s t + km * c t) (Ici 0) t
  complex : ∀ t, 0 ≤ t → HasDerivWithinAt c (k₁ * e t * s t - (km + k₂) * c t) (Ici 0) t
  product : ∀ t, 0 ≤ t → HasDerivWithinAt p (k₂ * c t) (Ici 0) t

/-- Entry 18, **Michaelis-Menten, conservation**: total enzyme and total substrate are conserved by
the full mechanism. -/
theorem enzyme_conservation {k₁ km k₂ : ℝ} {e s c p : ℝ → ℝ} (h : Mechanism k₁ km k₂ e s c p)
    {t : ℝ} (ht : 0 ≤ t) :
    e t + c t = e 0 + c 0 ∧ s t + c t + p t = s 0 + c 0 + p 0 := by
  constructor
  · refine constant_of_has_deriv_right_zero (f := fun t => e t + c t) (a := 0) (b := t)
      (fun u hu => ((h.enzyme u hu.1).add (h.complex u hu.1)).continuousWithinAt.mono
        Icc_subset_Ici_self)
      (fun u hu => (((h.enzyme u hu.1).add (h.complex u hu.1)).congr_deriv (by ring)).mono
        (Ici_subset_Ici.2 hu.1)) t ⟨ht, le_rfl⟩
  · refine constant_of_has_deriv_right_zero (f := fun t => s t + c t + p t) (a := 0) (b := t)
      (fun u hu => (((h.substrate u hu.1).add (h.complex u hu.1)).add
        (h.product u hu.1)).continuousWithinAt.mono Icc_subset_Ici_self)
      (fun u hu => ((((h.substrate u hu.1).add (h.complex u hu.1)).add
        (h.product u hu.1)).congr_deriv (by ring)).mono
        (Ici_subset_Ici.2 hu.1)) t ⟨ht, le_rfl⟩

/-- The Michaelis-Menten rate. -/
noncomputable def rate (Vmax Km S : ℝ) : ℝ := Vmax * S / (Km + S)

/-- Entry 18, **Michaelis-Menten, quasi-steady-state rate**: with total enzyme `e + c = e₀`, the
complex is stationary (`k₁ e S = (km + k₂) c`) exactly when the rate of product formation `k₂ c` is
`Vmax S / (Km + S)`, where `Vmax = k₂ e₀` and `Km = (km + k₂) / k₁`. -/
theorem quasi_steady_state {k₁ km k₂ e₀ S e c : ℝ} (h₁ : 0 < k₁) (hm : 0 ≤ km) (h₂ : 0 < k₂)
    (hS : 0 ≤ S) (he : e + c = e₀) :
    k₁ * e * S - (km + k₂) * c = 0 ↔ k₂ * c = rate (k₂ * e₀) ((km + k₂) / k₁) S := by
  have hp : 0 < (km + k₂) / k₁ + S := by positivity
  have hq : k₁ * ((km + k₂) / k₁ + S) = km + k₂ + k₁ * S := by field_simp
  rw [rate, eq_div_iff hp.ne', ← he]
  constructor
  · intro h
    refine mul_left_cancel₀ h₁.ne' ?_
    linear_combination (k₂ * c) * hq - k₂ * h
  · intro h
    refine mul_left_cancel₀ h₂.ne' ?_
    linear_combination (k₂ * c) * hq - k₁ * h

/-- Entry 18, **Michaelis-Menten, monotonicity and saturation**: the rate is strictly increasing in
`S ≥ 0`, stays below `Vmax`, and tends to `Vmax` as `S → ∞`. -/
theorem rate_monotone {Vmax Km : ℝ} (hV : 0 < Vmax) (hK : 0 < Km) :
    StrictMonoOn (rate Vmax Km) (Ici 0) ∧ (∀ S, 0 ≤ S → rate Vmax Km S < Vmax) ∧
      Tendsto (rate Vmax Km) atTop (𝓝 Vmax) := by
  have key : ∀ S, 0 ≤ S → rate Vmax Km S = Vmax - Vmax * Km / (Km + S) := fun S hS => by
    have : Km + S ≠ 0 := by positivity
    rw [rate]; field_simp; ring
  refine ⟨fun S hS S' hS' h => ?_, fun S hS => ?_, ?_⟩
  · rw [key S hS, key S' hS']
    have hS : 0 ≤ S := hS
    have : Vmax * Km / (Km + S') < Vmax * Km / (Km + S) :=
      div_lt_div_of_pos_left (by positivity) (by positivity) (by linarith)
    linarith
  · rw [key S hS]
    have : 0 < Vmax * Km / (Km + S) := by positivity
    linarith
  · have h1 : Tendsto (fun S => Vmax - Vmax * Km / (Km + S)) atTop (𝓝 (Vmax - 0)) :=
      tendsto_const_nhds.sub (tendsto_const_nhds.div_atTop (tendsto_atTop_add_const_left _ _ tendsto_id))
    rw [sub_zero] at h1
    exact h1.congr' (by filter_upwards [eventually_ge_atTop 0] with S hS using (key S hS).symm)

/-- Entry 18, **Michaelis-Menten, half-saturation**: the rate is `Vmax / 2` exactly at `S = Km`. -/
theorem half_saturation {Vmax Km S : ℝ} (hV : 0 < Vmax) (hK : 0 < Km) (hS : 0 ≤ S) :
    rate Vmax Km S = Vmax / 2 ↔ S = Km := by
  have hp : Km + S ≠ 0 := by positivity
  rw [rate, div_eq_div_iff hp two_ne_zero, mul_assoc, mul_right_inj' hV.ne']
  constructor <;> intro h <;> linarith

/-- Entry 18, **Michaelis-Menten, Lineweaver-Burk form**: `1/v` is affine in `1/S`, with slope
`Km / Vmax` and intercept `1 / Vmax`. -/
theorem lineweaver_burk {Vmax Km S : ℝ} (hV : 0 < Vmax) (hK : 0 < Km) (hS : 0 < S) :
    1 / rate Vmax Km S = Km / Vmax * (1 / S) + 1 / Vmax := by
  have hp : Km + S ≠ 0 := by positivity
  rw [rate]; field_simp

/-! ## Langmuir isotherm -/

/-- Entry 20, **Langmuir isotherm**: adsorption `ka p (1 - θ)` balances desorption `kd θ` exactly when
`θ = K p / (1 + K p)` with `K = ka / kd`. -/
theorem langmuir {ka kd p θ : ℝ} (ha : 0 < ka) (hd : 0 < kd) (hp : 0 ≤ p) :
    ka * p * (1 - θ) = kd * θ ↔ θ = ka / kd * p / (1 + ka / kd * p) := by
  have h : 0 < kd + ka * p := by positivity
  rw [show ka / kd * p / (1 + ka / kd * p) = ka * p / (kd + ka * p) by field_simp, eq_div_iff h.ne']
  constructor <;> intro h <;> linarith

/-- Entry 20, **Langmuir isotherm, approach to the steady state**: every solution of
`θ' = ka p (1 - θ) - kd θ` converges to the coverage `K p / (1 + K p)`. -/
theorem langmuir_tendsto {ka kd p : ℝ} (ha : 0 < ka) (hd : 0 < kd) (hp : 0 ≤ p) {θ : ℝ → ℝ}
    (h : IsSol (fun θ => ka * p * (1 - θ) - kd * θ) θ) :
    Tendsto θ atTop (𝓝 (ka / kd * p / (1 + ka / kd * p))) := by
  set q := ka / kd * p / (1 + ka / kd * p)
  have hq : ka * p * (1 - q) = kd * q := (langmuir ha hd hp).2 rfl
  have hk : 0 < ka * p + kd := by positivity
  have h1 := (first_order (ka * p + kd) (θ 0 - q) (fun t => θ t - q)).1
    ⟨fun t ht => ((h t ht).sub_const q).congr_deriv (by linear_combination hq), rfl⟩
  have h2 : Tendsto (fun t => (θ 0 - q) * Real.exp (-(ka * p + kd) * t) + q) atTop
      (𝓝 ((θ 0 - q) * 0 + q)) :=
    ((Real.tendsto_exp_atBot.comp (tendsto_id.const_mul_atTop_of_neg (by linarith))).const_mul
      _).add_const _
  rw [mul_zero, zero_add] at h2
  refine h2.congr' ?_
  filter_upwards [eventually_ge_atTop 0] with t ht
  linarith [h1 t ht]

/-- Entry 20, **competitive Langmuir isotherm**: for species `i` with pressures `p i` competing for the
same sites, all adsorption-desorption balances `ka i p i (1 - ∑ θ) = kd i θ i` hold exactly when
`θ i = K i p i / (1 + ∑ K j p j)`. -/
theorem langmuir_competitive {ι : Type*} [Fintype ι] {ka kd p θ : ι → ℝ} (ha : ∀ i, 0 < ka i)
    (hd : ∀ i, 0 < kd i) (hp : ∀ i, 0 ≤ p i) :
    (∀ i, ka i * p i * (1 - ∑ j, θ j) = kd i * θ i) ↔
      ∀ i, θ i = ka i / kd i * p i / (1 + ∑ j, ka j / kd j * p j) := by
  set Q := ∑ j, ka j / kd j * p j with hQ
  have hQ0 : 0 ≤ Q := Finset.sum_nonneg fun i _ =>
    mul_nonneg (div_nonneg (ha i).le (hd i).le) (hp i)
  have hpos : 0 < 1 + Q := by linarith
  have e : ∀ i, ka i * p i = kd i * (ka i / kd i * p i) := fun i => by
    have := (hd i).ne'; field_simp
  constructor
  · intro h
    have h1 : ∀ i, θ i = ka i / kd i * p i * (1 - ∑ j, θ j) := fun i => by
      have := h i
      rw [e i, mul_assoc, mul_right_inj' (hd i).ne'] at this
      exact this.symm
    have h2 : ∑ j, θ j = Q * (1 - ∑ j, θ j) := by
      conv_lhs => rw [Finset.sum_congr rfl fun i _ => h1 i]
      rw [← Finset.sum_mul]
    have h3 : 1 - ∑ j, θ j = 1 / (1 + Q) := by rw [eq_div_iff hpos.ne']; linarith
    intro i
    rw [h1 i, h3]; ring
  · intro h i
    have h2 : ∑ j, θ j = Q / (1 + Q) := by
      rw [Finset.sum_congr rfl fun i _ => h i, ← Finset.sum_div]
    rw [h2, h i, e i]
    field_simp
    ring

/-! ## Nernst equation -/

/-- Electrochemical potential of an ion of charge number `z`, concentration `c`, at electric
potential `φ`. -/
noncomputable def electrochemical (μ₀ R T F z c φ : ℝ) : ℝ := μ₀ + R * T * Real.log c + z * F * φ

/-- Entry 21, **Nernst equation**: the electrochemical potentials of an ion inside and outside a
membrane balance exactly when `φ_in - φ_out = (R T / (z F)) log (c_out / c_in)`. -/
theorem nernst {μ₀ R T F z ci co φi φo : ℝ} (hF : 0 < F) (hz : z ≠ 0) (hi : 0 < ci) (ho : 0 < co) :
    electrochemical μ₀ R T F z ci φi = electrochemical μ₀ R T F z co φo ↔
      φi - φo = R * T / (z * F) * Real.log (co / ci) := by
  have h : z * F ≠ 0 := mul_ne_zero hz hF.ne'
  rw [electrochemical, electrochemical, Real.log_div ho.ne' hi.ne', div_mul_eq_mul_div,
    eq_div_iff h]
  constructor <;> intro h <;> linarith

end Discipline.Kinetics
