import Undergrad.ODEStability

/-! # Instability of equilibria (82) -/

namespace Undergrad.ODE

open Set Filter Topology Metric NormedSpace MeasureTheory

section Complex

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℂ W] [FiniteDimensional ℂ W]

/-- Spectral splitting: a projection `P`, commuting with `B`, onto the generalized eigenspaces with
`Re μ > 0`, along those with `Re μ ≤ 0`, and the corresponding growth rates. -/
theorem splitting (B : W →L[ℂ] W) : ∃ P : W →L[ℂ] W, ∃ c > 0, ∃ C > 0, Commute P B ∧
    (∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) * (1 - P)‖ ≤ C * Real.exp (c / 3 * t)) ∧
    (∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • -B) * P‖ ≤ C * Real.exp (-c * t)) ∧
    ∀ (μ : ℂ) v, 0 < μ.re → B v = μ • v → P v = v := by
  let G := Module.End.maxGenEigenspace (B : W →ₗ[ℂ] W)
  let Sp : Submodule ℂ W := ⨆ μ ∈ {μ : ℂ | 0 < μ.re}, G μ
  let Sm : Submodule ℂ W := ⨆ μ ∈ {μ : ℂ | μ.re ≤ 0}, G μ
  have hcompl : IsCompl Sp Sm := by
    constructor
    · refine (Module.End.independent_maxGenEigenspace (B : W →ₗ[ℂ] W)).disjoint_biSup_biSup ?_
      rw [Set.disjoint_left]
      intro μ h1 h2
      exact absurd (show 0 < μ.re from h1) (not_lt.2 (show μ.re ≤ 0 from h2))
    · rw [codisjoint_iff, eq_top_iff, ← Module.End.iSup_maxGenEigenspace_eq_top (B : W →ₗ[ℂ] W)]
      refine iSup_le fun μ => ?_
      rcases lt_or_ge 0 μ.re with h | h
      · exact (le_biSup G (show μ ∈ {μ : ℂ | 0 < μ.re} from h)).trans le_sup_left
      · exact (le_biSup G (show μ ∈ {μ : ℂ | μ.re ≤ 0} from h)).trans le_sup_right
  have hGB : ∀ μ, ∀ v ∈ G μ, B v ∈ G μ := fun μ v hv =>
    Module.End.mapsTo_maxGenEigenspace_of_comm (Commute.refl (B : W →ₗ[ℂ] W)) μ hv
  have hinv : ∀ S : Set ℂ, ∀ v ∈ (⨆ μ ∈ S, G μ : Submodule ℂ W), B v ∈ (⨆ μ ∈ S, G μ : Submodule ℂ W) := by
    intro S
    have : (⨆ μ ∈ S, G μ : Submodule ℂ W) ≤
        (⨆ μ ∈ S, G μ : Submodule ℂ W).comap (B : W →ₗ[ℂ] W) :=
      iSup₂_le fun μ hμ v hv => (le_biSup G hμ) (hGB μ v hv)
    exact this
  let P : W →L[ℂ] W := LinearMap.toContinuousLinearMap (Sp.projection Sm hcompl)
  have hPp : ∀ v ∈ Sp, P v = v := fun v hv => (Submodule.projection_eq_self_iff hcompl v).2 hv
  have hPm : ∀ v ∈ Sm, P v = 0 := fun v hv => (Submodule.projection_apply_eq_zero_iff hcompl).2 hv
  have hPr : ∀ v, P v ∈ Sp := fun v => Submodule.projection_apply_mem hcompl v
  have hPk : ∀ v, v - P v ∈ Sm := fun v => by
    rw [← Submodule.projection_apply_eq_zero_iff hcompl]
    change P (v - P v) = 0
    rw [map_sub, hPp _ (hPr v), sub_self]
  have hcomm : Commute P B := by
    ext v
    change P (B v) = B (P v)
    have h1 : B v = B (P v) + B (v - P v) := by rw [← map_add]; congr 1; abel
    rw [h1, map_add, hPp _ (hinv _ _ (hPr v)), hPm _ (hinv _ _ (hPk v)), add_zero]
  -- a gap above zero
  obtain ⟨c, hc, hgap⟩ : ∃ c > 0, ∀ μ, Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ → 0 < μ.re →
      c < μ.re := by
    have hfin : {μ : ℂ | Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ}.Finite := by
      have := Module.End.finite_hasEigenvalue (B : W →ₗ[ℂ] W)
      exact this
    have h1 : ∀ᶠ a : ℝ in 𝓝[>] 0, ∀ μ ∈ {μ : ℂ | Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ},
        0 < μ.re → a < μ.re := by
      rw [eventually_all_finite hfin]
      intro μ _
      by_cases h : 0 < μ.re
      · filter_upwards [nhdsWithin_le_nhds (gt_mem_nhds h)] with a ha _ using ha
      · exact Eventually.of_forall fun _ h' => absurd h' h
    obtain ⟨a, h2, h3⟩ := (h1.and self_mem_nhdsWithin).exists
    exact ⟨a, h3, h2⟩
  have hgm : Sm ≤ growthSpace B (c / 3) := iSup₂_le fun μ hμ v hv => by
    obtain ⟨n, hn⟩ := maxGen_pow B hv
    exact exp_growth_genEigen B hn (lt_of_le_of_lt hμ (by positivity))
  have hgp : Sp ≤ growthSpace (-B) (-c) := iSup₂_le fun μ hμ v hv => by
    obtain ⟨n, hn⟩ := maxGen_pow B hv
    by_cases hv0 : v = 0
    · rw [hv0]; exact zero_mem _
    have h1 := hgap μ (eigenvalue_of_pow B hv0 hn) hμ
    refine exp_growth_genEigen (-B) (μ := -μ) (n := n) ?_ (by simpa using h1)
    have h2 : -B - (-μ) • (1 : W →L[ℂ] W) = -(B - μ • 1) := by rw [neg_smul]; abel
    rw [h2, neg_pow]
    change ((-1 : W →L[ℂ] W) ^ n) (((B - μ • 1) ^ n) v) = 0
    rw [hn, map_zero]
  obtain ⟨C₁, hC₁, h1⟩ := exp_growth_uniform B (1 - P) (ρ := c / 3) fun v => hgm (hPk v)
  obtain ⟨C₂, hC₂, h2⟩ := exp_growth_uniform (-B) P (ρ := -c) fun v => hgp (hPr v)
  refine ⟨P, c, hc, max C₁ C₂, by positivity, hcomm,
    fun t ht => (h1 t ht).trans (by gcongr; exact le_max_left _ _),
    fun t ht => (h2 t ht).trans (by gcongr; exact le_max_right _ _), fun μ v hμ hv => hPp v ?_⟩
  refine (le_biSup G (show μ ∈ {μ : ℂ | 0 < μ.re} from hμ)) ?_
  exact (Module.End.mem_maxGenEigenspace _ _ _).2 ⟨1, by
    rw [pow_one]; exact sub_eq_zero.2 hv⟩

theorem integral_exp_const_mul {k : ℝ} (hk : k ≠ 0) (a b : ℝ) :
    ∫ s in a..b, Real.exp (k * s) = (Real.exp (k * b) - Real.exp (k * a)) / k := by
  have h : ∀ s ∈ uIcc a b, HasDerivAt (fun s => Real.exp (k * s) / k) (Real.exp (k * s)) s :=
    fun s _ => by
      have := (((hasDerivAt_id s).const_mul k).exp).div_const k
      refine this.congr_deriv ?_
      simp [hk]
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt h
    ((by fun_prop : Continuous fun s : ℝ => Real.exp (k * s)).intervalIntegrable _ _)]
  ring

/-- A bounded function satisfying Duhamel's formula with a small perturbation, and starting in the
unstable space, vanishes at the start. -/
theorem bounded_zero {B P : W →L[ℂ] W} {c C η r : ℝ} (hc : 0 < c) (hC : 0 < C) (hη : 0 ≤ η)
    (hcomm : Commute P B)
    (hm : ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) * (1 - P)‖ ≤ C * Real.exp (c / 3 * t))
    (hp : ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • -B) * P‖ ≤ C * Real.exp (-c * t))
    (hsmall : 2 * (C * η / (c / 3)) ≤ 1 / 2) {y g : ℝ → W} (hg : ContinuousOn g (Ici 0))
    (hD : ∀ a, 0 ≤ a → ∀ t, 0 ≤ t → y t = exp (((t - a : ℝ) : ℂ) • B) (y a) +
      ∫ s in a..t, exp (((t - s : ℝ) : ℂ) • B) (g s))
    (hgy : ∀ t, 0 ≤ t → ‖g t‖ ≤ η * ‖y t‖) (hy : ∀ t, 0 ≤ t → ‖y t‖ ≤ r) (hP : P (y 0) = y 0) :
    y 0 = 0 := by
  haveI : CompleteSpace W := FiniteDimensional.complete ℂ W
  have hr : 0 ≤ r := (norm_nonneg _).trans (hy 0 le_rfl)
  have hcexp : ∀ t : ℝ, Commute P (exp ((t : ℂ) • B)) := fun t => (hcomm.smul_right _).exp_right
  have hexpc : Continuous fun t : ℝ => exp ((t : ℂ) • B) := by
    letI : NormedAlgebra ℚ (W →L[ℂ] W) := NormedAlgebra.restrictScalars ℚ ℂ _
    exact exp_continuous.comp (by fun_prop)
  have hint : ∀ a, 0 ≤ a → ∀ t, 0 ≤ t → IntervalIntegrable
      (fun s => exp (((t - s : ℝ) : ℂ) • B) (g s)) volume a t := fun a ha t ht => by
    refine ContinuousOn.intervalIntegrable ?_
    have h1 : uIcc a t ⊆ Ici 0 := fun s hs => (le_min ha ht).trans hs.1
    exact (hexpc.comp (by fun_prop : Continuous fun s : ℝ => t - s)).continuousOn.clm_apply
      (hg.mono h1)
  -- Duhamel's formula after applying a map that commutes with the flow
  have hQ : ∀ Q : W →L[ℂ] W, (∀ t : ℝ, Commute Q (exp ((t : ℂ) • B))) → ∀ a, 0 ≤ a → ∀ t, 0 ≤ t →
      Q (y t) = exp (((t - a : ℝ) : ℂ) • B) (Q (y a)) +
        ∫ s in a..t, (exp (((t - s : ℝ) : ℂ) • B) * Q) (g s) := fun Q hQ a ha t ht => by
    rw [hD a ha t ht, map_add, ← ContinuousLinearMap.intervalIntegral_comp_comm _ (hint a ha t ht)]
    congr 1
    · exact congrArg (fun T : W →L[ℂ] W => T (y a)) (hQ (t - a)).eq
    · refine intervalIntegral.integral_congr fun s _ => ?_
      exact congrArg (fun T : W →L[ℂ] W => T (g s)) (hQ (t - s)).eq
  have hp' : ∀ t : ℝ, t ≤ 0 → ‖exp ((t : ℂ) • B) * P‖ ≤ C * Real.exp (c * t) := fun t ht => by
    have := hp (-t) (by linarith)
    rw [show ((-t : ℝ) : ℂ) • -B = (t : ℂ) • B by push_cast; rw [smul_neg, neg_smul, neg_neg],
      show -c * -t = c * t by ring] at this
    exact this
  set L := C * η / (c / 3) with hL
  have hL0 : 0 ≤ L := by positivity
  have step : ∀ M, 0 ≤ M → (∀ t, 0 ≤ t → ‖y t‖ ≤ M * Real.exp (2 * c / 3 * t)) →
      ∀ t, 0 ≤ t → ‖y t‖ ≤ M / 2 * Real.exp (2 * c / 3 * t) := by
    intro M hM hyM t ht
    have hgM : ∀ s, 0 ≤ s → ‖g s‖ ≤ η * (M * Real.exp (2 * c / 3 * s)) := fun s hs =>
      (hgy s hs).trans (mul_le_mul_of_nonneg_left (hyM s hs) hη)
    -- the part in the centre-stable space
    have hminus : ‖(1 - P) (y t)‖ ≤ L * M * Real.exp (2 * c / 3 * t) := by
      rw [hQ (1 - P) (fun t => (Commute.one_left _).sub_left (hcexp t)) 0 le_rfl t ht]
      have h0 : (1 - P) (y 0) = 0 := by change y 0 - P (y 0) = 0; rw [hP, sub_self]
      rw [h0, map_zero, zero_add]
      have h1 : ‖∫ s in (0 : ℝ)..t, (exp (((t - s : ℝ) : ℂ) • B) * (1 - P)) (g s)‖ ≤
          ∫ s in (0 : ℝ)..t, C * η * M * Real.exp (c / 3 * t) * Real.exp (c / 3 * s) := by
        refine intervalIntegral.norm_integral_le_of_norm_le ht
          (Eventually.of_forall fun s hs => ?_)
          ((by fun_prop : Continuous fun s : ℝ => C * η * M * Real.exp (c / 3 * t) *
            Real.exp (c / 3 * s)).intervalIntegrable _ _)
        calc _ ≤ ‖exp (((t - s : ℝ) : ℂ) • B) * (1 - P)‖ * ‖g s‖ :=
              ContinuousLinearMap.le_opNorm _ _
          _ ≤ (C * Real.exp (c / 3 * (t - s))) * (η * (M * Real.exp (2 * c / 3 * s))) := by
              gcongr
              exacts [hm _ (by linarith [hs.2]), hgM s hs.1.le]
          _ = C * η * M * (Real.exp (c / 3 * (t - s)) * Real.exp (2 * c / 3 * s)) := by ring
          _ = C * η * M * (Real.exp (c / 3 * t) * Real.exp (c / 3 * s)) := by
              rw [← Real.exp_add, ← Real.exp_add]; congr 2; ring
          _ = _ := by ring
      refine h1.trans ?_
      rw [intervalIntegral.integral_const_mul, integral_exp_const_mul (by positivity)]
      calc _ ≤ C * η * M * Real.exp (c / 3 * t) * (Real.exp (c / 3 * t) / (c / 3)) := by
            gcongr; linarith [Real.exp_pos (c / 3 * 0)]
        _ = L * M * (Real.exp (c / 3 * t) * Real.exp (c / 3 * t)) := by rw [hL]; ring
        _ = _ := by rw [← Real.exp_add]; congr 2; ring
    -- the part in the unstable space, from a later time `T`
    have hplusT : ∀ T, t ≤ T →
        ‖P (y t)‖ ≤ C * r * Real.exp (c * (t - T)) + L * M * Real.exp (2 * c / 3 * t) := by
      intro T hT
      have hPP := hQ P hcexp T (ht.trans hT) t ht
      have h0 : exp (((t - T : ℝ) : ℂ) • B) (P (y T)) =
        (exp (((t - T : ℝ) : ℂ) • B) * P) (y T) := rfl
      rw [hPP, h0]
      refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
      · calc _ ≤ ‖exp (((t - T : ℝ) : ℂ) • B) * P‖ * ‖y T‖ := ContinuousLinearMap.le_opNorm _ _
          _ ≤ (C * Real.exp (c * (t - T))) * r := by
              gcongr
              exacts [hp' _ (by linarith), hy T (ht.trans hT)]
          _ = _ := by ring
      · rw [intervalIntegral.integral_symm, norm_neg]
        have h1 : ‖∫ s in t..T, (exp (((t - s : ℝ) : ℂ) • B) * P) (g s)‖ ≤
            ∫ s in t..T, C * η * M * Real.exp (c * t) * Real.exp (-(c / 3) * s) := by
          refine intervalIntegral.norm_integral_le_of_norm_le hT
            (Eventually.of_forall fun s hs => ?_)
            ((by fun_prop : Continuous fun s : ℝ => C * η * M * Real.exp (c * t) *
              Real.exp (-(c / 3) * s)).intervalIntegrable _ _)
          calc _ ≤ ‖exp (((t - s : ℝ) : ℂ) • B) * P‖ * ‖g s‖ :=
                ContinuousLinearMap.le_opNorm _ _
            _ ≤ (C * Real.exp (c * (t - s))) * (η * (M * Real.exp (2 * c / 3 * s))) := by
                gcongr
                exacts [hp' _ (by linarith [hs.1]), hgM s (ht.trans hs.1.le)]
            _ = C * η * M * (Real.exp (c * (t - s)) * Real.exp (2 * c / 3 * s)) := by ring
            _ = C * η * M * (Real.exp (c * t) * Real.exp (-(c / 3) * s)) := by
                rw [← Real.exp_add, ← Real.exp_add]; congr 2; ring
            _ = _ := by ring
        refine h1.trans ?_
        rw [intervalIntegral.integral_const_mul,
          integral_exp_const_mul (neg_neg_of_pos (by positivity)).ne]
        calc _ = C * η * M * Real.exp (c * t) *
              ((Real.exp (-(c / 3) * t) - Real.exp (-(c / 3) * T)) / (c / 3)) := by
              rw [div_neg, ← neg_div, neg_sub]
          _ ≤ C * η * M * Real.exp (c * t) * (Real.exp (-(c / 3) * t) / (c / 3)) := by
              gcongr; linarith [Real.exp_pos (-(c / 3) * T)]
          _ = L * M * (Real.exp (c * t) * Real.exp (-(c / 3) * t)) := by rw [hL]; ring
          _ = _ := by rw [← Real.exp_add]; congr 2; ring
    have hplus : ‖P (y t)‖ ≤ L * M * Real.exp (2 * c / 3 * t) := by
      have hlim : Tendsto (fun T : ℝ => C * r * Real.exp (c * (t - T)) +
          L * M * Real.exp (2 * c / 3 * t)) atTop (𝓝 (C * r * 0 + L * M * Real.exp (2 * c / 3 * t))) := by
        refine (Tendsto.const_mul _ (Real.tendsto_exp_atBot.comp ?_)).add_const _
        have h1 : Tendsto (fun T : ℝ => t - T) atTop atBot := by
          simpa only [sub_eq_add_neg] using tendsto_const_nhds.add_atBot tendsto_neg_atTop_atBot
        exact h1.const_mul_atBot hc
      have := ge_of_tendsto hlim ((eventually_ge_atTop t).mono hplusT)
      simpa using this
    have hsum : y t = (1 - P) (y t) + P (y t) := by
      change y t = y t - P (y t) + P (y t); abel
    calc ‖y t‖ ≤ ‖(1 - P) (y t)‖ + ‖P (y t)‖ := (congrArg norm hsum).trans_le (norm_add_le _ _)
      _ ≤ 2 * L * (M * Real.exp (2 * c / 3 * t)) := by linarith
      _ ≤ 1 / 2 * (M * Real.exp (2 * c / 3 * t)) := by gcongr
      _ = _ := by ring
  have hall : ∀ n : ℕ, ∀ t, 0 ≤ t → ‖y t‖ ≤ r / 2 ^ n * Real.exp (2 * c / 3 * t) := fun n => by
    induction n with
    | zero =>
      intro t ht
      have : 1 ≤ Real.exp (2 * c / 3 * t) := Real.one_le_exp (by positivity)
      rw [pow_zero, div_one]
      exact (hy t ht).trans (le_mul_of_one_le_right hr this)
    | succ n ih =>
      intro t ht
      have := step _ (by positivity) ih t ht
      rwa [div_div, ← pow_succ] at this
  have hlim : Tendsto (fun n : ℕ => r / 2 ^ n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_pow_atTop_atTop_of_one_lt one_lt_two)
  have h0 : ‖y 0‖ ≤ 0 := ge_of_tendsto' hlim fun n => by simpa using hall n 0 le_rfl
  exact norm_le_zero_iff.1 h0

end Complex

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

theorem cplx_star (A : E →L[ℝ] E) (w : Fin (Module.finrank ℝ E) → ℂ) :
    cplx E A (star w) = star (cplx E A w) := by
  rw [cplx_apply, cplx_apply]
  funext i
  simp [Matrix.mulVec, dotProduct]

/-- Auxiliary form of `linearisation_unstable`, without existence of the solutions. -/
theorem linearisation_unstable_aux {f : E → E} {Ω : Set E} (hf : Field (fun _ => f) (univ ×ˢ Ω))
    {p : E} (hfp : f p = 0) {A : E →L[ℝ] E} (hA : HasFDerivAt f A p)
    {μ : ℂ} (hμ : Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0) (hre : 0 < μ.re) :
    ∃ ε > 0, ∀ δ > 0, ∃ x₀, ‖x₀ - p‖ < δ ∧ ∀ J γ, AMax f Ω 0 x₀ J γ →
      ¬ (Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → ‖γ t - p‖ ≤ ε) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  set B := cplx E A with hB
  obtain ⟨P, c, hc, C, hC, hcomm, hm, hp, hPe⟩ := splitting B
  -- a real vector in the unstable space
  obtain ⟨x₁, hx₁, hPx₁⟩ : ∃ x₁ : E, x₁ ≠ 0 ∧ P (toC E x₁) = toC E x₁ := by
    obtain ⟨v, hv⟩ := ((cplx_eigenvalue A).2 hμ).exists_hasEigenvector
    have hv1 : B v = μ • v := hv.apply_eq_smul
    have key : ∀ w, B w = μ • w → ∃ x : E, P (toC E x) = toC E x ∧
        ∀ i, toC E x i = ((w i).re : ℂ) := fun w hw => by
      let x : E := (Module.finBasis ℝ E).equivFun.symm fun i => (w i).re
      have hx : ∀ i, toC E x i = ((w i).re : ℂ) := fun i => by
        have h3 := congrFun ((Module.finBasis ℝ E).equivFun.apply_symm_apply fun i => (w i).re) i
        exact congrArg Complex.ofReal h3
      have h1 : toC E x = (1 / 2 : ℂ) • (w + star w) := by
        funext i
        rw [hx, Complex.re_eq_add_conj]
        change _ = (1 / 2 : ℂ) * (w i + (starRingEnd ℂ) (w i))
        ring
      have h2 : B (star w) = (starRingEnd ℂ μ) • star w := by
        rw [hB, cplx_star, ← hB, hw, star_smul]; rfl
      refine ⟨x, ?_, hx⟩
      rw [h1, map_smul, map_add, hPe μ w hre hw, hPe _ (star w) (by simpa using hre) h2]
    obtain ⟨a, ha, ha'⟩ := key v hv1
    obtain ⟨b, hb, hb'⟩ := key (Complex.I • v) (by rw [map_smul, hv1, smul_comm])
    by_cases ha0 : a = 0
    · by_cases hb0 : b = 0
      · exfalso
        apply hv.2
        funext i
        have h1 := ha' i
        have h2 := hb' i
        rw [ha0, map_zero] at h1
        rw [hb0, map_zero] at h2
        refine Complex.ext ?_ ?_
        · simpa using h1.symm
        · simpa using h2.symm
      · exact ⟨b, hb0, hb⟩
    · exact ⟨a, ha0, ha⟩
  -- comparison of the two norms
  let ιL : E →L[ℝ] (Fin (Module.finrank ℝ E) → ℂ) := LinearMap.toContinuousLinearMap (toC E)
  have hι : ∀ x, ιL x = toC E x := fun _ => rfl
  obtain ⟨K, hK, hK'⟩ := (toC E).exists_antilipschitzWith (LinearMap.ker_eq_bot.2 toC_injective)
  have hKx : ∀ x, ‖x‖ ≤ K * ‖toC E x‖ := fun x => by
    simpa using hK'.le_mul_dist x 0
  set N := ‖ιL‖ + 1 with hN
  have hN0 : 0 < N := by positivity
  have hNx : ∀ x, ‖toC E x‖ ≤ N * ‖x‖ := fun x => by
    rw [← hι]; exact (ιL.le_opNorm x).trans (by gcongr; linarith)
  have hK0 : (0 : ℝ) < K := by exact_mod_cast hK
  -- the size of the perturbation
  set η := c / (12 * C * N * K) with hη
  have hη0 : 0 < η := by positivity
  obtain ⟨r, hr, hrem⟩ : ∃ r > 0, ∀ x ∈ ball p r, ‖f x - A (x - p)‖ ≤ η * ‖x - p‖ := by
    have h1 := (hasFDerivAt_iff_isLittleO.1 hA).def hη0
    obtain ⟨r, hr, h2⟩ := Metric.eventually_nhds_iff_ball.1 h1
    exact ⟨r, hr, fun x hx => by simpa [hfp] using h2 x hx⟩
  refine ⟨r / 2, by positivity, fun δ hδ => ?_⟩
  have hx₁' : 0 < ‖x₁‖ := norm_pos_iff.2 hx₁
  set σ := δ / (2 * ‖x₁‖) with hσ
  have hσ0 : 0 < σ := by positivity
  refine ⟨p + σ • x₁, ?_, fun J γ h ⟨hJ, hstay⟩ => ?_⟩
  · rw [add_sub_cancel_left, norm_smul, Real.norm_of_nonneg hσ0.le, hσ]
    have : δ / (2 * ‖x₁‖) * ‖x₁‖ = δ / 2 := by field_simp
    rw [this]; linarith
  have hγc : ContinuousOn γ J := fun t ht => (h.1.continuousAt ht).continuousWithinAt
  have hfc : ContinuousOn f Ω := by
    have := hf.cont.comp (f := fun x : E => ((0 : ℝ), x)) (s := Ω) (by fun_prop)
      fun x hx => ⟨mem_univ _, hx⟩
    exact this
  have hgc : ContinuousOn (fun t => f (γ t) - A (γ t - p)) J :=
    (hfc.comp hγc fun t ht => (h.1.graph t ht).2).sub
      (A.continuous.comp_continuousOn (hγc.sub continuousOn_const))
  have hexpc : Continuous fun t : ℝ => exp (t • A) := by
    letI : NormedAlgebra ℚ (E →L[ℝ] E) := NormedAlgebra.restrictScalars ℚ ℝ _
    exact exp_continuous.comp (by fun_prop)
  have hzero := bounded_zero (B := B) (P := P) (r := N * (r / 2)) (η := N * η * K)
    (y := fun t => toC E (γ t - p)) (g := fun t => toC E (f (γ t) - A (γ t - p))) hc hC
    (by positivity) hcomm hm hp
    (by rw [hη]; apply le_of_eq; field_simp; norm_num)
    (ιL.continuous.comp_continuousOn (hgc.mono hJ))
    (fun a ha t ht => by
      have hduh := (constant_coeff A h.1.isOpen h.1.conn hgc (hJ ha) (γ a - p)
        (fun t => γ t - p)).1 ⟨rfl, fun t ht => by
          refine ((h.1.deriv t ht).sub_const p).congr_deriv ?_
          abel⟩ t (hJ ht)
      have hint : IntervalIntegrable (fun s => exp ((t - s) • A) (f (γ s) - A (γ s - p)))
          volume a t := by
        refine ContinuousOn.intervalIntegrable ?_
        exact (hexpc.comp (by fun_prop : Continuous fun s : ℝ => t - s)).continuousOn.clm_apply
          (hgc.mono (h.1.conn.uIcc_subset (hJ ha) (hJ ht)))
      have h1 : ∀ (s : ℝ) (x : E), ιL (exp (s • A) x) = exp ((s : ℂ) • B) (toC E x) :=
        fun s x => by rw [hι, ← cplx_toC, cplx_exp]
      change ιL (γ t - p) = _
      rw [show γ t - p = _ from hduh, map_add, ← ContinuousLinearMap.intervalIntegral_comp_comm _ hint,
        h1]
      congr 1
      exact intervalIntegral.integral_congr fun s _ => h1 _ _)
    (fun t ht => by
      have h1 := hrem (γ t) (by
        rw [mem_ball, dist_eq_norm]; exact (hstay t ht).trans_lt (by linarith))
      calc _ ≤ N * ‖f (γ t) - A (γ t - p)‖ := hNx _
        _ ≤ N * (η * (K * ‖toC E (γ t - p)‖)) := by
            gcongr
            exact h1.trans (mul_le_mul_of_nonneg_left (hKx _) hη0.le)
        _ = _ := by ring)
    (fun t ht => (hNx _).trans (by gcongr; exact hstay t ht))
    (by simp only [h.1.init, add_sub_cancel_left, map_smul]
        rw [show P (σ • toC E x₁) = σ • P (toC E x₁) from
          (P.restrictScalars ℝ).map_smul σ _, hPx₁])
  simp only [h.1.init, add_sub_cancel_left] at hzero
  have h2 : σ • x₁ = 0 := toC_injective (by rw [hzero, map_zero])
  rcases smul_eq_zero.1 h2 with h3 | h3
  exacts [hσ0.ne' h3, hx₁ h3]

/-- Entry 82, **the linearisation theorem for instability**. If the derivative `A` of `f` at the
equilibrium `p ∈ Ω` has a complex eigenvalue with positive real part, then `p` is unstable: for some
`ε` there are starting points arbitrarily close to `p` whose maximal solutions do not stay `ε`-close
to `p` for all future times. -/
theorem linearisation_unstable {f : E → E} {Ω : Set E} (hf : Field (fun _ => f) (univ ×ˢ Ω))
    (hΩ : IsOpen Ω) {p : E} (hp : p ∈ Ω) (hfp : f p = 0) {A : E →L[ℝ] E} (hA : HasFDerivAt f A p)
    {μ : ℂ} (hμ : Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0) (hre : 0 < μ.re) :
    ∃ ε > 0, ∀ δ > 0, ∃ x₀ ∈ Ω, ‖x₀ - p‖ < δ ∧ ∃ J γ, AMax f Ω 0 x₀ J γ ∧
      ¬ (Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → ‖γ t - p‖ ≤ ε) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  obtain ⟨ε, hε, h⟩ := linearisation_unstable_aux hf hfp hA hμ hre
  obtain ⟨r, hr, hb⟩ := Metric.isOpen_iff.1 hΩ p hp
  refine ⟨ε, hε, fun δ hδ => ?_⟩
  obtain ⟨x, hx, H⟩ := h (min δ r) (lt_min hδ hr)
  have hxΩ : x ∈ Ω := hb (by rw [mem_ball, dist_eq_norm]; exact hx.trans_le (min_le_right _ _))
  obtain ⟨J, γ, hm⟩ := exists_maximal (t₀ := 0) (x₀ := x) hf ⟨mem_univ _, hxΩ⟩
  exact ⟨x, hxΩ, hx.trans_le (min_le_left _ _), J, γ, hm, H J γ hm⟩

end Undergrad.ODE
