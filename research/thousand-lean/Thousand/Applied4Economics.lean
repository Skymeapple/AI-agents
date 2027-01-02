import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Probability.Independence.Integration
import Mathlib.Tactic

/-! # Economics and foraging

Marginal value theorem, Lerner symmetry, Alchian–Allen, Arrow–Lind, mutual funds, Fisher separation, Holmström. -/

namespace Thousand.EconomicsFour

open Finset

/-! ### Marginal value theorem -/

section Foraging

variable {ι : Type*} [Fintype ι]

/-- The long-term rate of energy intake of a forager: patches of the type `i` are met at the rate `lam i` per unit of search time; a forager that stays for the
time `t i` in such a patch gains `g i (t i)`; searching costs the energy `s` per unit of time. In the mean, one unit of search time belongs to
the total time `1 + ∑ lam i * t i`. -/
noncomputable def intake (lam : ι → ℝ) (g : ι → ℝ → ℝ) (s : ℝ) (t : ι → ℝ) : ℝ := ((∑ i, lam i * g i (t i)) - s) / (1 + ∑ i, lam i * t i)

/-- Q6760432, **Marginal value theorem** (Charnov): if the residence times `t` maximize the long-term rate of energy intake, then a forager leaves every patch, in which
it stays for a positive time, when the marginal rate of gain `g i' (t i)` has dropped to the long-term rate of the whole habitat. -/
theorem marginal_value {lam : ι → ℝ} (hlam : ∀ i, 0 < lam i) {g : ι → ℝ → ℝ} {s : ℝ} {t : ι → ℝ} (ht : ∀ i, 0 ≤ t i)
    (hmax : ∀ t' : ι → ℝ, (∀ i, 0 ≤ t' i) → intake lam g s t' ≤ intake lam g s t) {i : ι} (hi : 0 < t i) {g' : ℝ} (hg : HasDerivAt (g i) g' (t i)) :
    g' = intake lam g s t := by
  classical
  have hD : 0 < 1 + ∑ j, lam j * t j := by
    have := sum_nonneg fun j (_ : j ∈ univ) => mul_nonneg (hlam j).le (ht j); linarith
  let A := (∑ j ∈ univ.erase i, lam j * g j (t j)) - s
  let D := 1 + ∑ j ∈ univ.erase i, lam j * t j
  have e : ∀ x, intake lam g s (Function.update t i x) = (A + lam i * g i x) / (D + lam i * x) := by
    intro x
    have h1 : ∀ f : ι → ℝ → ℝ, ∑ j, lam j * f j (Function.update t i x j) = lam i * f i x + ∑ j ∈ univ.erase i, lam j * f j (t j) := by
      intro f
      rw [← add_sum_erase _ _ (mem_univ i), Function.update_self]
      congr 1
      exact sum_congr rfl fun j hj => by rw [Function.update_of_ne (ne_of_mem_erase hj)]
    have h2 := h1 fun _ y => y
    rw [intake, h1 g, h2]; congr 1 <;> simp only [A, D] <;> ring
  have e0 := e (t i)
  rw [Function.update_eq_self] at e0
  have hD' : D + lam i * t i = 1 + ∑ j, lam j * t j := by simp only [D]; rw [← add_sum_erase _ _ (mem_univ i)]; ring
  have hloc : IsLocalMax (fun x => (A + lam i * g i x) / (D + lam i * x)) (t i) := by
    filter_upwards [lt_mem_nhds hi] with x hx
    rw [← e, ← e, Function.update_eq_self]
    refine hmax _ fun j => ?_
    by_cases h : j = i
    · subst h; rw [Function.update_self]; exact hx.le
    · rw [Function.update_of_ne h]; exact ht j
  have hder : HasDerivAt (fun x => (A + lam i * g i x) / (D + lam i * x))
      ((lam i * g' * (D + lam i * t i) - (A + lam i * g i (t i)) * (lam i * 1)) / (D + lam i * t i) ^ 2) (t i) :=
    ((hg.const_mul _).const_add _).div (((hasDerivAt_id (t i)).const_mul _).const_add _) (by rw [hD']; exact hD.ne')
  have h0 := hloc.hasDerivAt_eq_zero hder
  rw [hD'] at h0 e0
  rw [div_eq_zero_iff, or_iff_left (pow_ne_zero 2 hD.ne')] at h0
  rw [e0, eq_div_iff hD.ne']
  exact mul_left_cancel₀ (hlam i).ne' (by linear_combination h0)

/-- The **marginal value theorem** for patches of one type and the travel time `T`: at the optimal time the marginal rate is the mean rate `g t / (T + t)`, that is,
the line from the point `(-T, 0)` to the point of the gain curve is a tangent. -/
theorem marginal_value_single {g : ℝ → ℝ} {T t g' : ℝ} (hT : 0 < T) (ht : 0 < t) (hmax : ∀ x, 0 ≤ x → g x / (T + x) ≤ g t / (T + t))
    (hg : HasDerivAt g g' t) : g' = g t / (T + t) := by
  have e : ∀ x, 0 ≤ x → intake (fun _ : Unit => 1 / T) (fun _ => g) 0 (fun _ => x) = g x / (T + x) := fun x hx => by
    simp only [intake, univ_unique, sum_singleton, sub_zero]
    have : T + x ≠ 0 := by positivity
    have h2 : 1 + 1 / T * x ≠ 0 := by positivity
    field_simp
  rw [← e t ht.le]
  exact marginal_value (ι := Unit) (t := fun _ => t) (fun _ => by positivity) (fun _ => ht.le) (fun t' h => by
    have : t' = fun _ => t' () := rfl
    rw [this, e _ (h ()), e _ ht.le]; exact hmax _ (h ())) (i := ()) ht hg

end Foraging

/-! ### Lerner symmetry -/

section Lerner

/-- A small open economy with the goods `G`, the households `H` and the production set `Y`. The world market prices `w` are given. The goods in `M` are imported,
the others are exported. The household `h` has the utility `u h` on the set `X h` of its consumption bundles and the endowment `e h`; it receives the
share `θ h` of the profits and the share `τ h` of the revenue of the state. -/
structure TradeEconomy (G H : Type*) where
  w : G → ℝ
  M : Set G
  Y : Set (G → ℝ)
  X : H → Set (G → ℝ)
  u : H → (G → ℝ) → ℝ
  e : H → G → ℝ
  θ : H → ℝ
  τ : H → ℝ

variable {G H : Type*} [Fintype G] [Fintype H] (E : TradeEconomy G H)

/-- The net import of a good: consumption minus endowments minus production. -/
def TradeEconomy.net (c : H → G → ℝ) (y : G → ℝ) (g : G) : ℝ := ∑ h, c h g - ∑ h, E.e h g - y g

/-- Consumption `c` and production `y` are an equilibrium for the domestic prices `p` and the revenue `R` of the state, which the households get back: the firms
maximize profits, the households maximize utility in their budgets, the goods in `M` are imported and the others exported, and trade is
balanced at the world prices. -/
structure TradeEconomy.Equilibrium (p : G → ℝ) (R : ℝ) (c : H → G → ℝ) (y : G → ℝ) : Prop where
  mem_Y : y ∈ E.Y
  profit : ∀ y' ∈ E.Y, ∑ g, p g * y' g ≤ ∑ g, p g * y g
  mem_X : ∀ h, c h ∈ E.X h
  budget : ∀ h, ∑ g, p g * c h g ≤ ∑ g, p g * E.e h g + E.θ h * ∑ g, p g * y g + E.τ h * R
  best : ∀ h, ∀ c' ∈ E.X h, ∑ g, p g * c' g ≤ ∑ g, p g * E.e h g + E.θ h * ∑ g, p g * y g + E.τ h * R → E.u h c' ≤ E.u h (c h)
  imports : ∀ g ∈ E.M, 0 ≤ E.net c y g
  exports : ∀ g ∉ E.M, E.net c y g ≤ 0
  balance : ∑ g, E.w g * E.net c y g = 0

open Classical in
/-- An equilibrium with a tariff on all imports at the rate `t`: the domestic price of an import is `(1 + t)` times the world price, and the state gets `t` times the value of
the imports. -/
def TradeEconomy.TariffEquilibrium (t : ℝ) (c : H → G → ℝ) (y : G → ℝ) : Prop :=
  E.Equilibrium (fun g => if g ∈ E.M then (1 + t) * E.w g else E.w g) (∑ g, if g ∈ E.M then t * E.w g * E.net c y g else 0) c y

open Classical in
/-- An equilibrium with a tax on all exports at the rate `t`: a producer who sells abroad at the world price pays `t` per unit of the domestic price, so that the domestic price `p`
satisfies `(1 + t) p = w`; the state gets `t p` for each unit of the exports. -/
def TradeEconomy.ExportTaxEquilibrium (t : ℝ) (c : H → G → ℝ) (y : G → ℝ) : Prop :=
  E.Equilibrium (fun g => if g ∈ E.M then E.w g else E.w g / (1 + t)) (∑ g, if g ∈ E.M then 0 else t * (E.w g / (1 + t)) * -E.net c y g) c y

theorem TradeEconomy.Equilibrium.scale {p : G → ℝ} {R a : ℝ} {c : H → G → ℝ} {y : G → ℝ} (ha : 0 < a) (h : E.Equilibrium p R c y) :
    E.Equilibrium (fun g => a * p g) (a * R) c y := by
  have e : ∀ z : G → ℝ, ∑ g, a * p g * z g = a * ∑ g, p g * z g := fun z => by rw [mul_sum]; exact sum_congr rfl fun g _ => mul_assoc _ _ _
  have e2 : ∀ k, a * ∑ g, p g * E.e k g + E.θ k * (a * ∑ g, p g * y g) + E.τ k * (a * R) =
      a * (∑ g, p g * E.e k g + E.θ k * ∑ g, p g * y g + E.τ k * R) := fun k => by ring
  refine ⟨h.mem_Y, fun y' hy => ?_, h.mem_X, fun k => ?_, fun k c' hc' hb => h.best k c' hc' ?_, h.imports, h.exports, h.balance⟩
  · rw [e, e]; exact mul_le_mul_of_nonneg_left (h.profit y' hy) ha.le
  · rw [e, e, e, e2]; exact mul_le_mul_of_nonneg_left (h.budget k) ha.le
  · rw [e, e, e, e2] at hb; exact le_of_mul_le_mul_left hb ha

/-- Q6528849, **Lerner symmetry theorem**: in a small open economy a general tariff on imports and a general tax on exports at the same rate `t` have the same effect: the equilibria
(consumption and production) with the tariff are exactly the equilibria with the tax. -/
theorem lerner {t : ℝ} (ht : 0 ≤ t) (c : H → G → ℝ) (y : G → ℝ) : E.TariffEquilibrium t c y ↔ E.ExportTaxEquilibrium t c y := by
  classical
  have h1 : 0 < 1 + t := by linarith
  have hp : ∀ g, (1 + t) * (if g ∈ E.M then E.w g else E.w g / (1 + t)) = if g ∈ E.M then (1 + t) * E.w g else E.w g := fun g => by
    split_ifs
    · rfl
    · field_simp
  -- the revenues agree because trade is balanced
  have hR : ∑ g, E.w g * E.net c y g = 0 → (1 + t) * (∑ g, if g ∈ E.M then 0 else t * (E.w g / (1 + t)) * -E.net c y g) =
      ∑ g, if g ∈ E.M then t * E.w g * E.net c y g else 0 := by
    intro hb
    rw [mul_sum, ← sub_eq_zero, ← sum_sub_distrib]
    have : ∀ g, ((1 + t) * (if g ∈ E.M then 0 else t * (E.w g / (1 + t)) * -E.net c y g) - if g ∈ E.M then t * E.w g * E.net c y g else 0) =
        -t * (E.w g * E.net c y g) := fun g => by split_ifs <;> field_simp <;> ring
    rw [sum_congr rfl fun g _ => this g, ← mul_sum, hb, mul_zero]
  constructor
  · intro h
    have h2 := h.scale E (inv_pos.2 h1)
    rw [← hR h.balance, ← mul_assoc, inv_mul_cancel₀ h1.ne', one_mul] at h2
    have h3 : (fun g => (1 + t)⁻¹ * if g ∈ E.M then (1 + t) * E.w g else E.w g) = fun g => if g ∈ E.M then E.w g else E.w g / (1 + t) := by
      funext g; rw [← hp g, ← mul_assoc, inv_mul_cancel₀ h1.ne', one_mul]
    rw [h3] at h2; exact h2
  · intro h
    have h2 := h.scale E h1
    rw [hR h.balance] at h2
    simp only [hp] at h2; exact h2

end Lerner

/-! ### Alchian–Allen -/

/-- The bundle `a` of the two goods is a cheapest bundle at the prices `p`, `q` that gives at least the utility `U` (compensated demand). -/
def IsCheapest (u : ℝ × ℝ → ℝ) (U p q : ℝ) (a : ℝ × ℝ) : Prop :=
  0 ≤ a.1 ∧ 0 ≤ a.2 ∧ U ≤ u a ∧ ∀ b : ℝ × ℝ, 0 ≤ b.1 → 0 ≤ b.2 → U ≤ u b → p * a.1 + q * a.2 ≤ p * b.1 + q * b.2

/-- Q4713046, **Alchian–Allen theorem**: a good of high quality costs more than one of low quality, `q < p`. If the same charge `t > 0` (for example for transport) is added to both prices, then the
relative price of the better good falls, and, along an indifference curve, its consumption relative to the other good rises: the consumer buys at least as
much of the better good and at most as much of the other one, and the ratio increases strictly if the consumption changes at all. -/
theorem alchian_allen {u : ℝ × ℝ → ℝ} {U p q t : ℝ} (hq : 0 < q) (hpq : q < p) (ht : 0 < t) {a b : ℝ × ℝ} (ha : IsCheapest u U p q a)
    (hb : IsCheapest u U (p + t) (q + t) b) :
    (p + t) / (q + t) < p / q ∧ a.1 ≤ b.1 ∧ b.2 ≤ a.2 ∧ (0 < b.2 → a.1 / a.2 ≤ b.1 / b.2 ∧ (a ≠ b → a.1 / a.2 < b.1 / b.2)) := by
  obtain ⟨a1, a2, a3, a4⟩ := ha
  obtain ⟨b1, b2, b3, b4⟩ := hb
  have h1 := a4 b b1 b2 b3
  have h2 := b4 a a1 a2 a3
  have h3 : (b.1 - a.1) + (b.2 - a.2) ≤ 0 := by by_contra h; push Not at h; nlinarith
  have h4 : 0 ≤ (p - q) * (b.1 - a.1) := by nlinarith
  have h5 : a.1 ≤ b.1 := by by_contra h; push Not at h; nlinarith
  have h6 : b.2 ≤ a.2 := by linarith
  refine ⟨?_, h5, h6, fun h => ⟨div_le_div₀ b1 h5 h h6, fun hne => ?_⟩⟩
  · rw [div_lt_div_iff₀ (by linarith) hq]; nlinarith
  · have h7 : b.2 < a.2 := lt_of_le_of_ne h6 fun h8 => hne (Prod.ext (by linarith) h8.symm)
    have h8 : 0 < b.1 := by
      by_contra h9
      have h10 : b.1 = 0 := by linarith
      have h11 : a.1 = 0 := by linarith
      nlinarith
    rw [div_lt_div_iff₀ (by linarith) h]; nlinarith

/-! ### Fisher separation -/

section Fisher

variable {T : Type*} [Fintype T]

/-- The present value of a stream of payments for the market discount factors `d`. -/
def pv (d y : T → ℝ) : ℝ := ∑ t, d t * y t

/-- The consumption plans that the owner of a firm can afford by trade on the capital market, if the firm pays the stream `y`. -/
def affordable (d y : T → ℝ) : Set (T → ℝ) := {c | (∀ t, 0 ≤ c t) ∧ pv d c ≤ pv d y}

/-- Q488541, **Fisher separation theorem**: an owner chooses the payment stream `y` of the firm in the set `Y` of the feasible streams, and a consumption plan `c`, which is financed by
borrowing and lending at the market rates. Whatever the strictly increasing utility `u` is: a choice `(y, c)` is optimal if and only if `y` has the
greatest present value and `c` is the best plan for the income from `y`. So the investment decision does not depend on the preferences of the owner. -/
theorem fisher_separation [Nonempty T] {d : T → ℝ} (hd : ∀ t, 0 < d t) {Y : Set (T → ℝ)} {u : (T → ℝ) → ℝ} (hu : StrictMono u) {y c : T → ℝ} (hy : y ∈ Y)
    (hc : c ∈ affordable d y) :
    (∀ y' ∈ Y, ∀ c' ∈ affordable d y', u c' ≤ u c) ↔ (∀ y' ∈ Y, pv d y' ≤ pv d y) ∧ ∀ c' ∈ affordable d y, u c' ≤ u c := by
  classical
  constructor
  · intro h
    refine ⟨fun y' hy' => ?_, h y hy⟩
    by_contra hlt
    push Not at hlt
    obtain ⟨t₀⟩ := ‹Nonempty T›
    let ε := (pv d y' - pv d y) / d t₀
    have hε : 0 < ε := div_pos (by linarith) (hd t₀)
    have hc' : c + Pi.single t₀ ε ∈ affordable d y' := by
      refine ⟨fun t => add_nonneg (hc.1 t) ?_, ?_⟩
      · by_cases ht : t = t₀
        · subst ht; simpa using hε.le
        · simp [ht]
      · have h1 : pv d (c + Pi.single t₀ ε) = pv d c + (pv d y' - pv d y) := by
          simp only [pv, Pi.add_apply, mul_add, sum_add_distrib]
          congr 1
          rw [sum_eq_single t₀ (fun t _ ht => by simp [ht]) (by simp), Pi.single_eq_same, mul_div_cancel₀ _ (hd t₀).ne']
          rfl
        rw [h1]; linarith [hc.2]
    have h2 : c < c + Pi.single t₀ ε := by
      refine lt_add_of_pos_right c (Pi.lt_def.2 ⟨fun t => ?_, t₀, by simpa using hε⟩)
      by_cases ht : t = t₀
      · subst ht; simpa using hε.le
      · simp [ht]
    exact absurd (h y' hy' _ hc') (not_le.2 (hu h2))
  · rintro ⟨h1, h2⟩ y' hy' c' hc'
    exact h2 c' ⟨hc'.1, hc'.2.trans (h1 y' hy')⟩

/-- Owners with different preferences agree on the investment. -/
theorem fisher_unanimity [Nonempty T] {d : T → ℝ} (hd : ∀ t, 0 < d t) {Y : Set (T → ℝ)} {u u' : (T → ℝ) → ℝ} (hu : StrictMono u) (hu' : StrictMono u')
    {y c c' : T → ℝ} (hy : y ∈ Y) (hc : c ∈ affordable d y) (hc' : c' ∈ affordable d y) (h : ∀ y₁ ∈ Y, ∀ c₁ ∈ affordable d y₁, u c₁ ≤ u c)
    (h' : ∀ c₁ ∈ affordable d y, u' c₁ ≤ u' c') : ∀ y₁ ∈ Y, ∀ c₁ ∈ affordable d y₁, u' c₁ ≤ u' c' :=
  (fisher_separation hd hu' hy hc').2 ⟨((fisher_separation hd hu hy hc).1 h).1, h'⟩

end Fisher

/-! ### Mutual funds -/

section Funds

variable {ι : Type*} [Fintype ι]

/-- The variance of the return of the portfolio `w` for the covariance matrix `C`. -/
def variance (C : Matrix ι ι ℝ) (w : ι → ℝ) : ℝ := w ⬝ᵥ C.mulVec w

/-- The portfolio `w` of risky assets is on the minimum variance frontier: its weights have the sum `1`, and it has the least variance among the portfolios with the same
expected return. (Short sales are allowed.) -/
def OnFrontier (C : Matrix ι ι ℝ) (μ w : ι → ℝ) : Prop :=
  ∑ i, w i = 1 ∧ ∀ v : ι → ℝ, ∑ i, v i = 1 → μ ⬝ᵥ v = μ ⬝ᵥ w → variance C w ≤ variance C v

theorem variance_add {C : Matrix ι ι ℝ} (hC : C.PosDef) (w v : ι → ℝ) (a : ℝ) :
    variance C (w + a • v) = variance C w + 2 * a * (v ⬝ᵥ C.mulVec w) + a ^ 2 * variance C v := by
  have hs : C.transpose = C := by have := hC.isHermitian; rwa [Matrix.IsHermitian, Matrix.conjTranspose_eq_transpose_of_trivial] at this
  have h1 : w ⬝ᵥ C.mulVec v = v ⬝ᵥ C.mulVec w := by
    rw [Matrix.dotProduct_mulVec, ← Matrix.mulVec_transpose, hs, dotProduct_comm]
  simp only [variance, Matrix.mulVec_add, Matrix.mulVec_smul, add_dotProduct, dotProduct_add, smul_dotProduct, dotProduct_smul, smul_eq_mul, h1]
  ring

theorem variance_pos {C : Matrix ι ι ℝ} (hC : C.PosDef) {w : ι → ℝ} (hw : w ≠ 0) : 0 < variance C w := by
  have := hC.dotProduct_mulVec_pos hw; simpa [variance] using this

/-- A quadratic function with its minimum at `0` has no linear term. -/
theorem linear_zero {b c : ℝ} (h : ∀ a : ℝ, 0 ≤ 2 * a * b + a ^ 2 * c) : b = 0 := by
  by_contra hb
  have h1 := h (-b / (|c| + 1))
  have hp : 0 < |c| + 1 := by positivity
  have h2 : 2 * (-b / (|c| + 1)) * b + (-b / (|c| + 1)) ^ 2 * c = b ^ 2 / (|c| + 1) ^ 2 * (c - 2 * (|c| + 1)) := by field_simp; ring
  rw [h2] at h1
  have h3 : 0 < b ^ 2 / (|c| + 1) ^ 2 := by positivity
  nlinarith [le_abs_self c, abs_nonneg c]

/-- Q17082552, **Mutual fund separation theorem** (two-fund theorem): let the covariance matrix of the risky assets be positive definite, and let `f` and `g` be two portfolios on the minimum
variance frontier with different expected returns. Then a portfolio is on the frontier if and only if it is a combination `(1 - a) f + a g` of these two funds.
So two mutual funds are enough for all investors who judge portfolios by mean and variance. -/
theorem two_funds {C : Matrix ι ι ℝ} (hC : C.PosDef) {μ f g : ι → ℝ} (hf : OnFrontier C μ f) (hg : OnFrontier C μ g) (hfg : μ ⬝ᵥ f ≠ μ ⬝ᵥ g) (w : ι → ℝ) :
    OnFrontier C μ w ↔ ∃ a : ℝ, w = (1 - a) • f + a • g := by
  -- first order condition
  have foc : ∀ {w : ι → ℝ}, OnFrontier C μ w → ∀ d : ι → ℝ, ∑ i, d i = 0 → μ ⬝ᵥ d = 0 → d ⬝ᵥ C.mulVec w = 0 := by
    intro w hw d h1 h2
    refine linear_zero (c := variance C d) fun a => ?_
    have := hw.2 (w + a • d) (by simp [sum_add_distrib, ← mul_sum, h1, hw.1]) (by rw [dotProduct_add, dotProduct_smul, h2, smul_zero, add_zero])
    rw [variance_add hC] at this; linarith
  have suff : ∀ {w : ι → ℝ}, ∑ i, w i = 1 → (∀ d : ι → ℝ, ∑ i, d i = 0 → μ ⬝ᵥ d = 0 → d ⬝ᵥ C.mulVec w = 0) →
      ∀ v : ι → ℝ, ∑ i, v i = 1 → μ ⬝ᵥ v = μ ⬝ᵥ w → variance C v = variance C w + variance C (v - w) := by
    intro w h1 h2 v h3 h4
    have h5 : v = w + (1 : ℝ) • (v - w) := by rw [one_smul, add_sub_cancel]
    nth_rw 1 [h5]
    rw [variance_add hC, h2 (v - w) (by simp [sum_sub_distrib, h1, h3]) (by rw [dotProduct_sub, h4, sub_self])]; ring
  have nn : ∀ v, 0 ≤ variance C v := fun v => by
    by_cases h : v = 0
    · rw [h]; simp [variance]
    · exact (variance_pos hC h).le
  have comb : ∀ a : ℝ, ∑ i, ((1 - a) • f + a • g) i = 1 ∧
      ∀ d : ι → ℝ, ∑ i, d i = 0 → μ ⬝ᵥ d = 0 → d ⬝ᵥ C.mulVec ((1 - a) • f + a • g) = 0 := by
    intro a
    refine ⟨by simp [sum_add_distrib, ← mul_sum, hf.1, hg.1], fun d h1 h2 => ?_⟩
    rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul, dotProduct_add, dotProduct_smul, dotProduct_smul, foc hf d h1 h2, foc hg d h1 h2]
    simp
  constructor
  · intro hw
    have hne : μ ⬝ᵥ g - μ ⬝ᵥ f ≠ 0 := sub_ne_zero.2 hfg.symm
    refine ⟨(μ ⬝ᵥ w - μ ⬝ᵥ f) / (μ ⬝ᵥ g - μ ⬝ᵥ f), ?_⟩
    set a := (μ ⬝ᵥ w - μ ⬝ᵥ f) / (μ ⬝ᵥ g - μ ⬝ᵥ f) with ha
    obtain ⟨h1, h2⟩ := comb a
    have h3 : μ ⬝ᵥ w = μ ⬝ᵥ ((1 - a) • f + a • g) := by
      rw [dotProduct_add, dotProduct_smul, dotProduct_smul, smul_eq_mul, smul_eq_mul]
      have : a * (μ ⬝ᵥ g - μ ⬝ᵥ f) = μ ⬝ᵥ w - μ ⬝ᵥ f := div_mul_cancel₀ _ hne
      linear_combination -this
    have h4 := suff h1 h2 w hw.1 h3
    have h5 := hw.2 _ h1 h3.symm
    by_contra hne
    have := variance_pos hC (sub_ne_zero.2 hne)
    linarith
  · rintro ⟨a, rfl⟩
    obtain ⟨h1, h2⟩ := comb a
    exact ⟨h1, fun v h3 h4 => by rw [suff h1 h2 v h3 h4]; linarith [nn (v - ((1 - a) • f + a • g))]⟩

/-- The **mutual fund separation theorem** with a riskless asset (one-fund theorem): `e` are the expected returns of the risky assets minus the riskless return, and `w` are the amounts
in the risky assets (the rest of the wealth is in the riskless asset). If `f` has the least variance among the portfolios with the same expected
excess return, which is not zero, then the portfolios with the least variance for their expected excess returns are exactly the multiples of `f`. -/
theorem one_fund {C : Matrix ι ι ℝ} (hC : C.PosDef) {e f : ι → ℝ} (hf : ∀ v, e ⬝ᵥ v = e ⬝ᵥ f → variance C f ≤ variance C v) (hne : e ⬝ᵥ f ≠ 0) (w : ι → ℝ) :
    (∀ v, e ⬝ᵥ v = e ⬝ᵥ w → variance C w ≤ variance C v) ↔ ∃ a : ℝ, w = a • f := by
  have foc : ∀ d : ι → ℝ, e ⬝ᵥ d = 0 → d ⬝ᵥ C.mulVec f = 0 := by
    intro d h2
    refine linear_zero (c := variance C d) fun a => ?_
    have := hf (f + a • d) (by rw [dotProduct_add, dotProduct_smul, h2, smul_zero, add_zero])
    rw [variance_add hC] at this; linarith
  have suff : ∀ (a : ℝ) (v : ι → ℝ), e ⬝ᵥ v = e ⬝ᵥ (a • f) → variance C v = variance C (a • f) + variance C (v - a • f) := by
    intro a v h4
    have h5 : v = a • f + (1 : ℝ) • (v - a • f) := by rw [one_smul, add_sub_cancel]
    nth_rw 1 [h5]
    rw [variance_add hC, Matrix.mulVec_smul, dotProduct_smul, foc (v - a • f) (by rw [dotProduct_sub, h4, sub_self])]; simp
  have nn : ∀ v, 0 ≤ variance C v := fun v => by
    by_cases h : v = 0
    · rw [h]; simp [variance]
    · exact (variance_pos hC h).le
  constructor
  · intro hw
    refine ⟨e ⬝ᵥ w / e ⬝ᵥ f, ?_⟩
    have h3 : e ⬝ᵥ w = e ⬝ᵥ ((e ⬝ᵥ w / e ⬝ᵥ f) • f) := by rw [dotProduct_smul, smul_eq_mul, div_mul_cancel₀ _ hne]
    have h4 := suff _ w h3
    have h5 := hw _ h3.symm
    by_contra hne
    have := variance_pos hC (sub_ne_zero.2 hne)
    linarith
  · rintro ⟨a, rfl⟩ v hv
    rw [suff a v hv]; linarith [nn (v - a • f)]

end Funds

end Thousand.EconomicsFour
