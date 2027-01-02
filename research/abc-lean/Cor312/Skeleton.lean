import Cor312.Statement

/-!
# Proofs about the real-number skeleton

Part 1 checks the arithmetic of Scholze–Stix (1.5) and (1.6).
Part 2 is Mochizuki's derivation: Corollary 3.12 with the `j²` weights gives the
height bound.
Part 3 is Scholze–Stix's objection: without the `j²` weights the inequality is
"empty" (no condition on `deg(q_E)`), and restoring them by blurring needs a
blur of order `ℓ²·|log(q)|`, which makes the inequality automatic.
Part 4 is the identification dichotomy: with positive scalings, reading the
Θ-degree `j²·deg(q)` and identifying consistently are incompatible, and
consistent identification produces the `w = 1` formula.
-/

namespace Cor312

open Finset

/-! ## Part 1: closed forms -/

theorem sum_Icc_id (n : ℕ) : ∑ j ∈ Icc 1 n, (j : ℝ) = n * (n + 1) / 2 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_Icc_succ_top (by omega), ih]; push_cast; ring

theorem sum_Icc_sq (n : ℕ) : ∑ j ∈ Icc 1 n, (j : ℝ) ^ 2 = n * (n + 1) * (2 * n + 1) / 6 := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_Icc_succ_top (by omega), ih]; push_cast; ring

theorem card_Icc_one (n : ℕ) : ∑ _j ∈ Icc 1 n, (1 : ℝ) = n := by simp

theorem ell_pos (ls : ℕ) : 0 < ell ls := by unfold ell; positivity

/-- Scholze–Stix (1.5): `−|log(Θ)| ≈ (ℓ⋆+1)/2 · (d(P) − deg(q_E)/6)`. -/
theorem logTheta_sq {ls : ℕ} (hls : 1 ≤ ls) (d D : ℝ) :
    logTheta sq ls d D = (ls + 1) / 2 * (d - D / 6) := by
  have hl : (0 : ℝ) < ls := by exact_mod_cast hls
  have he := ell_pos ls
  simp only [logTheta, sq, Finset.sum_sub_distrib, ← Finset.sum_mul, sum_Icc_id, sum_Icc_sq, qDeg]
  unfold ell at *
  field_simp

/-- Scholze–Stix (1.6): `−|log(Θ)| ≈ (ℓ⋆+1)/2 · d(P) − deg(q_E)/(2ℓ)`. -/
theorem logTheta_one {ls : ℕ} (hls : 1 ≤ ls) (d D : ℝ) :
    logTheta one ls d D = (ls + 1) / 2 * d - qDeg ls D := by
  have hl : (0 : ℝ) < ls := by exact_mod_cast hls
  simp only [logTheta, one, one_mul, Finset.sum_sub_distrib, ← Finset.sum_mul, sum_Icc_id,
    Finset.sum_const, Nat.card_Icc, nsmul_eq_mul]
  field_simp
  push_cast
  ring

/-! ## Part 2: Mochizuki's derivation -/

/-- **Corollary 3.12 with the `j²` weights is equivalent to the height bound.**
In particular it implies
`(1/6) deg(q_E) · (1 − 12/(ℓ(ℓ+1))) ≤ d(P) + 2C/(ℓ⋆+1)`. -/
theorem cor312_sq_iff_heightBound {ls : ℕ} (hls : 1 ≤ ls) (C d D : ℝ) :
    Ineq sq ls C d D ↔ HeightBound ls C d D := by
  have hl : (0 : ℝ) < ls := by exact_mod_cast hls
  have he := ell_pos ls
  unfold Ineq HeightBound
  rw [logTheta_sq hls, logQ, qDeg]
  unfold ell at *
  constructor <;> intro h
  · have key : D / 6 * (1 - 12 / ((2 * ls + 1) * (2 * ls + 1 + 1))) - (d + 2 * C / (ls + 1))
        = 2 / (ls + 1) * (-(D / (2 * (2 * ls + 1))) - ((ls + 1) / 2 * (d - D / 6) + C)) := by
      field_simp; ring
    have : 2 / ((ls : ℝ) + 1) * (-(D / (2 * (2 * ls + 1))) - ((ls + 1) / 2 * (d - D / 6) + C))
        ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by positivity) (by linarith)
    linarith
  · have key : -(D / (2 * (2 * ls + 1))) - ((ls + 1) / 2 * (d - D / 6) + C)
        = (ls + 1) / 2 * (D / 6 * (1 - 12 / ((2 * ls + 1) * (2 * ls + 1 + 1)))
            - (d + 2 * C / (ls + 1))) := by
      field_simp; ring
    have : ((ls : ℝ) + 1) / 2 * (D / 6 * (1 - 12 / ((2 * ls + 1) * (2 * ls + 1 + 1)))
        - (d + 2 * C / (ls + 1))) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by positivity) (by linarith)
    linarith

/-- The multiradial comparison implies Corollary 3.12 (`j²` version), hence the
height bound. All of the content sits in the hypothesis `logQ ∈ S`. -/
theorem heightBound_of_multiradial {ls : ℕ} (hls : 1 ≤ ls) {C d D : ℝ}
    (h : MultiradialComparison ls C d D) : HeightBound ls C d D := by
  obtain ⟨S, hq, hS⟩ := h
  exact (cor312_sq_iff_heightBound hls C d D).mp (hS _ hq)

/-! ## Part 3: Scholze–Stix's objection, numerically -/

/-- **Without the `j²` weights, Corollary 3.12 says nothing about `deg(q_E)`**:
it is equivalent to `0 ≤ (ℓ⋆+1)/2 · d(P) + C`, in which `D` does not occur
("an empty inequality", Scholze–Stix §2.2). -/
theorem cor312_one_iff {ls : ℕ} (hls : 1 ≤ ls) (C d D : ℝ) :
    Ineq one ls C d D ↔ 0 ≤ (ls + 1) / 2 * d + C := by
  unfold Ineq
  rw [logTheta_one hls, logQ]
  constructor <;> intro h <;> linarith

/-- Hence no bound on `deg(q_E)` follows from the `w = 1` inequality: whenever it
holds for one `D`, it holds for arbitrarily large `D`. -/
theorem no_heightBound_of_cor312_one {ls : ℕ} (hls : 1 ≤ ls) {C d : ℝ}
    (h : 0 ≤ (ls + 1) / 2 * d + C) (B : ℝ) : ∃ D, B < D ∧ Ineq one ls C d D :=
  ⟨B + 1, by linarith, (cor312_one_iff hls C d _).mpr h⟩

/-- The difference between (1.6) and (1.5): `|log(q)| · ((ℓ⋆+1)(2ℓ⋆+1)/6 − 1)`. -/
theorem logTheta_one_sub_sq {ls : ℕ} (hls : 1 ≤ ls) (d D : ℝ) :
    logTheta one ls d D - logTheta sq ls d D
      = qDeg ls D * ((ls + 1) * (2 * ls + 1) / 6 - 1) := by
  have hl : (0 : ℝ) < ls := by exact_mod_cast hls
  have he := ell_pos ls
  rw [logTheta_one hls, logTheta_sq hls, qDeg]
  unfold ell at *
  field_simp
  ring

/-- The gap is at least `(ℓ⋆)²/3 · |log(q)|` once `ℓ⋆ ≥ 2`: order `ℓ²` relative
to `|log(q)|` ("a factor of at least O(ℓ²)", Scholze–Stix §2.2). -/
theorem gap_ge {ls : ℕ} (hls : 2 ≤ ls) {D : ℝ} (hD : 0 ≤ D) :
    qDeg ls D * ((ls : ℝ) ^ 2 / 3) ≤ qDeg ls D * ((ls + 1) * (2 * ls + 1) / 6 - 1) := by
  have hq : 0 ≤ qDeg ls D := div_nonneg hD (by have := ell_pos ls; positivity)
  have hl : (2 : ℝ) ≤ ls := by exact_mod_cast hls
  apply mul_le_mul_of_nonneg_left _ hq
  nlinarith

/-- The `j²` inequality with error `C` is the `w = 1` inequality with error `C − gap`. -/
theorem cor312_sq_iff_one_shift {ls : ℕ} (hls : 1 ≤ ls) (C d D : ℝ) :
    Ineq sq ls C d D ↔
      Ineq one ls (C - qDeg ls D * ((ls + 1) * (2 * ls + 1) / 6 - 1)) d D := by
  unfold Ineq
  have := logTheta_one_sub_sq hls d D
  constructor <;> intro h <;> linarith

/-- **Blurring by the gap makes Corollary 3.12 automatic.** If the error allowed
is at least the gap, the `j²` inequality holds for every `D ≥ 0` (given
`d ≥ 0`): it is then satisfied by curves of arbitrarily large height and
yields no bound. -/
theorem cor312_sq_of_blur {ls : ℕ} (hls : 1 ≤ ls) {C d D : ℝ} (hd : 0 ≤ d)
    (hC : qDeg ls D * ((ls + 1) * (2 * ls + 1) / 6 - 1) ≤ C) : Ineq sq ls C d D := by
  rw [cor312_sq_iff_one_shift hls, cor312_one_iff hls]
  have : (0 : ℝ) ≤ (ls + 1) / 2 * d := by positivity
  linarith

/-! ## Part 4: identifications of copies of ℝ -/

/-- Isomorphisms of ordered one-dimensional ℝ-vector spaces `ℝ → ℝ` are positive
scalings: a strictly monotone ℝ-linear map is `x ↦ f 1 · x` with `f 1 > 0`. -/
theorem strictMono_linear_eq_posScaling (f : ℝ →ₗ[ℝ] ℝ) (hf : StrictMono f) :
    0 < f 1 ∧ ∀ x, f x = f 1 * x := by
  refine ⟨by simpa using hf zero_lt_one, fun x => ?_⟩
  rw [show x = x • (1 : ℝ) by simp, map_smul, smul_eq_mul]; ring

/-- **The `j²` rescaling is forced** (Scholze–Stix §2.1.8: "it was necessary to
change the isomorphism `ℝ ≅ ℝ_{⊙,Θ}` by the scalar `j²`"): if `ι j` reads the
Θ-degree, then `ι j` is `j²` times the `q`-side identification. -/
theorem scaling_forced {ι : ℕ → PosScaling} {ιq : PosScaling} {γ : ℝ} {ls : ℕ} (hγ : γ ≠ 0)
    (h : ReadsThetaDegree ι ιq γ ls) : ∀ j ∈ Icc 1 ls, (ι j).c = (j : ℝ) ^ 2 * ιq.c := by
  intro j hj
  have h1 := h j hj
  change (ι j).c * γ = (j : ℝ) ^ 2 * (ιq.c * γ) at h1
  exact mul_right_cancel₀ hγ (by rw [h1]; ring)

/-- **Scholze–Stix's incompatibility.** For `ℓ⋆ ≥ 2` and a nonzero pilot, no family
of identifications is both consistent and reads the Θ-degree. -/
theorem not_consistent_and_reads {ι : ℕ → PosScaling} {ιq : PosScaling} {γ : ℝ} {ls : ℕ}
    (hls : 2 ≤ ls) (hγ : γ ≠ 0) (hc : Consistent ι ιq ls) (hr : ReadsThetaDegree ι ιq γ ls) :
    False := by
  have h2 : (2 : ℕ) ∈ Icc 1 ls := Finset.mem_Icc.mpr ⟨by norm_num, hls⟩
  have hs := scaling_forced hγ hr 2 h2
  rw [hc 2 h2] at hs
  have := ιq.pos
  norm_num at hs
  linarith

/-- **Consistent identification yields formula (1.6).** If every Θ-side copy is
identified with the `q`-side copy, and `ιq γ = |log(q)|`, the `−|log(Θ)|` read off
is the `w = 1` formula, for which Corollary 3.12 is empty (`cor312_one_iff`). -/
theorem logThetaOf_consistent {ι : ℕ → PosScaling} {ιq : PosScaling} {γ : ℝ} {ls : ℕ} {d D : ℝ}
    (hc : Consistent ι ιq ls) (hq : ιq γ = qDeg ls D) :
    logThetaOf ι γ ls d = logTheta one ls d D := by
  unfold logThetaOf logTheta one
  congr 1
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [hc j hj, hq, one_mul]

/-- **Reading the Θ-degree yields formula (1.5)**, for which Corollary 3.12 gives
the height bound (`cor312_sq_iff_heightBound`); by `not_consistent_and_reads`
this requires inconsistent identifications. -/
theorem logThetaOf_reads {ι : ℕ → PosScaling} {ιq : PosScaling} {γ : ℝ} {ls : ℕ} {d D : ℝ}
    (hr : ReadsThetaDegree ι ιq γ ls) (hq : ιq γ = qDeg ls D) :
    logThetaOf ι γ ls d = logTheta sq ls d D := by
  unfold logThetaOf logTheta sq
  congr 1
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [hr j hj, hq]

/-- **Summary of the dichotomy** for `ℓ⋆ ≥ 2`, a nonzero pilot and `ιq γ = |log(q)|`:
* with consistent identifications, Corollary 3.12 as read off is equivalent to
  `0 ≤ (ℓ⋆+1)/2 · d(P) + C`, independent of `deg(q_E)`;
* with identifications that read the Θ-degree, it is equivalent to the height bound,
  and such identifications are not consistent. -/
theorem dichotomy {ι : ℕ → PosScaling} {ιq : PosScaling} {γ : ℝ} {ls : ℕ} {C d D : ℝ}
    (hls : 2 ≤ ls) (hγ : γ ≠ 0) (hq : ιq γ = qDeg ls D) :
    (Consistent ι ιq ls →
        (logQ ls D ≤ logThetaOf ι γ ls d + C ↔ 0 ≤ (ls + 1) / 2 * d + C)) ∧
    (ReadsThetaDegree ι ιq γ ls →
        (logQ ls D ≤ logThetaOf ι γ ls d + C ↔ HeightBound ls C d D) ∧
        ¬ Consistent ι ιq ls) := by
  have hls1 : 1 ≤ ls := by omega
  refine ⟨fun hc => ?_, fun hr => ⟨?_, fun hc => not_consistent_and_reads hls hγ hc hr⟩⟩
  · rw [logThetaOf_consistent hc hq]; exact cor312_one_iff hls1 C d D
  · rw [logThetaOf_reads hr hq]; exact cor312_sq_iff_heightBound hls1 C d D

end Cor312
