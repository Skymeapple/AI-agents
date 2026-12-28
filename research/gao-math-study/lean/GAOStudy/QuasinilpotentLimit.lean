import GAOStudy.ISPBridge

/-!
# Norm limits of nilpotents that converge fast enough are quasinilpotent

This is the abstract half of an observation linking two labs' results (SYSTEM.md §6).

Anthropic's operator `T` on `ℓ²` (isp-hilbert-spaces, `paper.tex` §3) is a norm limit of
operators `T̂ₙ` with `T̂ₙ ^ dₙ = 0`, `‖T̂ₙ‖ < 1` and `‖T - T̂ₙ‖ ≤ 2 τₙ₊₁`, where
`dₙ = dim Kₙ`. The construction only asks `τₙ₊₁` to be *small enough*, chosen after
`(Kₙ, Tₙ)`. The theorems below show that if in addition
`2 ^ dₙ · 2 τₙ₊₁ ≤ (2 ^ (-n)) ^ dₙ`, then `T` is quasinilpotent in OpenAI's sense
(`‖T ^ n‖ ^ (1 / n) → 0`). Together with `GAOStudy.ISPBridge.fullClaim_of_quasinilpotent`, the
construction with that extra choice would then give OpenAI family 293's `FullClaim` on `ℓ²`.

A quasinilpotent counterexample on `ℓ²` is already claimed independently by Mathur and Gupta
(arXiv:2612.12033, December 2026), who adapt Anthropic's step lemma to `Lᵖ`. What this file adds
is the short route on `ℓ²` and the link to OpenAI's statement.

Proved here, in any normed ring with `‖1‖ = 1`:

* `norm_add_pow_sub_pow_le`: `‖(a + b)^d - a^d‖ ≤ (‖a‖ + ‖b‖)^d - ‖a‖^d`;
* `tendsto_norm_pow_root_zero`: if for every `η > 0` some power satisfies `‖T^d‖ ≤ η^d`,
  then `‖T^n‖^(1/n) → 0`;
* `tendsto_norm_pow_root_zero_of_nilpotent_approx`: the same conclusion when, for every
  `η > 0`, some `N` with `N^d = 0`, `‖N‖ ≤ 1` has `‖T - N‖ ≤ 1` and `2^d ‖T - N‖ ≤ η^d`.

Not proved here: that Anthropic's construction survives the extra choice of `τₙ₊₁`. The paper
places only upper bounds on `τₙ₊₁` (`τₙ₊₁ ≤ τₙ/2` and `24 Lₙ τₙ₊₁ ≤ 2^(-n-3) min μᵢ`), so a smaller
choice satisfies them. But its Lean development builds `T` differently (a strong limit of
`Tₙ Pₙ`; see its `DEVIATIONS.md`), so the claim has not been checked against that code.
-/

open Filter
open scoped Topology

namespace GAOStudy.Quasinilpotent

variable {A : Type*} [NormedRing A] [NormOneClass A]

/-- `‖(a + b)^d - a^d‖ ≤ (‖a‖ + ‖b‖)^d - ‖a‖^d` in any normed ring with `‖1‖ = 1`. -/
lemma norm_add_pow_sub_pow_le (a b : A) (d : ℕ) :
    ‖(a + b) ^ d - a ^ d‖ ≤ (‖a‖ + ‖b‖) ^ d - ‖a‖ ^ d := by
  induction d with
  | zero => simp
  | succ d ih =>
    have e : (a + b) ^ (d + 1) - a ^ (d + 1) = ((a + b) ^ d - a ^ d) * (a + b) + a ^ d * b := by
      rw [pow_succ, pow_succ]; noncomm_ring
    have hab : 0 ≤ ‖a‖ + ‖b‖ := by positivity
    have hle : ‖a‖ ^ d ≤ (‖a‖ + ‖b‖) ^ d :=
      pow_le_pow_left₀ (norm_nonneg a) (le_add_of_nonneg_right (norm_nonneg b)) d
    rw [e]
    calc ‖((a + b) ^ d - a ^ d) * (a + b) + a ^ d * b‖
        ≤ ‖(a + b) ^ d - a ^ d‖ * ‖a + b‖ + ‖a ^ d‖ * ‖b‖ :=
          (norm_add_le _ _).trans (add_le_add (norm_mul_le _ _) (norm_mul_le _ _))
      _ ≤ ((‖a‖ + ‖b‖) ^ d - ‖a‖ ^ d) * (‖a‖ + ‖b‖) + ‖a‖ ^ d * ‖b‖ := by
          apply add_le_add
          · exact mul_le_mul ih (norm_add_le a b) (norm_nonneg _) (by linarith)
          · exact mul_le_mul_of_nonneg_right (norm_pow_le a d) (norm_nonneg b)
      _ = (‖a‖ + ‖b‖) ^ (d + 1) - ‖a‖ ^ (d + 1) := by ring

/-- If arbitrarily small `η` admit a power with `‖T^d‖ ≤ η^d`, then `T` is quasinilpotent in
the form used by OpenAI's `FullClaim`. -/
theorem tendsto_norm_pow_root_zero (T : A)
    (h : ∀ η > 0, ∃ d : ℕ, 0 < d ∧ ‖T ^ d‖ ≤ η ^ d) :
    Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0) := by
  rw [tendsto_order]
  refine ⟨fun a ha => Eventually.of_forall fun n => lt_of_lt_of_le ha (by positivity), ?_⟩
  intro ε hε
  set η : ℝ := min (ε / 2) (1 / 2)
  have hη : 0 < η := lt_min (by linarith) (by norm_num)
  have hη1 : η < 1 := (min_le_right _ _).trans_lt (by norm_num)
  have hηε : 2 * η ≤ ε := by have := min_le_left (ε / 2) (1 / 2); linarith
  obtain ⟨d, hd, hTd⟩ := h η hη
  set C : ℝ := ∑ r ∈ Finset.range d, ‖T ^ r‖
  have hC : ∀ r < d, ‖T ^ r‖ ≤ C := fun r hr =>
    Finset.single_le_sum (f := fun r => ‖T ^ r‖) (fun _ _ => norm_nonneg _)
      (Finset.mem_range.2 hr)
  have hC1 : 1 ≤ C := by simpa using hC 0 hd
  set K : ℝ := C / η ^ d
  have hK0 : 0 < K := by positivity
  -- the bound `‖T^n‖ ≤ K η^n` for `n ≥ d`
  have hbound : ∀ n, d ≤ n → ‖T ^ n‖ ≤ K * η ^ n := by
    intro n hn
    have hdecomp : T ^ n = (T ^ d) ^ (n / d) * T ^ (n % d) := by
      rw [← pow_mul, ← pow_add, Nat.div_add_mod]
    have h1 : ‖T ^ n‖ ≤ (η ^ d) ^ (n / d) * C := by
      rw [hdecomp]
      calc ‖(T ^ d) ^ (n / d) * T ^ (n % d)‖ ≤ ‖(T ^ d) ^ (n / d)‖ * ‖T ^ (n % d)‖ := norm_mul_le _ _
        _ ≤ ‖T ^ d‖ ^ (n / d) * C :=
            mul_le_mul (norm_pow_le _ _) (hC _ (Nat.mod_lt _ hd)) (norm_nonneg _)
              (by positivity)
        _ ≤ (η ^ d) ^ (n / d) * C := by gcongr
    have h2 : (η ^ d) ^ (n / d) ≤ η ^ n / η ^ d := by
      rw [← pow_mul, le_div_iff₀ (by positivity), ← pow_add]
      apply pow_le_pow_of_le_one hη.le hη1.le
      have := Nat.div_add_mod n d
      have := Nat.mod_lt n hd
      nlinarith
    calc ‖T ^ n‖ ≤ (η ^ d) ^ (n / d) * C := h1
      _ ≤ η ^ n / η ^ d * C := mul_le_mul_of_nonneg_right h2 (by linarith)
      _ = K * η ^ n := by simp only [K]; ring
  -- `K^(1/n) → 1`
  have hKlim : Tendsto (fun n : ℕ => K ^ (1 / (n : ℝ))) atTop (𝓝 1) := by
    have h0 : Tendsto (fun n : ℕ => (1 : ℝ) / n) atTop (𝓝 0) := tendsto_one_div_atTop_nhds_zero_nat
    have hc : ContinuousAt (fun t : ℝ => K ^ t) 0 := Real.continuousAt_const_rpow hK0.ne'
    have := hc.tendsto.comp h0
    rwa [Real.rpow_zero] at this
  filter_upwards [(tendsto_order.1 hKlim).2 2 (by norm_num), eventually_ge_atTop (max d 1)] with
    n hn2 hnd
  have hn0 : n ≠ 0 := by have := le_max_right d 1; omega
  have hnd' : d ≤ n := (le_max_left d 1).trans hnd
  have hroot : (K * η ^ n) ^ (1 / (n : ℝ)) = K ^ (1 / (n : ℝ)) * η := by
    rw [Real.mul_rpow hK0.le (by positivity), one_div, Real.pow_rpow_inv_natCast hη.le hn0]
  calc ‖T ^ n‖ ^ (1 / (n : ℝ)) ≤ (K * η ^ n) ^ (1 / (n : ℝ)) :=
        Real.rpow_le_rpow (norm_nonneg _) (hbound n hnd') (by positivity)
    _ = K ^ (1 / (n : ℝ)) * η := hroot
    _ < 2 * η := mul_lt_mul_of_pos_right hn2 hη
    _ ≤ ε := hηε

/-- `(x + e)^d - x^d ≤ (2^d - 1) e` for `0 ≤ x ≤ 1`, `0 ≤ e ≤ 1`. -/
lemma add_pow_sub_pow_le {x e : ℝ} (hx0 : 0 ≤ x) (hx1 : x ≤ 1) (he0 : 0 ≤ e) (he1 : e ≤ 1)
    (d : ℕ) : (x + e) ^ d - x ^ d ≤ (2 ^ d - 1) * e := by
  induction d with
  | zero => simp
  | succ d ih =>
    have hxd : x ^ d ≤ 1 := pow_le_one₀ hx0 hx1
    have hmono : x ^ d ≤ (x + e) ^ d := pow_le_pow_left₀ hx0 (by linarith) d
    have e1 : (x + e) ^ (d + 1) - x ^ (d + 1) = ((x + e) ^ d - x ^ d) * (x + e) + x ^ d * e := by
      ring
    rw [e1, pow_succ]
    have : ((x + e) ^ d - x ^ d) * (x + e) ≤ ((2 ^ d - 1) * e) * 2 :=
      mul_le_mul ih (by linarith) (by linarith) (by nlinarith [pow_pos (two_pos (α := ℝ)) d])
    have : x ^ d * e ≤ e := by nlinarith
    nlinarith

/-- **Nilpotent approximation.** If for every `η > 0` some `N` with `N^d = 0` (`d ≥ 1`),
`‖N‖ ≤ 1` satisfies `‖T - N‖ ≤ 1` and `2^d ‖T - N‖ ≤ η^d`, then `T` is quasinilpotent. -/
theorem tendsto_norm_pow_root_zero_of_nilpotent_approx (T : A)
    (h : ∀ η > 0, ∃ N : A, ∃ d : ℕ, 0 < d ∧ N ^ d = 0 ∧ ‖N‖ ≤ 1 ∧ ‖T - N‖ ≤ 1 ∧
      2 ^ d * ‖T - N‖ ≤ η ^ d) :
    Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0) := by
  apply tendsto_norm_pow_root_zero T
  intro η hη
  obtain ⟨N, d, hd, hNd, hN1, hTN1, hTN⟩ := h η hη
  refine ⟨d, hd, ?_⟩
  have h1 := norm_add_pow_sub_pow_le N (T - N) d
  rw [hNd, sub_zero, add_sub_cancel] at h1
  have h2 := add_pow_sub_pow_le (norm_nonneg N) hN1 (norm_nonneg (T - N)) hTN1 d
  have h3 : (2 ^ d - 1) * ‖T - N‖ ≤ 2 ^ d * ‖T - N‖ := by nlinarith [norm_nonneg (T - N)]
  linarith

section L2

open GAOStudy.ISPBridge GAOStudy.ISPBridge.Statement GAOStudy.ISPBridge.Hyperinvariant

instance : Nontrivial L2 := ⟨⟨e 0, 0, fun h => by
  have := congrArg (fun v : L2 => (v : ℕ → ℂ) 0) h
  simp [e_apply_self] at this⟩⟩

/-- **Combined.** An operator on `ℓ²` with no nontrivial closed invariant subspace that admits
nilpotent approximations as in `tendsto_norm_pow_root_zero_of_nilpotent_approx` satisfies
OpenAI family 293's `FullClaim`. -/
theorem fullClaim_of_noInvariant_of_nilpotent_approx (T : L2 →L[ℂ] L2)
    (hT : ∀ M : Submodule ℂ L2, IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤)
    (h : ∀ η > 0, ∃ N : L2 →L[ℂ] L2, ∃ d : ℕ, 0 < d ∧ N ^ d = 0 ∧ ‖N‖ ≤ 1 ∧ ‖T - N‖ ≤ 1 ∧
      2 ^ d * ‖T - N‖ ≤ η ^ d) :
    FullClaim (H := L2) :=
  fullClaim_of_quasinilpotent ⟨T, hT, tendsto_norm_pow_root_zero_of_nilpotent_approx T h⟩

end L2

end GAOStudy.Quasinilpotent
