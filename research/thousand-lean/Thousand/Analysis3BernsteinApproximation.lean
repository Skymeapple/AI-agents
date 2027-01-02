import Undergrad.FourierFejer
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.Analysis.Calculus.IteratedDeriv.Lemmas
import Mathlib.Analysis.SpecificLimits.Normed

/-! # Bernstein's theorem in approximation theory

Bernstein's inequality (with the constant `2`, which is enough) from Fejér means, and dyadic decomposition. -/

open Filter Topology Set Undergrad.Fourier
open scoped ContDiff

namespace Thousand.BernsteinApproximation

/-! ## Trigonometric polynomials and Bernstein's inequality -/

/-- The exponential `x ↦ e^{i k x}`. -/
noncomputable def e (k : ℤ) (x : ℝ) : ℂ := Complex.exp (Complex.I * k * x)

/-- `P` is a trigonometric polynomial of degree at most `n`: `P x = ∑_{|k| ≤ n} c_k e^{i k x}`. -/
def IsTrigPoly (n : ℕ) (P : ℝ → ℂ) : Prop := ∃ c : ℤ → ℂ, ∀ x, P x = ∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * e k x

instance : Fact ((0 : ℝ) < 2 * Real.pi) := ⟨Real.two_pi_pos⟩

lemma fourier_coe (k : ℤ) (x : ℝ) : AddCircle.fourier k (x : AddCircle (2 * Real.pi)) = e k x := by
  rw [AddCircle.fourier_coe_apply, e]; congr 1
  have : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  push_cast; field_simp

lemma partialSum_fourier (j : ℤ) (k : ℕ) :
    partialSum (AddCircle.fourier j : C(AddCircle (2 * Real.pi), ℂ)) k =
      if |j| ≤ k then (AddCircle.fourier j : C(AddCircle (2 * Real.pi), ℂ)) else 0 := by
  simp only [partialSum, Undergrad.Fourier.fourierCoeff_fourier, ite_smul, one_smul, zero_smul, Finset.sum_ite_eq, Finset.mem_Icc, abs_le]

/-- The Fejér mean as a linear map. -/
noncomputable def fejer (n : ℕ) : C(AddCircle (2 * Real.pi), ℂ) →ₗ[ℂ] C(AddCircle (2 * Real.pi), ℂ) where
  toFun f := fejerMean f n
  map_add' f g := by
    simp only [fejerMean, partialSum_add, Finset.sum_add_distrib, smul_add]
  map_smul' c f := by
    simp only [fejerMean, partialSum_smul, ← Finset.smul_sum, RingHom.id_apply]
    rw [smul_comm]

lemma fejer_fourier (n : ℕ) (j : ℤ) (hj : |j| ≤ 2 * n) : fejer n (AddCircle.fourier j) =
    ((max (n - |j| : ℤ) 0 : ℤ) / n : ℂ) • (AddCircle.fourier j : C(AddCircle (2 * Real.pi), ℂ)) := by
  change fejerMean _ n = _
  simp only [fejerMean, partialSum_fourier]
  rw [Finset.sum_ite, Finset.sum_const_zero, add_zero, Finset.sum_const]
  have h1 : ((Finset.range n).filter fun k : ℕ => |j| ≤ k).card = (n - |j|).toNat := by
    have : (Finset.range n).filter (fun k : ℕ => |j| ≤ k) = Finset.Ico (|j|).toNat n := by
      ext k; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_Ico]
      have := abs_nonneg j
      omega
    rw [this, Nat.card_Ico]; have := abs_nonneg j; omega
  rw [h1]
  have h2 : (((n - |j|).toNat : ℕ) : ℤ) = max (n - |j|) 0 := Int.toNat_eq_max _
  ext x
  rw [← h2, ← Nat.cast_smul_eq_nsmul ℂ]
  simp only [ContinuousMap.smul_apply, smul_eq_mul]
  rw [Complex.real_smul]; push_cast; ring

/-- **Bernstein's inequality**, with constant `2`. -/
lemma bernstein_inequality {n : ℕ} (hn : 0 < n) (c : ℤ → ℂ) {B : ℝ} (hB0 : 0 ≤ B)
    (hB : ∀ x, ‖∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * e k x‖ ≤ B) (x : ℝ) :
    ‖∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * (Complex.I * k) * e k x‖ ≤ 2 * n * B := by
  let Φ : ℤ → C(AddCircle (2 * Real.pi), ℂ) := fun j => AddCircle.fourier j
  let g : ℤ → C(AddCircle (2 * Real.pi), ℂ) := fun s => ∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k • Φ (k - s)
  have hunit : ∀ (j : ℤ) (y : ℝ), ‖e j y‖ = 1 := fun j y => by
    rw [e, show Complex.I * j * y = ((j * y : ℝ) : ℂ) * Complex.I by push_cast; ring, Complex.norm_exp_ofReal_mul_I]
  have hadd : ∀ (i j : ℤ) (y : ℝ), e (i + j) y = e i y * e j y := fun i j y => by
    rw [e, e, e, ← Complex.exp_add]; congr 1; push_cast; ring
  have hg : ∀ s, ‖g s‖ ≤ B := fun s => by
    refine (ContinuousMap.norm_le _ hB0).2 fun y => ?_
    obtain ⟨y, rfl⟩ := QuotientAddGroup.mk_surjective y
    have h1 : g s (y : AddCircle (2 * Real.pi)) = e (-s) y * ∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * e k y := by
      simp only [g, Φ, ContinuousMap.sum_apply, ContinuousMap.smul_apply, smul_eq_mul, fourier_coe, Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ => ?_
      rw [sub_eq_add_neg, hadd]; ring
    change ‖g s (y : AddCircle (2 * Real.pi))‖ ≤ B
    rw [h1, norm_mul, hunit, one_mul]; exact hB y
  have hF : ∀ s : ℤ, |s| ≤ n → ‖e s x * fejer n (g s) (x : AddCircle (2 * Real.pi))‖ ≤ B := fun s _ => by
    rw [norm_mul, hunit, one_mul]
    exact ((fejer n (g s)).norm_coe_le_norm _).trans ((norm_fejerMean_le _ _).trans (hg s))
  have hval : ∀ s : ℤ, |s| ≤ n → e s x * fejer n (g s) (x : AddCircle (2 * Real.pi)) =
      ∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * ((max (n - |k - s| : ℤ) 0 : ℤ) / n : ℂ) * e k x := fun s hs => by
    simp only [g, map_sum, map_smul, ContinuousMap.sum_apply, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k hk => ?_
    rw [fejer_fourier n (k - s) (by
      have := Finset.mem_Icc.1 hk; rw [abs_le] at *; omega)]
    simp only [ContinuousMap.smul_apply, smul_eq_mul, fourier_coe]
    have : e k x = e s x * e (k - s) x := by rw [← hadd]; congr 1; ring
    rw [this]; ring
  have hn' : (n : ℂ) ≠ 0 := by exact_mod_cast hn.ne'
  have key : ∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * (Complex.I * k) * e k x =
      (Complex.I * n) * (e n x * fejer n (g n) (x : AddCircle (2 * Real.pi)) -
        e (-n) x * fejer n (g (-n)) (x : AddCircle (2 * Real.pi))) := by
    rw [hval n (by simp), hval (-n) (by simp), ← Finset.sum_sub_distrib, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k hk => ?_
    have hk := Finset.mem_Icc.1 hk
    have h1 : (max (n - |k - n| : ℤ) 0 : ℤ) - (max (n - |k - -n| : ℤ) 0 : ℤ) = k := by
      rcases le_total 0 k with h | h
      · rw [abs_of_nonpos (by omega), abs_of_nonneg (by omega)]; omega
      · rw [abs_of_nonpos (by omega), abs_of_nonneg (by omega)]; omega
    have h2 : (((max (n - |k - n| : ℤ) 0 : ℤ) : ℂ) - ((max (n - |k - -n| : ℤ) 0 : ℤ) : ℂ)) = k := by exact_mod_cast h1
    calc c k * (Complex.I * k) * e k x = Complex.I * c k * e k x * k := by ring
      _ = Complex.I * c k * e k x * (((max (n - |k - n| : ℤ) 0 : ℤ) : ℂ) - ((max (n - |k - -n| : ℤ) 0 : ℤ) : ℂ)) := by rw [h2]
      _ = _ := by field_simp
  rw [key, norm_mul, norm_mul, Complex.norm_I, one_mul, Complex.norm_natCast]
  have h3 := norm_sub_le (e n x * fejer n (g n) (x : AddCircle (2 * Real.pi)))
    (e (-n) x * fejer n (g (-n)) (x : AddCircle (2 * Real.pi)))
  have h4 := hF n (by simp)
  have h5 := hF (-n) (by simp)
  calc (n : ℝ) * _ ≤ n * (2 * B) := mul_le_mul_of_nonneg_left (by linarith) (Nat.cast_nonneg n)
    _ = _ := by ring

lemma hasDerivAt_e (k : ℤ) (x : ℝ) : HasDerivAt (e k) (Complex.I * k * e k x) x := by
  have h1 : HasDerivAt (fun x : ℝ => Complex.I * k * (x : ℂ)) (Complex.I * k) x := by
    simpa using (Complex.ofRealCLM.hasDerivAt (x := x)).const_mul (Complex.I * k)
  exact h1.cexp.congr_deriv (mul_comm _ _)

lemma contDiff_e (k : ℤ) : ContDiff ℝ ∞ (e k) := by
  unfold e
  exact (contDiff_const.mul Complex.ofRealCLM.contDiff).cexp

namespace IsTrigPoly

variable {n : ℕ} {P Q : ℝ → ℂ}

lemma contDiff (hP : IsTrigPoly n P) : ContDiff ℝ ∞ P := by
  obtain ⟨c, hc⟩ := hP
  rw [funext hc]
  exact ContDiff.sum fun k _ => contDiff_const.mul (contDiff_e k)

lemma mono {m : ℕ} (hP : IsTrigPoly n P) (hnm : n ≤ m) : IsTrigPoly m P := by
  obtain ⟨c, hc⟩ := hP
  refine ⟨fun k => if k ∈ Finset.Icc (-(n : ℤ)) n then c k else 0, fun x => ?_⟩
  rw [hc]
  have hs : Finset.Icc (-(n : ℤ)) n ⊆ Finset.Icc (-(m : ℤ)) m := Finset.Icc_subset_Icc (by omega) (by omega)
  rw [← Finset.sum_subset hs fun k _ hk => by simp only [if_neg hk, zero_mul]]
  exact Finset.sum_congr rfl fun k hk => by simp only [if_pos hk]

lemma sub (hP : IsTrigPoly n P) (hQ : IsTrigPoly n Q) : IsTrigPoly n fun x => P x - Q x := by
  obtain ⟨c, hc⟩ := hP
  obtain ⟨d, hd⟩ := hQ
  exact ⟨fun k => c k - d k, fun x => by simp only [hc, hd]; rw [← Finset.sum_sub_distrib]; exact Finset.sum_congr rfl fun k _ => by ring⟩

lemma deriv (hn : 0 < n) (hP : IsTrigPoly n P) {B : ℝ} (hB : ∀ x, ‖P x‖ ≤ B) :
    IsTrigPoly n (_root_.deriv P) ∧ ∀ x, ‖_root_.deriv P x‖ ≤ 2 * n * B := by
  obtain ⟨c, hc⟩ := hP
  have h1 : ∀ x, _root_.deriv P x = ∑ k ∈ Finset.Icc (-(n : ℤ)) n, c k * (Complex.I * k) * e k x := fun x => by
    rw [funext hc]
    refine (HasDerivAt.fun_sum fun k _ => (hasDerivAt_e k x).const_mul (c k)).deriv.trans ?_
    exact Finset.sum_congr rfl fun k _ => by ring
  refine ⟨⟨_, h1⟩, fun x => ?_⟩
  rw [h1]
  exact bernstein_inequality hn c ((norm_nonneg _).trans (hB 0)) (fun x => by rw [← hc]; exact hB x) x

lemma iteratedDeriv (hn : 0 < n) (hP : IsTrigPoly n P) {B : ℝ} (hB : ∀ x, ‖P x‖ ≤ B) (m : ℕ) :
    IsTrigPoly n (_root_.iteratedDeriv m P) ∧ ∀ x, ‖_root_.iteratedDeriv m P x‖ ≤ (2 * n) ^ m * B := by
  induction m with
  | zero => simpa using ⟨hP, hB⟩
  | succ m ih =>
    rw [iteratedDeriv_succ]
    have := ih.1.deriv hn ih.2
    exact ⟨this.1, fun x => (this.2 x).trans_eq (by ring)⟩

end IsTrigPoly

/-! ## Hölder continuity of a dyadic series -/

lemma holder_series {α : ℝ} (hα0 : 0 < α) (hα1 : α < 1) {g : ℕ → ℝ → ℂ} {A : ℝ} (hA : 0 ≤ A)
    (h1 : ∀ j x, ‖g j x‖ ≤ A * ((2 : ℝ) ^ (-α)) ^ j)
    (h2 : ∀ j x y, ‖g j x - g j y‖ ≤ A * (2 * (2 : ℝ) ^ (-α)) ^ j * |x - y|) :
    ∃ K, ∀ x y, ‖(∑' j, g j x) - ∑' j, g j y‖ ≤ K * |x - y| ^ α := by
  set q : ℝ := (2 : ℝ) ^ (-α) with hq
  have hq0 : 0 < q := by positivity
  have hq1 : q < 1 := Real.rpow_lt_one_of_one_lt_of_neg one_lt_two (by linarith)
  have hp1 : 1 < 2 * q := by
    have h3 : (2 : ℝ) ^ (-1 : ℝ) < q := Real.rpow_lt_rpow_of_exponent_lt one_lt_two (by linarith)
    rw [Real.rpow_neg_one] at h3; linarith
  have hsum : ∀ x, Summable fun j => g j x := fun x =>
    Summable.of_norm_bounded ((summable_geometric_of_lt_one hq0.le hq1).mul_left A) fun j => h1 j x
  have hq1' : 0 < 1 - q := by linarith
  have hp1' : 0 < 2 * q - 1 := by linarith
  have hd : ∀ j x y, ‖g j x - g j y‖ ≤ 2 * A * q ^ j := fun j x y => (norm_sub_le _ _).trans (by linarith [h1 j x, h1 j y])
  have htail : ∀ (N : ℕ) x y, ‖∑' j, (g (j + N) x - g (j + N) y)‖ ≤ 2 * A / (1 - q) * q ^ N := fun N x y => by
    have h3 : HasSum (fun j : ℕ => 2 * A * q ^ N * q ^ j) (2 * A * q ^ N * (1 - q)⁻¹) :=
      (hasSum_geometric_of_lt_one hq0.le hq1).mul_left _
    refine (tsum_of_norm_bounded h3 fun j => (hd _ x y).trans_eq (by rw [pow_add]; ring)).trans_eq ?_
    field_simp
  refine ⟨2 * A / (2 * q - 1) + 2 * A / (1 - q), fun x y => ?_⟩
  rw [← (hsum x).tsum_sub (hsum y)]
  have hK1 : 0 ≤ 2 * A / (2 * q - 1) := by positivity
  have hK2 : 0 ≤ 2 * A / (1 - q) := by positivity
  rcases eq_or_ne x y with rfl | hxy
  · simp only [sub_self, tsum_zero, norm_zero]; positivity
  set δ := |x - y| with hδ
  have hδ0 : 0 < δ := abs_pos.2 (sub_ne_zero.2 hxy)
  rcases le_or_gt 1 δ with h | h
  · have h3 := htail 0 x y
    simp only [add_zero, pow_zero, mul_one] at h3
    have h4 : 1 ≤ δ ^ α := Real.one_le_rpow h hα0.le
    calc _ ≤ 2 * A / (1 - q) := h3
      _ ≤ (2 * A / (2 * q - 1) + 2 * A / (1 - q)) * 1 := by linarith
      _ ≤ _ := mul_le_mul_of_nonneg_left h4 (by positivity)
  · obtain ⟨J, hJ1, hJ2⟩ := exists_nat_pow_near_of_lt_one hδ0 h.le (show (0 : ℝ) < 1 / 2 by norm_num) (by norm_num)
    have hqJ : q ^ (J + 1) ≤ δ ^ α := by
      have h3 : q ^ (J + 1) = ((1 / 2 : ℝ) ^ (J + 1)) ^ α := by
        rw [hq, ← Real.rpow_natCast, ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num), ← Real.rpow_mul (by norm_num),
          one_div, Real.inv_rpow (by norm_num), ← Real.rpow_neg (by norm_num)]
        congr 1; ring
      rw [h3]; exact Real.rpow_le_rpow (by positivity) hJ1.le hα0.le
    rw [← ((hsum x).sub (hsum y)).sum_add_tsum_nat_add (J + 1)]
    refine (norm_add_le _ _).trans ?_
    have h5 : ‖∑ j ∈ Finset.range (J + 1), (g j x - g j y)‖ ≤ 2 * A / (2 * q - 1) * q ^ (J + 1) := by
      refine (norm_sum_le _ _).trans ((Finset.sum_le_sum fun j _ => h2 j x y).trans ?_)
      rw [← Finset.sum_mul, ← Finset.mul_sum, geom_sum_eq hp1.ne']
      have h6 : δ * (2 * q) ^ (J + 1) ≤ 2 * q ^ (J + 1) := by
        have h7 : (1 / 2 : ℝ) ^ J * 2 ^ (J + 1) = 2 := by rw [pow_succ, ← mul_assoc, ← mul_pow]; norm_num
        calc δ * (2 * q) ^ (J + 1) ≤ (1 / 2) ^ J * (2 * q) ^ (J + 1) := mul_le_mul_of_nonneg_right hJ2 (by positivity)
          _ = (1 / 2 : ℝ) ^ J * 2 ^ (J + 1) * q ^ (J + 1) := by rw [mul_pow]; ring
          _ = _ := by rw [h7]
      calc A * (((2 * q) ^ (J + 1) - 1) / (2 * q - 1)) * δ = A / (2 * q - 1) * (δ * (2 * q) ^ (J + 1) - δ) := by ring
        _ ≤ A / (2 * q - 1) * (2 * q ^ (J + 1)) := mul_le_mul_of_nonneg_left (by linarith) (by positivity)
        _ = _ := by ring
    calc _ ≤ 2 * A / (2 * q - 1) * q ^ (J + 1) + 2 * A / (1 - q) * q ^ (J + 1) := add_le_add h5 (htail (J + 1) x y)
      _ = (2 * A / (2 * q - 1) + 2 * A / (1 - q)) * q ^ (J + 1) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left hqJ (by positivity)

/-- Q4894565, **Bernstein's theorem** (approximation theory, the converse of Jackson's theorem): let `f : ℝ → ℂ`, let `r ≥ 0`
be an integer and `0 < α < 1`. If for all `n ≥ n₀` there is a trigonometric polynomial `P n` of degree at most `n` with
`|f - P n| ≤ C / n ^ (r + α)` everywhere, then `f = P n₀ + φ`, where `φ` is `r` times continuously differentiable and its
`r`-th derivative is bounded and Hölder continuous with exponent `α`. -/
theorem bernstein {f : ℝ → ℂ} {r : ℕ} {α : ℝ} (hα0 : 0 < α) (hα1 : α < 1) {C : ℝ} {n₀ : ℕ} (hn₀ : 0 < n₀) {P : ℕ → ℝ → ℂ}
    (hP : ∀ n ≥ n₀, IsTrigPoly n (P n)) (h : ∀ n ≥ n₀, ∀ x, ‖f x - P n x‖ ≤ C / (n : ℝ) ^ (r + α)) :
    ∃ φ : ℝ → ℂ, (∀ x, f x = P n₀ x + φ x) ∧ ContDiff ℝ r φ ∧ (∃ M, ∀ x, ‖iteratedDeriv r φ x‖ ≤ M) ∧
      ∃ K, ∀ x y, ‖iteratedDeriv r φ x - iteratedDeriv r φ y‖ ≤ K * |x - y| ^ α := by
  set q : ℝ := (2 : ℝ) ^ (-α) with hq
  have hq0 : 0 < q := by positivity
  have hq1 : q < 1 := Real.rpow_lt_one_of_one_lt_of_neg one_lt_two (by linarith)
  have hn1 : (1 : ℝ) ≤ n₀ := by exact_mod_cast hn₀
  have hC : 0 ≤ C := by
    have := (norm_nonneg _).trans (h n₀ le_rfl 0)
    by_contra hneg
    exact absurd this (not_le.2 (div_neg_of_neg_of_pos (not_le.1 hneg) (by positivity)))
  let N : ℕ → ℕ := fun j => n₀ * 2 ^ j
  have hN : ∀ j, n₀ ≤ N j := fun j => Nat.le_mul_of_pos_right _ (by positivity)
  have hNN : ∀ j, N j ≤ N (j + 1) := fun j => Nat.mul_le_mul_left _ (Nat.pow_le_pow_right two_pos (Nat.le_succ j))
  have hE : ∀ j x, ‖f x - P (N j) x‖ ≤ C * (((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j) := fun j x => by
    refine (h _ (hN j) x).trans ?_
    rw [div_eq_mul_inv]
    refine mul_le_mul_of_nonneg_left ?_ hC
    have h1 : (2 : ℝ) ^ j ≤ (N j : ℝ) := by
      change _ ≤ ((n₀ * 2 ^ j : ℕ) : ℝ); push_cast; exact le_mul_of_one_le_left (by positivity) hn1
    have h2 : ((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j = (((2 : ℝ) ^ j) ^ (r + α))⁻¹ := by
      rw [Real.rpow_add (by positivity), Real.rpow_natCast, mul_inv, inv_pow]
      congr 1
      rw [hq, ← Real.rpow_neg (by positivity), ← Real.rpow_natCast, ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num),
        ← Real.rpow_mul (by norm_num)]
      congr 1; ring
    rw [h2]
    exact inv_anti₀ (by positivity) (Real.rpow_le_rpow (by positivity) h1 (by positivity))
  let Q : ℕ → ℝ → ℂ := fun j x => P (N (j + 1)) x - P (N j) x
  have hQt : ∀ j, IsTrigPoly (N (j + 1)) (Q j) := fun j => (hP _ (hN _)).sub ((hP _ (hN _)).mono (hNN j))
  have hQb : ∀ j x, ‖Q j x‖ ≤ 2 * C * (((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j) := fun j x => by
    have h1 := hE j x
    have h2 := hE (j + 1) x
    have h3 : C * (((2 : ℝ) ^ (j + 1))⁻¹ ^ r * q ^ (j + 1)) ≤ C * (((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j) := by
      refine mul_le_mul_of_nonneg_left (mul_le_mul ?_ (pow_le_pow_of_le_one hq0.le hq1.le (Nat.le_succ j)) (by positivity)
        (by positivity)) hC
      exact pow_le_pow_left₀ (by positivity) (inv_anti₀ (by positivity) (pow_le_pow_right₀ one_le_two (Nat.le_succ j))) _
    have h4 : Q j x = (f x - P (N j) x) - (f x - P (N (j + 1)) x) := by change P _ x - P _ x = _; ring
    rw [h4]; exact (norm_sub_le _ _).trans (by linarith)
  let A : ℕ → ℝ := fun m => (4 * n₀ : ℝ) ^ m * (2 * C)
  have hA : ∀ m, 0 ≤ A m := fun m => by positivity
  have hNr : ∀ j, (2 * (N (j + 1) : ℕ) : ℝ) = 4 * n₀ * 2 ^ j := fun j => by
    change 2 * ((n₀ * 2 ^ (j + 1) : ℕ) : ℝ) = _; push_cast; ring
  have hQd : ∀ m j x, ‖iteratedDeriv m (Q j) x‖ ≤ A m * (2 ^ j) ^ m * (((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j) := fun m j x => by
    refine (((hQt j).iteratedDeriv (hn₀.trans_le (hN _)) (hQb j) m).2 x).trans_eq ?_
    rw [hNr, mul_pow]; ring
  have hQd' : ∀ m ≤ r, ∀ j x, ‖iteratedDeriv m (Q j) x‖ ≤ A m * q ^ j := fun m hm j x => by
    refine (hQd m j x).trans ?_
    have h1 : ((2 : ℝ) ^ j) ^ m * ((2 : ℝ) ^ j)⁻¹ ^ r ≤ 1 := by
      rw [inv_pow, ← div_eq_mul_inv]
      exact div_le_one_of_le₀ (pow_le_pow_right₀ (one_le_pow₀ one_le_two) hm) (by positivity)
    calc A m * (2 ^ j) ^ m * (((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j) = (((2 : ℝ) ^ j) ^ m * ((2 : ℝ) ^ j)⁻¹ ^ r) * (A m * q ^ j) := by ring
      _ ≤ 1 * (A m * q ^ j) := mul_le_mul_of_nonneg_right h1 (mul_nonneg (hA m) (by positivity))
      _ = _ := one_mul _
  have hgeo : ∀ m, Summable fun j : ℕ => A m * q ^ j := fun m => (summable_geometric_of_lt_one hq0.le hq1).mul_left _
  have hsm : ∀ j, ContDiff ℝ ((r : ℕ∞) : ℕ∞ω) (Q j) := fun j => (hQt j).contDiff.of_le (by exact_mod_cast le_top)
  have hbF : ∀ (m j : ℕ) (x : ℝ), (m : ℕ∞) ≤ (r : ℕ∞) → ‖iteratedFDeriv ℝ m (Q j) x‖ ≤ A m * q ^ j := fun m j x hm => by
    rw [norm_iteratedFDeriv_eq_norm_iteratedDeriv]; exact hQd' m (by exact_mod_cast hm) j x
  have hcd : ContDiff ℝ ((r : ℕ∞) : ℕ∞ω) fun x => ∑' j, Q j x := contDiff_tsum hsm (fun m _ => hgeo m) hbF
  have hdr : ∀ x, iteratedDeriv r (fun x => ∑' j, Q j x) x = ∑' j, iteratedDeriv r (Q j) x := fun x => by
    rw [iteratedDeriv_eq_iteratedFDeriv, iteratedFDeriv_tsum_apply hsm (fun m _ => hgeo m) hbF le_rfl]
    have hs : Summable fun j => iteratedFDeriv ℝ r (Q j) x := Summable.of_norm_bounded (hgeo r) fun j => hbF r j x le_rfl
    exact ContinuousMultilinearMap.tsum_eval hs _
  refine ⟨fun x => ∑' j, Q j x, fun x => ?_, hcd, ⟨∑' j, A r * q ^ j, fun x => ?_⟩, ?_⟩
  · have hs : Summable fun j => Q j x := Summable.of_norm_bounded (hgeo 0) fun j => by simpa using hQd' 0 (Nat.zero_le r) j x
    have h1 := hs.hasSum.tendsto_sum_nat
    have h2 : ∀ J, ∑ j ∈ Finset.range J, Q j x = P (N J) x - P n₀ x := fun J => by
      rw [Finset.sum_range_sub (fun j => P (N j) x)]; simp [N]
    simp only [h2] at h1
    have h3 : Tendsto (fun J => P (N J) x) atTop (𝓝 (f x)) := by
      rw [tendsto_iff_norm_sub_tendsto_zero]
      have h4 : Tendsto (fun j => C * q ^ j) atTop (𝓝 0) := by
        simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hq0.le hq1).const_mul C
      refine squeeze_zero (fun _ => norm_nonneg _) (fun j => ?_) h4
      rw [norm_sub_rev]
      refine (hE j x).trans (mul_le_mul_of_nonneg_left ?_ hC)
      exact mul_le_of_le_one_left (by positivity) (pow_le_one₀ (by positivity) (inv_le_one_of_one_le₀ (one_le_pow₀ one_le_two)))
    have h5 := tendsto_nhds_unique h1 (h3.sub_const _)
    change f x = P n₀ x + ∑' j, Q j x
    rw [h5]; ring
  · rw [hdr]
    exact tsum_of_norm_bounded (hgeo r).hasSum fun j => hQd' r le_rfl j x
  · simp only [hdr]
    have hA' : ∀ j, 0 ≤ q ^ j := fun j => by positivity
    refine holder_series hα0 hα1 (A := max (A r) (A (r + 1))) ((hA r).trans (le_max_left _ _)) (fun j x =>
      (hQd' r le_rfl j x).trans (mul_le_mul_of_nonneg_right (le_max_left _ _) (hA' j))) fun j x y => ?_
    have h1 : ∀ z, ‖deriv (iteratedDeriv r (Q j)) z‖ ≤ max (A r) (A (r + 1)) * (2 * q) ^ j := fun z => by
      rw [← iteratedDeriv_succ]
      refine (hQd (r + 1) j z).trans ?_
      have h2 : ((2 : ℝ) ^ j) ^ r * ((2 : ℝ) ^ j)⁻¹ ^ r = 1 := by rw [← mul_pow, mul_inv_cancel₀ (by positivity), one_pow]
      calc A (r + 1) * (2 ^ j) ^ (r + 1) * (((2 : ℝ) ^ j)⁻¹ ^ r * q ^ j) =
            A (r + 1) * (((2 : ℝ) ^ j) ^ r * ((2 : ℝ) ^ j)⁻¹ ^ r) * (2 * q) ^ j := by rw [mul_pow, pow_succ]; ring
        _ = A (r + 1) * (2 * q) ^ j := by rw [h2, mul_one]
        _ ≤ _ := mul_le_mul_of_nonneg_right (le_max_right _ _) (by positivity)
    have h3 := Convex.norm_image_sub_le_of_norm_deriv_le (f := iteratedDeriv r (Q j)) (s := univ) (x := y) (y := x)
      (fun z _ => (((hQt j).iteratedDeriv (hn₀.trans_le (hN _)) (hQb j) r).1.contDiff.differentiable (by simp)).differentiableAt)
      (fun z _ => h1 z) convex_univ (mem_univ _) (mem_univ _)
    rwa [Real.norm_eq_abs] at h3

end Thousand.BernsteinApproximation
