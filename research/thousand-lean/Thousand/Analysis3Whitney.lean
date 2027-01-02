import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
import Mathlib.Analysis.Calculus.ContDiff.Bounds
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.SmoothTransition
import Mathlib.MeasureTheory.Covering.Vitali

/-! # The Whitney extension theorem -/

open Set Filter Topology Metric
open scoped ContDiff

namespace Thousand.Whitney

/-! ## A partition of unity adapted to a closed set -/

section Partition

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- A smooth function that equals the reciprocal on `[1, ∞)`. -/
noncomputable def recip (s : ℝ) : ℝ := Real.smoothTransition (2 * s - 1) * s⁻¹

lemma recip_contDiff : ContDiff ℝ ∞ recip := by
  rw [contDiff_iff_contDiffAt]
  intro s
  by_cases hs : s = 0
  · subst hs
    refine contDiffAt_const (c := (0 : ℝ)) |>.congr_of_eventuallyEq ?_
    filter_upwards [gt_mem_nhds (show (0 : ℝ) < 1 / 2 by norm_num)] with y hy
    rw [recip, Real.smoothTransition.zero_of_nonpos (by linarith), zero_mul]
  · exact (Real.smoothTransition.contDiffAt.comp s (by fun_prop)).mul (contDiffAt_inv ℝ hs)

lemma recip_eq {s : ℝ} (hs : 1 ≤ s) : recip s = s⁻¹ := by
  rw [recip, Real.smoothTransition.one_of_one_le (by linarith), one_mul]

/-- A bounded number of separated points fits into the unit ball. -/
lemma exists_card_bound (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E] {δ : ℝ} (hδ : 0 < δ) :
    ∃ N : ℕ, ∀ s : Set E, (∀ z ∈ s, ‖z‖ ≤ 1) → (∀ z ∈ s, ∀ w ∈ s, z ≠ w → δ < dist z w) → s.Finite ∧ s.ncard ≤ N := by
  have : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨t, -, htf, htc⟩ := (isCompact_closedBall (0 : E) 1).finite_cover_balls (half_pos hδ)
  refine ⟨t.ncard, fun s hs hsep => ?_⟩
  have h1 : ∀ z ∈ s, ∃ w ∈ t, dist z w < δ / 2 := fun z hz => by
    simpa using htc (mem_closedBall_zero_iff.2 (hs z hz))
  choose! g hg hgd using h1
  have hinj : InjOn g s := fun z hz w hw h => by
    by_contra hne
    have h2 := hsep z hz w hw hne
    have h3 := hgd z hz
    have h4 := hgd w hw
    rw [← h] at h4
    linarith [dist_triangle_right z w (g z)]
  have hfin : s.Finite := Set.Finite.of_finite_image (htf.subset (image_subset_iff.2 hg)) hinj
  exact ⟨hfin, ncard_le_ncard_of_injOn g hg hinj htf⟩

/-- The distance to `A`, cut off at `1`. -/
noncomputable def gap (A : Set E) (x : E) : ℝ := min 1 (infDist x A)

lemma gap_le (A : Set E) (x y : E) : gap A x ≤ gap A y + dist x y := by
  have h1 := infDist_le_infDist_add_dist (s := A) (x := x) (y := y)
  unfold gap
  rcases le_total 1 (infDist y A) with h | h
  · rw [min_eq_left h]; linarith [min_le_left 1 (infDist x A), dist_nonneg (x := x) (y := y)]
  · rw [min_eq_right h]; linarith [min_le_right 1 (infDist x A)]

lemma gap_pos {A : Set E} (hA : IsClosed A) (hne : A.Nonempty) {x : E} (hx : x ∉ A) : 0 < gap A x :=
  lt_min one_pos ((hA.notMem_iff_infDist_pos hne).1 hx)

/-- Derivatives of the scaled bump functions. -/
lemma exists_bump (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E] (m : ℕ) :
    ∃ (ψ : E → ℝ) (M : ℝ), ContDiff ℝ ∞ ψ ∧ 1 ≤ M ∧ (∀ z, 0 ≤ ψ z ∧ ψ z ≤ 1) ∧ (∀ z, ‖z‖ ≤ 1 → ψ z = 1) ∧ (∀ z, 2 ≤ ‖z‖ → ψ z = 0) ∧
      ∀ (c : ℝ) (b x : E), ∀ k ≤ m, ‖iteratedFDeriv ℝ k (fun y => ψ (c • (y - b))) x‖ ≤ |c| ^ k * M := by
  let ψ : ContDiffBump (0 : E) := ⟨1, 2, one_pos, one_lt_two⟩
  have hs : ContDiff ℝ ∞ ψ := ψ.contDiff
  have hb : ∀ k : ℕ, ∃ C, ∀ z, ‖iteratedFDeriv ℝ k ψ z‖ ≤ C := fun k =>
    (hs.continuous_iteratedFDeriv (by exact_mod_cast le_top)).bounded_above_of_compact_support (ψ.hasCompactSupport.iteratedFDeriv k)
  choose C hC using hb
  have hC0 : ∀ k, 0 ≤ C k := fun k => (norm_nonneg _).trans (hC k 0)
  refine ⟨ψ, 1 + ∑ k ∈ Finset.range (m + 1), C k, hs, by linarith [Finset.sum_nonneg fun k (_ : k ∈ Finset.range (m + 1)) => hC0 k],
    fun z => ⟨ψ.nonneg, ψ.le_one⟩, fun z hz => ψ.one_of_mem_closedBall (mem_closedBall_zero_iff.2 hz),
    fun z hz => ψ.zero_of_le_dist (by rw [dist_zero_right]; exact hz), fun c b x k hk => ?_⟩
  have h1 : iteratedFDeriv ℝ k (fun y => ψ (c • (y - b))) x = iteratedFDeriv ℝ k (fun z => ψ (c • z)) (x - b) :=
    iteratedFDeriv_comp_sub (f := fun z => ψ (c • z)) k b x
  rw [h1, iteratedFDeriv_comp_const_smul c (hs.of_le (by exact_mod_cast le_top)), norm_smul, norm_pow, Real.norm_eq_abs]
  refine mul_le_mul_of_nonneg_left ((hC k _).trans ?_) (by positivity)
  linarith [Finset.single_le_sum (fun k _ => hC0 k) (Finset.mem_range.2 (Nat.lt_succ_of_le hk))]

/-- The derivatives of `recip` are bounded on compact intervals. -/
lemma exists_recip_bound (N m : ℕ) : ∃ R : ℝ, 0 ≤ R ∧ ∀ k ≤ m, ∀ s ∈ Icc (1 : ℝ) N, ‖iteratedFDeriv ℝ k recip s‖ ≤ R := by
  have hb : ∀ k : ℕ, ∃ C, ∀ s ∈ Icc (1 : ℝ) N, ‖iteratedFDeriv ℝ k recip s‖ ≤ C := fun k =>
    isCompact_Icc.exists_bound_of_continuousOn (recip_contDiff.continuous_iteratedFDeriv (by exact_mod_cast le_top)).continuousOn
  choose C hC using hb
  refine ⟨∑ k ∈ Finset.range (m + 1), |C k|, Finset.sum_nonneg fun _ _ => abs_nonneg _, fun k hk s hs => ?_⟩
  exact (hC k s hs).trans ((le_abs_self _).trans
    (Finset.single_le_sum (fun k _ => abs_nonneg (C k)) (Finset.mem_range.2 (Nat.lt_succ_of_le hk))))

/-- Derivatives of a quotient `φ / S` in terms of those of `φ` and `S`. -/
lemma quotient_bound {m N : ℕ} {M R g : ℝ} (hM : 1 ≤ M) (hR0 : 0 ≤ R) (hg : 0 < g)
    (hR : ∀ k ≤ m, ∀ s ∈ Icc (1 : ℝ) N, ‖iteratedFDeriv ℝ k recip s‖ ≤ R) {φ S : E → ℝ} (hφ : ContDiff ℝ ∞ φ) (hS : ContDiff ℝ ∞ S) {x : E}
    (hSx : S x ∈ Icc (1 : ℝ) N) (h1 : ∀ k ≤ m, ‖iteratedFDeriv ℝ k φ x‖ ≤ (11 / g) ^ k * M)
    (h2 : ∀ k ≤ m, ‖iteratedFDeriv ℝ k S x‖ ≤ N * ((11 / g) ^ k * M)) {k : ℕ} (hk : k ≤ m) :
    ‖iteratedFDeriv ℝ k (fun y => φ y * recip (S y)) x‖ ≤ 2 ^ m * (M * (m.factorial * R)) * (11 * ((N + 1) * M)) ^ m / g ^ k := by
  set Q : ℝ := (N + 1) * M with hQ
  have hN0 : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  have hQ1 : 1 ≤ Q := by rw [hQ]; nlinarith
  have hq : 0 < 11 / g := by positivity
  have hcomp : ∀ l ≤ m, ‖iteratedFDeriv ℝ l (recip ∘ S) x‖ ≤ m.factorial * R * (Q * (11 / g)) ^ l := fun l hl => by
    refine (norm_iteratedFDeriv_comp_le recip_contDiff hS (by exact_mod_cast le_top) x (C := R) (D := Q * (11 / g))
      (fun i hi => hR i (hi.trans hl) _ hSx) fun i hi1 hi => ?_).trans ?_
    · refine (h2 i (hi.trans hl)).trans ?_
      rw [mul_pow]
      calc (N : ℝ) * ((11 / g) ^ i * M) = (N * M) * (11 / g) ^ i := by ring
        _ ≤ Q ^ i * (11 / g) ^ i := by
            gcongr
            calc N * M ≤ Q := by rw [hQ]; nlinarith
              _ = Q ^ 1 := (pow_one Q).symm
              _ ≤ Q ^ i := pow_le_pow_right₀ hQ1 hi1
    · gcongr
  refine (norm_iteratedFDeriv_mul_le hφ (recip_contDiff.comp hS) x (n := k) (by exact_mod_cast le_top)).trans ?_
  have hterm : ∀ i ∈ Finset.range (k + 1), (k.choose i : ℝ) * ‖iteratedFDeriv ℝ i φ x‖ * ‖iteratedFDeriv ℝ (k - i) (recip ∘ S) x‖ ≤
      k.choose i * (M * (m.factorial * R) * (Q * (11 / g)) ^ k) := fun i hi => by
    have hi : i ≤ k := Nat.lt_succ_iff.1 (Finset.mem_range.1 hi)
    rw [mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _)
    calc ‖iteratedFDeriv ℝ i φ x‖ * ‖iteratedFDeriv ℝ (k - i) (recip ∘ S) x‖
        ≤ ((11 / g) ^ i * M) * (m.factorial * R * (Q * (11 / g)) ^ (k - i)) := by
          refine mul_le_mul (h1 i (hi.trans hk)) (hcomp _ ((Nat.sub_le _ _).trans hk)) (norm_nonneg _) (by positivity)
      _ ≤ ((Q * (11 / g)) ^ i * M) * (m.factorial * R * (Q * (11 / g)) ^ (k - i)) := by
          gcongr; exact le_mul_of_one_le_left hq.le hQ1
      _ = M * (m.factorial * R) * ((Q * (11 / g)) ^ i * (Q * (11 / g)) ^ (k - i)) := by ring
      _ = _ := by rw [← pow_add, Nat.add_sub_cancel' hi]
  refine (Finset.sum_le_sum hterm).trans ?_
  rw [← Finset.sum_mul]
  have h3 : ∑ i ∈ Finset.range (k + 1), (k.choose i : ℝ) = 2 ^ k := by exact_mod_cast Nat.sum_range_choose k
  rw [h3, show Q * (11 / g) = (11 * Q) / g by ring, div_pow]
  have h4 : (2 : ℝ) ^ k ≤ 2 ^ m := pow_le_pow_right₀ (by norm_num) hk
  have h5 : (11 * Q) ^ k ≤ (11 * Q) ^ m := pow_le_pow_right₀ (by linarith) hk
  calc (2 : ℝ) ^ k * (M * (m.factorial * R) * ((11 * Q) ^ k / g ^ k)) ≤ 2 ^ m * (M * (m.factorial * R) * ((11 * Q) ^ m / g ^ k)) := by gcongr
    _ = _ := by ring

set_option maxHeartbeats 1000000 in
/-- Whitney's partition of unity on the complement of `A`, indexed by the centres of the functions: near each `x ∉ A` only
boundedly many functions are not zero, their centres are close to `x` and their derivatives of order `k` are at most a constant
times `gap A x ^ (-k)`. -/
lemma exists_partition {A : Set E} (hA : IsClosed A) (hne : A.Nonempty) (m : ℕ) :
    ∃ (Φ : E → E → ℝ) (N : ℕ) (C : ℝ), 0 ≤ C ∧ ∀ x ∉ A, ∃ J : Finset E, J.card ≤ N ∧
      (∀ i ∈ J, dist x i ≤ infDist x A) ∧ ∃ χ : E → E → ℝ, (∀ i, ContDiff ℝ ∞ (χ i)) ∧
        (∀ᶠ y in 𝓝 x, ∀ i ∈ J, Φ i y = χ i y) ∧ (∀ᶠ y in 𝓝 x, ∀ i ∉ J, Φ i y = 0) ∧ (∀ᶠ y in 𝓝 x, ∑ i ∈ J, χ i y = 1) ∧
        ∀ i ∈ J, ∀ k ≤ m, ‖iteratedFDeriv ℝ k (χ i) x‖ ≤ C / gap A x ^ k := by
  classical
  obtain ⟨u, huA, hdisj, hcov⟩ := Vitali.exists_disjoint_subfamily_covering_enlargement_closedBall Aᶜ (fun x : E => x) (fun x => gap A x / 40) 1
    (fun x _ => by have := min_le_left 1 (infDist x A); change min 1 (infDist x A) / 40 ≤ 1; linarith) 5 (by norm_num)
  obtain ⟨ψ, M, hψ, hM, hψ01, hψ1, hψ2, hψb⟩ := exists_bump E m
  obtain ⟨N, hN⟩ := exists_card_bound E (show (0 : ℝ) < 1 / 60 by norm_num)
  obtain ⟨R, hR0, hR⟩ := exists_recip_bound N m
  let φ : E → E → ℝ := fun i y => if i ∈ u then ψ ((8 / gap A i) • (y - i)) else 0
  let S : E → ℝ := fun y => ∑ᶠ i, φ i y
  have hφ : ∀ i, ContDiff ℝ ∞ (φ i) := fun i => by
    by_cases hi : i ∈ u
    · simp only [φ, if_pos hi]; exact hψ.comp (by fun_prop)
    · simp only [φ, if_neg hi]; exact contDiff_const
  have hφ01 : ∀ i y, 0 ≤ φ i y ∧ φ i y ≤ 1 := fun i y => by
    simp only [φ]; split_ifs
    exacts [hψ01 _, ⟨le_rfl, zero_le_one⟩]
  have hgu : ∀ i ∈ u, 0 < gap A i := fun i hi => gap_pos hA hne (huA hi)
  refine ⟨fun i y => φ i y * recip (S y), N, 2 ^ m * (M * (m.factorial * R)) * (11 * ((N + 1) * M)) ^ m, by positivity, fun x hx => ?_⟩
  have hg := gap_pos hA hne hx
  set g := gap A x with hgdef
  let T : Set E := {i | i ∈ u ∧ dist x i ≤ gap A i / 3}
  have hTg : ∀ i ∈ T, g ≤ 4 / 3 * gap A i ∧ dist x i ≤ g / 2 := fun i hi => by
    have h1 := gap_le A x i
    have h2 := gap_le A i x
    rw [dist_comm] at h2
    have h3 := hi.2
    constructor <;> linarith
  -- the number of these indices
  have hT : T.Finite ∧ T.ncard ≤ N := by
    let f : E → E := fun i => (1 / g) • (i - x)
    have hf : ∀ i j, dist (f i) (f j) = 1 / g * dist i j := fun i j => by
      rw [dist_smul₀, dist_sub_right, Real.norm_eq_abs, abs_of_pos (by positivity)]
    have hinj : Function.Injective f := fun i j hij => by
      have h1 := hf i j
      rw [hij, dist_self] at h1
      exact dist_eq_zero.1 ((mul_eq_zero.1 h1.symm).resolve_left (by positivity))
    have h1 := hN (f '' T) (by
      rintro _ ⟨i, hi, rfl⟩
      have h2 := (hTg i hi).2
      simp only [f]
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (by positivity), ← dist_eq_norm, dist_comm, one_div, inv_mul_le_iff₀ hg]
      linarith) (by
      rintro _ ⟨i, hi, rfl⟩ _ ⟨j, hj, rfl⟩ hij
      have hij' : i ≠ j := fun h => hij (by rw [h])
      rw [hf]
      have h3 : gap A i / 40 < dist i j := by
        by_contra hcon
        have hd : Disjoint (closedBall i (gap A i / 40)) (closedBall j (gap A j / 40)) := hdisj hi.1 hj.1 hij'
        refine Set.disjoint_left.1 hd (show j ∈ closedBall i (gap A i / 40) by rw [mem_closedBall, dist_comm]; exact not_lt.1 hcon)
          (mem_closedBall_self (by have := hgu j hj.1; positivity))
      have h4 := (hTg i hi).1
      rw [one_div g, lt_inv_mul_iff₀ hg]
      linarith)
    exact ⟨h1.1.of_finite_image hinj.injOn, by rw [← ncard_image_of_injective T hinj]; exact h1.2⟩
  let J := hT.1.toFinset
  have hJ : ∀ i, i ∈ J ↔ i ∈ T := fun i => hT.1.mem_toFinset
  have hJc : J.card ≤ N := by rw [← ncard_eq_toFinset_card T hT.1]; exact hT.2
  let SJ : E → ℝ := fun y => ∑ i ∈ J, φ i y
  have hSJ : ContDiff ℝ ∞ SJ := ContDiff.sum fun i _ => hφ i
  -- near `x` the other functions are zero
  have hoff : ∀ᶠ y in 𝓝 x, ∀ i ∉ J, φ i y = 0 := by
    filter_upwards [ball_mem_nhds x (show 0 < g / 100 by positivity)] with y hy i hi
    by_cases hiu : i ∈ u
    · simp only [φ, if_pos hiu]
      refine hψ2 _ (not_lt.1 fun hcon => hi ((hJ i).2 ⟨hiu, ?_⟩))
      have hgi := hgu i hiu
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (by positivity), ← dist_eq_norm, div_mul_eq_mul_div, div_lt_iff₀ hgi] at hcon
      have h1 := gap_le A x i
      have h2 := dist_triangle_left x i y
      have h3 : dist y x < g / 100 := hy
      linarith
    · simp only [φ, if_neg hiu]
  have hSS : ∀ᶠ y in 𝓝 x, S y = SJ y := by
    filter_upwards [hoff] with y hy
    refine finsum_eq_sum_of_support_subset _ fun i hi => ?_
    by_contra h
    exact hi (hy i h)
  have hS1 : ∀ᶠ y in 𝓝 x, 1 ≤ SJ y := by
    filter_upwards [hoff, hA.isOpen_compl.mem_nhds hx] with y hy hyA
    obtain ⟨b, hb, hyb⟩ := hcov y hyA
    have h1 : φ b y = 1 := by
      simp only [φ, if_pos hb]
      refine hψ1 _ ?_
      have h2 : dist y b ≤ 5 * (gap A b / 40) := hyb (mem_closedBall_self (by have := gap_pos hA hne hyA; positivity))
      have hgb := hgu b hb
      rw [norm_smul, Real.norm_eq_abs, abs_of_pos (by positivity), ← dist_eq_norm, div_mul_eq_mul_div, div_le_iff₀ hgb]
      linarith
    have hbJ : b ∈ J := by
      by_contra h
      rw [hy b h] at h1; exact zero_ne_one h1
    rw [← h1]
    exact Finset.single_le_sum (fun i _ => (hφ01 i y).1) hbJ
  have hSx : SJ x ∈ Icc (1 : ℝ) N := by
    refine ⟨hS1.self_of_nhds, (Finset.sum_le_card_nsmul J _ 1 fun i _ => (hφ01 i x).2).trans ?_⟩
    rw [nsmul_one]; exact_mod_cast hJc
  have hb : ∀ i ∈ J, ∀ k ≤ m, ‖iteratedFDeriv ℝ k (φ i) x‖ ≤ (11 / g) ^ k * M := fun i hi k hk => by
    have hi := (hJ i).1 hi
    have hgi := hgu i hi.1
    have h1 : φ i = fun y => ψ ((8 / gap A i) • (y - i)) := by ext y; simp only [φ, if_pos hi.1]
    rw [h1]
    refine (hψb _ i x k hk).trans ?_
    rw [abs_of_pos (by positivity)]
    gcongr ?_ ^ k * M
    rw [div_le_div_iff₀ hgi hg]
    linarith [(hTg i hi).1]
  refine ⟨J, hJc, fun i hi => ((hTg i ((hJ i).1 hi)).2.trans (half_le_self hg.le)).trans (min_le_right 1 _), fun i y => φ i y * recip (SJ y),
    fun i => (hφ i).mul (recip_contDiff.comp hSJ), ?_, ?_, ?_, fun i hi k hk => ?_⟩
  · filter_upwards [hSS] with y hy i _
    rw [hy]
  · filter_upwards [hoff] with y hy i hi
    rw [hy i hi, zero_mul]
  · filter_upwards [hS1] with y hy
    rw [← Finset.sum_mul, recip_eq hy]
    exact mul_inv_cancel₀ (by linarith)
  · refine quotient_bound hM hR0 hg hR (hφ i) hSJ hSx (hb i hi) (fun l hl => ?_) hk
    have h1 : iteratedFDeriv ℝ l SJ x = ∑ i ∈ J, iteratedFDeriv ℝ l (φ i) x :=
      iteratedFDeriv_fun_sum_apply fun i _ => ((hφ i).of_le (by exact_mod_cast le_top)).contDiffAt
    rw [h1]
    refine (norm_sum_le _ _).trans ((Finset.sum_le_card_nsmul J _ _ fun i hi => hb i hi l hl).trans ?_)
    rw [nsmul_eq_mul]
    gcongr

end Partition

/-! ## The extension of a family of Taylor polynomials -/

section Extension

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- Derivatives of a polynomial of degree at most `m` near a point, in terms of the derivatives at the point. -/
lemma poly_bound {m : ℕ} {P : E → V} (hP : ContDiff ℝ ∞ P) (hP0 : ∀ x, iteratedFDeriv ℝ (m + 1) P x = 0) {a : E} {ε s : ℝ}
    (hε : 0 ≤ ε) (hs : 0 ≤ s) (ha : ∀ k ≤ m, ‖iteratedFDeriv ℝ k P a‖ ≤ ε * s ^ (m - k)) {x : E} (hx : dist x a ≤ s) {k : ℕ} (hk : k ≤ m) :
    ‖iteratedFDeriv ℝ k P x‖ ≤ 2 ^ m * ε * s ^ (m - k) := by
  have hd : ∀ k, Differentiable ℝ (iteratedFDeriv ℝ k P) := fun k =>
    hP.differentiable_iteratedFDeriv (by exact_mod_cast ENat.coe_lt_top k)
  have hball : ∀ k : ℕ, ∀ B : ℝ, (∀ z ∈ closedBall a s, ‖iteratedFDeriv ℝ (k + 1) P z‖ ≤ B) → ∀ z ∈ closedBall a s,
      ‖iteratedFDeriv ℝ k P z‖ ≤ ‖iteratedFDeriv ℝ k P a‖ + B * s := fun k B hB z hz => by
    have h1 := (convex_closedBall a s).norm_image_sub_le_of_norm_fderiv_le (𝕜 := ℝ) (f := iteratedFDeriv ℝ k P) (C := B)
      (fun w _ => hd k w) (fun w hw => by rw [norm_fderiv_iteratedFDeriv]; exact hB w hw) (mem_closedBall_self hs) hz
    have h2 := norm_le_norm_add_norm_sub' (iteratedFDeriv ℝ k P z) (iteratedFDeriv ℝ k P a)
    have hB0 : 0 ≤ B := (norm_nonneg _).trans (hB a (mem_closedBall_self hs))
    have h3 : B * ‖z - a‖ ≤ B * s := by
      gcongr; rw [← dist_eq_norm]; exact hz
    linarith
  have key : ∀ j ≤ m, ∀ z ∈ closedBall a s, ‖iteratedFDeriv ℝ (m - j) P z‖ ≤ 2 ^ j * ε * s ^ j := fun j => by
    induction j with
    | zero =>
      intro _ z hz
      have h1 := hball m 0 (fun w _ => by rw [hP0, norm_zero]) z hz
      have h2 := ha m le_rfl
      simp only [Nat.sub_self, pow_zero, mul_one, one_mul, Nat.sub_zero, zero_mul, add_zero] at h1 h2 ⊢
      exact h1.trans h2
    | succ j ih =>
      intro hj z hz
      have h1 := hball (m - (j + 1)) (2 ^ j * ε * s ^ j) (fun w hw => by
        rw [show m - (j + 1) + 1 = m - j by omega]; exact ih (by omega) w hw) z hz
      have h2 := ha (m - (j + 1)) (Nat.sub_le _ _)
      rw [show m - (m - (j + 1)) = j + 1 by omega] at h2
      refine h1.trans ((add_le_add_left h2 _).trans ?_)
      have h3 : (1 : ℝ) ≤ 2 ^ j := one_le_pow₀ (by norm_num)
      have h4 : 0 ≤ ε * s ^ (j + 1) := by positivity
      calc ε * s ^ (j + 1) + 2 ^ j * ε * s ^ j * s = (1 + 2 ^ j) * (ε * s ^ (j + 1)) := by ring
        _ ≤ (2 ^ j + 2 ^ j) * (ε * s ^ (j + 1)) := by gcongr
        _ = _ := by ring
  have h1 := key (m - k) (Nat.sub_le _ _) x hx
  rw [show m - (m - k) = k by omega] at h1
  refine h1.trans ?_
  gcongr
  · norm_num
  · exact Nat.sub_le _ _

/-- Whitney's compatibility condition for the Taylor polynomials `T a`, `a ∈ A`. -/
def Compatible (A : Set E) (m : ℕ) (T : E → E → V) : Prop := ∀ b ∈ A, ∀ ε > 0, ∃ δ > 0, ∀ x ∈ A, ∀ y ∈ A, dist x b < δ → dist y b < δ →
  ∀ k ≤ m, ‖iteratedFDeriv ℝ k (fun z => T x z - T y z) x‖ ≤ ε * dist x y ^ (m - k)

/-- `H` is, off `A`, close to the Taylor polynomials at the points of `A`. -/
def Close (A : Set E) (m : ℕ) (T : E → E → V) (H : E → V) : Prop := ∀ b ∈ A, ∀ ε > 0, ∃ δ > 0, ∀ x ∉ A, dist x b < δ →
  ∀ k ≤ m, ‖iteratedFDeriv ℝ k (fun z => H z - T b z) x‖ ≤ ε * dist x b ^ (m - k)

set_option maxHeartbeats 1000000 in
/-- Gluing a function that is close to the Taylor polynomials to the values on `A`. -/
lemma glue {A : Set E} (hA : IsClosed A) {m : ℕ} {T : E → E → V} (hT : ∀ a, ContDiff ℝ ∞ (T a)) (hW : Compatible A m T) {H : E → V}
    (hH : ∀ x ∉ A, ContDiffAt ℝ m H x) (hc : Close A m T H) : ∃ F : E → V, ContDiff ℝ m F ∧ (∀ x ∉ A, F x = H x) ∧
      ∀ a ∈ A, ∀ k ≤ m, iteratedFDeriv ℝ k F a = iteratedFDeriv ℝ k (T a) a := by
  classical
  let F : E → V := fun x => if x ∈ A then T x x else H x
  let p : E → FormalMultilinearSeries ℝ E V := fun x k => if x ∈ A then iteratedFDeriv ℝ k (T x) x else iteratedFDeriv ℝ k H x
  have hTk : ∀ a (k : ℕ) x, ContDiffAt ℝ k (T a) x := fun a k x => ((hT a).of_le (by exact_mod_cast le_top)).contDiffAt
  have hpA : ∀ x ∈ A, ∀ k, p x k = iteratedFDeriv ℝ k (T x) x := fun x hx k => if_pos hx
  have hpN : ∀ x ∉ A, ∀ k, p x k = iteratedFDeriv ℝ k H x := fun x hx k => if_neg hx
  have hclose : ∀ b ∈ A, ∀ ε > 0, ∃ δ > 0, ∀ x, dist x b < δ → ∀ k ≤ m, ‖p x k - iteratedFDeriv ℝ k (T b) x‖ ≤ ε * dist x b ^ (m - k) :=
    fun b hb ε hε => by
    obtain ⟨δ, hδ, h1⟩ := hW b hb ε hε
    obtain ⟨δ', hδ', h2⟩ := hc b hb ε hε
    refine ⟨min δ δ', lt_min hδ hδ', fun x hx k hk => ?_⟩
    by_cases hxA : x ∈ A
    · rw [hpA x hxA, ← fun_iteratedFDeriv_sub_apply (hTk x k x) (hTk b k x)]
      exact h1 x hxA b hb (hx.trans_le (min_le_left _ _)) (by rw [dist_self]; exact hδ) k hk
    · rw [hpN x hxA, ← fun_iteratedFDeriv_sub_apply ((hH x hxA).of_le (by exact_mod_cast hk)) (hTk b k x)]
      exact h2 x hxA (hx.trans_le (min_le_right _ _)) k hk
  have hev : ∀ x ∉ A, ∀ k, (fun y => p y k) =ᶠ[𝓝 x] iteratedFDeriv ℝ k H := fun x hx k => by
    filter_upwards [hA.isOpen_compl.mem_nhds hx] with y hy using hpN y hy k
  have hsucc : ∀ (f : E → V) (x : E) (k : ℕ), DifferentiableAt ℝ (iteratedFDeriv ℝ k f) x →
      HasFDerivAt (iteratedFDeriv ℝ k f) (iteratedFDeriv ℝ (k + 1) f x).curryLeft x := fun f x k h => by
    have h1 := h.hasFDerivAt
    rwa [fderiv_iteratedFDeriv] at h1
  have hF : HasFTaylorSeriesUpTo m F p := by
    refine ⟨fun x => ?_, fun k hk x => ?_, fun k hk => ?_⟩
    · by_cases hx : x ∈ A
      · rw [hpA x hx]; simp only [F, if_pos hx]; simp [ContinuousMultilinearMap.curry0]
      · rw [hpN x hx]; simp only [F, if_neg hx]; simp [ContinuousMultilinearMap.curry0]
    · have hk : k < m := by exact_mod_cast hk
      by_cases hx : x ∈ A
      · have h1 := hsucc (T x) x k ((hT x).differentiable_iteratedFDeriv (by exact_mod_cast ENat.coe_lt_top k) x)
        rw [hpA x hx]
        rw [hasFDerivAt_iff_isLittleO] at h1 ⊢
        have h2 : (fun y => p y k - iteratedFDeriv ℝ k (T x) y) =o[𝓝 x] fun y => y - x := by
          rw [Asymptotics.isLittleO_iff]
          intro ε hε
          obtain ⟨δ, hδ, h3⟩ := hclose x hx ε hε
          filter_upwards [ball_mem_nhds x (lt_min hδ one_pos)] with y hy
          have hy1 : dist y x < δ := hy.trans_le (min_le_left _ _)
          have hy2 : dist y x < 1 := hy.trans_le (min_le_right _ _)
          refine (h3 y hy1 k hk.le).trans ?_
          rw [← dist_eq_norm]
          gcongr
          exact pow_le_of_le_one dist_nonneg hy2.le (by omega)
        refine (h2.add h1).congr_left fun y => ?_
        simp only [hpA x hx]
        abel
      · refine HasFDerivAt.congr_of_eventuallyEq ?_ (hev x hx k)
        rw [hpN x hx]
        exact hsucc H x k ((hH x hx).differentiableAt_iteratedFDeriv (by exact_mod_cast hk))
    · have hk : k ≤ m := by exact_mod_cast hk
      refine continuous_iff_continuousAt.2 fun x => ?_
      by_cases hx : x ∈ A
      · have h1 : ContinuousAt (iteratedFDeriv ℝ k (T x)) x := ((hT x).continuous_iteratedFDeriv (by exact_mod_cast le_top)).continuousAt
        have h2 : Tendsto (fun y => p y k - iteratedFDeriv ℝ k (T x) y) (𝓝 x) (𝓝 0) := by
          rw [Metric.tendsto_nhds]
          intro ε hε
          obtain ⟨δ, hδ, h3⟩ := hclose x hx (ε / 2) (half_pos hε)
          filter_upwards [ball_mem_nhds x (lt_min hδ one_pos)] with y hy
          have hy1 : dist y x < δ := hy.trans_le (min_le_left _ _)
          have hy2 : dist y x < 1 := hy.trans_le (min_le_right _ _)
          rw [dist_zero_right]
          refine (h3 y hy1 k hk).trans_lt ?_
          have h4 : dist y x ^ (m - k) ≤ 1 := pow_le_one₀ dist_nonneg hy2.le
          nlinarith
        have h3 := h2.add h1
        simp only [sub_add_cancel, zero_add] at h3
        rw [ContinuousAt, hpA x hx]; exact h3
      · refine ContinuousAt.congr ?_ (hev x hx k).symm
        exact (hH x hx).continuousAt_iteratedFDeriv (by exact_mod_cast hk)
  refine ⟨F, hF.contDiff (n := (m : ℕ∞)), fun x hx => if_neg hx, fun a ha k hk => ?_⟩
  rw [← hF.eq_iteratedFDeriv (by exact_mod_cast hk) a, hpA a ha]

set_option maxHeartbeats 1000000 in
/-- Whitney's extension is smooth off `A` and close to the Taylor polynomials. -/
lemma exists_close [FiniteDimensional ℝ E] {A : Set E} (hA : IsClosed A) (hne : A.Nonempty) {m : ℕ} {T : E → E → V}
    (hT : ∀ a, ContDiff ℝ ∞ (T a)) (hT0 : ∀ a x, iteratedFDeriv ℝ (m + 1) (T a) x = 0) (hW : Compatible A m T) :
    ∃ H : E → V, (∀ x ∉ A, ContDiffAt ℝ ∞ H x) ∧ Close A m T H := by
  have : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨Φ, N, C, hC, hΦ⟩ := exists_partition hA hne m
  choose p hpA hpd using fun x : E => hA.exists_infDist_eq_dist hne x
  let H : E → V := fun y => ∑ᶠ i, Φ i y • T (p i) y
  have hTk : ∀ a (k : ℕ) x, ContDiffAt ℝ k (T a) x := fun a k x => ((hT a).of_le (by exact_mod_cast le_top)).contDiffAt
  have hP : ∀ a b, ContDiff ℝ ∞ (fun z => T a z - T b z) := fun a b => (hT a).sub (hT b)
  have hP0 : ∀ a b x, iteratedFDeriv ℝ (m + 1) (fun z => T a z - T b z) x = 0 := fun a b x => by
    rw [fun_iteratedFDeriv_sub_apply (hTk a _ x) (hTk b _ x), hT0, hT0, sub_self]
  -- the local form of `H`
  have hloc : ∀ x ∉ A, ∀ J : Finset E, ∀ χ : E → E → ℝ, (∀ᶠ y in 𝓝 x, ∀ i ∈ J, Φ i y = χ i y) → (∀ᶠ y in 𝓝 x, ∀ i ∉ J, Φ i y = 0) →
      H =ᶠ[𝓝 x] fun y => ∑ i ∈ J, χ i y • T (p i) y := fun x _ J χ h1 h2 => by
    filter_upwards [h1, h2] with y h1 h2
    have h3 : H y = ∑ i ∈ J, Φ i y • T (p i) y := finsum_eq_sum_of_support_subset _ fun i hi => by
      by_contra h
      exact hi (by simp only [h2 i h, zero_smul])
    rw [h3]
    exact Finset.sum_congr rfl fun i hi => by rw [h1 i hi]
  refine ⟨H, fun x hx => ?_, fun b hb ε hε => ?_⟩
  · obtain ⟨J, -, -, χ, hχ, h1, h2, -, -⟩ := hΦ x hx
    exact (ContDiff.sum fun i _ => (hχ i).smul (hT (p i))).contDiffAt.congr_of_eventuallyEq (hloc x hx J χ h1 h2)
  set K : ℝ := N * (2 ^ m * (C * (2 ^ m * 4 ^ m))) + 2 ^ m * 2 ^ m with hK
  have hK0 : 0 < K := by positivity
  set η : ℝ := ε / K with hη
  have hη0 : 0 < η := div_pos hε hK0
  obtain ⟨δ, hδ, hWδ⟩ := hW b hb η hη0
  refine ⟨min (δ / 8) 1, lt_min (by positivity) one_pos, fun x hx hxb k hk => ?_⟩
  obtain ⟨J, hJN, hJd, χ, hχ, h1, h2, h3, h4⟩ := hΦ x hx
  set r := dist x b with hr
  set d := infDist x A with hd
  have hrδ : r < δ / 8 := hxb.trans_le (min_le_left _ _)
  have hr1 : r < 1 := hxb.trans_le (min_le_right _ _)
  have hdr : d ≤ r := infDist_le_dist_of_mem hb
  have hd0 : 0 < d := (hA.notMem_iff_infDist_pos hne).1 hx
  have hgap : gap A x = d := min_eq_right (by linarith)
  have hxa : dist x (p x) = d := (hpd x).symm
  have hab : dist (p x) b ≤ 2 * r := by linarith [dist_triangle_left (p x) b x]
  have hi : ∀ i ∈ J, dist (p i) b < δ ∧ dist (p x) (p i) ≤ 4 * d := fun i hi => by
    have e1 := hJd i hi
    have e2 : infDist i A ≤ infDist x A + dist i x := infDist_le_infDist_add_dist
    rw [hpd i, dist_comm i x] at e2
    have e3 := dist_triangle x i (p i)
    have e4 := dist_triangle_left (p i) b x
    have e5 := dist_triangle_left (p x) (p i) x
    constructor <;> linarith
  -- the bounds for differences of Taylor polynomials at `x`
  have hQ : ‖iteratedFDeriv ℝ k (fun z => T (p x) z - T b z) x‖ ≤ 2 ^ m * η * (2 * r) ^ (m - k) :=
    poly_bound (hP _ _) (hP0 _ _) hη0.le (by linarith) (a := p x) (fun l hl => (hWδ (p x) (hpA x) b hb (by linarith) (by rw [dist_self]; exact hδ) l hl).trans
      (by gcongr)) (by linarith) hk
  have hPi : ∀ i ∈ J, ∀ l ≤ m, ‖iteratedFDeriv ℝ l (fun z => T (p i) z - T (p x) z) x‖ ≤ 2 ^ m * η * (4 * d) ^ (m - l) := fun i hiJ l hl => by
    have h5 := poly_bound (hP (p x) (p i)) (hP0 _ _) hη0.le (s := 4 * d) (by linarith) (a := p x)
      (fun l hl => (hWδ (p x) (hpA x) (p i) (hpA i) (by linarith) (hi i hiJ).1 l hl).trans (by have := (hi i hiJ).2; gcongr)) (x := x) (by linarith) hl
    rw [fun_iteratedFDeriv_sub_apply (hTk _ _ x) (hTk _ _ x), ← norm_neg, neg_sub,
      ← fun_iteratedFDeriv_sub_apply (hTk _ _ x) (hTk _ _ x)]
    exact h5
  have hterm : ∀ i ∈ J, ‖iteratedFDeriv ℝ k (fun y => χ i y • (T (p i) y - T (p x) y)) x‖ ≤ 2 ^ m * (C * (2 ^ m * 4 ^ m)) * η * d ^ (m - k) :=
      fun i hiJ => by
    refine (norm_iteratedFDeriv_smul_le (hχ i) (hP (p i) (p x)) x (n := k) (by exact_mod_cast le_top)).trans ?_
    have h6 : ∀ j ∈ Finset.range (k + 1), (k.choose j : ℝ) * ‖iteratedFDeriv ℝ j (χ i) x‖ * ‖iteratedFDeriv ℝ (k - j) (fun y => T (p i) y - T (p x) y) x‖ ≤
        k.choose j * (C * (2 ^ m * 4 ^ m) * η * d ^ (m - k)) := fun j hj => by
      have hj : j ≤ k := Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)
      rw [mul_assoc]
      refine mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _)
      have e1 := h4 i hiJ j (hj.trans hk)
      rw [hgap] at e1
      have e2 := hPi i hiJ (k - j) ((Nat.sub_le _ _).trans hk)
      rw [show m - (k - j) = (m - k) + j by omega, mul_pow] at e2
      calc ‖iteratedFDeriv ℝ j (χ i) x‖ * ‖iteratedFDeriv ℝ (k - j) (fun y => T (p i) y - T (p x) y) x‖
          ≤ C / d ^ j * (2 ^ m * η * (4 ^ (m - k + j) * d ^ (m - k + j))) := mul_le_mul e1 e2 (norm_nonneg _) (by positivity)
        _ = C * (2 ^ m * 4 ^ (m - k + j)) * η * d ^ (m - k) := by rw [pow_add d]; field_simp
        _ ≤ _ := by
          gcongr
          · norm_num
          · omega
    refine (Finset.sum_le_sum h6).trans ?_
    rw [← Finset.sum_mul, show ∑ i ∈ Finset.range (k + 1), (k.choose i : ℝ) = 2 ^ k by exact_mod_cast Nat.sum_range_choose k]
    calc (2 : ℝ) ^ k * (C * (2 ^ m * 4 ^ m) * η * d ^ (m - k)) ≤ 2 ^ m * (C * (2 ^ m * 4 ^ m) * η * d ^ (m - k)) := by
          gcongr; norm_num
      _ = _ := by ring
  -- the decomposition near `x`
  have hdec : (fun z => H z - T b z) =ᶠ[𝓝 x] fun y => (∑ i ∈ J, χ i y • (T (p i) y - T (p x) y)) + (T (p x) y - T b y) := by
    filter_upwards [hloc x hx J χ h1 h2, h3] with y hy h3
    rw [hy]
    simp only [smul_sub, Finset.sum_sub_distrib]
    rw [← Finset.sum_smul, h3, one_smul]; abel
  rw [(hdec.iteratedFDeriv ℝ k).eq_of_nhds]
  have hs1 : ∀ i ∈ J, ContDiffAt ℝ k (fun y => χ i y • (T (p i) y - T (p x) y)) x := fun i _ =>
    (((hχ i).smul (hP (p i) (p x))).of_le (by exact_mod_cast le_top)).contDiffAt
  rw [fun_iteratedFDeriv_add_apply (ContDiffAt.sum hs1) ((hP (p x) b).of_le (by exact_mod_cast le_top)).contDiffAt,
    iteratedFDeriv_fun_sum_apply hs1]
  refine (norm_add_le _ _).trans ?_
  have h7 : ‖∑ i ∈ J, iteratedFDeriv ℝ k (fun y => χ i y • (T (p i) y - T (p x) y)) x‖ ≤ N * (2 ^ m * (C * (2 ^ m * 4 ^ m)) * η * r ^ (m - k)) := by
    refine (norm_sum_le _ _).trans ((Finset.sum_le_card_nsmul J _ _ hterm).trans ?_)
    rw [nsmul_eq_mul]
    gcongr
  have h8 : 2 ^ m * η * (2 * r) ^ (m - k) ≤ 2 ^ m * 2 ^ m * η * r ^ (m - k) := by
    rw [mul_pow]
    calc 2 ^ m * η * (2 ^ (m - k) * r ^ (m - k)) ≤ 2 ^ m * η * (2 ^ m * r ^ (m - k)) := by
          gcongr
          · norm_num
          · exact Nat.sub_le _ _
      _ = _ := by ring
  calc _ ≤ N * (2 ^ m * (C * (2 ^ m * 4 ^ m)) * η * r ^ (m - k)) + 2 ^ m * 2 ^ m * η * r ^ (m - k) := add_le_add h7 (hQ.trans h8)
    _ = K * η * r ^ (m - k) := by rw [hK]; ring
    _ = ε * r ^ (m - k) := by rw [hη, mul_div_cancel₀ _ hK0.ne']

end Extension

/-! ## Multi-indices -/

section Coordinates

variable {n : ℕ}

/-- The size `|α|` of a multi-index. -/
def size (α : Fin n → ℕ) : ℕ := ∑ i, α i

/-- The finite set of multi-indices `β` with `|β| ≤ k`. -/
def multi (n k : ℕ) : Finset (Fin n → ℕ) := (Fintype.piFinset fun _ => Finset.range (k + 1)).filter fun β => size β ≤ k

lemma mem_multi {k : ℕ} {β : Fin n → ℕ} : β ∈ multi n k ↔ size β ≤ k := by
  rw [multi, Finset.mem_filter, Fintype.mem_piFinset, and_iff_right_iff_imp]
  intro h i
  exact Finset.mem_range.2 (Nat.lt_succ_of_le ((Finset.single_le_sum (f := β) (fun _ _ => Nat.zero_le _) (Finset.mem_univ i)).trans h))

/-- The monomial `z^β / β!`. -/
noncomputable def mono (β : Fin n → ℕ) (z : EuclideanSpace ℝ (Fin n)) : ℝ := ∏ i, z i ^ β i / (β i).factorial

/-- The Taylor polynomial of `f_α`: the sum of `f_{α+β}(a) (x - a)^β / β!` over the `β` with `|β| ≤ m - |α|`. -/
noncomputable def taylor (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) (m : ℕ) (α : Fin n → ℕ) (a x : EuclideanSpace ℝ (Fin n)) : ℝ :=
  ∑ β ∈ multi n (m - size α), f (α + β) a * mono β (x - a)

/-- The number of times each coordinate occurs in a sequence of coordinates: the multi-index of the partial derivative
`∂_{ι 1} ⋯ ∂_{ι k}`. -/
def count {k : ℕ} (ι : Fin k → Fin n) (i : Fin n) : ℕ := (Finset.univ.filter fun l => ι l = i).card

lemma size_count {k : ℕ} (ι : Fin k → Fin n) : size (count ι) = k := by
  have := Finset.card_eq_sum_card_fiberwise (f := ι) (s := Finset.univ) (t := Finset.univ) fun _ _ => Finset.mem_coe.2 (Finset.mem_univ _)
  rw [Finset.card_univ, Fintype.card_fin] at this
  exact this.symm

lemma size_add (α β : Fin n → ℕ) : size (α + β) = size α + size β := Finset.sum_add_distrib

lemma size_single (j : Fin n) : size (Pi.single j 1) = 1 := by simp [size]

lemma count_succ {k : ℕ} (ι : Fin (k + 1) → Fin n) : count ι = Pi.single (ι 0) 1 + count (Fin.tail ι) := by
  ext i
  simp only [count, Pi.add_apply, Finset.card_filter, Fin.sum_univ_succ, Pi.single_apply, Fin.tail]
  simp only [eq_comm, Finset.card_filter]

lemma mono_contDiff (β : Fin n → ℕ) : ContDiff ℝ ∞ (mono β) := by
  unfold mono; fun_prop

lemma taylor_contDiff (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) (m : ℕ) (α : Fin n → ℕ) (a : EuclideanSpace ℝ (Fin n)) :
    ContDiff ℝ ∞ (taylor f m α a) :=
  ContDiff.sum fun β _ => contDiff_const.mul ((mono_contDiff β).comp (by fun_prop))

/-- The partial derivatives of a monomial. -/
lemma mono_fderiv (β : Fin n → ℕ) (z : EuclideanSpace ℝ (Fin n)) (j : Fin n) :
    fderiv ℝ (mono β) z (EuclideanSpace.single j 1) = if β j = 0 then 0 else mono (β - Pi.single j 1) z := by
  have h0 : HasDerivAt (fun t : ℝ => mono β (z + t • EuclideanSpace.single j 1)) (fderiv ℝ (mono β) z (EuclideanSpace.single j 1)) 0 := by
    have h1 : HasFDerivAt (mono β) (fderiv ℝ (mono β) z) (z + (0 : ℝ) • EuclideanSpace.single j 1) := by
      rw [zero_smul, add_zero]; exact ((mono_contDiff β).differentiable (by simp) z).hasFDerivAt
    have h2 : HasDerivAt (fun t : ℝ => z + t • EuclideanSpace.single j (1 : ℝ)) (EuclideanSpace.single j 1) 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).smul_const (EuclideanSpace.single j (1 : ℝ))).const_add z
    exact h1.comp_hasDerivAt 0 h2
  have hsplit : ∀ (γ : Fin n → ℕ) (w : EuclideanSpace ℝ (Fin n)), mono γ w = w j ^ γ j / (γ j).factorial * ∏ i ∈ Finset.univ.erase j, w i ^ γ i / (γ i).factorial :=
    fun γ w => (Finset.mul_prod_erase _ _ (Finset.mem_univ j)).symm
  have hline : ∀ t : ℝ, mono β (z + t • EuclideanSpace.single j 1) = (z j + t) ^ β j / (β j).factorial * ∏ i ∈ Finset.univ.erase j, z i ^ β i / (β i).factorial :=
    fun t => by
      rw [hsplit]
      congr 1
      · simp
      · refine Finset.prod_congr rfl fun i hi => ?_
        simp [Finset.ne_of_mem_erase hi]
  simp only [hline] at h0
  have h3 : HasDerivAt (fun t : ℝ => (z j + t) ^ β j / (β j).factorial * ∏ i ∈ Finset.univ.erase j, z i ^ β i / (β i).factorial)
      ((β j : ℝ) * (z j + 0) ^ (β j - 1) * 1 / (β j).factorial * ∏ i ∈ Finset.univ.erase j, z i ^ β i / (β i).factorial) 0 :=
    ((((hasDerivAt_id (0 : ℝ)).const_add (z j)).pow (β j)).div_const _).mul_const _
  rw [h0.unique h3]
  split_ifs with h
  · simp [h]
  · obtain ⟨b, hb⟩ := Nat.exists_eq_succ_of_ne_zero h
    rw [hsplit]
    have h4 : (β - Pi.single j 1 : Fin n → ℕ) j = b := by simp [hb]
    have h5 : ∏ i ∈ Finset.univ.erase j, z i ^ (β - Pi.single j 1 : Fin n → ℕ) i / ((β - Pi.single j 1 : Fin n → ℕ) i).factorial
        = ∏ i ∈ Finset.univ.erase j, z i ^ β i / (β i).factorial := Finset.prod_congr rfl fun i hi => by
      simp [Finset.ne_of_mem_erase hi]
    rw [h4, h5, hb]
    congr 1
    simp only [Nat.succ_eq_add_one, Nat.add_sub_cancel, add_zero, mul_one, Nat.factorial_succ]
    have : ((b : ℝ) + 1) ≠ 0 := by positivity
    push_cast
    field_simp

/-- The partial derivatives of the Taylor polynomials are the Taylor polynomials of the derivatives. -/
lemma taylor_fderiv (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) {m : ℕ} {α : Fin n → ℕ} (hα : size α < m)
    (a x : EuclideanSpace ℝ (Fin n)) (j : Fin n) :
    fderiv ℝ (taylor f m α a) x (EuclideanSpace.single j 1) = taylor f m (α + Pi.single j 1) a x := by
  have h1 : HasFDerivAt (taylor f m α a) (∑ β ∈ multi n (m - size α), f (α + β) a • fderiv ℝ (mono β) (x - a)) x := by
    refine HasFDerivAt.fun_sum fun β _ => ?_
    refine HasFDerivAt.const_mul ?_ _
    have h2 := ((mono_contDiff β).differentiable (by simp) (x - a)).hasFDerivAt
    exact h2.comp x ((hasFDerivAt_id x).sub_const a)
  rw [h1.fderiv, sum_apply]
  simp only [smul_apply, smul_eq_mul, mono_fderiv, taylor]
  rw [size_add, size_single]
  symm
  refine Finset.sum_bij_ne_zero (fun β _ _ => β + Pi.single j 1) (fun β hβ _ => ?_) (fun β _ _ γ _ _ h => add_right_cancel h)
    (fun β hβ h => ?_) fun β hβ _ => ?_
  · rw [mem_multi] at hβ ⊢
    rw [size_add, size_single]; omega
  · have h2 : β j ≠ 0 := fun h3 => h (by rw [if_pos h3, mul_zero])
    have h3 : β - Pi.single j 1 + Pi.single j 1 = β := by
      ext i
      by_cases hi : i = j
      · subst hi; simp; omega
      · simp [hi]
    refine ⟨β - Pi.single j 1, ?_, ?_, h3⟩
    · rw [mem_multi] at hβ ⊢
      have h4 := size_add (β - Pi.single j 1) (Pi.single j 1)
      rw [h3, size_single] at h4; omega
    · rw [if_neg h2] at h
      rw [show α + Pi.single j 1 + (β - Pi.single j 1) = α + β by rw [add_assoc, add_comm (Pi.single j 1), h3]]
      exact h
  · have h2 : (β + Pi.single j 1 : Fin n → ℕ) j ≠ 0 := by simp
    have h3 : β + Pi.single j 1 - Pi.single j 1 = β := by ext i; simp
    rw [if_neg h2, h3, show α + Pi.single j 1 + β = α + (β + Pi.single j 1) by rw [add_assoc, add_comm (Pi.single j 1)]]

lemma iteratedFDeriv_taylor (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) {m : ℕ} (a : EuclideanSpace ℝ (Fin n)) {k : ℕ} (hk : k ≤ m)
    (ι : Fin k → Fin n) (x : EuclideanSpace ℝ (Fin n)) :
    iteratedFDeriv ℝ k (taylor f m 0 a) x (fun l => EuclideanSpace.single (ι l) 1) = taylor f m (count ι) a x := by
  induction k generalizing x with
  | zero =>
    rw [iteratedFDeriv_zero_apply]
    congr 1
  | succ k ih =>
    rw [DifferentiableAt.iteratedFDeriv_succ_apply_left'
      ((taylor_contDiff f m 0 a).differentiable_iteratedFDeriv (by exact_mod_cast ENat.coe_lt_top k) x)]
    have h1 : (fun y => iteratedFDeriv ℝ k (taylor f m 0 a) y (Fin.tail fun l => EuclideanSpace.single (ι l) 1)) = taylor f m (count (Fin.tail ι)) a :=
      funext fun y => ih (by omega) (Fin.tail ι) y
    rw [h1, taylor_fderiv f (by rw [size_count]; omega), count_succ ι, add_comm]

/-- A multilinear map on the coordinate space is bounded by its values on the basis vectors. -/
lemma norm_le_sum_basis {k : ℕ} (M : ContinuousMultilinearMap ℝ (fun _ : Fin k => EuclideanSpace ℝ (Fin n)) ℝ) :
    ‖M‖ ≤ ∑ ι : Fin k → Fin n, |M fun l => EuclideanSpace.single (ι l) 1| := by
  refine ContinuousMultilinearMap.opNorm_le_bound (Finset.sum_nonneg fun _ _ => abs_nonneg _) fun v => ?_
  have h1 : v = fun l => ∑ i, v l i • EuclideanSpace.single i (1 : ℝ) := by
    ext l i; simp [Finset.sum_apply, Pi.single_apply]
  have h2 : M v = ∑ ι : Fin k → Fin n, (∏ l, v l (ι l)) * M fun l => EuclideanSpace.single (ι l) 1 := by
    conv_lhs => rw [h1]
    rw [M.map_sum]
    refine Finset.sum_congr rfl fun ι _ => ?_
    rw [M.map_smul_univ (fun l => v l (ι l)), smul_eq_mul]
  rw [h2, Real.norm_eq_abs, Finset.sum_mul]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun ι _ => ?_)
  rw [abs_mul, mul_comm]
  refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
  rw [Finset.abs_prod]
  exact Finset.prod_le_prod₀ (fun _ _ => abs_nonneg _) fun l _ => by
    rw [← Real.norm_eq_abs]; exact PiLp.norm_apply_le _ _

lemma iteratedFDeriv_taylor_zero (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) (m : ℕ) (a x : EuclideanSpace ℝ (Fin n)) :
    iteratedFDeriv ℝ (m + 1) (taylor f m 0 a) x = 0 := by
  refine norm_le_zero_iff.1 ((norm_le_sum_basis _).trans (le_of_eq (Finset.sum_eq_zero fun ι _ => ?_)))
  rw [DifferentiableAt.iteratedFDeriv_succ_apply_left'
    ((taylor_contDiff f m 0 a).differentiable_iteratedFDeriv (by exact_mod_cast ENat.coe_lt_top m) x)]
  have h1 : (fun y => iteratedFDeriv ℝ m (taylor f m 0 a) y (Fin.tail fun l => EuclideanSpace.single (ι l) 1)) = fun _ => f (count (Fin.tail ι)) a := by
    ext y
    have h2 := iteratedFDeriv_taylor f a le_rfl (Fin.tail ι) y
    have h3 : multi n (m - size (count (Fin.tail ι))) = {0} := by
      ext β
      rw [mem_multi, size_count, Nat.sub_self, Finset.mem_singleton, Nat.le_zero, size, Finset.sum_eq_zero_iff]
      exact ⟨fun h => funext fun i => h i (Finset.mem_univ i), fun h i _ => by rw [h]; rfl⟩
    rw [taylor, h3, Finset.sum_singleton] at h2
    refine Eq.trans h2 ?_
    simp [mono]
  rw [h1]; simp

/-- At its centre the Taylor polynomial takes the prescribed value. -/
lemma taylor_self (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) (m : ℕ) (α : Fin n → ℕ) (a : EuclideanSpace ℝ (Fin n)) :
    taylor f m α a a = f α a := by
  rw [taylor, Finset.sum_eq_single 0]
  · simp [mono]
  · intro β _ hβ
    obtain ⟨i, hi⟩ := Function.ne_iff.1 hβ
    have h1 : mono β (a - a) = 0 := Finset.prod_eq_zero (Finset.mem_univ i) (by simpa [Nat.factorial_ne_zero] using hi)
    rw [h1, mul_zero]
  · intro h; exact absurd (mem_multi.2 (by simp [size])) h

/-- Whitney's condition on the functions `f_α`, `|α| ≤ m`: for each `a ∈ A` the remainders
`R_α(x, y) = f_α(x) - ∑_{|β| ≤ m - |α|} f_{α+β}(y) (x - y)^β / β!` are `o(|x - y|^(m - |α|))` uniformly as `x, y → a` in `A`. -/
def WhitneyCondition (A : Set (EuclideanSpace ℝ (Fin n))) (m : ℕ) (f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ) : Prop :=
  ∀ α, size α ≤ m → ∀ a ∈ A, ∀ ε > 0, ∃ δ > 0, ∀ x ∈ A, ∀ y ∈ A, dist x a < δ → dist y a < δ →
    |f α x - ∑ β ∈ multi n (m - size α), f (α + β) y * ∏ i, (x i - y i) ^ β i / (β i).factorial| ≤ ε * dist x y ^ (m - size α)

lemma compatible_taylor {A : Set (EuclideanSpace ℝ (Fin n))} {m : ℕ} {f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ}
    (h : WhitneyCondition A m f) : Compatible A m (taylor f m 0) := fun b hb ε hε => by
  classical
  have hex : ∀ α ∈ multi n m, ∃ δ > 0, ∀ x ∈ A, ∀ y ∈ A, dist x b < δ → dist y b < δ →
      |f α x - taylor f m α y x| ≤ ε / ((n : ℝ) ^ m + 1 + ∑ k ∈ Finset.range (m + 1), (n : ℝ) ^ k) * dist x y ^ (m - size α) := fun α hα =>
    h α (mem_multi.1 hα) b hb _ (by positivity)
  set K : ℝ := (n : ℝ) ^ m + 1 + ∑ k ∈ Finset.range (m + 1), (n : ℝ) ^ k with hK
  have hK0 : 0 < K := by positivity
  choose! δ hδ hδ2 using hex
  have hne : (multi n m).Nonempty := ⟨0, mem_multi.2 (by simp [size])⟩
  refine ⟨(multi n m).inf' hne δ, (Finset.lt_inf'_iff _).2 hδ, fun x hx y hy hxb hyb k hk => ?_⟩
  refine (norm_le_sum_basis _).trans ?_
  have h1 : ∀ ι ∈ (Finset.univ : Finset (Fin k → Fin n)), |iteratedFDeriv ℝ k (fun z => taylor f m 0 x z - taylor f m 0 y z) x
      (fun l => EuclideanSpace.single (ι l) 1)| ≤ ε / K * dist x y ^ (m - k) := fun ι _ => by
    rw [fun_iteratedFDeriv_sub_apply (((taylor_contDiff f m 0 x).of_le (by exact_mod_cast le_top)).contDiffAt)
      (((taylor_contDiff f m 0 y).of_le (by exact_mod_cast le_top)).contDiffAt), ContinuousMultilinearMap.sub_apply,
      iteratedFDeriv_taylor f x hk, iteratedFDeriv_taylor f y hk, taylor_self]
    have hm : count ι ∈ multi n m := mem_multi.2 (by rw [size_count]; exact hk)
    have h2 := hδ2 _ hm x hx y hy (hxb.trans_le (Finset.inf'_le _ hm)) (hyb.trans_le (Finset.inf'_le _ hm))
    rwa [size_count] at h2
  refine (Finset.sum_le_card_nsmul _ _ _ h1).trans ?_
  have hcard : ((Finset.univ : Finset (Fin k → Fin n)).card : ℝ) = (n : ℝ) ^ k := by simp
  rw [nsmul_eq_mul, hcard]
  have h3 : (n : ℝ) ^ k ≤ K := by
    have := Finset.single_le_sum (f := fun k => (n : ℝ) ^ k) (fun k _ => by positivity) (Finset.mem_range.2 (Nat.lt_succ_of_le hk))
    have h4 : (0 : ℝ) ≤ (n : ℝ) ^ m := by positivity
    rw [hK]; linarith
  calc (n : ℝ) ^ k * (ε / K * dist x y ^ (m - k)) ≤ K * (ε / K * dist x y ^ (m - k)) := by gcongr
    _ = _ := by field_simp

/-- The extension theorem with smoothness off `A`. -/
theorem whitney_smooth {A : Set (EuclideanSpace ℝ (Fin n))} (hA : IsClosed A) {m : ℕ} {f : (Fin n → ℕ) → EuclideanSpace ℝ (Fin n) → ℝ}
    (h : WhitneyCondition A m f) : ∃ F : EuclideanSpace ℝ (Fin n) → ℝ, ContDiff ℝ m F ∧ (∀ x ∈ A, F x = f 0 x) ∧
      (∀ x ∈ A, ∀ k ≤ m, ∀ ι : Fin k → Fin n, iteratedFDeriv ℝ k F x (fun l => EuclideanSpace.single (ι l) 1) = f (count ι) x) ∧
      ContDiffOn ℝ ∞ F Aᶜ := by
  rcases A.eq_empty_or_nonempty with rfl | hne
  · exact ⟨fun _ => 0, contDiff_const, by simp, by simp, contDiffOn_const⟩
  have hc := compatible_taylor h
  obtain ⟨H, h1, h2⟩ := exists_close hA hne (taylor_contDiff f m 0) (iteratedFDeriv_taylor_zero f m) hc
  obtain ⟨F, h3, h4, h5⟩ := glue hA (taylor_contDiff f m 0) hc (fun x hx => (h1 x hx).of_le (by exact_mod_cast le_top)) h2
  have h6 : ∀ x ∈ A, ∀ k ≤ m, ∀ ι : Fin k → Fin n, iteratedFDeriv ℝ k F x (fun l => EuclideanSpace.single (ι l) 1) = f (count ι) x :=
    fun x hx k hk ι => by rw [h5 x hx k hk, iteratedFDeriv_taylor f x hk, taylor_self]
  refine ⟨F, h3, fun x hx => ?_, h6, fun x hx => ?_⟩
  · have := h6 x hx 0 (Nat.zero_le _) Fin.elim0
    rw [iteratedFDeriv_zero_apply] at this
    rw [this]; congr 1
  · refine ContDiffAt.contDiffWithinAt ((h1 x hx).congr_of_eventuallyEq ?_)
    filter_upwards [hA.isOpen_compl.mem_nhds hx] with y hy using h4 y hy

end Coordinates

end Thousand.Whitney
