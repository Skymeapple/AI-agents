import Mathlib.Probability.Independence.Basic
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Topology.Algebra.InfiniteSum.Ring
import Mathlib.Probability.Distributions.Poisson.Basic
import Mathlib.Tactic

/-!
# Le Cam's theorem
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Filter Topology Finset

namespace Thousand.LeCam

/-- Convolution of sequences. -/
def conv (f g : ℕ → ℝ) (k : ℕ) : ℝ := ∑ x ∈ antidiagonal k, f x.1 * g x.2

/-- The mass function of the Poisson distribution with parameter `r`. -/
noncomputable def poi (r : ℝ) (k : ℕ) : ℝ := r ^ k * Real.exp (-r) / k.factorial

/-- The mass function of a variable with values `0` and `1`, with probability `p` for `1`. -/
def ber (p : ℝ) (k : ℕ) : ℝ := if k = 0 then 1 - p else if k = 1 then p else 0

theorem poi_nonneg {r : ℝ} (hr : 0 ≤ r) (k : ℕ) : 0 ≤ poi r k := by unfold poi; positivity

theorem hasSum_poi (r : ℝ) : HasSum (poi r) 1 := by
  have h := (NormedSpace.expSeries_div_hasSum_exp r).mul_right (Real.exp (-r))
  rw [← Real.exp_eq_exp_ℝ, ← Real.exp_add, add_neg_cancel, Real.exp_zero] at h
  refine h.congr_fun fun k => ?_
  rw [poi]; ring

theorem hasSum_ber (p : ℝ) : HasSum (ber p) 1 := by
  have h : HasSum (ber p) (∑ k ∈ {0, 1}, ber p k) := hasSum_sum_of_ne_finset_zero fun k hk => by
    simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk; simp [ber, hk.1, hk.2]
  simpa [ber] using h

theorem conv_poi (r s : ℝ) (k : ℕ) : conv (poi r) (poi s) k = poi (r + s) k := by
  rw [conv, poi, (Commute.all r s).add_pow', Finset.sum_mul, Finset.sum_div]
  refine Finset.sum_congr rfl fun x hx => ?_
  have hx : x.1 + x.2 = k := Finset.mem_antidiagonal.1 hx
  subst hx
  have h1 := Nat.add_choose_mul_factorial_mul_factorial x.1 x.2
  have h2 : (((x.1 + x.2).choose x.1 : ℕ) : ℝ) * x.1.factorial * x.2.factorial = (x.1 + x.2).factorial := by
    rw [Nat.choose_symm_add]; exact_mod_cast h1
  have h3 : (x.1.factorial : ℝ) ≠ 0 := by positivity
  have h4 : (x.2.factorial : ℝ) ≠ 0 := by positivity
  have h5 : ((x.1 + x.2).factorial : ℝ) ≠ 0 := by positivity
  rw [poi, poi, nsmul_eq_mul, neg_add, Real.exp_add, div_mul_div_comm, div_eq_div_iff (by positivity) h5, ← h2]
  ring

theorem summable_conv {f g : ℕ → ℝ} (hf : Summable fun k => |f k|) (hg : Summable fun k => |g k|) :
    Summable (fun k => |conv f g k|) ∧ ∑' k, |conv f g k| ≤ (∑' k, |f k|) * ∑' k, |g k| := by
  have h1 := summable_norm_sum_mul_antidiagonal_of_summable_norm (f := fun k => |f k|) (g := fun k => |g k|)
    (by simpa using hf) (by simpa using hg)
  have h2 := tsum_mul_tsum_eq_tsum_sum_antidiagonal_of_summable_norm (f := fun k => |f k|) (g := fun k => |g k|)
    (by simpa using hf) (by simpa using hg)
  have h3 : Summable fun k => ∑ x ∈ antidiagonal k, |f x.1| * |g x.2| := h1.of_norm
  have h4 (k : ℕ) : |conv f g k| ≤ ∑ x ∈ antidiagonal k, |f x.1| * |g x.2| :=
    (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun x _ => (abs_mul _ _).le)
  have h5 := Summable.of_nonneg_of_le (fun k => abs_nonneg _) h4 h3
  exact ⟨h5, h2 ▸ h5.tsum_le_tsum h4 h3⟩

/-- The `ℓ¹` distance is subadditive with respect to convolution of probability sequences. -/
theorem dist_conv_le {f g f' g' : ℕ → ℝ} (hg0 : ∀ k, 0 ≤ g k) (hg : HasSum g 1) (hf0' : ∀ k, 0 ≤ f' k)
    (hf' : HasSum f' 1) (h1 : Summable fun k => |f k - f' k|) (h2 : Summable fun k => |g k - g' k|) :
    Summable (fun k => |conv f g k - conv f' g' k|) ∧
      ∑' k, |conv f g k - conv f' g' k| ≤ (∑' k, |f k - f' k|) + ∑' k, |g k - g' k| := by
  have a1 : (fun k => |g k|) = g := funext fun k => abs_of_nonneg (hg0 k)
  have a2 : (fun k => |f' k|) = f' := funext fun k => abs_of_nonneg (hf0' k)
  have b1 := summable_conv (f := fun k => f k - f' k) (g := g) h1 (by rw [a1]; exact hg.summable)
  have b2 := summable_conv (f := f') (g := fun k => g k - g' k) (by rw [a2]; exact hf'.summable) h2
  rw [a1, hg.tsum_eq, mul_one] at b1
  rw [a2, hf'.tsum_eq, one_mul] at b2
  have h3 (k : ℕ) : |conv f g k - conv f' g' k| ≤
      |conv (fun k => f k - f' k) g k| + |conv f' (fun k => g k - g' k) k| := by
    have : conv f g k - conv f' g' k = conv (fun k => f k - f' k) g k + conv f' (fun k => g k - g' k) k := by
      simp only [conv]
      rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun x _ => by ring
    rw [this]; exact abs_add_le _ _
  have h4 := b1.1.add b2.1
  have h5 := Summable.of_nonneg_of_le (fun k => abs_nonneg _) h3 h4
  refine ⟨h5, (h5.tsum_le_tsum h3 h4).trans ?_⟩
  rw [b1.1.tsum_add b2.1]; linarith [b1.2, b2.2]

theorem dist_ber_poi {p : ℝ} (h0 : 0 ≤ p) :
    HasSum (fun k => |ber p k - poi p k|) (2 * (p * (1 - Real.exp (-p)))) := by
  have h1 : Real.exp (-p) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
  have h2 : 1 - p ≤ Real.exp (-p) := by linarith [Real.add_one_le_exp (-p)]
  have h3 := ((hasSum_poi p).sub (hasSum_ber p)).add
    (hasSum_ite_eq 1 (2 * (p * (1 - Real.exp (-p)))))
  rw [sub_self, zero_add] at h3
  refine h3.congr_fun fun k => ?_
  rcases k with _ | _ | k
  · simp only [ber, poi]; simp
    rw [abs_of_nonpos (by linarith)]; ring
  · simp only [ber, poi]; simp
    rw [abs_of_nonneg (by nlinarith)]; ring
  · have h4 : ber p (k + 1 + 1) = 0 := by simp [ber]
    rw [h4, zero_sub, abs_neg, abs_of_nonneg (poi_nonneg h0 _)]; simp

variable {Ω : Type*} [MeasurableSpace Ω] {P : Measure Ω} [IsProbabilityMeasure P]

theorem conv_law {X Y : Ω → ℕ} (hX : Measurable X) (hY : Measurable Y) (h : IndepFun X Y P) (k : ℕ) :
    P.real {ω | X ω + Y ω = k} = conv (fun i => P.real {ω | X ω = i}) (fun i => P.real {ω | Y ω = i}) k := by
  have h1 : {ω | X ω + Y ω = k} = ⋃ x ∈ antidiagonal k, (X ⁻¹' {x.1} ∩ Y ⁻¹' {x.2}) := by
    ext ω
    simp only [Set.mem_ofPred_eq, Set.mem_iUnion, mem_antidiagonal, Set.mem_inter_iff, Set.mem_preimage,
      Set.mem_singleton_iff, exists_prop]
    constructor
    · intro h; exact ⟨(X ω, Y ω), h, rfl, rfl⟩
    · rintro ⟨x, hx, h1, h2⟩; rw [h1, h2]; exact hx
  rw [h1, measureReal_biUnion_finset]
  · refine Finset.sum_congr rfl fun x _ => ?_
    have := h.measure_inter_preimage_eq_mul {x.1} {x.2} (MeasurableSet.singleton _) (MeasurableSet.singleton _)
    rw [measureReal_def, this, ENNReal.toReal_mul]; rfl
  · intro x _ y _ hxy
    refine Set.disjoint_left.2 fun ω h1 h2 => hxy ?_
    exact Prod.ext (h1.1.symm.trans h2.1) (h1.2.symm.trans h2.2)
  · exact fun x _ => (hX (MeasurableSet.singleton _)).inter (hY (MeasurableSet.singleton _))

theorem hasSum_law {X : Ω → ℕ} (hX : Measurable X) : HasSum (fun i => P.real {ω | X ω = i}) 1 := by
  have h := measure_iUnion (μ := P) (f := fun i : ℕ => X ⁻¹' {i})
    (fun i j hij => Set.disjoint_left.2 fun ω h1 h2 => hij (h1.symm.trans h2))
    (fun i => hX (MeasurableSet.singleton _))
  have e : (⋃ i : ℕ, X ⁻¹' {i}) = Set.univ := Set.eq_univ_of_forall fun ω => Set.mem_iUnion.2 ⟨X ω, rfl⟩
  rw [e, measure_univ] at h
  have h2 := ENNReal.hasSum_toReal (f := fun i : ℕ => P (X ⁻¹' {i})) (h ▸ ENNReal.one_ne_top)
  rw [← ENNReal.tsum_toReal_eq fun i => measure_ne_top _ _, ← h, ENNReal.toReal_one] at h2
  exact h2

/-- Q3154003, **Le Cam's theorem**: let `X i`, `i ∈ ι` (`ι` finite), be independent random variables with
`P (X i = 1) = p i` and `P (X i = 0) = 1 - p i`, let `λ = ∑ p i` and `S = ∑ X i`. Then
`∑_k |P (S = k) - λ^k e^{-λ} / k!| ≤ 2 ∑ (p i)²`, with strict inequality unless all `p i` are `0`. -/
theorem le_cam {ι : Type*} [Fintype ι] {X : ι → Ω → ℕ} (hX : ∀ i, Measurable (X i)) (hind : iIndepFun X P)
    {p : ι → ℝ} (h1 : ∀ i, P.real {ω | X i ω = 1} = p i) (h0 : ∀ i, P.real {ω | X i ω = 0} = 1 - p i) :
    Summable (fun k : ℕ => |P.real {ω | ∑ i, X i ω = k} -
      (∑ i, p i) ^ k * Real.exp (-∑ i, p i) / k.factorial|) ∧
    ∑' k : ℕ, |P.real {ω | ∑ i, X i ω = k} - (∑ i, p i) ^ k * Real.exp (-∑ i, p i) / k.factorial| ≤
      2 * ∑ i, p i ^ 2 ∧
    ((∃ i, p i ≠ 0) →
      ∑' k : ℕ, |P.real {ω | ∑ i, X i ω = k} - (∑ i, p i) ^ k * Real.exp (-∑ i, p i) / k.factorial| <
        2 * ∑ i, p i ^ 2) := by
  classical
  have hp0 (i : ι) : 0 ≤ p i := h1 i ▸ measureReal_nonneg
  have hlaw (i : ι) (k : ℕ) : P.real {ω | X i ω = k} = ber (p i) k := by
    have hs := (hasSum_law (P := P) (hX i))
    rcases k with _ | _ | k
    · simp [ber, h0]
    · simp [ber, h1]
    · have h2 := hs.summable.sum_le_tsum {0, 1, k + 1 + 1} fun j _ => measureReal_nonneg
      rw [hs.tsum_eq, Finset.sum_insert (by simp), Finset.sum_insert (by simp), Finset.sum_singleton,
        h0, h1] at h2
      have h3 : (0 : ℝ) ≤ P.real {ω | X i ω = k + 1 + 1} := measureReal_nonneg
      simp only [ber]; simp
      linarith
  have key (s : Finset ι) : Summable (fun k : ℕ => |P.real {ω | ∑ i ∈ s, X i ω = k} - poi (∑ i ∈ s, p i) k|) ∧
      ∑' k : ℕ, |P.real {ω | ∑ i ∈ s, X i ω = k} - poi (∑ i ∈ s, p i) k| ≤
        ∑ i ∈ s, 2 * (p i * (1 - Real.exp (-p i))) := by
    induction s using Finset.induction_on with
    | empty =>
      have : (fun k : ℕ => |P.real {ω | ∑ i ∈ (∅ : Finset ι), X i ω = k} - poi (∑ i ∈ (∅ : Finset ι), p i) k|) =
          fun _ => 0 := by
        funext k
        rcases k with _ | k
        · simp [poi]
        · simp [poi]
      rw [this]; simp
    | insert i s hi ih =>
      have hmeas : Measurable fun ω => ∑ j ∈ s, X j ω := by fun_prop
      have hindep : IndepFun (X i) (fun ω => ∑ j ∈ s, X j ω) P := by
        have := (hind.indepFun_finsetSum_of_notMem (fun i => hX i) hi).symm
        convert this using 1
        ext ω; simp
      have e1 (k : ℕ) : P.real {ω | ∑ j ∈ insert i s, X j ω = k} =
          conv (ber (p i)) (fun k => P.real {ω | ∑ j ∈ s, X j ω = k}) k := by
        simp only [Finset.sum_insert hi]
        rw [conv_law (hX i) hmeas hindep]
        congr 1; funext k; exact hlaw i k
      have h2 := dist_conv_le (f := ber (p i)) (f' := poi (p i)) (fun k => measureReal_nonneg)
        (hasSum_law (P := P) hmeas) (poi_nonneg (hp0 i)) (hasSum_poi _) (dist_ber_poi (hp0 i)).summable ih.1
      rw [(dist_ber_poi (hp0 i)).tsum_eq] at h2
      have e2 : (fun k : ℕ => |P.real {ω | ∑ j ∈ insert i s, X j ω = k} - poi (∑ j ∈ insert i s, p j) k|) =
          fun k => |conv (ber (p i)) (fun k => P.real {ω | ∑ j ∈ s, X j ω = k}) k -
            conv (poi (p i)) (poi (∑ j ∈ s, p j)) k| := by
        funext k; rw [e1, conv_poi, Finset.sum_insert hi]
      rw [e2, Finset.sum_insert hi]
      exact ⟨h2.1, h2.2.trans (add_le_add le_rfl ih.2)⟩
  have hle (i : ι) : p i * (1 - Real.exp (-p i)) ≤ p i ^ 2 := by
    nlinarith [Real.add_one_le_exp (-p i), hp0 i]
  have hk := key Finset.univ
  refine ⟨hk.1, hk.2.trans ?_, fun ⟨i, hi⟩ => hk.2.trans_lt ?_⟩
  · rw [← Finset.mul_sum]; gcongr; exact hle _
  · rw [← Finset.mul_sum]
    gcongr 2 * ?_
    refine Finset.sum_lt_sum (fun i _ => hle i) ⟨i, Finset.mem_univ i, ?_⟩
    have h2 : 0 < p i := lt_of_le_of_ne (hp0 i) (Ne.symm hi)
    nlinarith [Real.add_one_lt_exp (x := -p i) (by linarith)]

end Thousand.LeCam
