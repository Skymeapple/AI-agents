import Mathlib.Analysis.Normed.Group.Ultra
import Mathlib.Topology.Algebra.InfiniteSum.Nonarchimedean
import Mathlib.Analysis.Normed.Field.Ultra
import Mathlib.Data.Set.Card
import Mathlib.Tactic

/-!
# Strassmann's theorem
-/

set_option autoImplicit false

open Filter Topology Set

namespace Thousand.Strassmann

variable {K : Type*} [NormedField K] [IsUltrametricDist K] [CompleteSpace K]

theorem tendsto_mul_pow {a : ℕ → K} (ha : Tendsto a atTop (𝓝 0)) {x : K} (hx : ‖x‖ ≤ 1) :
    Tendsto (fun n => a n * x ^ n) atTop (𝓝 0) := by
  have h := ha.norm
  rw [norm_zero] at h
  refine squeeze_zero_norm (fun n => ?_) h
  rw [norm_mul, norm_pow]
  exact mul_le_of_le_one_right (norm_nonneg _) (pow_le_one₀ (norm_nonneg _) hx)

theorem summable {a : ℕ → K} (ha : Tendsto a atTop (𝓝 0)) {x : K} (hx : ‖x‖ ≤ 1) :
    Summable fun n => a n * x ^ n :=
  NonarchimedeanAddGroup.summable_of_tendsto_cofinite_zero
    (by rw [Nat.cofinite_eq_atTop]; exact tendsto_mul_pow ha hx)

/-- The coefficients of the quotient of `∑ a n x^n` by `x - α`. -/
noncomputable def quot (a : ℕ → K) (α : K) (j : ℕ) : K := ∑' k, a (j + 1 + k) * α ^ k

variable {a : ℕ → K} {α : K}

theorem tendsto_shift (ha : Tendsto a atTop (𝓝 0)) (j : ℕ) : Tendsto (fun k => a (j + k)) atTop (𝓝 0) := by
  have := (tendsto_add_atTop_iff_nat j).2 ha
  simpa only [add_comm] using this

theorem quot_le (hα : ‖α‖ ≤ 1) {j : ℕ} {C : ℝ} (hC : ∀ i, j < i → ‖a i‖ ≤ C) : ‖quot a α j‖ ≤ C := by
  refine IsUltrametricDist.norm_tsum_le_of_forall_le fun k => ?_
  rw [norm_mul, norm_pow]
  exact (mul_le_of_le_one_right (norm_nonneg _) (pow_le_one₀ (norm_nonneg _) hα)).trans (hC _ (by omega))

theorem tendsto_quot (ha : Tendsto a atTop (𝓝 0)) (hα : ‖α‖ ≤ 1) : Tendsto (quot a α) atTop (𝓝 0) := by
  rw [Metric.tendsto_atTop] at ha ⊢
  intro ε hε
  obtain ⟨N, hN⟩ := ha (ε / 2) (by linarith)
  refine ⟨N, fun j hj => ?_⟩
  rw [dist_zero_right]
  refine (quot_le hα (C := ε / 2) fun i hi => ?_).trans_lt (by linarith)
  simpa using (hN i (by omega)).le

theorem quot_rec (ha : Tendsto a atTop (𝓝 0)) (hα : ‖α‖ ≤ 1) (j : ℕ) :
    quot a α j = a (j + 1) + α * quot a α (j + 1) := by
  rw [quot, (summable (tendsto_shift ha (j + 1)) hα).tsum_eq_zero_add, quot, ← tsum_mul_left]
  simp only [add_zero, pow_zero, mul_one]
  congr 1
  refine tsum_congr fun k => ?_
  rw [pow_succ, show j + 1 + (k + 1) = j + 1 + 1 + k by ring]; ring

theorem eval_eq (ha : Tendsto a atTop (𝓝 0)) (hα : ‖α‖ ≤ 1) (h0 : ∑' n, a n * α ^ n = 0) {x : K}
    (hx : ‖x‖ ≤ 1) : ∑' n, a n * x ^ n = (x - α) * ∑' n, quot a α n * x ^ n := by
  have hb := summable (tendsto_quot ha hα) hx
  have h1 : a 0 + α * quot a α 0 = 0 := by
    rw [← h0, (summable ha hα).tsum_eq_zero_add, quot, ← tsum_mul_left]
    simp only [pow_zero, mul_one]
    congr 1
    refine tsum_congr fun k => ?_
    rw [pow_succ, show 0 + 1 + k = k + 1 by ring]; ring
  have hb' : Summable fun n => quot a α (n + 1) * x ^ (n + 1) := (summable_nat_add_iff 1).2 hb
  have h2 : ∑' n, a (n + 1) * x ^ (n + 1) =
      x * ∑' n, quot a α n * x ^ n - α * ∑' n, quot a α (n + 1) * x ^ (n + 1) := by
    rw [← tsum_mul_left, ← tsum_mul_left, ← (hb.mul_left x).tsum_sub (hb'.mul_left α)]
    refine tsum_congr fun n => ?_
    rw [quot_rec ha hα n]; ring
  rw [(summable ha hx).tsum_eq_zero_add, h2, sub_mul]
  nth_rewrite 3 [hb.tsum_eq_zero_add]
  simp only [pow_zero, mul_one]
  linear_combination h1

theorem exists_bound (ha : Tendsto a atTop (𝓝 0)) {N : ℕ} (hN : ∀ n, N < n → ‖a n‖ < ‖a N‖) :
    ∃ C, 0 ≤ C ∧ C < ‖a N‖ ∧ ∀ n, N < n → ‖a n‖ ≤ C := by
  have hpos : 0 < ‖a N‖ := (norm_nonneg _).trans_lt (hN (N + 1) (Nat.lt_succ_self _))
  obtain ⟨M, hM⟩ := (Metric.tendsto_atTop.1 ha) (‖a N‖ / 2) (by linarith)
  rcases (Finset.Ioc N (max M N)).eq_empty_or_nonempty with he | hne
  · refine ⟨‖a N‖ / 2, by linarith, by linarith, fun n hn => ?_⟩
    have h1 : n ∉ Finset.Ioc N (max M N) := by rw [he]; simp
    have h2 : M ≤ n := by simp only [Finset.mem_Ioc, not_and, not_le] at h1; have := h1 hn; omega
    simpa using (hM n h2).le
  · obtain ⟨i, hi, hmax⟩ := Finset.exists_max_image _ (fun n => ‖a n‖) hne
    refine ⟨max (‖a N‖ / 2) ‖a i‖, le_max_of_le_left (by linarith),
      max_lt (by linarith) (hN i (Finset.mem_Ioc.1 hi).1), fun n hn => ?_⟩
    by_cases h : n ≤ max M N
    · exact le_max_of_le_right (hmax n (Finset.mem_Ioc.2 ⟨hn, h⟩))
    · refine le_max_of_le_left ?_
      have h2 : M ≤ n := by omega
      simpa using (hM n h2).le

theorem encard_zeros_le (N : ℕ) : ∀ a : ℕ → K, Tendsto a atTop (𝓝 0) → (∀ n, ‖a n‖ ≤ ‖a N‖) →
    (∀ n, N < n → ‖a n‖ < ‖a N‖) → {x : K | ‖x‖ ≤ 1 ∧ ∑' n, a n * x ^ n = 0}.encard ≤ N := by
  induction N with
  | zero =>
    intro a ha _ hN
    obtain ⟨C, hC0, hC, hCa⟩ := exists_bound ha hN
    have : {x : K | ‖x‖ ≤ 1 ∧ ∑' n, a n * x ^ n = 0} = ∅ := by
      refine eq_empty_of_forall_notMem fun x ⟨hx, h0⟩ => ?_
      rw [(summable ha hx).tsum_eq_zero_add, pow_zero, mul_one] at h0
      have h1 : ‖∑' n, a (n + 1) * x ^ (n + 1)‖ ≤ C := by
        refine IsUltrametricDist.norm_tsum_le_of_forall_le fun k => ?_
        rw [norm_mul, norm_pow]
        exact (mul_le_of_le_one_right (norm_nonneg _) (pow_le_one₀ (norm_nonneg _) hx)).trans
          (hCa _ (by omega))
      rw [eq_neg_of_add_eq_zero_left h0, norm_neg] at hC
      exact absurd h1 (not_le.2 hC)
    simp [this]
  | succ N ih =>
    intro a ha hmax hN
    rcases eq_empty_or_nonempty {x : K | ‖x‖ ≤ 1 ∧ ∑' n, a n * x ^ n = 0} with he | ⟨α, hα, h0⟩
    · simp [he]
    obtain ⟨C, hC0, hC, hCa⟩ := exists_bound ha hN
    have h1 : ‖quot a α (N + 1)‖ ≤ C := quot_le hα hCa
    have h2 : ‖quot a α N‖ = ‖a (N + 1)‖ := by
      have h3 : ‖α * quot a α (N + 1)‖ < ‖a (N + 1)‖ := by
        rw [norm_mul]
        exact (mul_le_of_le_one_left (norm_nonneg _) hα).trans_lt (h1.trans_lt hC)
      rw [quot_rec ha hα, IsUltrametricDist.norm_add_eq_max_of_norm_ne_norm h3.ne', max_eq_left h3.le]
    have h3 := ih (quot a α) (tendsto_quot ha hα) (fun n => by rw [h2]; exact quot_le hα fun i _ => hmax i)
      fun n hn => by
        rw [h2]; exact (quot_le hα fun i hi => hCa i (by omega)).trans_lt hC
    calc _ ≤ (insert α {x : K | ‖x‖ ≤ 1 ∧ ∑' n, quot a α n * x ^ n = 0}).encard := by
          refine encard_le_encard fun x ⟨hx, hx0⟩ => ?_
          rw [eval_eq ha hα h0 hx, mul_eq_zero] at hx0
          rcases hx0 with h | h
          · exact Or.inl (sub_eq_zero.1 h)
          · exact Or.inr ⟨hx, h⟩
      _ ≤ _ := (encard_insert_le _ _).trans (by push_cast; gcongr)

/-- Q7621715, **Strassmann's theorem**: let `K` be a field complete with respect to a non-archimedean
absolute value, and let `f x = ∑ a n x^n` be a power series with coefficients in `K`, not all zero, with
`a n → 0`, so that it converges on the valuation ring `|x| ≤ 1`. Then there is a largest index `N` for which
`|a N|` is the maximum of the numbers `|a n|`, and `f` has at most `N` zeros `x` with `|x| ≤ 1`; in particular,
there are only finitely many. -/
theorem strassmann (ha : Tendsto a atTop (𝓝 0)) (hne : ∃ n, a n ≠ 0) :
    ∃ N : ℕ, (∀ n, ‖a n‖ ≤ ‖a N‖) ∧ (∀ n, N < n → ‖a n‖ < ‖a N‖) ∧
      {x : K | ‖x‖ ≤ 1 ∧ ∑' n, a n * x ^ n = 0}.Finite ∧
      {x : K | ‖x‖ ≤ 1 ∧ ∑' n, a n * x ^ n = 0}.ncard ≤ N := by
  classical
  obtain ⟨n₀, hn₀⟩ := hne
  obtain ⟨M, hM⟩ := (Metric.tendsto_atTop.1 ha) ‖a n₀‖ (norm_pos_iff.2 hn₀)
  simp only [dist_zero_right] at hM
  have hn₀M : n₀ < M := by by_contra h; exact lt_irrefl _ (hM n₀ (not_lt.1 h))
  obtain ⟨i, hi, hmax⟩ := Finset.exists_max_image (Finset.range M) (fun n => ‖a n‖)
    ⟨n₀, Finset.mem_range.2 hn₀M⟩
  have hmax' (n : ℕ) : ‖a n‖ ≤ ‖a i‖ := by
    by_cases h : n < M
    · exact hmax n (Finset.mem_range.2 h)
    · exact (hM n (not_lt.1 h)).le.trans (hmax n₀ (Finset.mem_range.2 hn₀M))
  have hP : ∃ n, n ≤ M ∧ ‖a n‖ = ‖a i‖ := ⟨i, (Finset.mem_range.1 hi).le, rfl⟩
  set N := Nat.findGreatest (fun n => ‖a n‖ = ‖a i‖) M with hNdef
  have hNs : ‖a N‖ = ‖a i‖ := Nat.findGreatest_spec (P := fun n => ‖a n‖ = ‖a i‖) hP.choose_spec.1 hP.choose_spec.2
  have h1 : ∀ n, ‖a n‖ ≤ ‖a N‖ := fun n => hNs ▸ hmax' n
  have h2 : ∀ n, N < n → ‖a n‖ < ‖a N‖ := fun n hn => by
    refine (h1 n).lt_of_ne fun h => ?_
    by_cases hnM : n ≤ M
    · exact Nat.findGreatest_is_greatest hn hnM (h.trans hNs)
    · have h3 := (hM n (by omega)).trans_le (hmax' n₀)
      rw [h, hNs] at h3; exact lt_irrefl _ h3
  have h3 := encard_zeros_le N a ha h1 h2
  have hfin : {x : K | ‖x‖ ≤ 1 ∧ ∑' n, a n * x ^ n = 0}.Finite := finite_of_encard_le_coe h3
  refine ⟨N, h1, h2, hfin, ?_⟩
  rw [← hfin.cast_ncard_eq] at h3
  exact_mod_cast h3

end Thousand.Strassmann
