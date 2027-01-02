import ABCChain.Equiv

/-!
# *abc* ⇒ Fermat's Last Theorem for all large exponents

Reduce to `gcd(a, b) = 1`. Then `aⁿ, bⁿ, cⁿ` are pairwise coprime and
`rad(aⁿbⁿcⁿ) = rad(abc) ≤ abc ≤ c³`, so *abc* with `ε = 1` and constant `K`
gives `cⁿ < K c⁶`. Since `c ≥ 2` this fails once `2^(n-6) ≥ K`.

`flt_of_abcAt` is the effective statement: an explicit *abc* constant `K` for
`ε = 1` yields FLT for every `n ≥ 6` with `K ≤ 2^(n-6)`.
-/

namespace ABCChain

/-- `{x, y, x + y}` is pairwise coprime when `x` and `y` are coprime. -/
theorem pairwise_coprime_of_add {x y : ℕ} (h : x.Coprime y) :
    ({x, y, x + y} : Set ℕ).Pairwise Nat.Coprime := by
  simp [Set.pairwise_insert_of_symm, Nat.coprime_self_add_right, Nat.coprime_add_self_right]
  exact ⟨fun _ => h.symm, fun _ => h, fun _ => h⟩

/-- The coprime case. -/
theorem flt_coprime_of_abcAt {K : ℝ} (h : ABCAt 1 K) {n : ℕ} (hn : 6 ≤ n)
    (hK : K ≤ 2 ^ (n - 6)) {a b c : ℕ} (ha : 0 < a) (hb : 0 < b) (hab : a.Coprime b)
    (heq : a ^ n + b ^ n = c ^ n) : False := by
  have hn0 : n ≠ 0 := by omega
  have hc : 0 < c := by
    rcases Nat.eq_zero_or_pos c with rfl | hc
    · simp [hn0] at heq; omega
    · exact hc
  have hAB := h (a ^ n) (b ^ n) (c ^ n) (by positivity) (by positivity) (by positivity)
    (by rw [← heq]; exact pairwise_coprime_of_add (hab.pow n n)) heq
  -- `a, b < c`
  have hac : a < c := by
    have : a ^ n < c ^ n := by rw [← heq]; have := pow_pos hb n; omega
    exact (Nat.pow_lt_pow_iff_left hn0).mp this
  have hbc : b < c := by
    have : b ^ n < c ^ n := by rw [← heq]; have := pow_pos ha n; omega
    exact (Nat.pow_lt_pow_iff_left hn0).mp this
  have hc2 : 2 ≤ c := by omega
  -- `rad(aⁿbⁿcⁿ) ≤ c³`
  have hrad : radical (a ^ n * b ^ n * c ^ n) ≤ c ^ 3 := by
    rw [← mul_pow, ← mul_pow, radical_pow _ hn0]
    calc radical (a * b * c) ≤ a * b * c := radical_le_self (by positivity)
      _ ≤ c * c * c := by gcongr
      _ = c ^ 3 := by ring
  have hradR : (radical (a ^ n * b ^ n * c ^ n) : ℝ) ^ ((1 : ℝ) + 1) ≤ ((c : ℝ) ^ 3) ^ 2 := by
    rw [show (1 : ℝ) + 1 = (2 : ℕ) by norm_num, Real.rpow_natCast]
    gcongr
    exact_mod_cast hrad
  -- `cⁿ ≥ c⁶ · 2^(n-6) ≥ c⁶ · K`
  have hcR : (2 : ℝ) ≤ c := by exact_mod_cast hc2
  have hsplit : ((c : ℝ)) ^ n = (c : ℝ) ^ 6 * (c : ℝ) ^ (n - 6) := by
    rw [← pow_add]; congr 1; omega
  have hlow : (c : ℝ) ^ 6 * K ≤ (c : ℝ) ^ n := by
    rw [hsplit]
    gcongr
    exact hK.trans (pow_le_pow_left₀ (by norm_num) hcR _)
  have hup : ((c ^ n : ℕ) : ℝ) < K * ((c : ℝ) ^ 3) ^ 2 := by
    rcases le_or_gt K 0 with hK0 | hK0
    · have : K * (radical (a ^ n * b ^ n * c ^ n) : ℝ) ^ ((1 : ℝ) + 1) ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg hK0 (by positivity)
      have : (0 : ℝ) < ((c ^ n : ℕ) : ℝ) := by positivity
      linarith
    · calc ((c ^ n : ℕ) : ℝ) < K * (radical (a ^ n * b ^ n * c ^ n) : ℝ) ^ ((1 : ℝ) + 1) := hAB
        _ ≤ K * ((c : ℝ) ^ 3) ^ 2 := by gcongr
  push_cast at hup
  nlinarith [show ((c : ℝ) ^ 3) ^ 2 = (c : ℝ) ^ 6 by ring]

/-- **Effective form.** An *abc* constant `K` for `ε = 1` gives Fermat's Last
Theorem for every exponent `n ≥ 6` with `K ≤ 2^(n-6)`. -/
theorem flt_of_abcAt {K : ℝ} (h : ABCAt 1 K) {n : ℕ} (hn : 6 ≤ n) (hK : K ≤ 2 ^ (n - 6)) :
    FermatLastTheoremFor n := by
  intro a b c ha hb hc heq
  have hn0 : n ≠ 0 := by omega
  set g := Nat.gcd a b with hg
  have hg0 : 0 < g := Nat.gcd_pos_of_pos_left _ (Nat.pos_of_ne_zero ha)
  obtain ⟨a', ha'⟩ : g ∣ a := Nat.gcd_dvd_left a b
  obtain ⟨b', hb'⟩ : g ∣ b := Nat.gcd_dvd_right a b
  have hcop : a'.Coprime b' := by
    have := Nat.coprime_div_gcd_div_gcd (m := a) (n := b) hg0
    rwa [← hg, ha', hb', Nat.mul_div_cancel_left _ hg0, Nat.mul_div_cancel_left _ hg0] at this
  -- `g ∣ c`
  have hgc : g ∣ c := by
    have : g ^ n ∣ c ^ n := ⟨a' ^ n + b' ^ n, by rw [← heq, ha', hb']; ring⟩
    exact (Nat.pow_dvd_pow_iff hn0).mp this
  obtain ⟨c', hc'⟩ := hgc
  have heq' : a' ^ n + b' ^ n = c' ^ n := by
    have h2 : g ^ n * (a' ^ n + b' ^ n) = g ^ n * c' ^ n := by
      rw [ha', hb', hc'] at heq; rw [← mul_pow, ← heq]; ring
    exact Nat.eq_of_mul_eq_mul_left (by positivity) h2
  refine flt_coprime_of_abcAt h hn hK ?_ ?_ hcop heq'
  · rcases Nat.eq_zero_or_pos a' with h0 | h0
    · simp [h0] at ha'; exact absurd ha' ha
    · exact h0
  · rcases Nat.eq_zero_or_pos b' with h0 | h0
    · simp [h0] at hb'; exact absurd hb' hb
    · exact h0

/-- The constant form of *abc* implies FLT for all sufficiently large exponents. -/
theorem fltEventually_of_abcConst (h : ABCConst) : FLTEventually := by
  obtain ⟨K, hK⟩ := h 1 one_pos
  obtain ⟨m, hm⟩ := pow_unbounded_of_one_lt K (by norm_num : (1 : ℝ) < 2)
  refine Filter.eventually_atTop.mpr ⟨m + 6, fun n hn => flt_of_abcAt hK (by omega) ?_⟩
  exact hm.le.trans (pow_le_pow_right₀ (by norm_num) (by omega))

/-- **The *abc* conjecture implies Fermat's Last Theorem for all sufficiently
large exponents.** -/
theorem fltEventually_of_abc (h : ABC) : FLTEventually :=
  fltEventually_of_abcConst (abcConst_of_abc h)

end ABCChain
