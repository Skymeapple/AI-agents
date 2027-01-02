import Mathlib.MeasureTheory.Measure.Prokhorov
import Mathlib.MeasureTheory.Measure.HasOuterApproxClosed
import Mathlib.Probability.Moments.MGFAnalytic
import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.Analysis.Calculus.IteratedDeriv.Lemmas
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.Pow.Continuity

/-! # Bernstein's theorem on completely monotone functions

The sequences `k ↦ f (k / m)` are completely monotone, hence moment sequences of measures on `[0, 1]` (Hausdorff); these
measures are all images of one measure, by uniqueness in the moment problem. -/

open MeasureTheory Filter Topology Set Polynomial
open scoped ContDiff NNReal ENNReal BoundedContinuousFunction

namespace Thousand.BernsteinMonotone

/-! ## The Hausdorff moment problem -/

/-- The unit interval. -/
abbrev I := Icc (0 : ℝ) 1

/-- The shift of sequences. -/
def S : (ℕ → ℝ) →ₗ[ℝ] (ℕ → ℝ) where
  toFun a k := a (k + 1)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The difference operator `(D a) k = a k - a (k + 1)`. -/
def D : (ℕ → ℝ) →ₗ[ℝ] (ℕ → ℝ) := 1 - S

lemma D_apply (a : ℕ → ℝ) (k : ℕ) : D a k = a k - a (k + 1) := rfl

lemma S_pow (a : ℕ → ℝ) (m : ℕ) : ∀ k, (S ^ m) a k = a (k + m) := by
  induction m with
  | zero => intro k; rfl
  | succ m ih =>
    intro k
    rw [pow_succ']
    change (S ^ m) a (k + 1) = _
    rw [ih]; congr 1; ring

/-- The binomial theorem for `1 = S + D`. -/
lemma binomial (a : ℕ → ℝ) (M k : ℕ) :
    a k = ∑ i ∈ Finset.range (M + 1), (M.choose i : ℝ) * (D ^ (M - i)) a (k + i) := by
  have hc : Commute S D := (Commute.one_right S).sub_right (Commute.refl S)
  have h := hc.add_pow M
  have h1 : S + D = 1 := by simp [D]
  rw [h1, one_pow] at h
  have h2 := congrFun (LinearMap.congr_fun h a) k
  rw [LinearMap.sum_apply, Finset.sum_apply] at h2
  refine h2.trans (Finset.sum_congr rfl fun i _ => ?_)
  have h3 : (S ^ i * D ^ (M - i) * (M.choose i : Module.End ℝ (ℕ → ℝ))) a = (M.choose i : ℝ) • (S ^ i) ((D ^ (M - i)) a) := by
    have : ((M.choose i : Module.End ℝ (ℕ → ℝ))) a = (M.choose i : ℝ) • a := by
      rw [Module.End.natCast_apply, Nat.cast_smul_eq_nsmul]
    change (S ^ i) ((D ^ (M - i)) (((M.choose i : Module.End ℝ (ℕ → ℝ))) a)) = _
    rw [this, map_smul, map_smul]
  rw [h3, Pi.smul_apply, smul_eq_mul, S_pow]

/-- The weights of the approximating measures. -/
noncomputable def w (a : ℕ → ℝ) (N j : ℕ) : ℝ := (N.choose j : ℝ) * (D ^ (N - j)) a j

/-- The factorial moments of the weights. -/
lemma factorial_moment (a : ℕ → ℝ) {N k : ℕ} (hk : k ≤ N) :
    ∑ j ∈ Finset.range (N + 1), (j.choose k : ℝ) * w a N j = (N.choose k : ℝ) * a k := by
  obtain ⟨M, rfl⟩ := Nat.exists_eq_add_of_le hk
  rw [show k + M + 1 = k + (M + 1) by ring, Finset.sum_range_add, binomial a M k, Finset.mul_sum]
  rw [Finset.sum_eq_zero fun j hj => by rw [Nat.choose_eq_zero_of_lt (Finset.mem_range.1 hj)]; simp, zero_add]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h1 := Nat.choose_mul (n := k + M) (k := k + i) (s := k) (Nat.le_add_right _ _)
  rw [Nat.add_sub_cancel_left, Nat.add_sub_cancel_left] at h1
  have h2 : ((k + M).choose (k + i) : ℝ) * ((k + i).choose k : ℝ) = ((k + M).choose k : ℝ) * (M.choose i : ℝ) := by
    exact_mod_cast h1
  rw [w, show k + M - (k + i) = M - i by omega, ← mul_assoc, mul_comm ((k + i).choose k : ℝ), h2, mul_assoc]

/-- The ratio of binomial coefficients is close to a power. -/
lemma ratio (N j : ℕ) (hj : j ≤ N) : ∀ k : ℕ, k < N →
    |(j.choose k : ℝ) / N.choose k - ((j : ℝ) / N) ^ k| ≤ (k : ℝ) * k / (N - k : ℝ) := by
  intro k
  induction k with
  | zero => intro _; simp
  | succ k ih =>
    intro hk
    have ih := ih (by omega)
    have hkN : (0 : ℝ) < N - k := sub_pos.2 (by exact_mod_cast (show k < N by omega))
    have hkN' : (0 : ℝ) < N - (k + 1 : ℕ) := sub_pos.2 (by exact_mod_cast hk)
    have hN : (0 : ℝ) < N := by exact_mod_cast (show 0 < N by omega)
    have hjN : (j : ℝ) ≤ N := by exact_mod_cast hj
    have hj0 : (0 : ℝ) ≤ j := Nat.cast_nonneg j
    have hk0 : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    have hrec : ∀ n : ℕ, (n.choose (k + 1) : ℝ) = n.choose k * ((n - k : ℕ) : ℝ) / (k + 1) := fun n => by
      rw [eq_div_iff (by positivity)]; exact_mod_cast Nat.choose_succ_right_eq n k
    have hNk : ((N - k : ℕ) : ℝ) = N - k := by rw [Nat.cast_sub (by omega)]
    have hCpos : (0 : ℝ) < N.choose k := by exact_mod_cast Nat.choose_pos (by omega)
    set r : ℝ := ((j - k : ℕ) : ℝ) / (N - k) with hr
    have h1 : (j.choose (k + 1) : ℝ) / N.choose (k + 1) = (j.choose k : ℝ) / N.choose k * r := by
      rw [hrec, hrec, hNk, hr]; field_simp
    have h2 : |r - (j : ℝ) / N| ≤ k / (N - k) := by
      rcases le_total k j with h | h
      · rw [hr, Nat.cast_sub h, div_sub_div _ _ hkN.ne' hN.ne', abs_le]
        constructor
        · rw [← neg_div, div_le_div_iff₀ hkN (by positivity)]
          nlinarith [mul_nonneg hk0 hj0, mul_nonneg hkN.le (mul_nonneg hk0 hj0)]
        · rw [div_le_div_iff₀ (by positivity) hkN]
          nlinarith [mul_nonneg hk0 (sub_nonneg.2 hjN), mul_nonneg hkN.le (mul_nonneg hk0 (sub_nonneg.2 hjN)),
            mul_nonneg hk0 hN.le, mul_nonneg hkN.le (mul_nonneg hk0 hN.le)]
      · have h3 : (j : ℝ) ≤ k := by exact_mod_cast h
        rw [hr, Nat.sub_eq_zero_of_le h, Nat.cast_zero, zero_div, zero_sub, abs_neg, abs_of_nonneg (by positivity)]
        exact div_le_div₀ hk0 h3 hkN (by linarith)
    have hq0 : 0 ≤ (j.choose k : ℝ) / N.choose k := by positivity
    have hq1 : (j.choose k : ℝ) / N.choose k ≤ 1 :=
      (div_le_one hCpos).2 (by exact_mod_cast Nat.choose_le_choose k hj)
    have hjN0 : 0 ≤ (j : ℝ) / N := by positivity
    have hjN1 : (j : ℝ) / N ≤ 1 := (div_le_one hN).2 hjN
    rw [h1, pow_succ]
    have e : (j.choose k : ℝ) / N.choose k * r - ((j : ℝ) / N) ^ k * (j / N) =
        (j.choose k : ℝ) / N.choose k * (r - j / N) + ((j.choose k : ℝ) / N.choose k - ((j : ℝ) / N) ^ k) * (j / N) := by ring
    rw [e]
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_mul, abs_of_nonneg hq0, abs_of_nonneg hjN0]
    have h4 : (k : ℝ) / (N - k) + k * k / (N - k) ≤ ((k + 1 : ℕ) : ℝ) * (k + 1 : ℕ) / (N - (k + 1 : ℕ)) := by
      rw [← add_div]
      refine div_le_div₀ (by positivity) ?_ hkN' ?_
      · push_cast; nlinarith
      · push_cast; linarith
    refine le_trans (add_le_add ?_ ?_) h4
    · exact (mul_le_of_le_one_left (abs_nonneg _) hq1).trans h2
    · exact (mul_le_of_le_one_right (abs_nonneg _) hjN1).trans ih

/-- **Hausdorff's theorem**: a completely monotone sequence is the moment sequence of a finite measure on `[0, 1]`. -/
theorem hausdorff {a : ℕ → ℝ} (ha : ∀ n k, 0 ≤ (D ^ n) a k) :
    ∃ μ : FiniteMeasure I, ∀ k : ℕ, ∫ x : I, (x : ℝ) ^ k ∂(μ : Measure I) = a k := by
  have hw : ∀ N j, 0 ≤ w a N j := fun N j => mul_nonneg (Nat.cast_nonneg _) (ha _ _)
  have hsum : ∀ N, ∑ j ∈ Finset.range (N + 1), w a N j = a 0 := fun N => by
    have := factorial_moment a (Nat.zero_le N)
    simpa using this
  let pt : ℕ → ℕ → I := fun N j => projIcc 0 1 zero_le_one ((j : ℝ) / N)
  have hpt : ∀ N j, j ∈ Finset.range (N + 1) → ((pt N j : I) : ℝ) = (j : ℝ) / N := fun N j hj => by
    have hj : (j : ℝ) ≤ N := by exact_mod_cast Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)
    exact congrArg Subtype.val (projIcc_of_mem zero_le_one ⟨by positivity, div_le_one_of_le₀ hj (Nat.cast_nonneg _)⟩)
  let m : ℕ → Measure I := fun N => ∑ j ∈ Finset.range (N + 1), ENNReal.ofReal (w a N j) • Measure.dirac (pt N j)
  have hm : ∀ N, m N univ = ENNReal.ofReal (a 0) := fun N => by
    rw [show m N univ = ∑ j ∈ Finset.range (N + 1), (ENNReal.ofReal (w a N j) • Measure.dirac (pt N j)) univ from
      Measure.finsetSum_apply _ _ _, ← hsum N, ENNReal.ofReal_sum_of_nonneg fun j _ => hw N j]
    simp
  haveI : ∀ N, IsFiniteMeasure (m N) := fun N => ⟨by rw [hm]; exact ENNReal.ofReal_lt_top⟩
  have hint : ∀ N (g : I → ℝ), ∫ x, g x ∂(m N) = ∑ j ∈ Finset.range (N + 1), w a N j * g (pt N j) := fun N g => by
    rw [integral_finsetSum_measure fun j _ => (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [integral_smul_measure, integral_dirac, ENNReal.toReal_ofReal (hw N j), smul_eq_mul]
  let μ : ℕ → FiniteMeasure I := fun N => ⟨m N, inferInstance⟩
  have hK := isCompact_setOfPred_finiteMeasure_eq_of_compactSpace I (a 0).toNNReal
  let U : Ultrafilter ℕ := Ultrafilter.of atTop
  obtain ⟨μ₀, -, hμ₀⟩ := hK.ultrafilter_le_nhds (U.map μ) (by
    refine le_principal_iff.2 (Filter.mem_map.2 (Eventually.of_forall fun N => ?_))
    change (m N univ).toNNReal = _
    rw [hm]; rfl)
  have hμ₀ : Tendsto μ U (𝓝 μ₀) := hμ₀
  refine ⟨μ₀, fun k => ?_⟩
  have h1 := FiniteMeasure.tendsto_iff_forall_integral_tendsto.1 hμ₀
    (BoundedContinuousFunction.mkOfCompact ⟨fun x : I => (x : ℝ) ^ k, by fun_prop⟩)
  refine tendsto_nhds_unique h1 (Tendsto.mono_left ?_ (Ultrafilter.of_le atTop))
  -- the moments of the approximating measures converge
  have ha0 : 0 ≤ a 0 := ha 0 0
  have h2 : Tendsto (fun N : ℕ => a 0 * ((k : ℝ) * k / (N - k : ℝ))) atTop (𝓝 0) := by
    have h3 : Tendsto (fun N : ℕ => ((N : ℝ) - k)) atTop atTop :=
      tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
    simpa using (h3.const_div_atTop ((k : ℝ) * k)).const_mul (a 0)
  rw [tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ h2
  filter_upwards [eventually_gt_atTop k] with N hN
  change ‖(∫ x : I, (x : ℝ) ^ k ∂(m N)) - a k‖ ≤ _
  have hCpos : (0 : ℝ) < N.choose k := by exact_mod_cast Nat.choose_pos hN.le
  have h3 : a k = ∑ j ∈ Finset.range (N + 1), w a N j * ((j.choose k : ℝ) / N.choose k) := by
    have h4 := factorial_moment a hN.le
    rw [← mul_right_inj' hCpos.ne', ← h4, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    field_simp
  rw [hint, h3, ← Finset.sum_sub_distrib, ← hsum N, Finset.sum_mul]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun j hj => ?_)
  rw [hpt N j hj, ← mul_sub, norm_mul, Real.norm_of_nonneg (hw N j), norm_sub_rev]
  exact mul_le_mul_of_nonneg_left (ratio N j (Nat.lt_succ_iff.1 (Finset.mem_range.1 hj)) k hN) (hw N j)

/-- Uniqueness in the moment problem on `[0, 1]`. -/
lemma moments_unique {μ ν : Measure I} [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (h : ∀ k : ℕ, ∫ x : I, (x : ℝ) ^ k ∂μ = ∫ x : I, (x : ℝ) ^ k ∂ν) : μ = ν := by
  have hi : ∀ (ρ : Measure I) [IsFiniteMeasure ρ] (g : C(I, ℝ)), Integrable g ρ := fun ρ _ g =>
    (BoundedContinuousFunction.mkOfCompact g).integrable ρ
  have hc : ∀ (ρ : Measure I) [IsFiniteMeasure ρ], Continuous fun g : C(I, ℝ) => ∫ x, g x ∂ρ := fun ρ _ => by
    refine (LipschitzWith.of_dist_le_mul (K := (ρ.real univ).toNNReal) fun g g' => ?_).continuous
    rw [dist_eq_norm, ← integral_sub (hi ρ g) (hi ρ g'), Real.coe_toNNReal _ measureReal_nonneg, mul_comm]
    exact norm_integral_le_of_norm_le_const (Eventually.of_forall fun x => by
      rw [← dist_eq_norm]; exact ContinuousMap.dist_apply_le_dist x)
  have hpoly : ∀ g ∈ polynomialFunctions I, ∫ x, g x ∂μ = ∫ x, g x ∂ν := by
    intro g hg
    obtain ⟨p, -, rfl⟩ := hg
    have e : ∀ x : I, (Polynomial.toContinuousMapOnAlgHom I p) x = ∑ i ∈ Finset.range (p.natDegree + 1), p.coeff i * (x : ℝ) ^ i :=
      fun x => Polynomial.eval_eq_sum_range _
    have hpi : ∀ (ρ : Measure I) [IsFiniteMeasure ρ] (i : ℕ), Integrable (fun x : I => p.coeff i * (x : ℝ) ^ i) ρ := fun ρ _ i =>
      (hi ρ ⟨fun x : I => (x : ℝ) ^ i, by fun_prop⟩).const_mul _
    change ∫ x, (Polynomial.toContinuousMapOnAlgHom I p) x ∂μ = ∫ x, (Polynomial.toContinuousMapOnAlgHom I p) x ∂ν
    simp only [e]
    rw [integral_finsetSum _ fun i _ => hpi μ i, integral_finsetSum _ fun i _ => hpi ν i]
    exact Finset.sum_congr rfl fun i _ => by rw [integral_const_mul, integral_const_mul, h]
  have hall : ∀ g : C(I, ℝ), ∫ x, g x ∂μ = ∫ x, g x ∂ν := by
    intro g
    have h1 : g ∈ closure (polynomialFunctions I : Set C(I, ℝ)) := by
      have h2 : g ∈ (polynomialFunctions I).topologicalClosure := by
        rw [polynomialFunctions.topologicalClosure]; trivial
      exact h2
    exact closure_minimal (fun g hg => hpoly g hg) (isClosed_eq (hc μ) (hc ν)) h1
  exact ext_of_forall_integral_eq_of_IsFiniteMeasure fun g => hall g.toContinuousMap

/-! ## Completely monotone functions -/

/-- The derivatives of `f` on `(0, ∞)` exist and alternate in sign: `(-1)ⁿ f⁽ⁿ⁾ ≥ 0`. -/
structure IsCM (f : ℝ → ℝ) : Prop where
  smooth : ContDiffOn ℝ ∞ f (Ioi 0)
  sign : ∀ (n : ℕ) (t : ℝ), 0 < t → 0 ≤ (-1) ^ n * iteratedDeriv n f t

lemma IsCM.contDiffAt {f : ℝ → ℝ} (hf : IsCM f) {t : ℝ} (ht : 0 < t) : ContDiffAt ℝ ∞ f t :=
  hf.smooth.contDiffAt (Ioi_mem_nhds ht)

lemma IsCM.sub_shift {f : ℝ → ℝ} (hf : IsCM f) {h : ℝ} (hh : 0 ≤ h) : IsCM fun t => f t - f (t + h) := by
  have hs : ∀ t, 0 < t → ContDiffAt ℝ ∞ (fun t => f (t + h)) t := fun t ht =>
    ContDiffAt.comp (f := fun t => t + h) t (hf.contDiffAt (by positivity)) (by fun_prop)
  refine ⟨fun t ht => ((hf.contDiffAt ht).sub (hs t ht)).contDiffWithinAt, fun n t ht => ?_⟩
  rw [iteratedDeriv_fun_sub ((hf.contDiffAt ht).of_le (by exact_mod_cast le_top)) ((hs t ht).of_le (by exact_mod_cast le_top)),
    iteratedDeriv_comp_add_const, mul_sub, sub_nonneg]
  have hd : ∀ s, 0 < s → HasDerivAt (fun s => (-1) ^ n * iteratedDeriv n f s) ((-1) ^ n * iteratedDeriv (n + 1) f s) s := by
    intro s hs
    have h1 : DifferentiableAt ℝ (iteratedDeriv n f) s := by
      have h2 := (hf.contDiffAt hs).contDiffWithinAt.differentiableWithinAt_iteratedDerivWithin (s := univ) (m := n)
        (by exact_mod_cast WithTop.coe_lt_top n) (by rw [insert_eq_of_mem (mem_univ s)]; exact uniqueDiffOn_univ)
      rwa [iteratedDerivWithin_univ, differentiableWithinAt_univ] at h2
    rw [iteratedDeriv_succ]
    exact h1.hasDerivAt.const_mul _
  have hanti : AntitoneOn (fun s => (-1) ^ n * iteratedDeriv n f s) (Ioi 0) := by
    refine antitoneOn_of_deriv_nonpos (convex_Ioi 0) (fun s hs => (hd s hs).continuousAt.continuousWithinAt)
      (fun s hs => ((hd s (interior_subset hs)).differentiableAt).differentiableWithinAt) fun s hs => ?_
    rw [(hd s (interior_subset hs)).deriv]
    have := hf.sign (n + 1) s (interior_subset hs)
    rw [pow_succ] at this; linarith
  exact hanti ht (show 0 < t + h by positivity) (by linarith)

lemma D_pow_succ (a : ℕ → ℝ) (n k : ℕ) : (D ^ (n + 1)) a k = (D ^ n) (D a) k := by rw [pow_succ]; rfl

/-- The values of a completely monotone function on an arithmetic progression are a completely monotone sequence. -/
lemma IsCM.sequence {h : ℝ} (hh : 0 ≤ h) (n : ℕ) : ∀ {f : ℝ → ℝ}, IsCM f → ∀ {δ : ℝ}, 0 < δ → ∀ k : ℕ,
    0 ≤ (D ^ n) (fun k => f (δ + k * h)) k := by
  induction n with
  | zero => intro f hf δ hδ k; simpa using hf.sign 0 (δ + k * h) (by positivity)
  | succ n ih =>
    intro f hf δ hδ k
    rw [D_pow_succ]
    have e : D (fun k : ℕ => f (δ + k * h)) = fun k : ℕ => (fun t => f t - f (t + h)) (δ + k * h) := by
      funext k
      rw [D_apply]; simp only; congr 2; push_cast; ring
    rw [e]; exact ih (hf.sub_shift hh) hδ k

lemma tendsto_D_pow (n : ℕ) : ∀ {a : ℝ → ℕ → ℝ} {b : ℕ → ℝ} {l : Filter ℝ}, (∀ k, Tendsto (fun δ => a δ k) l (𝓝 (b k))) →
    ∀ k, Tendsto (fun δ => (D ^ n) (a δ) k) l (𝓝 ((D ^ n) b k)) := by
  induction n with
  | zero => intro a b l h k; exact h k
  | succ n ih =>
    intro a b l h k
    simp only [D_pow_succ]
    exact ih (fun k => (h k).sub (h (k + 1))) k

/-- The Laplace transform of a finite measure on `[0, ∞)` is completely monotone. -/
lemma isCM_laplace {μ : Measure ℝ} [IsFiniteMeasure μ] (hμ : μ (Iio 0) = 0) : IsCM fun t => ∫ x, Real.exp (-(t * x)) ∂μ := by
  have hae : ∀ᵐ x ∂μ, 0 ≤ x := by
    rw [ae_iff]; simp only [not_le]; exact hμ
  have e : (fun t => ∫ x, Real.exp (-(t * x)) ∂μ) = ProbabilityTheory.mgf (fun x : ℝ => -x) μ := by
    funext t; simp [ProbabilityTheory.mgf]
  have hset : ∀ t : ℝ, 0 < t → t ∈ interior (ProbabilityTheory.integrableExpSet (fun x : ℝ => -x) μ) := by
    intro t ht
    refine mem_interior.2 ⟨Ioi 0, fun s hs => ?_, isOpen_Ioi, ht⟩
    have hs : 0 < s := hs
    refine Integrable.of_bound (by fun_prop : Continuous fun x : ℝ => Real.exp (s * -x)).aestronglyMeasurable 1 ?_
    filter_upwards [hae] with x hx
    rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff]
    nlinarith
  rw [e]
  refine ⟨fun t ht => (ProbabilityTheory.analyticAt_mgf (hset t ht)).contDiffAt.contDiffWithinAt, fun n t ht => ?_⟩
  rw [ProbabilityTheory.iteratedDeriv_mgf (hset t ht), ← integral_const_mul]
  refine integral_nonneg_of_ae ?_
  filter_upwards [hae] with x hx
  have : (-1 : ℝ) ^ n * ((-x) ^ n * Real.exp (t * -x)) = x ^ n * Real.exp (t * -x) := by
    rw [← mul_assoc, ← mul_pow]; simp
  change 0 ≤ (-1 : ℝ) ^ n * ((-x) ^ n * Real.exp (t * -x))
  rw [this]; positivity

/-- Integrals of powers depend continuously on the exponent. -/
lemma continuousOn_rpow (ν : Measure I) [IsFiniteMeasure ν] : ContinuousOn (fun t : ℝ => ∫ y : I, (y : ℝ) ^ t ∂ν) (Ioi 0) := by
  intro t ht
  have ht : 0 < t := ht
  refine ContinuousAt.continuousWithinAt ?_
  refine continuousAt_of_dominated (bound := fun _ => 1) ?_ ?_ (integrable_const _) ?_
  · filter_upwards [Ioi_mem_nhds ht] with s hs
    exact (Continuous.rpow_const continuous_subtype_val fun _ => .inr (le_of_lt hs)).aestronglyMeasurable
  · filter_upwards [Ioi_mem_nhds ht] with s hs
    refine Eventually.of_forall fun y => ?_
    rw [Real.norm_of_nonneg (Real.rpow_nonneg y.2.1 _)]
    exact Real.rpow_le_one y.2.1 y.2.2 (le_of_lt hs)
  · exact Eventually.of_forall fun y => Real.continuousAt_const_rpow' (ne_of_gt ht)

/-- Q3527015, **Bernstein's theorem on monotone functions**: let `f` be continuous on `[0, ∞)`. Then `f` is completely
monotone, that is, infinitely differentiable on `(0, ∞)` with `(-1)ⁿ f⁽ⁿ⁾ ≥ 0` for all `n`, if and only if it is the Laplace
transform `f t = ∫ e^{-t x} dμ(x)`, `t ≥ 0`, of a finite Borel measure `μ` on `[0, ∞)`. The measure is unique. -/
theorem bernstein {f : ℝ → ℝ} (hf : ContinuousOn f (Ici 0)) :
    (IsCM f ↔ ∃ μ : Measure ℝ, IsFiniteMeasure μ ∧ μ (Iio 0) = 0 ∧ ∀ t, 0 ≤ t → f t = ∫ x, Real.exp (-(t * x)) ∂μ) ∧
    ∀ μ ν : Measure ℝ, IsFiniteMeasure μ → IsFiniteMeasure ν → μ (Iio 0) = 0 → ν (Iio 0) = 0 →
      (∀ t, 0 ≤ t → ∫ x, Real.exp (-(t * x)) ∂μ = ∫ x, Real.exp (-(t * x)) ∂ν) → μ = ν := by
  refine ⟨⟨fun hcm => ?_, ?_⟩, ?_⟩
  · -- the moment sequences
    have hmom : ∀ m : ℕ, ∃ ν : FiniteMeasure I, ∀ k : ℕ, ∫ y : I, (y : ℝ) ^ k ∂(ν : Measure I) = f (k * (1 / ((m : ℝ) + 1))) := by
      intro m
      have hh : 0 ≤ 1 / ((m : ℝ) + 1) := by positivity
      refine hausdorff fun n k => ?_
      have h1 : ∀ k : ℕ, Tendsto (fun δ : ℝ => f (δ + k * (1 / ((m : ℝ) + 1)))) (𝓝[>] 0) (𝓝 (f (k * (1 / ((m : ℝ) + 1))))) := by
        intro k
        have h2 : 0 ≤ (k : ℝ) * (1 / ((m : ℝ) + 1)) := by positivity
        refine (hf _ h2).tendsto.comp (tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩)
        · have : Continuous fun δ : ℝ => δ + k * (1 / ((m : ℝ) + 1)) := by fun_prop
          simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
        · filter_upwards [self_mem_nhdsWithin] with δ hδ
          exact add_nonneg (le_of_lt hδ) h2
      refine ge_of_tendsto (tendsto_D_pow n h1 k) ?_
      filter_upwards [self_mem_nhdsWithin] with δ hδ
      exact IsCM.sequence hh n hcm hδ k
    choose ν hν using hmom
    have hν0 : ∀ k : ℕ, ∫ y : I, (y : ℝ) ^ k ∂(ν 0 : Measure I) = f k := fun k => by rw [hν]; simp
    -- all of them are images of the first
    have hrat : ∀ m k : ℕ, 0 < k → f (k * (1 / ((m : ℝ) + 1))) = ∫ y : I, (y : ℝ) ^ ((k : ℝ) * (1 / ((m : ℝ) + 1))) ∂(ν 0 : Measure I) := by
      intro m k hk
      let p : I → I := fun y => ⟨(y : ℝ) ^ (m + 1), pow_nonneg y.2.1 _, pow_le_one₀ y.2.1 y.2.2⟩
      have hp : Continuous p := by fun_prop
      have hmap : (ν m : Measure I).map p = ν 0 := moments_unique fun j => by
        rw [integral_map hp.aemeasurable (by fun_prop : Continuous fun y : I => (y : ℝ) ^ j).aestronglyMeasurable, hν0]
        have e : ∀ y : I, ((p y : I) : ℝ) ^ j = (y : ℝ) ^ ((m + 1) * j) := fun y => (pow_mul _ _ _).symm
        simp only [e]
        rw [hν]; congr 1; push_cast; field_simp
      have ht : 0 < (k : ℝ) * (1 / ((m : ℝ) + 1)) := by positivity
      rw [← hmap, integral_map hp.aemeasurable
        (Continuous.rpow_const continuous_subtype_val fun _ => .inr ht.le).aestronglyMeasurable, ← hν]
      refine integral_congr_ae (Eventually.of_forall fun y => ?_)
      change (y : ℝ) ^ k = ((y : ℝ) ^ (m + 1)) ^ ((k : ℝ) * (1 / ((m : ℝ) + 1)))
      rw [← Real.rpow_natCast, ← Real.rpow_natCast, ← Real.rpow_mul y.2.1]
      congr 1; push_cast; field_simp
    have hpos : ∀ t ∈ Ioi (0 : ℝ), f t = ∫ y : I, (y : ℝ) ^ t ∂(ν 0 : Measure I) := by
      have hd : Dense {t : Ioi (0 : ℝ) | ∃ m k : ℕ, 0 < k ∧ (t : ℝ) = k * (1 / ((m : ℝ) + 1))} := by
        intro t
        refine Metric.mem_closure_iff.2 fun ε hε => ?_
        obtain ⟨q, hq1, hq2⟩ := exists_rat_btwn (show (t : ℝ) < t + ε by linarith)
        have hq0 : (0 : ℝ) < q := lt_trans t.2 hq1
        have hq0' : 0 < q := by exact_mod_cast hq0
        refine ⟨⟨q, hq0⟩, ⟨q.den - 1, q.num.toNat, by have := Rat.num_pos.2 hq0'; omega, ?_⟩, ?_⟩
        · have h1 : ((q.num.toNat : ℕ) : ℝ) = (q.num : ℝ) := by
            have : ((q.num.toNat : ℕ) : ℤ) = q.num := Int.toNat_of_nonneg (Rat.num_pos.2 hq0').le
            exact_mod_cast this
          have h2 : (((q.den - 1 : ℕ) : ℝ) + 1) = q.den := by
            rw [Nat.cast_sub q.pos]; push_cast; ring
          rw [h1, h2, mul_one_div]; exact Rat.cast_def q
        · change |(t : ℝ) - q| < ε
          rw [abs_sub_comm, abs_of_pos (by linarith)]; linarith
      have h1 : Continuous fun t : Ioi (0 : ℝ) => f t :=
        continuousOn_iff_continuous_restrict.1 (hf.mono Ioi_subset_Ici_self)
      have h2 : Continuous fun t : Ioi (0 : ℝ) => ∫ y : I, (y : ℝ) ^ (t : ℝ) ∂(ν 0 : Measure I) :=
        continuousOn_iff_continuous_restrict.1 (continuousOn_rpow _)
      have h3 := h1.ext_on hd h2 (by
        rintro t ⟨m, k, hk, ht⟩
        simp only [ht]; exact hrat m k hk)
      exact fun t ht => congrFun h3 ⟨t, ht⟩
    -- there is no mass at zero
    have hz : ∀ᵐ y : I ∂(ν 0 : Measure I), (0 : ℝ) < y := by
      have h1 : Tendsto (fun t : ℝ => ∫ y : I, (y : ℝ) ^ t ∂(ν 0 : Measure I)) (𝓝[>] 0)
          (𝓝 (∫ y : I, (if (0 : ℝ) < y then 1 else 0) ∂(ν 0 : Measure I))) := by
        refine tendsto_integral_filter_of_dominated_convergence (fun _ => 1) ?_ ?_ (integrable_const _) ?_
        · filter_upwards [self_mem_nhdsWithin] with s hs
          exact (Continuous.rpow_const continuous_subtype_val fun _ => .inr (le_of_lt hs)).aestronglyMeasurable
        · filter_upwards [self_mem_nhdsWithin] with s hs
          refine Eventually.of_forall fun y => ?_
          rw [Real.norm_of_nonneg (Real.rpow_nonneg y.2.1 _)]
          exact Real.rpow_le_one y.2.1 y.2.2 (le_of_lt hs)
        · refine Eventually.of_forall fun y => ?_
          split_ifs with hy
          · have := (Real.continuousAt_const_rpow (b := 0) hy.ne').tendsto
            rw [Real.rpow_zero] at this
            exact this.mono_left nhdsWithin_le_nhds
          · have hy0 : (y : ℝ) = 0 := le_antisymm (not_lt.1 hy) y.2.1
            refine (tendsto_const_nhds (x := (0 : ℝ))).congr' ?_
            filter_upwards [self_mem_nhdsWithin] with s hs
            rw [hy0, Real.zero_rpow (ne_of_gt hs)]
      have h2 : Tendsto f (𝓝[>] 0) (𝓝 (f 0)) := (hf 0 self_mem_Ici).tendsto.mono_left (nhdsWithin_mono _ Ioi_subset_Ici_self)
      have h3 := tendsto_nhds_unique (h2.congr' (by filter_upwards [self_mem_nhdsWithin] with t ht using hpos t ht)) h1
      have hm : Measurable fun y : I => if (0 : ℝ) < y then (1 : ℝ) else 0 :=
        Measurable.ite (measurableSet_lt measurable_const measurable_subtype_coe) measurable_const measurable_const
      have hi : Integrable (fun y : I => if (0 : ℝ) < y then (1 : ℝ) else 0) (ν 0 : Measure I) :=
        Integrable.of_bound hm.aestronglyMeasurable 1 (Eventually.of_forall fun y => by split_ifs <;> simp)
      have h4 : ∫ y : I, (1 - if (0 : ℝ) < y then (1 : ℝ) else 0) ∂(ν 0 : Measure I) = 0 := by
        rw [integral_sub (integrable_const _) hi, ← h3]
        have := hν0 0
        simp only [pow_zero, Nat.cast_zero] at this
        rw [this, sub_self]
      have h5 := (integral_eq_zero_iff_of_nonneg (fun y => by
        change 0 ≤ 1 - (if (0 : ℝ) < y then (1 : ℝ) else 0); split_ifs <;> simp) ((integrable_const _).sub hi)).1 h4
      filter_upwards [h5] with y hy
      by_contra hcon
      change (1 - if (0 : ℝ) < y then (1 : ℝ) else 0) = 0 at hy
      rw [if_neg hcon] at hy; norm_num at hy
    have hlog : Measurable fun y : I => -Real.log y := (Real.measurable_log.comp measurable_subtype_coe).neg
    refine ⟨(ν 0 : Measure I).map fun y : I => -Real.log y, inferInstance, ?_, fun t ht => ?_⟩
    · rw [Measure.map_apply hlog measurableSet_Iio]
      refine measure_mono_null (fun y hy => ?_) measure_empty
      have : -Real.log (y : ℝ) < 0 := hy
      exact absurd (Real.log_nonpos y.2.1 y.2.2) (by linarith)
    · rw [integral_map hlog.aemeasurable (by fun_prop : Continuous fun x : ℝ => Real.exp (-(t * x))).aestronglyMeasurable]
      have e : ∀ᵐ y : I ∂(ν 0 : Measure I), Real.exp (-(t * -Real.log y)) = (y : ℝ) ^ t := by
        filter_upwards [hz] with y hy
        rw [Real.rpow_def_of_pos hy]; congr 1; ring
      rw [integral_congr_ae e]
      rcases ht.eq_or_lt with rfl | ht
      · have := hν0 0
        simpa using this.symm
      · exact hpos t ht
  · rintro ⟨μ, _, hμ, h⟩
    have h1 := isCM_laplace hμ
    have he : ∀ t, 0 < t → f =ᶠ[𝓝 t] fun t => ∫ x, Real.exp (-(t * x)) ∂μ := fun t ht => by
      filter_upwards [Ioi_mem_nhds ht] with s hs using h s (le_of_lt hs)
    exact ⟨h1.smooth.congr fun t ht => h t (le_of_lt ht), fun n t ht => by rw [(he t ht).iteratedDeriv_eq]; exact h1.sign n t ht⟩
  · intro μ ν _ _ hμ hν h
    let p : ℝ → I := fun x => ⟨Real.exp (-max x 0), (Real.exp_pos _).le, Real.exp_le_one_iff.2 (by
      have := le_max_right x 0; linarith)⟩
    have hp : Continuous p := by fun_prop
    have hae : ∀ ρ : Measure ℝ, ρ (Iio 0) = 0 → ∀ᵐ x ∂ρ, 0 ≤ x := fun ρ hρ => by rw [ae_iff]; simp only [not_le]; exact hρ
    have hmom : ∀ ρ : Measure ℝ, ρ (Iio 0) = 0 → ∀ k : ℕ, ∫ y : I, (y : ℝ) ^ k ∂(ρ.map p) = ∫ x, Real.exp (-(k * x)) ∂ρ := by
      intro ρ hρ k
      rw [integral_map hp.aemeasurable (by fun_prop : Continuous fun y : I => (y : ℝ) ^ k).aestronglyMeasurable]
      refine integral_congr_ae ((hae ρ hρ).mono fun x hx => ?_)
      change Real.exp (-max x 0) ^ k = _
      rw [max_eq_left hx, ← Real.exp_nat_mul]; congr 1; ring
    have h1 : μ.map p = ν.map p := moments_unique fun k => by
      rw [hmom μ hμ, hmom ν hν, h k (Nat.cast_nonneg k)]
    have hlog : Measurable fun y : I => -Real.log y := (Real.measurable_log.comp measurable_subtype_coe).neg
    have hback : ∀ ρ : Measure ℝ, ρ (Iio 0) = 0 → (ρ.map p).map (fun y : I => -Real.log y) = ρ := fun ρ hρ => by
      rw [Measure.map_map hlog hp.measurable]
      have : ((fun y : I => -Real.log y) ∘ p) =ᵐ[ρ] id := (hae ρ hρ).mono fun x hx => by
        change -Real.log (Real.exp (-max x 0)) = x
        rw [Real.log_exp, neg_neg, max_eq_left hx]
      rw [Measure.map_congr this, Measure.map_id]
    rw [← hback μ hμ, h1, hback ν hν]

end Thousand.BernsteinMonotone
