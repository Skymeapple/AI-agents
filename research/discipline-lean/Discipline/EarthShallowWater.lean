import Discipline.PhysicsFields

/-! # Linearised shallow water equations: waves of speed `√(g H)` and conservation of energy -/

namespace Discipline.ShallowWater

open Discipline.Fields MeasureTheory Set

/-- Points `(t, x)` with time `t` and horizontal position `x = (x₀, x₁)`. -/
abbrev ST := ℝ × (Fin 2 → ℝ)

/-- The time derivative `∂f/∂t`. -/
noncomputable abbrev dt (f : ST → ℝ) : ST → ℝ := D (1, 0) f

/-- The space derivative `∂f/∂x_i`. -/
noncomputable abbrev dx (i : Fin 2) (f : ST → ℝ) : ST → ℝ := D (0, Pi.single i 1) f

/-- The shallow water equations linearised at rest over a flat bottom: gravity `g`, mean depth `H`,
surface elevation `η`, horizontal velocity `(u 0, u 1)`. -/
structure Solves (g H : ℝ) (η : ST → ℝ) (u : Fin 2 → ST → ℝ) : Prop where
  mass : ∀ p, dt η p + H * (dx 0 (u 0) p + dx 1 (u 1) p) = 0
  momentum : ∀ i p, dt (u i) p = -g * dx i η p

/-- Entry 44, **wave equation for shallow water**: for a `C²` solution of the linearised shallow water
equations the elevation satisfies `∂²η/∂t² = c² Δη` with the speed `c = √(g H)`. -/
theorem wave_equation {g H : ℝ} (hg : 0 < g) (hH : 0 < H) {η : ST → ℝ} {u : Fin 2 → ST → ℝ}
    (hη : ContDiff ℝ 2 η) (hu : ∀ i, ContDiff ℝ 2 (u i)) (h : Solves g H η u) (p : ST) :
    dt (dt η) p = √(g * H) ^ 2 * (dx 0 (dx 0 η) p + dx 1 (dx 1 η) p) := by
  rw [Real.sq_sqrt (by positivity)]
  have h1 : dt η = fun q => -H * (dx 0 (u 0) q + dx 1 (u 1) q) := funext fun q => by
    linarith [h.mass q]
  have h2 : ∀ i, dt (dx i (u i)) p = -g * dx i (dx i η) p := fun i => by
    rw [dt, dx, D_comm (hu i), show D (1, 0) (u i) = fun q => -g * dx i η q from
      funext (h.momentum i), D_const_mul (differentiable_D hη _)]
  rw [h1, dt, D_const_mul ((differentiable_D (hu 0) _).fun_add (differentiable_D (hu 1) _)),
    D_add (differentiable_D (hu 0) _) (differentiable_D (hu 1) _)]
  have h3 := h2 0
  have h4 := h2 1
  simp only [dt, dx] at h3 h4 ⊢
  rw [h3, h4]; ring

/-- Entry 44, the velocity of a `C²` solution: `∂²u_i/∂t² = g H ∂(div u)/∂x_i`. -/
theorem velocity_equation {g H : ℝ} {η : ST → ℝ} {u : Fin 2 → ST → ℝ} (hη : ContDiff ℝ 2 η)
    (hu : ∀ i, ContDiff ℝ 2 (u i)) (h : Solves g H η u) (i : Fin 2) (p : ST) :
    dt (dt (u i)) p = g * H * (dx i (dx 0 (u 0)) p + dx i (dx 1 (u 1)) p) := by
  have h1 : dt η = fun q => -H * (dx 0 (u 0) q + dx 1 (u 1) q) := funext fun q => by
    linarith [h.mass q]
  have h2 : dt (u i) = fun q => -g * dx i η q := funext (h.momentum i)
  rw [h2, dt, D_const_mul (differentiable_D hη _)]
  simp only [dx]
  rw [D_comm hη, show D (1, 0) η = _ from h1,
    D_const_mul ((differentiable_D (hu 0) _).fun_add (differentiable_D (hu 1) _)),
    D_add (differentiable_D (hu 0) _) (differentiable_D (hu 1) _)]
  ring

theorem hasDerivAt_time {f : ST → ℝ} (hf : Differentiable ℝ f) (t : ℝ) (x : Fin 2 → ℝ) :
    HasDerivAt (fun s => f (s, x)) (dt f (t, x)) t := by
  have h1 : HasDerivAt (fun s : ℝ => ((s, x) : ST)) (1, 0) t :=
    (hasDerivAt_id t).prodMk (hasDerivAt_const t x)
  exact (hf (t, x)).hasFDerivAt.comp_hasDerivAt t h1

/-- The vorticity of a `C²` solution does not depend on time. -/
theorem vorticity_const {g H : ℝ} {η : ST → ℝ} {u : Fin 2 → ST → ℝ} (hη : ContDiff ℝ 2 η)
    (hu : ∀ i, ContDiff ℝ 2 (u i)) (h : Solves g H η u) (t s : ℝ) (x : Fin 2 → ℝ) :
    dx 0 (u 1) (t, x) - dx 1 (u 0) (t, x) = dx 0 (u 1) (s, x) - dx 1 (u 0) (s, x) := by
  have h2 : ∀ i j p, dt (dx j (u i)) p = -g * dx j (dx i η) p := fun i j p => by
    rw [dt, dx, D_comm (hu i), show D (1, 0) (u i) = fun q => -g * dx i η q from
      funext (h.momentum i), D_const_mul (differentiable_D hη _)]
  have hd : ∀ t, HasDerivAt (fun t => dx 0 (u 1) (t, x) - dx 1 (u 0) (t, x)) 0 t := fun t => by
    have hdiff : ∀ i j, Differentiable ℝ (dx j (u i)) := fun i j => differentiable_D (hu i) _
    have e : ∀ i j, HasDerivAt (fun t => dx j (u i) (t, x)) (dt (dx j (u i)) (t, x)) t := fun i j =>
      hasDerivAt_time (hdiff i j) t x
    refine ((e 1 0).fun_sub (e 0 1)).congr_deriv ?_
    rw [h2, h2, dx, dx, dx, dx, D_comm hη]; ring
  exact is_const_of_deriv_eq_zero (fun t => (hd t).differentiableAt) (fun t => (hd t).deriv) t s

/-- Entry 44, **wave equation for the velocity**: for a `C²` solution that is irrotational at the time `0`
(it then is at all times) each velocity component satisfies `∂²u_i/∂t² = c² Δu_i` with `c = √(g H)`.
Without this condition the equation holds for the elevation but not for `u`: steady shear flows with
`η = 0` are solutions. -/
theorem wave_equation_velocity {g H : ℝ} (hg : 0 < g) (hH : 0 < H) {η : ST → ℝ} {u : Fin 2 → ST → ℝ}
    (hη : ContDiff ℝ 2 η) (hu : ∀ i, ContDiff ℝ 2 (u i)) (h : Solves g H η u)
    (hirr : ∀ x, dx 0 (u 1) (0, x) = dx 1 (u 0) (0, x)) (i : Fin 2) (p : ST) :
    dt (dt (u i)) p = √(g * H) ^ 2 * (dx 0 (dx 0 (u i)) p + dx 1 (dx 1 (u i)) p) := by
  have hrot : dx 0 (u 1) = dx 1 (u 0) := funext fun ⟨t, x⟩ => by
    have := vorticity_const hη hu h t 0 x
    rw [hirr x, sub_self] at this; linarith
  rw [Real.sq_sqrt (by positivity), velocity_equation hη hu h]
  simp only [dx] at hrot ⊢
  fin_cases i
  · simp only [Fin.zero_eta]
    rw [D_comm (hu 1) (0, Pi.single 0 1) (0, Pi.single 1 1), hrot]
  · simp only [Fin.mk_one]
    rw [D_comm (hu 0) (0, Pi.single 1 1) (0, Pi.single 0 1), ← hrot]

/-- A steady shear flow over an undisturbed surface solves the equations, and its velocity does not satisfy
the wave equation. -/
example (g H : ℝ) : Solves g H (fun _ => 0) ![fun p => p.2 1 ^ 2, fun _ => 0] ∧
    dt (dt fun p => p.2 1 ^ 2) 0 = 0 ∧ dx 1 (dx 1 fun p => p.2 1 ^ 2) 0 = 2 := by
  have hc : ∀ (v p : ST), HasFDerivAt (fun p : ST => p.2 1)
      ((ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin 2 => ℝ) 1).comp
        (ContinuousLinearMap.snd ℝ ℝ _)) p := fun v p =>
    ((ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin 2 => ℝ) 1).comp
        (ContinuousLinearMap.snd ℝ ℝ _)).hasFDerivAt
  have h1 : ∀ v : ST, D v (fun p : ST => p.2 1 ^ 2) = fun p => 2 * v.2 1 * p.2 1 := fun v => by
    funext p
    rw [D, ((hc v p).pow 2).fderiv]; simp; ring
  have h2 : ∀ v : ST, D v (fun p : ST => p.2 1) = fun _ => v.2 1 := fun v => by
    funext p
    rw [D, (hc v p).fderiv]; simp
  have hd : Differentiable ℝ fun p : ST => p.2 1 := fun p => (hc 0 p).differentiableAt
  refine ⟨⟨fun p => ?_, fun i p => ?_⟩, ?_, ?_⟩
  · simp [dt, dx, h1]
  · fin_cases i <;> simp [dt, dx, h1]
  · simp [dt, h1]
  · simp only [dx, h1]
    rw [D_const_mul hd, h2]; simp

/-- Entry 44, **plane waves travel at speed `√(g H)`**: for a unit vector `n` and any differentiable
profile `f`, the wave `η = f (n · x - c t)`, `u = (g / c) f (n · x - c t) n` with `c = √(g H)` solves the
linearised shallow water equations. -/
theorem plane_wave {g H : ℝ} (hg : 0 < g) (hH : 0 < H) {n : Fin 2 → ℝ} (hn : n 0 ^ 2 + n 1 ^ 2 = 1)
    {f : ℝ → ℝ} (hf : Differentiable ℝ f) :
    Solves g H (fun p => f (n 0 * p.2 0 + n 1 * p.2 1 - √(g * H) * p.1))
      (fun i p => g / √(g * H) * f (n 0 * p.2 0 + n 1 * p.2 1 - √(g * H) * p.1) * n i) := by
  set c := √(g * H) with hc
  have hc0 : 0 < c := Real.sqrt_pos.2 (by positivity)
  have hc2 : c ^ 2 = g * H := Real.sq_sqrt (by positivity)
  let φ : ST →L[ℝ] ℝ := n 0 • (ContinuousLinearMap.proj 0).comp (ContinuousLinearMap.snd ℝ ℝ _) +
    n 1 • (ContinuousLinearMap.proj 1).comp (ContinuousLinearMap.snd ℝ ℝ _) -
    c • ContinuousLinearMap.fst ℝ ℝ _
  have hφ : ∀ p : ST, n 0 * p.2 0 + n 1 * p.2 1 - c * p.1 = φ p := fun p => by simp [φ]
  simp only [hφ]
  have hdφ : Differentiable ℝ fun p : ST => f (φ p) := hf.comp φ.differentiable
  have hD : ∀ v p, D v (fun p : ST => f (φ p)) p = deriv f (φ p) * φ v := fun v p => by
    have := (hf (φ p)).hasDerivAt.comp_hasFDerivAt p φ.hasFDerivAt
    change fderiv ℝ (f ∘ φ) p v = _
    rw [this.fderiv]; simp
  have hDu : ∀ i v p, D v (fun p : ST => g / c * f (φ p) * n i) p =
      g / c * n i * (deriv f (φ p) * φ v) := fun i v p => by
    have : (fun p : ST => g / c * f (φ p) * n i) = fun p => g / c * n i * f (φ p) := by
      funext p; ring
    rw [this, D_const_mul hdφ]; simp only [hD]
  have v0 : φ (1, 0) = -c := by simp [φ]
  have v1 : φ (0, Pi.single 0 1) = n 0 := by simp [φ]
  have v2 : φ (0, Pi.single 1 1) = n 1 := by simp [φ]
  constructor
  · intro p
    rw [dt, hD, dx, hDu, dx, hDu, v0, v1, v2]
    field_simp
    linear_combination (deriv f (φ p)) * (g * H * hn - hc2)
  · intro i p
    rw [dt, hDu, dx, hD, v0]
    fin_cases i
    · simp only [Fin.zero_eta, v1]; field_simp
    · simp only [Fin.mk_one, v2]; field_simp

/-- The energy of the water (kinetic plus potential) per unit density at time `t`. -/
noncomputable def energy (g H : ℝ) (η : ST → ℝ) (u : Fin 2 → ST → ℝ) (t : ℝ) : ℝ :=
  ∫ x : Fin 2 → ℝ, (H * (u 0 (t, x) ^ 2 + u 1 (t, x) ^ 2) + g * η (t, x) ^ 2) / 2

theorem hasDerivAt_density {a b c : ℝ → ℝ} {a' b' c' t g H : ℝ} (ha : HasDerivAt a a' t)
    (hb : HasDerivAt b b' t) (hc : HasDerivAt c c' t) :
    HasDerivAt (fun s => (H * (a s ^ 2 + b s ^ 2) + g * c s ^ 2) / 2)
      (H * (a t * a' + b t * b') + g * (c t * c')) t := by
  have := ((((ha.fun_pow 2).fun_add (hb.fun_pow 2)).const_mul H).fun_add
    ((hc.fun_pow 2).const_mul g)).div_const 2
  refine this.congr_deriv ?_
  push_cast; ring

/-- The integral of a space derivative of a field with compact support in space vanishes. -/
theorem integral_dx {f : ST → ℝ} (hf : ContDiff ℝ 1 f) {t : ℝ} {K : Set (Fin 2 → ℝ)}
    (hK : IsCompact K) (h0 : ∀ x ∉ K, f (t, x) = 0) (i : Fin 2) : ∫ x, dx i f (t, x) = 0 := by
  have hft : ContDiff ℝ 1 fun x => f (t, x) := hf.comp (contDiff_const.prodMk contDiff_id)
  have hc : HasCompactSupport fun x => f (t, x) := HasCompactSupport.intro hK h0
  have hd : ∀ x, dx i f (t, x) = fderiv ℝ (fun x => f (t, x)) x (Pi.single i 1) := fun x => by
    have h1 : HasFDerivAt (fun x : Fin 2 → ℝ => ((t, x) : ST)) (ContinuousLinearMap.inr ℝ ℝ _) x :=
      hasFDerivAt_prodMk_right t x
    have := ((hf.differentiable one_ne_zero) (t, x)).hasFDerivAt.comp x h1
    change _ = fderiv ℝ (f ∘ fun x => (t, x)) x _
    rw [this.fderiv]; simp [D]
  have hi : Integrable fun x => fderiv ℝ (fun x => f (t, x)) x (Pi.single i 1) :=
    ((hft.continuous_fderiv one_ne_zero).clm_apply continuous_const).integrable_of_hasCompactSupport
      (hc.fderiv_apply ℝ _)
  have := integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable (μ := volume) (f := fun _ => (1 : ℝ))
    (g := fun x => f (t, x)) (v := Pi.single i (1 : ℝ)) (by simp) (by simpa using hi)
    (by simpa using hft.continuous.integrable_of_hasCompactSupport hc) (fun _ _ => by fun_prop)
    (fun x _ => hft.differentiable one_ne_zero x)
  simpa [hd] using this

/-- Differentiation under the integral for integrands that vanish outside a fixed compact set. -/
theorem hasDerivAt_integral {e e' : ℝ → (Fin 2 → ℝ) → ℝ} (hec : Continuous (Function.uncurry e))
    (hec' : Continuous (Function.uncurry e')) (hder : ∀ s x, HasDerivAt (fun s => e s x) (e' s x) s)
    {K : Set (Fin 2 → ℝ)} (hK : IsCompact K) {t : ℝ}
    (h0 : ∀ s ∈ Metric.ball t 1, ∀ x ∉ K, e s x = 0 ∧ e' s x = 0) :
    HasDerivAt (fun s => ∫ x, e s x) (∫ x, e' t x) t := by
  have hc1 : ∀ s, Continuous (e s) := fun s => hec.comp (Continuous.prodMk_right s)
  have hc2 : ∀ s, Continuous (e' s) := fun s => hec'.comp (Continuous.prodMk_right s)
  obtain ⟨C, hC⟩ := ((isCompact_closedBall t 1).prod hK).exists_bound_of_continuousOn
    hec'.continuousOn
  have ht := Metric.mem_ball_self (x := t) one_pos
  have hi1 : Integrable (e t) := (hc1 t).integrable_of_hasCompactSupport
    (HasCompactSupport.intro hK fun x hx => (h0 t ht x hx).1)
  refine (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := volume) (F := e)
    (F' := e') (x₀ := t) (bound := K.indicator fun _ => C) (Metric.ball_mem_nhds t one_pos)
    (.of_forall fun s => (hc1 s).aestronglyMeasurable) hi1 (hc2 t).aestronglyMeasurable
    (.of_forall fun x s hs => ?_) ((integrable_indicator_iff hK.measurableSet).2
      (integrableOn_const hK.measure_lt_top.ne)) (.of_forall fun x s _ => hder s x)).2
  by_cases hx : x ∈ K
  · rw [indicator_of_mem hx]
    exact hC (s, x) ⟨Metric.ball_subset_closedBall hs, hx⟩
  · rw [indicator_of_notMem hx, (h0 s hs x hx).2, norm_zero]

/-- Entry 44, **conservation of energy for shallow water**: for a `C¹` solution that vanishes, on every
bounded time interval, outside some compact set of positions, the energy
`½ ∫ (H |u|² + g η²) dx` does not depend on time. -/
theorem energy_conserved {g H : ℝ} {η : ST → ℝ} {u : Fin 2 → ST → ℝ}
    (hη : ContDiff ℝ 1 η) (hu : ∀ i, ContDiff ℝ 1 (u i)) (h : Solves g H η u)
    (hsupp : ∀ T : ℝ, ∃ K : Set (Fin 2 → ℝ), IsCompact K ∧ ∀ t, |t| ≤ T → ∀ x ∉ K,
      η (t, x) = 0 ∧ ∀ i, u i (t, x) = 0) (t s : ℝ) :
    energy g H η u t = energy g H η u s := by
  have hηd := hη.differentiable one_ne_zero
  have hud := fun i => (hu i).differentiable one_ne_zero
  have hDc : ∀ {f : ST → ℝ}, ContDiff ℝ 1 f → ∀ v, Continuous (D v f) := fun hf v =>
    (hf.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have key : ∀ t, HasDerivAt (energy g H η u) 0 t := by
    intro t
    obtain ⟨K, hK, h0⟩ := hsupp (|t| + 1)
    set e : ℝ → (Fin 2 → ℝ) → ℝ := fun t x =>
      (H * (u 0 (t, x) ^ 2 + u 1 (t, x) ^ 2) + g * η (t, x) ^ 2) / 2 with he
    set e' : ℝ → (Fin 2 → ℝ) → ℝ := fun t x => H * (u 0 (t, x) * dt (u 0) (t, x) +
      u 1 (t, x) * dt (u 1) (t, x)) + g * (η (t, x) * dt η (t, x)) with he'
    have hec : Continuous (Function.uncurry e) := by
      have h1 := hη.continuous
      have h2 := fun i => (hu i).continuous
      simp only [he, Function.uncurry_def]; fun_prop
    have hec' : Continuous (Function.uncurry e') := by
      have h1 := hη.continuous
      have h2 := fun i => (hu i).continuous
      have h3 := hDc hη (1, 0)
      have h4 := fun i => hDc (hu i) (1, 0)
      simp only [he', Function.uncurry_def, dt]; fun_prop
    have hball : ∀ s ∈ Metric.ball t 1, |s| ≤ |t| + 1 := fun s hs => by
      rw [Metric.mem_ball, Real.dist_eq] at hs
      linarith [abs_sub_abs_le_abs_sub s t]
    have hder : ∀ s x, HasDerivAt (fun s => e s x) (e' s x) s := fun s x =>
      hasDerivAt_density (hasDerivAt_time (hud 0) s x) (hasDerivAt_time (hud 1) s x)
        (hasDerivAt_time hηd s x)
    have hmain := hasDerivAt_integral hec hec' hder hK (t := t) fun s hs x hx => by
      simp [he, he', h0 s (hball s hs) x hx]
    have hint : ∀ {f : (Fin 2 → ℝ) → ℝ}, Continuous f → (∀ x ∉ K, f x = 0) → Integrable f :=
      fun hf h => hf.integrable_of_hasCompactSupport (HasCompactSupport.intro hK h)
    refine hmain.congr_deriv ?_
    -- the time derivative of the energy density is minus the divergence of the flux `g H η u`
    have hflux : ∀ i, Differentiable ℝ fun p => η p * u i p := fun i => hηd.fun_mul (hud i)
    have h1 : ∀ x, e' t x = -(g * H) * (dx 0 (fun p => η p * u 0 p) (t, x) +
        dx 1 (fun p => η p * u 1 p) (t, x)) := fun x => by
      have hm := h.mass (t, x)
      rw [dx, D_mul hηd (hud 0), dx, D_mul hηd (hud 1)]
      simp only [he', h.momentum]
      linear_combination g * η (t, x) * hm
    have hfi : ∀ i, Integrable fun x => dx i (fun p => η p * u i p) (t, x) := fun i => by
      rw [dx, D_mul hηd (hud i)]
      have h1 := hη.continuous
      have h2 := (hu i).continuous
      have h3 := hDc hη (0, Pi.single i 1)
      have h4 := hDc (hu i) (0, Pi.single i 1)
      exact hint (by fun_prop) fun x hx => by simp [h0 t (by linarith) x hx]
    simp only [h1]
    rw [integral_const_mul, integral_add (hfi 0) (hfi 1),
      integral_dx (hη.mul (hu 0)) hK fun x hx => by simp [h0 t (by linarith) x hx],
      integral_dx (hη.mul (hu 1)) hK fun x hx => by simp [h0 t (by linarith) x hx]]
    simp
  exact is_const_of_deriv_eq_zero (fun t => (key t).differentiableAt) (fun t => (key t).deriv) t s

end Discipline.ShallowWater
