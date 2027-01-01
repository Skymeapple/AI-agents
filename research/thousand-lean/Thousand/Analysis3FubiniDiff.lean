import Mathlib.Analysis.Calculus.Monotone
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.ProjIcc
import Mathlib.Analysis.Convex.Measure

/-! # Fubini's theorem on differentiation -/

open Filter Topology Set MeasureTheory

namespace Thousand.FubiniDiff

lemma deriv_nonneg' {f : ℝ → ℝ} (hf : Monotone f) {x d : ℝ} (h : HasDerivAt f d x) : 0 ≤ d :=
  h.deriv ▸ hf.deriv_nonneg

/-- The theorem for monotone functions on the whole line. -/
theorem fubini_line {f : ℕ → ℝ → ℝ} (hf : ∀ k, Monotone (f k)) {s : ℝ → ℝ}
    (hs : ∀ x, Tendsto (fun n => ∑ k ∈ Finset.range n, f k x) atTop (𝓝 (s x))) :
    ∀ᵐ x, (∀ k, DifferentiableAt ℝ (f k) x) ∧ DifferentiableAt ℝ s x ∧ HasSum (fun k => deriv (f k) x) (deriv s x) := by
  set S : ℕ → ℝ → ℝ := fun n x => ∑ k ∈ Finset.range n, f k x with hS
  set r : ℕ → ℝ → ℝ := fun n x => s x - S n x with hr
  have hrm : ∀ n, Monotone (r n) := by
    intro n x y hxy
    have h1 : ∀ z, Tendsto (fun m => S m z - S n z) atTop (𝓝 (r n z)) := fun z => (hs z).sub_const _
    refine le_of_tendsto_of_tendsto (h1 x) (h1 y) ?_
    filter_upwards [eventually_ge_atTop n] with m hm
    simp only [hS]
    rw [← Finset.sum_Ico_eq_sub _ hm, ← Finset.sum_Ico_eq_sub _ hm]
    exact Finset.sum_le_sum fun k _ => hf k hxy
  have hr0 : ∀ x, Tendsto (fun n => r n x) atTop (𝓝 0) := fun x => by
    simpa using (hs x).const_sub (s x)
  have hsm : Monotone s := by simpa [hr, hS] using hrm 0
  -- a rapidly convergent subsequence of remainders
  have hex : ∀ k : ℕ, ∃ n, k ≤ n ∧ r n k - r n (-k) ≤ (1 / 2) ^ k := by
    intro k
    have h1 : Tendsto (fun n => r n k - r n (-k)) atTop (𝓝 0) := by simpa using (hr0 k).sub (hr0 (-k))
    obtain ⟨n, h2, h3⟩ := ((eventually_ge_atTop k).and
      (h1.eventually (ge_mem_nhds (show (0 : ℝ) < (1 / 2) ^ k by positivity)))).exists
    exact ⟨n, h2, h3⟩
  choose n hn hrn using hex
  set g : ℕ → ℝ → ℝ := fun k x => r (n k) x - r (n k) 0 with hg
  have hgm : ∀ k, Monotone (g k) := fun k x y hxy => sub_le_sub_right (hrm _ hxy) _
  have hgs : ∀ x, Summable fun k => g k x := by
    intro x
    obtain ⟨K, hK⟩ := exists_nat_ge |x|
    refine Summable.of_norm_bounded_eventually_nat (g := fun k => (1 / 2 : ℝ) ^ k)
      (summable_geometric_of_lt_one (by norm_num) (by norm_num)) ?_
    filter_upwards [eventually_ge_atTop K] with k hk
    have hk' : |x| ≤ k := hK.trans (by exact_mod_cast hk)
    obtain ⟨h1, h2⟩ := abs_le.1 hk'
    have h3 : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    have h4 := hrn k
    have a1 := hrm (n k) h1
    have a2 := hrm (n k) h2
    have a3 := hrm (n k) h3
    have a4 := hrm (n k) (neg_nonpos.2 h3)
    rw [Real.norm_eq_abs, abs_le]
    constructor <;> simp only [hg] <;> linarith
  set G : ℝ → ℝ := fun x => ∑' k, g k x with hG
  have hGm : ∀ K : ℕ, Monotone fun x => G x - ∑ k ∈ Finset.range K, g k x := by
    intro K x y hxy
    have h1 : ∀ z, G z - ∑ k ∈ Finset.range K, g k z = ∑' k, g (k + K) z := fun z => by
      simp only [hG]; rw [← (hgs z).sum_add_tsum_nat_add K]; ring
    simp only [h1]
    exact ((summable_nat_add_iff K).2 (hgs x)).tsum_le_tsum (fun k => hgm _ hxy) ((summable_nat_add_iff K).2 (hgs y))
  have hGm0 : Monotone G := by simpa using hGm 0
  filter_upwards [ae_all_iff.2 fun k => (hf k).ae_differentiableAt, hsm.ae_differentiableAt, hGm0.ae_differentiableAt]
    with x h1 h2 h3
  refine ⟨h1, h2, ?_⟩
  have hSd : ∀ m, HasDerivAt (S m) (∑ k ∈ Finset.range m, deriv (f k) x) x := fun m =>
    HasDerivAt.fun_sum fun k _ => (h1 k).hasDerivAt
  have hrd : ∀ m, HasDerivAt (r m) (deriv s x - ∑ k ∈ Finset.range m, deriv (f k) x) x := fun m =>
    h2.hasDerivAt.sub (hSd m)
  set ρ : ℕ → ℝ := fun m => deriv s x - ∑ k ∈ Finset.range m, deriv (f k) x with hρ
  have hρ0 : ∀ m, 0 ≤ ρ m := fun m => deriv_nonneg' (hrm m) (hrd m)
  have hρa : Antitone ρ := by
    refine antitone_nat_of_succ_le fun m => ?_
    simp only [hρ, Finset.sum_range_succ]
    linarith [(hf m).deriv_nonneg (x := x)]
  have hgd : ∀ k, HasDerivAt (g k) (ρ (n k)) x := fun k => (hrd (n k)).sub_const _
  have hsumm : Summable fun k => ρ (n k) := by
    refine summable_of_sum_range_le (c := deriv G x) (fun k => hρ0 _) fun K => ?_
    have := deriv_nonneg' (hGm K) (h3.hasDerivAt.sub (HasDerivAt.fun_sum fun k (_ : k ∈ Finset.range K) => hgd k))
    linarith
  have hlim : Tendsto ρ atTop (𝓝 0) := by
    refine Metric.tendsto_atTop.2 fun ε hε => ?_
    obtain ⟨k, hk⟩ := (hsumm.tendsto_atTop_zero.eventually (gt_mem_nhds hε)).exists
    refine ⟨n k, fun m hm => ?_⟩
    rw [Real.dist_0_eq_abs, abs_of_nonneg (hρ0 m)]
    exact (hρa hm).trans_lt hk
  refine (hasSum_iff_tendsto_nat_of_nonneg (fun k => (hf k).deriv_nonneg) _).2 ?_
  simpa [hρ] using hlim.const_sub (deriv s x)

/-- Q1841237, **Fubini's theorem on differentiation**: let `I` be an interval and `f k : I → ℝ` monotone functions such that
the series `s(x) = ∑ k, f k x` converges for all `x ∈ I`. Then for almost every `x ∈ I` all `f k` and `s` are
differentiable at `x`, and `s'(x) = ∑ k, (f k)'(x)`. -/
theorem fubini {I : Set ℝ} (hI : I.OrdConnected) {f : ℕ → ℝ → ℝ} (hf : ∀ k, MonotoneOn (f k) I) {s : ℝ → ℝ}
    (hs : ∀ x ∈ I, Tendsto (fun n => ∑ k ∈ Finset.range n, f k x) atTop (𝓝 (s x))) :
    ∀ᵐ x, x ∈ I → (∀ k, DifferentiableAt ℝ (f k) x) ∧ DifferentiableAt ℝ s x ∧
      HasSum (fun k => deriv (f k) x) (deriv s x) := by
  have h1 : ∀ᵐ x, ∀ p : ℚ × ℚ, Icc (p.1 : ℝ) p.2 ⊆ I → x ∈ Ioo (p.1 : ℝ) p.2 → (∀ k, DifferentiableAt ℝ (f k) x) ∧
      DifferentiableAt ℝ s x ∧ HasSum (fun k => deriv (f k) x) (deriv s x) := by
    refine ae_all_iff.2 fun p => ?_
    by_cases hp : Icc (p.1 : ℝ) p.2 ⊆ I ∧ (p.1 : ℝ) ≤ p.2
    swap
    · exact Eventually.of_forall fun x h2 h3 => absurd ⟨h2, (h3.1.trans h3.2).le⟩ hp
    obtain ⟨hpI, hab⟩ := hp
    set P : ℝ → ℝ := fun x => projIcc (p.1 : ℝ) p.2 hab x with hP
    have hPI : ∀ x, P x ∈ I := fun x => hpI (projIcc _ _ hab x).2
    have h3 := fubini_line (f := fun k x => f k (P x)) (s := fun x => s (P x))
      (fun k x y hxy => hf k (hPI x) (hPI y) (monotone_projIcc hab hxy)) fun x => hs _ (hPI x)
    filter_upwards [h3] with x hx _ hxp
    have hev : ∀ᶠ y in 𝓝 x, P y = y := by
      filter_upwards [Icc_mem_nhds hxp.1 hxp.2] with y hy
      simp only [hP, projIcc_of_mem hab hy]
    have he : ∀ h : ℝ → ℝ, (fun y => h (P y)) =ᶠ[𝓝 x] h := fun h => by
      filter_upwards [hev] with y hy; rw [hy]
    obtain ⟨h4, h5, h6⟩ := hx
    refine ⟨fun k => (h4 k).congr_of_eventuallyEq (he (f k)).symm, h5.congr_of_eventuallyEq (he s).symm, ?_⟩
    rw [← (he s).deriv_eq]
    simp only [← (he (f _)).deriv_eq]
    exact h6
  have h2 : ∀ᵐ x, x ∉ frontier I := measure_eq_zero_iff_ae_notMem.1 (hI.convex.addHaar_frontier volume)
  filter_upwards [h1, h2] with x hx hxf hxI
  have hint : x ∈ interior I := by
    by_contra h; exact hxf ⟨subset_closure hxI, h⟩
  obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 isOpen_interior x hint
  obtain ⟨a, ha1, ha2⟩ := exists_rat_btwn (show x - ε < x by linarith)
  obtain ⟨b, hb1, hb2⟩ := exists_rat_btwn (show x < x + ε by linarith)
  refine hx (a, b) (fun y hy => interior_subset (hball ?_)) ⟨ha2, hb1⟩
  rw [Real.ball_eq_Ioo]
  exact ⟨ha1.trans_le hy.1, lt_of_le_of_lt hy.2 hb2⟩

end Thousand.FubiniDiff
