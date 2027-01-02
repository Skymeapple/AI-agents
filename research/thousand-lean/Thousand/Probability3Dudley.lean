import Mathlib.Probability.Moments.SubGaussian
import Mathlib.Probability.Distributions.Gaussian.IsGaussianProcess.Basic
import Mathlib.Probability.Distributions.Gaussian.HasGaussianLaw.Basic
import Mathlib.Topology.MetricSpace.CoveringNumbers
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Tactic

/-!
# Dudley's theorem

Let `X` be a centred Gaussian process indexed by `T`, and equip `T` with the distance `d(s, t) = (E |X_s - X_t|²)^{1/2}`. Let `N(ε)` be the
smallest number of balls of radius `ε` that cover `T`. Then `E sup X ≤ 24 ∫₀^∞ (log N(ε))^{1/2} dε`, and if the integral is finite, `X` has a
version with bounded uniformly continuous paths.

The proof is the chaining argument: `X_t` is approximated by `X_{a_n(t)}`, where `a_n(t)` is a point of a minimal `2^{-n} D`-net.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Set Filter Topology
open scoped ENNReal NNReal

namespace Thousand.Dudley

variable {Ω : Type*} {mΩ : MeasurableSpace Ω} {P : Measure Ω} [IsProbabilityMeasure P]

/-! ### The maximum of finitely many sub-Gaussian variables -/

theorem subG_mono {Z : Ω → ℝ} {c c' : ℝ≥0} (h : HasSubgaussianMGF Z c P) (hc : c ≤ c') : HasSubgaussianMGF Z c' P where
  integrable_exp_mul := h.integrable_exp_mul
  mgf_le t := (h.mgf_le t).trans (Real.exp_le_exp.2 (by gcongr))

theorem integrable_max {ι : Type*} {Q : Finset ι} (hQ : Q.Nonempty) {Z : ι → Ω → ℝ} (hZ : ∀ i ∈ Q, Integrable (Z i) P) :
    Integrable (fun ω => Q.sup' hQ fun i => Z i ω) P := by
  classical
  induction hQ using Finset.Nonempty.cons_induction with
  | singleton i => simpa using hZ i (by simp)
  | cons i s hi hs ih =>
    have h1 := (hZ i (by simp)).sup (ih fun j hj => hZ j (by simp [hj]))
    refine h1.congr (.of_forall fun ω => ?_)
    exact (Finset.sup'_cons hs fun i => Z i ω).symm

theorem expect_max {ι : Type*} {Q : Finset ι} (hQ : Q.Nonempty) {Z : ι → Ω → ℝ} {c : ℝ≥0} (hZ : ∀ i ∈ Q, HasSubgaussianMGF (Z i) c P) {m : ℝ}
    (hm : (Q.card : ℝ) ≤ m) : ∫ ω, Q.sup' hQ (fun i => Z i ω) ∂P ≤ √(2 * c * Real.log m) := by
  have hi := integrable_max hQ fun i hi => (hZ i hi).integrable
  have hQ1 : (1 : ℝ) ≤ Q.card := by exact_mod_cast hQ.card_pos
  have hm0 : 0 < m := by linarith
  have hA : 0 ≤ Real.log m := Real.log_nonneg (by linarith)
  set e := ∫ ω, Q.sup' hQ (fun i => Z i ω) ∂P with he
  have key (l : ℝ) (hl : 0 < l) : l * e ≤ Real.log m + c * l ^ 2 / 2 := by
    set A := Real.log m + c * l ^ 2 / 2 with hAdef
    have h1 (ω : Ω) : l * Q.sup' hQ (fun i => Z i ω) - A ≤ (∑ i ∈ Q, Real.exp (l * Z i ω)) * Real.exp (-A) - 1 := by
      obtain ⟨i, hiQ, h2⟩ := Finset.exists_mem_eq_sup' hQ fun i => Z i ω
      rw [h2]
      have h3 := Real.add_one_le_exp (l * Z i ω - A)
      have h4 : Real.exp (l * Z i ω) ≤ ∑ i ∈ Q, Real.exp (l * Z i ω) := Finset.single_le_sum (fun j _ => (Real.exp_pos _).le) hiQ
      have h5 := mul_le_mul_of_nonneg_right h4 (Real.exp_pos (-A)).le
      rw [← Real.exp_add, ← sub_eq_add_neg] at h5
      linarith
    have i1 : Integrable (fun ω => ∑ i ∈ Q, Real.exp (l * Z i ω)) P := integrable_finsetSum _ fun i hiQ => (hZ i hiQ).integrable_exp_mul l
    have i2 : Integrable (fun ω => l * Q.sup' hQ (fun i => Z i ω) - A) P := (hi.const_mul l).sub (integrable_const A)
    have i3 : Integrable (fun ω => (∑ i ∈ Q, Real.exp (l * Z i ω)) * Real.exp (-A) - 1) P := (i1.mul_const _).sub (integrable_const 1)
    have h2 := integral_mono i2 i3 h1
    rw [integral_sub (hi.const_mul l) (integrable_const A), integral_sub (i1.mul_const _) (integrable_const 1), integral_const_mul,
      integral_mul_const, integral_finsetSum _ fun i hiQ => (hZ i hiQ).integrable_exp_mul l] at h2
    simp only [integral_const, probReal_univ, one_smul] at h2
    have h3 : ∑ i ∈ Q, ∫ ω, Real.exp (l * Z i ω) ∂P ≤ m * Real.exp (c * l ^ 2 / 2) := by
      refine (Finset.sum_le_sum fun i hiQ => (hZ i hiQ).mgf_le l).trans ?_
      rw [Finset.sum_const, nsmul_eq_mul]; gcongr
    have h4 : m * Real.exp (c * l ^ 2 / 2) * Real.exp (-A) = 1 := by
      rw [hAdef, neg_add, Real.exp_add, Real.exp_neg (Real.log m), Real.exp_log hm0, Real.exp_neg]
      field_simp
    have h5 := mul_le_mul_of_nonneg_right h3 (Real.exp_pos (-A)).le
    linarith
  rcases le_or_gt e 0 with h | h
  · exact h.trans (Real.sqrt_nonneg _)
  refine Real.le_sqrt_of_sq_le ?_
  rcases eq_or_ne c 0 with rfl | hc
  · exfalso
    have h1 := key ((Real.log m + 1) / e) (by positivity)
    rw [div_mul_cancel₀ _ h.ne'] at h1
    simp at h1; linarith
  · have hc' : (0 : ℝ) < c := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hc)
    have h1 := key (e / c) (by positivity)
    have h2 : e / c * e = e ^ 2 / c := by ring
    have h3 : c * (e / c) ^ 2 / 2 = e ^ 2 / c / 2 := by field_simp
    rw [h2, h3] at h1
    have h4 : e ^ 2 / c * c = e ^ 2 := div_mul_cancel₀ _ hc'.ne'
    have h5 : e ^ 2 / c ≤ 2 * Real.log m := by linarith
    nlinarith [mul_le_mul_of_nonneg_right h5 hc'.le]

theorem ae_summable {f : ℕ → Ω → ℝ} (hf : ∀ n, Integrable (f n) P) (h0 : ∀ n ω, 0 ≤ f n ω) (hs : Summable fun n => ∫ ω, f n ω ∂P) :
    ∀ᵐ ω ∂P, Summable fun n => f n ω := by
  have h1 : ∫⁻ ω, ∑' n, ENNReal.ofReal (f n ω) ∂P ≠ ∞ := by
    rw [lintegral_tsum fun n => (hf n).aemeasurable.ennreal_ofReal]
    have : ∀ n, ∫⁻ ω, ENNReal.ofReal (f n ω) ∂P = ENNReal.ofReal (∫ ω, f n ω ∂P) := fun n =>
      (ofReal_integral_eq_lintegral_ofReal (hf n) (.of_forall (h0 n))).symm
    simp only [this]
    exact hs.tsum_ofReal_ne_top
  filter_upwards [ae_lt_top' (AEMeasurable.tsum fun n => (hf n).aemeasurable.ennreal_ofReal) h1] with ω hω
  refine (ENNReal.summable_toReal hω.ne).congr fun n => ?_
  rw [ENNReal.toReal_ofReal (h0 n ω)]

theorem integrable_tsum {f : ℕ → Ω → ℝ} (hf : ∀ n, Integrable (f n) P) (hs : Summable fun n => ∫ ω, ‖f n ω‖ ∂P) :
    Integrable (fun ω => ∑' n, f n ω) P := by
  have h1 := ae_summable (fun n => (hf n).norm) (fun n ω => norm_nonneg _) hs
  have hlim : ∀ᵐ ω ∂P, Tendsto (fun m : ℕ => ∑ n ∈ Finset.range m, f n ω) atTop (𝓝 (∑' n, f n ω)) := by
    filter_upwards [h1] with ω hω using (Summable.of_norm hω).hasSum.tendsto_sum_nat
  refine ⟨aestronglyMeasurable_of_tendsto_ae atTop (fun m => (integrable_finsetSum _ fun n _ => hf n).1) hlim, ?_⟩
  refine (lintegral_mono fun ω => enorm_tsum_le_tsum_enorm).trans_lt ?_
  rw [lintegral_tsum fun n => (hf n).1.enorm]
  have : ∀ n, ∫⁻ ω, ‖f n ω‖ₑ ∂P = ENNReal.ofReal (∫ ω, ‖f n ω‖ ∂P) := fun n => (ofReal_integral_norm_eq_lintegral_enorm (hf n)).symm
  simp only [this]
  exact hs.tsum_ofReal_ne_top.lt_top

/-! ### Maxima of increments -/

section
variable {T : Type*} [PseudoMetricSpace T] {X : T → Ω → ℝ}

/-- The largest increment over a finite set of pairs. -/
noncomputable def mx (X : T → Ω → ℝ) (Q : Finset (T × T)) (hQ : Q.Nonempty) (ω : Ω) : ℝ := Q.sup' hQ fun p => X p.1 ω - X p.2 ω

theorem le_mx {Q : Finset (T × T)} (hQ : Q.Nonempty) {s t : T} (h : (s, t) ∈ Q) (ω : Ω) : X s ω - X t ω ≤ mx X Q hQ ω :=
  Finset.le_sup' (fun p : T × T => X p.1 ω - X p.2 ω) h

theorem abs_le_mx {Q : Finset (T × T)} (hQ : Q.Nonempty) {s t : T} (h : (s, t) ∈ Q) (h' : (t, s) ∈ Q) (ω : Ω) :
    |X s ω - X t ω| ≤ mx X Q hQ ω := by
  rw [abs_le]
  have h1 := le_mx (X := X) hQ h ω
  have h2 := le_mx (X := X) hQ h' ω
  constructor <;> linarith

variable (hX : ∀ s t, HasSubgaussianMGF (fun ω => X s ω - X t ω) (nnDist s t ^ 2) P)
include hX

theorem integrable_mx {Q : Finset (T × T)} (hQ : Q.Nonempty) : Integrable (mx X Q hQ) P :=
  integrable_max hQ fun p _ => (hX p.1 p.2).integrable

theorem expect_mx {Q : Finset (T × T)} (hQ : Q.Nonempty) {σ m : ℝ} (hσ : ∀ p ∈ Q, dist p.1 p.2 ≤ σ) (hm : (Q.card : ℝ) ≤ m) :
    ∫ ω, mx X Q hQ ω ∂P ≤ √(2 * σ ^ 2 * Real.log m) := by
  have hσ0 : 0 ≤ σ := by obtain ⟨p, hp⟩ := hQ; exact dist_nonneg.trans (hσ p hp)
  lift σ to ℝ≥0 using hσ0
  refine (expect_max hQ (c := σ ^ 2) (fun p hp => subG_mono (hX p.1 p.2) ?_) hm).trans_eq (by push_cast; rfl)
  gcongr
  exact_mod_cast hσ p hp

end

/-! ### Chaining -/

/-- Chaining along finite nets: `C n` is an `D 2^{-n}`-net with at most `N n` points, `C 0` is a point, and `∑ D 2^{-n} (log N n)^{1/2}` is at
most `J`. -/
theorem chaining {T : Type*} [PseudoMetricSpace T] {X : T → Ω → ℝ}
    (hX : ∀ s t, HasSubgaussianMGF (fun ω => X s ω - X t ω) (nnDist s t ^ 2) P) {D J : ℝ} (hD : 0 ≤ D) {C : ℕ → Finset T} {a : ℕ → T → T}
    (haC : ∀ n t, a n t ∈ C n) (ha : ∀ n t, dist t (a n t) ≤ D / 2 ^ n) {N : ℕ → ℝ} (hN1 : ∀ n, 1 ≤ N n) (hNm : Monotone N)
    (hCN : ∀ n, ((C n).card : ℝ) ≤ N n) {t₀ : T} (h0 : C 0 = {t₀}) (hs : Summable fun n => D / 2 ^ n * √(Real.log (N n)))
    (hJ : ∑' n, D / 2 ^ n * √(Real.log (N n)) ≤ J) (hXi : Integrable (X t₀) P) (hX0 : ∫ ω, X t₀ ω ∂P = 0) :
    (∀ (F : Finset T) (hF : F.Nonempty), ∫ ω, F.sup' hF (fun t => X t ω) ∂P ≤ 6 * J) ∧
    ∃ Y : T → Ω → ℝ, (∀ t, Y t =ᵐ[P] X t) ∧ (∀ ω, UniformContinuous fun t => Y t ω) ∧ (∀ ω, Bornology.IsBounded (range fun t => Y t ω)) ∧
      Integrable (fun ω => ⨆ t, Y t ω) P ∧ ∫ ω, ⨆ t, Y t ω ∂P ≤ 6 * J := by
  classical
  have hε (n : ℕ) : 0 ≤ D / 2 ^ n := by positivity
  have hhalf (n : ℕ) : D / 2 ^ n = 2 * (D / 2 ^ (n + 1)) := by rw [pow_succ]; field_simp
  have hL (n : ℕ) : 0 ≤ Real.log (N n) := Real.log_nonneg (hN1 n)
  have hXit (t : T) : Integrable (X t) P := by
    refine ((hX t t₀).integrable.add hXi).congr (.of_forall fun ω => ?_); simp
  have hNN (n : ℕ) : N n * N n ≤ N n ^ 2 := (sq _).ge
  -- pairs of neighbouring points
  let Q (k : ℕ) : Finset (T × T) := (C (k + 1) ×ˢ C k).filter fun p => dist p.1 p.2 ≤ 3 * (D / 2 ^ (k + 1))
  let R (k : ℕ) : Finset (T × T) := Q k ∪ (Q k).image Prod.swap
  let V (n : ℕ) : Finset (T × T) := (C n ×ˢ C n).filter fun p => dist p.1 p.2 ≤ 3 * (D / 2 ^ n)
  have hQa (k : ℕ) (t : T) : (a (k + 1) t, a k t) ∈ Q k := by
    refine Finset.mem_filter.2 ⟨Finset.mem_product.2 ⟨haC _ _, haC _ _⟩, ?_⟩
    have h1 := dist_triangle_left (a (k + 1) t) (a k t) t
    have h2 := ha (k + 1) t
    have h3 := ha k t
    rw [hhalf k] at h3
    change dist (a (k + 1) t) (a k t) ≤ _
    linarith
  have hQ (k : ℕ) : (Q k).Nonempty := ⟨_, hQa k t₀⟩
  have hR (k : ℕ) : (R k).Nonempty := (hQ k).mono Finset.subset_union_left
  have hVa (n : ℕ) (s t : T) (hst : dist s t ≤ D / 2 ^ n) : (a n s, a n t) ∈ V n := by
    refine Finset.mem_filter.2 ⟨Finset.mem_product.2 ⟨haC _ _, haC _ _⟩, ?_⟩
    have h1 := dist_triangle4 (a n s) s t (a n t)
    rw [dist_comm (a n s) s] at h1
    change dist (a n s) (a n t) ≤ _
    linarith [ha n s, ha n t]
  have hV (n : ℕ) : (V n).Nonempty := ⟨_, hVa n t₀ t₀ (by rw [dist_self]; exact hε n)⟩
  let M (k : ℕ) : Ω → ℝ := mx X (Q k) (hQ k)
  let S (k : ℕ) : Ω → ℝ := mx X (R k) (hR k)
  let W (n : ℕ) : Ω → ℝ := mx X (V n) (hV n)
  have hMi (k : ℕ) : Integrable (M k) P := integrable_mx hX _
  have hSi (k : ℕ) : Integrable (S k) P := integrable_mx hX _
  have hWi (k : ℕ) : Integrable (W k) P := integrable_mx hX _
  -- cardinalities
  have cQ (k : ℕ) : ((Q k).card : ℝ) ≤ N (k + 1) ^ 2 := by
    have h1 : (Q k).card ≤ (C (k + 1)).card * (C k).card := (Finset.card_filter_le _ _).trans_eq (Finset.card_product _ _)
    have h2 : ((Q k).card : ℝ) ≤ (C (k + 1)).card * (C k).card := by exact_mod_cast h1
    have h3 : ((C k).card : ℝ) ≤ N (k + 1) := (hCN k).trans (hNm k.le_succ)
    have h4 := hN1 (k + 1)
    refine h2.trans ((mul_le_mul (hCN (k + 1)) h3 (Nat.cast_nonneg _) (by linarith)).trans (sq _).ge)
  have cR (k : ℕ) : ((R k).card : ℝ) ≤ 2 * N (k + 1) ^ 2 := by
    have h1 : (R k).card ≤ (Q k).card + (Q k).card := (Finset.card_union_le _ _).trans (add_le_add le_rfl Finset.card_image_le)
    have h2 : ((R k).card : ℝ) ≤ (Q k).card + (Q k).card := by exact_mod_cast h1
    linarith [cQ k]
  have cV (n : ℕ) : ((V n).card : ℝ) ≤ N n ^ 2 := by
    have h1 : (V n).card ≤ (C n).card * (C n).card := (Finset.card_filter_le _ _).trans_eq (Finset.card_product _ _)
    have h2 : ((V n).card : ℝ) ≤ (C n).card * (C n).card := by exact_mod_cast h1
    have h4 := hN1 n
    exact h2.trans ((mul_le_mul (hCN n) (hCN n) (Nat.cast_nonneg _) (by linarith)).trans (sq _).ge)
  have dQ (k : ℕ) : ∀ p ∈ Q k, dist p.1 p.2 ≤ 3 * (D / 2 ^ (k + 1)) := fun p hp => (Finset.mem_filter.1 hp).2
  have dR (k : ℕ) : ∀ p ∈ R k, dist p.1 p.2 ≤ 3 * (D / 2 ^ (k + 1)) := fun p hp => by
    rcases Finset.mem_union.1 hp with h | h
    · exact dQ k p h
    · obtain ⟨q, hq, rfl⟩ := Finset.mem_image.1 h
      rw [dist_comm]; exact dQ k q hq
  have dV (n : ℕ) : ∀ p ∈ V n, dist p.1 p.2 ≤ 3 * (D / 2 ^ n) := fun p hp => (Finset.mem_filter.1 hp).2
  -- expectations
  have eM (k : ℕ) : ∫ ω, M k ω ∂P ≤ 6 * (D / 2 ^ (k + 1) * √(Real.log (N (k + 1)))) := by
    refine (expect_mx hX (hQ k) (dQ k) (cQ k)).trans ?_
    rw [Real.log_pow]
    have h1 : 2 * (3 * (D / 2 ^ (k + 1))) ^ 2 * ((2 : ℕ) * Real.log (N (k + 1))) = (6 * (D / 2 ^ (k + 1))) ^ 2 * Real.log (N (k + 1)) := by
      push_cast; ring
    rw [h1, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (by have := hε (k + 1); positivity)]
    exact (mul_assoc _ _ _).le
  have bnd {e l r : ℝ} (he : 0 ≤ e) (hl : 0 ≤ l) (hr : r ≤ 1 + 2 * l) : √(2 * (3 * e) ^ 2 * r) ≤ 6 * (e + e * √l) := by
    refine Real.sqrt_le_iff.2 ⟨by positivity, ?_⟩
    have h1 := Real.sq_sqrt hl
    have h2 : 0 ≤ e ^ 2 * √l := by positivity
    have h3 : 2 * (3 * e) ^ 2 * r ≤ 2 * (3 * e) ^ 2 * (1 + 2 * l) := by gcongr
    have h4 : (6 * (e + e * √l)) ^ 2 = 36 * e ^ 2 * (1 + 2 * √l + √l ^ 2) := by ring
    rw [h4, h1]
    nlinarith [sq_nonneg e]
  have l2 : Real.log 2 ≤ 1 := by have := Real.log_le_sub_one_of_pos (two_pos : (0 : ℝ) < 2); linarith
  have eS (k : ℕ) : ∫ ω, S k ω ∂P ≤ 6 * (D / 2 ^ (k + 1) + D / 2 ^ (k + 1) * √(Real.log (N (k + 1)))) := by
    have h4 := hN1 (k + 1)
    refine (expect_mx hX (hR k) (dR k) (cR k)).trans (bnd (hε _) (hL _) ?_)
    rw [Real.log_mul two_ne_zero (by positivity), Real.log_pow]; push_cast; linarith
  have eW (n : ℕ) : ∫ ω, W n ω ∂P ≤ 6 * (D / 2 ^ n + D / 2 ^ n * √(Real.log (N n))) := by
    refine (expect_mx hX (hV n) (dV n) (cV n)).trans (bnd (hε _) (hL _) ?_)
    rw [Real.log_pow]; push_cast; linarith
  have sD : Summable fun n : ℕ => D / 2 ^ n := by
    refine (summable_geometric_two.mul_left D).congr fun n => ?_
    rw [one_div, inv_pow, div_eq_mul_inv]
  have sE : Summable fun n : ℕ => 6 * (D / 2 ^ n + D / 2 ^ n * √(Real.log (N n))) := (sD.add hs).mul_left 6
  -- pointwise inequalities
  have pS (k : ℕ) (t : T) (ω : Ω) : |X (a (k + 1) t) ω - X (a k t) ω| ≤ S k ω :=
    abs_le_mx (hR k) (Finset.mem_union_left _ (hQa k t)) (Finset.mem_union_right _ (Finset.mem_image.2 ⟨_, hQa k t, rfl⟩)) ω
  have pM (k : ℕ) (t : T) (ω : Ω) : X (a (k + 1) t) ω - X (a k t) ω ≤ M k ω := le_mx (hQ k) (hQa k t) ω
  have pW (n : ℕ) (s t : T) (hst : dist s t ≤ D / 2 ^ n) (ω : Ω) : |X (a n s) ω - X (a n t) ω| ≤ W n ω :=
    abs_le_mx (hV n) (hVa n s t hst) (hVa n t s (by rwa [dist_comm])) ω
  have S0 (k : ℕ) (ω : Ω) : 0 ≤ S k ω := (abs_nonneg _).trans (pS k t₀ ω)
  have W0 (k : ℕ) (ω : Ω) : 0 ≤ W k ω := (abs_nonneg _).trans (pW k t₀ t₀ (by rw [dist_self]; exact hε k) ω)
  have MS (k : ℕ) (ω : Ω) : |M k ω| ≤ S k ω := by
    obtain ⟨p, hp, h1⟩ := Finset.exists_mem_eq_sup' (hQ k) fun p => X p.1 ω - X p.2 ω
    have h2 : M k ω = X p.1 ω - X p.2 ω := h1
    rw [h2]
    exact abs_le_mx (hR k) (Finset.mem_union_left _ hp) (Finset.mem_union_right _ (Finset.mem_image.2 ⟨_, hp, rfl⟩)) ω
  have a0 (t : T) : a 0 t = t₀ := by have := haC 0 t; rw [h0] at this; exact Finset.mem_singleton.1 this
  have tele (m : ℕ) (t : T) (ω : Ω) : X (a m t) ω - X t₀ ω ≤ ∑ k ∈ Finset.range m, M k ω := by
    have h1 := Finset.sum_range_sub (fun k => X (a k t) ω) m
    simp only [a0] at h1
    rw [← h1]
    exact Finset.sum_le_sum fun k _ => pM k t ω
  have partM (m : ℕ) : ∑ k ∈ Finset.range m, ∫ ω, M k ω ∂P ≤ 6 * J := by
    have h1 : ∑ k ∈ Finset.range m, ∫ ω, M k ω ∂P ≤ ∑ k ∈ Finset.range m, 6 * (D / 2 ^ (k + 1) * √(Real.log (N (k + 1)))) :=
      Finset.sum_le_sum fun k _ => eM k
    rw [← Finset.mul_sum] at h1
    have h2 := hs.sum_le_tsum (Finset.range (m + 1)) fun n _ => mul_nonneg (hε n) (Real.sqrt_nonneg _)
    rw [Finset.sum_range_succ'] at h2
    have h3 : 0 ≤ D / 2 ^ 0 * √(Real.log (N 0)) := mul_nonneg (hε 0) (Real.sqrt_nonneg _)
    linarith
  constructor
  · -- finite sets
    intro F hF
    let G (m : ℕ) : Finset (T × T) := F.image fun t => (t, a m t)
    have hG (m : ℕ) : (G m).Nonempty := hF.image _
    have h1 (m : ℕ) : ∫ ω, F.sup' hF (fun t => X t ω) ∂P ≤ 6 * J + D / 2 ^ m * √(2 * Real.log F.card) := by
      have h2 (ω : Ω) : F.sup' hF (fun t => X t ω) ≤ X t₀ ω + ∑ k ∈ Finset.range m, M k ω + mx X (G m) (hG m) ω := by
        refine Finset.sup'_le _ _ fun t ht => ?_
        have h3 := tele m t ω
        have h4 := le_mx (X := X) (hG m) (Finset.mem_image_of_mem (fun t => (t, a m t)) ht) ω
        linarith
      have j1 : Integrable (fun ω => ∑ k ∈ Finset.range m, M k ω) P := integrable_finsetSum _ fun k _ => hMi k
      have j2 : Integrable (fun ω => X t₀ ω + ∑ k ∈ Finset.range m, M k ω) P := hXi.add j1
      have j3 := integrable_mx hX (hG m)
      have h3 := integral_mono (integrable_max hF fun t _ => hXit t) (j2.add j3) h2
      have h4 : ∫ ω, (X t₀ ω + ∑ k ∈ Finset.range m, M k ω + mx X (G m) (hG m) ω) ∂P =
          0 + ∑ k ∈ Finset.range m, ∫ ω, M k ω ∂P + ∫ ω, mx X (G m) (hG m) ω ∂P := by
        rw [integral_add j2 j3, integral_add hXi j1, hX0, integral_finsetSum _ fun k _ => hMi k]
      have h5 := expect_mx hX (hG m) (σ := D / 2 ^ m) (m := F.card) (fun p hp => by
        obtain ⟨t, -, rfl⟩ := Finset.mem_image.1 hp; exact ha m t) (by exact_mod_cast Finset.card_image_le)
      have h6 : 2 * (D / 2 ^ m) ^ 2 * Real.log F.card = (D / 2 ^ m) ^ 2 * (2 * Real.log F.card) := by ring
      rw [h6, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (hε m)] at h5
      have h7 := h3.trans_eq h4
      linarith [partM m]
    have h2 : Tendsto (fun m : ℕ => 6 * J + D / 2 ^ m * √(2 * Real.log F.card)) atTop (𝓝 (6 * J + 0 * √(2 * Real.log F.card))) :=
      (sD.tendsto_atTop_zero.mul_const _).const_add _
    rw [zero_mul, add_zero] at h2
    exact ge_of_tendsto' h2 h1
  -- almost sure convergence
  have hSs : Summable fun k => ∫ ω, S k ω ∂P :=
    Summable.of_nonneg_of_le (fun k => integral_nonneg (S0 k)) eS ((summable_nat_add_iff 1).2 sE)
  have hWs : Summable fun k => ∫ ω, W k ω ∂P := Summable.of_nonneg_of_le (fun k => integral_nonneg (W0 k)) eW sE
  have hgood : ∀ᵐ ω ∂P, (Summable fun k => S k ω) ∧ Summable fun n => W n ω := by
    filter_upwards [ae_summable hSi S0 hSs, ae_summable hWi W0 hWs] with ω h1 h2 using ⟨h1, h2⟩
  let Y : T → Ω → ℝ := fun t ω => if (Summable fun k => S k ω) ∧ Summable fun n => W n ω then limUnder atTop fun n => X (a n t) ω else 0
  have hYlim (ω : Ω) (hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω) (t : T) :
      Tendsto (fun n => X (a n t) ω) atTop (𝓝 (Y t ω)) := by
    have h1 : CauchySeq fun n => X (a n t) ω := cauchySeq_of_dist_le_of_summable (fun k => S k ω) (fun k => by
      rw [dist_comm, Real.dist_eq]; exact pS k t ω) hω.1
    have h2 : Y t ω = limUnder atTop fun n => X (a n t) ω := if_pos hω
    rw [h2]; exact h1.tendsto_limUnder
  have hYtail (ω : Ω) (hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω) (t : T) (n : ℕ) :
      |X (a n t) ω - Y t ω| ≤ ∑' m, S (n + m) ω := by
    have := dist_le_tsum_of_dist_le_of_tendsto (fun k => S k ω) (fun k => by
      rw [dist_comm, Real.dist_eq]; exact pS k t ω) hω.1 (hYlim ω hω t) n
    rwa [Real.dist_eq] at this
  have hYosc (ω : Ω) (hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω) (n : ℕ) (s t : T) (hst : dist s t ≤ D / 2 ^ n) :
      |Y s ω - Y t ω| ≤ 2 * (∑' m, S (n + m) ω) + W n ω := by
    have h1 := abs_le.1 (hYtail ω hω s n)
    have h2 := abs_le.1 (hYtail ω hω t n)
    have h3 := abs_le.1 (pW n s t hst ω)
    rw [abs_le]; constructor <;> linarith [h1.1, h1.2, h2.1, h2.2, h3.1, h3.2]
  have hosc0 (ω : Ω) (hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω) :
      Tendsto (fun n => 2 * (∑' m, S (n + m) ω) + W n ω) atTop (𝓝 0) := by
    have h1 : Tendsto (fun n => ∑' m, S (n + m) ω) atTop (𝓝 0) := by
      have := tendsto_sum_nat_add fun k => S k ω
      refine this.congr fun n => tsum_congr fun m => by rw [add_comm]
    simpa using (h1.const_mul 2).add hω.2.tendsto_atTop_zero
  have hbdd (ω : Ω) (hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω) (t : T) : |Y t ω| ≤ |X t₀ ω| + ∑' m, S m ω := by
    have h1 := hYtail ω hω t 0
    simp only [a0, zero_add] at h1
    have h2 := abs_sub_abs_le_abs_sub (Y t ω) (X t₀ ω)
    rw [abs_sub_comm] at h2
    linarith
  have hbad (ω : Ω) (hω : ¬((Summable fun k => S k ω) ∧ Summable fun n => W n ω)) (t : T) : Y t ω = 0 := if_neg hω
  haveI : Nonempty T := ⟨t₀⟩
  have hYX (t : T) : Y t =ᵐ[P] X t := by
    let G (m : ℕ) : Finset (T × T) := {(t, a m t), (a m t, t)}
    have hG (m : ℕ) : (G m).Nonempty := ⟨(t, a m t), by simp [G]⟩
    have hd (m : ℕ) (ω : Ω) : |X t ω - X (a m t) ω| ≤ mx X (G m) (hG m) ω := abs_le_mx (hG m) (by simp [G]) (by simp [G]) ω
    have he (m : ℕ) : ∫ ω, mx X (G m) (hG m) ω ∂P ≤ 2 * (D / 2 ^ m) := by
      refine (expect_mx hX (hG m) (σ := D / 2 ^ m) (m := 2) (fun p hp => ?_) (by exact_mod_cast Finset.card_le_two)).trans ?_
      · rcases Finset.mem_insert.1 hp with h | h
        · rw [h]; exact ha m t
        · rw [Finset.mem_singleton.1 h, dist_comm]; exact ha m t
      · refine Real.sqrt_le_iff.2 ⟨by have := hε m; positivity, ?_⟩
        nlinarith [sq_nonneg (D / 2 ^ m)]
    have h1 := ae_summable (fun m => integrable_mx hX (hG m)) (fun m ω => (abs_nonneg _).trans (hd m ω))
      (Summable.of_nonneg_of_le (fun m => integral_nonneg fun ω => (abs_nonneg _).trans (hd m ω)) he (sD.mul_left 2))
    filter_upwards [h1, hgood] with ω h2 hω
    refine tendsto_nhds_unique (hYlim ω hω t) ?_
    have h3 : Tendsto (fun m => X t ω - X (a m t) ω) atTop (𝓝 0) := squeeze_zero_norm (fun m => hd m ω) h2.tendsto_atTop_zero
    have h4 := h3.const_sub (X t ω)
    rw [sub_zero] at h4
    exact h4.congr fun m => sub_sub_cancel _ _
  -- the supremum
  have hsum1 : Integrable (fun ω => ∑' m, S m ω) P :=
    integrable_tsum hSi (hSs.congr fun k => integral_congr_ae (.of_forall fun ω =>
      (Real.norm_of_nonneg (S0 k ω)).symm))
  have hsumM : Summable fun k => ∫ ω, ‖M k ω‖ ∂P :=
    Summable.of_nonneg_of_le (fun k => integral_nonneg fun ω => norm_nonneg _) (fun k => integral_mono (hMi k).norm (hSi k) (MS k)) hSs
  have hsum2 := hasSum_integral_of_summable_integral_norm hMi hsumM
  have hiM : Integrable (fun ω => ∑' m, M m ω) P := integrable_tsum hMi hsumM
  have hBA (ω : Ω) : BddAbove (range fun t => Y t ω) := by
    by_cases hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω
    · exact ⟨_, forall_mem_range.2 fun t => (le_abs_self _).trans (hbdd ω hω t)⟩
    · exact ⟨0, forall_mem_range.2 fun t => (hbad ω hω t).le⟩
  have hYm (t : T) : AEStronglyMeasurable (Y t) P := (hXit t).1.congr (hYX t).symm
  have hCne (n : ℕ) : (C n).Nonempty := ⟨_, haC n t₀⟩
  have hsupm : AEStronglyMeasurable (fun ω => ⨆ t, Y t ω) P := by
    refine aestronglyMeasurable_of_tendsto_ae atTop (f := fun n ω => (C n).sup' (hCne n) fun t => Y t ω)
      (fun n => (integrable_max (hCne n) fun t _ => (hXit t).congr (hYX t).symm).1) ?_
    filter_upwards [hgood] with ω hω
    have h1 (n : ℕ) : (C n).sup' (hCne n) (fun t => Y t ω) ≤ ⨆ t, Y t ω := Finset.sup'_le _ _ fun t _ => le_ciSup (hBA ω) t
    have h2 (n : ℕ) : (⨆ t, Y t ω) - (2 * (∑' m, S (n + m) ω) + W n ω) ≤ (C n).sup' (hCne n) fun t => Y t ω := by
      rw [sub_le_iff_le_add]
      refine ciSup_le fun t => ?_
      have h3 := (abs_le.1 (hYosc ω hω n t (a n t) (ha n t))).2
      have h4 : Y (a n t) ω ≤ (C n).sup' (hCne n) fun t => Y t ω := Finset.le_sup' (fun t => Y t ω) (haC n t)
      linarith
    have h3 := (hosc0 ω hω).const_sub (⨆ t, Y t ω)
    rw [sub_zero] at h3
    exact tendsto_of_tendsto_of_tendsto_of_le_of_le h3 tendsto_const_nhds h2 h1
  have hsupi : Integrable (fun ω => ⨆ t, Y t ω) P := by
    refine (hXi.abs.add hsum1).mono' hsupm ?_
    filter_upwards [hgood] with ω hω
    rw [Real.norm_eq_abs, abs_le]
    refine ⟨?_, ciSup_le fun t => (le_abs_self _).trans (hbdd ω hω t)⟩
    exact (neg_le_of_abs_le (hbdd ω hω t₀)).trans (le_ciSup (hBA ω) t₀)
  refine ⟨Y, hYX, fun ω => ?_, fun ω => ?_, hsupi, ?_⟩
  · by_cases hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω
    · rw [Metric.uniformContinuous_iff]
      intro ε hε0
      obtain ⟨n, hn⟩ := ((hosc0 ω hω).eventually (gt_mem_nhds hε0)).exists
      rcases hD.eq_or_lt with h | h
      · refine ⟨1, one_pos, fun s t _ => ?_⟩
        rw [Real.dist_eq]
        refine (hYosc ω hω n s t ?_).trans_lt hn
        have h1 := dist_triangle_right s t (a 0 t)
        have h2 := ha 0 s
        have h3 := ha 0 t
        rw [a0, ← a0 t] at h2
        rw [← h, zero_div] at h2 h3 ⊢
        linarith
      · exact ⟨D / 2 ^ n, by positivity, fun s t hst => by rw [Real.dist_eq]; exact (hYosc ω hω n s t hst.le).trans_lt hn⟩
    · have : (fun t => Y t ω) = fun _ => 0 := funext (hbad ω hω)
      rw [this]; exact uniformContinuous_const
  · by_cases hω : (Summable fun k => S k ω) ∧ Summable fun n => W n ω
    · exact isBounded_iff_forall_norm_le.2 ⟨_, forall_mem_range.2 fun t => hbdd ω hω t⟩
    · exact isBounded_iff_forall_norm_le.2 ⟨0, forall_mem_range.2 fun t => by rw [hbad ω hω t, norm_zero]⟩
  · have h1 : ∫ ω, ⨆ t, Y t ω ∂P ≤ ∫ ω, (X t₀ ω + ∑' m, M m ω) ∂P := by
      refine integral_mono_ae hsupi (hXi.add hiM) ?_
      filter_upwards [hgood] with ω hω
      refine ciSup_le fun t => ?_
      have h2 : Summable fun k => M k ω := Summable.of_norm_bounded hω.1 fun k => MS k ω
      have h3 := (hYlim ω hω t).sub_const (X t₀ ω)
      have h4 := le_of_tendsto_of_tendsto' h3 h2.hasSum.tendsto_sum_nat fun m => tele m t ω
      change Y t ω ≤ X t₀ ω + ∑' m, M m ω
      linarith
    rw [integral_add hXi hiM, hX0, zero_add] at h1
    exact h1.trans (le_of_tendsto' hsum2.tendsto_sum_nat partM)

/-! ### The entropy integral -/

section
variable (T : Type*) [PseudoMetricSpace T]

/-- The integrand `(log N(ε))^{1/2}`, where `N(ε)` is the smallest number of closed balls of radius `ε` with centres in `T` that cover `T`. It is
`∞` if there is no finite cover. -/
noncomputable def entropy (ε : ℝ) : ℝ≥0∞ :=
  if Metric.coveringNumber ε.toNNReal (univ : Set T) = ⊤ then ∞
  else ENNReal.ofReal √(Real.log (Metric.coveringNumber ε.toNNReal (univ : Set T)).toNat)

/-- Dudley's entropy integral `∫₀^∞ (log N(ε))^{1/2} dε`. -/
noncomputable def entropyIntegral : ℝ≥0∞ := ∫⁻ ε in Ioi (0 : ℝ), entropy T ε

variable {T}

theorem covering_ne_top (hJ : entropyIntegral T ≠ ∞) {ε : ℝ} (hε : 0 < ε) : Metric.coveringNumber ε.toNNReal (univ : Set T) ≠ ⊤ := by
  intro h
  refine hJ (top_le_iff.1 ?_)
  have h1 : ∫⁻ _ in Ioc (0 : ℝ) ε, (∞ : ℝ≥0∞) = ∞ := by
    rw [setLIntegral_const, Real.volume_Ioc, sub_zero, ENNReal.top_mul (ENNReal.ofReal_pos.2 hε).ne']
  rw [← h1]
  refine (setLIntegral_mono' measurableSet_Ioc fun δ hδ => ?_).trans (lintegral_mono_set Ioc_subset_Ioi_self)
  have h2 : Metric.coveringNumber δ.toNNReal (univ : Set T) = ⊤ :=
    top_le_iff.1 (h ▸ Metric.coveringNumber_anti (Real.toNNReal_le_toNNReal hδ.2))
  rw [entropy, if_pos h2]

/-- The nets used for chaining exist if the entropy integral is finite. -/
theorem exists_nets [Nonempty T] (hJ : entropyIntegral T ≠ ∞) : ∃ (D : ℝ) (C : ℕ → Finset T) (a : ℕ → T → T) (N : ℕ → ℝ) (t₀ : T), 0 ≤ D ∧
    (∀ n t, a n t ∈ C n) ∧ (∀ n t, dist t (a n t) ≤ D / 2 ^ n) ∧ (∀ n, 1 ≤ N n) ∧ Monotone N ∧ (∀ n, ((C n).card : ℝ) ≤ N n) ∧ C 0 = {t₀} ∧
    (Summable fun n => D / 2 ^ n * √(Real.log (N n))) ∧ ∑' n, D / 2 ^ n * √(Real.log (N n)) ≤ 2 * (entropyIntegral T).toReal := by
  classical
  obtain ⟨t₁⟩ := ‹Nonempty T›
  -- a minimal cover
  have hcov {ε : ℝ} (hε : 0 < ε) : ∃ C : Finset T, (∀ t, ∃ u ∈ C, dist t u ≤ ε) ∧
      C.card = (Metric.coveringNumber ε.toNNReal (univ : Set T)).toNat := by
    have h1 := covering_ne_top hJ hε
    refine ⟨(Metric.finite_minimalCover (ε := ε.toNNReal) (A := (univ : Set T))).toFinset, fun t => ?_, ?_⟩
    · have h2 := (Metric.isCover_iff_subset_iUnion_closedBall.1 (Metric.isCover_minimalCover h1)) (mem_univ t)
      simp only [mem_iUnion, Metric.mem_closedBall, Real.coe_toNNReal _ hε.le, exists_prop] at h2
      obtain ⟨u, hu, h3⟩ := h2
      exact ⟨u, by simpa using hu, h3⟩
    · rw [← Metric.encard_minimalCover h1, (Metric.finite_minimalCover (ε := ε.toNNReal) (A := (univ : Set T))).encard_eq_coe_toFinset_card]
      rfl
  obtain ⟨C₁, hC₁, -⟩ := hcov one_pos
  set D : ℝ := 2 * (1 + ∑ c ∈ C₁, dist c t₁) with hD
  have hD0 : 0 < D := by have := Finset.sum_nonneg fun c (_ : c ∈ C₁) => dist_nonneg (x := c) (y := t₁); positivity
  have hD1 (t : T) : dist t t₁ ≤ D / 2 := by
    obtain ⟨u, hu, h1⟩ := hC₁ t
    have h2 := Finset.single_le_sum (f := fun c => dist c t₁) (fun c _ => dist_nonneg) hu
    have h3 := dist_triangle t u t₁
    rw [hD]; linarith
  have hD2 (s t : T) : dist s t ≤ D := by linarith [dist_triangle_right s t t₁, hD1 s, hD1 t]
  have hp (n : ℕ) : 0 < D / 2 ^ n := by positivity
  let N : ℕ → ℝ := fun n => ((Metric.coveringNumber (D / 2 ^ n).toNNReal (univ : Set T)).toNat : ℝ)
  have hpos {ε : ℝ} (hε : 0 < ε) : 1 ≤ (Metric.coveringNumber ε.toNNReal (univ : Set T)).toNat := by
    obtain ⟨C, hC, h1⟩ := hcov hε
    rw [← h1]
    obtain ⟨u, hu, -⟩ := hC t₁
    exact Finset.card_pos.2 ⟨u, hu⟩
  have hanti {ε δ : ℝ} (hε : 0 < ε) (hεδ : ε ≤ δ) : (Metric.coveringNumber δ.toNNReal (univ : Set T)).toNat ≤
      (Metric.coveringNumber ε.toNNReal (univ : Set T)).toNat :=
    ENat.toNat_le_toNat (Metric.coveringNumber_anti (Real.toNNReal_le_toNNReal hεδ)) (covering_ne_top hJ hε)
  choose C' hC' hcard using fun n => hcov (hp n)
  let C : ℕ → Finset T := fun n => if n = 0 then {t₁} else C' n
  have hCc (n : ℕ) (t : T) : ∃ u ∈ C n, dist t u ≤ D / 2 ^ n := by
    by_cases hn : n = 0
    · refine ⟨t₁, by simp [C, hn], ?_⟩
      rw [hn, pow_zero, div_one]; exact hD2 t t₁
    · obtain ⟨u, hu, h1⟩ := hC' n t
      exact ⟨u, by simpa [C, hn] using hu, h1⟩
  choose a ha1 ha2 using hCc
  have hN1 (n : ℕ) : 1 ≤ N n := Nat.one_le_cast.2 (hpos (hp n))
  have hdecr {m n : ℕ} (hmn : m ≤ n) : D / 2 ^ n ≤ D / 2 ^ m := by gcongr; exact one_le_two
  have hpart (m : ℕ) : ∑ n ∈ Finset.range m, D / 2 ^ n * √(Real.log (N n)) ≤ 2 * (entropyIntegral T).toReal := by
    have hnn (n : ℕ) : 0 ≤ D / 2 ^ (n + 1) * √(Real.log (N n)) := mul_nonneg (hp _).le (Real.sqrt_nonneg _)
    have h1 (n : ℕ) : ENNReal.ofReal (D / 2 ^ (n + 1) * √(Real.log (N n))) ≤ ∫⁻ ε in Ioc (D / 2 ^ (n + 1)) (D / 2 ^ n), entropy T ε := by
      have h2 : ∫⁻ _ in Ioc (D / 2 ^ (n + 1)) (D / 2 ^ n), ENNReal.ofReal √(Real.log (N n)) =
          ENNReal.ofReal (D / 2 ^ (n + 1) * √(Real.log (N n))) := by
        rw [setLIntegral_const, Real.volume_Ioc, ENNReal.ofReal_mul (hp _).le, mul_comm]
        congr 2; rw [pow_succ]; field_simp; ring
      rw [← h2]
      refine setLIntegral_mono' measurableSet_Ioc fun ε hε => ?_
      have hε0 : 0 < ε := (hp _).trans hε.1
      rw [entropy, if_neg (covering_ne_top hJ hε0)]
      refine ENNReal.ofReal_le_ofReal (Real.sqrt_le_sqrt (Real.log_le_log (by linarith [hN1 n]) ?_))
      exact Nat.cast_le.2 (hanti hε0 hε.2)
    have h3 : ∑ n ∈ Finset.range m, ENNReal.ofReal (D / 2 ^ (n + 1) * √(Real.log (N n))) ≤ entropyIntegral T := by
      refine (Finset.sum_le_sum fun n _ => h1 n).trans ((ENNReal.sum_le_tsum _).trans ?_)
      rw [← lintegral_iUnion (fun n => measurableSet_Ioc)]
      · exact lintegral_mono_set (iUnion_subset fun n ε hε => (hp _).trans hε.1)
      · intro i j hij
        rw [Function.onFun, disjoint_left]
        rintro x hx hy
        rcases lt_or_gt_of_ne hij with h | h
        · exact (hy.2.trans (hdecr h)).not_gt hx.1
        · exact (hx.2.trans (hdecr h)).not_gt hy.1
    rw [← ENNReal.ofReal_sum_of_nonneg fun n _ => hnn n, ← ENNReal.ofReal_toReal hJ, ENNReal.ofReal_le_ofReal_iff ENNReal.toReal_nonneg] at h3
    have h4 : ∑ n ∈ Finset.range m, D / 2 ^ n * √(Real.log (N n)) = 2 * ∑ n ∈ Finset.range m, D / 2 ^ (n + 1) * √(Real.log (N n)) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun n _ => ?_
      rw [pow_succ]; field_simp
    rw [h4]; linarith
  have hnn (n : ℕ) : 0 ≤ D / 2 ^ n * √(Real.log (N n)) := mul_nonneg (hp _).le (Real.sqrt_nonneg _)
  refine ⟨D, C, a, N, t₁, hD0.le, ha1, ha2, hN1, fun m n hmn => ?_, fun n => ?_, by simp [C], summable_of_sum_range_le hnn hpart,
    Real.tsum_le_of_sum_range_le hnn hpart⟩
  · exact Nat.cast_le.2 (hanti (hp n) (hdecr hmn))
  · by_cases hn : n = 0
    · simpa [C, hn] using hN1 0
    · have : C n = C' n := by simp [C, hn]
      rw [this]; exact Nat.cast_le.2 (hcard n).le

/-- Dudley's theorem for processes with sub-Gaussian increments. -/
theorem dudley_subGaussian [Nonempty T] {X : T → Ω → ℝ} (hX : ∀ s t, HasSubgaussianMGF (fun ω => X s ω - X t ω) (nnDist s t ^ 2) P)
    (hXi : ∀ t, Integrable (X t) P) (hX0 : ∀ t, ∫ ω, X t ω ∂P = 0) (hJ : entropyIntegral T ≠ ∞) :
    (∀ (F : Finset T) (hF : F.Nonempty), ∫ ω, F.sup' hF (fun t => X t ω) ∂P ≤ 12 * (entropyIntegral T).toReal) ∧
    ∃ Y : T → Ω → ℝ, (∀ t, Y t =ᵐ[P] X t) ∧ (∀ ω, UniformContinuous fun t => Y t ω) ∧ (∀ ω, Bornology.IsBounded (range fun t => Y t ω)) ∧
      Integrable (fun ω => ⨆ t, Y t ω) P ∧ ∫ ω, ⨆ t, Y t ω ∂P ≤ 12 * (entropyIntegral T).toReal := by
  obtain ⟨D, C, a, N, t₀, hD, h1, h2, h3, h4, h5, h6, h7, h8⟩ := exists_nets hJ
  have h := chaining hX hD h1 h2 h3 h4 h5 h6 h7 h8 (hXi t₀) (hX0 t₀)
  have e : 6 * (2 * (entropyIntegral T).toReal) = 12 * (entropyIntegral T).toReal := by ring
  rwa [e] at h

/-- Q5311783, **Dudley's theorem**: let `X` be a centred Gaussian process indexed by `T`, and let `d(s, t) = (E |X_s - X_t|²)^{1/2}` be the
distance of `T`. Let `J = ∫₀^∞ (log N(T, d; ε))^{1/2} dε` be the entropy integral. Then `E sup_{t ∈ F} X_t ≤ 24 J` for every finite nonempty `F ⊆ T`. If `J`
is finite then `X` has a version `Y` all of whose paths are bounded and uniformly continuous with respect to `d`, and `E sup_{t ∈ T} Y_t ≤ 24 J`. -/
theorem dudley [Nonempty T] {X : T → Ω → ℝ} (hX : IsGaussianProcess X P) (hX0 : ∀ t, ∫ ω, X t ω ∂P = 0)
    (hd : ∀ s t, dist s t = √(∫ ω, |X s ω - X t ω| ^ 2 ∂P)) :
    (∀ (F : Finset T) (hF : F.Nonempty), ENNReal.ofReal (∫ ω, F.sup' hF (fun t => X t ω) ∂P) ≤ 24 * entropyIntegral T) ∧
    (entropyIntegral T ≠ ∞ → ∃ Y : T → Ω → ℝ, (∀ t, Y t =ᵐ[P] X t) ∧ (∀ ω, UniformContinuous fun t => Y t ω) ∧
      (∀ ω, Bornology.IsBounded (range fun t => Y t ω)) ∧ Integrable (fun ω => ⨆ t, Y t ω) P ∧
      ∫ ω, ⨆ t, Y t ω ∂P ≤ 24 * (entropyIntegral T).toReal) := by
  have hXi (t : T) : Integrable (X t) P := (hX.hasGaussianLaw_eval t).integrable
  have hsub (s t : T) : HasSubgaussianMGF (fun ω => X s ω - X t ω) (nnDist s t ^ 2) P := by
    have h1 : HasGaussianLaw (fun ω => X s ω - X t ω) P := hX.hasGaussianLaw_fun_sub
    have h2 := h1.map_eq_gaussianReal
    have h3 : ∫ ω, (X s ω - X t ω) ∂P = 0 := by rw [integral_sub (hXi s) (hXi t), hX0, hX0, sub_zero]
    have h4 : Var[fun ω => X s ω - X t ω; P].toNNReal = nnDist s t ^ 2 := by
      rw [variance_of_integral_eq_zero h1.aemeasurable h3]
      refine NNReal.eq ?_
      have h5 : 0 ≤ ∫ ω, (X s ω - X t ω) ^ 2 ∂P := integral_nonneg fun ω => sq_nonneg _
      rw [Real.coe_toNNReal _ h5, NNReal.coe_pow, coe_nnDist, hd, Real.sq_sqrt (integral_nonneg fun ω => sq_nonneg _)]
      simp only [sq_abs]
    rw [h3, h4] at h2
    constructor
    · intro l
      have h5 : Integrable (fun x => Real.exp (l * x)) (P.map fun ω => X s ω - X t ω) := by rw [h2]; exact integrable_exp_mul_gaussianReal l
      exact (integrable_map_measure h5.1 h1.aemeasurable).1 h5
    · intro l
      rw [mgf_gaussianReal ⟨h1.aemeasurable, h2⟩]; simp
  constructor
  · intro F hF
    by_cases hJ : entropyIntegral T = ∞
    · rw [hJ]; simp
    · have h1 := (dudley_subGaussian hsub hXi hX0 hJ).1 F hF
      rw [← ENNReal.ofReal_toReal hJ, ← ENNReal.ofReal_ofNat, ← ENNReal.ofReal_mul (by norm_num)]
      refine ENNReal.ofReal_le_ofReal (h1.trans ?_)
      have := ENNReal.toReal_nonneg (a := entropyIntegral T)
      linarith
  · intro hJ
    obtain ⟨Y, h1, h2, h3, h4, h5⟩ := (dudley_subGaussian hsub hXi hX0 hJ).2
    refine ⟨Y, h1, h2, h3, h4, h5.trans ?_⟩
    have := ENNReal.toReal_nonneg (a := entropyIntegral T)
    linarith

end

end Thousand.Dudley
