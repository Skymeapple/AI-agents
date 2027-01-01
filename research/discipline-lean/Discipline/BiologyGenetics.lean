import Mathlib

/-! # Population genetics at one locus: Hardy-Weinberg, Price, Fisher (24, 25, 26) -/

namespace Discipline.Genetics

open Finset

/-! ## Hardy-Weinberg -/

section HardyWeinberg

variable {A : Type*}

/-- A fair coin. -/
noncomputable def coin : PMF Bool :=
  PMF.ofFintype (fun _ => 1 / 2) (by simp [ENNReal.mul_inv_cancel])

theorem coin_apply (b : Bool) : coin b = 1 / 2 := rfl

/-- Mendelian segregation: a parent of genotype `{a, b}` transmits each of its two alleles with
probability `1/2`. -/
noncomputable def gamete : Sym2 A → PMF A :=
  Sym2.lift ⟨fun a b => coin.map fun c => cond c a b, fun a b => by
    have h : (fun c : Bool => cond c b a) = (fun c => cond c a b) ∘ not := by
      funext c; cases c <;> rfl
    have h2 : coin.map not = coin := by
      ext c
      rw [PMF.map_apply, tsum_bool]
      cases c <;> simp [coin_apply]
    change coin.map _ = coin.map _
    rw [h, ← PMF.map_comp, h2]⟩

/-- Allele distribution of a population with genotype distribution `G`: a random gamete of a random
individual. -/
noncomputable def alleles (G : PMF (Sym2 A)) : PMF A := G.bind gamete

/-- One round of random mating: two parents are drawn independently from `G`, and each transmits a
random gamete. -/
noncomputable def mate (G : PMF (Sym2 A)) : PMF (Sym2 A) :=
  G.bind fun f => G.bind fun m => (gamete f).bind fun a => (gamete m).bind fun b => PMF.pure s(a, b)

theorem mate_eq (G : PMF (Sym2 A)) :
    mate G = (alleles G).bind fun a => (alleles G).bind fun b => PMF.pure s(a, b) := by
  simp only [mate, alleles, PMF.bind_bind]
  congr 1; funext f
  rw [PMF.bind_comm]

theorem gamete_mk_self (a : A) : gamete s(a, a) = PMF.pure a := by
  have : (fun c : Bool => cond c a a) = Function.const _ a := by funext c; cases c <;> rfl
  change coin.map _ = _
  rw [this, PMF.map_const]

theorem gamete_apply [DecidableEq A] (a b c : A) :
    gamete s(a, b) c = (if c = a then 1 else 0) / 2 + (if c = b then 1 else 0) / 2 := by
  change coin.map _ c = _
  rw [PMF.map_apply, tsum_bool]
  simp only [cond_false, cond_true, coin_apply]
  rw [add_comm]
  congr 1 <;> split_ifs <;> simp

/-- The allele frequency is the frequency of homozygotes plus half that of heterozygotes (each
genotype counted with the share of `a` among its two alleles). -/
theorem alleles_apply [Fintype A] [DecidableEq A] (G : PMF (Sym2 A)) (a : A) :
    alleles G a = G s(a, a) + ∑ b with b ≠ a, G s(a, b) / 2 := by
  have h0 : ∀ z : Sym2 A, a ∉ z → gamete z a = 0 := by
    intro z
    induction z with | _ x y => ?_
    intro h
    rw [Sym2.mem_iff, not_or] at h
    simp [gamete_apply, h.1, h.2]
  rw [alleles, PMF.bind_apply, tsum_eq_sum (s := univ.image fun b => s(a, b))]
  · rw [sum_image (fun x _ y _ h => Sym2.congr_right.1 h), ← add_sum_erase _ _ (mem_univ a)]
    congr 1
    · simp [gamete_mk_self]
    · rw [filter_ne']
      refine sum_congr rfl fun b hb => ?_
      have : a ≠ b := (ne_of_mem_erase hb).symm
      simp [gamete_apply, this, div_eq_mul_inv]
  · intro z hz
    rw [h0 z, mul_zero]
    intro ha
    obtain ⟨b, rfl⟩ := ha
    exact hz (mem_image_of_mem _ (mem_univ b))

/-- Entry 24, **Hardy-Weinberg law**: for any finite set `A` of alleles and any genotype distribution
`G` with allele frequencies `p`, one round of random mating gives the homozygote `aa` the frequency
`p a ^ 2` and the heterozygote `ab` the frequency `2 p a p b`; allele frequencies do not change; and
from then on the genotype distribution is constant. -/
theorem hardy_weinberg [Fintype A] [DecidableEq A] (G : PMF (Sym2 A)) :
    (∀ a, mate G s(a, a) = alleles G a ^ 2) ∧
    (∀ a b, a ≠ b → mate G s(a, b) = 2 * alleles G a * alleles G b) ∧
    alleles (mate G) = alleles G ∧ ∀ n, mate^[n + 1] G = mate G := by
  have hp : alleles (mate G) = alleles G := by
    rw [mate_eq, alleles]
    simp only [PMF.bind_bind, PMF.pure_bind]
    ext c
    have hs : ∑ b, alleles G b = 1 := by rw [← (alleles G).tsum_coe, tsum_fintype]
    simp only [PMF.bind_apply, tsum_fintype, gamete_apply, mul_add, sum_add_distrib]
    have e1 : ∀ x, ∑ b, alleles G b * ((if c = x then (1 : ENNReal) else 0) / 2) =
        (if c = x then 1 else 0) / 2 := fun x => by rw [← sum_mul, hs, one_mul]
    have e2 : ∑ b, alleles G b * ((if c = b then (1 : ENNReal) else 0) / 2) = alleles G c / 2 := by
      rw [sum_eq_single c] <;> simp +contextual [div_eq_mul_inv, eq_comm]
    simp only [e1, e2]
    rw [← sum_mul, hs, one_mul, ENNReal.add_halves]
  have hfix : mate (mate G) = mate G := by rw [mate_eq (mate G), hp, ← mate_eq]
  refine ⟨fun a => ?_, fun a b hab => ?_, hp, fun n => ?_⟩
  · rw [mate_eq]
    simp only [PMF.bind_apply, tsum_fintype, PMF.pure_apply]
    rw [sum_eq_single a, sum_eq_single a]
    · simp [sq]
    · intro b _ hb; simp [hb.symm]
    · simp
    · intro b _ hb
      rw [sum_eq_zero, mul_zero]
      intro c _
      rw [if_neg, mul_zero]
      simp only [Sym2.eq_iff]
      rintro (h | h)
      · exact hb h.1.symm
      · exact hb h.2.symm
    · simp
  · rw [mate_eq]
    simp only [PMF.bind_apply, tsum_fintype]
    have e : ∀ x y : A, PMF.pure s(x, y) s(a, b) =
        (if x = a ∧ y = b then (1 : ENNReal) else 0) + if x = b ∧ y = a then 1 else 0 := by
      intro x y
      simp only [PMF.pure_apply, Sym2.eq_iff]
      by_cases h1 : x = a ∧ y = b
      · obtain ⟨rfl, rfl⟩ := h1; simp [hab]
      · by_cases h2 : x = b ∧ y = a
        · obtain ⟨rfl, rfl⟩ := h2; simp [hab.symm]
        · rw [if_neg h1, if_neg h2, if_neg, add_zero]
          rintro (h | h)
          · exact h1 ⟨h.1.symm, h.2.symm⟩
          · exact h2 ⟨h.2.symm, h.1.symm⟩
    simp only [e, mul_add, sum_add_distrib, ite_and, mul_ite, mul_one, mul_zero, sum_ite_eq',
      mem_univ, if_true, sum_ite_irrel, sum_const_zero]
    ring
  · induction n with
    | zero => rfl
    | succ n ih => rw [Function.iterate_succ_apply', ih, hfix]

end HardyWeinberg

/-! ## Price equation -/

section Price

variable {ι : Type*} [Fintype ι]

/-- Mean of `f` under the weights `q`. -/
def mean (q f : ι → ℝ) : ℝ := ∑ i, q i * f i

/-- Covariance under the weights `q`. -/
def cov (q f g : ι → ℝ) : ℝ := mean q fun i => (f i - mean q f) * (g i - mean q g)

/-- Entry 25, **Price equation**: a population consists of types `i` with frequencies `q i`, fitness
`w i` and character `z i`; the offspring of type `i` have mean character `z' i`, and descendants of
`i` make up the fraction `q i w i / w̄` of the next generation. Then the change `Δz̄` of the population
mean satisfies `w̄ Δz̄ = Cov(w, z) + E(w Δz)`. -/
theorem price (q w z z' : ι → ℝ) (hq : ∑ i, q i = 1) (hw : mean q w ≠ 0) :
    mean q w * (mean (fun i => q i * w i / mean q w) z' - mean q z) =
      cov q w z + mean q fun i => w i * (z' i - z i) := by
  have h1 : mean (fun i => q i * w i / mean q w) z' = (∑ i, q i * w i * z' i) / mean q w := by
    rw [mean, sum_div]; exact sum_congr rfl fun i _ => by ring
  have h2 : cov q w z = (∑ i, q i * w i * z i) - mean q w * mean q z := by
    have : ∀ i, q i * ((w i - mean q w) * (z i - mean q z)) = q i * w i * z i -
        mean q z * (q i * w i) - mean q w * (q i * z i) + mean q w * mean q z * q i := fun i => by ring
    rw [cov, mean, sum_congr rfl fun i _ => this i, sum_add_distrib, sum_sub_distrib,
      sum_sub_distrib, ← mul_sum, ← mul_sum, ← mul_sum, hq]
    change _ - mean q z * mean q w - mean q w * mean q z + _ = _
    ring
  have h3 : (mean q fun i => w i * (z' i - z i)) = ∑ i, q i * w i * z' i - ∑ i, q i * w i * z i := by
    rw [mean, ← sum_sub_distrib]; exact sum_congr rfl fun i _ => by ring
  rw [h1, h2, h3, mul_sub, mul_div_cancel₀ _ hw]; ring

end Price

/-! ## Fisher's fundamental theorem -/

section Fisher

variable {ι : Type*} [Fintype ι]

/-- Marginal fitness of allele `i`, for genotype fitnesses `w i j` and random mating. -/
def marginal (w : ι → ι → ℝ) (p : ι → ℝ) (i : ι) : ℝ := ∑ j, w i j * p j

/-- Mean fitness under random mating. -/
def meanFitness (w : ι → ι → ℝ) (p : ι → ℝ) : ℝ := ∑ i, p i * marginal w p i

/-- Variance over Hardy-Weinberg genotypes `(i, j)` (frequency `p i * p j`) not explained by additive
allelic effects `α`. -/
def residual (w : ι → ι → ℝ) (p α : ι → ℝ) : ℝ :=
  ∑ i, ∑ j, p i * p j * (w i j - meanFitness w p - α i - α j) ^ 2

/-- Additive genetic variance in fitness: the variance over Hardy-Weinberg genotypes of the additive
value `α i + α j`, where `α i = marginal w p i - meanFitness w p` is the average effect of allele `i`.
`average_effect_least_squares` shows that this `α` is the least squares fit. -/
def additiveVariance (w : ι → ι → ℝ) (p : ι → ℝ) : ℝ :=
  ∑ i, ∑ j, p i * p j *
    ((marginal w p i - meanFitness w p) + (marginal w p j - meanFitness w p)) ^ 2

theorem sum_effect (w : ι → ι → ℝ) {p : ι → ℝ} (hp : ∑ i, p i = 1) :
    ∑ i, p i * (marginal w p i - meanFitness w p) = 0 := by
  simp only [mul_sub, sum_sub_distrib, ← sum_mul, hp]
  simp [meanFitness]

theorem additiveVariance_eq (w : ι → ι → ℝ) {p : ι → ℝ} (hp : ∑ i, p i = 1) :
    additiveVariance w p = 2 * ∑ i, p i * (marginal w p i - meanFitness w p) ^ 2 := by
  have h0 := sum_effect w hp
  rw [additiveVariance]
  have : ∀ i j, p i * p j * ((marginal w p i - meanFitness w p) +
      (marginal w p j - meanFitness w p)) ^ 2 =
      p i * (marginal w p i - meanFitness w p) ^ 2 * p j +
      2 * (p i * (marginal w p i - meanFitness w p)) * (p j * (marginal w p j - meanFitness w p)) +
      p i * (p j * (marginal w p j - meanFitness w p) ^ 2) := fun i j => by ring
  simp only [this, sum_add_distrib, ← mul_sum, h0, hp, ← sum_mul]
  ring

/-- The average effects minimise the non-additive residual among all additive predictors, so that
`additiveVariance` is the variance explained by the best additive fit. -/
theorem average_effect_least_squares {w : ι → ι → ℝ} (hw : ∀ i j, w i j = w j i) {p : ι → ℝ}
    (h0 : ∀ i, 0 ≤ p i) (hp : ∑ i, p i = 1) (β : ι → ℝ) :
    residual w p (fun i => marginal w p i - meanFitness w p) ≤ residual w p β := by
  set α := fun i => marginal w p i - meanFitness w p with hα
  set m := meanFitness w p
  have s0 : ∑ i, p i * α i = 0 := sum_effect w hp
  -- the residual is orthogonal to functions of one allele
  have orth : ∀ i, ∑ j, p j * (w i j - m - α i - α j) = 0 := fun i => by
    have : ∀ j, p j * (w i j - m - α i - α j) = w i j * p j - (m + α i) * p j - p j * α j :=
      fun j => by ring
    rw [sum_congr rfl fun j _ => this j, sum_sub_distrib, sum_sub_distrib, ← mul_sum, hp, s0]
    change marginal w p i - _ - _ = _
    simp only [hα]; ring
  have cross : ∀ γ : ι → ℝ, ∑ i, ∑ j, p i * p j * (w i j - m - α i - α j) * γ i = 0 := fun γ =>
    sum_eq_zero fun i _ => by
      have : ∀ j, p i * p j * (w i j - m - α i - α j) * γ i =
        p i * γ i * (p j * (w i j - m - α i - α j)) := fun j => by ring
      rw [sum_congr rfl fun j _ => this j, ← mul_sum, orth, mul_zero]
  have cross' : ∀ γ : ι → ℝ, ∑ i, ∑ j, p i * p j * (w i j - m - α i - α j) * γ j = 0 := fun γ => by
    rw [sum_comm, ← cross γ]
    exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by rw [hw j i]; ring
  have key : residual w p β = residual w p α +
      ∑ i, ∑ j, p i * p j * ((α i - β i) + (α j - β j)) ^ 2 := by
    have : ∀ i j, p i * p j * (w i j - m - β i - β j) ^ 2 = p i * p j * (w i j - m - α i - α j) ^ 2 +
        p i * p j * ((α i - β i) + (α j - β j)) ^ 2 +
        2 * (p i * p j * (w i j - m - α i - α j) * (α i - β i)) +
        2 * (p i * p j * (w i j - m - α i - α j) * (α j - β j)) := fun i j => by ring
    rw [residual, sum_congr rfl fun i _ => sum_congr rfl fun j _ => this i j]
    simp only [sum_add_distrib, ← mul_sum]
    rw [cross fun i => α i - β i, cross' fun i => α i - β i]
    simp only [residual, sum_add_distrib, m]; ring
  rw [key]
  exact le_add_of_nonneg_right (sum_nonneg fun i _ => sum_nonneg fun j _ =>
    mul_nonneg (mul_nonneg (h0 i) (h0 j)) (sq_nonneg _))

/-- Entry 26, **Fisher's fundamental theorem (continuous time)**: under the selection equation
`p i' = p i (marginal fitness of i - mean fitness)` at one locus with constant symmetric genotype
fitnesses, the rate of increase of mean fitness equals the additive genetic variance in fitness. -/
theorem fisher_continuous {w : ι → ι → ℝ} (hw : ∀ i j, w i j = w j i) {p : ℝ → ι → ℝ} {t : ℝ}
    (hp : ∑ i, p t i = 1)
    (h : ∀ i, HasDerivAt (fun s => p s i)
      (p t i * (marginal w (p t) i - meanFitness w (p t))) t) :
    HasDerivAt (fun s => meanFitness w (p s)) (additiveVariance w (p t)) t := by
  have h1 : HasDerivAt (fun s => meanFitness w (p s)) _ t :=
    HasDerivAt.fun_sum fun i _ => (h i).mul (HasDerivAt.fun_sum fun j _ => (h j).const_mul (w i j))
  refine h1.congr_deriv ?_
  rw [additiveVariance_eq w hp]
  set α := fun i => marginal w (p t) i - meanFitness w (p t) with hα
  have s0 : ∑ i, p t i * α i = 0 := sum_effect w hp
  have e1 : ∑ i, p t i * (∑ j, w i j * (p t j * α j)) = ∑ i, p t i * α i * marginal w (p t) i := by
    simp only [marginal, mul_sum]
    rw [sum_comm]
    exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by rw [hw j i]; ring
  have e2 : ∑ i, p t i * α i * marginal w (p t) i = ∑ i, p t i * α i ^ 2 := by
    have : ∀ i, p t i * α i * marginal w (p t) i =
      p t i * α i ^ 2 + meanFitness w (p t) * (p t i * α i) := fun i => by simp only [hα]; ring
    rw [sum_congr rfl fun i _ => this i, sum_add_distrib, ← mul_sum, s0, mul_zero, add_zero]
  rw [sum_add_distrib]
  change ∑ i, p t i * α i * marginal w (p t) i + ∑ i, p t i * (∑ j, w i j * (p t j * α j)) = _
  rw [e1, e2]; ring

/-- Frequencies after one generation of viability selection. -/
noncomputable def select (w : ι → ι → ℝ) (p : ι → ℝ) (i : ι) : ℝ :=
  p i * marginal w p i / meanFitness w p

/-- Cauchy-Schwarz with weights, in the form `(∑ p x)² ≤ ∑ p x²`. -/
theorem sq_mean_le {p : ι → ℝ} (h0 : ∀ i, 0 ≤ p i) (hp : ∑ i, p i = 1) (x : ι → ℝ) :
    (∑ i, p i * x i) ^ 2 ≤ ∑ i, p i * x i ^ 2 := by
  have := (convexOn_pow (𝕜 := ℝ) 2).map_sum_le (t := univ) (w := p) (p := fun i => |x i|)
    (fun i _ => h0 i) hp (fun i _ => Set.mem_Ici.2 (abs_nonneg _))
  simp only [smul_eq_mul, sq_abs] at this
  refine le_trans (sq_le_sq' ?_ ?_) this
  · rw [← sum_neg_distrib]
    exact sum_le_sum fun i _ => by nlinarith [h0 i, neg_abs_le (x i)]
  · exact sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (le_abs_self _) (h0 i)

/-- Entry 26, **Fisher's fundamental theorem (discrete time)**: for a symmetric matrix of nonnegative
genotype fitnesses, and positive mean fitness, one generation of selection does not decrease mean
fitness. The new frequencies again form a distribution. -/
theorem fisher_discrete {w : ι → ι → ℝ} (hw : ∀ i j, w i j = w j i) (hw0 : ∀ i j, 0 ≤ w i j)
    {p : ι → ℝ} (h0 : ∀ i, 0 ≤ p i) (hp : ∑ i, p i = 1) (hm : 0 < meanFitness w p) :
    ((∀ i, 0 ≤ select w p i) ∧ ∑ i, select w p i = 1) ∧
      meanFitness w p ≤ meanFitness w (select w p) := by
  set M := meanFitness w p with hM
  set m := marginal w p with hmdef
  have hm0 : ∀ i, 0 ≤ m i := fun i => sum_nonneg fun j _ => mul_nonneg (hw0 i j) (h0 j)
  refine ⟨⟨fun i => div_nonneg (mul_nonneg (h0 i) (hm0 i)) hm.le, ?_⟩, ?_⟩
  · simp only [select, ← sum_div]; exact div_self hm.ne'
  let r : ι → ℝ := fun i => √(m i)
  have hr : ∀ i, r i ^ 2 = m i := fun i => Real.sq_sqrt (hm0 i)
  have hr0 : ∀ i, 0 ≤ r i := fun i => Real.sqrt_nonneg _
  -- `S = ∑ p i m i w i j p j m j`, which is `M² * meanFitness (select w p)`
  set S := ∑ i, p i * m i * ∑ j, w i j * (p j * m j) with hS
  have hSM : meanFitness w (select w p) = S / M ^ 2 := by
    rw [hS, sum_div]
    refine sum_congr rfl fun i _ => ?_
    have : marginal w (select w p) i = (∑ j, w i j * (p j * m j)) / M := by
      rw [marginal, sum_div]; exact sum_congr rfl fun j _ => by simp only [select]; ring
    rw [this]; simp only [select]; rw [div_mul_div_comm, sq]
  -- expand `m i`, symmetrise, and use `2 r j r k ≤ m j + m k`
  have h1 : ∑ i, p i * (∑ j, w i j * (p j * r j)) ^ 2 ≤ S := by
    refine sum_le_sum fun i _ => ?_
    rw [mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ (h0 i)
    let c : ι → ℝ := fun j => w i j * p j
    have hc : ∀ j, 0 ≤ c j := fun j => mul_nonneg (hw0 i j) (h0 j)
    have a1 : m i * ∑ j, w i j * (p j * m j) = (∑ j, c j) * ∑ j, c j * r j ^ 2 := by
      simp only [c, hr, mul_assoc]; rfl
    have a2 : ∑ j, w i j * (p j * r j) = ∑ j, c j * r j := sum_congr rfl fun j _ => by
      simp only [c]; ring
    rw [a1, a2]
    refine sum_sq_le_sum_mul_sum_of_sq_le_mul _ (fun j _ => hc j)
      (fun j _ => mul_nonneg (hc j) (sq_nonneg _)) fun j _ => le_of_eq (by ring)
  have h2 : (∑ i, p i * (∑ j, w i j * (p j * r j))) ^ 2 ≤ S := (sq_mean_le h0 hp _).trans h1
  have h3 : ∑ i, p i * (∑ j, w i j * (p j * r j)) = ∑ j, p j * (r j * m j) := by
    simp only [hmdef, marginal, mul_sum]
    rw [sum_comm]
    exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by rw [hw j i]; ring
  -- `M³ ≤ (∑ p r³)²`
  have hM2 : M = ∑ j, p j * r j ^ 2 := by simp only [hr]; rfl
  have h4 : M ^ 3 ≤ (∑ j, p j * (r j * m j)) ^ 2 := by
    have e : ∀ j, p j * (r j * m j) = p j * r j ^ 3 := fun j => by rw [← hr j]; ring
    rw [sum_congr rfl fun j _ => e j]
    have b1 : (∑ j, p j * r j ^ 2) ^ 2 ≤ (∑ j, p j * r j) * ∑ j, p j * r j ^ 3 :=
      sum_sq_le_sum_mul_sum_of_sq_le_mul _ (fun j _ => mul_nonneg (h0 j) (hr0 j))
        (fun j _ => mul_nonneg (h0 j) (pow_nonneg (hr0 j) 3)) fun j _ => le_of_eq (by ring)
    have b2 := sq_mean_le h0 hp r
    rw [← hM2] at b1 b2
    set X := ∑ j, p j * r j
    set Y := ∑ j, p j * r j ^ 3
    have b3 : (M ^ 2) ^ 2 ≤ (X * Y) ^ 2 := pow_le_pow_left₀ (by positivity) b1 2
    have b4 : X ^ 2 * Y ^ 2 ≤ M * Y ^ 2 := mul_le_mul_of_nonneg_right b2 (sq_nonneg _)
    refine le_of_mul_le_mul_left ?_ hm
    calc M * M ^ 3 = (M ^ 2) ^ 2 := by ring
      _ ≤ (X * Y) ^ 2 := b3
      _ = X ^ 2 * Y ^ 2 := by ring
      _ ≤ _ := b4
  rw [hSM, le_div_iff₀ (by positivity)]
  rw [h3] at h2
  calc M * M ^ 2 = M ^ 3 := by ring
    _ ≤ S := h4.trans h2

end Fisher

end Discipline.Genetics
