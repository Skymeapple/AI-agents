import Thousand.Number3MahlerCompactness
import Mathlib.Analysis.BoxIntegral.UnitPartition
import Mathlib.NumberTheory.LSeries.Dirichlet
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.Algebra.Module.ZLattice.Covolume
import Mathlib.Analysis.Normed.Group.Tannery
import Mathlib.Tactic

/-! # The Minkowski–Hlawka theorem -/

open MeasureTheory Matrix Topology Filter Thousand.Number3MahlerCompactness

open scoped Pointwise

namespace Thousand.Number3MinkowskiHlawka

variable {ι : Type*} [Fintype ι]

/-- The Euclidean length of a vector. -/
noncomputable def len (x : ι → ℝ) : ℝ := ‖(WithLp.toLp 2 x : EuclideanSpace ℝ ι)‖

theorem len_sq (x : ι → ℝ) : len x ^ 2 = ∑ i, x i ^ 2 := by
  rw [len, EuclideanSpace.norm_sq_eq]; simp

theorem len_nonneg (x : ι → ℝ) : 0 ≤ len x := norm_nonneg _

theorem abs_le_len (x : ι → ℝ) (i : ι) : |x i| ≤ len x := PiLp.norm_apply_le (WithLp.toLp 2 x : EuclideanSpace ℝ ι) i

theorem len_smul (a : ℝ) (x : ι → ℝ) : len (a • x) = |a| * len x := by
  rw [len, WithLp.toLp_smul, norm_smul, Real.norm_eq_abs]; rfl

theorem len_neg (x : ι → ℝ) : len (-x) = len x := by
  rw [len, WithLp.toLp_neg, norm_neg]; rfl

theorem continuous_len : Continuous (len : (ι → ℝ) → ℝ) :=
  continuous_norm.comp (PiLp.continuous_toLp 2 _)

theorem len_le (x : ι → ℝ) : len x ≤ Fintype.card ι * ‖x‖ := by
  refine abs_le_of_sq_le_sq' ?_ (by positivity) |>.2
  rw [len_sq]
  have h1 : ∑ i, x i ^ 2 ≤ Fintype.card ι * ‖x‖ ^ 2 := by
    rw [← nsmul_eq_mul, ← Finset.card_univ]
    refine Finset.sum_le_card_nsmul _ _ _ fun i _ => ?_
    rw [← sq_abs]
    exact pow_le_pow_left₀ (abs_nonneg _) (norm_le_pi_norm x i) 2
  refine h1.trans ?_
  rcases Nat.eq_zero_or_pos (Fintype.card ι) with h | h
  · rw [h]; simp
  · have : (1 : ℝ) ≤ Fintype.card ι := by exact_mod_cast h
    rw [mul_pow]
    exact mul_le_mul_of_nonneg_right (by nlinarith) (sq_nonneg _)

/-! ### Counting integer points -/

theorem one_le_len {z : ι → ℤ} (hz : z ≠ 0) : 1 ≤ len (real z) := by
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hz
  refine le_trans ?_ (abs_le_len _ i)
  have h4 : ((1 : ℤ) : ℝ) ≤ ((|z i| : ℤ) : ℝ) := by exact_mod_cast Int.one_le_abs hi
  rwa [Int.cast_one, Int.cast_abs] at h4

theorem finite_Z (R : ℝ) : {z : ι → ℤ | len (real z) < R}.Finite := by
  classical
  refine ((Fintype.piFinset fun _ : ι => Finset.Icc (-(⌊R⌋₊ : ℤ)) ⌊R⌋₊).finite_toSet).subset fun z hz => ?_
  rw [Finset.mem_coe, Fintype.mem_piFinset]
  intro i
  have h1 : |(z i : ℝ)| < R := (abs_le_len (real z) i).trans_lt hz
  have h2 : (z i).natAbs ≤ ⌊R⌋₊ := Nat.le_floor (by rw [Nat.cast_natAbs, Int.cast_abs]; exact h1.le)
  rw [Finset.mem_Icc]; omega

/-- The non-zero integer points in a ball. -/
noncomputable def S (ι : Type*) [Fintype ι] (R : ℝ) : Finset (ι → ℤ) := by
  classical
  exact (finite_Z (ι := ι) R).toFinset.filter fun z => z ≠ 0

theorem mem_S {R : ℝ} {z : ι → ℤ} : z ∈ S ι R ↔ len (real z) < R ∧ z ≠ 0 := by
  simp [S]

theorem S_empty {R : ℝ} (hR : R ≤ 1) : S ι R = ∅ := by
  refine Finset.eq_empty_of_forall_notMem fun z hz => ?_
  rw [mem_S] at hz
  linarith [one_le_len hz.2]

theorem card_S_le {R : ℝ} (hR : 0 < R) : ((S ι R).card : ℝ) ≤ 3 ^ Fintype.card ι * R ^ Fintype.card ι := by
  classical
  rcases le_or_gt R 1 with h | h
  · rw [S_empty h]; simp; positivity
  · have h1 : S ι R ⊆ Fintype.piFinset fun _ : ι => Finset.Icc (-(⌊R⌋₊ : ℤ)) ⌊R⌋₊ := by
      intro z hz
      rw [Fintype.mem_piFinset]
      intro i
      have h1 : |(z i : ℝ)| < R := (abs_le_len (real z) i).trans_lt (mem_S.1 hz).1
      have h2 : (z i).natAbs ≤ ⌊R⌋₊ := Nat.le_floor (by rw [Nat.cast_natAbs, Int.cast_abs]; exact h1.le)
      rw [Finset.mem_Icc]; omega
    have h2 := Finset.card_le_card h1
    rw [Fintype.card_piFinset, Finset.prod_const, Finset.card_univ, Int.card_Icc] at h2
    rw [← mul_pow]
    refine (show ((S ι R).card : ℝ) ≤ ((2 * ⌊R⌋₊ + 1 : ℕ) : ℝ) ^ Fintype.card ι by
      have h3 : ((⌊R⌋₊ : ℤ) + 1 - -(⌊R⌋₊ : ℤ)).toNat = 2 * ⌊R⌋₊ + 1 := by omega
      rw [h3] at h2; exact_mod_cast h2).trans ?_
    refine pow_le_pow_left₀ (Nat.cast_nonneg _) ?_ _
    push_cast
    linarith [Nat.floor_le hR.le]

/-- The open unit ball. -/
def U (ι : Type*) [Fintype ι] : Set (ι → ℝ) := {x | len x < 1}

/-- Its volume. -/
noncomputable def c (ι : Type*) [Fintype ι] : ℝ := volume.real (U ι)

theorem U_eq : U ι = (WithLp.toLp 2 : (ι → ℝ) → EuclideanSpace ℝ ι) ⁻¹' Metric.ball 0 1 := by
  ext x; simp [U, len]

theorem c_eq : c ι = volume.real (Metric.ball (0 : EuclideanSpace ℝ ι) 1) := by
  rw [c, U_eq, measureReal_def, measureReal_def, (PiLp.volume_preserving_toLp ι).measure_preimage
    measurableSet_ball.nullMeasurableSet]

theorem c_pos : 0 < c ι := by
  rw [c_eq, measureReal_def]
  exact ENNReal.toReal_pos (Metric.measure_ball_pos _ _ one_pos).ne' measure_ball_lt_top.ne

theorem convex_U : Convex ℝ (U ι) := by
  rw [U_eq]
  exact (convex_ball (0 : EuclideanSpace ℝ ι) 1).linear_preimage (WithLp.linearEquiv 2 ℝ (ι → ℝ)).symm.toLinearMap

theorem frontier_U : volume (frontier (U ι)) = 0 := by
  have h := Convex.addHaar_frontier (volume : Measure (ι → ℝ)) (convex_U (ι := ι))
  exact h

theorem bounded_U : Bornology.IsBounded (U ι) := by
  refine (Metric.isBounded_ball (x := (0 : ι → ℝ)) (r := 1)).subset fun x hx => ?_
  rw [mem_ball_zero_iff, pi_norm_lt_iff one_pos]
  exact fun i => (abs_le_len x i).trans_lt hx

theorem real_mem (z : ι → ℤ) : real z ∈ Submodule.span ℤ (Set.range (Pi.basisFun ℝ ι)) :=
  ((Pi.basisFun ℝ ι).mem_span_iff_repr_mem ℤ _).2 fun i => ⟨z i, by simp [real]⟩

theorem real_injective : Function.Injective (real : (ι → ℤ) → ι → ℝ) := fun a b h =>
  funext fun i => by have := congrFun h i; simpa [real] using this

theorem card_eq {R : ℝ} (hR : 0 < R) :
    Nat.card ↑(U ι ∩ R⁻¹ • (Submodule.span ℤ (Set.range (Pi.basisFun ℝ ι)) : Set (ι → ℝ))) = (S ι R).card + 1 := by
  classical
  have h1 : U ι ∩ R⁻¹ • (Submodule.span ℤ (Set.range (Pi.basisFun ℝ ι)) : Set (ι → ℝ)) =
      (fun z : ι → ℤ => R⁻¹ • real z) '' (insert 0 (S ι R) : Finset (ι → ℤ)) := by
    ext x
    constructor
    · rintro ⟨hx, y, hy, rfl⟩
      obtain ⟨z, rfl⟩ : ∃ z, real z = y := by
        choose z hz using ((Pi.basisFun ℝ ι).mem_span_iff_repr_mem ℤ y).1 hy
        exact ⟨z, funext fun i => by have := hz i; simpa [real] using this⟩
      refine ⟨z, ?_, rfl⟩
      rw [Finset.mem_coe, Finset.mem_insert]
      by_cases hz : z = 0
      · exact Or.inl hz
      · refine Or.inr (mem_S.2 ⟨?_, hz⟩)
        have h2 : len (R⁻¹ • real z) < 1 := hx
        rwa [len_smul, abs_of_pos (inv_pos.2 hR), inv_mul_lt_iff₀ hR, mul_one] at h2
    · rintro ⟨z, hz, rfl⟩
      refine ⟨?_, real z, real_mem z, rfl⟩
      change len (R⁻¹ • real z) < 1
      rw [len_smul, abs_of_pos (inv_pos.2 hR), inv_mul_lt_iff₀ hR, mul_one]
      rcases Finset.mem_insert.1 hz with rfl | hz
      · have h0 : (real (0 : ι → ℤ)) = 0 := by funext i; simp [real]
        rw [h0, len, WithLp.toLp_zero, norm_zero]; exact hR
      · exact (mem_S.1 hz).1
  have h2 : Function.Injective fun z : ι → ℤ => R⁻¹ • real z :=
    (smul_right_injective _ (inv_pos.2 hR).ne').comp real_injective
  rw [h1, Nat.card_coe_set_eq, Set.ncard_image_of_injective _ h2, Set.ncard_coe_finset,
    Finset.card_insert_of_notMem fun h => (mem_S.1 h).2 rfl]

theorem card_tendsto [Nonempty ι] :
    Tendsto (fun R : ℝ => ((S ι R).card : ℝ) / R ^ Fintype.card ι) atTop (𝓝 (c ι)) := by
  have h1 := tendsto_card_div_pow_atTop_volume' (U ι) bounded_U (measurableSet_lt continuous_len.measurable measurable_const)
    frontier_U (fun x y hx hxy => by
      rintro _ ⟨u, hu, rfl⟩
      have hy := hx.trans_le hxy
      refine ⟨(x / y) • u, ?_, ?_⟩
      · change len ((x / y) • u) < 1
        rw [len_smul, abs_of_pos (div_pos hx hy)]
        have : len u < 1 := hu
        have h2 : x / y ≤ 1 := (div_le_one hy).2 hxy
        nlinarith [len_nonneg u, div_pos hx hy]
      · simp only [smul_smul]; rw [mul_div_cancel₀ _ hy.ne'])
  have h2 : Tendsto (fun R : ℝ => 1 / R ^ Fintype.card ι) atTop (𝓝 0) :=
    (tendsto_pow_atTop Fintype.card_ne_zero).const_div_atTop 1
  have h3 := h1.sub h2
  rw [sub_zero] at h3
  refine h3.congr' ?_
  filter_upwards [eventually_gt_atTop 0] with R hR
  rw [card_eq hR, ← sub_div]; push_cast; ring

/-! ### Primitive points -/

/-- The greatest common divisor of the coordinates. -/
def gc (z : ι → ℤ) : ℕ := Finset.univ.gcd fun i => (z i).natAbs

theorem dvd_gc {z : ι → ℤ} {d : ℕ} : d ∣ gc z ↔ ∀ i, (d : ℤ) ∣ z i := by
  rw [gc, Finset.dvd_gcd_iff]
  exact ⟨fun h i => Int.natCast_dvd.2 (h i (Finset.mem_univ i)), fun h i _ => Int.natCast_dvd.1 (h i)⟩

theorem gc_ne_zero {z : ι → ℤ} (hz : z ≠ 0) : gc z ≠ 0 := by
  intro h
  refine hz (funext fun i => ?_)
  have := dvd_gc.1 (show 0 ∣ gc z by rw [h]) i
  simpa using this

theorem sum_moebius (n : ℕ) (hn : n ≠ 0) : ∑ d ∈ n.divisors, (ArithmeticFunction.moebius d : ℝ) = if n = 1 then 1 else 0 := by
  have h1 := congrArg (fun f : ArithmeticFunction ℤ => f n) ArithmeticFunction.moebius_mul_coe_zeta
  simp only [ArithmeticFunction.coe_mul_zeta_apply, ArithmeticFunction.one_apply] at h1
  exact_mod_cast h1

/-- The number of primitive integer points in a ball. -/
noncomputable def P (ι : Type*) [Fintype ι] (R : ℝ) : Finset (ι → ℤ) := (S ι R).filter fun z => gc z = 1

theorem card_mult {R : ℝ} {d : ℕ} (hd : 0 < d) : ((S ι R).filter fun z => d ∣ gc z).card = (S ι (R / d)).card := by
  classical
  have hd' : (0 : ℝ) < d := by exact_mod_cast hd
  have h1 (z : ι → ℤ) : real (fun i => (d : ℤ) * z i) = (d : ℝ) • real z := by funext i; simp [real]
  rw [← Finset.card_image_of_injective (S ι (R / d)) (f := fun z i => (d : ℤ) * z i)]
  · congr 1
    ext z
    rw [Finset.mem_filter, Finset.mem_image]
    constructor
    · rintro ⟨hz, hdz⟩
      choose w hw using dvd_gc.1 hdz
      have hw' : z = fun i => (d : ℤ) * w i := funext hw
      refine ⟨w, mem_S.2 ⟨?_, ?_⟩, hw'.symm⟩
      · have := (mem_S.1 hz).1
        rw [hw', h1, len_smul, abs_of_pos hd'] at this
        rwa [lt_div_iff₀ hd', mul_comm]
      · rintro rfl
        exact (mem_S.1 hz).2 (by rw [hw']; funext i; simp)
    · rintro ⟨w, hw, rfl⟩
      have hw := mem_S.1 hw
      refine ⟨mem_S.2 ⟨?_, fun h => hw.2 (funext fun i => ?_)⟩, dvd_gc.2 fun i => dvd_mul_right _ _⟩
      · rw [h1, len_smul, abs_of_pos hd', mul_comm]; exact (lt_div_iff₀ hd').1 hw.1
      · have := congrFun h i
        exact (mul_eq_zero.1 this).resolve_left (by exact_mod_cast hd.ne')
  · intro a b h
    funext i
    exact mul_left_cancel₀ (by exact_mod_cast hd.ne' : (d : ℤ) ≠ 0) (congrFun h i)

theorem card_P (R : ℝ) : ((P ι R).card : ℝ) = ∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (S ι (R / d)).card := by
  classical
  obtain ⟨D, hD⟩ := exists_nat_gt R
  have h1 : ∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (S ι (R / d)).card =
      ∑ d ∈ Finset.range (D + 1), (ArithmeticFunction.moebius d : ℝ) * (S ι (R / d)).card := by
    refine tsum_eq_sum fun d hd => ?_
    rw [Finset.mem_range, not_lt] at hd
    have h2 : (0 : ℝ) < d := by exact_mod_cast (show 0 < d by omega)
    have h3 : (D : ℝ) ≤ d := by exact_mod_cast (show D ≤ d by omega)
    rw [S_empty ((div_le_one h2).2 (by linarith)), Finset.card_empty, Nat.cast_zero, mul_zero]
  have h2 (d : ℕ) : (ArithmeticFunction.moebius d : ℝ) * (S ι (R / d)).card =
      ∑ z ∈ S ι R, if d ∣ gc z then (ArithmeticFunction.moebius d : ℝ) else 0 := by
    rcases Nat.eq_zero_or_pos d with rfl | hd
    · simp
    · rw [← card_mult hd, ← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_comm]
  rw [h1, Finset.sum_congr rfl fun d _ => h2 d, Finset.sum_comm, P, Finset.card_filter]
  push_cast
  refine Finset.sum_congr rfl fun z hz => ?_
  have hz := mem_S.1 hz
  rw [← sum_moebius _ (gc_ne_zero hz.2), ← Finset.sum_filter]
  refine (Finset.sum_congr (Finset.ext fun d => ?_) fun _ _ => rfl).symm
  rw [Finset.mem_filter, Finset.mem_range, Nat.mem_divisors]
  refine ⟨fun h => ⟨h.2, gc_ne_zero hz.2⟩, fun h => ⟨?_, h.1⟩⟩
  obtain ⟨i, hi⟩ := Function.ne_iff.1 hz.2
  have h3 : (d : ℤ) ∣ |z i| := (dvd_abs _ _).2 (dvd_gc.1 h.1 i)
  have h4 : (d : ℤ) ≤ |z i| := Int.le_of_dvd (abs_pos.2 hi) h3
  have h5 : ((d : ℤ) : ℝ) ≤ ((|z i| : ℤ) : ℝ) := by exact_mod_cast h4
  rw [Int.cast_abs, Int.cast_natCast] at h5
  have h6 : (d : ℝ) < D := (h5.trans (abs_le_len (real z) i)).trans_lt (hz.1.trans hD)
  have : d < D := by exact_mod_cast h6
  omega

/-- The value `ζ(n)` as a real number. -/
noncomputable def zeta (n : ℕ) : ℝ := ∑' k : ℕ, 1 / (k : ℝ) ^ n

theorem zeta_eq {n : ℕ} (hn : 1 < n) : (zeta n : ℂ) = riemannZeta n := by
  rw [zeta_nat_eq_tsum_of_gt_one hn, zeta, Complex.ofReal_tsum]
  exact tsum_congr fun k => by push_cast; rfl

theorem zeta_pos {n : ℕ} (hn : 1 < n) : 0 < zeta n := by
  have hs := Real.summable_one_div_nat_pow.2 hn
  refine hs.tsum_pos (fun k => by positivity) 1 (by simp)

theorem moebius_sum {n : ℕ} (hn : 1 < n) : ∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (1 / (d : ℝ) ^ n) = 1 / zeta n := by
  have h1 := ArithmeticFunction.LSeries_zeta_mul_Lseries_moebius (s := (n : ℂ)) (by simpa using hn)
  rw [ArithmeticFunction.LSeries_zeta_eq_riemannZeta (by simpa using hn), ← zeta_eq hn] at h1
  have h2 : LSeries (fun d => ((ArithmeticFunction.moebius d : ℤ) : ℂ)) n =
      ((∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (1 / (d : ℝ) ^ n) : ℝ) : ℂ) := by
    rw [LSeries, Complex.ofReal_tsum]
    refine tsum_congr fun d => ?_
    rw [LSeries.term_def]
    split_ifs with h
    · subst h; simp
    · push_cast
      rw [Complex.cpow_natCast]; ring
  rw [h2, ← Complex.ofReal_mul] at h1
  have h3 : zeta n * ∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (1 / (d : ℝ) ^ n) = 1 := by exact_mod_cast h1
  rw [eq_div_iff (zeta_pos hn).ne', mul_comm]; exact h3

theorem card_P_tendsto (hn : 1 < Fintype.card ι) :
    Tendsto (fun R : ℝ => ((P ι R).card : ℝ) / R ^ Fintype.card ι) atTop (𝓝 (c ι / zeta (Fintype.card ι))) := by
  haveI : Nonempty ι := Fintype.card_pos_iff.1 (by omega)
  set n := Fintype.card ι with hnι
  have h1 : Tendsto (fun R : ℝ => ∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * ((S ι (R / d)).card / R ^ n)) atTop
      (𝓝 (∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (c ι / (d : ℝ) ^ n))) := by
    refine tendsto_tsum_of_dominated_convergence (bound := fun d : ℕ => 3 ^ n * (1 / (d : ℝ) ^ n))
      ((Real.summable_one_div_nat_pow.2 hn).mul_left _) (fun d => ?_) ?_
    · rcases Nat.eq_zero_or_pos d with rfl | hd
      · simp
      · have hd' : (0 : ℝ) < d := by exact_mod_cast hd
        refine Tendsto.const_mul _ ?_
        have h2 := (card_tendsto (ι := ι)).comp (tendsto_id.atTop_div_const hd')
        have h3 := h2.div_const ((d : ℝ) ^ n)
        refine h3.congr fun R => ?_
        simp only [Function.comp_apply, id]
        rw [div_pow, div_div, div_mul_cancel₀ _ (by positivity)]
    · filter_upwards [eventually_gt_atTop 0] with R hR d
      rcases Nat.eq_zero_or_pos d with rfl | hd
      · simp
      · have hd' : (0 : ℝ) < d := by exact_mod_cast hd
        have h2 := card_S_le (ι := ι) (div_pos hR hd')
        rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (by positivity : (0 : ℝ) ≤ (S ι (R / d)).card / R ^ n)]
        have h3 : |(ArithmeticFunction.moebius d : ℝ)| ≤ 1 := by
          have := ArithmeticFunction.abs_moebius_le_one (n := d)
          exact_mod_cast this
        refine (mul_le_mul h3 (div_le_div_of_nonneg_right h2 (by positivity)) (by positivity) zero_le_one).trans_eq ?_
        rw [one_mul, ← hnι, div_pow]; field_simp
  have h2 : ∑' d : ℕ, (ArithmeticFunction.moebius d : ℝ) * (c ι / (d : ℝ) ^ n) = c ι / zeta n := by
    rw [div_eq_mul_one_div (c ι), ← moebius_sum hn, ← tsum_mul_left]
    exact tsum_congr fun d => by ring
  rw [h2] at h1
  refine h1.congr fun R => ?_
  rw [card_P, ← tsum_div_const]
  exact tsum_congr fun d => by rw [mul_div_assoc]

/-! ### A lattice without short vectors, for a given volume -/

/-- The matrix of the lattice of all `x` with `x (i + 1) ≡ a i * x 0` modulo `p`. -/
def G {m : ℕ} (p : ℕ) (a : Fin m → ZMod p) : Matrix (Fin (m + 1)) (Fin (m + 1)) ℤ :=
  Matrix.of fun i j => Fin.cases (if j = 0 then 1 else 0)
    (fun i' => if j = 0 then ((a i').val : ℤ) else if j = i'.succ then (p : ℤ) else 0) i

theorem G_zero {m p : ℕ} (a : Fin m → ZMod p) (z : Fin (m + 1) → ℤ) : (G p a *ᵥ z) 0 = z 0 := by
  simp [G, mulVec, dotProduct]

theorem G_succ {m p : ℕ} (a : Fin m → ZMod p) (z : Fin (m + 1) → ℤ) (i : Fin m) :
    (G p a *ᵥ z) i.succ = (a i).val * z 0 + p * z i.succ := by
  simp only [G, mulVec, dotProduct, Matrix.of_apply, Fin.cases_succ]
  rw [Fin.sum_univ_succ, if_pos rfl]
  congr 1
  simp [Fin.succ_ne_zero, ite_mul]

theorem det_G {m p : ℕ} (a : Fin m → ZMod p) : (G p a).det = (p : ℤ) ^ m := by
  rw [det_succ_row_zero, Finset.sum_eq_single 0]
  · have h1 : (G p a) 0 0 = 1 := by simp [G]
    have h2 : (G p a).submatrix Fin.succ (Fin.succAbove 0) = diagonal fun _ => (p : ℤ) := by
      ext i j
      simp only [G, submatrix_apply, Matrix.of_apply, Fin.cases_succ, Fin.succAbove_zero, Fin.succ_ne_zero, if_false,
        Fin.succ_inj, diagonal_apply, eq_comm]
    rw [h1, h2, det_diagonal]; simp
  · intro j _ hj
    have : (G p a) 0 j = 0 := by simp [G, hj]
    rw [this]; simp
  · simp

theorem exists_lattice_lt {m : ℕ} (hm : 0 < m) {ρ : ℝ} (hρ : 0 < ρ) (h : c (Fin (m + 1)) * ρ ^ (m + 1) < 2 * zeta (m + 1)) :
    ∃ g : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ, g.det = 1 ∧ ∀ z : Fin (m + 1) → ℤ, z ≠ 0 → ρ ≤ len (g *ᵥ real z) := by
  classical
  set n := m + 1 with hn
  have hz := zeta_pos (n := n) (by omega)
  have hcard : Fintype.card (Fin n) = n := Fintype.card_fin n
  -- the scaling factor
  have hs (p : ℕ) (hp : 0 < p) : ∃ s : ℝ, 0 < s ∧ s ^ n = 1 / (p : ℝ) ^ m := by
    refine ⟨(1 / (p : ℝ) ^ m) ^ ((n : ℝ)⁻¹), by positivity, ?_⟩
    exact Real.rpow_inv_natCast_pow (by positivity) (by omega)
  have hlim := card_P_tendsto (ι := Fin n) (by rw [hcard]; omega)
  rw [hcard] at hlim
  have hlt : c (Fin n) / zeta n < 2 / ρ ^ n := by
    rw [div_lt_div_iff₀ hz (by positivity)]; exact h
  obtain ⟨R₀, hR₀⟩ := eventually_atTop.1 (hlim.eventually (gt_mem_nhds hlt))
  obtain ⟨p, hpge, hp⟩ := Nat.exists_infinite_primes (⌈ρ ^ n⌉₊ + ⌈(|R₀| / ρ) ^ n⌉₊ + 1)
  haveI : Fact p.Prime := ⟨hp⟩
  have hp0 : (0 : ℝ) < p := by exact_mod_cast hp.pos
  have hp1 : (1 : ℝ) ≤ p := by exact_mod_cast hp.one_lt.le
  have hpρ : ρ ^ n ≤ p := (Nat.le_ceil _).trans (by exact_mod_cast (by omega : ⌈ρ ^ n⌉₊ ≤ p))
  have hpR : (|R₀| / ρ) ^ n ≤ p := (Nat.le_ceil _).trans (by exact_mod_cast (by omega : ⌈(|R₀| / ρ) ^ n⌉₊ ≤ p))
  obtain ⟨s, hs0, hs⟩ := hs p hp.pos
  set R := ρ / s with hR
  have hR0 : 0 < R := by positivity
  have hRn : R ^ n = ρ ^ n * (p : ℝ) ^ m := by rw [hR, div_pow, hs]; field_simp
  have hRp : R ≤ p := by
    refine le_of_pow_le_pow_left₀ (show n ≠ 0 by omega) hp0.le ?_
    rw [hRn, hn, pow_succ (p : ℝ), mul_comm]
    exact mul_le_mul_of_nonneg_left hpρ (by positivity)
  have hRR : R₀ ≤ R := by
    refine (le_abs_self _).trans ?_
    refine le_of_pow_le_pow_left₀ (show n ≠ 0 by omega) hR0.le ?_
    rw [hRn]
    rw [div_pow, div_le_iff₀ (by positivity)] at hpR
    refine hpR.trans ?_
    rw [mul_comm]
    refine mul_le_mul_of_nonneg_left ?_ (by positivity)
    calc (p : ℝ) = (p : ℝ) ^ 1 := (pow_one _).symm
      _ ≤ (p : ℝ) ^ m := pow_le_pow_right₀ hp1 hm
  have hP : ((P (Fin n) R).card : ℝ) < 2 * (p : ℝ) ^ m := by
    have := hR₀ R hRR
    rw [div_lt_div_iff₀ (by positivity) (by positivity), hRn] at this
    have h2 : ((P (Fin n) R).card : ℝ) * ρ ^ n < 2 * (p : ℝ) ^ m * ρ ^ n := by linarith
    exact lt_of_mul_lt_mul_right h2 (by positivity)
  by_contra hcon
  push Not at hcon
  -- a short primitive vector in each of the lattices
  have key (a : Fin m → ZMod p) : ∃ y : Fin n → ℤ, y ∈ P (Fin n) R ∧ ((y 0 : ℤ) : ZMod p) ≠ 0 ∧
      ∀ i : Fin m, ((y i.succ : ℤ) : ZMod p) = a i * (y 0 : ℤ) := by
    have hdet : (s • (G p a).map (Int.cast : ℤ → ℝ)).det = 1 := by
      have h1 : ((G p a).map (Int.cast : ℤ → ℝ)).det = ((G p a).det : ℤ) := ((Int.castRingHom ℝ).map_det _).symm
      rw [det_smul, hcard, h1, det_G, hs]; push_cast; field_simp
    obtain ⟨z, hz0, hzl⟩ := hcon _ hdet
    rw [smul_mulVec, real_mulVec, len_smul, abs_of_pos hs0, mul_comm] at hzl
    set x := G p a *ᵥ z with hx
    have hxR : len (real x) < R := (lt_div_iff₀ hs0).2 hzl
    have hx0 : x 0 = z 0 := G_zero a z
    have hxi (i : Fin m) : x i.succ = (a i).val * z 0 + p * z i.succ := G_succ a z i
    have hxne : x ≠ 0 := by
      intro h
      have h0 : z 0 = 0 := by rw [← hx0, h]; rfl
      refine hz0 (funext fun i => Fin.cases h0 (fun j => ?_) i)
      have h1 := hxi j
      rw [h, h0, mul_zero, zero_add] at h1
      exact (mul_eq_zero.1 h1.symm).resolve_left (by exact_mod_cast hp.ne_zero)
    have hmod (i : Fin m) : ((x i.succ : ℤ) : ZMod p) = a i * (x 0 : ℤ) := by
      rw [hxi, hx0]; push_cast; rw [ZMod.natCast_self, zero_mul, add_zero, ZMod.natCast_val, ZMod.cast_id]
    have hpx : ((x 0 : ℤ) : ZMod p) ≠ 0 := by
      intro h0
      have h1 : ∀ i, (p : ℤ) ∣ x i := by
        intro i
        refine Fin.cases ?_ (fun j => ?_) i
        · exact (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 h0
        · exact (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 (by rw [hmod, h0, mul_zero])
      obtain ⟨i, hi⟩ := Function.ne_iff.1 hxne
      have h2 : (p : ℤ) ≤ |x i| := Int.le_of_dvd (abs_pos.2 hi) ((dvd_abs _ _).2 (h1 i))
      have h3 : ((p : ℤ) : ℝ) ≤ ((|x i| : ℤ) : ℝ) := by exact_mod_cast h2
      rw [Int.cast_abs, Int.cast_natCast] at h3
      have := abs_le_len (real x) i
      have h4 : |((x i : ℤ) : ℝ)| ≤ len (real x) := this
      linarith
    have hd : 0 < gc x := Nat.pos_of_ne_zero (gc_ne_zero hxne)
    have hd' : (1 : ℝ) ≤ gc x := by exact_mod_cast hd
    choose y hy using dvd_gc.1 (dvd_refl (gc x))
    have hxy : real x = (gc x : ℝ) • real y := by
      funext i; simp only [real, Pi.smul_apply, smul_eq_mul]; rw [hy i]; push_cast; rfl
    have hdp : ((gc x : ℕ) : ZMod p) ≠ 0 := by
      intro h
      apply hpx
      rw [hy 0]; push_cast; rw [h, zero_mul]
    refine ⟨y, Finset.mem_filter.2 ⟨mem_S.2 ⟨?_, ?_⟩, ?_⟩, ?_, fun i => ?_⟩
    · rw [hxy, len_smul, abs_of_pos (by linarith)] at hxR
      nlinarith [len_nonneg (real y)]
    · rintro rfl
      exact hxne (funext fun i => by rw [hy i]; simp)
    · have h1 : gc x * gc y ∣ gc x := by
        refine dvd_gc.2 fun i => ?_
        rw [hy i]; push_cast
        exact mul_dvd_mul_left _ (dvd_gc.1 (dvd_refl (gc y)) i)
      have h2 := Nat.le_of_dvd hd h1
      have h3 : gc y ≠ 0 := by
        intro h0
        rw [h0, mul_zero, zero_dvd_iff] at h1
        omega
      have h4 : gc y ≤ 1 := by
        by_contra h5
        have := Nat.mul_le_mul_left (gc x) (show 2 ≤ gc y by omega)
        omega
      omega
    · intro h
      apply hpx
      rw [hy 0]; push_cast; rw [h, mul_zero]
    · have h1 := hmod i
      rw [hy i.succ, hy 0] at h1
      push_cast at h1
      refine mul_left_cancel₀ hdp ?_
      rw [h1]; ring
  choose y hyP hy0 hyi using key
  let f : (Fin m → ZMod p) × Bool → (Fin n → ℤ) := fun x => if x.2 then y x.1 else - y x.1
  have hfP (x) : f x ∈ P (Fin n) R := by
    simp only [f]
    split_ifs
    · exact hyP _
    · have h1 := Finset.mem_filter.1 (hyP x.1)
      have h2 := mem_S.1 h1.1
      have h3 : real (-y x.1) = -real (y x.1) := by funext i; simp [real]
      refine Finset.mem_filter.2 ⟨mem_S.2 ⟨by rw [h3, len_neg]; exact h2.1, neg_ne_zero.2 h2.2⟩, ?_⟩
      rw [← h1.2, gc, gc]; simp
  have hfinj : Function.Injective f := by
    have h1 (x) : ((f x 0 : ℤ) : ZMod p) ≠ 0 ∧ ∀ i : Fin m, ((f x i.succ : ℤ) : ZMod p) = x.1 i * (f x 0 : ℤ) := by
      simp only [f]
      split_ifs
      · exact ⟨hy0 _, hyi _⟩
      · refine ⟨by rw [Pi.neg_apply, Int.cast_neg]; exact neg_ne_zero.2 (hy0 _), fun i => ?_⟩
        rw [Pi.neg_apply, Pi.neg_apply, Int.cast_neg, Int.cast_neg, hyi]; ring
    rintro ⟨a, u⟩ ⟨b, v⟩ hab
    have h2 : a = b := by
      funext i
      refine mul_right_cancel₀ (h1 (a, u)).1 ?_
      rw [← (h1 (a, u)).2 i, hab]; exact (h1 (b, v)).2 i
    subst h2
    have h3 : y a ≠ - y a := by
      intro h
      have h4 := congrFun h 0
      rw [Pi.neg_apply] at h4
      exact hy0 a (by rw [show y a 0 = 0 by omega]; simp)
    refine Prod.ext rfl ?_
    cases u <;> cases v <;> simp [f] at hab ⊢
    · exact h3 hab.symm
    · exact h3 hab
  have h1 := Finset.card_le_card_of_injOn f (s := Finset.univ) (t := P (Fin n) R) (fun x _ => hfP x) hfinj.injOn
  rw [Finset.card_univ, Fintype.card_prod, Fintype.card_fun, ZMod.card, Fintype.card_fin, Fintype.card_bool] at h1
  have h2 : ((p ^ m * 2 : ℕ) : ℝ) ≤ (P (Fin n) R).card := by exact_mod_cast h1
  push_cast at h2
  linarith

/-! ### The limit, by Mahler's theorem -/

section limit

variable [DecidableEq ι]

/-- A lattice of covolume `1` without non-zero vectors of length less than `ρ`. -/
def Cond (ρ : ℝ) (g : GL ι ℝ) : Prop :=
  |(g : Matrix ι ι ℝ).det| = 1 ∧ ∀ z : ι → ℤ, z ≠ 0 → ρ ≤ len ((g : Matrix ι ι ℝ) *ᵥ real z)

theorem Cond.smul {ρ : ℝ} {g : GL ι ℝ} (h : Cond ρ g) {γ : GL ι ℝ} (hγ : γ ∈ Γ ι) : Cond ρ (g * γ) := by
  obtain ⟨γ, rfl⟩ := hγ
  have hγ : ((GeneralLinearGroup.map (Int.castRingHom ℝ) γ : GL ι ℝ) : Matrix ι ι ℝ) = (γ : Matrix ι ι ℤ).map (Int.cast : ℤ → ℝ) := rfl
  refine ⟨?_, fun z hz => ?_⟩
  · rw [Units.val_mul, det_mul, hγ]
    have h1 : ((γ : Matrix ι ι ℤ).map (Int.cast : ℤ → ℝ)).det = ((γ : Matrix ι ι ℤ).det : ℤ) :=
      ((Int.castRingHom ℝ).map_det _).symm
    have h2 : |(γ : Matrix ι ι ℤ).det| = 1 := Int.isUnit_iff_abs_eq.1 ((isUnit_iff_isUnit_det _).1 γ.isUnit)
    rw [h1, abs_mul, ← Int.cast_abs, h2, Int.cast_one, mul_one]
    exact h.1
  · rw [Units.val_mul, hγ, ← mulVec_mulVec, real_mulVec]
    refine h.2 _ fun h0 => hz ?_
    have := congrArg (fun v => ((γ⁻¹ : GL ι ℤ) : Matrix ι ι ℤ) *ᵥ v) h0
    simpa [mulVec_mulVec, ← Units.val_mul] using this

theorem cond_iff {ρ : ℝ} {g h : GL ι ℝ} (hgh : (g : Lattices ι) = h) : Cond ρ g ↔ Cond ρ h := by
  rw [QuotientGroup.eq] at hgh
  constructor
  · intro hg; have := hg.smul hgh; rwa [mul_inv_cancel_left] at this
  · intro hh; have := hh.smul (inv_mem hgh); rwa [_root_.mul_inv_rev, inv_inv, mul_inv_cancel_left] at this

/-- The set of these lattices. -/
def F (ρ : ℝ) : Set (Lattices ι) := {x | ∀ g : GL ι ℝ, (g : Lattices ι) = x → Cond ρ g}

theorem isClosed_F (ρ : ℝ) : IsClosed (F (ι := ι) ρ) := by
  rw [← (QuotientGroup.isQuotientMap_mk (Γ ι)).isClosed_preimage]
  have h1 : (QuotientGroup.mk : GL ι ℝ → Lattices ι) ⁻¹' F ρ = {g | Cond ρ g} := by
    ext g
    exact ⟨fun h => h g rfl, fun h g' hg' => (cond_iff hg').2 h⟩
  rw [h1]
  have h2 : Continuous fun g : GL ι ℝ => (g : Matrix ι ι ℝ) := Units.continuous_val
  refine IsClosed.and (isClosed_eq h2.matrix_det.abs continuous_const) ?_
  have h3 : {g : GL ι ℝ | ∀ z : ι → ℤ, z ≠ 0 → ρ ≤ len ((g : Matrix ι ι ℝ) *ᵥ real z)} =
      ⋂ (z : ι → ℤ) (_ : z ≠ 0), {g : GL ι ℝ | ρ ≤ len ((g : Matrix ι ι ℝ) *ᵥ real z)} := by
    ext g; simp
  rw [h3]
  exact isClosed_iInter fun z => isClosed_iInter fun _ =>
    isClosed_le continuous_const (continuous_len.comp (h2.matrix_mulVec continuous_const))

theorem isCompact_F [Nonempty ι] {ρ : ℝ} (hρ : 0 < ρ) : IsCompact (F (ι := ι) ρ) := by
  have h0 : (0 : ℝ) < Fintype.card ι := by exact_mod_cast Fintype.card_pos
  refine (isCompact_Y (ι := ι) 1 (div_pos hρ h0)).of_isClosed_subset (isClosed_F ρ) fun x hx g hg => ?_
  refine ⟨(hx g hg).1.le, fun z hz => ?_⟩
  rw [div_le_iff₀ h0, mul_comm]
  exact ((hx g hg).2 z hz).trans (len_le _)

end limit

theorem exists_lattice {m : ℕ} (hm : 0 < m) {ρ : ℝ} (hρ : 0 < ρ) (h : c (Fin (m + 1)) * ρ ^ (m + 1) = 2 * zeta (m + 1)) :
    ∃ g : GL (Fin (m + 1)) ℝ, Cond ρ g := by
  let r : ℕ → ℝ := fun k => ρ * (1 - 1 / ((k : ℝ) + 2))
  have hr1 (k : ℕ) : 0 < 1 - 1 / ((k : ℝ) + 2) := by
    rw [sub_pos, div_lt_one (by positivity)]; linarith [(Nat.cast_nonneg k : (0 : ℝ) ≤ k)]
  have hr0 (k) : 0 < r k := mul_pos hρ (hr1 k)
  have hrlt (k) : r k < ρ := by
    have : 0 < 1 / ((k : ℝ) + 2) := by positivity
    change ρ * _ < ρ
    nlinarith
  have hrmono (k) : r k ≤ r (k + 1) := by
    refine mul_le_mul_of_nonneg_left (sub_le_sub_left ?_ _) hρ.le
    push_cast
    exact one_div_le_one_div_of_le (by positivity) (by linarith)
  have hlim : Tendsto r atTop (𝓝 ρ) := by
    have h1 : Tendsto (fun k : ℕ => 1 / ((k : ℝ) + 2)) atTop (𝓝 0) :=
      (tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop).const_div_atTop 1
    have := (h1.const_sub 1).const_mul ρ
    rwa [sub_zero, mul_one] at this
  obtain ⟨x, hx⟩ := IsCompact.nonempty_iInter_of_sequence_nonempty_isCompact_isClosed (fun k => F (ι := Fin (m + 1)) (r k))
    (fun k x hx g hg => ⟨(hx g hg).1, fun z hz => (hrmono k).trans ((hx g hg).2 z hz)⟩)
    (fun k => by
      have h1 : c (Fin (m + 1)) * r k ^ (m + 1) < 2 * zeta (m + 1) := by
        rw [← h]
        exact mul_lt_mul_of_pos_left (pow_lt_pow_left₀ (hrlt k) (hr0 k).le (by omega)) c_pos
      obtain ⟨g, hg1, hg⟩ := exists_lattice_lt hm (hr0 k) h1
      let g' : GL (Fin (m + 1)) ℝ := GeneralLinearGroup.mkOfDetNeZero g (by rw [hg1]; exact one_ne_zero)
      have hg' : Cond (r k) g' := ⟨by change |g.det| = 1; rw [hg1, abs_one], hg⟩
      exact ⟨(g' : Lattices _), fun g₁ h₁ => (cond_iff h₁).2 hg'⟩)
    (isCompact_F (hr0 0)) fun k => isClosed_F _
  obtain ⟨g, rfl⟩ := QuotientGroup.mk_surjective x
  have h1 (k) := Set.mem_iInter.1 hx k g rfl
  exact ⟨g, (h1 0).1, fun z hz => le_of_tendsto' hlim fun k => (h1 k).2 z hz⟩

/-! ### Lattice packings of balls -/

/-- The balls of radius `r` around the points of `L` are pairwise disjoint. -/
def IsPacking {n : ℕ} (L : Submodule ℤ (EuclideanSpace ℝ (Fin n))) (r : ℝ) : Prop :=
  ∀ x ∈ L, ∀ y ∈ L, x ≠ y → Disjoint (Metric.ball x r) (Metric.ball y r)

/-- The density of the packing by the balls of radius `r` around the points of the lattice `L`: the volume of a ball
divided by the covolume of the lattice. -/
noncomputable def density {n : ℕ} (L : Submodule ℤ (EuclideanSpace ℝ (Fin n))) (r : ℝ) : ℝ :=
  volume.real (Metric.ball (0 : EuclideanSpace ℝ (Fin n)) r) / ZLattice.covolume L

/-- Q6867867, **Minkowski–Hlawka theorem**: for every `n > 1` there is a lattice `L` in the Euclidean space `ℝ ^ n`
(the `ℤ`-span of a basis) and a radius `r > 0` such that the balls of radius `r` around the points of `L` are pairwise
disjoint and this packing has density at least `ζ(n) / 2 ^ (n - 1)`. -/
theorem minkowski_hlawka (n : ℕ) (hn : 1 < n) : ∃ (b : Module.Basis (Fin n) ℝ (EuclideanSpace ℝ (Fin n))) (r : ℝ), 0 < r ∧
    IsPacking (Submodule.span ℤ (Set.range b)) r ∧
    (riemannZeta n).re / 2 ^ (n - 1) ≤ density (Submodule.span ℤ (Set.range b)) r := by
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  set n := m + 1 with hnm
  have hz := zeta_pos hn
  have hc : 0 < c (Fin n) := c_pos
  obtain ⟨ρ, hρ, hρn⟩ : ∃ ρ : ℝ, 0 < ρ ∧ ρ ^ n = 2 * zeta n / c (Fin n) :=
    ⟨(2 * zeta n / c (Fin n)) ^ ((n : ℝ)⁻¹), by positivity, Real.rpow_inv_natCast_pow (by positivity) (by omega)⟩
  obtain ⟨g, hg1, hg⟩ := exists_lattice (m := m) (by omega) hρ (by rw [hρn]; exact mul_div_cancel₀ _ hc.ne')
  have hgdet : IsUnit (g : Matrix (Fin n) (Fin n) ℝ).det := (isUnit_iff_isUnit_det _).1 g.isUnit
  let b₀ := (EuclideanSpace.basisFun (Fin n) ℝ).toBasis
  let e : (Fin n → ℝ) ≃ₗ[ℝ] EuclideanSpace ℝ (Fin n) := (WithLp.linearEquiv 2 ℝ (Fin n → ℝ)).symm
  let b : Module.Basis (Fin n) ℝ (EuclideanSpace ℝ (Fin n)) :=
    ((Pi.basisFun ℝ (Fin n)).map (Matrix.toLinearEquiv (Pi.basisFun ℝ (Fin n)) _ hgdet)).map e
  have hb (i) : b i = e ((g : Matrix (Fin n) (Fin n) ℝ) *ᵥ Pi.single i 1) := by
    simp [b, Matrix.toLin_eq_toLin']
  have hmem (x) (hx : x ∈ Submodule.span ℤ (Set.range b)) : ∃ z : Fin n → ℤ, x = e ((g : Matrix (Fin n) (Fin n) ℝ) *ᵥ real z) := by
    obtain ⟨z, rfl⟩ := (Submodule.mem_span_range_iff_exists_fun ℤ).1 hx
    refine ⟨z, ?_⟩
    have h1 : real z = ∑ i, (z i : ℝ) • (Pi.single i 1 : Fin n → ℝ) := by
      funext j; simp [real, Finset.sum_apply, Pi.single_apply]
    rw [h1, mulVec_sum, map_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [hb, mulVec_smul, map_smul, Int.cast_smul_eq_zsmul]
  refine ⟨b, ρ / 2, by positivity, ?_, ?_⟩
  · intro x hx y hy hxy
    refine Metric.ball_disjoint_ball ?_
    obtain ⟨z, hz⟩ := hmem _ (sub_mem hx hy)
    rw [dist_eq_norm, hz, add_halves]
    refine hg z ?_
    rintro rfl
    have h0 : (real (0 : Fin n → ℤ)) = 0 := by funext i; simp [real]
    rw [h0, mulVec_zero, map_zero, sub_eq_zero] at hz
    exact hxy hz
  · have hcov : ZLattice.covolume (Submodule.span ℤ (Set.range b)) = 1 := by
      rw [ZLattice.covolume_eq_measure_fundamentalDomain _ _ (ZSpan.isAddFundamentalDomain b volume),
        ZSpan.measureReal_fundamentalDomain b volume b₀]
      have h1 : volume.real (ZSpan.fundamentalDomain b₀) = 1 := by
        rw [measureReal_def, measure_congr (ZSpan.fundamentalDomain_ae_parallelepiped b₀ volume)]
        have := (EuclideanSpace.basisFun (Fin n) ℝ).volume_parallelepiped
        simp only [b₀, OrthonormalBasis.coe_toBasis, this, ENNReal.toReal_one]
      have h2 : b₀.det b = (g : Matrix (Fin n) (Fin n) ℝ).det := by
        rw [Module.Basis.det_apply]
        congr 1
        ext i j
        rw [Module.Basis.toMatrix_apply, hb]
        simp [b₀, e]
      rw [h1, h2, hg1, mul_one]
    have hball : volume.real (Metric.ball (0 : EuclideanSpace ℝ (Fin n)) (ρ / 2)) = (ρ / 2) ^ n * c (Fin n) := by
      rw [c_eq, measureReal_def, Measure.addHaar_ball _ _ (by positivity), ENNReal.toReal_mul, finrank_euclideanSpace_fin,
        ENNReal.toReal_ofReal (by positivity), measureReal_def]
    rw [density, hcov, div_one, hball, ← zeta_eq hn, Complex.ofReal_re, div_pow, hρn]
    have h2 : (2 : ℝ) ^ n = 2 ^ (n - 1) * 2 := by rw [← pow_succ]; congr 1
    refine le_of_eq ?_
    rw [h2]
    field_simp

end Thousand.Number3MinkowskiHlawka
