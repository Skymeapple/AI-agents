import Undergrad.ODEInstability
import Undergrad.ODEDependence

/-!
# The Hartman–Grobman theorem

The conjugacy is written down with the Green's function of the hyperbolic linear part: if `Ψ` is the flow of
`x' = A x + g x` with `g` bounded and with a small Lipschitz constant, then
`H x = x - z 0`, where `z` is the unique bounded solution of `z' = A z + g (Ψ x t)`, satisfies
`H (Ψ x t) = exp (t A) (H x)`. Uniqueness of bounded solutions shows that `H` is injective, and a fixed point
argument that it is surjective.
-/

set_option autoImplicit false

open Filter Topology Set MeasureTheory NormedSpace Undergrad.ODE

namespace Thousand.HartmanGrobman

/-! ## Exponential dichotomy -/

section Complex

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℂ W] [FiniteDimensional ℂ W]

/-- Spectral splitting of an operator without eigenvalues on the imaginary axis. -/
theorem complex_dichotomy (B : W →L[ℂ] W) (hB : ∀ μ, Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ → μ.re ≠ 0) :
    ∃ P : W →L[ℂ] W, ∃ c > 0, ∃ C > 0, Commute P B ∧
    (∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) * (1 - P)‖ ≤ C * Real.exp (-c * t)) ∧
    (∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • -B) * P‖ ≤ C * Real.exp (-c * t)) := by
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
  -- a gap around the imaginary axis
  obtain ⟨c, hc, hgap⟩ : ∃ c > 0, ∀ μ, Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ → c < |μ.re| := by
    have hfin : {μ : ℂ | Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ}.Finite :=
      Module.End.finite_hasEigenvalue (B : W →ₗ[ℂ] W)
    have h1 : ∀ᶠ a : ℝ in 𝓝[>] 0, ∀ μ ∈ {μ : ℂ | Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ},
        a < |μ.re| := by
      rw [eventually_all_finite hfin]
      intro μ hμ
      exact nhdsWithin_le_nhds (gt_mem_nhds (abs_pos.2 (hB μ hμ)))
    obtain ⟨a, h2, h3⟩ := (h1.and self_mem_nhdsWithin).exists
    exact ⟨a, h3, h2⟩
  have hgm : Sm ≤ growthSpace B (-c) := iSup₂_le fun μ (hμ : μ.re ≤ 0) v hv => by
    obtain ⟨n, hn⟩ := maxGen_pow B hv
    by_cases hv0 : v = 0
    · rw [hv0]; exact zero_mem _
    have h1 := hgap μ (eigenvalue_of_pow B hv0 hn)
    rw [abs_of_nonpos hμ] at h1
    exact exp_growth_genEigen B hn (by linarith)
  have hgp : Sp ≤ growthSpace (-B) (-c) := iSup₂_le fun μ (hμ : 0 < μ.re) v hv => by
    obtain ⟨n, hn⟩ := maxGen_pow B hv
    by_cases hv0 : v = 0
    · rw [hv0]; exact zero_mem _
    have h1 := hgap μ (eigenvalue_of_pow B hv0 hn)
    rw [abs_of_pos hμ] at h1
    refine exp_growth_genEigen (-B) (μ := -μ) (n := n) ?_ (by simpa using h1)
    have h2 : -B - (-μ) • (1 : W →L[ℂ] W) = -(B - μ • 1) := by rw [neg_smul]; abel
    rw [h2, neg_pow]
    change ((-1 : W →L[ℂ] W) ^ n) (((B - μ • 1) ^ n) v) = 0
    rw [hn, map_zero]
  obtain ⟨C₁, hC₁, h1⟩ := exp_growth_uniform B (1 - P) (ρ := -c) fun v => hgm (hPk v)
  obtain ⟨C₂, hC₂, h2⟩ := exp_growth_uniform (-B) P (ρ := -c) fun v => hgp (hPr v)
  exact ⟨P, c, hc, max C₁ C₂, by positivity, hcomm,
    fun t ht => (h1 t ht).trans (by gcongr; exact le_max_left _ _),
    fun t ht => (h2 t ht).trans (by gcongr; exact le_max_right _ _)⟩

end Complex

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- An exponential dichotomy of `x' = A x`: `S` and `U` are operators with sum `1` that commute with `A`; `exp (t A) S`
decays for `t → ∞` and `exp (t A) U` decays for `t → -∞`. -/
structure Dichotomy (A S U : E →L[ℝ] E) (C a : ℝ) : Prop where
  add : S + U = 1
  commS : Commute S A
  commU : Commute U A
  C_pos : 0 < C
  a_pos : 0 < a
  boundS : ∀ t : ℝ, 0 ≤ t → ‖exp (t • A) * S‖ ≤ C * Real.exp (-a * t)
  boundU : ∀ t : ℝ, 0 ≤ t → ‖exp ((-t) • A) * U‖ ≤ C * Real.exp (-a * t)

/-- A dichotomy of the complexification gives one of the real operator: take real parts. -/
theorem transfer {V : Type*} [NormedAddCommGroup V] [NormedSpace ℂ V] {A : E →L[ℝ] E}
    {Λ : (E →L[ℝ] E) → V →L[ℂ] V} {P : V →L[ℂ] V} {c C : ℝ} (hcomm : Commute P (Λ A)) (hc : 0 < c) (hC : 0 < C)
    (hm : ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • Λ A) * (1 - P)‖ ≤ C * Real.exp (-c * t))
    (hp : ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • -Λ A) * P‖ ≤ C * Real.exp (-c * t))
    (ι : E →L[ℝ] V) (ρ : V →L[ℝ] E) (hρι : ∀ x, ρ (ι x) = x) (hρA : ∀ T w, ρ (Λ T w) = T (ρ w))
    (hexp : ∀ t : ℝ, Λ (exp (t • A)) = exp ((t : ℂ) • Λ A)) (hιA : ∀ T x, ι (T x) = Λ T (ι x)) :
    ∃ S U C a, Dichotomy A S U C a := by
  let R : (V →L[ℂ] V) → E →L[ℝ] E := fun T => ρ.comp ((T.restrictScalars ℝ).comp ι)
  have hR : ∀ T x, R T x = ρ (T (ι x)) := fun T x => rfl
  have hRn : ∀ T, ‖R T‖ ≤ ‖ρ‖ * ‖ι‖ * ‖T‖ := fun T => by
    refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun x => ?_
    rw [hR]
    calc _ ≤ ‖ρ‖ * (‖T‖ * (‖ι‖ * ‖x‖)) := (ρ.le_opNorm _).trans (by
          gcongr; exact (T.le_opNorm _).trans (by gcongr; exact ι.le_opNorm x))
      _ = _ := by ring
  have hRc : ∀ T, Commute T (Λ A) → Commute (R T) A := fun T hT => by
    ext x
    change ρ (T (ι (A x))) = A (ρ (T (ι x)))
    rw [hιA, ← hρA]
    exact congrArg (fun L : V →L[ℂ] V => ρ (L (ι x))) hT.eq
  have hRe : ∀ (T) (t : ℝ), exp (t • A) * R T = R (exp ((t : ℂ) • Λ A) * T) := fun T t => by
    ext x
    change exp (t • A) (ρ (T (ι x))) = ρ (exp ((t : ℂ) • Λ A) (T (ι x)))
    rw [← hexp, hρA]
  have hn : 0 ≤ ‖ρ‖ * ‖ι‖ := by positivity
  refine ⟨R (1 - P), R P, (‖ρ‖ * ‖ι‖ + 1) * C, c, ?_, hRc _ ((Commute.one_left _).sub_left hcomm), hRc _ hcomm,
    by positivity, hc, fun t ht => ?_, fun t ht => ?_⟩
  · ext x
    change ρ (ι x - P (ι x)) + ρ (P (ι x)) = x
    rw [map_sub, sub_add_cancel, hρι]
  · rw [hRe]
    refine (hRn _).trans ?_
    rw [mul_assoc (‖ρ‖ * ‖ι‖ + 1)]
    exact mul_le_mul (by linarith) (hm t ht) (norm_nonneg _) (by linarith)
  · rw [hRe]
    refine (hRn _).trans ?_
    rw [mul_assoc (‖ρ‖ * ‖ι‖ + 1)]
    refine mul_le_mul (by linarith) ?_ (norm_nonneg _) (by linarith)
    have := hp t ht
    rwa [show ((-t : ℝ) : ℂ) • Λ A = (t : ℂ) • -Λ A by push_cast; rw [smul_neg, neg_smul]]

/-- A hyperbolic operator (no complex root of the characteristic polynomial has real part zero) on a finite-dimensional
real space has an exponential dichotomy. -/
theorem exists_dichotomy [FiniteDimensional ℝ E] (A : E →L[ℝ] E)
    (h : ∀ μ : ℂ, Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 → μ.re ≠ 0) :
    ∃ S U C a, Dichotomy A S U C a := by
  obtain ⟨P, c, hc, C, hC, hcomm, hm, hp⟩ := complex_dichotomy (cplx E A) fun μ hμ =>
    h μ ((cplx_eigenvalue A).1 hμ)
  -- real parts
  let ι : E →L[ℝ] (Fin (Module.finrank ℝ E) → ℂ) := LinearMap.toContinuousLinearMap (toC E)
  let reL : (Fin (Module.finrank ℝ E) → ℂ) →ₗ[ℝ] E :=
    (Module.finBasis ℝ E).equivFun.symm.toLinearMap.comp
      (LinearMap.pi fun i => Complex.reLm.comp (LinearMap.proj i))
  let ρ : (Fin (Module.finrank ℝ E) → ℂ) →L[ℝ] E := LinearMap.toContinuousLinearMap reL
  have hρ : ∀ w, ρ w = (Module.finBasis ℝ E).equivFun.symm fun i => (w i).re := fun w => rfl
  have hρι : ∀ x, ρ (ι x) = x := fun x => by
    rw [hρ]
    change (Module.finBasis ℝ E).equivFun.symm (fun i => ((((Module.finBasis ℝ E).repr x i : ℝ) : ℂ)).re) = x
    simp only [Complex.ofReal_re]
    exact (Module.finBasis ℝ E).equivFun.symm_apply_apply x
  have hιA : ∀ (T : E →L[ℝ] E) x, ι (T x) = cplx E T (ι x) := fun T x => (cplx_toC T x).symm
  have hρA : ∀ (T : E →L[ℝ] E) w, ρ (cplx E T w) = T (ρ w) := by
    intro T w
    have hw : w = ι (ρ w) + Complex.I • ι (ρ (-Complex.I • w)) := by
      funext i
      have e1 (u : Fin (Module.finrank ℝ E) → ℂ) : ι (ρ u) i = ((u i).re : ℂ) := by
        have h3 := congrFun ((Module.finBasis ℝ E).equivFun.apply_symm_apply fun i => (u i).re) i
        exact congrArg Complex.ofReal h3
      rw [Pi.add_apply, Pi.smul_apply, e1, e1]
      apply Complex.ext <;> simp
    have hzero : ∀ x, ρ (Complex.I • ι x) = 0 := by
      intro x
      rw [hρ, show (fun i => ((Complex.I • ι x) i).re) = 0 from ?_, map_zero]
      funext i
      change (Complex.I * (((Module.finBasis ℝ E).repr x i : ℝ) : ℂ)).re = 0
      simp
    conv_lhs => rw [hw]
    rw [map_add, map_smul, ← hιA, ← hιA, map_add, hρι, hzero, add_zero]
  exact transfer hcomm hc hC hm hp ι ρ hρι hρA (fun t => cplx_exp A t) hιA

/-! ## The bounded solution of `z' = A z + p` -/

section Green

variable [CompleteSpace E] {A S U : E →L[ℝ] E} {C a : ℝ}

theorem exp_add (A : E →L[ℝ] E) (s t : ℝ) : exp ((s + t) • A) = exp (s • A) * exp (t • A) := by
  letI : NormedAlgebra ℚ (E →L[ℝ] E) := NormedAlgebra.restrictScalars ℚ ℝ _
  rw [add_smul]
  exact exp_add_of_commute ((Commute.refl A).smul_left s |>.smul_right t)

theorem continuous_exp (A : E →L[ℝ] E) : Continuous fun t : ℝ => exp (t • A) :=
  continuous_iff_continuousAt.2 fun t => (hasDerivAt_exp_smul_const' (𝕂 := ℝ) A t).continuousAt

theorem exp_hasDerivAt (A : E →L[ℝ] E) (x : E) (t : ℝ) :
    HasDerivAt (fun t : ℝ => exp (t • A) x) (A (exp (t • A) x)) t := by
  have h := (hasDerivAt_exp_smul_const' (𝕂 := ℝ) A t).clm_apply (hasDerivAt_const t x)
  rw [map_zero, add_zero] at h
  exact h

/-- Integrals of a bounded function against a decaying kernel. -/
theorem integrable_kernel {κ : ℝ → E →L[ℝ] E} (hκ : Continuous κ) (ha : 0 < a)
    (hb : ∀ t : ℝ, 0 ≤ t → ‖κ t‖ ≤ C * Real.exp (-a * t)) {q : ℝ → E} (hq : Continuous q) {M : ℝ}
    (hM : ∀ t, ‖q t‖ ≤ M) (b : ℝ) : IntegrableOn (fun r => κ r (q r)) (Ioi b) := by
  have hc : Continuous fun r => κ r (q r) := hκ.clm_apply hq
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  have h1 : IntegrableOn (fun r => ‖κ r (q r)‖) (Ioi b) := by
    refine integrable_of_isBigO_exp_neg ha hc.norm.continuousOn (Asymptotics.IsBigO.of_bound (C * M) ?_)
    filter_upwards [eventually_ge_atTop 0] with t ht
    rw [norm_norm, Real.norm_of_nonneg (Real.exp_pos _).le]
    calc _ ≤ ‖κ t‖ * ‖q t‖ := (κ t).le_opNorm _
      _ ≤ (C * Real.exp (-a * t)) * M := mul_le_mul (hb t ht) (hM t) (norm_nonneg _) ((norm_nonneg _).trans (hb t ht))
      _ = _ := by ring
  exact (integrable_norm_iff hc.aestronglyMeasurable).1 h1

theorem norm_integral_kernel {κ : ℝ → E →L[ℝ] E} (ha : 0 < a)
    (hb : ∀ t : ℝ, 0 ≤ t → ‖κ t‖ ≤ C * Real.exp (-a * t)) {q : ℝ → E} {M : ℝ} (hM : ∀ t, ‖q t‖ ≤ M) :
    ‖∫ r in Ioi 0, κ r (q r)‖ ≤ C / a * M := by
  have h1 : IntegrableOn (fun r : ℝ => C * M * Real.exp (-a * r)) (Ioi 0) :=
    (integrableOn_exp_mul_Ioi (neg_lt_zero.2 ha) 0).const_mul _
  refine (norm_integral_le_of_norm_le h1 ?_).trans ?_
  · filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    have ht : 0 ≤ t := le_of_lt ht
    calc _ ≤ ‖κ t‖ * ‖q t‖ := (κ t).le_opNorm _
      _ ≤ (C * Real.exp (-a * t)) * M := mul_le_mul (hb t ht) (hM t) (norm_nonneg _) ((norm_nonneg _).trans (hb t ht))
      _ = _ := by ring
  · rw [integral_const_mul, integral_exp_mul_Ioi (neg_lt_zero.2 ha)]
    apply le_of_eq; simp; field_simp

/-- The Green's function applied to `p`. -/
noncomputable def green (A S U : E →L[ℝ] E) (p : ℝ → E) (t : ℝ) : E :=
  (∫ r in Ioi 0, (exp (r • A) * S) (p (t - r))) - ∫ r in Ioi 0, (exp ((-r) • A) * U) (p (t + r))

theorem green_shift (p : ℝ → E) (t : ℝ) : green A S U (fun s => p (t + s)) 0 = green A S U p t := by
  simp only [green, zero_sub, zero_add, sub_eq_add_neg]

theorem contS : Continuous fun r : ℝ => exp (r • A) * S := (continuous_exp A).mul continuous_const

theorem contU : Continuous fun r : ℝ => exp ((-r) • A) * U :=
  ((continuous_exp A).comp continuous_neg).mul continuous_const

theorem norm_green (h : Dichotomy A S U C a) {p : ℝ → E} {M : ℝ} (hM : ∀ t, ‖p t‖ ≤ M) (t : ℝ) :
    ‖green A S U p t‖ ≤ 2 * C / a * M := by
  refine (norm_sub_le _ _).trans ?_
  have h1 := norm_integral_kernel h.a_pos h.boundS (q := fun r => p (t - r)) fun r => hM _
  have h2 := norm_integral_kernel h.a_pos h.boundU (q := fun r => p (t + r)) fun r => hM _
  calc _ ≤ C / a * M + C / a * M := add_le_add h1 h2
    _ = _ := by ring

theorem green_sub (h : Dichotomy A S U C a) {p p' : ℝ → E} (hp : Continuous p) (hp' : Continuous p') {M : ℝ}
    (hM : ∀ t, ‖p t‖ ≤ M) (hM' : ∀ t, ‖p' t‖ ≤ M) (t : ℝ) :
    green A S U (fun s => p s - p' s) t = green A S U p t - green A S U p' t := by
  have i1 := integrable_kernel contS h.a_pos h.boundS (q := fun r => p (t - r)) (by fun_prop) (fun r => hM _) 0
  have i2 := integrable_kernel contS h.a_pos h.boundS (q := fun r => p' (t - r)) (by fun_prop) (fun r => hM' _) 0
  have i3 := integrable_kernel contU h.a_pos h.boundU (q := fun r => p (t + r)) (by fun_prop) (fun r => hM _) 0
  have i4 := integrable_kernel contU h.a_pos h.boundU (q := fun r => p' (t + r)) (by fun_prop) (fun r => hM' _) 0
  simp only [green, map_sub]
  rw [integral_sub i1 i2, integral_sub i3 i4]
  abel

theorem integral_Ioi_shift (G : ℝ → E) (t : ℝ) : ∫ r in Ioi 0, G (t + r) = ∫ r in Ioi t, G r := by
  have h := (measurePreserving_add_left volume t).setIntegral_preimage_emb (measurableEmbedding_addLeft t) G (Ioi t)
  rw [← h]
  congr 2
  ext r; simp

/-- Variation of constants for the Green's function. -/
theorem green_duhamel (h : Dichotomy A S U C a) {p : ℝ → E} (hp : Continuous p) {M : ℝ}
    (hM : ∀ t, ‖p t‖ ≤ M) (t : ℝ) :
    green A S U p t = exp (t • A) (green A S U p 0) + ∫ s in (0 : ℝ)..t, exp ((t - s) • A) (p s) := by
  have iS (t : ℝ) := integrable_kernel contS h.a_pos h.boundS (q := fun r => p (t - r)) (by fun_prop) (fun r => hM _)
  have iU (t : ℝ) := integrable_kernel contU h.a_pos h.boundU (q := fun r => p (t + r)) (by fun_prop) (fun r => hM _)
  have hS : exp (t • A) (∫ r in Ioi 0, (exp (r • A) * S) (p (0 - r))) =
      ∫ r in Ioi t, (exp (r • A) * S) (p (t - r)) := by
    rw [← ContinuousLinearMap.integral_comp_comm (exp (t • A)) (iS 0 0),
      ← integral_Ioi_shift (fun r => (exp (r • A) * S) (p (t - r))) t]
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    change exp (t • A) ((exp (r • A) * S) (p (0 - r))) = (exp ((t + r) • A) * S) (p (t - (t + r)))
    rw [exp_add, mul_assoc, show t - (t + r) = 0 - r by ring]; rfl
  have hU : exp (t • A) (∫ r in Ioi 0, (exp ((-r) • A) * U) (p (0 + r))) =
      ∫ r in Ioi (-t), (exp ((-r) • A) * U) (p (t + r)) := by
    rw [← ContinuousLinearMap.integral_comp_comm (exp (t • A)) (iU 0 0),
      ← integral_Ioi_shift (fun r => (exp ((-r) • A) * U) (p (t + r))) (-t)]
    refine integral_congr_ae (Eventually.of_forall fun r => ?_)
    change exp (t • A) ((exp ((-r) • A) * U) (p (0 + r))) = (exp ((-(-t + r)) • A) * U) (p (t + (-t + r)))
    rw [show -(-t + r) = t + -r by ring, exp_add, mul_assoc, show t + (-t + r) = 0 + r by ring]; rfl
  have h1 := intervalIntegral.integral_Ioi_sub_Ioi' (iS t 0) (iS t t)
  have h2 := intervalIntegral.integral_Ioi_sub_Ioi' (iU t (-t)) (iU t 0)
  have h3 : ∫ r in (0 : ℝ)..t, (exp (r • A) * S) (p (t - r)) =
      ∫ s in (0 : ℝ)..t, (exp ((t - s) • A) * S) (p s) := by
    have := intervalIntegral.integral_comp_sub_left (a := 0) (b := t)
      (fun s => (exp ((t - s) • A) * S) (p s)) t
    simp only [sub_sub_cancel, sub_self, sub_zero] at this
    exact this
  have h4 : ∫ r in (-t)..0, (exp ((-r) • A) * U) (p (t + r)) =
      ∫ s in (0 : ℝ)..t, (exp ((t - s) • A) * U) (p s) := by
    have := intervalIntegral.integral_comp_add_left (a := -t) (b := 0)
      (fun s => (exp ((t - s) • A) * U) (p s)) t
    simp only [sub_add_cancel_left, add_neg_cancel, add_zero] at this
    exact this
  have hce : Continuous fun s : ℝ => exp ((t - s) • A) := (continuous_exp A).comp (by fun_prop)
  have h5 : ∫ s in (0 : ℝ)..t, exp ((t - s) • A) (p s) =
      (∫ s in (0 : ℝ)..t, (exp ((t - s) • A) * S) (p s)) + ∫ s in (0 : ℝ)..t, (exp ((t - s) • A) * U) (p s) := by
    have c1 (T : E →L[ℝ] E) : Continuous fun s => (exp ((t - s) • A) * T) (p s) :=
      (hce.mul continuous_const).clm_apply hp
    rw [← intervalIntegral.integral_add ((c1 S).intervalIntegrable _ _) ((c1 U).intervalIntegrable _ _)]
    refine intervalIntegral.integral_congr fun s _ => ?_
    change exp ((t - s) • A) (p s) = exp ((t - s) • A) (S (p s)) + exp ((t - s) • A) (U (p s))
    rw [← map_add]
    congr 1
    exact (congrArg (fun L : E →L[ℝ] E => L (p s)) h.add).symm
  rw [h5, ← h3, ← h4, ← h1, ← h2, green, green, map_sub, hS, hU]
  abel

theorem green_hasDerivAt [FiniteDimensional ℝ E] (h : Dichotomy A S U C a) {p : ℝ → E} (hp : Continuous p) {M : ℝ}
    (hM : ∀ t, ‖p t‖ ≤ M) (t : ℝ) :
    HasDerivAt (green A S U p) (A (green A S U p t) + p t) t :=
  ((constant_coeff A isOpen_univ ordConnected_univ hp.continuousOn (mem_univ 0) (green A S U p 0)
    (green A S U p)).2 fun t _ => by rw [sub_zero]; exact green_duhamel h hp hM t).2 t trivial

/-- Solutions of the linear equation. -/
theorem linear_sol [FiniteDimensional ℝ E] {w : ℝ → E} (hw : ∀ t, HasDerivAt w (A (w t)) t) (t : ℝ) :
    w t = exp (t • A) (w 0) := by
  have := ((constant_coeff A isOpen_univ ordConnected_univ (b := fun _ => 0) continuousOn_const (mem_univ 0) (w 0)
    w).1 ⟨rfl, fun t _ => by simpa using hw t⟩) t trivial
  simpa using this

/-- The equation `w' = A w` has no nonzero solution that is bounded on the whole line. -/
theorem bounded_unique [FiniteDimensional ℝ E] (h : Dichotomy A S U C a) {w : ℝ → E}
    (hw : ∀ t, HasDerivAt w (A (w t)) t) {M : ℝ} (hM : ∀ t, ‖w t‖ ≤ M) (t : ℝ) : w t = 0 := by
  have hexp (s t : ℝ) : exp (t • A) (w s) = w (t + s) := by
    rw [linear_sol hw (t + s), exp_add, linear_sol hw s]; rfl
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  have hlim : Tendsto (fun r : ℝ => C * Real.exp (-a * r) * M) atTop (𝓝 0) := by
    have h1 : Tendsto (fun r : ℝ => Real.exp (-a * r)) atTop (𝓝 0) :=
      Real.tendsto_exp_atBot.comp (tendsto_id.const_mul_atTop_of_neg (neg_lt_zero.2 h.a_pos))
    simpa using (h1.const_mul C).mul_const M
  have h1 : S (w t) = 0 := by
    refine norm_le_zero_iff.1 (ge_of_tendsto hlim ?_)
    filter_upwards [eventually_ge_atTop 0] with r hr
    have e : S (w t) = (exp (r • A) * S) (w (t - r)) := by
      have hc : Commute (exp (r • A)) S := (h.commS.symm.smul_left r).exp_left
      rw [hc.eq]
      change _ = S (exp (r • A) (w (t - r)))
      rw [hexp, add_sub_cancel]
    rw [e]
    exact (ContinuousLinearMap.le_opNorm _ _).trans
      (mul_le_mul (h.boundS r hr) (hM _) (norm_nonneg _) ((norm_nonneg _).trans (h.boundS r hr)))
  have h2 : U (w t) = 0 := by
    refine norm_le_zero_iff.1 (ge_of_tendsto hlim ?_)
    filter_upwards [eventually_ge_atTop 0] with r hr
    have e : U (w t) = (exp ((-r) • A) * U) (w (t + r)) := by
      have hc : Commute (exp ((-r) • A)) U := (h.commU.symm.smul_left (-r)).exp_left
      rw [hc.eq]
      change _ = U (exp ((-r) • A) (w (t + r)))
      rw [hexp, show -r + (t + r) = t by ring]
    rw [e]
    exact (ContinuousLinearMap.le_opNorm _ _).trans
      (mul_le_mul (h.boundU r hr) (hM _) (norm_nonneg _) ((norm_nonneg _).trans (h.boundU r hr)))
  have h3 : w t = S (w t) + U (w t) := (congrArg (fun L : E →L[ℝ] E => L (w t)) h.add).symm
  rw [h3, h1, h2, add_zero]

/-- The Green's function depends continuously on the right-hand side, pointwise. -/
theorem green_continuous (h : Dichotomy A S U C a) {X : Type*} [TopologicalSpace X] [FirstCountableTopology X]
    {F : X → ℝ → E} (hF : ∀ x, Continuous (F x)) (hF' : ∀ r, Continuous fun x => F x r) {M : ℝ}
    (hM : ∀ x t, ‖F x t‖ ≤ M) (t : ℝ) : Continuous fun x => green A S U (F x) t := by
  have key : ∀ κ : ℝ → E →L[ℝ] E, Continuous κ → (∀ t : ℝ, 0 ≤ t → ‖κ t‖ ≤ C * Real.exp (-a * t)) →
      ∀ θ : ℝ → ℝ, Continuous θ → Continuous fun x => ∫ r in Ioi 0, κ r (F x (θ r)) := by
    intro κ hκ hb θ hθ
    refine continuous_of_dominated (bound := fun r => C * M * Real.exp (-a * r)) (fun x => ?_) (fun x => ?_)
      ((integrableOn_exp_mul_Ioi (neg_lt_zero.2 h.a_pos) 0).const_mul _) ?_
    · exact (hκ.clm_apply ((hF x).comp hθ)).aestronglyMeasurable
    · filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
      have ht : 0 ≤ t := le_of_lt ht
      calc _ ≤ ‖κ t‖ * ‖F x (θ t)‖ := (κ t).le_opNorm _
        _ ≤ (C * Real.exp (-a * t)) * M := mul_le_mul (hb t ht) (hM _ _) (norm_nonneg _) ((norm_nonneg _).trans (hb t ht))
        _ = _ := by ring
    · exact Eventually.of_forall fun r => (κ r).continuous.comp (hF' _)
  exact (key _ contS h.boundS (fun r => t - r) (by fun_prop)).sub (key _ contU h.boundU (fun r => t + r) (by fun_prop))

end Green

/-! ## Global linearization of small bounded perturbations -/

section Global

variable [FiniteDimensional ℝ E] {A : E →L[ℝ] E} {g : E → E} {ε M : ℝ}

theorem field_lin (hε : 0 ≤ ε) (hL : ∀ x y, ‖g x - g y‖ ≤ ε * ‖x - y‖) :
    Field (fun _ x => A x + g x) ((univ : Set ℝ) ×ˢ (univ : Set E)) := by
  have hlip : LipschitzWith (‖A‖₊ + ⟨ε, hε⟩) fun x => A x + g x := by
    refine A.lipschitz.add (LipschitzWith.of_dist_le_mul fun x y => ?_)
    rw [dist_eq_norm, dist_eq_norm]; exact hL x y
  exact ⟨isOpen_univ.prod isOpen_univ, (hlip.continuous.comp continuous_snd).continuousOn,
    fun p _ => ⟨1, one_pos, _, fun _ _ => hlip.lipschitzOnWith⟩⟩

theorem not_bddAbove (hε : 0 ≤ ε) (hL : ∀ x y, ‖g x - g y‖ ≤ ε * ‖x - y‖) (hM : ∀ x, ‖g x‖ ≤ M) {x : E} {J : Set ℝ}
    {γ : ℝ → E} (h : AMax (fun x => A x + g x) univ 0 x J γ) : ¬ BddAbove J := by
  intro hb
  have hF := field_lin (A := A) hε hL
  have hne : J.Nonempty := ⟨0, h.1.mem⟩
  have hbJ : sSup J ∉ J := fun hmem => by
    obtain ⟨δ, hδ, hball⟩ := Metric.isOpen_iff.1 h.1.isOpen _ hmem
    have h1 : sSup J + δ / 2 ∈ J := hball (by
      rw [Metric.mem_ball, Real.dist_eq, add_sub_cancel_left, abs_of_pos (half_pos hδ)]; linarith)
    linarith [le_csSup hb h1]
  have hcl := csSup_mem_closure hne hb
  have hpos : 0 < sSup J := lt_of_le_of_ne (le_csSup hb h.1.mem) fun h0 => hbJ (h0 ▸ h.1.mem)
  have hblow := blow_up (v := fun _ x => A x + g x) (by rw [← univ_prod_univ]; exact hF)
    (J := J) (γ := γ) (t₀ := 0) (x₀ := x) (by rw [← univ_prod_univ]; exact h) hcl hbJ
  haveI : (𝓝[J] (sSup J)).NeBot := mem_closure_iff_nhdsWithin_neBot.1 hcl
  have hposev : ∀ᶠ t in 𝓝[J] (sSup J), 0 < t := nhdsWithin_le_nhds (lt_mem_nhds hpos)
  obtain ⟨t, h1, h2, h3⟩ := ((hblow.eventually (eventually_gt_atTop
    (gronwallBound ‖γ 0‖ ‖A‖ M (sSup J - 0)))).and (hposev.and
      self_mem_nhdsWithin)).exists
  have h4 := linear_bound (A := fun _ => A) (b := fun t => g (γ t)) (γ := γ) (a := 0) (c := sSup J) (d := t)
    (norm_nonneg A) ((norm_nonneg _).trans (hM 0)) (fun _ _ => le_rfl) (fun t _ => hM _)
    ⟨le_of_lt h2, le_csSup hb h3⟩ fun s hs => h.1.deriv s (h.1.conn.out h.1.mem h3 hs)
  exact absurd h1 (not_lt.2 h4)

/-- The perturbed equation has a global flow. -/
theorem exists_global_flow (hε : 0 ≤ ε) (hL : ∀ x y, ‖g x - g y‖ ≤ ε * ‖x - y‖) (hM : ∀ x, ‖g x‖ ≤ M) :
    ∃ Ψ : E → ℝ → E, ∀ x, AMax (fun x => A x + g x) univ 0 x univ (Ψ x) := by
  have hF := field_lin (A := A) hε hL
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  choose J Ψ hΨ using fun x : E => exists_maximal hF (t₀ := 0) (x₀ := x) ⟨trivial, trivial⟩
  refine ⟨Ψ, fun x => ?_⟩
  have h1 := not_bddAbove hε hL hM (hΨ x)
  have h2 : ¬ BddAbove (Neg.neg ⁻¹' J x) := by
    have h3 := (hΨ x).rev
    have e : ((fun p : ℝ × E => (-p.1, p.2)) ⁻¹' ((univ : Set ℝ) ×ˢ (univ : Set E))) = univ ×ˢ univ := by ext; simp
    rw [e, neg_zero] at h3
    have e2 : rev (fun _ x => A x + g x) = fun (_ : ℝ) x => (-A) x + (-g) x := by
      funext t x; change -(A x + g x) = -A x + -g x; abel
    rw [e2] at h3
    refine not_bddAbove (A := -A) (g := -g) (M := M) hε (fun x y => ?_) (fun x => ?_) h3
    · change ‖-g x - -g y‖ ≤ _
      rw [show -g x - -g y = -(g x - g y) by abel, norm_neg]; exact hL x y
    · change ‖-g x‖ ≤ _
      rw [norm_neg]; exact hM x
  have h3 : J x = univ := by
    refine eq_univ_of_forall fun t => ?_
    obtain ⟨b, hb, htb⟩ := not_bddAbove_iff.1 h1 t
    obtain ⟨c, hc, htc⟩ := not_bddAbove_iff.1 h2 (-t)
    exact (hΨ x).1.conn.out hc hb ⟨by linarith, htb.le⟩
  rw [← h3]; exact hΨ x

/-- **Global linearization.** If `A` is hyperbolic and `g` is bounded with a small Lipschitz constant, the flow of
`x' = A x + g x` is conjugate to the linear flow by a homeomorphism at bounded distance from the identity. -/
theorem global_linearization {S U : E →L[ℝ] E} {C a : ℝ} (h : Dichotomy A S U C a) (hε : 0 ≤ ε)
    (hsmall : 2 * C / a * ε ≤ 1 / 2)
    (hL : ∀ x y, ‖g x - g y‖ ≤ ε * ‖x - y‖) (hM : ∀ x, ‖g x‖ ≤ M) (h0 : g 0 = 0) {Ψ : E → ℝ → E}
    (hΨ : ∀ x, AMax (fun x => A x + g x) univ 0 x univ (Ψ x)) :
    ∃ H : E ≃ₜ E, H 0 = 0 ∧ (∀ x t, H (Ψ x t) = exp (t • A) (H x)) ∧ ∀ x, ‖H x - x‖ ≤ 2 * C / a * M := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  have hF := field_lin (A := A) hε hL
  have hN : 0 < 2 * C / a := by have := h.C_pos; have := h.a_pos; positivity
  have hM0 : 0 ≤ M := (norm_nonneg _).trans (hM 0)
  have hgc : Continuous g := (LipschitzWith.of_dist_le_mul (K := ⟨ε, hε⟩) fun x y => by
    rw [dist_eq_norm, dist_eq_norm]; exact hL x y).continuous
  have hd : ∀ x t, HasDerivAt (Ψ x) (A (Ψ x t) + g (Ψ x t)) t := fun x t => (hΨ x).1.deriv t trivial
  have hi : ∀ x, Ψ x 0 = x := fun x => (hΨ x).1.init
  have hc : ∀ x, Continuous (Ψ x) := fun x => continuous_iff_continuousAt.2 fun t => (hd x t).continuousAt
  have hcx : ∀ t, Continuous fun x => Ψ x t := by
    intro t
    have h1 := (flow_continuous hF fun x _ => hΨ x).2
    have h2 : Continuous fun p : ℝ × E => Ψ p.2 p.1 := by
      rw [← continuousOn_univ]; exact h1.mono fun p _ => ⟨trivial, trivial⟩
    exact h2.comp (f := fun x : E => (t, x)) (by fun_prop)
  have hadd : ∀ x s t, Ψ (Ψ x t) s = Ψ x (t + s) := fun x s t => by
    have := (flow_add hF (hΨ x) (mem_univ t) (hΨ (Ψ x t)) s).2 trivial
    rw [← this, add_comm]
  have huniq : ∀ (γ : ℝ → E), (∀ t, HasDerivAt γ (A (γ t) + g (γ t)) t) → ∀ t, γ t = Ψ (γ 0) t := by
    intro γ hγ t
    have h1 : Sol (fun _ x => A x + g x) ((univ : Set ℝ) ×ˢ (univ : Set E)) 0 (γ 0) univ γ :=
      ⟨isOpen_univ, ordConnected_univ, trivial, rfl, fun _ _ => ⟨trivial, trivial⟩, fun t _ => hγ t⟩
    exact ((hΨ (γ 0)).2 _ _ h1).2 trivial
  set Z : E → ℝ → E := fun x => green A S U (fun s => g (Ψ x s)) with hZ
  have hZd : ∀ x t, HasDerivAt (Z x) (A (Z x t) + g (Ψ x t)) t := fun x t =>
    green_hasDerivAt h (hgc.comp (hc x)) (fun s => hM _) t
  have hZb : ∀ x t, ‖Z x t‖ ≤ 2 * C / a * M := fun x t => norm_green h (fun s => hM _) t
  set H : E → E := fun x => x - Z x 0 with hH
  have hHΨ : ∀ x t, H (Ψ x t) = Ψ x t - Z x t := by
    intro x t
    simp only [hH, hZ]
    rw [← green_shift (fun s => g (Ψ x s)) t]
    simp only [hadd]
  have hconj : ∀ x t, H (Ψ x t) = exp (t • A) (H x) := by
    intro x t
    have h1 : ∀ t, HasDerivAt (fun t => Ψ x t - Z x t) (A (Ψ x t - Z x t)) t := fun t =>
      ((hd x t).sub (hZd x t)).congr_deriv (by rw [_root_.map_sub]; abel)
    rw [hHΨ, linear_sol h1 t]
    simp only [hi, hH]
  have hHc : Continuous H := by
    refine continuous_id.sub (green_continuous h (F := fun x s => g (Ψ x s)) (fun x => hgc.comp (hc x))
      (fun r => hgc.comp (hcx r)) (fun x s => hM _) 0)
  have hinj : Function.Injective H := by
    intro x y hxy
    have h1 : ∀ t, Ψ x t - Ψ y t = green A S U (fun s => g (Ψ x s) - g (Ψ y s)) t := by
      intro t
      rw [green_sub h (p := fun s => g (Ψ x s)) (p' := fun s => g (Ψ y s)) (hgc.comp (hc x)) (hgc.comp (hc y))
        (fun s => hM _) (fun s => hM _)]
      have h2 : H (Ψ x t) = H (Ψ y t) := by rw [hconj, hconj, hxy]
      rw [hHΨ, hHΨ] at h2
      simp only [hZ] at h2
      have h3 := sub_eq_sub_iff_sub_eq_sub.1 h2
      exact h3
    have h2 : ∀ n : ℕ, ∀ t, ‖Ψ x t - Ψ y t‖ ≤ 2 * C / a * (2 * M) * (1 / 2) ^ n := by
      intro n
      induction n with
      | zero =>
        intro t
        rw [pow_zero, mul_one, h1]
        exact norm_green h (fun s => (norm_sub_le _ _).trans (by linarith [hM (Ψ x s), hM (Ψ y s)])) t
      | succ n ih =>
        intro t
        rw [h1]
        refine (norm_green h (M := ε * (2 * C / a * (2 * M) * (1 / 2) ^ n)) (fun s => (hL _ _).trans
          (mul_le_mul_of_nonneg_left (ih s) hε)) t).trans ?_
        rw [← mul_assoc, pow_succ]
        have : 0 ≤ 2 * C / a * (2 * M) * (1 / 2) ^ n := by positivity
        nlinarith
    have hlim : Tendsto (fun n : ℕ => 2 * C / a * (2 * M) * (1 / 2 : ℝ) ^ n) atTop (𝓝 0) := by
      simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)).const_mul
        (2 * C / a * (2 * M))
    have h3 := ge_of_tendsto' hlim fun n => h2 n 0
    rw [hi, hi] at h3
    exact sub_eq_zero.1 (norm_le_zero_iff.1 h3)
  have hsurj : Function.Surjective H := by
    intro y
    have hlc : Continuous fun s : ℝ => exp (s • A) y := (continuous_exp A).clm_apply continuous_const
    have hqc : ∀ u : BoundedContinuousFunction ℝ E, Continuous fun s : ℝ => g (exp (s • A) y + u s) := fun u =>
      hgc.comp (hlc.add u.continuous)
    let T : BoundedContinuousFunction ℝ E → BoundedContinuousFunction ℝ E := fun u =>
      BoundedContinuousFunction.ofNormedAddCommGroup (green A S U fun s => g (exp (s • A) y + u s))
        (continuous_iff_continuousAt.2 fun t => (green_hasDerivAt h (hqc u) (fun s => hM _) t).continuousAt)
        (2 * C / a * M) fun t => norm_green h (fun s => hM _) t
    have hT : ContractingWith (1 / 2) T := by
      refine ⟨by rw [← NNReal.coe_lt_coe]; norm_num, LipschitzWith.of_dist_le_mul fun u w => ?_⟩
      rw [BoundedContinuousFunction.dist_le (by positivity)]
      intro t
      change dist (green A S U (fun s => g (exp (s • A) y + u s)) t)
        (green A S U (fun s => g (exp (s • A) y + w s)) t) ≤ _
      rw [dist_eq_norm, ← green_sub h (hqc u) (hqc w) (fun s => hM _) (fun s => hM _)]
      refine (norm_green h (M := ε * dist u w) (fun s => (hL _ _).trans
        (mul_le_mul_of_nonneg_left ?_ hε)) t).trans ?_
      · rw [add_sub_add_left_eq_sub, ← dist_eq_norm]; exact u.dist_coe_le_dist s
      · rw [← mul_assoc]
        have : ((1 / 2 : NNReal) : ℝ) = 1 / 2 := by norm_num
        rw [this]
        exact mul_le_mul_of_nonneg_right hsmall dist_nonneg
    obtain ⟨u, hu⟩ : ∃ u, T u = u := ⟨_, hT.fixedPoint_isFixedPt⟩
    have hu' : ∀ t, u t = green A S U (fun s => g (exp (s • A) y + u s)) t := fun t =>
      (congrArg (fun w : BoundedContinuousFunction ℝ E => w t) hu).symm
    have h1 : ∀ t, HasDerivAt (fun t : ℝ => exp (t • A) y + u t) (A (exp (t • A) y + u t) +
        g (exp (t • A) y + u t)) t := fun t => by
      have h2 := green_hasDerivAt h (hqc u) (fun s => hM _) t
      have h3 : (green A S U fun s => g (exp (s • A) y + u s)) = u := funext fun t => (hu' t).symm
      rw [h3] at h2
      exact ((exp_hasDerivAt A y t).add h2).congr_deriv (by rw [map_add]; abel)
    have h2 := huniq _ h1
    refine ⟨exp ((0 : ℝ) • A) y + u 0, ?_⟩
    simp only [hH, hZ]
    simp only [← h2]
    rw [← hu' 0]
    simp
  have hproper : IsProperMap H := by
    rw [isProperMap_iff_tendsto_cocompact]
    refine ⟨hHc, ?_⟩
    rw [← Metric.cobounded_eq_cocompact, ← tendsto_norm_atTop_iff_cobounded]
    refine tendsto_atTop_mono (f := fun x => ‖x‖ - 2 * C / a * M) (fun x => ?_)
      (tendsto_atTop_add_const_right _ _ tendsto_norm_cobounded_atTop)
    have h1 := norm_sub_norm_le x (Z x 0)
    have h2 := hZb x 0
    change ‖x‖ - _ ≤ ‖x - Z x 0‖
    linarith
  refine ⟨(Equiv.ofBijective H ⟨hinj, hsurj⟩).toHomeomorphOfContinuousClosed hHc hproper.isClosedMap, ?_, hconj,
    fun x => ?_⟩
  swap
  · change ‖x - Z x 0 - x‖ ≤ _
    rw [sub_sub_cancel_left, norm_neg]; exact hZb x 0
  change H 0 = 0
  have h1 : ∀ t, Ψ 0 t = 0 := fun t => by
    have := huniq (fun _ => 0) (fun t => by simpa [h0] using hasDerivAt_const t (0 : E)) t
    exact this.symm
  simp only [hH, hZ, h1, h0]
  simp [green]

end Global

/-! ## Localization -/

/-- The radial retraction onto the closed ball of radius `δ`. -/
noncomputable def retract (δ : ℝ) (x : E) : E := if ‖x‖ ≤ δ then x else (δ / ‖x‖) • x

theorem retract_norm {δ : ℝ} (hδ : 0 < δ) (x : E) : ‖retract δ x‖ ≤ δ := by
  rw [retract]
  split_ifs with h
  · exact h
  · have hx : 0 < ‖x‖ := hδ.trans (not_le.1 h)
    rw [norm_smul, Real.norm_of_nonneg (by positivity), div_mul_cancel₀ _ hx.ne']

theorem retract_lipschitz {δ : ℝ} (hδ : 0 < δ) (x y : E) : ‖retract δ x - retract δ y‖ ≤ 2 * ‖x - y‖ := by
  wlog hxy : ‖y‖ ≤ ‖x‖ generalizing x y
  · rw [norm_sub_rev, norm_sub_rev x]; exact this y x (le_of_not_ge hxy)
  have h0 := norm_nonneg (x - y)
  have h1 := norm_sub_norm_le x y
  by_cases hx : ‖x‖ ≤ δ
  · rw [retract, if_pos hx, retract, if_pos (hxy.trans hx)]; linarith
  have hx' := not_le.1 hx
  have hx0 : 0 < ‖x‖ := hδ.trans hx'
  rw [retract, if_neg hx]
  have hq : δ / ‖x‖ ≤ 1 := (div_le_one hx0).2 hx'.le
  have hq0 : 0 < δ / ‖x‖ := by positivity
  by_cases hy : ‖y‖ ≤ δ
  · rw [retract, if_pos hy]
    have h2 : ‖(δ / ‖x‖) • x - x‖ = ‖x‖ - δ := by
      rw [show (δ / ‖x‖) • x - x = (-(1 - δ / ‖x‖)) • x by rw [neg_smul, sub_smul, one_smul]; abel, norm_smul, norm_neg,
        Real.norm_of_nonneg (by linarith), sub_mul, one_mul, div_mul_cancel₀ _ hx0.ne']
    calc _ = ‖((δ / ‖x‖) • x - x) + (x - y)‖ := by congr 1; abel
      _ ≤ (‖x‖ - δ) + ‖x - y‖ := (norm_add_le _ _).trans (by rw [h2])
      _ ≤ _ := by linarith
  · have hy' := not_le.1 hy
    have hy0 : 0 < ‖y‖ := hδ.trans hy'
    rw [retract, if_neg hy]
    have h2 : ‖(δ / ‖x‖ - δ / ‖y‖) • y‖ = (δ / ‖x‖) * (‖x‖ - ‖y‖) := by
      have h3 : δ / ‖x‖ ≤ δ / ‖y‖ := div_le_div_of_nonneg_left hδ.le hy0 hxy
      rw [norm_smul, Real.norm_of_nonpos (by linarith)]
      field_simp; ring
    calc _ = ‖(δ / ‖x‖) • (x - y) + (δ / ‖x‖ - δ / ‖y‖) • y‖ := by
          congr 1; rw [smul_sub, sub_smul]; abel
      _ ≤ (δ / ‖x‖) * ‖x - y‖ + (δ / ‖x‖) * (‖x‖ - ‖y‖) := (norm_add_le _ _).trans (by
          rw [h2, norm_smul, Real.norm_of_nonneg hq0.le])
      _ ≤ 1 * ‖x - y‖ + 1 * ‖x - y‖ := add_le_add (mul_le_mul_of_nonneg_right hq h0)
          (mul_le_mul hq h1 (by linarith) one_pos.le)
      _ = _ := by ring

/-- Q211981, **Hartman–Grobman theorem**: let `f` be a `C¹` vector field on an open set `Ω` of a finite-dimensional real
space and let `p ∈ Ω` be a hyperbolic equilibrium: `f p = 0`, and no complex eigenvalue of `A = D f(p)` has real part
zero. Then there are an open neighbourhood `N ⊆ Ω` of `p` and a homeomorphism `H` of `N` onto an open neighbourhood of
`0` with `H p = 0` that conjugates the flow of `x' = f x` in `N` to the flow of the linearization `y' = A y`: if `γ` solves
`x' = f x` on an interval `J` and stays in `N`, then `H (γ t) = exp ((t - s) A) (H (γ s))` for all `s, t` in `J`; and
conversely `H⁻¹` maps the pieces of linear orbits in `H(N)` to solutions of `x' = f x`. -/
theorem hartman_grobman [FiniteDimensional ℝ E] {f : E → E} {Ω : Set E} (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω)
    {p : E} (hp : p ∈ Ω) (hfp : f p = 0)
    (hyp : ∀ μ : ℂ, Polynomial.aeval μ (fderiv ℝ f p : E →ₗ[ℝ] E).charpoly = 0 → μ.re ≠ 0) :
    ∃ H : OpenPartialHomeomorph E E, p ∈ H.source ∧ H.source ⊆ Ω ∧ H p = 0 ∧
      (∀ (J : Set ℝ) (γ : ℝ → E), J.OrdConnected → (∀ t ∈ J, γ t ∈ H.source ∧ HasDerivWithinAt γ (f (γ t)) J t) →
        ∀ s ∈ J, ∀ t ∈ J, H (γ t) = exp ((t - s) • fderiv ℝ f p) (H (γ s))) ∧
      ∀ (y : E) (t : ℝ), exp (t • fderiv ℝ f p) y ∈ H.target →
        HasDerivAt (fun t : ℝ => H.symm (exp (t • fderiv ℝ f p) y)) (f (H.symm (exp (t • fderiv ℝ f p) y))) t := by
  set A := fderiv ℝ f p with hA
  obtain ⟨S, U, C, a, hdich⟩ := exists_dichotomy A hyp
  have hCp := hdich.C_pos
  have hap := hdich.a_pos
  set κ : ℝ := a / (8 * C) with hκ
  have hκ0 : 0 < κ := by positivity
  have hstrict : HasStrictFDerivAt f A p :=
    (hf.contDiffAt (hΩ.mem_nhds hp)).hasStrictFDerivAt' ((hf.contDiffAt (hΩ.mem_nhds hp)).differentiableAt one_ne_zero).hasFDerivAt one_ne_zero
  obtain ⟨s, hs, happ⟩ := hstrict.approximates_deriv_on_nhds (c := ⟨κ, hκ0.le⟩) (Or.inr hκ0)
  obtain ⟨δ, hδ, hball⟩ := Metric.nhds_basis_closedBall.mem_iff.1 (inter_mem hs (hΩ.mem_nhds hp))
  have hmem : ∀ x : E, ‖x‖ ≤ δ → p + x ∈ s ∩ Ω := fun x hx => hball (by simpa [dist_eq_norm] using hx)
  set r : E → E := fun x => f (p + x) - A x with hr
  have hrL : ∀ x y : E, ‖x‖ ≤ δ → ‖y‖ ≤ δ → ‖r x - r y‖ ≤ κ * ‖x - y‖ := fun x y hx hy => by
    have h1 := happ (p + x) (hmem x hx).1 (p + y) (hmem y hy).1
    rw [add_sub_add_left_eq_sub] at h1
    have e : r x - r y = f (p + x) - f (p + y) - A (x - y) := by simp only [hr, map_sub]; abel
    rw [e]; exact h1
  have hr0 : r 0 = 0 := by simp [hr, hfp]
  set g : E → E := fun x => r (retract δ x) with hg
  have hgr : ∀ x : E, ‖x‖ ≤ δ → g x = r x := fun x hx => by simp only [hg, retract, if_pos hx]
  have hgL : ∀ x y, ‖g x - g y‖ ≤ 2 * κ * ‖x - y‖ := fun x y =>
    (hrL _ _ (retract_norm hδ x) (retract_norm hδ y)).trans (by
      have := mul_le_mul_of_nonneg_left (retract_lipschitz hδ x y) hκ0.le
      linarith)
  have hgM : ∀ x, ‖g x‖ ≤ κ * δ := fun x => by
    have h1 := hrL _ 0 (retract_norm hδ x) (by simpa using hδ.le)
    rw [hr0, sub_zero, sub_zero] at h1
    exact h1.trans (mul_le_mul_of_nonneg_left (retract_norm hδ x) hκ0.le)
  have hg0 : g 0 = 0 := by rw [hgr 0 (by simpa using hδ.le), hr0]
  have hε : 0 ≤ 2 * κ := by positivity
  have hfg : ∀ x : E, ‖x‖ ≤ δ → f (p + x) = A x + g x := fun x hx => by rw [hgr x hx]; simp [hr]
  obtain ⟨Ψ, hΨ⟩ := exists_global_flow (A := A) hε hgL hgM
  obtain ⟨H₀, hH0, hconj, -⟩ := global_linearization hdich hε (by rw [hκ]; field_simp; norm_num) hgL hgM hg0 hΨ
  let H : OpenPartialHomeomorph E E :=
    ((Homeomorph.subRight p).trans H₀).toOpenPartialHomeomorph.restrOpen (Metric.ball p δ) Metric.isOpen_ball
  have hHs : H.source = Metric.ball p δ := by simp [H]
  have hHa : ∀ x, H x = H₀ (x - p) := fun x => rfl
  have hHi : ∀ y, H.symm y = H₀.symm y + p := fun y => rfl
  have hnorm : ∀ x ∈ H.source, ‖x - p‖ ≤ δ := fun x hx => by
    rw [hHs, Metric.mem_ball, dist_eq_norm] at hx; exact hx.le
  have hlip : LipschitzWith (‖A‖₊ + ⟨2 * κ, hε⟩) fun x => A x + g x := by
    refine A.lipschitz.add (LipschitzWith.of_dist_le_mul fun x y => ?_)
    rw [dist_eq_norm, dist_eq_norm]; exact hgL x y
  refine ⟨H, by rw [hHs]; exact Metric.mem_ball_self hδ, fun x hx => ?_, by rw [hHa, sub_self, hH0], ?_, ?_⟩
  · have := (hmem (x - p) (hnorm x hx)).2
    rwa [add_sub_cancel] at this
  · intro J γ hJ hγ
    have key : ∀ s ∈ J, ∀ t ∈ J, s ≤ t → H (γ t) = exp ((t - s) • A) (H (γ s)) := by
      intro s hs t ht hst
      have hsub : Icc s t ⊆ J := hJ.out hs ht
      have h1 : EqOn (fun u => γ u - p) (fun u => Ψ (γ s - p) (u - s)) (Icc s t) := by
        refine ODE_solution_unique (v := fun _ x => A x + g x) (fun _ => hlip) ?_ ?_ ?_ ?_ ?_
        · exact fun u hu => (((hγ u (hsub hu)).2.continuousWithinAt).mono hsub).sub continuousWithinAt_const
        · intro u hu
          have hu' := hsub (Ico_subset_Icc_self hu)
          have h2 := ((hγ u hu').2.mono hsub).sub_const p
          rw [← add_sub_cancel p (γ u), hfg _ (hnorm _ (hγ u hu').1)] at h2
          refine (h2.congr_deriv ?_).mono_of_mem_nhdsWithin (Icc_mem_nhdsGE_of_mem hu)
          simp
        · have : Continuous (Ψ (γ s - p)) := continuous_iff_continuousAt.2 fun t =>
            ((hΨ _).1.deriv t trivial).continuousAt
          exact (this.comp (by fun_prop)).continuousOn
        · intro u _
          exact (((hΨ (γ s - p)).1.deriv (u - s) trivial).comp_sub_const u s).hasDerivWithinAt
        · simp only [sub_self]; exact (hΨ _).1.init.symm
      have h2 : γ t - p = Ψ (γ s - p) (t - s) := h1 (right_mem_Icc.2 hst)
      rw [hHa, hHa, h2, hconj]
    intro s hs t ht
    rcases le_total s t with hst | hst
    · exact key s hs t ht hst
    · haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
      rw [key t ht s hs hst]
      change _ = (exp ((t - s) • A) * exp ((s - t) • A)) (H (γ t))
      rw [← exp_add, show t - s + (s - t) = 0 by ring, zero_smul, exp_zero]; rfl
  · intro y t ht
    have h1 : ∀ t : ℝ, H.symm (exp (t • A) y) = Ψ (H₀.symm y) t + p := fun t => by
      rw [hHi, H₀.symm_apply_eq.2]
      rw [hconj, H₀.apply_symm_apply]
    have h2 := hnorm _ (H.map_target ht)
    have h3 := hfg _ h2
    rw [add_sub_cancel] at h3
    rw [h3]
    simp only [h1, add_sub_cancel_right]
    exact ((hΨ _).1.deriv t trivial).add_const p

end Thousand.HartmanGrobman
