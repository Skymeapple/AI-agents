import Thousand.Complex2Strassmann
import Mathlib.NumberTheory.Padics.PadicNumbers
import Mathlib.NumberTheory.Padics.Complex
import Mathlib.NumberTheory.Padics.ProperSpace
import Mathlib.RingTheory.AlgebraicIndependent.TranscendenceBasis
import Mathlib.RingTheory.Algebraic.Cardinality
import Mathlib.Algebra.MvPolynomial.Cardinal
import Mathlib.Algebra.MvPolynomial.Funext
import Mathlib.Topology.Algebra.Module.Cardinality
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.RingHoms
import Mathlib.RingTheory.Polynomial.Pochhammer
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Tactic

/-! # The Skolem–Mahler–Lech theorem -/

open Filter Topology

namespace Thousand.Number3SkolemMahlerLech

section analytic

variable {p : ℕ} [hp : Fact p.Prime]

theorem norm_pow_div_factorial (h3 : 3 ≤ p) (k : ℕ) :
    ‖((p : ℚ_[p]) ^ k / (k.factorial : ℚ_[p]))‖ ≤ (1 / (p : ℝ)) ^ (k / 2) := by
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp.out.one_lt
  have h1 : 2 * multiplicity p k.factorial ≤ k := by
    have h2 := hp.out.sub_one_mul_multiplicity_factorial (n := k)
    have h4 : 2 * multiplicity p k.factorial ≤ (p - 1) * multiplicity p k.factorial :=
      Nat.mul_le_mul_right _ (by omega)
    omega
  have h2 : ‖(k.factorial : ℚ_[p])‖ = (p : ℝ) ^ (-(multiplicity p k.factorial : ℤ)) := by
    rw [Padic.norm_eq_zpow_neg_valuation (by exact_mod_cast k.factorial_ne_zero), Padic.valuation_natCast]
  rw [norm_div, norm_pow, Padic.norm_p, h2, zpow_neg, zpow_natCast, div_inv_eq_mul, one_div, inv_pow, inv_pow,
    inv_mul_eq_div, div_le_iff₀ (by positivity), ← div_eq_inv_mul, le_div_iff₀ (by positivity), ← pow_add]
  exact pow_le_pow_right₀ hp1.le (by omega)

variable {L : Type*} [NormedField L] [NormedAlgebra ℚ_[p] L] [IsUltrametricDist L] [CompleteSpace L]

/-- A `p`-adic interpolation: an infinite set of zeros on the natural numbers forces all values to vanish. -/
theorem interpolation (h3 : 3 ≤ p) (b : ℕ → L) (hb : ∀ k, ‖b k‖ ≤ 1) (f : ℕ → L)
    (hf : ∀ n, f n = ∑ k ∈ Finset.range (n + 1), (n.choose k : L) * ((p : L) ^ k * b k))
    (hinf : {n | f n = 0}.Infinite) (n : ℕ) : f n = 0 := by
  have : CharZero L := charZero_of_injective_algebraMap (algebraMap ℚ_[p] L).injective
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp.out.one_lt
  set D : ℕ → ℝ := fun k => (1 / (p : ℝ)) ^ (k / 2) with hD
  have hq0 : 0 ≤ 1 / (p : ℝ) := by positivity
  have hq1 : 1 / (p : ℝ) < 1 := by rw [div_lt_one (by linarith)]; exact hp1
  have hDmono {i j : ℕ} (h : i ≤ j) : D j ≤ D i := pow_le_pow_of_le_one hq0 hq1.le (Nat.div_le_div_right h)
  have hD0 : Tendsto D atTop (𝓝 0) :=
    (tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hq1).comp (Nat.tendsto_div_const_atTop two_ne_zero)
  have hDnn (k) : 0 ≤ D k := pow_nonneg hq0 _
  let c : ℕ → L := fun k => algebraMap ℚ_[p] L ((p : ℚ_[p]) ^ k / k.factorial) * b k
  have hc (k) : ‖c k‖ ≤ D k := by
    rw [norm_mul, norm_algebraMap']
    exact (mul_le_mul (norm_pow_div_factorial h3 k) (hb k) (norm_nonneg _) (hDnn k)).trans_eq (mul_one _)
  have norm_int (z : ℤ) : ‖(z : L)‖ ≤ 1 := by
    have := Padic.norm_int_le_one (p := p) z
    rwa [← norm_algebraMap' L, map_intCast] at this
  have norm_nat (z : ℕ) : ‖(z : L)‖ ≤ 1 := by exact_mod_cast norm_int z
  let s : ℕ → ℕ → ℤ := fun k j => (descPochhammer ℤ k).coeff j
  have hs0 (k j : ℕ) (h : k < j) : s k j = 0 := Polynomial.coeff_eq_zero_of_natDegree_lt (by
    rwa [descPochhammer_natDegree])
  let h : ℕ → ℕ × ℕ → L := fun n x => c x.1 * (s x.1 x.2 : L) * (n : L) ^ x.2
  have hh (n k j : ℕ) : ‖h n (k, j)‖ ≤ if k < j then 0 else D k := by
    split_ifs with hkj
    · simp [h, hs0 k j hkj]
    · rw [norm_mul, norm_mul, norm_pow]
      have e1 := norm_int (s k j)
      have e2 : ‖(n : L)‖ ^ j ≤ 1 := pow_le_one₀ (norm_nonneg _) (norm_nat n)
      calc ‖c k‖ * ‖((s k j : ℤ) : L)‖ * ‖(n : L)‖ ^ j ≤ D k * 1 * 1 := by
            gcongr
            exact hc k
        _ = D k := by ring
  have hsum (n : ℕ) : Summable (h n) := by
    refine NonarchimedeanAddGroup.summable_of_tendsto_cofinite_zero ?_
    rw [Metric.tendsto_nhds]
    intro ε hε
    obtain ⟨K, hK⟩ := (Metric.tendsto_atTop.1 hD0) ε hε
    rw [Filter.eventually_cofinite]
    refine ((Finset.range K ×ˢ Finset.range K : Finset (ℕ × ℕ)).finite_toSet).subset fun x hx => ?_
    obtain ⟨k, j⟩ := x
    rw [Set.mem_ofPred_eq, dist_zero_right, not_lt] at hx
    have h1 := hx.trans (hh n k j)
    split_ifs at h1 with hkj
    · linarith
    · have h2 : k < K := by
        by_contra hk
        have := hK k (by omega)
        rw [Real.dist_eq, sub_zero, abs_of_nonneg (hDnn k)] at this
        linarith
      rw [Finset.mem_coe, Finset.mem_product, Finset.mem_range, Finset.mem_range]
      exact ⟨h2, by omega⟩
  let a : ℕ → L := fun j => ∑' k, c k * (s k j : L)
  have haD (j : ℕ) : ‖a j‖ ≤ D j := by
    refine IsUltrametricDist.norm_tsum_le_of_forall_le fun k => ?_
    have h1 := hh 1 k j
    simp only [h, Nat.cast_one, one_pow, mul_one] at h1
    refine h1.trans ?_
    split_ifs with hkj
    · exact hDnn j
    · exact hDmono (by omega)
  have ha : Tendsto a atTop (𝓝 0) := squeeze_zero_norm haD hD0
  have key (n : ℕ) : ∑' j, a j * (n : L) ^ j = f n := by
    have e1 : ∑' j, a j * (n : L) ^ j = ∑' j, ∑' k, h n (k, j) :=
      tsum_congr fun j => tsum_mul_right.symm
    rw [e1, (hsum n).tsum_comm (f := fun k j => h n (k, j)), hf n]
    have e2 (k : ℕ) : ∑' j, h n (k, j) = (n.choose k : L) * ((p : L) ^ k * b k) := by
      have e3 : ∑' j, h n (k, j) = ∑ j ∈ Finset.range (k + 1), h n (k, j) :=
        tsum_eq_sum fun j hj => by
          simp [h, hs0 k j (by rw [Finset.mem_range] at hj; omega)]
      have e4 : ∑ j ∈ Finset.range (k + 1), (s k j : L) * (n : L) ^ j = (n.descFactorial k : L) := by
        have e5 := descPochhammer_eval_eq_descFactorial ℤ n k
        rw [Polynomial.eval_eq_sum_range, descPochhammer_natDegree] at e5
        have e6 := congrArg (fun z : ℤ => (z : L)) e5
        push_cast at e6
        exact e6
      rw [e3]
      simp only [h, mul_assoc]
      rw [← Finset.mul_sum, e4, Nat.descFactorial_eq_factorial_mul_choose]
      have : (k.factorial : L) ≠ 0 := by exact_mod_cast k.factorial_ne_zero
      simp only [c]
      rw [map_div₀, map_pow, map_natCast, map_natCast]
      push_cast
      field_simp
    simp only [e2]
    exact tsum_eq_sum fun k hk => by
      rw [Nat.choose_eq_zero_of_lt (by rw [Finset.mem_range] at hk; omega)]; simp
  by_cases hne : ∃ j, a j ≠ 0
  · obtain ⟨-, -, -, hfin, -⟩ := Strassmann.strassmann ha hne
    exfalso
    refine hinf ((hfin.preimage (f := fun n : ℕ => (n : L)) (fun _ _ _ _ h => Nat.cast_injective h)).subset fun m hm => ?_)
    exact ⟨norm_nat m, (key m).trans hm⟩
  · push Not at hne
    rw [← key n]
    simp [hne]

end analytic

section recurrence

variable {p : ℕ} [hp : Fact p.Prime] {L : Type*} [NormedField L] [NormedAlgebra ℚ_[p] L] [IsUltrametricDist L]

/-- The step of the recurrence, on vectors of `e + 1` consecutive terms. -/
def step {L : Type*} [Field L] {e : ℕ} (c : Fin (e + 1) → L) : (Fin (e + 1) → L) →ₗ[L] (Fin (e + 1) → L) where
  toFun s := Fin.snoc (α := fun _ => L) (fun j : Fin e => s j.succ) (∑ j, c j * s j)
  map_add' s t := by
    funext i
    refine Fin.lastCases ?_ (fun j => ?_) i
    · simp [mul_add, Finset.sum_add_distrib]
    · simp
  map_smul' a s := by
    funext i
    refine Fin.lastCases ?_ (fun j => ?_) i
    · simp only [Fin.snoc_last, Pi.smul_apply, smul_eq_mul, RingHom.id_apply, Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by ring
    · simp

/-- The step backwards. -/
def back {L : Type*} [Field L] {e : ℕ} (c : Fin (e + 1) → L) : (Fin (e + 1) → L) →ₗ[L] (Fin (e + 1) → L) where
  toFun t := Fin.cons (α := fun _ => L) ((c 0)⁻¹ * (t (Fin.last e) - ∑ j : Fin e, c j.succ * t j.castSucc))
    fun j : Fin e => t j.castSucc
  map_add' s t := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · simp only [Fin.cons_zero, Pi.add_apply, mul_add, Finset.sum_add_distrib]; ring
    · simp
  map_smul' a s := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · simp only [Fin.cons_zero, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
      have : ∑ j : Fin e, c j.succ * (a * s j.castSucc) = a * ∑ j : Fin e, c j.succ * s j.castSucc := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun j _ => by ring
      rw [this]; ring
    · simp

theorem back_mul_step {L : Type*} [Field L] {e : ℕ} (c : Fin (e + 1) → L) (h0 : c 0 ≠ 0) :
    back c * step c = 1 := by
  refine LinearMap.ext fun s => funext fun i => ?_
  change back c (step c s) i = s i
  refine Fin.cases ?_ (fun j => ?_) i
  · simp only [back, step, LinearMap.coe_mk, AddHom.coe_mk, Fin.cons_zero, Fin.snoc_last, Fin.snoc_castSucc]
    rw [Fin.sum_univ_succ]
    field_simp
    ring
  · simp [back, step]

/-- Maps that preserve the unit ball. -/
def Integral {e : ℕ} (T : (Fin (e + 1) → L) →ₗ[L] (Fin (e + 1) → L)) : Prop :=
  ∀ s, (∀ i, ‖s i‖ ≤ 1) → ∀ i, ‖T s i‖ ≤ 1

omit [hp : Fact p.Prime] [NormedAlgebra ℚ_[p] L] in
theorem sum_le {ι : Type*} (s : Finset ι) (f : ι → L) {C : ℝ} (hC : 0 ≤ C) (h : ∀ i ∈ s, ‖f i‖ ≤ C) :
    ‖∑ i ∈ s, f i‖ ≤ C := IsUltrametricDist.norm_sum_le_of_forall_le_of_nonneg hC h

omit [hp : Fact p.Prime] [NormedAlgebra ℚ_[p] L] in
theorem mul_le_one' {a b : L} (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) : ‖a * b‖ ≤ 1 := by
  rw [norm_mul]; exact mul_le_one₀ ha (norm_nonneg _) hb

omit [hp : Fact p.Prime] [NormedAlgebra ℚ_[p] L] in
theorem step_integral {e : ℕ} (c : Fin (e + 1) → L) (hc : ∀ i, ‖c i‖ ≤ 1) : Integral (step c) := by
  intro s hs i
  refine Fin.lastCases ?_ (fun j => ?_) i
  · simp only [step, LinearMap.coe_mk, AddHom.coe_mk, Fin.snoc_last]
    exact sum_le _ _ zero_le_one fun j _ => mul_le_one' (hc j) (hs j)
  · simpa [step] using hs j.succ

omit [hp : Fact p.Prime] [NormedAlgebra ℚ_[p] L] in
theorem back_integral {e : ℕ} (c : Fin (e + 1) → L) (hc : ∀ i, ‖c i‖ ≤ 1) (h0 : ‖(c 0)⁻¹‖ ≤ 1) : Integral (back c) := by
  intro s hs i
  refine Fin.cases ?_ (fun j => ?_) i
  · simp only [back, LinearMap.coe_mk, AddHom.coe_mk, Fin.cons_zero]
    refine mul_le_one' h0 ((?_ : _ ≤ (1 : ℝ)))
    rw [sub_eq_add_neg]
    refine (IsUltrametricDist.norm_add_le_max _ _).trans (max_le (hs _) ?_)
    rw [norm_neg]
    exact sum_le _ _ zero_le_one fun j _ => mul_le_one' (hc _) (hs _)
  · simpa [back] using hs j.castSucc

omit [hp : Fact p.Prime] [NormedAlgebra ℚ_[p] L] in
theorem Integral.pow {e : ℕ} {T : (Fin (e + 1) → L) →ₗ[L] (Fin (e + 1) → L)} (h : Integral T) (n : ℕ) :
    Integral (T ^ n) := by
  induction n with
  | zero => intro s hs i; simpa using hs i
  | succ n ih => intro s hs i; rw [pow_succ]; exact ih _ (h s hs) i

/-- Zeros of a linear recurrence with integral data in a finite extension of `ℚ_p`. -/
theorem padic_case [ProperSpace L] [CompleteSpace L] (h3 : 3 ≤ p) {e : ℕ} (c : Fin (e + 1) → L) (hc : ∀ i, ‖c i‖ ≤ 1)
    (h0 : c 0 ≠ 0) (h0' : ‖(c 0)⁻¹‖ ≤ 1) (u : ℕ → L) (hu1 : ∀ n, ‖u n‖ ≤ 1)
    (hu : ∀ n, u (n + (e + 1)) = ∑ i, c i * u (n + i)) :
    ∃ m, 0 < m ∧ ∀ r, {n | u (r + m * n) = 0}.Infinite → ∀ n, u (r + m * n) = 0 := by
  classical
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp.out.one_lt
  set T := step c with hT
  have hTi := step_integral c hc
  let s : ℕ → Fin (e + 1) → L := fun n i => u (n + i)
  have hs (n : ℕ) : T (s n) = s (n + 1) := by
    funext i
    refine Fin.lastCases ?_ (fun j => ?_) i
    · simp only [hT, step, s, LinearMap.coe_mk, AddHom.coe_mk, Fin.snoc_last, Fin.val_last]
      rw [← hu, show n + 1 + e = n + (e + 1) by ring]
    · simp only [hT, step, s, LinearMap.coe_mk, AddHom.coe_mk, Fin.snoc_castSucc, Fin.val_succ, Fin.val_castSucc]
      rw [show n + (j.1 + 1) = n + 1 + j.1 by ring]
  have hs' (n k : ℕ) : (T ^ k) (s n) = s (n + k) := by
    induction k with
    | zero => rfl
    | succ k ih => rw [pow_succ', Module.End.mul_apply, ih, hs]; rfl
  -- two powers that are close to each other
  have hnp : ‖(p : L)‖ = 1 / p := by
    have := Padic.norm_p (p := p)
    rw [← norm_algebraMap' L, map_natCast] at this
    rw [this, one_div]
  obtain ⟨i, j, hij, hclose⟩ : ∃ i j, i < j ∧ ∀ a b, ‖(T ^ j) (Pi.single b 1) a - (T ^ i) (Pi.single b 1) a‖ ≤ 1 / p := by
    let y : ℕ → (Fin (e + 1) × Fin (e + 1) → L) := fun n x => (T ^ n) (Pi.single x.2 1) x.1
    have hy : ∀ n, y n ∈ Set.pi Set.univ fun _ => Metric.closedBall (0 : L) 1 := by
      intro n x _
      rw [mem_closedBall_zero_iff]
      refine hTi.pow n _ (fun i => ?_) _
      by_cases h : i = x.2
      · subst h; simp
      · rw [Pi.single_eq_of_ne h]; simp
    obtain ⟨z, -, φ, hφ, hz⟩ := (isCompact_univ_pi fun _ => isCompact_closedBall (0 : L) 1).tendsto_subseq hy
    obtain ⟨N, hN⟩ := (Metric.cauchySeq_iff'.1 hz.cauchySeq) (1 / p) (by positivity)
    refine ⟨φ N, φ (N + 1), hφ (Nat.lt_succ_self _), fun a b => ?_⟩
    have h1 := (dist_le_pi_dist (y (φ (N + 1))) (y (φ N)) (a, b)).trans (hN (N + 1) (Nat.le_succ _)).le
    rwa [dist_eq_norm] at h1
  have hp0 : (p : L) ≠ 0 := by rw [← norm_pos_iff, hnp]; positivity
  set m := j - i with hm
  have hm0 : 0 < m := by omega
  set B : (Fin (e + 1) → L) →ₗ[L] (Fin (e + 1) → L) := (p : L)⁻¹ • (T ^ m - 1) with hB
  have hTm : T ^ m = (p : L) • B + 1 := by rw [hB, smul_inv_smul₀ hp0]; abel
  have hBi : Integral B := by
    intro v hv a
    have h1 : T ^ m - 1 = back c ^ i * (T ^ j - T ^ i) := by
      have e1 : back c ^ i * T ^ i = 1 := pow_mul_pow_eq_one i (back_mul_step c h0)
      have e2 : T ^ j = T ^ i * T ^ m := by rw [← pow_add]; congr 1; omega
      rw [mul_sub, e1, e2, ← mul_assoc, e1, one_mul]
    have h2 : ∀ a, ‖((p : L)⁻¹ • (T ^ j - T ^ i) v) a‖ ≤ 1 := by
      intro a
      rw [Pi.smul_apply, smul_eq_mul, norm_mul, norm_inv, hnp, one_div, inv_inv]
      have h3 : ‖(T ^ j - T ^ i) v a‖ ≤ 1 / p := by
        rw [LinearMap.pi_apply_eq_sum_univ (T ^ j - T ^ i) v, Finset.sum_apply]
        refine sum_le _ _ (by positivity) fun b _ => ?_
        rw [Pi.smul_apply, smul_eq_mul, norm_mul]
        have h4 := hclose a b
        have h5 : (fun j => if b = j then (1 : L) else 0) = Pi.single b 1 := by
          funext j; simp [Pi.single_apply, eq_comm]
        rw [h5]
        exact (mul_le_mul (hv b) h4 (norm_nonneg _) zero_le_one).trans_eq (one_mul _)
      calc (p : ℝ) * ‖(T ^ j - T ^ i) v a‖ ≤ p * (1 / p) := mul_le_mul_of_nonneg_left h3 (by positivity)
        _ = 1 := by field_simp
    have h6 := (back_integral c hc h0').pow i _ h2 a
    rwa [map_smul, ← Module.End.mul_apply, ← h1, ← LinearMap.smul_apply] at h6
  refine ⟨m, hm0, fun r hinf n => ?_⟩
  refine interpolation (L := L) h3 (fun k => (B ^ k) (s r) 0) (fun k => hBi.pow k _ (fun i => hu1 _) 0)
    (fun n => u (r + m * n)) (fun n => ?_) hinf n
  have h1 : u (r + m * n) = (T ^ (m * n)) (s r) 0 := by rw [hs']; rfl
  rw [h1, pow_mul, hTm, (Commute.one_right _).add_pow, LinearMap.sum_apply, Finset.sum_apply]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [one_pow, mul_one, smul_pow, ← nsmul_eq_mul', LinearMap.smul_apply, LinearMap.smul_apply, Pi.smul_apply,
    Pi.smul_apply, nsmul_eq_mul, smul_eq_mul]

end recurrence

section embedding

open MvPolynomial Cardinal

theorem exists_algebraicIndependent (p : ℕ) [hp : Fact p.Prime] (ι : Type*) [Finite ι] :
    ∃ t : ι → ℚ_[p], AlgebraicIndependent ℚ t := by
  obtain ⟨s, hs⟩ := exists_isTranscendenceBasis ℚ ℚ_[p]
  have hinf : Infinite s := by
    by_contra h
    rw [not_infinite_iff_finite] at h
    have h1 := hs.isAlgebraic
    have h2 := Algebra.IsAlgebraic.cardinalMk_le_max (Algebra.adjoin ℚ (Set.range ((↑) : s → ℚ_[p]))) ℚ_[p]
    have h3 : #(Algebra.adjoin ℚ (Set.range ((↑) : s → ℚ_[p]))) ≤ ℵ₀ := by
      rw [← Cardinal.mk_congr hs.1.aevalEquiv.toEquiv]
      refine MvPolynomial.cardinalMk_le_max.trans ?_
      simp
    have h4 := continuum_le_cardinal_of_nontriviallyNormedField ℚ_[p]
    exact absurd (h4.trans (h2.trans (max_le h3 le_rfl))) (not_le.2 aleph0_lt_continuum)
  obtain ⟨n, ⟨e⟩⟩ := Finite.exists_equiv_fin ι
  let g : ι → s := fun i => Infinite.natEmbedding s (e i)
  exact ⟨fun i => g i, hs.1.comp g fun a b h => e.injective (Fin.ext ((Infinite.natEmbedding s).injective h))⟩

theorem affine_independent {A ι : Type*} [Field A] [Algebra ℚ A] {t : ι → A} (ht : AlgebraicIndependent ℚ t)
    (z c : ι → ℚ) (hc : ∀ i, c i ≠ 0) :
    AlgebraicIndependent ℚ fun i => algebraMap ℚ A (z i) + algebraMap ℚ A (c i) * t i := by
  let f : MvPolynomial ι ℚ →ₐ[ℚ] MvPolynomial ι ℚ := aeval fun i => C (z i) + C (c i) * X i
  let g : MvPolynomial ι ℚ →ₐ[ℚ] MvPolynomial ι ℚ := aeval fun i => C (c i)⁻¹ * (X i - C (z i))
  have hgf : g.comp f = AlgHom.id ℚ _ := by
    refine MvPolynomial.algHom_ext fun i => ?_
    simp only [f, g, AlgHom.comp_apply, aeval_X, map_add, map_mul, AlgHom.id_apply, algHom_C, algebraMap_eq]
    rw [← mul_assoc, ← C_mul, mul_inv_cancel₀ (hc i), C_1]
    ring
  have hf : Function.Injective f := Function.LeftInverse.injective (g := g) fun x => DFunLike.congr_fun hgf x
  have h1 : (aeval fun i => algebraMap ℚ A (z i) + algebraMap ℚ A (c i) * t i) = (aeval t : MvPolynomial ι ℚ →ₐ[ℚ] A).comp f := by
    refine MvPolynomial.algHom_ext fun i => ?_
    simp [f]
  rw [algebraicIndependent_iff_injective_aeval, h1]
  have h2 : Function.Injective (aeval t : MvPolynomial ι ℚ →ₐ[ℚ] A) := ht
  rw [AlgHom.coe_comp]
  exact h2.comp hf

/-- Algebraically independent `p`-adic integers with given residues. -/
theorem exists_lift (p : ℕ) [hp : Fact p.Prime] (ι : Type*) [Finite ι] (z : ι → ℤ) :
    ∃ x : ι → ℤ_[p], AlgebraicIndependent ℤ (fun i => (x i : ℚ_[p])) ∧ ∀ i, PadicInt.toZMod (x i) = (z i : ZMod p) := by
  obtain ⟨t, ht⟩ := exists_algebraicIndependent p ι
  have hp1 : (1 : ℝ) < p := by exact_mod_cast hp.out.one_lt
  have h1 (i : ι) : ∃ k : ℕ, ‖(p : ℚ_[p]) ^ k * t i‖ ≤ 1 := by
    obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt ‖t i‖ hp1
    refine ⟨k, ?_⟩
    rw [norm_mul, norm_pow, Padic.norm_p, inv_pow, inv_mul_le_iff₀ (by positivity), mul_one]
    exact hk.le
  choose k hk using h1
  obtain ⟨y, hy⟩ : ∃ y : ι → ℤ_[p], ∀ i, (y i : ℚ_[p]) = (p : ℚ_[p]) ^ k i * t i := ⟨fun i => ⟨_, hk i⟩, fun i => rfl⟩
  refine ⟨fun i => (z i : ℤ_[p]) + p * y i, ?_, fun i => ?_⟩
  · refine AlgebraicIndependent.restrictScalars (R := ℤ) (K := ℚ) (RingHom.injective_int _) ?_
    have h2 := affine_independent ht (fun i => z i) (fun i => (p : ℚ) ^ (k i + 1))
      (fun i => pow_ne_zero _ (by exact_mod_cast hp.out.ne_zero))
    convert h2 using 2 with i
    push_cast
    rw [hy]
    simp only [map_pow, map_natCast, map_intCast]
    ring
  · rw [map_add, map_mul, map_intCast, map_natCast, ZMod.natCast_self, zero_mul, add_zero]

theorem root_norm_le {L : Type*} [NormedField L] [IsUltrametricDist L] (q : Polynomial L) (hq : ∀ i, ‖q.coeff i‖ ≤ 1)
    (hl : ‖q.leadingCoeff‖ = 1) {x : L} (hx : q.eval x = 0) : ‖x‖ ≤ 1 := by
  by_contra h
  rw [not_le] at h
  rw [Polynomial.eval_eq_sum_range, Finset.sum_range_succ] at hx
  rcases Nat.eq_zero_or_pos q.natDegree with h0 | h0
  · rw [h0] at hx
    have : q.leadingCoeff = 0 := by rw [Polynomial.leadingCoeff, h0]; simpa using hx
    rw [this, norm_zero] at hl
    exact zero_ne_one hl
  · have h1 : ‖q.coeff q.natDegree * x ^ q.natDegree‖ = ‖x‖ ^ q.natDegree := by
      rw [norm_mul, norm_pow, Polynomial.coeff_natDegree, hl, one_mul]
    have h2 : ‖∑ i ∈ Finset.range q.natDegree, q.coeff i * x ^ i‖ ≤ ‖x‖ ^ (q.natDegree - 1) := by
      refine IsUltrametricDist.norm_sum_le_of_forall_le_of_nonneg (by positivity) fun i hi => ?_
      rw [norm_mul, norm_pow]
      refine (mul_le_mul (hq i) (pow_le_pow_right₀ h.le (?_ : i ≤ q.natDegree - 1)) (by positivity) zero_le_one).trans_eq
        (one_mul _)
      have := Finset.mem_range.1 hi; omega
    rw [eq_neg_of_add_eq_zero_left hx, norm_neg, h1] at h2
    exact absurd h2 (not_le.2 (pow_lt_pow_right₀ h (by omega)))

/-- A field that is generated by a finite set embeds in an algebraic closure of some `ℚ_p` such that the
given generators become integral. -/
theorem embed {K : Type*} [Field K] [CharZero K] (S : Set K) (hS : S.Finite) (hgen : Subfield.closure S = ⊤) :
    ∃ (p : ℕ) (_ : Fact p.Prime), 3 ≤ p ∧ ∃ φ : K →+* PadicAlgCl p, ∀ s ∈ S, ‖φ s‖ ≤ 1 := by
  classical
  have halg : Algebra.IsAlgebraic (Algebra.adjoin ℤ S) K := by
    refine ⟨fun x => ?_⟩
    have hx : x ∈ Subfield.closure S := by rw [hgen]; trivial
    induction hx using Subfield.closure_induction with
    | mem x hx => exact isAlgebraic_algebraMap (⟨x, Algebra.subset_adjoin hx⟩ : Algebra.adjoin ℤ S)
    | one => exact isAlgebraic_one
    | add x y _ _ hx hy => exact hx.add hy
    | neg x _ hx => exact hx.neg
    | inv x _ hx => exact hx.inv
    | mul x y _ _ hx hy => exact hx.mul hy
  have hind : AlgebraicIndepOn ℤ id (∅ : Set K) :=
    (algebraicIndependent_empty_iff ℤ K).2 (RingHom.injective_int (algebraMap ℤ K))
  obtain ⟨u, -, huS, hu⟩ := exists_isTranscendenceBasis_between (∅ : Set K) S (Set.empty_subset _) hind
  have : Finite u := hS.subset huS
  let P := MvPolynomial u ℤ
  letI : Algebra P K := (aeval ((↑) : u → K) : P →ₐ[ℤ] K).toRingHom.toAlgebra
  have hinjK : Function.Injective (algebraMap P K) := hu.1
  have halgP : Algebra.IsAlgebraic P K := by
    have h1 := hu.isAlgebraic
    refine ⟨fun x => ?_⟩
    obtain ⟨q, hq0, hq⟩ := h1.isAlgebraic x
    refine ⟨q.map (hu.1.aevalEquiv.symm : _ →+* P), ?_, ?_⟩
    · rwa [Ne, Polynomial.map_eq_zero_iff (RingEquiv.injective _)]
    · rw [Polynomial.aeval_def, Polynomial.eval₂_map, ← hq, Polynomial.aeval_def]
      congr 1
      refine RingHom.ext fun y => ?_
      have := hu.1.algebraMap_aevalEquiv (hu.1.aevalEquiv.symm y)
      rw [AlgEquiv.apply_symm_apply] at this
      exact this.symm
  -- a polynomial for each element of `S`
  have h2 (s : K) : ∃ q : Polynomial P, q ≠ 0 ∧ Polynomial.aeval s q = 0 := halgP.isAlgebraic s
  choose q hq0 hq using h2
  let a : P := ∏ s ∈ hS.toFinset, (q s).leadingCoeff
  have ha : a ≠ 0 := Finset.prod_ne_zero_iff.2 fun s _ => Polynomial.leadingCoeff_ne_zero.2 (hq0 s)
  obtain ⟨z, hz⟩ : ∃ z : u → ℤ, eval z a ≠ 0 := by
    by_contra h
    push Not at h
    exact ha (MvPolynomial.funext fun x => by rw [h x, map_zero])
  obtain ⟨p, hpge, hp⟩ := Nat.exists_infinite_primes ((eval z a).natAbs + 3)
  haveI : Fact p.Prime := ⟨hp⟩
  refine ⟨p, ⟨hp⟩, by omega, ?_⟩
  have hzp : ((eval z a : ℤ) : ZMod p) ≠ 0 := by
    rw [Ne, ZMod.intCast_zmod_eq_zero_iff_dvd]
    intro h
    have := Nat.le_of_dvd (Int.natAbs_pos.2 hz) (Int.natCast_dvd.1 h)
    omega
  obtain ⟨x, hx, hxz⟩ := exists_lift p u z
  let ψ : P →+* ℤ_[p] := (aeval x : P →ₐ[ℤ] ℤ_[p]).toRingHom
  let j : ℤ_[p] →+* PadicAlgCl p := (algebraMap ℚ_[p] (PadicAlgCl p)).comp PadicInt.Coe.ringHom
  have hj (y : ℤ_[p]) : ‖j y‖ = ‖y‖ := norm_algebraMap' (PadicAlgCl p) (y : ℚ_[p])
  have hψ (y : P) : PadicInt.toZMod (ψ y) = ((eval z y : ℤ) : ZMod p) := by
    have : (PadicInt.toZMod (p := p)).comp ψ = (Int.castRingHom (ZMod p)).comp (eval z) := by
      refine MvPolynomial.ringHom_ext (fun r => by simp) fun i => ?_
      simp [ψ, hxz]
    exact DFunLike.congr_fun this y
  letI : Algebra P (PadicAlgCl p) := (j.comp ψ).toAlgebra
  have hinjL : Function.Injective (algebraMap P (PadicAlgCl p)) := by
    refine (algebraMap ℚ_[p] (PadicAlgCl p)).injective.comp ?_
    have h3 : Function.Injective (aeval (fun i => (x i : ℚ_[p])) : P →ₐ[ℤ] ℚ_[p]) := hx
    convert h3 using 1
    funext y
    have : (PadicInt.Coe.ringHom (p := p)).comp ψ = (aeval (fun i => (x i : ℚ_[p])) : P →ₐ[ℤ] ℚ_[p]).toRingHom := by
      refine MvPolynomial.ringHom_ext (fun r => by simp) fun i => ?_
      simp [ψ]
    exact DFunLike.congr_fun this y
  haveI : FaithfulSMul P K := (faithfulSMul_iff_algebraMap_injective _ _).2 hinjK
  haveI : FaithfulSMul P (PadicAlgCl p) := (faithfulSMul_iff_algebraMap_injective _ _).2 hinjL
  let φ : K →ₐ[P] PadicAlgCl p := IsAlgClosed.lift
  refine ⟨φ.toRingHom, fun s hs => ?_⟩
  refine root_norm_le ((q s).map (algebraMap P (PadicAlgCl p))) (fun i => ?_) ?_ (x := φ s) ?_
  · rw [Polynomial.coeff_map]
    exact (hj _).trans_le (PadicInt.norm_le_one _)
  · rw [Polynomial.leadingCoeff_map_of_injective hinjL]
    refine (hj _).trans ?_
    rw [← PadicInt.isUnit_iff]
    by_contra h
    have h4 : ψ (q s).leadingCoeff ∈ IsLocalRing.maximalIdeal ℤ_[p] := h
    rw [← PadicInt.ker_toZMod, RingHom.mem_ker, hψ] at h4
    apply hzp
    rw [map_prod, Int.cast_prod]
    exact Finset.prod_eq_zero (hS.mem_toFinset.2 hs) h4
  · rw [Polynomial.eval_map_algebraMap, Polynomial.aeval_algHom_apply, hq, map_zero]

end embedding

/-- The zero set is the union of a finite set and of finitely many full arithmetic progressions
`{r, r + m, r + 2 m, …}` with a common difference `m > 0`. -/
def ZeroSetPeriodic {K : Type*} [Field K] (u : ℕ → K) : Prop :=
  ∃ m : ℕ, 0 < m ∧ ∃ A R : Finset ℕ, {n | u n = 0} = (A : Set ℕ) ∪ {n | ∃ r ∈ R, ∃ k, n = r + m * k}

theorem ZeroSetPeriodic.of_alternative {K : Type*} [Field K] {u : ℕ → K} {m : ℕ} (hm : 0 < m)
    (h : ∀ r, {n | u (r + m * n) = 0}.Infinite → ∀ n, u (r + m * n) = 0) : ZeroSetPeriodic u := by
  classical
  let R := (Finset.range m).filter fun r => {n | u (r + m * n) = 0}.Infinite
  let R' := (Finset.range m).filter fun r => ¬ {n | u (r + m * n) = 0}.Infinite
  have hfin : (⋃ r ∈ R', (fun n => r + m * n) '' {n | u (r + m * n) = 0}).Finite :=
    R'.finite_toSet.biUnion fun r hr => (Set.not_infinite.1 (Finset.mem_filter.1 hr).2).image _
  refine ⟨m, hm, hfin.toFinset, R, ?_⟩
  ext n
  rw [Set.Finite.coe_toFinset]
  constructor
  · intro hn
    have h1 : n % m + m * (n / m) = n := Nat.mod_add_div n m
    have h2 : n % m ∈ Finset.range m := Finset.mem_range.2 (Nat.mod_lt _ hm)
    by_cases h3 : {k | u (n % m + m * k) = 0}.Infinite
    · exact Or.inr ⟨n % m, Finset.mem_filter.2 ⟨h2, h3⟩, n / m, h1.symm⟩
    · refine Or.inl (Set.mem_iUnion₂.2 ⟨n % m, Finset.mem_filter.2 ⟨h2, h3⟩, n / m, ?_, h1⟩)
      rw [Set.mem_ofPred_eq, h1]; exact hn
  · rintro (hn | ⟨r, hr, k, rfl⟩)
    · obtain ⟨r, -, k, hk, rfl⟩ := Set.mem_iUnion₂.1 hn
      exact hk
    · exact h r (Finset.mem_filter.1 hr).2 k

theorem ZeroSetPeriodic.of_shift {K : Type*} [Field K] {u : ℕ → K} (h : ZeroSetPeriodic fun n => u (n + 1)) :
    ZeroSetPeriodic u := by
  classical
  obtain ⟨m, hm, A, R, h⟩ := h
  have h' (n : ℕ) : u (n + 1) = 0 ↔ n ∈ A ∨ ∃ r ∈ R, ∃ k, n = r + m * k := Set.ext_iff.1 h n
  refine ⟨m, hm, A.image (· + 1) ∪ (if u 0 = 0 then {0} else ∅), R.image (· + 1), ?_⟩
  ext n
  rw [Set.mem_ofPred_eq, Set.mem_union, Finset.mem_coe, Set.mem_ofPred_eq, Finset.mem_union]
  rcases n with - | n
  · constructor
    · intro h0; left; right; rw [if_pos h0]; simp
    · rintro ((h0 | h0) | ⟨r, hr, k, hk⟩)
      · obtain ⟨a, -, ha⟩ := Finset.mem_image.1 h0; omega
      · by_contra h1; rw [if_neg h1] at h0; simp at h0
      · obtain ⟨a, -, rfl⟩ := Finset.mem_image.1 hr; omega
  · rw [h']
    constructor
    · rintro (h0 | ⟨r, hr, k, rfl⟩)
      · exact Or.inl (Or.inl (Finset.mem_image_of_mem _ h0))
      · exact Or.inr ⟨r + 1, Finset.mem_image_of_mem _ hr, k, by ring⟩
    · rintro ((h0 | h0) | ⟨r, hr, k, hk⟩)
      · obtain ⟨a, ha, ha'⟩ := Finset.mem_image.1 h0
        left; rwa [show n = a by omega]
      · split_ifs at h0 <;> simp at h0
      · obtain ⟨a, ha, rfl⟩ := Finset.mem_image.1 hr
        exact Or.inr ⟨a, ha, k, by omega⟩

theorem main_generated {K : Type*} [Field K] [CharZero K] {e : ℕ} (c : Fin (e + 1) → K) (h0 : c 0 ≠ 0) (u : ℕ → K)
    (hu : ∀ n, u (n + (e + 1)) = ∑ i, c i * u (n + i)) (S : Set K) (hS : S.Finite)
    (hgen : Subfield.closure S = ⊤) (hcS : ∀ i, c i ∈ S) (hc0S : (c 0)⁻¹ ∈ S) (huS : ∀ n < e + 1, u n ∈ S) :
    ZeroSetPeriodic u := by
  obtain ⟨p, hp, h3, φ, hφ⟩ := embed S hS hgen
  let L : IntermediateField ℚ_[p] (PadicAlgCl p) := IntermediateField.adjoin ℚ_[p] (φ '' S)
  have hL (x : K) : φ x ∈ L := by
    have h1 : Subfield.closure S ≤ L.toSubfield.comap φ :=
      Subfield.closure_le.2 fun s hs => IntermediateField.subset_adjoin _ _ (Set.mem_image_of_mem _ hs)
    exact h1 (by rw [hgen]; trivial)
  haveI : Finite (φ '' S) := hS.image φ
  haveI : FiniteDimensional ℚ_[p] L :=
    IntermediateField.finiteDimensional_adjoin fun x _ => Algebra.IsIntegral.isIntegral x
  letI : NormedAlgebra ℚ_[p] L := SubalgebraClass.toNormedAlgebra L
  haveI : IsUltrametricDist L := ⟨fun x y z => IsUltrametricDist.dist_triangle_max (x : PadicAlgCl p) y z⟩
  haveI : ProperSpace L := FiniteDimensional.proper ℚ_[p] L
  haveI : CompleteSpace L := FiniteDimensional.complete ℚ_[p] L
  let φ' : K →+* L := φ.codRestrict L hL
  have hφ' (x : K) : ‖φ' x‖ = ‖φ x‖ := rfl
  have hu' (n : ℕ) : φ' (u (n + (e + 1))) = ∑ i, φ' (c i) * φ' (u (n + i)) := by
    rw [hu, map_sum]; exact Finset.sum_congr rfl fun i _ => map_mul _ _ _
  have hu1 (n : ℕ) : ‖φ' (u n)‖ ≤ 1 := by
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      rcases lt_or_ge n (e + 1) with h | h
      · exact hφ _ (huS n h)
      · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le' h
        rw [hu']
        exact sum_le _ _ zero_le_one fun i _ => mul_le_one' (hφ _ (hcS i)) (ih _ (by have := i.2; omega))
  obtain ⟨m, hm, h⟩ := padic_case (L := L) h3 (fun i => φ' (c i)) (fun i => hφ _ (hcS i))
    ((map_ne_zero φ').2 h0) (by rw [← map_inv₀]; exact hφ _ hc0S) (fun n => φ' (u n)) hu1 hu'
  refine ZeroSetPeriodic.of_alternative hm fun r hr n => ?_
  simp only [map_eq_zero] at h
  exact h r hr n

theorem main_case {K : Type*} [Field K] [CharZero K] {e : ℕ} (c : Fin (e + 1) → K) (h0 : c 0 ≠ 0) (u : ℕ → K)
    (hu : ∀ n, u (n + (e + 1)) = ∑ i, c i * u (n + i)) : ZeroSetPeriodic u := by
  let S : Set K := Set.range c ∪ {(c 0)⁻¹} ∪ (u '' Set.Iio (e + 1))
  have hS : S.Finite := ((Set.finite_range c).union (Set.finite_singleton _)).union ((Set.finite_Iio _).image u)
  let F := Subfield.closure S
  have hSF : S ⊆ F := Subfield.subset_closure
  have hcS (i) : c i ∈ S := Or.inl (Or.inl ⟨i, rfl⟩)
  have huS (n) (hn : n < e + 1) : u n ∈ S := Or.inr ⟨n, hn, rfl⟩
  have huF (n : ℕ) : u n ∈ F := by
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      rcases lt_or_ge n (e + 1) with h | h
      · exact hSF (huS n h)
      · obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le' h
        rw [hu]
        exact sum_mem fun i _ => mul_mem (hSF (hcS i)) (ih _ (by have := i.2; omega))
  have hgen : Subfield.closure ((↑) ⁻¹' S : Set F) = ⊤ := by
    refine eq_top_iff.2 fun x _ => ?_
    obtain ⟨x, hx⟩ := x
    induction hx using Subfield.closure_induction with
    | mem x hx => exact Subfield.subset_closure hx
    | one => exact one_mem _
    | add x y _ _ hx hy => exact add_mem (hx trivial) (hy trivial)
    | neg x _ hx => exact neg_mem (hx trivial)
    | inv x _ hx => exact inv_mem (hx trivial)
    | mul x y _ _ hx hy => exact mul_mem (hx trivial) (hy trivial)
  have h := main_generated (K := F) (fun i => ⟨c i, hSF (hcS i)⟩) (fun h => h0 (congrArg Subtype.val h))
    (fun n => ⟨u n, huF n⟩) (fun n => Subtype.ext (by simpa using hu n)) _
    (hS.preimage Subtype.val_injective.injOn) hgen hcS (Or.inl (Or.inr rfl)) huS
  obtain ⟨m, hm, A, R, h⟩ := h
  refine ⟨m, hm, A, R, ?_⟩
  rw [← h]
  ext n
  exact (Subtype.ext_iff (a1 := (⟨u n, huF n⟩ : F)) (a2 := 0)).symm

/-- Q2374733, **Skolem–Mahler–Lech theorem**: let `K` be a field of characteristic `0` and let `u : ℕ → K` satisfy a
linear recurrence `u (n + d) = c₀ u n + c₁ u (n + 1) + … + c_{d-1} u (n + d - 1)` with constant coefficients in `K`
(no condition on `c₀`). Then the set of zeros `{n | u n = 0}` is the union of a finite set and of finitely many full
arithmetic progressions `{r + m k | k ∈ ℕ}`, where `m > 0`. -/
theorem skolem_mahler_lech {K : Type*} [Field K] [CharZero K] (d : ℕ) (c : Fin d → K) (u : ℕ → K)
    (hu : ∀ n, u (n + d) = ∑ i, c i * u (n + i)) :
    ∃ m : ℕ, 0 < m ∧ ∃ A R : Finset ℕ,
      {n | u n = 0} = (A : Set ℕ) ∪ {n | ∃ r ∈ R, ∃ k : ℕ, n = r + m * k} := by
  change ZeroSetPeriodic u
  induction d generalizing u with
  | zero =>
    refine ZeroSetPeriodic.of_alternative one_pos fun r _ n => ?_
    simpa using hu (r + 1 * n)
  | succ e ih =>
    by_cases h0 : c 0 = 0
    · refine ZeroSetPeriodic.of_shift (ih (fun i => c i.succ) _ fun n => ?_)
      have h1 := hu n
      rw [Fin.sum_univ_succ, h0, zero_mul, zero_add] at h1
      rw [show n + e + 1 = n + (e + 1) by ring, h1]
      exact Finset.sum_congr rfl fun i _ => by rw [Fin.val_succ]; rfl
    · exact main_case c h0 u hu

end Thousand.Number3SkolemMahlerLech
