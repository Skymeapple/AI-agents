import ABCChain.Radical

/-!
# The two standard forms of *abc* are equivalent

* `abcConst_of_abc`: finitely many exceptions ⇒ a constant `K_ε`
  (take `K_ε` larger than every exceptional `c`).
* `abc_of_abcConst`: a constant for `ε/2` ⇒ finitely many exceptions for `ε`
  (an exception has `rad^(ε/2) < K`, so `rad` and then `c` are bounded).
-/

namespace ABCChain

/-- Shorthand for the hypotheses on a triple. -/
def Triple (a b c : ℕ) : Prop :=
  0 < a ∧ 0 < b ∧ 0 < c ∧ ({a, b, c} : Set ℕ).Pairwise Nat.Coprime ∧ a + b = c

theorem one_le_rad_rpow (n : ℕ) {e : ℝ} (he : 0 ≤ e) : (1 : ℝ) ≤ (radical n : ℝ) ^ e :=
  Real.one_le_rpow (by exact_mod_cast one_le_radical n) he

theorem abcConst_of_abc (h : ABC) : ABCConst := by
  intro ε hε
  obtain ⟨S, hS⟩ := (h ε hε).exists_finset_coe
  refine ⟨2 + ∑ t ∈ S, (t.2.2 : ℝ), ?_⟩
  intro a b c ha hb hc hcop habc
  have hr := one_le_rad_rpow (a * b * c) (e := 1 + ε) (by linarith)
  have hsum : (0 : ℝ) ≤ ∑ t ∈ S, (t.2.2 : ℝ) := Finset.sum_nonneg fun _ _ => by positivity
  by_cases hex : (radical (a * b * c) : ℝ) ^ (1 + ε) < c
  · have hmem : (a, b, c) ∈ S := by
      rw [← Finset.mem_coe, hS]
      simp only [Set.mem_ofPred_eq]
      exact ⟨ha, hb, hc, hcop, habc, hex⟩
    have hle := Finset.single_le_sum (s := S) (f := fun t : ℕ × ℕ × ℕ => (t.2.2 : ℝ))
        (fun t _ => Nat.cast_nonneg t.2.2) hmem
    simp only at hle
    nlinarith
  · push Not at hex
    nlinarith

theorem abc_of_abcConst (h : ABCConst) : ABC := by
  intro ε hε
  obtain ⟨K, hK⟩ := h (ε / 2) (by linarith)
  -- every exception has `c < M`
  set M : ℝ := K * (K ^ (2 / ε)) ^ (1 + ε / 2) with hM
  apply (Set.finite_Iic (⌈M⌉₊, ⌈M⌉₊, ⌈M⌉₊)).subset
  rintro ⟨a, b, c⟩ ⟨ha, hb, hc, hcop, habc, hex⟩
  have hcK := hK a b c ha hb hc hcop habc
  set r : ℝ := (radical (a * b * c) : ℝ) with hr
  have hr1 : (1 : ℝ) ≤ r := by rw [hr]; exact_mod_cast one_le_radical (a * b * c)
  have hr0 : (0 : ℝ) < r := by linarith
  have hsplit : r ^ (1 + ε) = r ^ (1 + ε / 2) * r ^ (ε / 2) := by
    rw [← Real.rpow_add hr0]; ring_nf
  have hpos : 0 < r ^ (1 + ε / 2) := Real.rpow_pos_of_pos hr0 _
  -- an exception has `r^(ε/2) < K`
  have hsmall : r ^ (ε / 2) < K := by
    by_contra hge
    push Not at hge
    have : K * r ^ (1 + ε / 2) ≤ r ^ (1 + ε) := by
      rw [hsplit, mul_comm K]; exact mul_le_mul_of_nonneg_left hge hpos.le
    linarith
  have hK1 : 1 < K := lt_of_le_of_lt (Real.one_le_rpow hr1 (by linarith)) hsmall
  have hK0 : 0 < K := by linarith
  -- hence `r < K^(2/ε)`
  have hrK : r < K ^ (2 / ε) := by
    have h1 : r = (r ^ (ε / 2)) ^ (2 / ε) := by
      rw [← Real.rpow_mul hr0.le]; field_simp; simp
    rw [h1]
    exact Real.rpow_lt_rpow (Real.rpow_nonneg hr0.le _) hsmall (by positivity)
  have hcM : (c : ℝ) < M := by
    calc (c : ℝ) < K * r ^ (1 + ε / 2) := hcK
      _ ≤ K * (K ^ (2 / ε)) ^ (1 + ε / 2) := by
        gcongr
  have hcN : c ≤ ⌈M⌉₊ := by
    have := Nat.le_ceil M
    exact_mod_cast (show (c : ℝ) ≤ ⌈M⌉₊ by linarith)
  refine Prod.mk_le_mk.mpr ⟨by omega, Prod.mk_le_mk.mpr ⟨by omega, hcN⟩⟩

/-- The finite-exceptions and constant forms of *abc* are equivalent. -/
theorem abc_iff_abcConst : ABC ↔ ABCConst := ⟨abcConst_of_abc, abc_of_abcConst⟩

end ABCChain
