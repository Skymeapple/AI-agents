import Thousand.AnalysisHilleYosida
import Mathlib.Analysis.Normed.Operator.BanachSteinhaus

/-! # The Lax–Richtmyer theorem -/

open Filter Topology Set Thousand.HilleYosida

namespace Thousand.LaxRichtmyer

variable {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedSpace 𝕜 E] [IsScalarTower ℝ 𝕜 E]

/-- The difference scheme `u (t + h) ≈ C h (u t)` is consistent on `[0, T₀]` with the evolution given by the semigroup `T`:
for the initial values `x` in a dense set, the truncation error `(C h u(t) - u(t + h)) / h` of the solution `u(t) = T t x`
tends to zero as `h → 0+`, uniformly in `t ∈ [0, T₀]`. -/
def IsConsistent (T C : ℝ → E →L[𝕜] E) (T₀ : ℝ) : Prop :=
  ∃ D : Set E, Dense D ∧ ∀ x ∈ D, ∀ ε > 0, ∀ᶠ h in 𝓝[>] (0 : ℝ), ∀ t ∈ Icc 0 T₀,
    ‖h⁻¹ • (C h (T t x) - T (t + h) x)‖ ≤ ε

/-- The scheme is stable: the powers `(C h)ⁿ` with `n h ≤ T₀` are uniformly bounded for small `h`. -/
def IsStable (C : ℝ → E →L[𝕜] E) (T₀ : ℝ) : Prop :=
  ∃ τ > (0 : ℝ), ∃ K : ℝ, ∀ h ∈ Ioc 0 τ, ∀ n : ℕ, n * h ≤ T₀ → ‖C h ^ n‖ ≤ K

/-- The scheme converges: if `h j → 0+` and `n j * h j → t` in `[0, T₀]`, then `(C (h j)) ^ (n j) x → T t x` for every
initial value `x`. -/
def IsConvergent (T C : ℝ → E →L[𝕜] E) (T₀ : ℝ) : Prop :=
  ∀ (x : E) (t : ℝ) (h : ℕ → ℝ) (n : ℕ → ℕ), (∀ j, 0 < h j) → (∀ j, n j * h j ≤ T₀) → Tendsto h atTop (𝓝 0) →
    Tendsto (fun j => n j * h j) atTop (𝓝 t) → Tendsto (fun j => (C (h j) ^ n j) x) atTop (𝓝 (T t x))

/-- The growth bound of a strongly continuous semigroup. -/
lemma exists_growth [CompleteSpace E] {T : ℝ → E →L[𝕜] E} (hT : IsC0Semigroup T) :
    ∃ M ω : ℝ, ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t) := by
  obtain ⟨δ, hδ, M, hM⟩ : ∃ δ > (0 : ℝ), ∃ M : ℝ, ∀ t ∈ Icc 0 δ, ‖T t‖ ≤ M := by
    by_contra hcon
    push Not at hcon
    choose t ht hMt using fun n : ℕ => hcon (1 / ((n : ℝ) + 1)) (by positivity) n
    have hpos : ∀ n : ℕ, ‖(1 : E →L[𝕜] E)‖ < n → 0 < t n := fun n hn => by
      refine lt_of_le_of_ne (ht n).1 fun h0 => ?_
      have := hMt n
      rw [← h0, hT.zero] at this
      exact lt_asymm this hn
    have hev : ∀ᶠ n : ℕ in atTop, 0 < t n :=
      (tendsto_natCast_atTop_atTop.eventually_gt_atTop ‖(1 : E →L[𝕜] E)‖).mono hpos
    have hlim : Tendsto t atTop (𝓝[>] 0) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, hev⟩
      exact squeeze_zero (fun n => (ht n).1) (fun n => (ht n).2) tendsto_one_div_add_atTop_nhds_zero_nat
    obtain ⟨K, hK⟩ := banach_steinhaus (g := fun n => T (t n)) fun x => by
      obtain ⟨K, hK⟩ := (Metric.isBounded_range_of_tendsto _ ((hT.tendsto x).comp hlim)).exists_norm_le
      exact ⟨K, fun n => hK _ ⟨n, rfl⟩⟩
    obtain ⟨n, hn⟩ := exists_nat_ge K
    linarith [hMt n, hK n]
  set M' := max M 1 with hM'
  have hM1 : 1 ≤ M' := le_max_right _ _
  have hM0 : 0 < M' := by linarith
  have hM2 : ∀ t ∈ Icc 0 δ, ‖T t‖ ≤ M' := fun t ht => (hM t ht).trans (le_max_left _ _)
  have hstep : ∀ n : ℕ, ∀ r ∈ Icc 0 δ, ‖T (n * δ + r)‖ ≤ M' ^ (n + 1) := by
    intro n
    induction n with
    | zero => intro r hr; simpa using hM2 r hr
    | succ n ih =>
      intro r hr
      have e : ((n + 1 : ℕ) : ℝ) * δ + r = δ + (n * δ + r) := by push_cast; ring
      rw [e, hT.add _ _ hδ.le (add_nonneg (by positivity) hr.1), pow_succ']
      exact (norm_mul_le _ _).trans (mul_le_mul (hM2 δ ⟨hδ.le, le_rfl⟩) (ih r hr) (norm_nonneg _) hM0.le)
  refine ⟨M', Real.log M' / δ, fun t ht => ?_⟩
  set n := ⌊t / δ⌋₊ with hn
  have h1 : (n : ℝ) * δ ≤ t := (le_div_iff₀ hδ).1 (Nat.floor_le (div_nonneg ht hδ.le))
  have h2 : t < (n + 1) * δ := (div_lt_iff₀ hδ).1 (Nat.lt_floor_add_one _)
  have h3 := hstep n (t - n * δ) ⟨by linarith, by linarith⟩
  rw [add_sub_cancel] at h3
  refine h3.trans ?_
  rw [pow_succ', ← Real.rpow_natCast, Real.rpow_def_of_pos hM0]
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) hM0.le
  rw [div_mul_eq_mul_div, le_div_iff₀ hδ, mul_assoc]
  exact mul_le_mul_of_nonneg_left h1 (Real.log_nonneg hM1)

lemma semigroup_pow {T : ℝ → E →L[𝕜] E} (hT : IsC0Semigroup T) {h : ℝ} (hh : 0 ≤ h) (n : ℕ) : T (n * h) = T h ^ n := by
  induction n with
  | zero => simp [hT.zero]
  | succ n ih =>
    rw [pow_succ', ← ih, ← hT.add _ _ hh (by positivity)]
    congr 1; push_cast; ring

/-- Telescoping: the global error is at most the sum of the truncation errors times the stability constant. -/
lemma telescope {T C : ℝ → E →L[𝕜] E} (hT : IsC0Semigroup T) {h K δ T₀ : ℝ} (hh : 0 < h) (hK : 0 ≤ K)
    (hC : ∀ n : ℕ, n * h ≤ T₀ → ‖C h ^ n‖ ≤ K) {x : E}
    (hδ : ∀ t ∈ Icc 0 T₀, ‖C h (T t x) - T (t + h) x‖ ≤ δ) (n : ℕ) (hn : n * h ≤ T₀) :
    ‖(C h ^ n) x - T (n * h) x‖ ≤ n * (K * δ) := by
  have key : ∀ m ≤ n, ‖(C h ^ n) x - (C h ^ (n - m)) (T (m * h) x)‖ ≤ m * (K * δ) := by
    intro m
    induction m with
    | zero => intro _; simp [hT.zero]
    | succ m ih =>
      intro hm
      have h1 := ih (by omega)
      have hle : ∀ k : ℕ, k ≤ n → (k : ℝ) * h ≤ T₀ := fun k hk =>
        (mul_le_mul_of_nonneg_right (by exact_mod_cast hk) hh.le).trans hn
      have h2 : (C h ^ (n - m)) (T (m * h) x) - (C h ^ (n - (m + 1))) (T ((m + 1 : ℕ) * h) x) =
          (C h ^ (n - (m + 1))) (C h (T (m * h) x) - T (m * h + h) x) := by
        have e1 : ((m + 1 : ℕ) : ℝ) * h = m * h + h := by push_cast; ring
        have e2 : C h ^ (n - m) = C h ^ (n - (m + 1)) * C h := by rw [← pow_succ]; congr 1; omega
        rw [e2, e1, map_sub]; rfl
      have h3 : ‖(C h ^ (n - m)) (T (m * h) x) - (C h ^ (n - (m + 1))) (T ((m + 1 : ℕ) * h) x)‖ ≤ K * δ := by
        rw [h2]
        refine (ContinuousLinearMap.le_opNorm _ _).trans ?_
        exact mul_le_mul (hC _ (hle _ (by omega))) (hδ _ ⟨by positivity, hle m (by omega)⟩) (norm_nonneg _) hK
      calc _ ≤ ‖(C h ^ n) x - (C h ^ (n - m)) (T (m * h) x)‖ +
            ‖(C h ^ (n - m)) (T (m * h) x) - (C h ^ (n - (m + 1))) (T ((m + 1 : ℕ) * h) x)‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ ≤ m * (K * δ) + K * δ := add_le_add h1 h3
        _ = _ := by push_cast; ring
  simpa using key n le_rfl

/-- Q256303, **Lax–Richtmyer theorem** (Lax equivalence theorem): let the linear initial value problem be well posed, with
solution operators `T t` that form a strongly continuous semigroup on a Banach space, and let `u (t + h) ≈ C h (u t)` be a
linear one-step finite difference scheme that is consistent with it on `[0, T₀]`. Then the scheme converges if and only if
it is stable. -/
theorem lax_richtmyer [CompleteSpace E] {T C : ℝ → E →L[𝕜] E} (hT : IsC0Semigroup T) {T₀ : ℝ} (hT₀ : 0 < T₀)
    (hcons : IsConsistent T C T₀) : IsConvergent T C T₀ ↔ IsStable C T₀ := by
  obtain ⟨M, ω, hMω⟩ := exists_growth hT
  constructor
  · intro hconv
    by_contra hst
    simp only [IsStable, not_exists, not_and, not_forall, not_le] at hst
    choose h hh n hn hbig using fun j : ℕ => hst (1 / ((j : ℝ) + 1)) (by positivity) j
    have hlim : Tendsto h atTop (𝓝 0) :=
      squeeze_zero (fun j => (hh j).1.le) (fun j => (hh j).2) tendsto_one_div_add_atTop_nhds_zero_nat
    obtain ⟨K, hK⟩ := banach_steinhaus (g := fun j => C (h j) ^ n j) fun x => by
      by_contra hub
      push Not at hub
      have hfreq : ∀ R : ℕ, ∃ᶠ j in atTop, (R : ℝ) < ‖(C (h j) ^ n j) x‖ := by
        intro R
        rw [frequently_atTop]
        by_contra hcon
        push Not at hcon
        obtain ⟨N, hN⟩ := hcon
        obtain ⟨j, hj⟩ := hub ((R : ℝ) + ∑ i ∈ Finset.range N, ‖(C (h i) ^ n i) x‖)
        have hs : 0 ≤ ∑ i ∈ Finset.range N, ‖(C (h i) ^ n i) x‖ := Finset.sum_nonneg fun _ _ => norm_nonneg _
        rcases lt_or_ge j N with h1 | h1
        · have := Finset.single_le_sum (f := fun i => ‖(C (h i) ^ n i) x‖) (fun i _ => norm_nonneg _) (Finset.mem_range.2 h1)
          have hR : (0 : ℝ) ≤ R := Nat.cast_nonneg R
          linarith
        · linarith [hN j h1]
      obtain ⟨φ, hφ, hφb⟩ := extraction_forall_of_frequently hfreq
      obtain ⟨t, -, ψ, hψ, hψt⟩ := isCompact_Icc.tendsto_subseq (x := fun j => (n (φ j) : ℝ) * h (φ j))
        (s := Icc 0 T₀) fun j => ⟨mul_nonneg (Nat.cast_nonneg _) (hh _).1.le, hn _⟩
      have h1 := hconv x t (fun j => h (φ (ψ j))) (fun j => n (φ (ψ j))) (fun j => (hh _).1) (fun j => hn _)
        (hlim.comp (hφ.comp hψ).tendsto_atTop) hψt
      have h2 : Tendsto (fun j => ‖(C (h (φ (ψ j))) ^ n (φ (ψ j))) x‖) atTop atTop :=
        tendsto_atTop_mono (fun j => (hφb (ψ j)).le) (tendsto_natCast_atTop_atTop.comp hψ.tendsto_atTop)
      exact not_tendsto_nhds_of_tendsto_atTop h2 _ h1.norm
    obtain ⟨j, hj⟩ := exists_nat_ge K
    linarith [hK j, hbig j]
  · rintro ⟨τ, hτ, K, hK⟩ x t h n hh hn hlim hnt
    have hK0 : 0 ≤ K := (norm_nonneg _).trans (hK τ ⟨hτ, le_rfl⟩ 0 (by simpa using hT₀.le))
    have horb := continuous_orbit hT hMω
    have htpos : ∀ j, 0 ≤ (n j : ℝ) * h j := fun j => mul_nonneg (Nat.cast_nonneg _) (hh j).le
    have ht0 : 0 ≤ t := ge_of_tendsto' hnt htpos
    -- the exact solutions
    have hexact : ∀ y, Tendsto (fun j => T (n j * h j) y) atTop (𝓝 (T t y)) := fun y => by
      have h1 := ((horb y).tendsto t).comp hnt
      rw [max_eq_left ht0] at h1
      refine h1.congr fun j => ?_
      simp only [Function.comp, max_eq_left (htpos j)]
    obtain ⟨D, hD, hDc⟩ := hcons
    -- the error for the initial values in `D`
    have hDerr : ∀ y ∈ D, Tendsto (fun j => (C (h j) ^ n j) y - T (n j * h j) y) atTop (𝓝 0) := by
      intro y hy
      refine Metric.tendsto_atTop'.2 fun ε hε => ?_
      have hη : 0 < ε / (2 * (T₀ * (K + 1))) := by positivity
      have hlim' : Tendsto h atTop (𝓝[>] 0) := tendsto_nhdsWithin_iff.2 ⟨hlim, Eventually.of_forall hh⟩
      have hev := (hlim'.eventually (hDc y hy _ hη)).and (hlim'.eventually (Ioc_mem_nhdsGT hτ))
      obtain ⟨J, hJ⟩ := eventually_atTop.1 hev
      refine ⟨J, fun j hj => ?_⟩
      obtain ⟨h1, h2⟩ := hJ j hj.le
      have h3 : ∀ s ∈ Icc 0 T₀, ‖C (h j) (T s y) - T (s + h j) y‖ ≤ h j * (ε / (2 * (T₀ * (K + 1)))) := fun s hs => by
        have := h1 s hs
        rw [norm_smul, norm_inv, Real.norm_of_nonneg (hh j).le, inv_mul_le_iff₀ (hh j)] at this
        exact this
      have h4 := telescope hT (hh j) hK0 (hK _ h2) h3 (n j) (hn j)
      rw [dist_zero_right]
      refine h4.trans_lt ?_
      calc (n j : ℝ) * (K * (h j * (ε / (2 * (T₀ * (K + 1)))))) =
            (n j * h j) * (K * (ε / (2 * (T₀ * (K + 1))))) := by ring
        _ ≤ T₀ * ((K + 1) * (ε / (2 * (T₀ * (K + 1))))) := by
            refine mul_le_mul (hn j) ?_ (by positivity) hT₀.le
            exact mul_le_mul_of_nonneg_right (by linarith) hη.le
        _ = ε / 2 := by field_simp
        _ < ε := by linarith
    -- a uniform bound for the error operators
    obtain ⟨R, hR0, hR⟩ : ∃ R : ℝ, 0 < R ∧ ∀ᶠ j in atTop, ‖C (h j) ^ n j - T (n j * h j)‖ ≤ R := by
      refine ⟨K + |M| * Real.exp (|ω| * T₀) + 1, by positivity, ?_⟩
      filter_upwards [hlim.eventually (gt_mem_nhds hτ)] with j hj
      have h1 := hK _ ⟨hh j, hj.le⟩ (n j) (hn j)
      have h2 : ‖T (n j * h j)‖ ≤ |M| * Real.exp (|ω| * T₀) := by
        refine (hMω _ (htpos j)).trans (mul_le_mul (le_abs_self M) (Real.exp_le_exp.2 ?_) (Real.exp_pos _).le (abs_nonneg _))
        exact mul_le_mul (le_abs_self ω) (hn j) (htpos j) (abs_nonneg _)
      linarith [norm_sub_le (C (h j) ^ n j) (T (n j * h j))]
    have herr : Tendsto (fun j => (C (h j) ^ n j) x - T (n j * h j) x) atTop (𝓝 0) := by
      refine Metric.tendsto_nhds.2 fun ε hε => ?_
      obtain ⟨y, hy, hxy⟩ := hD.exists_dist_lt x (show 0 < ε / (2 * R) by positivity)
      filter_upwards [hR, (Metric.tendsto_nhds.1 (hDerr y hy)) (ε / 2) (half_pos hε)] with j h1 h2
      rw [dist_zero_right] at h2 ⊢
      have h3 : (C (h j) ^ n j) x - T (n j * h j) x =
          (C (h j) ^ n j - T (n j * h j)) (x - y) + ((C (h j) ^ n j) y - T (n j * h j) y) := by
        change _ = ((C (h j) ^ n j) (x - y) - T (n j * h j) (x - y)) + _
        rw [map_sub, map_sub]; abel
      have h4 : ‖(C (h j) ^ n j - T (n j * h j)) (x - y)‖ ≤ ε / 2 := by
        refine ((ContinuousLinearMap.le_opNorm _ _).trans (mul_le_mul h1 (show ‖x - y‖ ≤ ε / (2 * R) from
          dist_eq_norm x y ▸ hxy.le) (norm_nonneg _) hR0.le)).trans (le_of_eq ?_)
        field_simp
      rw [h3]
      linarith [norm_add_le ((C (h j) ^ n j - T (n j * h j)) (x - y)) ((C (h j) ^ n j) y - T (n j * h j) y)]
    simpa using herr.add (hexact x)

end Thousand.LaxRichtmyer
