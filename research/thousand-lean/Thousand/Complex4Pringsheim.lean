import Mathlib.Algebra.ContinuedFractions.Determinant
import Mathlib.Algebra.ContinuedFractions.TerminatedStable
import Mathlib.Algebra.ContinuedFractions.Translations
import Mathlib.Analysis.Normed.Field.Lemmas
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Topology.Algebra.InfiniteSum.Real

/-!
# The Śleszyński–Pringsheim theorem on continued fractions

If `|b n| ≥ |a n| + 1` for all `n`, the continued fraction `a₁ / (b₁ + a₂ / (b₂ + ⋯))` converges absolutely, and its value is at most `1` in absolute
value.
-/

set_option autoImplicit false

open Filter Topology Finset

namespace Thousand.Pringsheim

variable {𝕜 : Type*} [NormedField 𝕜] {a b : ℕ → 𝕜} {A B : ℕ → 𝕜}

/-- The denominators grow. -/
theorem den_growth (h : ∀ n, ‖a n‖ + 1 ≤ ‖b n‖) (B0 : B 0 = 1) (B1 : B 1 = b 0) (hB : ∀ n, B (n + 2) = b (n + 1) * B (n + 1) + a (n + 1) * B n) (n : ℕ) :
    ∏ i ∈ range (n + 1), ‖a i‖ ≤ ‖B (n + 1)‖ - ‖B n‖ := by
  induction n with
  | zero => simp only [zero_add, prod_range_one, B0, B1, norm_one]; linarith [h 0]
  | succ n ih =>
    rw [prod_range_succ]
    have h1 : ‖b (n + 1)‖ * ‖B (n + 1)‖ - ‖a (n + 1)‖ * ‖B n‖ ≤ ‖B (n + 2)‖ := by
      rw [hB, ← norm_mul, ← norm_mul]
      have := norm_sub_norm_le (b (n + 1) * B (n + 1)) (-(a (n + 1) * B n))
      rwa [sub_neg_eq_add, norm_neg] at this
    have h2 := mul_le_mul_of_nonneg_right (h (n + 1)) (norm_nonneg (B (n + 1)))
    have h3 := mul_le_mul_of_nonneg_right ih (norm_nonneg (a (n + 1)))
    change _ ≤ ‖B (n + 2)‖ - ‖B (n + 1)‖
    nlinarith

theorem one_le_den (h : ∀ n, ‖a n‖ + 1 ≤ ‖b n‖) (B0 : B 0 = 1) (B1 : B 1 = b 0) (hB : ∀ n, B (n + 2) = b (n + 1) * B (n + 1) + a (n + 1) * B n) (n : ℕ) :
    1 ≤ ‖B n‖ := by
  induction n with
  | zero => simp [B0]
  | succ n ih =>
    have h1 := den_growth h B0 B1 hB n
    have h2 : 0 ≤ ∏ i ∈ range (n + 1), ‖a i‖ := prod_nonneg fun _ _ => norm_nonneg _
    linarith

/-- The determinant formula. -/
theorem det (A0 : A 0 = 0) (A1 : A 1 = a 0) (hA : ∀ n, A (n + 2) = b (n + 1) * A (n + 1) + a (n + 1) * A n)
    (B0 : B 0 = 1) (B1 : B 1 = b 0) (hB : ∀ n, B (n + 2) = b (n + 1) * B (n + 1) + a (n + 1) * B n) (n : ℕ) :
    ‖A (n + 1) * B n - A n * B (n + 1)‖ = ∏ i ∈ range (n + 1), ‖a i‖ := by
  induction n with
  | zero => simp [A0, A1, B0]
  | succ n ih =>
    rw [prod_range_succ, ← ih, ← norm_mul, ← norm_neg]
    congr 1
    rw [hA, hB]; ring

/-- The differences of the convergents are bounded by a telescoping series. -/
theorem dist_convergents (h : ∀ n, ‖a n‖ + 1 ≤ ‖b n‖) (A0 : A 0 = 0) (A1 : A 1 = a 0) (hA : ∀ n, A (n + 2) = b (n + 1) * A (n + 1) + a (n + 1) * A n)
    (B0 : B 0 = 1) (B1 : B 1 = b 0) (hB : ∀ n, B (n + 2) = b (n + 1) * B (n + 1) + a (n + 1) * B n) (n : ℕ) :
    ‖A (n + 1) / B (n + 1) - A n / B n‖ ≤ 1 / ‖B n‖ - 1 / ‖B (n + 1)‖ := by
  have h1 := one_le_den h B0 B1 hB n
  have h2 := one_le_den h B0 B1 hB (n + 1)
  have p1 : 0 < ‖B n‖ := by linarith
  have p2 : 0 < ‖B (n + 1)‖ := by linarith
  rw [div_sub_div _ _ (norm_pos_iff.1 p2) (norm_pos_iff.1 p1), norm_div, norm_mul, mul_comm (B (n + 1)) (A n), det A0 A1 hA B0 B1 hB,
    div_sub_div _ _ p1.ne' p2.ne', one_mul, mul_one, mul_comm ‖B n‖]
  gcongr
  exact den_growth h B0 B1 hB n

theorem sum_dist_le (h : ∀ n, ‖a n‖ + 1 ≤ ‖b n‖) (A0 : A 0 = 0) (A1 : A 1 = a 0) (hA : ∀ n, A (n + 2) = b (n + 1) * A (n + 1) + a (n + 1) * A n)
    (B0 : B 0 = 1) (B1 : B 1 = b 0) (hB : ∀ n, B (n + 2) = b (n + 1) * B (n + 1) + a (n + 1) * B n) (n : ℕ) :
    ∑ k ∈ range n, ‖A (k + 1) / B (k + 1) - A k / B k‖ ≤ 1 := by
  refine (sum_le_sum fun k _ => dist_convergents h A0 A1 hA B0 B1 hB k).trans ?_
  have h1 := sum_range_sub' (fun k => 1 / ‖B k‖) n
  rw [h1, B0, norm_one, div_one]
  have : 0 ≤ 1 / ‖B n‖ := by positivity
  linarith

theorem norm_num_le (h : ∀ n, ‖a n‖ + 1 ≤ ‖b n‖) (A0 : A 0 = 0) (A1 : A 1 = a 0) (hA : ∀ n, A (n + 2) = b (n + 1) * A (n + 1) + a (n + 1) * A n)
    (B0 : B 0 = 1) (B1 : B 1 = b 0) (hB : ∀ n, B (n + 2) = b (n + 1) * B (n + 1) + a (n + 1) * B n) (n : ℕ) : ‖A n / B n‖ ≤ 1 := by
  have h1 := sum_range_sub (fun k => A k / B k) n
  simp only [A0, zero_div, sub_zero] at h1
  rw [← h1]
  exact (norm_sum_le _ _).trans (sum_dist_le h A0 A1 hA B0 B1 hB n)

/-- Q8081891, **Śleszyński–Pringsheim theorem**: let `a n`, `b n` be (real or complex) numbers with `|b n| ≥ |a n| + 1` for all `n`. Then the continued
fraction `a 0 / (b 0 + a 1 / (b 1 + a 2 / (b 2 + ⋯)))` converges: no denominator of a convergent vanishes, the series of the differences of successive
convergents converges absolutely, and the limit `f` of the convergents satisfies `|f| ≤ 1`, and `f ≠ 0` if `a 0 ≠ 0`. -/
theorem sleszynski_pringsheim [CompleteSpace 𝕜] (g : GenContFract 𝕜) (hg : g.h = 0) (hs : ∀ n, g.s.get? n = some ⟨a n, b n⟩)
    (h : ∀ n, ‖a n‖ + 1 ≤ ‖b n‖) :
    (∀ n, g.dens n ≠ 0) ∧ Summable (fun n => ‖g.convs (n + 1) - g.convs n‖) ∧
      ∃ f : 𝕜, Tendsto g.convs atTop (𝓝 f) ∧ ‖f‖ ≤ 1 ∧ (a 0 ≠ 0 → f ≠ 0) := by
  have A0 : g.nums 0 = 0 := by rw [GenContFract.zeroth_num_eq_h, hg]
  have B0 : g.dens 0 = 1 := GenContFract.zeroth_den_eq_one
  have A1 : g.nums 1 = a 0 := by rw [GenContFract.first_num_eq (hs 0), hg]; simp
  have B1 : g.dens 1 = b 0 := GenContFract.first_den_eq (hs 0)
  have hA (n : ℕ) : g.nums (n + 2) = b (n + 1) * g.nums (n + 1) + a (n + 1) * g.nums n := GenContFract.nums_recurrence (hs (n + 1)) rfl rfl
  have hB (n : ℕ) : g.dens (n + 2) = b (n + 1) * g.dens (n + 1) + a (n + 1) * g.dens n := GenContFract.dens_recurrence (hs (n + 1)) rfl rfl
  have hconv (n : ℕ) : g.convs n = g.nums n / g.dens n := rfl
  have hden := one_le_den h B0 B1 hB
  have hsum : Summable (fun n => ‖g.convs (n + 1) - g.convs n‖) :=
    summable_of_sum_range_le (fun _ => norm_nonneg _) (sum_dist_le h A0 A1 hA B0 B1 hB)
  have hlim : Tendsto g.convs atTop (𝓝 (∑' n, (g.convs (n + 1) - g.convs n))) := by
    have h1 := hsum.of_norm.hasSum.tendsto_sum_nat
    refine h1.congr fun n => ?_
    exact (sum_range_sub (fun n => g.nums n / g.dens n) n).trans (by simp only [A0, zero_div, sub_zero]; rfl)
  refine ⟨fun n h0 => ?_, hsum, _, hlim, le_of_tendsto' hlim.norm (norm_num_le h A0 A1 hA B0 B1 hB), fun ha hf => ?_⟩
  · have := hden n; rw [h0, norm_zero] at this; linarith
  -- the tail of the continued fraction
  let U : ℕ → 𝕜 := fun n => g.nums (n + 1) / a 0
  let V : ℕ → 𝕜 := fun n => g.dens (n + 1) - b 0 * U n
  have hU (n : ℕ) : U (n + 2) = b (n + 1 + 1) * U (n + 1) + a (n + 1 + 1) * U n := by
    simp only [U]; rw [show n + 2 + 1 = n + 1 + 2 from rfl, hA (n + 1)]; ring
  have hV (n : ℕ) : V (n + 2) = b (n + 1 + 1) * V (n + 1) + a (n + 1 + 1) * V n := by
    simp only [V]; rw [hU, show n + 2 + 1 = n + 1 + 2 from rfl, hB (n + 1)]; ring
  have U0 : U 0 = 1 := by simp [U, A1, ha]
  have U1 : U 1 = b 1 := by
    have : g.nums 2 = b 1 * a 0 := by rw [hA 0, zero_add, A1, A0]; ring
    simp [U, this, ha]
  have V0 : V 0 = 0 := by simp [V, U0, B1]
  have V1 : V 1 = a 1 := by
    have : g.dens 2 = b 1 * b 0 + a 1 := by rw [hB 0, zero_add, B1, B0]; ring
    simp only [V]; rw [U1, this]; ring
  have h' : ∀ n, ‖a (n + 1)‖ + 1 ≤ ‖b (n + 1)‖ := fun n => h (n + 1)
  have key (n : ℕ) : ‖a 0‖ / (‖b 0‖ + 1) ≤ ‖g.convs (n + 1)‖ := by
    have k1 : ‖V n / U n‖ ≤ 1 := norm_num_le (a := fun n => a (n + 1)) (b := fun n => b (n + 1)) h' V0 V1 hV U0 U1 hU n
    have k2 : 1 ≤ ‖U n‖ := one_le_den (a := fun n => a (n + 1)) (b := fun n => b (n + 1)) h' U0 U1 hU n
    have k3 : ‖V n‖ ≤ ‖U n‖ := by rwa [norm_div, div_le_one (by linarith)] at k1
    have k4 : g.nums (n + 1) = a 0 * U n := by simp only [U]; field_simp
    have k5 : ‖g.dens (n + 1)‖ ≤ (‖b 0‖ + 1) * ‖U n‖ := by
      have e : g.dens (n + 1) = b 0 * U n + V n := by simp only [V]; ring
      rw [e]
      refine (norm_add_le _ _).trans ?_
      rw [norm_mul]; linarith
    have k6 := hden (n + 1)
    rw [hconv, norm_div, k4, norm_mul, div_le_div_iff₀ (by positivity) (by linarith)]
    calc ‖a 0‖ * ‖g.dens (n + 1)‖ ≤ ‖a 0‖ * ((‖b 0‖ + 1) * ‖U n‖) := by gcongr
      _ = _ := by ring
  have h1 := ge_of_tendsto' ((tendsto_add_atTop_iff_nat 1).2 hlim).norm key
  rw [hf, norm_zero] at h1
  have : 0 < ‖a 0‖ / (‖b 0‖ + 1) := div_pos (norm_pos_iff.2 ha) (by positivity)
  linarith

end Thousand.Pringsheim
