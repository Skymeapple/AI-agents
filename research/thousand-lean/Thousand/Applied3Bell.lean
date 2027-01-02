import Mathlib.Data.Complex.Basic
import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic

/-! # Bell's theorem

Two distant parties each choose one of two measurements (`x`, `y`) with two possible outcomes (`a`, `b`). `p x y a b` is the
probability of the outcomes `a`, `b` if the measurements `x`, `y` are chosen. -/

namespace Thousand.Bell

open MeasureTheory Matrix Kronecker

/-- The probabilities of the outcomes `a, b` for the settings `x, y`. -/
abbrev Behaviour := Fin 2 → Fin 2 → Bool → Bool → ℝ

/-- `p` is explained by local hidden variables: there is a random variable `l` (with a distribution `μ` that does not depend on the
settings) such that, given `l`, the outcome of each party is random with a probability that depends only on its own setting, and the
two outcomes are independent. Deterministic outcomes are the case of probabilities `0` and `1`. -/
def IsLocal.{u} (p : Behaviour) : Prop :=
  ∃ (L : Type u) (_ : MeasurableSpace L) (μ : Measure L) (_ : IsProbabilityMeasure μ) (pA pB : Fin 2 → Bool → L → ℝ),
    (∀ x a, Measurable (pA x a)) ∧ (∀ y b, Measurable (pB y b)) ∧
    (∀ x a l, 0 ≤ pA x a l) ∧ (∀ y b l, 0 ≤ pB y b l) ∧
    (∀ x l, pA x true l + pA x false l = 1) ∧ (∀ y l, pB y true l + pB y false l = 1) ∧
    ∀ x y a b, p x y a b = ∫ l, pA x a l * pB y b l ∂μ

/-- `p` is realized in quantum mechanics: by a unit vector `ψ` in `ℂ^m ⊗ ℂ^n` and, for each setting of each party, a projective
measurement on its own tensor factor. -/
def IsQuantum (p : Behaviour) : Prop :=
  ∃ (m n : ℕ) (ψ : Fin m × Fin n → ℂ) (P : Fin 2 → Bool → Matrix (Fin m) (Fin m) ℂ) (Q : Fin 2 → Bool → Matrix (Fin n) (Fin n) ℂ),
    star ψ ⬝ᵥ ψ = 1 ∧
    (∀ x a, (P x a).IsHermitian ∧ P x a * P x a = P x a) ∧ (∀ y b, (Q y b).IsHermitian ∧ Q y b * Q y b = Q y b) ∧
    (∀ x, P x true + P x false = 1) ∧ (∀ y, Q y true + Q y false = 1) ∧
    ∀ x y a b, (p x y a b : ℂ) = star ψ ⬝ᵥ ((P x a ⊗ₖ Q y b) *ᵥ ψ)

/-- The correlation of the outcomes, counted as `1` and `-1`. -/
def corr (p : Behaviour) (x y : Fin 2) : ℝ := p x y true true - p x y true false - p x y false true + p x y false false

/-- The Clauser–Horne–Shimony–Holt combination of the four correlations. -/
def chsh (p : Behaviour) : ℝ := corr p 0 0 + corr p 0 1 + corr p 1 0 - corr p 1 1

/-- The **CHSH inequality**: local hidden variables give at most `2`. -/
theorem chsh_le_two {p : Behaviour} (h : IsLocal p) : |chsh p| ≤ 2 := by
  obtain ⟨L, _, μ, _, pA, pB, mA, mB, nA, nB, sA, sB, hp⟩ := h
  have uA : ∀ x a l, pA x a l ≤ 1 := by
    intro x a l
    cases a <;> linarith [sA x l, nA x true l, nA x false l]
  have uB : ∀ x a l, pB x a l ≤ 1 := by
    intro x a l
    cases a <;> linarith [sB x l, nB x true l, nB x false l]
  have hi : ∀ x y a b, Integrable (fun l => pA x a l * pB y b l) μ := by
    intro x y a b
    refine Integrable.of_bound ((mA x a).mul (mB y b)).aestronglyMeasurable 1 (.of_forall fun l => ?_)
    rw [Real.norm_of_nonneg (mul_nonneg (nA _ _ _) (nB _ _ _))]
    exact mul_le_one₀ (uA _ _ _) (nB _ _ _) (uB _ _ _)
  have hc : ∀ x y, Integrable (fun l => (pA x true l - pA x false l) * (pB y true l - pB y false l)) μ ∧
      corr p x y = ∫ l, (pA x true l - pA x false l) * (pB y true l - pB y false l) ∂μ := by
    intro x y
    have e : ∀ l, (pA x true l - pA x false l) * (pB y true l - pB y false l) =
        pA x true l * pB y true l - pA x true l * pB y false l - pA x false l * pB y true l + pA x false l * pB y false l :=
      fun l => by ring
    simp_rw [e]
    have i1 : Integrable (fun l => pA x true l * pB y true l - pA x true l * pB y false l) μ :=
      (hi x y true true).sub (hi x y true false)
    have i2 : Integrable (fun l => pA x true l * pB y true l - pA x true l * pB y false l - pA x false l * pB y true l) μ :=
      i1.sub (hi x y false true)
    refine ⟨i2.add (hi x y false false), ?_⟩
    rw [integral_add i2 (hi x y false false), integral_sub i1 (hi x y false true),
      integral_sub (hi x y true true) (hi x y true false), ← hp, ← hp, ← hp, ← hp, corr]
  have i0 : Integrable (fun l => (pA 0 true l - pA 0 false l) * (pB 0 true l - pB 0 false l) +
      (pA 0 true l - pA 0 false l) * (pB 1 true l - pB 1 false l)) μ := (hc 0 0).1.add (hc 0 1).1
  have i1 : Integrable (fun l => (pA 0 true l - pA 0 false l) * (pB 0 true l - pB 0 false l) +
      (pA 0 true l - pA 0 false l) * (pB 1 true l - pB 1 false l) +
      (pA 1 true l - pA 1 false l) * (pB 0 true l - pB 0 false l)) μ := i0.add (hc 1 0).1
  have e : chsh p = ∫ l, ((pA 0 true l - pA 0 false l) * (pB 0 true l - pB 0 false l) +
      (pA 0 true l - pA 0 false l) * (pB 1 true l - pB 1 false l) +
      (pA 1 true l - pA 1 false l) * (pB 0 true l - pB 0 false l) -
      (pA 1 true l - pA 1 false l) * (pB 1 true l - pB 1 false l)) ∂μ := by
    rw [integral_sub i1 (hc 1 1).1, integral_add i0 (hc 1 0).1, integral_add (hc 0 0).1 (hc 0 1).1,
      ← (hc 0 0).2, ← (hc 0 1).2, ← (hc 1 0).2, ← (hc 1 1).2, chsh]
  rw [e, ← Real.norm_eq_abs]
  refine (norm_integral_le_of_norm_le_const (C := 2) (.of_forall fun l => ?_)).trans (by simp)
  have b : ∀ (q : Fin 2 → Bool → L → ℝ), (∀ x a l, 0 ≤ q x a l) → (∀ x l, q x true l + q x false l = 1) → ∀ x,
      |q x true l - q x false l| ≤ 1 := by
    intro q h0 h1 x
    rw [abs_le]; constructor <;> linarith [h0 x true l, h0 x false l, h1 x l]
  have a0 := b pA nA sA 0
  have a1 := b pA nA sA 1
  have b0 := b pB nB sB 0
  have b1 := b pB nB sB 1
  generalize pA 0 true l - pA 0 false l = A at *
  generalize pA 1 true l - pA 1 false l = A' at *
  generalize pB 0 true l - pB 0 false l = B at *
  generalize pB 1 true l - pB 1 false l = B' at *
  rw [Real.norm_eq_abs, show A * B + A * B' + A' * B - A' * B' = A * (B + B') + A' * (B - B') by ring]
  have h1 : |A * (B + B')| ≤ |B + B'| := by
    rw [abs_mul]; exact mul_le_of_le_one_left (abs_nonneg _) a0
  have h2 : |A' * (B - B')| ≤ |B - B'| := by
    rw [abs_mul]; exact mul_le_of_le_one_left (abs_nonneg _) a1
  have h3 : |B + B'| + |B - B'| ≤ 2 := by
    rw [abs_le] at b0 b1
    rcases abs_cases (B + B') with ⟨h, -⟩ | ⟨h, -⟩ <;> rcases abs_cases (B - B') with ⟨h', -⟩ | ⟨h', -⟩ <;> linarith
  linarith [abs_add_le (A * (B + B')) (A' * (B - B'))]

/-- The projection onto the direction with the angle `t / 2`, where `c = cos t`, `s = sin t`; the sign selects the direction or its
orthogonal complement. -/
noncomputable def pr (c s : ℝ) (a : Bool) : Matrix (Fin 2) (Fin 2) ℂ :=
  let e : ℝ := if a then 1 else -1
  !![((1 + e * c) / 2 : ℝ), (e * s / 2 : ℝ); (e * s / 2 : ℝ), ((1 - e * c) / 2 : ℝ)]

theorem pr_spec {c s : ℝ} (h : c ^ 2 + s ^ 2 = 1) (a : Bool) : (pr c s a).IsHermitian ∧ pr c s a * pr c s a = pr c s a := by
  have h' : (c : ℂ) ^ 2 + (s : ℂ) ^ 2 = 1 := by exact_mod_cast h
  constructor
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [pr, Matrix.conjTranspose_apply]
  · ext i j
    cases a <;> fin_cases i <;> fin_cases j <;> simp [pr, Matrix.mul_apply, Fin.sum_univ_two] <;>
      first | ring1 | linear_combination h' / 4

theorem pr_add (c s : ℝ) : pr c s true + pr c s false = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [pr] <;> ring

/-- The maximally entangled state of two qubits. -/
noncomputable def epr : Fin 2 × Fin 2 → ℂ := fun i => if i.1 = i.2 then ((√2 / 2 : ℝ) : ℂ) else 0

/-- The settings: `cos` and `sin` of the double angles. -/
noncomputable def cA : Fin 2 → ℝ := ![1, 0]
noncomputable def sA : Fin 2 → ℝ := ![0, 1]
noncomputable def cB : Fin 2 → ℝ := ![√2 / 2, √2 / 2]
noncomputable def sB : Fin 2 → ℝ := ![√2 / 2, -(√2 / 2)]

/-- The probabilities for the state `epr` and the settings above. -/
noncomputable def pQ : Behaviour := fun x y a b =>
  (1 + (if a then 1 else -1) * (if b then 1 else -1) * (cA x * cB y + sA x * sB y)) / 4

theorem isQuantum_pQ : IsQuantum pQ := by
  have h2 : (√2 : ℝ) ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h2' : ((√2 : ℝ) : ℂ) ^ 2 = 2 := by exact_mod_cast h2
  have hA : ∀ x, cA x ^ 2 + sA x ^ 2 = 1 := by intro x; fin_cases x <;> simp [cA, sA]
  have hB : ∀ x, cB x ^ 2 + sB x ^ 2 = 1 := by
    intro x; fin_cases x <;> simp only [cB, sB, Fin.zero_eta, Fin.mk_one, Matrix.cons_val_zero, Matrix.cons_val_one] <;>
      linear_combination h2 / 2
  refine ⟨2, 2, epr, fun x a => pr (cA x) (sA x) a, fun y b => pr (cB y) (sB y) b, ?_, fun x a => pr_spec (hA x) a,
    fun y b => pr_spec (hB y) b, fun x => pr_add _ _, fun y => pr_add _ _, fun x y a b => ?_⟩
  · simp [dotProduct, Fintype.sum_prod_type, epr]
    linear_combination h2' / 2
  · simp only [pQ]
    generalize cA x = c
    generalize sA x = s
    generalize cB y = c'
    generalize sB y = s'
    cases a <;> cases b <;>
      simp [dotProduct, Matrix.mulVec, Fintype.sum_prod_type, epr, pr, kroneckerMap_apply] <;>
      first
        | linear_combination (-(1 + c * c' + s * s') / 8 : ℂ) * h2'
        | linear_combination (-(1 - c * c' - s * s') / 8 : ℂ) * h2'

theorem chsh_pQ : chsh pQ = 2 * √2 := by
  simp [chsh, corr, pQ, cA, sA, cB, sB]; ring

/-- Q388525, **Bell's theorem**: quantum mechanics is not compatible with local hidden variables. There is a quantum mechanical experiment
(a pair of entangled qubits, two projective measurements with two outcomes for each of the two parties) whose probabilities are
not given by any model with local hidden variables. Local models satisfy `|chsh p| ≤ 2` (`chsh_le_two`), and the experiment has
`chsh p = 2 √2`. -/
theorem bell.{u} : ∃ p : Behaviour, IsQuantum p ∧ chsh p = 2 * √2 ∧ ¬ IsLocal.{u} p := by
  refine ⟨pQ, isQuantum_pQ, chsh_pQ, fun h => ?_⟩
  have h1 := chsh_le_two h
  rw [chsh_pQ, abs_of_nonneg (by positivity)] at h1
  nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num), Real.sqrt_nonneg 2]

end Thousand.Bell
