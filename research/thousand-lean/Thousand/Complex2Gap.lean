import Mathlib.Analysis.Complex.CauchyIntegral
import Mathlib.Analysis.Complex.LocallyUniformLimit
import Mathlib.Analysis.Analytic.Uniqueness
import Mathlib.Analysis.Analytic.Constructions
import Mathlib.Tactic

/-!
# The Ostrowski–Hadamard gap theorem
-/

set_option autoImplicit false

open Filter Topology Set Metric

namespace Thousand.GapTheorem

/-- The substitution `w ↦ (w^m + w^(m+1)) / 2`. -/
noncomputable def φ (m : ℕ) (w : ℂ) : ℂ := (w ^ m + w ^ (m + 1)) / 2

theorem φ_eq (m : ℕ) (w : ℂ) : φ m w = w ^ m * ((1 + w) / 2) := by rw [φ, pow_succ]; ring

theorem φ_pow (m p : ℕ) (w : ℂ) :
    φ m w ^ p = ∑ i : Fin (p + 1), (p.choose i : ℂ) / 2 ^ p * w ^ (m * p + i) := by
  rw [φ_eq, mul_pow, div_pow, add_comm 1 w, add_pow, Finset.sum_range, mul_div_assoc', Finset.mul_sum,
    Finset.sum_div]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [one_pow, mul_one, pow_add, pow_mul]; ring

/-- The closed unit disc is mapped into the open disc, except for the point `1`. -/
theorem norm_φ_lt {m : ℕ} (hm : 1 ≤ m) {w : ℂ} (hw : ‖w‖ ≤ 1) (h1 : w ≠ 1) : ‖φ m w‖ < 1 := by
  have h2 : ‖(1 + w) / 2‖ < 1 := by
    have h3 : ‖1 + w‖ < 2 := by
      have h4 : ‖1 + w‖ ^ 2 + ‖1 - w‖ ^ 2 = 2 * (1 + ‖w‖ ^ 2) := by
        have := parallelogram_law_with_norm ℝ (1 : ℂ) w
        simp only [norm_one] at this; nlinarith
      have h5 : 0 < ‖1 - w‖ := norm_pos_iff.2 (sub_ne_zero.2 (Ne.symm h1))
      have h6 := norm_nonneg w
      nlinarith [norm_nonneg (1 + w), sq_nonneg (‖1 + w‖ - 2)]
    rw [norm_div, Complex.norm_ofNat]; linarith
  rw [φ_eq, norm_mul, norm_pow]
  calc ‖w‖ ^ m * ‖(1 + w) / 2‖ ≤ 1 * ‖(1 + w) / 2‖ := by gcongr; exact pow_le_one₀ (norm_nonneg _) hw
    _ < 1 := by rwa [one_mul]

variable {p : ℕ → ℕ} {α : ℕ → ℂ}

/-- The exponents which occur in the expansion of `∑ α k φ(w)^(p k)`. -/
def e (m : ℕ) (p : ℕ → ℕ) (x : Σ k, Fin (p k + 1)) : ℕ := m * p x.1 + x.2

theorem e_injective {m : ℕ} (hm : ∀ k, (m + 1) * p k < m * p (k + 1)) (hp : StrictMono p) :
    Function.Injective (e m p) := by
  have key {k l : ℕ} (h : k < l) (i : Fin (p k + 1)) (j : Fin (p l + 1)) :
      e m p ⟨k, i⟩ < e m p ⟨l, j⟩ := by
    have h1 : (i : ℕ) ≤ p k := Nat.lt_succ_iff.1 i.2
    have h2 : m * p (k + 1) ≤ m * p l := Nat.mul_le_mul_left _ (hp.monotone h)
    have h3 := hm k
    simp only [e]
    have : (m + 1) * p k = m * p k + p k := by ring
    omega
  rintro ⟨k, i⟩ ⟨l, j⟩ h
  rcases lt_trichotomy k l with hkl | rfl | hkl
  · exact absurd h (key hkl i j).ne
  · simp only [e] at h
    have : i = j := Fin.ext (by omega)
    rw [this]
  · exact absurd h (key hkl j i).ne'

/-- The coefficients of `∑ α k φ(w)^(p k)`. -/
noncomputable def c (m : ℕ) (p : ℕ → ℕ) (α : ℕ → ℂ) : ℕ → ℂ :=
  Function.extend (e m p) (fun x => α x.1 * ((p x.1).choose x.2 / 2 ^ p x.1)) 0

theorem summable_sigma {m : ℕ} {r : ℝ} (hr : 0 ≤ r)
    (hs : Summable fun k => ‖α k‖ * ‖φ m r‖ ^ p k) :
    Summable fun x : Σ k, Fin (p k + 1) =>
      ‖α x.1 * ((p x.1).choose x.2 / 2 ^ p x.1)‖ * r ^ e m p x := by
  refine (summable_sigma_of_nonneg fun x => by positivity).2 ⟨fun k => (hasSum_fintype _).summable, ?_⟩
  refine hs.congr fun k => ?_
  rw [tsum_fintype, ← norm_pow, φ_pow]
  have h1 : ∑ i : Fin (p k + 1), ((p k).choose i : ℂ) / 2 ^ p k * (r : ℂ) ^ (m * p k + i) =
      ((∑ i : Fin (p k + 1), ((p k).choose i : ℝ) / 2 ^ p k * r ^ (m * p k + i) : ℝ) : ℂ) := by
    push_cast; rfl
  rw [h1, Complex.norm_real, Real.norm_of_nonneg (Finset.sum_nonneg fun i _ => by positivity), Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp [e, mul_assoc]

/-- The coefficients `c` are the coefficients of the composed series. -/
theorem hasSum_c {m : ℕ} (hinj : Function.Injective (e m p)) {w : ℂ}
    (hs : Summable fun k => ‖α k‖ * ‖φ m (‖w‖ : ℝ)‖ ^ p k) :
    HasSum (fun n => c m p α n * w ^ n) (∑' k, α k * φ m w ^ p k) := by
  have h1 := summable_sigma (norm_nonneg w) hs
  have h2 : Summable fun x : Σ k, Fin (p k + 1) =>
      α x.1 * ((p x.1).choose x.2 / 2 ^ p x.1) * w ^ e m p x :=
    Summable.of_norm (h1.congr fun x => by rw [norm_mul (_ * _), norm_pow])
  have h3 : HasSum (fun x : Σ k, Fin (p k + 1) => α x.1 * ((p x.1).choose x.2 / 2 ^ p x.1) * w ^ e m p x)
      (∑' k, α k * φ m w ^ p k) := by
    convert h2.hasSum using 1
    rw [h2.tsum_sigma' fun k => (hasSum_fintype _).summable]
    refine tsum_congr fun k => ?_
    rw [tsum_fintype, φ_pow, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp [e, mul_assoc]
  refine (hinj.hasSum_iff (f := fun n => c m p α n * w ^ n) fun n hn => ?_).1 (h3.congr_fun ?_)
  · rw [c, Function.extend_apply' _ _ _ (by simpa using hn)]; simp
  · intro x; simp only [Function.comp, c, hinj.extend_apply]

/-- Q4454910, **Ostrowski–Hadamard gap theorem**: let `0 < p 0 < p 1 < …` be integers with
`p (k + 1) ≥ μ p k` for some `μ > 1`, and let `α k` be complex numbers such that the power series
`f z = ∑ α k z^(p k)` has radius of convergence `1`. Then no point of the unit circle is a regular point of
`f`: there is no analytic function near a point `ζ` with `|ζ| = 1` which agrees with `f` inside the disc near
`ζ`. So the unit circle is a natural boundary of `f`. -/
theorem ostrowski_hadamard {μ : ℝ} (hμ : 1 < μ) (hp0 : 0 < p 0) (hgap : ∀ k, μ * p k ≤ p (k + 1))
    (hin : ∀ z : ℂ, ‖z‖ < 1 → Summable fun k => α k * z ^ p k)
    (hout : ∀ z : ℂ, 1 < ‖z‖ → ¬ Summable fun k => α k * z ^ p k) :
    ¬ ∃ ζ : ℂ, ‖ζ‖ = 1 ∧ ∃ g : ℂ → ℂ, AnalyticAt ℂ g ζ ∧
      ∀ᶠ z in 𝓝 ζ, ‖z‖ < 1 → g z = ∑' k, α k * z ^ p k := by
  rintro ⟨ζ, hζ, g, hg, hgf⟩
  have hppos (k : ℕ) : 0 < p k := by
    induction k with
    | zero => exact hp0
    | succ k ih =>
      have h1 : (0 : ℝ) < p k := by exact_mod_cast ih
      have h2 := hgap k
      have : (0 : ℝ) < p (k + 1) := lt_of_lt_of_le (by positivity) h2
      exact_mod_cast this
  have hpm : StrictMono p := strictMono_nat_of_lt_succ fun k => by
    have h1 : (0 : ℝ) < p k := by exact_mod_cast hppos k
    have h2 := hgap k
    have : (p k : ℝ) < p (k + 1) := by nlinarith
    exact_mod_cast this
  -- choice of the exponent `m`
  obtain ⟨m, hm1, hm⟩ : ∃ m : ℕ, 1 ≤ m ∧ ∀ k, (m + 1) * p k < m * p (k + 1) := by
    obtain ⟨m, hm⟩ := exists_nat_gt (1 / (μ - 1))
    have hμ' : 0 < μ - 1 := by linarith
    have hm0 : (0 : ℝ) < m := (by positivity : (0 : ℝ) < 1 / (μ - 1)).trans hm
    refine ⟨m, by exact_mod_cast hm0, fun k => ?_⟩
    rw [div_lt_iff₀ hμ'] at hm
    have h1 : (0 : ℝ) < p k := by exact_mod_cast hppos k
    have : ((m + 1 : ℕ) : ℝ) * p k < m * p (k + 1) := by
      have h2 := mul_le_mul_of_nonneg_left (hgap k) hm0.le
      push_cast; nlinarith
    exact_mod_cast this
  have hinj := e_injective hm hpm
  -- absolute convergence inside the disc
  have habs {r : ℝ} (hr0 : 0 ≤ r) (hr : r < 1) : Summable fun k => ‖α k‖ * r ^ p k := by
    have := (hin r (by simpa [abs_of_nonneg hr0])).norm
    simpa [abs_of_nonneg hr0] using this
  set f : ℂ → ℂ := fun z => ∑' k, α k * z ^ p k with hf
  have hfd : DifferentiableOn ℂ f (ball 0 1) := by
    intro z hz
    rw [mem_ball_zero_iff] at hz
    obtain ⟨r, hr1, hr2⟩ := exists_between hz
    have h1 : DifferentiableOn ℂ f (ball 0 r) := by
      refine Complex.differentiableOn_tsum_of_summable_norm (habs ((norm_nonneg z).trans hr1.le) hr2)
        (fun k => by fun_prop) isOpen_ball fun k w hw => ?_
      rw [mem_ball_zero_iff] at hw
      rw [norm_mul, norm_pow]; gcongr
    exact (h1.differentiableAt (isOpen_ball.mem_nhds (by simpa using hr1))).differentiableWithinAt
  -- the function continued to a neighbourhood of `ζ`
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1 (hg.eventually_analyticAt.and hgf)
  set F : ℂ → ℂ := fun z => if ‖z‖ < 1 then f z else g z with hF
  set Ω : Set ℂ := ball 0 1 ∪ ball ζ δ with hΩ
  have hFg : ∀ z ∈ ball ζ δ, F z = g z := fun z hz => by
    simp only [hF]; split_ifs with h
    · exact ((hball z hz).2 h).symm
    · rfl
  have hFd : DifferentiableOn ℂ F Ω := by
    rintro z (hz | hz)
    · refine DifferentiableAt.differentiableWithinAt ?_
      refine (hfd.differentiableAt (isOpen_ball.mem_nhds hz)).congr_of_eventuallyEq ?_
      filter_upwards [isOpen_ball.mem_nhds hz] with w hw
      exact if_pos (by simpa using hw)
    · refine DifferentiableAt.differentiableWithinAt ?_
      refine (hball z hz).1.differentiableAt.congr_of_eventuallyEq ?_
      filter_upwards [isOpen_ball.mem_nhds hz] with w hw using hFg w hw
  have hφc : Continuous fun w => ζ * φ m w := by unfold φ; fun_prop
  have hφd : Differentiable ℂ fun w => ζ * φ m w := by unfold φ; fun_prop
  have hsub : closedBall (0 : ℂ) 1 ⊆ (fun w => ζ * φ m w) ⁻¹' Ω := by
    intro w hw
    rw [mem_closedBall_zero_iff] at hw
    by_cases h1 : w = 1
    · right
      have : ζ * φ m w = ζ := by rw [h1, φ]; norm_num
      show ζ * φ m w ∈ _
      rw [this]; exact mem_ball_self hδ
    · left
      show ζ * φ m w ∈ _
      rw [mem_ball_zero_iff, norm_mul, hζ, one_mul]; exact norm_φ_lt hm1 hw h1
  obtain ⟨R, hR1, hR⟩ : ∃ R > 1, ball (0 : ℂ) R ⊆ (fun w => ζ * φ m w) ⁻¹' Ω := by
    obtain ⟨η, hη, h⟩ := (isCompact_closedBall (0 : ℂ) 1).exists_thickening_subset_open
      ((isOpen_ball.union isOpen_ball).preimage hφc) hsub
    refine ⟨1 + η, by linarith, ?_⟩
    rwa [thickening_closedBall hη zero_le_one, add_comm] at h
  have hGd : DifferentiableOn ℂ (fun w => F (ζ * φ m w)) (ball 0 R) :=
    hFd.comp hφd.differentiableOn hR
  -- its Taylor series converges absolutely at a point `r > 1`
  obtain ⟨r, hr1, hrR⟩ := exists_between hR1
  have hr0 : 0 < r := by linarith
  let α' : ℕ → ℂ := fun k => α k * ζ ^ p k
  have hα' (k : ℕ) : ‖α' k‖ = ‖α k‖ := by simp [α', hζ]
  have hcirc {t : ℝ} (ht0 : 0 ≤ t) (ht : t < 1) : ‖φ m t‖ < 1 := by
    refine norm_φ_lt hm1 (by simpa [abs_of_nonneg ht0] using ht.le) fun h => ?_
    have : t = 1 := by exact_mod_cast h
    linarith
  obtain ⟨r', hr', hr'R⟩ := exists_between hrR
  have hr'0 : 0 < r' := by linarith
  have hG := (hGd.mono (closedBall_subset_ball hr'R)).hasFPowerSeriesOnBall
    (R := ⟨r', hr'0.le⟩) (c := 0) hr'0
  have hq : HasFPowerSeriesAt (fun w => F (ζ * φ m w)) (FormalMultilinearSeries.ofScalars ℂ (c m p α')) 0 := by
    rw [hasFPowerSeriesAt_iff]
    filter_upwards [ball_mem_nhds (0 : ℂ) one_pos] with w hw
    rw [mem_ball_zero_iff] at hw
    have h1 : Summable fun k => ‖α' k‖ * ‖φ m (‖w‖ : ℝ)‖ ^ p k := by
      simp only [hα']; exact habs (norm_nonneg _) (hcirc (norm_nonneg w) hw)
    have h2 := hasSum_c hinj h1
    have h3 : F (ζ * φ m (0 + w)) = ∑' k, α' k * φ m w ^ p k := by
      have h4 : ‖ζ * φ m w‖ < 1 := by
        rw [norm_mul, hζ, one_mul]
        refine norm_φ_lt hm1 hw.le ?_
        rintro rfl; simp at hw
      rw [zero_add]; simp only [hF, if_pos h4, hf, α', mul_pow, mul_assoc]
    rw [h3]
    refine h2.congr_fun fun n => ?_
    rw [FormalMultilinearSeries.coeff_ofScalars, smul_eq_mul, mul_comm]
  have heq := hG.hasFPowerSeriesAt.eq_formalMultilinearSeries hq
  have hsum : Summable fun n => ‖c m p α' n‖ * r ^ n := by
    have h1 := hG.r_le
    rw [heq] at h1
    have h2 := (FormalMultilinearSeries.ofScalars ℂ (c m p α')).summable_norm_mul_pow
      (r := ⟨r, hr0.le⟩) (lt_of_lt_of_le (ENNReal.coe_lt_coe.2 hr') h1)
    refine h2.congr fun n => ?_
    rw [FormalMultilinearSeries.norm_apply_eq_norm_coef, FormalMultilinearSeries.coeff_ofScalars]; rfl
  -- hence the original series converges at the point `φ r > 1`
  have h1 := hsum.comp_injective hinj
  have h2 := ((summable_sigma_of_nonneg fun x => by
    simp only [Function.comp]; positivity).1 h1).2
  have h3 : Summable fun k => ‖α k‖ * ‖φ m (r : ℂ)‖ ^ p k := by
    refine h2.congr fun k => ?_
    rw [tsum_fintype, ← norm_pow, φ_pow]
    have h1 : ∑ i : Fin (p k + 1), ((p k).choose i : ℂ) / 2 ^ p k * (r : ℂ) ^ (m * p k + i) =
        ((∑ i : Fin (p k + 1), ((p k).choose i : ℝ) / 2 ^ p k * r ^ (m * p k + i) : ℝ) : ℂ) := by
      push_cast; rfl
    rw [h1, Complex.norm_real, Real.norm_of_nonneg (Finset.sum_nonneg fun i _ => by positivity),
      Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp only [Function.comp, c, hinj.extend_apply]
    simp [e, mul_assoc, hα']
  refine hout (φ m r) ?_ (Summable.of_norm (by simpa [norm_mul, norm_pow] using h3))
  have h4 : φ m (r : ℂ) = ((r ^ m * ((1 + r) / 2) : ℝ) : ℂ) := by rw [φ_eq]; push_cast; rfl
  rw [h4, Complex.norm_real, Real.norm_of_nonneg (by positivity)]
  have h5 : 1 ≤ r ^ m := one_le_pow₀ hr1.le
  nlinarith

end Thousand.GapTheorem
