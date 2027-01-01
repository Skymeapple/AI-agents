import Mathlib

/-! # The canonical ensemble on a finite state space -/

namespace Discipline.Gibbs

open Real Finset Filter Topology

variable {ι : Type*} [Fintype ι]

/-- `p` is a probability distribution on the finite set of states. -/
structure IsProb (p : ι → ℝ) : Prop where
  nonneg : ∀ i, 0 ≤ p i
  sum_eq_one : ∑ i, p i = 1

/-- Gibbs-Shannon entropy `-∑ p log p` (in units of Boltzmann's constant; `0 log 0 = 0`). -/
noncomputable def entropy (p : ι → ℝ) : ℝ := ∑ i, negMulLog (p i)

/-- Mean energy of the distribution `p` for the energy levels `E`. -/
def meanEnergy (E p : ι → ℝ) : ℝ := ∑ i, p i * E i

/-- Variance of the energy. -/
def varEnergy (E p : ι → ℝ) : ℝ := ∑ i, p i * (E i - meanEnergy E p) ^ 2

/-- Partition function `Z(β) = ∑ exp (-β E)`. -/
noncomputable def Z (E : ι → ℝ) (β : ℝ) : ℝ := ∑ i, exp (-β * E i)

/-- The Gibbs distribution `exp (-β E) / Z(β)`. -/
noncomputable def gibbs (E : ι → ℝ) (β : ℝ) (i : ι) : ℝ := exp (-β * E i) / Z E β

section
variable [Nonempty ι] (E : ι → ℝ) (β : ℝ)

theorem Z_pos : 0 < Z E β := sum_pos (fun _ _ => exp_pos _) univ_nonempty

theorem gibbs_pos (i : ι) : 0 < gibbs E β i := div_pos (exp_pos _) (Z_pos E β)

theorem gibbs_isProb : IsProb (gibbs E β) where
  nonneg i := (gibbs_pos E β i).le
  sum_eq_one := by
    simp only [gibbs, ← sum_div]; exact div_self (Z_pos E β).ne'

theorem log_gibbs (i : ι) : log (gibbs E β i) = -β * E i - log (Z E β) := by
  rw [gibbs, log_div (exp_pos _).ne' (Z_pos E β).ne', log_exp]

theorem entropy_gibbs : entropy (gibbs E β) = β * meanEnergy E (gibbs E β) + log (Z E β) := by
  have h := (gibbs_isProb E β).sum_eq_one
  have : ∀ i, negMulLog (gibbs E β i) = β * (gibbs E β i * E i) + log (Z E β) * gibbs E β i :=
    fun i => by rw [negMulLog, log_gibbs]; ring
  simp only [entropy, this, sum_add_distrib, ← mul_sum, h, mul_one, meanEnergy]
end

theorem gibbs_ineq {x g : ℝ} (hx : 0 ≤ x) (hg : 0 < g) :
    negMulLog x ≤ -x * log g + (g - x) ∧ (negMulLog x = -x * log g + (g - x) → x = g) := by
  rcases hx.eq_or_lt with rfl | hx
  · simp [hg.le, hg.ne]
  have e : -x * log g + (g - x) - negMulLog x = x * (g / x - 1 - log (g / x)) := by
    rw [negMulLog, log_div hg.ne' hx.ne']; field_simp; ring
  have h1 := log_le_sub_one_of_pos (div_pos hg hx)
  refine ⟨by nlinarith [mul_nonneg hx.le (sub_nonneg.2 h1)], fun h => ?_⟩
  by_contra hne
  have h2 := log_lt_sub_one_of_pos (div_pos hg hx) (fun h => hne ((div_eq_one_iff_eq hx.ne').1 h).symm)
  nlinarith [mul_pos hx (sub_pos.2 h2)]

/-- Entry 8, **the Gibbs distribution maximises the entropy**: among the probability distributions with
the same mean energy as the Gibbs distribution at inverse temperature `β`, the latter has the largest
entropy and is the only one that attains it. -/
theorem gibbs_maximises [Nonempty ι] (E : ι → ℝ) (β : ℝ) {p : ι → ℝ} (hp : IsProb p)
    (hE : meanEnergy E p = meanEnergy E (gibbs E β)) :
    entropy p ≤ entropy (gibbs E β) ∧ (entropy p = entropy (gibbs E β) → p = gibbs E β) := by
  set g := gibbs E β with hgd
  have hg := gibbs_isProb E β
  have hineq := fun i => gibbs_ineq (hp.nonneg i) (gibbs_pos E β i)
  have hsum : ∑ i, (-p i * log (g i) + (g i - p i)) = entropy g := by
    have : ∀ i, -p i * log (g i) + (g i - p i) =
        β * (p i * E i) + log (Z E β) * p i + (g i - p i) := fun i => by rw [hgd, log_gibbs]; ring
    simp only [this, sum_add_distrib, sum_sub_distrib, ← mul_sum, hp.sum_eq_one]
    rw [hgd, hg.sum_eq_one, entropy_gibbs, ← hE, meanEnergy]; ring
  have hle : entropy p ≤ entropy g := by
    rw [← hsum]; exact sum_le_sum fun i _ => (hineq i).1
  refine ⟨hle, fun h => funext fun i => (hineq i).2 ?_⟩
  rw [← hsum, entropy] at h
  exact (sum_eq_sum_iff_of_le fun i _ => (hineq i).1).1 h i (mem_univ i)

theorem hasDerivAt_Z (E : ι → ℝ) (β : ℝ) : HasDerivAt (Z E) (-∑ i, exp (-β * E i) * E i) β := by
  have : HasDerivAt (Z E) (∑ i, exp (-β * E i) * (-1 * E i)) β :=
    HasDerivAt.fun_sum fun i _ => (((hasDerivAt_id β).neg.mul_const (E i)).exp)
  refine this.congr_deriv ?_
  rw [← sum_neg_distrib]; exact sum_congr rfl fun i _ => by ring

/-- Entry 8, **energy from the partition function**: `U = -d(log Z)/dβ`. -/
theorem meanEnergy_eq [Nonempty ι] (E : ι → ℝ) (β : ℝ) :
    HasDerivAt (fun b => log (Z E b)) (-meanEnergy E (gibbs E β)) β := by
  refine ((hasDerivAt_Z E β).log (Z_pos E β).ne').congr_deriv ?_
  simp only [meanEnergy, gibbs, neg_div, sum_div]
  exact congrArg _ (sum_congr rfl fun i _ => by ring)

theorem varEnergy_eq_sub {E p : ι → ℝ} (hp : IsProb p) :
    varEnergy E p = ∑ i, p i * E i ^ 2 - meanEnergy E p ^ 2 := by
  have : ∀ i, p i * (E i - meanEnergy E p) ^ 2 =
      p i * E i ^ 2 - 2 * meanEnergy E p * (p i * E i) + meanEnergy E p ^ 2 * p i := fun i => by ring
  simp only [varEnergy, this, sum_add_distrib, sum_sub_distrib, ← mul_sum, hp.sum_eq_one]
  rw [show ∑ i, p i * E i = meanEnergy E p from rfl]; ring

/-- The derivative of the mean energy is minus the variance of the energy. -/
theorem hasDerivAt_meanEnergy [Nonempty ι] (E : ι → ℝ) (β : ℝ) :
    HasDerivAt (fun b => meanEnergy E (gibbs E b)) (-varEnergy E (gibbs E β)) β := by
  have h1 : HasDerivAt (fun b => ∑ i, exp (-b * E i) * E i) (-∑ i, exp (-β * E i) * E i ^ 2) β := by
    have : HasDerivAt (fun b => ∑ i, exp (-b * E i) * E i) (∑ i, exp (-β * E i) * (-1 * E i) * E i) β :=
      HasDerivAt.fun_sum fun i _ => (((hasDerivAt_id β).neg.mul_const (E i)).exp).mul_const _
    refine this.congr_deriv ?_
    rw [← sum_neg_distrib]; exact sum_congr rfl fun i _ => by ring
  have hZ := (Z_pos E β).ne'
  have h2 := h1.fun_div (hasDerivAt_Z E β) hZ
  have e : ∀ (f : ι → ℝ) b, ∑ i, gibbs E b i * f i = (∑ i, exp (-b * E i) * f i) / Z E b :=
    fun f b => by rw [sum_div]; exact sum_congr rfl fun i _ => by rw [gibbs]; ring
  have e1 : (fun b => meanEnergy E (gibbs E b)) = fun b => (∑ i, exp (-b * E i) * E i) / Z E b :=
    funext fun b => e E b
  rw [e1]
  refine h2.congr_deriv ?_
  rw [varEnergy_eq_sub (gibbs_isProb E β), meanEnergy, e E, e fun i => E i ^ 2]
  field_simp; ring

/-- Entry 8, **energy fluctuations from the partition function**: `Var(E) = d²(log Z)/dβ²`. -/
theorem varEnergy_eq [Nonempty ι] (E : ι → ℝ) (β : ℝ) :
    deriv (deriv fun b => log (Z E b)) β = varEnergy E (gibbs E β) := by
  have : (deriv fun b => log (Z E b)) = fun b => -meanEnergy E (gibbs E b) :=
    funext fun b => (meanEnergy_eq E b).deriv
  rw [this, (hasDerivAt_meanEnergy E β).fun_neg.deriv, neg_neg]

theorem varEnergy_pos [Nonempty ι] {E : ι → ℝ} {i j : ι} (h : E i ≠ E j) (β : ℝ) :
    0 < varEnergy E (gibbs E β) := by
  have h0 : ∀ k ∈ univ, 0 ≤ gibbs E β k * (E k - meanEnergy E (gibbs E β)) ^ 2 := fun k _ =>
    mul_nonneg (gibbs_pos E β k).le (sq_nonneg _)
  obtain ⟨k, hk⟩ : ∃ k, E k ≠ meanEnergy E (gibbs E β) := by
    by_contra hall; push Not at hall; exact h ((hall i).trans (hall j).symm)
  exact sum_pos' h0 ⟨k, mem_univ k, mul_pos (gibbs_pos E β k) (by have := sub_ne_zero.2 hk; positivity)⟩

/-- Entry 8, every energy `U` strictly between the lowest and the highest level is the mean energy of
the Gibbs distribution for exactly one inverse temperature `β` (of either sign). Together with
`gibbs_maximises`: at given mean energy the maximiser of the entropy exists, is unique and is a Gibbs
distribution. -/
theorem existsUnique_beta {E : ι → ℝ} {U : ℝ} {i j : ι} (hi : E i < U) (hj : U < E j) :
    ∃! β : ℝ, meanEnergy E (gibbs E β) = U := by
  haveI : Nonempty ι := ⟨i⟩
  have hanti : StrictAnti fun b => meanEnergy E (gibbs E b) :=
    strictAnti_of_deriv_neg fun b => by
      rw [(hasDerivAt_meanEnergy E b).deriv, neg_lt_zero]
      exact varEnergy_pos (hi.trans hj).ne b
  -- `β` is the minimum point of the coercive function `∑ exp (-β (E - U))`
  set F : ℝ → ℝ := Z fun k => E k - U with hF
  have hFd := hasDerivAt_Z fun k => E k - U
  have hcont : Continuous F := continuous_iff_continuousAt.2 fun b => (hFd b).continuousAt
  have hle : ∀ k b, exp (-b * (E k - U)) ≤ F b := fun k b =>
    single_le_sum (f := fun k => exp (-b * (E k - U))) (fun _ _ => (exp_pos _).le) (mem_univ k)
  have htop : Tendsto F (cocompact ℝ) atTop := by
    rw [cocompact_eq_atBot_atTop, tendsto_sup]
    constructor
    · refine tendsto_atTop_mono (hle j) (tendsto_exp_atTop.comp ?_)
      exact (tendsto_neg_atBot_atTop).atTop_mul_const (sub_pos.2 hj)
    · refine tendsto_atTop_mono (hle i) (tendsto_exp_atTop.comp ?_)
      exact (tendsto_neg_atTop_atBot).atBot_mul_const_of_neg (sub_neg.2 hi)
  obtain ⟨β, hβ⟩ := hcont.exists_forall_le htop
  have h0 : ∑ k, exp (-β * (E k - U)) * (E k - U) = 0 := by
    have h1 : IsLocalMin F β := Eventually.of_forall hβ
    simpa using h1.hasDerivAt_eq_zero (hFd β)
  have hmean : meanEnergy E (gibbs E β) = U := by
    have h2 : ∑ k, gibbs E β k * (E k - U) = 0 := by
      have : ∀ k, gibbs E β k * (E k - U) =
          exp (-β * U) / Z E β * (exp (-β * (E k - U)) * (E k - U)) := fun k => by
        have : exp (-β * E k) = exp (-β * U) * exp (-β * (E k - U)) := by
          rw [← exp_add]; congr 1; ring
        rw [gibbs, this]; ring
      simp only [this, ← mul_sum, h0, mul_zero]
    simp only [mul_sub, sum_sub_distrib, ← sum_mul, (gibbs_isProb E β).sum_eq_one] at h2
    rw [meanEnergy]; linarith
  exact ⟨β, hmean, fun b hb => hanti.injective (hb.trans hmean.symm)⟩

end Discipline.Gibbs
