import ABCChain.FLT

/-!
# *abc* ⇒ the Fermat–Catalan conjecture

Apply *abc* with `ε = 1/84` to `A + B = C`, `A = a^m, B = b^n, C = c^k`.
Since `a ≤ C^(1/m)` etc., `rad(ABC) ≤ abc ≤ C^s` with `s = 1/m + 1/n + 1/k`.
The largest value of `s` below `1` is `41/42` (at `{2, 3, 7}`), and
`(41/42)(1 + 1/84) < 1`, so `rad(ABC)^(1+1/84) < C` for every solution:
every solution is an *abc* exception, and there are finitely many of those.

The proof follows `fermat_catalan.variants.of_abc` in google-deepmind/formal-conjectures,
`FormalConjectures/Wikipedia/FermatCatalanConjecture.lean` at commit
8f887c20fab71e8d11e27b45393c615fafe8b678 (Apache-2.0), adapted to the
definitions in `ABCChain.Statement`. The reference for the implication is
M. Waldschmidt, *Lecture on the abc conjecture and some of its consequences*, §3.3.
-/

namespace ABCChain

/-- If `1/m + 1/n + 1/k < 1` then `1/m + 1/n + 1/k ≤ 41/42`. -/
theorem recip_sum_le {m n k : ℕ} (hm : 0 < m) (hn : 0 < n) (hk : 0 < k)
    (hs : (1 / m + 1 / n + 1 / k : ℝ) < 1) : (1 / m + 1 / n + 1 / k : ℝ) ≤ 41 / 42 := by
  -- Scale by lcm(1, …, 7) = 420; each term `420/p` is ≤ 60 or one of a few values.
  let P (x : ℝ) := 0 < x ∧ (x ≤ 60 ∨ x = 70 ∨ x = 84 ∨ x = 105 ∨ x = 140 ∨ x = 210 ∨ x = 420)
  have classify (p : ℕ) (hp : 0 < p) : P (420 * (1 / p)) := by
    refine ⟨by positivity, ?_⟩
    by_cases h7 : 7 ≤ p
    · left
      rw [← mul_div_assoc, div_le_iff₀ (by positivity)]
      linarith [show (7 : ℝ) ≤ p by exact_mod_cast h7]
    interval_cases p <;> norm_num
  have gap (x y z : ℝ) (hx : P x) (hy : P y) (hz : P z) (h : x + y + z < 420) :
      x + y + z ≤ 410 := by
    obtain ⟨hx0, hx | hx | hx | hx | hx | hx | hx⟩ := hx <;>
    obtain ⟨hy0, hy | hy | hy | hy | hy | hy | hy⟩ := hy <;>
    obtain ⟨hz0, hz | hz | hz | hz | hz | hz | hz⟩ := hz <;> linarith
  linarith [gap _ _ _ (classify _ hm) (classify _ hn) (classify _ hk) (by linarith)]

/-- **The *abc* conjecture implies the Fermat–Catalan conjecture.** -/
theorem fermatCatalan_of_abc (habc : ABC) : FermatCatalan := by
  refine (habc (1 / 84) (by norm_num)).subset ?_
  rintro _ ⟨⟨a, b, c, m, n, k⟩, ⟨ha, hb, hc, hm, hn, hk, hab, hbc, hac, heq, hs⟩, rfl⟩
  simp only [Set.mem_ofPred_eq]
  refine ⟨pow_pos ha m, pow_pos hb n, pow_pos hc k, ?_, heq, ?_⟩
  · rw [← heq]; exact pairwise_coprime_of_add (hab.pow m n)
  set C := c ^ k with hCdef
  have hA := pow_pos ha m
  have hB := pow_pos hb n
  have hgt : (1 : ℝ) < C := by exact_mod_cast (show 1 < C by omega)
  have hC0 : (0 : ℝ) < C := zero_lt_one.trans hgt
  have root (x p : ℕ) (hp : 0 < p) (hx : x ^ p ≤ C) : (x : ℝ) ≤ (C : ℝ) ^ (1 / p : ℝ) := by
    rw [one_div, Real.le_rpow_inv_iff_of_pos (by positivity) hC0.le (by positivity),
      Real.rpow_natCast]
    exact_mod_cast hx
  have hrad : radical (a ^ m * b ^ n * C) ≤ a * b * c := by
    calc radical (a ^ m * b ^ n * C)
        ≤ radical (a ^ m * b ^ n) * radical C := radical_mul_le (by positivity) (by positivity)
      _ ≤ radical (a ^ m) * radical (b ^ n) * radical C := by
        gcongr; exact radical_mul_le (by positivity) (by positivity)
      _ = radical a * radical b * radical c := by
        rw [hCdef, radical_pow _ hm.ne', radical_pow _ hn.ne', radical_pow _ hk.ne']
      _ ≤ a * b * c := by
        gcongr
        · exact radical_le_self ha.ne'
        · exact radical_le_self hb.ne'
        · exact radical_le_self hc.ne'
  set s : ℝ := 1 / m + 1 / n + 1 / k with hsdef
  have hr : (radical (a ^ m * b ^ n * C) : ℝ) ≤ (C : ℝ) ^ s := by
    refine (Nat.cast_le.mpr hrad).trans ?_
    simp only [hsdef, Real.rpow_add hC0, Nat.cast_mul]
    gcongr
    · exact root _ _ hm (by omega)
    · exact root _ _ hn (by omega)
    · exact root _ _ hk le_rfl
  refine (Real.rpow_le_rpow (by positivity) hr (by norm_num : (0 : ℝ) ≤ 1 + 1 / 84)).trans_lt ?_
  rw [← Real.rpow_mul hC0.le]
  apply Real.rpow_lt_self_of_one_lt hgt
  have := recip_sum_le hm hn hk hs
  rw [← hsdef] at this
  linarith

end ABCChain
