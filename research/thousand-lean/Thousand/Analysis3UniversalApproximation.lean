import Mathlib.Analysis.Calculus.BumpFunction.Convolution
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
import Mathlib.Analysis.Normed.Algebra.Exponential
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.Analysis.Normed.Group.Quotient
import Mathlib.Analysis.Calculus.ContDiff.Polynomial

/-! # The universal approximation theorem -/

open Filter Topology Set MeasureTheory Polynomial Matrix
open scoped ContDiff Convolution

namespace Thousand.UniversalApproximation

/-! ## Polynomials -/

/-- A smooth function whose `k`-th derivative vanishes is a polynomial of degree less than `k`. -/
lemma polynomial_of_iteratedDeriv (k : ℕ) : ∀ g : ℝ → ℝ, ContDiff ℝ ∞ g → (∀ x, iteratedDeriv k g x = 0) →
    ∃ p : ℝ[X], p.degree < k ∧ ∀ x, g x = p.eval x := by
  induction k with
  | zero => intro g _ h; exact ⟨0, by simp, fun x => by simpa using h x⟩
  | succ k ih =>
    intro g hg h
    have hg' : ContDiff ℝ ∞ (deriv g) := (contDiff_infty_iff_deriv.1 hg).2
    obtain ⟨q, hq, hgq⟩ := ih (deriv g) hg' fun x => by rw [← iteratedDeriv_succ']; exact h x
    let p : ℝ[X] := ∑ i ∈ Finset.range k, C (q.coeff i / (i + 1)) * X ^ (i + 1)
    have hqs : q = ∑ i ∈ Finset.range k, C (q.coeff i) * X ^ i := by
      ext m
      simp only [finsetSum_coeff, coeff_C_mul_X_pow, Finset.sum_ite_eq, Finset.mem_range]
      split_ifs with hm
      · rfl
      · exact coeff_eq_zero_of_degree_lt (hq.trans_le (by exact_mod_cast not_lt.1 hm))
    have hp : ∀ x, HasDerivAt (fun x => p.eval x) (q.eval x) x := fun x => by
      have e : p.derivative = q := by
        conv_rhs => rw [hqs]
        rw [derivative_sum]
        refine Finset.sum_congr rfl fun i _ => ?_
        rw [derivative_C_mul_X_pow]
        congr 2
        push_cast; field_simp
      rw [← e]; exact p.hasDerivAt x
    have hd : ∀ x, HasDerivAt (fun x => g x - p.eval x) 0 x := fun x => by
      have := ((hg.differentiable (by simp)).differentiableAt.hasDerivAt (x := x)).sub (hp x)
      rwa [hgq, sub_self] at this
    have hc : ∀ x, g x - p.eval x = g 0 - p.eval 0 := fun x =>
      is_const_of_deriv_eq_zero (fun x => (hd x).differentiableAt) (fun x => (hd x).deriv) x 0
    refine ⟨p + C (g 0 - p.eval 0), ?_, fun x => by rw [eval_add, eval_C, ← hc x]; ring⟩
    have h1 : p.degree < (k + 1 : ℕ) := by
      refine (degree_sum_le _ _).trans_lt ((Finset.sup_lt_iff (by exact_mod_cast WithBot.bot_lt_coe _)).2 fun i hi => ?_)
      refine (degree_C_mul_X_pow_le _ _).trans_lt ?_
      have := Finset.mem_range.1 hi
      exact_mod_cast Nat.succ_lt_succ this
    exact (degree_add_le _ _).trans_lt (max_lt h1 (degree_C_le.trans_lt (by exact_mod_cast Nat.succ_pos k)))

lemma nodes_inj (k : ℕ) : Set.InjOn (fun i : ℕ => (i : ℝ) / (k + 1)) (Finset.range k : Set ℕ) := by
  intro i _ j _ h
  have h : (i : ℝ) / (k + 1) = (j : ℝ) / (k + 1) := h
  have hk : (k : ℝ) + 1 ≠ 0 := by positivity
  rw [div_left_inj' hk] at h
  exact_mod_cast h

lemma eval_interpolate (k : ℕ) (r : ℕ → ℝ) (x : ℝ) :
    (Lagrange.interpolate (Finset.range k) (fun i : ℕ => (i : ℝ) / (k + 1)) r).eval x =
      ∑ i ∈ Finset.range k, r i * (Lagrange.basis (Finset.range k) (fun i : ℕ => (i : ℝ) / (k + 1)) i).eval x := by
  rw [Lagrange.interpolate_apply, eval_finsetSum]
  exact Finset.sum_congr rfl fun i _ => by rw [eval_mul, eval_C]

/-- A pointwise limit of polynomials of degree less than `k` is a polynomial. -/
lemma polynomial_of_tendsto {k : ℕ} {p : ℕ → ℝ[X]} (hp : ∀ n, (p n).degree < k) {σ : ℝ → ℝ}
    (h : ∀ x, Tendsto (fun n => (p n).eval x) atTop (𝓝 (σ x))) : ∃ q : ℝ[X], ∀ x, σ x = q.eval x := by
  refine ⟨Lagrange.interpolate (Finset.range k) (fun i : ℕ => (i : ℝ) / (k + 1)) fun i => σ ((i : ℝ) / (k + 1)), fun x => ?_⟩
  refine tendsto_nhds_unique (h x) ?_
  have e : ∀ n, (p n).eval x = ∑ i ∈ Finset.range k, (p n).eval ((i : ℝ) / (k + 1)) *
      (Lagrange.basis (Finset.range k) (fun i : ℕ => (i : ℝ) / (k + 1)) i).eval x := fun n => by
    rw [← eval_interpolate, ← Lagrange.eq_interpolate (nodes_inj k) (by rw [Finset.card_range]; exact hp n)]
  simp only [e, eval_interpolate]
  exact tendsto_finsetSum _ fun i _ => (h _).mul_const _

/-! ## The closed span of the ridge functions -/

lemma integral_mem {E X : Type*} [MeasurableSpace X] {μ : Measure X} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    (S : Submodule ℝ E) (hS : IsClosed (S : Set E)) {f : X → E} (hf : Integrable f μ) (h : ∀ x, f x ∈ S) :
    ∫ x, f x ∂μ ∈ S := by
  by_contra hcon
  obtain ⟨L, u, h1, h2⟩ := geometric_hahn_banach_closed_point S.convex hS hcon
  have h3 : ∀ y ∈ S, L y = 0 := by
    intro y hy
    by_contra h0
    have := h1 (((u + 1) / L y) • y) (S.smul_mem _ hy)
    rw [map_smul, smul_eq_mul, div_mul_cancel₀ _ h0] at this
    linarith
  have h4 := h1 0 S.zero_mem
  rw [← L.integral_comp_comm hf] at h2
  simp only [h3 _ (h _), integral_zero] at h2
  rw [map_zero] at h4; linarith

variable {n : ℕ} {K : Set (Fin n → ℝ)}

/-- The linear function `x ↦ w ⬝ x` on `K`. -/
def lin (w : Fin n → ℝ) : C(K, ℝ) := ⟨fun x => w ⬝ᵥ x.1, by fun_prop⟩

/-- The ridge function `x ↦ h (w ⬝ x + b)` on `K`. -/
def ridge {h : ℝ → ℝ} (hh : Continuous h) (w : Fin n → ℝ) (b : ℝ) : C(K, ℝ) :=
  ⟨fun x => h (w ⬝ᵥ x.1 + b), by fun_prop⟩

/-- The closed span of the functions computed by the neurons. -/
def S (K : Set (Fin n → ℝ)) {σ : ℝ → ℝ} (hσ : Continuous σ) : Submodule ℝ C(K, ℝ) :=
  (Submodule.span ℝ (range fun p : (Fin n → ℝ) × ℝ => ridge hσ p.1 p.2)).topologicalClosure

variable [CompactSpace K] {σ : ℝ → ℝ} (hσ : Continuous σ)

lemma isClosed_S : IsClosed (S K hσ : Set C(K, ℝ)) := Submodule.isClosed_topologicalClosure _

lemma ridge_mem (w : Fin n → ℝ) (b : ℝ) : ridge hσ w b ∈ S K hσ :=
  Submodule.le_topologicalClosure _ (Submodule.subset_span ⟨(w, b), rfl⟩)

/-- Smoothing by convolution stays in the closed span. -/
lemma ridge_convolution_mem {φ : ℝ → ℝ} (hφ : Continuous φ) (hφc : HasCompactSupport φ) {g : ℝ → ℝ} (hg : Continuous g)
    (hgφ : ∀ x, g x = ∫ t, φ t * σ (x - t)) (w : Fin n → ℝ) (b : ℝ) : ridge hg w b ∈ S K hσ := by
  let F : ℝ → C(K, ℝ) := fun t => φ t • ridge hσ w (b - t)
  have hF : Continuous F := hφ.smul (ContinuousMap.continuous_of_continuous_uncurry _ (by
    change Continuous fun p : ℝ × K => σ (w ⬝ᵥ p.2.1 + (b - p.1))
    fun_prop))
  have hFi : Integrable F := hF.integrable_of_hasCompactSupport hφc.smul_right
  have e : ridge hg w b = ∫ t, F t := by
    ext x
    have h1 := (ContinuousMap.evalCLM ℝ x).integral_comp_comm hFi
    refine Eq.trans ?_ h1
    change g (w ⬝ᵥ x.1 + b) = ∫ t, φ t * σ (w ⬝ᵥ x.1 + (b - t))
    rw [hgφ]; simp only [add_sub_assoc]
  rw [e]
  exact integral_mem _ (isClosed_S hσ) hFi fun t => (S K hσ).smul_mem _ (ridge_mem hσ _ _)

/-- Differentiation with respect to the weight stays in the closed span. -/
lemma derivative_mem {g : ℝ → ℝ} (hg : ContDiff ℝ ∞ g) (w : Fin n → ℝ)
    (h : ∀ (s b : ℝ), ridge hg.continuous (s • w) b ∈ S K hσ) (j : ℕ) : ∀ s b : ℝ,
      lin w ^ j * ridge (hg.continuous_iteratedDeriv j (by exact_mod_cast le_top)) (s • w) b ∈ S K hσ := by
  have hD : ∀ j, Continuous (iteratedDeriv j g) := fun j => hg.continuous_iteratedDeriv j (by exact_mod_cast le_top)
  have hD' : ∀ j y, HasDerivAt (iteratedDeriv j g) (iteratedDeriv (j + 1) g y) y := fun j y => by
    rw [iteratedDeriv_succ]
    exact (hg.differentiable_iteratedDeriv j (by exact_mod_cast WithTop.coe_lt_top j)).differentiableAt.hasDerivAt
  induction j with
  | zero =>
    intro s b
    rw [pow_zero, one_mul]
    have : ridge (hD 0) (s • w) b = (ridge hg.continuous (s • w) b : C(K, ℝ)) := by ext x; simp [ridge]
    rw [this]; exact h s b
  | succ j ih =>
    intro s b
    let c : ℝ → C(K, ℝ) := fun s => lin w ^ (j + 1) * ridge (hD (j + 1)) (s • w) b
    have hc : Continuous c := ContinuousMap.continuous_of_continuous_uncurry _ (by
      have := hD (j + 1)
      change Continuous fun p : ℝ × K => (w ⬝ᵥ p.2.1) ^ (j + 1) * iteratedDeriv (j + 1) g ((p.1 • w) ⬝ᵥ p.2.1 + b)
      fun_prop)
    have hint : ∀ t, (∫ r in s..t, c r) = lin w ^ j * ridge (hD j) (t • w) b - lin w ^ j * ridge (hD j) (s • w) b := by
      intro t
      ext x
      have h1 := (ContinuousMap.evalCLM ℝ x).intervalIntegral_comp_comm (hc.intervalIntegrable (μ := volume) s t)
      refine h1.symm.trans ?_
      change (∫ r in s..t, (w ⬝ᵥ x.1) ^ (j + 1) * iteratedDeriv (j + 1) g ((r • w) ⬝ᵥ x.1 + b)) =
        (w ⬝ᵥ x.1) ^ j * iteratedDeriv j g ((t • w) ⬝ᵥ x.1 + b) - (w ⬝ᵥ x.1) ^ j * iteratedDeriv j g ((s • w) ⬝ᵥ x.1 + b)
      simp only [smul_dotProduct, smul_eq_mul]
      refine intervalIntegral.integral_eq_sub_of_hasDerivAt
        (f := fun r => (w ⬝ᵥ x.1) ^ j * iteratedDeriv j g (r * (w ⬝ᵥ x.1) + b)) (fun r _ => ?_) ?_
      · have h2 : HasDerivAt (fun r : ℝ => r * (w ⬝ᵥ x.1) + b) (w ⬝ᵥ x.1) r := by
          simpa using ((hasDerivAt_id r).mul_const (w ⬝ᵥ x.1)).add_const b
        have h3 := ((hD' j _).comp r h2).const_mul ((w ⬝ᵥ x.1) ^ j)
        refine h3.congr_deriv ?_
        ring
      · have := hD (j + 1)
        exact Continuous.intervalIntegrable (by fun_prop) _ _
    have hder : HasDerivAt (fun t => ∫ r in s..t, c r) (c s) s := (hc.integral_hasStrictDerivAt s s).hasDerivAt
    have hmem : ∀ t, (∫ r in s..t, c r) ∈ S K hσ := fun t => by
      rw [hint]; exact (S K hσ).sub_mem (ih _ _) (ih _ _)
    exact (isClosed_S hσ).mem_of_tendsto (hasDerivAt_iff_tendsto_slope.1 hder)
      (Eventually.of_forall fun t => (S K hσ).smul_mem _ ((S K hσ).sub_mem (hmem _) (hmem _)))

/-- If `σ` is not a polynomial, the closed span contains all powers of linear functions. -/
lemma pow_mem_S (hnp : ¬ ∃ p : ℝ[X], ∀ x, σ x = p.eval x) (w : Fin n → ℝ) (j : ℕ) : lin w ^ j ∈ S K hσ := by
  by_contra hcon
  refine hnp ?_
  let φ : ℕ → ContDiffBump (0 : ℝ) := fun i => ⟨1 / (2 * (i + 1)), 1 / (i + 1), by positivity, by
    rw [div_lt_div_iff₀ (by positivity) (by positivity)]; linarith [(Nat.cast_nonneg i : (0 : ℝ) ≤ i)]⟩
  let g : ℕ → ℝ → ℝ := fun i => (φ i).normed volume ⋆[ContinuousLinearMap.lsmul ℝ ℝ, volume] σ
  have hg : ∀ i, ContDiff ℝ ∞ (g i) := fun i =>
    HasCompactSupport.contDiff_convolution_left (μ := (volume : Measure ℝ)) (ContinuousLinearMap.lsmul ℝ ℝ)
      (φ i).hasCompactSupport_normed (φ i).contDiff_normed hσ.locallyIntegrable
  have hlim : ∀ x, Tendsto (fun i => g i x) atTop (𝓝 (σ x)) := fun x =>
    ContDiffBump.convolution_tendsto_right_of_continuous (μ := volume) (φ := φ)
      (show Tendsto (fun i : ℕ => 1 / ((i : ℝ) + 1)) atTop (𝓝 0) from tendsto_one_div_add_atTop_nhds_zero_nat) hσ x
  have h0 : ∀ i b, iteratedDeriv j (g i) b = 0 := by
    intro i b
    by_contra hne
    have h1 := derivative_mem (K := K) hσ (hg i) w (fun s b => ridge_convolution_mem hσ ((φ i).continuous_normed (μ := volume))
      (φ i).hasCompactSupport_normed _ (fun x => rfl) _ _) j 0 b
    refine hcon ?_
    have h2 := (S K hσ).smul_mem (iteratedDeriv j (g i) b)⁻¹ h1
    convert h2 using 1
    ext x
    change _ = (iteratedDeriv j (g i) b)⁻¹ * ((w ⬝ᵥ x.1) ^ j * iteratedDeriv j (g i) (((0 : ℝ) • w) ⬝ᵥ x.1 + b))
    rw [zero_smul, zero_dotProduct, zero_add]
    change (w ⬝ᵥ x.1) ^ j = _
    field_simp
  choose p hp hgp using fun i => polynomial_of_iteratedDeriv j (g i) (hg i) (h0 i)
  exact polynomial_of_tendsto hp fun x => by simpa only [hgp] using hlim x

/-- If `σ` is not a polynomial, the closed span is everything. -/
lemma S_eq_top (hnp : ¬ ∃ p : ℝ[X], ∀ x, σ x = p.eval x) : S K hσ = ⊤ := by
  have hexp : ∀ w : Fin n → ℝ, NormedSpace.exp (lin w : C(K, ℝ)) ∈ S K hσ := fun w =>
    (isClosed_S hσ).mem_of_tendsto (NormedSpace.expSeries_hasSum_exp (𝕂 := ℝ) (lin w : C(K, ℝ)))
      (Eventually.of_forall fun s => (S K hσ).sum_mem fun j _ => by
        rw [NormedSpace.expSeries_apply_eq]; exact (S K hσ).smul_mem _ (pow_mem_S hσ hnp w j))
  let M : Submonoid C(K, ℝ) :=
    { carrier := range fun w : Fin n → ℝ => NormedSpace.exp (lin w : C(K, ℝ))
      one_mem' := ⟨0, by
        have : (lin 0 : C(K, ℝ)) = 0 := by ext x; simp [lin]
        simp only [this, NormedSpace.exp_zero]⟩
      mul_mem' := by
        rintro _ _ ⟨w, rfl⟩ ⟨w', rfl⟩
        refine ⟨w + w', ?_⟩
        have : (lin (w + w') : C(K, ℝ)) = lin w + lin w' := by ext x; simp [lin, add_dotProduct]
        simp only [this]
        exact NormedSpace.exp_add }
  have h1 : (Algebra.adjoin ℝ (M : Set C(K, ℝ))).topologicalClosure = ⊤ := by
    refine ContinuousMap.subalgebra_topologicalClosure_eq_top_of_separatesPoints _ fun x y hxy => ?_
    obtain ⟨i, hi⟩ : ∃ i, x.1 i ≠ y.1 i := by
      by_contra hcon
      push Not at hcon
      exact hxy (Subtype.ext (funext hcon))
    refine ⟨_, ⟨NormedSpace.exp (lin (Pi.single i 1)), Algebra.subset_adjoin ⟨_, rfl⟩, rfl⟩, ?_⟩
    have e : ∀ z : K, NormedSpace.exp (lin (Pi.single i 1) : C(K, ℝ)) z = Real.exp (z.1 i) := fun z => by
      have h2 := NormedSpace.map_exp (ContinuousMap.evalAlgHom ℝ ℝ z) (continuous_eval_const z)
        (lin (Pi.single i 1) : C(K, ℝ))
      refine h2.trans ?_
      rw [Real.exp_eq_exp_ℝ]; congr 1
      simp [lin]
    change NormedSpace.exp (lin (Pi.single i 1) : C(K, ℝ)) x ≠ NormedSpace.exp (lin (Pi.single i 1) : C(K, ℝ)) y
    rw [e, e]; exact fun h => hi (Real.exp_injective h)
  rw [eq_top_iff]
  intro f _
  have h2 : f ∈ (Algebra.adjoin ℝ (M : Set C(K, ℝ))).topologicalClosure := h1 ▸ Algebra.mem_top
  have h3 : (Algebra.adjoin ℝ (M : Set C(K, ℝ)) : Set C(K, ℝ)) ⊆ S K hσ := by
    intro f hf
    have hf : f ∈ Subalgebra.toSubmodule (Algebra.adjoin ℝ (M : Set C(K, ℝ))) := hf
    rw [Algebra.adjoin_eq_span, Submonoid.closure_eq] at hf
    exact Submodule.span_le.2 (by rintro _ ⟨w, rfl⟩; exact hexp w) hf
  exact closure_minimal h3 (isClosed_S hσ) h2

/-- Q7894110, **Universal approximation theorem** (arbitrary width): let `σ : ℝ → ℝ` be continuous. Then `σ` is not a
polynomial if and only if for all `n`, `m`, all compact `K ⊆ ℝⁿ`, all continuous `f : K → ℝᵐ` and all `ε > 0` there is a
network with one hidden layer, `g x = C (σ ∘ (A x + b))`, with `‖f x - g x‖ < ε` on `K`. -/
theorem universal_approximation {σ : ℝ → ℝ} (hσ : Continuous σ) :
    (¬ ∃ p : ℝ[X], ∀ x, σ x = p.eval x) ↔
      ∀ (n m : ℕ) (K : Set (Fin n → ℝ)), IsCompact K → ∀ f : (Fin n → ℝ) → (Fin m → ℝ), ContinuousOn f K → ∀ ε > 0,
        ∃ (k : ℕ) (A : Matrix (Fin k) (Fin n) ℝ) (b : Fin k → ℝ) (C : Matrix (Fin m) (Fin k) ℝ),
          ∀ x ∈ K, ‖f x - C *ᵥ (fun i => σ ((A *ᵥ x + b) i))‖ < ε := by
  constructor
  · intro hnp n m K hK f hf ε hε
    haveI : CompactSpace K := isCompact_iff_compactSpace.1 hK
    -- approximate every component by an element of the span
    have h1 : ∀ j : Fin m, ∃ c : (Fin n → ℝ) × ℝ →₀ ℝ, ∀ x : K, |f x.1 j - c.sum fun p r => r * σ (p.1 ⬝ᵥ x.1 + p.2)| < ε := by
      intro j
      let F : C(K, ℝ) := ⟨fun x => f x.1 j, (continuous_apply j).comp (continuousOn_iff_continuous_restrict.1 hf)⟩
      have hF : F ∈ S K hσ := by rw [S_eq_top hσ hnp]; trivial
      obtain ⟨G, hG, hFG⟩ := Metric.mem_closure_iff.1 (show F ∈ closure _ from hF) ε hε
      obtain ⟨c, rfl⟩ := Finsupp.mem_span_range_iff_exists_finsupp.1 hG
      refine ⟨c, fun x => lt_of_le_of_lt (le_of_eq ?_) ((ContinuousMap.dist_apply_le_dist x).trans_lt hFG)⟩
      rw [Real.dist_eq]; congr 2
      rw [Finsupp.sum, Finsupp.sum, ContinuousMap.coe_sum, Finset.sum_apply]; rfl
    choose c hc using h1
    let s : Finset ((Fin n → ℝ) × ℝ) := Finset.univ.biUnion fun j => (c j).support
    let e := s.equivFin
    refine ⟨s.card, fun i => (e.symm i).1.1, fun i => (e.symm i).1.2, fun j i => c j (e.symm i).1, fun x hx => ?_⟩
    rw [pi_norm_lt_iff hε]
    intro j
    have h2 := hc j ⟨x, hx⟩
    rw [Real.norm_eq_abs]
    refine lt_of_le_of_lt (le_of_eq ?_) h2
    congr 1
    change f x j - ∑ i, c j (e.symm i).1 * σ ((e.symm i).1.1 ⬝ᵥ x + (e.symm i).1.2) = _
    congr 1
    rw [Equiv.sum_comp e.symm (fun p => c j p.1 * σ (p.1.1 ⬝ᵥ x + p.1.2)),
      Finset.sum_coe_sort s (fun p => c j p * σ (p.1 ⬝ᵥ x + p.2))]
    refine (Finset.sum_subset (fun p hp => Finset.mem_biUnion.2 ⟨j, Finset.mem_univ j, hp⟩) fun p _ hp => ?_).symm
    rw [Finsupp.notMem_support_iff.1 hp, zero_mul]
  · rintro h ⟨p, hp⟩
    set k := p.natDegree + 1 with hk
    let v : ℕ → ℝ := fun i => (i : ℝ) / (k + 1)
    have hv : ∀ i ∈ Finset.range k, v i < 1 ∧ 0 ≤ v i := fun i hi => by
      have h1 : (i : ℝ) < k := by exact_mod_cast Finset.mem_range.1 hi
      refine ⟨(div_lt_one (by positivity)).2 (by linarith), by positivity⟩
    let N : ℝ[X] := Lagrange.nodal (Finset.range k) v
    have hN1 : N.eval 1 ≠ 0 := by
      rw [Lagrange.eval_nodal]
      exact Finset.prod_ne_zero_iff.2 fun i hi => (sub_pos.2 (hv i hi).1).ne'
    let B : ℝ := ∑ i ∈ Finset.range k, |(Lagrange.basis (Finset.range k) v i).eval 1|
    have hB : 0 ≤ B := Finset.sum_nonneg fun _ _ => abs_nonneg _
    obtain ⟨m, A, b, C', hA⟩ := h 1 1 (Icc 0 1) isCompact_Icc (fun x _ => N.eval (x 0))
      (by fun_prop) (|N.eval 1| / (1 + B)) (by positivity)
    -- the network computes a polynomial of degree less than `k`
    let q : ℝ[X] := ∑ i, C (C' 0 i) * p.comp (C (A i 0) * X + C (b i))
    have hq : ∀ t : ℝ, (C' *ᵥ (fun i => σ ((A *ᵥ (fun _ => t) + b) i))) 0 = q.eval t := fun t => by
      simp [q, eval_finsetSum, mulVec, dotProduct, hp]
    have hqd : q.degree < k := by
      refine (degree_sum_le _ _).trans_lt ((Finset.sup_lt_iff (by exact_mod_cast WithBot.bot_lt_coe _)).2 fun i _ => ?_)
      refine degree_le_natDegree.trans_lt (WithBot.coe_lt_coe.2 ?_)
      exact Nat.lt_succ_of_le ((natDegree_C_mul_le _ _).trans (natDegree_comp_le.trans
        ((Nat.mul_le_mul_left _ natDegree_linear_le).trans (mul_one _).le)))
    have happ : ∀ t ∈ Icc (0 : ℝ) 1, |N.eval t - q.eval t| < |N.eval 1| / (1 + B) := fun t ht => by
      have h1 := hA (fun _ => t) ⟨fun _ => ht.1, fun _ => ht.2⟩
      have h2 := (norm_le_pi_norm _ 0).trans_lt h1
      rw [Pi.sub_apply, hq, Real.norm_eq_abs] at h2
      exact h2
    have h1 : q.eval 1 = ∑ i ∈ Finset.range k, q.eval (v i) * (Lagrange.basis (Finset.range k) v i).eval 1 := by
      rw [← eval_interpolate, ← Lagrange.eq_interpolate (nodes_inj k) (by rw [Finset.card_range]; exact hqd)]
    have h2 : |q.eval 1| ≤ |N.eval 1| / (1 + B) * B := by
      rw [h1, Finset.mul_sum]
      refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i hi => ?_)
      rw [abs_mul]
      refine mul_le_mul_of_nonneg_right ?_ (abs_nonneg _)
      have h3 := happ (v i) ⟨(hv i hi).2, (hv i hi).1.le⟩
      rw [show N.eval (v i) = 0 from Lagrange.eval_nodal_at_node hi, zero_sub, abs_neg] at h3
      exact h3.le
    have h3 := happ 1 ⟨zero_le_one, le_rfl⟩
    have h4 : |N.eval 1| ≤ |N.eval 1 - q.eval 1| + |q.eval 1| := by
      have := abs_add_le (N.eval 1 - q.eval 1) (q.eval 1)
      rwa [sub_add_cancel] at this
    have h5 : |N.eval 1| / (1 + B) + |N.eval 1| / (1 + B) * B = |N.eval 1| := by field_simp
    linarith

end Thousand.UniversalApproximation
