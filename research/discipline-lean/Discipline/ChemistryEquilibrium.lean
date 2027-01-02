import Mathlib

/-! # Chemical equilibrium of an ideal mixture (19)

One reaction with stoichiometric numbers `ν i` (positive for products, negative for reactants, zero
for inert species) takes place at fixed temperature and pressure in an ideal mixture. At extent `ξ`
the amounts are `a i + ν i ξ`. The chemical potential of species `i` is `μ i + R T log (x i)`, where
`x i` is its mole fraction and `μ i` its potential as a pure substance at that temperature and
pressure. -/

namespace Discipline.Equilibrium

open Set Filter Topology Finset

variable {ι : Type*} [Fintype ι]

/-- Amount of species `i` at extent `ξ`. -/
def amount (a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) (i : ι) : ℝ := a i + ν i * ξ

/-- Total amount of substance at extent `ξ`. -/
def total (a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) : ℝ := ∑ i, amount a ν ξ i

/-- Gibbs energy of the ideal mixture at extent `ξ` (with the convention `0 log 0 = 0`). `RT` stands
for the product of gas constant and temperature. -/
noncomputable def gibbs (RT : ℝ) (μ a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) : ℝ :=
  ∑ i, amount a ν ξ i * (μ i + RT * Real.log (amount a ν ξ i / total a ν ξ))

/-- The extents of reaction at which no amount is negative. -/
def feasible (a : ι → ℝ) (ν : ι → ℤ) : Set ℝ := {ξ | ∀ i, 0 ≤ amount a ν ξ i}

/-- Standard reaction Gibbs energy. -/
def deltaG (μ : ι → ℝ) (ν : ι → ℤ) : ℝ := ∑ i, ν i * μ i

/-- The equilibrium constant. -/
noncomputable def equilibriumConstant (RT : ℝ) (μ : ι → ℝ) (ν : ι → ℤ) : ℝ :=
  Real.exp (-deltaG μ ν / RT)

/-- The reaction quotient, in mole fractions. -/
noncomputable def quotient (a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) : ℝ :=
  ∏ i, (amount a ν ξ i / total a ν ξ) ^ ν i

/-- Reaction Gibbs energy, the slope of `gibbs`. -/
noncomputable def slope (RT : ℝ) (μ a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) : ℝ :=
  ∑ i, ν i * (μ i + RT * (Real.log (amount a ν ξ i) - Real.log (total a ν ξ)))

variable {RT : ℝ} {μ a : ι → ℝ} {ν : ι → ℤ}

theorem amount_hasDerivAt (a : ι → ℝ) (ν : ι → ℤ) (i : ι) (ξ : ℝ) :
    HasDerivAt (fun ξ => amount a ν ξ i) (ν i) ξ := by
  simpa [amount] using ((hasDerivAt_id ξ).const_mul (ν i : ℝ)).const_add (a i)

theorem total_hasDerivAt (a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) :
    HasDerivAt (total a ν) (∑ i, (ν i : ℝ)) ξ :=
  HasDerivAt.fun_sum fun i _ => amount_hasDerivAt a ν i ξ

theorem amount_convex (x y s : ℝ) (i : ι) :
    amount a ν ((1 - s) * x + s * y) i = (1 - s) * amount a ν x i + s * amount a ν y i := by
  simp only [amount]; ring

/-- Strictly between a feasible point and an interior point all amounts are positive. -/
theorem amount_pos {x y z : ℝ} (hx : x ∈ feasible a ν) (hy : ∀ i, 0 < amount a ν y i)
    (hz : z ∈ uIcc x y) (hne : z ≠ x) (i : ι) : 0 < amount a ν z i := by
  rw [← segment_eq_uIcc] at hz
  obtain ⟨s, t, hs, ht, hst, rfl⟩ := hz
  have : s = 1 - t := by linarith
  subst this
  simp only [smul_eq_mul] at hne ⊢
  rw [amount_convex]
  have ht' : 0 < t := lt_of_le_of_ne ht fun h => hne (by rw [← h]; ring)
  exact add_pos_of_nonneg_of_pos (mul_nonneg hs (hx i)) (mul_pos ht' (hy i))

theorem gibbs_hasDerivAt [Nonempty ι] {ξ : ℝ} (h : ∀ i, 0 < amount a ν ξ i) :
    HasDerivAt (gibbs RT μ a ν) (slope RT μ a ν ξ) ξ := by
  have hN : 0 < total a ν ξ := sum_pos (fun i _ => h i) univ_nonempty
  have h1 : HasDerivAt (gibbs RT μ a ν) (∑ i, ((ν i : ℝ) * (μ i + RT * Real.log (amount a ν ξ i /
      total a ν ξ)) + amount a ν ξ i * (RT * (((ν i : ℝ) * total a ν ξ -
        amount a ν ξ i * ∑ j, (ν j : ℝ)) / total a ν ξ ^ 2 / (amount a ν ξ i / total a ν ξ))))) ξ :=
    HasDerivAt.fun_sum fun i _ => (amount_hasDerivAt a ν i ξ).mul
      (((((amount_hasDerivAt a ν i ξ).div (total_hasDerivAt a ν ξ) hN.ne').log
        (div_pos (h i) hN).ne').const_mul RT).const_add (μ i))
  refine h1.congr_deriv ?_
  have e : ∀ i, amount a ν ξ i * (RT * (((ν i : ℝ) * total a ν ξ -
        amount a ν ξ i * ∑ j, (ν j : ℝ)) / total a ν ξ ^ 2 / (amount a ν ξ i / total a ν ξ))) =
      RT * (ν i : ℝ) - RT * (∑ j, (ν j : ℝ)) / total a ν ξ * amount a ν ξ i := fun i => by
    have := (h i).ne'
    have := hN.ne'
    field_simp
  rw [sum_add_distrib, sum_congr rfl fun i _ => e i, sum_sub_distrib, ← mul_sum, ← mul_sum,
    show ∑ i, amount a ν ξ i = total a ν ξ from rfl, div_mul_cancel₀ _ hN.ne', sub_self, add_zero]
  exact sum_congr rfl fun i _ => by rw [Real.log_div (h i).ne' hN.ne']

theorem gibbs_continuousOn (hex : ∃ i, ν i ≠ 0) (hsum : ∀ ξ ∈ feasible a ν, 0 < total a ν ξ) :
    ContinuousOn (gibbs RT μ a ν) (feasible a ν) := by
  have ca : ∀ i, Continuous fun ξ => amount a ν ξ i := fun i => by unfold amount; fun_prop
  have ct : Continuous (total a ν) := by unfold total amount; fun_prop
  have e : EqOn (gibbs RT μ a ν) (fun ξ => ∑ i, (amount a ν ξ i * μ i +
      RT * (amount a ν ξ i * Real.log (amount a ν ξ i) - amount a ν ξ i * Real.log (total a ν ξ))))
      (feasible a ν) := fun ξ hξ => by
    refine sum_congr rfl fun i _ => ?_
    rcases (hξ i).eq_or_lt with h | h
    · rw [← h]; simp
    · rw [Real.log_div h.ne' (hsum ξ hξ).ne']; ring
  refine ContinuousOn.congr ?_ e
  refine continuousOn_finsetSum _ fun i _ => ((ca i).mul continuous_const).continuousOn.add
    (continuousOn_const.mul (ContinuousOn.sub (Real.continuous_mul_log.comp (ca i)).continuousOn
      ((ca i).continuousOn.mul (ct.continuousOn.log fun ξ hξ => (hsum ξ hξ).ne'))))

/-- The slope is strictly increasing where all amounts are positive, if there are both reactants and
products. -/
theorem slope_deriv_pos [Nonempty ι] (hRT : 0 < RT) (hprod : ∃ i, 0 < ν i) (hreac : ∃ i, ν i < 0) {ξ : ℝ}
    (h : ∀ i, 0 < amount a ν ξ i) : ∃ D > 0, HasDerivAt (slope RT μ a ν) D ξ := by
  have hN : 0 < total a ν ξ := sum_pos (fun i _ => h i) univ_nonempty
  set s := (∑ j, (ν j : ℝ)) / total a ν ξ with hs
  refine ⟨RT * ∑ i, amount a ν ξ i * (ν i / amount a ν ξ i - s) ^ 2, ?_, ?_⟩
  · refine mul_pos hRT (sum_pos' (fun i _ => mul_nonneg (h i).le (sq_nonneg _)) ?_)
    by_contra hcon
    push Not at hcon
    have h0 : ∀ i, (ν i : ℝ) / amount a ν ξ i = s := fun i => by
      by_contra hne
      exact absurd (mul_pos (h i) (pow_pos (abs_pos.2 (sub_ne_zero.2 hne)) 2))
        (by rw [sq_abs]; exact not_lt.2 (hcon i (mem_univ i)))
    obtain ⟨i, hi⟩ := hprod
    obtain ⟨j, hj⟩ := hreac
    have h1 : 0 < (ν i : ℝ) / amount a ν ξ i := div_pos (by exact_mod_cast hi) (h i)
    have h2 : (ν j : ℝ) / amount a ν ξ j < 0 := div_neg_of_neg_of_pos (by exact_mod_cast hj) (h j)
    rw [h0] at h1 h2
    linarith
  · have h1 : HasDerivAt (slope RT μ a ν) (∑ i, (ν i : ℝ) * (RT * (ν i / amount a ν ξ i -
        (∑ j, (ν j : ℝ)) / total a ν ξ))) ξ :=
      HasDerivAt.fun_sum fun i _ => ((((amount_hasDerivAt a ν i ξ).log (h i).ne').sub
        ((total_hasDerivAt a ν ξ).log hN.ne')).const_mul RT |>.const_add (μ i)).const_mul _
    refine h1.congr_deriv ?_
    rw [← hs]
    have e : ∀ i, amount a ν ξ i * (ν i / amount a ν ξ i - s) ^ 2 =
        ν i * (ν i / amount a ν ξ i - s) - s * ν i + s ^ 2 * amount a ν ξ i := fun i => by
      have := (h i).ne'
      field_simp
      ring
    have h2 : ∑ j, (ν j : ℝ) = s * total a ν ξ := by rw [hs, div_mul_cancel₀ _ hN.ne']
    rw [sum_congr rfl fun i _ => e i, sum_add_distrib, sum_sub_distrib, ← mul_sum, ← mul_sum,
      show ∑ i, amount a ν ξ i = total a ν ξ from rfl, h2,
      show ∀ x : ℝ, x - s * (s * total a ν ξ) + s ^ 2 * total a ν ξ = x by intro x; ring, mul_sum]
    exact sum_congr rfl fun i _ => by ring

/-- Near the left end of the feasible interval, where some amount vanishes, the slope is negative. -/
theorem exists_slope_neg (hRT : 0 < RT) {lo ξ₀ : ℝ} (hlt : lo < ξ₀) (hlo : lo ∈ feasible a ν)
    (h₀ : ∀ i, 0 < amount a ν ξ₀ i) (hN : 0 < total a ν lo) {i₀ : ι} (hi₀ : amount a ν lo i₀ = 0) :
    ∃ ξ ∈ Ioo lo ξ₀, slope RT μ a ν ξ < 0 := by
  classical
  have hν : 0 < (ν i₀ : ℝ) := by
    have := h₀ i₀
    have e : amount a ν ξ₀ i₀ = amount a ν lo i₀ + ν i₀ * (ξ₀ - lo) := by simp only [amount]; ring
    rw [e, hi₀, zero_add] at this
    exact (pos_iff_pos_of_mul_pos this).2 (by linarith)
  have ct : Continuous (total a ν) := by unfold total amount; fun_prop
  -- upper bound for the slope
  let U : ℝ → ℝ := fun ξ => ν i₀ * RT * Real.log (amount a ν ξ i₀) +
    ((∑ i, ν i * μ i) + ∑ i ∈ Finset.univ.erase i₀, ν i * RT * Real.log (amount a ν ξ₀ i)) -
      RT * (∑ i, (ν i : ℝ)) * Real.log (total a ν ξ)
  have hle : ∀ ξ ∈ Ioo lo ξ₀, slope RT μ a ν ξ ≤ U ξ := fun ξ hξ => by
    have hp : ∀ i, 0 < amount a ν ξ i := amount_pos hlo h₀
      (by rw [uIcc_of_le hlt.le]; exact Ioo_subset_Icc_self hξ) hξ.1.ne'
    have e : slope RT μ a ν ξ = ν i₀ * RT * Real.log (amount a ν ξ i₀) +
        ((∑ i, ν i * μ i) + ∑ i ∈ Finset.univ.erase i₀, ν i * RT * Real.log (amount a ν ξ i)) -
        RT * (∑ i, (ν i : ℝ)) * Real.log (total a ν ξ) := by
      have : slope RT μ a ν ξ = (∑ i, ν i * μ i) + (∑ i, ν i * RT * Real.log (amount a ν ξ i)) -
          RT * (∑ i, (ν i : ℝ)) * Real.log (total a ν ξ) := by
        rw [slope, mul_sum, sum_mul, ← sum_add_distrib, ← sum_sub_distrib]
        exact sum_congr rfl fun i _ => by ring
      rw [this, ← add_sum_erase _ (fun i => ν i * RT * Real.log (amount a ν ξ i)) (mem_univ i₀)]; ring
    rw [e]
    simp only [U]
    refine sub_le_sub_right (add_le_add_right (add_le_add_right (sum_le_sum fun i _ => ?_) _) _) _
    have e2 : amount a ν ξ₀ i - amount a ν ξ i = ν i * (ξ₀ - ξ) := by simp only [amount]; ring
    have h3 : 0 < ξ₀ - ξ := by linarith [hξ.2]
    rcases le_total 0 (ν i : ℝ) with h | h
    · exact mul_le_mul_of_nonneg_left (Real.log_le_log (hp i) (by nlinarith [mul_nonneg h h3.le]))
        (mul_nonneg h hRT.le)
    · exact mul_le_mul_of_nonpos_left (Real.log_le_log (h₀ i)
        (by nlinarith [mul_nonneg (neg_nonneg.2 h) h3.le])) (mul_nonpos_of_nonpos_of_nonneg h hRT.le)
  have hU : Tendsto U (𝓝[>] lo) atBot := by
    have h1 : Tendsto (fun ξ => amount a ν ξ i₀) (𝓝[>] lo) (𝓝[≠] 0) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
      · have := ((amount_hasDerivAt a ν i₀ lo).continuousAt.tendsto).mono_left
          (nhdsWithin_le_nhds (s := Ioi lo))
        rwa [hi₀] at this
      · filter_upwards [Ioo_mem_nhdsGT hlt] with ξ hξ
        exact (amount_pos hlo h₀ (by rw [uIcc_of_le hlt.le]; exact Ioo_subset_Icc_self hξ)
          hξ.1.ne' i₀).ne'
    have h2 : Tendsto (fun ξ => RT * (∑ i, (ν i : ℝ)) * Real.log (total a ν ξ)) (𝓝[>] lo)
        (𝓝 (RT * (∑ i, (ν i : ℝ)) * Real.log (total a ν lo))) :=
      (((ct.continuousAt.log hN.ne').tendsto).mono_left nhdsWithin_le_nhds).const_mul _
    have h3 := (Real.tendsto_log_nhdsNE_zero.comp h1).const_mul_atBot (mul_pos hν hRT)
    exact (tendsto_atBot_add_const_right _ ((∑ i, ν i * μ i) +
      ∑ i ∈ Finset.univ.erase i₀, ν i * RT * Real.log (amount a ν ξ₀ i)) h3).atBot_add h2.neg
  obtain ⟨ξ, hξ, hmem⟩ := ((hU.eventually_lt_atBot 0).and (Ioo_mem_nhdsGT hlt)).exists
  exact ⟨ξ, hmem, (hle ξ hmem).trans_lt hξ⟩

/-- Reversing the reaction. -/
theorem amount_neg (a : ι → ℝ) (ν : ι → ℤ) (ξ : ℝ) (i : ι) :
    amount a (fun i => -ν i) (-ξ) i = amount a ν ξ i := by simp [amount]

theorem slope_neg (ξ : ℝ) : slope RT μ a (fun i => -ν i) (-ξ) = -slope RT μ a ν ξ := by
  simp only [slope, total, amount_neg, Int.cast_neg, neg_mul, sum_neg_distrib]

/-- Mass action: the slope vanishes exactly when the reaction quotient is the equilibrium constant. -/
theorem slope_eq_zero_iff [Nonempty ι] (hRT : 0 < RT) {ξ : ℝ} (h : ∀ i, 0 < amount a ν ξ i) :
    slope RT μ a ν ξ = 0 ↔ quotient a ν ξ = equilibriumConstant RT μ ν := by
  have hN : 0 < total a ν ξ := sum_pos (fun i _ => h i) univ_nonempty
  have hQ : 0 < quotient a ν ξ := prod_pos fun i _ => zpow_pos (div_pos (h i) hN) _
  have e : slope RT μ a ν ξ = deltaG μ ν + RT * Real.log (quotient a ν ξ) := by
    rw [quotient, Real.log_prod fun i _ => (zpow_pos (div_pos (h i) hN) _).ne', mul_sum, deltaG,
      ← sum_add_distrib]
    exact sum_congr rfl fun i _ => by rw [Real.log_zpow, Real.log_div (h i).ne' hN.ne']; ring
  rw [e, equilibriumConstant, show quotient a ν ξ = Real.exp (-deltaG μ ν / RT) ↔
    Real.log (quotient a ν ξ) = -deltaG μ ν / RT from
      ⟨fun h => by rw [h, Real.log_exp], fun h => by rw [← h, Real.exp_log hQ]⟩, eq_div_iff hRT.ne']
  constructor <;> intro h <;> linarith

/-- Entry 19, **chemical equilibrium**: consider one reaction with at least one reactant and one product
in an ideal mixture at fixed temperature and pressure, such that all species can be present together
(`h₀`). Among all extents of reaction at which no amount is negative there is exactly one that
minimises the Gibbs energy. All amounts are positive there, and among the extents with positive
amounts it is the only one that satisfies the **law of mass action** `∏ xᵢ ^ νᵢ = exp (-ΔG° / (R T))`. -/
theorem existsUnique_equilibrium (hRT : 0 < RT) (μ : ι → ℝ) (hprod : ∃ i, 0 < ν i)
    (hreac : ∃ i, ν i < 0) (h₀ : ∃ ξ, ∀ i, 0 < amount a ν ξ i) :
    ∃ ξe ∈ feasible a ν, (∀ ξ ∈ feasible a ν, ξ ≠ ξe → gibbs RT μ a ν ξe < gibbs RT μ a ν ξ) ∧
      (∀ i, 0 < amount a ν ξe i) ∧
      ∀ ξ, (∀ i, 0 < amount a ν ξ i) →
        (quotient a ν ξ = equilibriumConstant RT μ ν ↔ ξ = ξe) := by
  obtain ⟨ip, hip⟩ := hprod
  obtain ⟨ir, hir⟩ := hreac
  have : Nonempty ι := ⟨ip⟩
  have hip' : 0 < (ν ip : ℝ) := by exact_mod_cast hip
  have hir' : (ν ir : ℝ) < 0 := by exact_mod_cast hir
  obtain ⟨ξ₀, h₀⟩ := h₀
  have h₀F : ξ₀ ∈ feasible a ν := fun i => (h₀ i).le
  -- the feasible set is compact
  have hclosed : IsClosed (feasible a ν) := by
    simp only [feasible, setOf_forall]
    exact isClosed_iInter fun i => isClosed_le continuous_const (by unfold amount; fun_prop)
  have hcomp : IsCompact (feasible a ν) := by
    refine (isCompact_Icc (a := -a ip / ν ip) (b := a ir / -ν ir)).of_isClosed_subset hclosed
      fun ξ hξ => ⟨?_, ?_⟩
    · rw [div_le_iff₀ hip']
      have := hξ ip
      simp only [amount] at this; linarith
    · rw [le_div_iff₀ (by linarith)]
      have := hξ ir
      simp only [amount] at this; linarith
  have hsum : ∀ ξ ∈ feasible a ν, 0 < total a ν ξ := fun ξ hξ => by
    refine lt_of_le_of_ne (sum_nonneg fun i _ => hξ i) fun h => ?_
    have h0 := (sum_eq_zero_iff_of_nonneg fun i _ => hξ i).1 h.symm
    have h1 := h0 ip (mem_univ _)
    have h2 := h0 ir (mem_univ _)
    have h3 := h₀ ip
    have h4 := h₀ ir
    simp only [amount] at h1 h2 h3 h4
    rcases le_total ξ ξ₀ with h | h <;> nlinarith
  have hcont := gibbs_continuousOn (RT := RT) (μ := μ) ⟨ip, hip.ne'⟩ hsum
  -- a point left of `ξ₀` with negative slope and one to the right with positive slope
  obtain ⟨lo, hlo, hlomin⟩ := hcomp.exists_isLeast ⟨ξ₀, h₀F⟩
  obtain ⟨hi, hhi, himax⟩ := hcomp.exists_isGreatest ⟨ξ₀, h₀F⟩
  have ev : ∀ ξ, (∀ i, 0 < amount a ν ξ i) → ∀ᶠ ζ in 𝓝 ξ, ζ ∈ feasible a ν := fun ξ hξ => by
    have : ∀ᶠ ζ in 𝓝 ξ, ∀ i, 0 < amount a ν ζ i := eventually_all.2 fun i =>
      (amount_hasDerivAt a ν i ξ).continuousAt.eventually (lt_mem_nhds (hξ i))
    exact this.mono fun ζ hζ i => (hζ i).le
  obtain ⟨il, hil⟩ : ∃ i, amount a ν lo i = 0 := by
    by_contra hcon
    push Not at hcon
    have := ev lo fun i => lt_of_le_of_ne (hlo i) (hcon i).symm
    obtain ⟨ζ, h1, h2⟩ := ((this.filter_mono nhdsWithin_le_nhds).and
      (self_mem_nhdsWithin (s := Iio lo))).exists
    exact absurd (hlomin h1) (not_le.2 h2)
  obtain ⟨iu, hiu⟩ : ∃ i, amount a ν hi i = 0 := by
    by_contra hcon
    push Not at hcon
    have := ev hi fun i => lt_of_le_of_ne (hhi i) (hcon i).symm
    obtain ⟨ζ, h1, h2⟩ := ((this.filter_mono nhdsWithin_le_nhds).and
      (self_mem_nhdsWithin (s := Ioi hi))).exists
    exact absurd (himax h1) (not_le.2 h2)
  have hlo₀ : lo < ξ₀ := lt_of_le_of_ne (hlomin h₀F) fun h => by
    rw [h] at hil; exact (h₀ il).ne' hil
  have hhi₀ : ξ₀ < hi := lt_of_le_of_ne (himax h₀F) fun h => by
    rw [← h] at hiu; exact (h₀ iu).ne' hiu
  obtain ⟨ξ₁, h₁, s₁⟩ := exists_slope_neg (μ := μ) hRT hlo₀ hlo h₀ (hsum lo hlo) hil
  obtain ⟨ξ₂, h₂, s₂⟩ := exists_slope_neg (μ := μ) (a := a) (ν := fun i => -ν i) (lo := -hi) (ξ₀ := -ξ₀)
    hRT (neg_lt_neg hhi₀) (fun i => by rw [amount_neg]; exact hhi i)
    (fun i => by rw [amount_neg]; exact h₀ i)
    (by simp only [total, amount_neg]; exact hsum hi hhi) (i₀ := iu) (by rw [amount_neg]; exact hiu)
  have h₂' : -ξ₂ ∈ Ioo ξ₀ hi := ⟨by linarith [h₂.2], by linarith [h₂.1]⟩
  have s₂' : 0 < slope RT μ a ν (-ξ₂) := by
    have := slope_neg (RT := RT) (μ := μ) (a := a) (ν := ν) (-ξ₂)
    rw [neg_neg] at this; linarith
  have pos : ∀ ξ ∈ Ioo lo hi, ∀ i, 0 < amount a ν ξ i := fun ξ hξ => by
    rcases le_total ξ ξ₀ with h | h
    · exact amount_pos hlo h₀ (by rw [uIcc_of_le hlo₀.le]; exact ⟨hξ.1.le, h⟩) hξ.1.ne'
    · exact amount_pos hhi h₀ (by rw [Set.uIcc_comm, uIcc_of_le hhi₀.le]; exact ⟨h, hξ.2.le⟩) hξ.2.ne
  have posI : ∀ ξ, (∀ i, 0 < amount a ν ξ i) → ξ ∈ Ioo lo hi := fun ξ hξ =>
    ⟨lt_of_le_of_ne (hlomin fun i => (hξ i).le) fun h => by
        rw [← h] at hξ; exact (hξ il).ne' hil,
      lt_of_le_of_ne (himax fun i => (hξ i).le) fun h => by
        rw [h] at hξ; exact (hξ iu).ne' hiu⟩
  choose! D hD0 hD using fun ξ (hξ : ξ ∈ Ioo lo hi) =>
    slope_deriv_pos (μ := μ) hRT ⟨ip, hip⟩ ⟨ir, hir⟩ (pos ξ hξ)
  have hsc : ContinuousOn (slope RT μ a ν) (Ioo lo hi) := fun ξ hξ =>
    (hD ξ hξ).continuousAt.continuousWithinAt
  have hsm : StrictMonoOn (slope RT μ a ν) (Ioo lo hi) := by
    refine strictMonoOn_of_deriv_pos (convex_Ioo _ _) hsc fun ξ hξ => ?_
    rw [interior_Ioo] at hξ
    rw [(hD ξ hξ).deriv]; exact hD0 ξ hξ
  have m₁ : ξ₁ ∈ Ioo lo hi := ⟨h₁.1, h₁.2.trans hhi₀⟩
  have m₂ : -ξ₂ ∈ Ioo lo hi := ⟨hlo₀.trans h₂'.1, h₂'.2⟩
  obtain ⟨ξe, he, hse⟩ := (isPreconnected_Ioo (a := lo) (b := hi)).intermediate_value m₁ m₂ hsc
    ⟨s₁.le, s₂'.le⟩
  have hfeas : ∀ ξ, ξ ∈ feasible a ν → ξ ∈ Icc lo hi := fun ξ hξ => ⟨hlomin hξ, himax hξ⟩
  have hconv : ∀ ξ ∈ Icc lo hi, ξ ∈ feasible a ν := fun ξ hξ => by
    rcases hξ.1.eq_or_lt with h | h
    · rw [← h]; exact hlo
    · rcases hξ.2.eq_or_lt with h' | h'
      · rw [h']; exact hhi
      · exact fun i => (pos ξ ⟨h, h'⟩ i).le
  refine ⟨ξe, hconv ξe (Ioo_subset_Icc_self he), fun ξ hξ hne => ?_, pos ξe he, fun ξ hξ => ?_⟩
  · have hξ' := hfeas ξ hξ
    rcases lt_or_gt_of_ne hne with h | h
    · refine strictAntiOn_of_deriv_neg (convex_Icc ξ ξe) (hcont.mono fun ζ hζ =>
        hconv ζ ⟨hξ'.1.trans hζ.1, hζ.2.trans he.2.le⟩) (fun ζ hζ => ?_) ⟨le_rfl, h.le⟩ ⟨h.le, le_rfl⟩ h
      rw [interior_Icc] at hζ
      have hm : ζ ∈ Ioo lo hi := ⟨hξ'.1.trans_lt hζ.1, hζ.2.trans he.2⟩
      rw [(gibbs_hasDerivAt (pos ζ hm)).deriv, ← hse]
      exact hsm hm he hζ.2
    · refine strictMonoOn_of_deriv_pos (convex_Icc ξe ξ) (hcont.mono fun ζ hζ =>
        hconv ζ ⟨he.1.le.trans hζ.1, hζ.2.trans hξ'.2⟩) (fun ζ hζ => ?_) ⟨le_rfl, h.le⟩ ⟨h.le, le_rfl⟩ h
      rw [interior_Icc] at hζ
      have hm : ζ ∈ Ioo lo hi := ⟨he.1.trans hζ.1, hζ.2.trans_le hξ'.2⟩
      rw [(gibbs_hasDerivAt (pos ζ hm)).deriv, ← hse]
      exact hsm he hm hζ.1
  · rw [← slope_eq_zero_iff hRT hξ]
    constructor
    · intro h
      exact hsm.injOn (posI ξ hξ) he (h.trans hse.symm)
    · rintro rfl; exact hse

/-- Entry 19, **van 't Hoff's equation**: let the standard chemical potentials `μ i` depend
differentiably on the temperature, and let `h i = μ i - T (μ i)'` be the standard enthalpies
(Gibbs-Helmholtz; `-(μ i)'` is the standard entropy). Then the equilibrium constant satisfies
`d (log K) / dT = ΔH° / (R T²)`. -/
theorem van_t_hoff {R T : ℝ} (hR : 0 < R) (hT : 0 < T) {μ : ι → ℝ → ℝ} {μ' : ι → ℝ}
    (h : ∀ i, HasDerivAt (μ i) (μ' i) T) :
    HasDerivAt (fun T => Real.log (equilibriumConstant (R * T) (fun i => μ i T) ν))
      ((∑ i, ν i * (μ i T - T * μ' i)) / (R * T ^ 2)) T := by
  simp only [equilibriumConstant, Real.log_exp]
  have h1 : HasDerivAt (fun T => deltaG (fun i => μ i T) ν) (∑ i, ν i * μ' i) T :=
    HasDerivAt.fun_sum fun i _ => (h i).const_mul _
  refine (h1.neg.div ((hasDerivAt_id T).const_mul R) (mul_pos hR hT).ne').congr_deriv ?_
  have e : ∑ i, (ν i : ℝ) * (μ i T - T * μ' i) =
      deltaG (fun i => μ i T) ν - T * ∑ i, ν i * μ' i := by
    rw [deltaG, mul_sum, ← sum_sub_distrib]
    exact sum_congr rfl fun i _ => by ring
  rw [e]
  have := hT.ne'
  have := hR.ne'
  simp only [id, Pi.neg_apply]
  field_simp
  ring

/-- Entry 19, **van 't Hoff's equation, integrated form** for a temperature-independent reaction
enthalpy `ΔH` and entropy `ΔS`, that is `ΔG° = ΔH - T ΔS`. -/
theorem van_t_hoff_integrated {R T₁ T₂ ΔH ΔS : ℝ} (hR : 0 < R) (h₁ : 0 < T₁) (h₂ : 0 < T₂)
    {μ : ι → ℝ → ℝ} (h : ∀ T, deltaG (fun i => μ i T) ν = ΔH - T * ΔS) :
    Real.log (equilibriumConstant (R * T₂) (fun i => μ i T₂) ν /
      equilibriumConstant (R * T₁) (fun i => μ i T₁) ν) = -(ΔH / R) * (1 / T₂ - 1 / T₁) := by
  simp only [equilibriumConstant, h]
  rw [Real.log_div (Real.exp_pos _).ne' (Real.exp_pos _).ne', Real.log_exp, Real.log_exp]
  have := h₁.ne'
  have := h₂.ne'
  have := hR.ne'
  field_simp
  ring

end Discipline.Equilibrium
