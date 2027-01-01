import Mathlib

/-! # Option pricing in the binomial model (67)

A history is the list of the moves so far, the latest first; `true` is a move up. -/

namespace Discipline.Binomial

open Finset

/-- The binomial model: in each period the stock price is multiplied by `u` or `d`, and the bank pays
the interest rate `r`. -/
structure Model where
  S₀ : ℝ
  u : ℝ
  d : ℝ
  r : ℝ
  S₀_pos : 0 < S₀
  d_pos : 0 < d
  d_lt : d < 1 + r
  lt_u : 1 + r < u

variable (M : Model)

/-- The factor of one move. -/
def Model.factor (b : Bool) : ℝ := if b then M.u else M.d

/-- The stock price after a history. -/
def Model.price : List Bool → ℝ
  | [] => M.S₀
  | b :: h => Model.price h * M.factor b

/-- The wealth after a history of the self-financing strategy with initial capital `x` that holds `Δ h`
shares after the history `h` and keeps the rest in the bank. -/
def Model.wealth (x : ℝ) (Δ : List Bool → ℝ) : List Bool → ℝ
  | [] => x
  | b :: h => Δ h * M.price (b :: h) + (1 + M.r) * (Model.wealth x Δ h - Δ h * M.price h)

/-- The risk-neutral probability of a move up. -/
noncomputable def Model.q : ℝ := (1 + M.r - M.d) / (M.u - M.d)

/-- The probability of a history under independent moves with probability `q` for up. -/
noncomputable def Model.prob : List Bool → ℝ
  | [] => 1
  | b :: h => Model.prob h * if b then M.q else 1 - M.q

/-- Adding a move to a history. -/
def consEmb : Bool × List Bool ↪ List Bool :=
  ⟨fun x => x.1 :: x.2, fun x y h => by
    obtain ⟨h1, h2⟩ := List.cons.inj h; exact Prod.ext h1 h2⟩

@[simp] theorem consEmb_apply (b : Bool) (h : List Bool) : consEmb (b, h) = b :: h := rfl

/-- All histories of length `n`. -/
def histories : ℕ → Finset (List Bool)
  | 0 => {[]}
  | n + 1 => (univ ×ˢ histories n).map consEmb

theorem mem_histories {n : ℕ} {h : List Bool} : h ∈ histories n ↔ h.length = n := by
  induction n generalizing h with
  | zero => simp [histories]
  | succ n ih =>
    cases h with
    | nil => simp [histories]
    | cons b h => simp [histories, ih]

theorem sum_histories (n : ℕ) (g : List Bool → ℝ) :
    ∑ h ∈ histories (n + 1), g h = ∑ h ∈ histories n, (g (true :: h) + g (false :: h)) := by
  rw [histories, sum_map, sum_product_right]
  exact sum_congr rfl fun h _ => by simp

/-- The discounted risk-neutral expectation of a claim `X` that is paid after `n` periods and may depend
on the whole history. -/
noncomputable def Model.fairPrice (n : ℕ) (X : List Bool → ℝ) : ℝ :=
  (∑ h ∈ histories n, M.prob h * X h) / (1 + M.r) ^ n

variable {M}

theorem Model.r_pos : 0 < 1 + M.r := M.d_pos.trans M.d_lt

theorem Model.ud_pos : 0 < M.u - M.d := sub_pos.2 (M.d_lt.trans M.lt_u)

theorem Model.q_mul : M.q * (M.u - M.d) = 1 + M.r - M.d := div_mul_cancel₀ _ M.ud_pos.ne'

theorem Model.q_mem : 0 < M.q ∧ M.q < 1 :=
  ⟨div_pos (sub_pos.2 M.d_lt) M.ud_pos, by
    unfold Model.q; rw [div_lt_one M.ud_pos]; linarith [M.lt_u]⟩

theorem Model.prob_pos (h : List Bool) : 0 < M.prob h := by
  induction h with
  | nil => exact one_pos
  | cons b h ih =>
    have := M.q_mem
    cases b <;> simp only [Model.prob, if_true, Bool.false_eq_true, if_false]
    · exact mul_pos ih (by linarith)
    · exact mul_pos ih this.1

theorem Model.price_pos (h : List Bool) : 0 < M.price h := by
  induction h with
  | nil => exact M.S₀_pos
  | cons b h ih =>
    refine mul_pos ih ?_
    have h1 := M.d_pos
    have h2 := M.ud_pos
    cases b <;> simp only [Model.factor, if_true, Bool.false_eq_true, if_false] <;> linarith

/-- The probabilities of the histories of length `n` add up to one. -/
theorem sum_prob (n : ℕ) : ∑ h ∈ histories n, M.prob h = 1 := by
  induction n with
  | zero => simp [histories, Model.prob]
  | succ n ih =>
    rw [sum_histories, ← ih]
    exact sum_congr rfl fun h _ => by simp [Model.prob]; ring

/-- Discounted wealth is a martingale under the risk-neutral probability. -/
theorem wealth_step (x : ℝ) (Δ : List Bool → ℝ) (h : List Bool) :
    M.q * M.wealth x Δ (true :: h) + (1 - M.q) * M.wealth x Δ (false :: h) =
      (1 + M.r) * M.wealth x Δ h := by
  simp only [Model.wealth, Model.price, Model.factor, if_true, Bool.false_eq_true, if_false]
  linear_combination (Δ h * M.price h) * M.q_mul

/-- The fair price of the final wealth of a self-financing strategy is its initial capital. -/
theorem fairPrice_wealth (n : ℕ) (x : ℝ) (Δ : List Bool → ℝ) :
    M.fairPrice n (M.wealth x Δ) = x := by
  have h : ∑ h ∈ histories n, M.prob h * M.wealth x Δ h = x * (1 + M.r) ^ n := by
    induction n with
    | zero => simp [histories, Model.prob, Model.wealth]
    | succ n ih =>
      rw [sum_histories, pow_succ, ← mul_assoc, ← ih, sum_mul]
      refine sum_congr rfl fun h _ => ?_
      have := wealth_step (M := M) x Δ h
      simp only [Model.prob, if_true, Bool.false_eq_true, if_false]
      linear_combination M.prob h * this
  unfold Model.fairPrice
  rw [h, mul_div_cancel_right₀ _ (pow_pos M.r_pos n).ne']

/-- The value of the claim one period earlier. -/
noncomputable def Model.back (M : Model) (X : List Bool → ℝ) (h : List Bool) : ℝ :=
  (M.q * X (true :: h) + (1 - M.q) * X (false :: h)) / (1 + M.r)

/-- The number of shares that hedges the claim over one period. -/
noncomputable def Model.hedge (M : Model) (X : List Bool → ℝ) (h : List Bool) : ℝ :=
  (X (true :: h) - X (false :: h)) / (M.price h * (M.u - M.d))

/-- Entry 67, **delta hedging**: after the history `h`, wealth `w` and a holding of `D` shares replicate the
claim over the next period exactly when `w` is its discounted risk-neutral value and `D` is the hedge
`(X_up - X_down) / (S (u - d))`. -/
theorem one_period (X : List Bool → ℝ) (h : List Bool) (w D : ℝ) :
    (∀ b, D * M.price (b :: h) + (1 + M.r) * (w - D * M.price h) = X (b :: h)) ↔
      w = M.back X h ∧ D = M.hedge X h := by
  have h1 := M.price_pos h
  have h2 := M.ud_pos
  have h3 := M.r_pos
  rw [Bool.forall_bool]
  simp only [Model.price, Model.factor, if_true, Bool.false_eq_true, if_false]
  unfold Model.back Model.hedge
  rw [eq_div_iff h3.ne', eq_div_iff (mul_pos h1 h2).ne']
  constructor
  · rintro ⟨e1, e2⟩
    refine ⟨?_, by linarith⟩
    linear_combination (1 - M.q) * e1 + M.q * e2 - D * M.price h * M.q_mul
  · rintro ⟨e1, e2⟩
    constructor
    · linear_combination e1 - M.q * e2 + D * M.price h * M.q_mul
    · linear_combination e1 + (1 - M.q) * e2 + D * M.price h * M.q_mul

/-- Entry 67, **replication**: every claim `X` paid after `n` periods has a replicating self-financing
strategy. Its initial capital is the discounted risk-neutral expectation of `X`, and the numbers of
shares held before time `n` are unique. -/
theorem replication (n : ℕ) (X : List Bool → ℝ) :
    (∃ Δ, ∀ h, h.length = n → M.wealth (M.fairPrice n X) Δ h = X h) ∧
    ∀ x Δ x' Δ', (∀ h, h.length = n → M.wealth x Δ h = X h) →
      (∀ h, h.length = n → M.wealth x' Δ' h = X h) →
      x = M.fairPrice n X ∧ x' = x ∧ ∀ h, h.length < n → Δ' h = Δ h := by
  have hfair : ∀ x Δ, (∀ h, h.length = n → M.wealth x Δ h = X h) → x = M.fairPrice n X := by
    intro x Δ hx
    rw [← fairPrice_wealth (M := M) n x Δ]
    unfold Model.fairPrice
    congr 1
    exact sum_congr rfl fun h hh => by rw [hx h (mem_histories.1 hh)]
  constructor
  · suffices ∃ x Δ, ∀ h, h.length = n → M.wealth x Δ h = X h by
      obtain ⟨x, Δ, h⟩ := this
      exact ⟨Δ, by rw [← hfair x Δ h]; exact h⟩
    clear hfair
    induction n generalizing X with
    | zero => exact ⟨X [], 0, fun h hh => by rw [List.length_eq_zero_iff.1 hh]; rfl⟩
    | succ n ih =>
      obtain ⟨x, Δ, hΔ⟩ := ih (M.back X)
      let Δ' : List Bool → ℝ := fun h => if h.length < n then Δ h else M.hedge X h
      have hsame : ∀ h : List Bool, h.length ≤ n → M.wealth x Δ' h = M.wealth x Δ h := by
        intro h
        induction h with
        | nil => intro _; rfl
        | cons b h ih =>
          intro hl
          rw [List.length_cons] at hl
          have : Δ' h = Δ h := if_pos (by omega)
          rw [Model.wealth, Model.wealth, ih (by omega), this]
      refine ⟨x, Δ', fun h hh => ?_⟩
      cases h with
      | nil => simp at hh
      | cons b h =>
        have hl : h.length = n := by simpa using hh
        have : Δ' h = M.hedge X h := if_neg (by omega)
        refine (one_period X h (M.wealth x Δ' h) (Δ' h)).2 ⟨?_, this⟩ b
        rw [hsame h hl.le, hΔ h hl]
  · intro x Δ x' Δ' h1 h2
    refine ⟨hfair x Δ h1, (hfair x' Δ' h2).trans (hfair x Δ h1).symm, ?_⟩
    clear hfair
    induction n generalizing X with
    | zero => intro h hh; omega
    | succ n ih =>
      have e1 : ∀ h, h.length = n → M.wealth x Δ h = M.back X h ∧ Δ h = M.hedge X h := fun h hh =>
        (one_period X h _ _).1 fun b => h1 (b :: h) (by simp [hh])
      have e2 : ∀ h, h.length = n → M.wealth x' Δ' h = M.back X h ∧ Δ' h = M.hedge X h := fun h hh =>
        (one_period X h _ _).1 fun b => h2 (b :: h) (by simp [hh])
      intro h hh
      rcases Nat.lt_succ_iff_lt_or_eq.1 hh with hh | hh
      · exact ih (M.back X) (fun h hh => (e1 h hh).1) (fun h hh => (e2 h hh).1) h hh
      · rw [(e1 h hh).2, (e2 h hh).2]

variable (M) in
/-- An arbitrage when the claim `X` can be traded at time `0` for the price `c`: hold `a` units of it and
follow a self-financing strategy, with no money spent in total, and end with nonnegative wealth that is
positive after some history. -/
def Model.Arbitrage (n : ℕ) (X : List Bool → ℝ) (c : ℝ) : Prop :=
  ∃ (a : ℝ) (Δ : List Bool → ℝ), (∀ h, h.length = n → 0 ≤ M.wealth (-(a * c)) Δ h + a * X h) ∧
    ∃ h, h.length = n ∧ 0 < M.wealth (-(a * c)) Δ h + a * X h

/-- Entry 67, **the unique no-arbitrage price**: the market in which the claim `X` is traded at the price
`c` has no arbitrage if and only if `c` is the discounted risk-neutral expectation of `X`. In particular
the binomial market itself has no arbitrage. -/
theorem no_arbitrage_price (n : ℕ) (X : List Bool → ℝ) (c : ℝ) :
    ¬ M.Arbitrage n X c ↔ c = M.fairPrice n X := by
  constructor
  · intro hna
    by_contra hne
    obtain ⟨Δ, hΔ⟩ := (replication (M := M) n X).1
    have hlin : ∀ (k x y : ℝ) (Δ : List Bool → ℝ) h, M.wealth (k * x + y) (fun h => k * Δ h) h =
        k * M.wealth x Δ h + (1 + M.r) ^ h.length * y := by
      intro k x y Δ h
      induction h with
      | nil => simp [Model.wealth]
      | cons b h ih => rw [Model.wealth, Model.wealth, ih, List.length_cons, pow_succ]; ring
    -- buy the cheaper and sell the dearer of the claim and its replication
    have hgain : ∀ a : ℝ, 0 < a * (M.fairPrice n X - c) → M.Arbitrage n X c := by
      intro a ha
      have h1 : ∀ h, h.length = n →
          0 < M.wealth (-(a * c)) (fun h => -a * Δ h) h + a * X h := by
        intro h hh
        have : -(a * c) = -a * M.fairPrice n X + a * (M.fairPrice n X - c) := by ring
        rw [this, hlin, hΔ h hh]
        have := mul_pos (pow_pos M.r_pos h.length) ha
        linarith
      exact ⟨a, _, fun h hh => (h1 h hh).le, List.replicate n true, by simp, h1 _ (by simp)⟩
    have hd : M.fairPrice n X - c ≠ 0 := sub_ne_zero.2 (Ne.symm hne)
    exact hna (hgain _ (mul_self_pos.2 hd))
  · rintro rfl ⟨a, Δ, h1, h₀, hh₀, hpos⟩
    have h2 : 0 < ∑ h ∈ histories n,
        M.prob h * (M.wealth (-(a * M.fairPrice n X)) Δ h + a * X h) :=
      sum_pos' (fun h hh => mul_nonneg (M.prob_pos h).le (h1 h (mem_histories.1 hh)))
        ⟨h₀, mem_histories.2 hh₀, mul_pos (M.prob_pos h₀) hpos⟩
    have h3 := fairPrice_wealth (M := M) n (-(a * M.fairPrice n X)) Δ
    have h4 : (0 : ℝ) < (1 + M.r) ^ n := pow_pos M.r_pos n
    have h5 : ∑ h ∈ histories n, M.prob h * (M.wealth (-(a * M.fairPrice n X)) Δ h + a * X h) =
        (1 + M.r) ^ n * (M.fairPrice n (M.wealth (-(a * M.fairPrice n X)) Δ) +
          a * M.fairPrice n X) := by
      simp_rw [mul_add, sum_add_distrib]
      unfold Model.fairPrice
      rw [mul_div_cancel₀ _ h4.ne']
      congr 1
      rw [mul_left_comm, mul_div_cancel₀ _ h4.ne', mul_sum]
      exact sum_congr rfl fun h _ => by ring
    rw [h5, h3, neg_add_cancel, mul_zero] at h2
    exact lt_irrefl _ h2

/-- Entry 67, **the binomial pricing formula**: a claim `g(Sₙ)` on the final stock price costs
`(1 + r)⁻ⁿ ∑ₖ C(n, k) qᵏ (1 - q)ⁿ⁻ᵏ g(S₀ uᵏ dⁿ⁻ᵏ)`. -/
theorem binomial_formula (n : ℕ) (g : ℝ → ℝ) :
    M.fairPrice n (fun h => g (M.price h)) =
      (∑ k ∈ range (n + 1), (n.choose k : ℝ) * M.q ^ k * (1 - M.q) ^ (n - k) *
        g (M.S₀ * M.u ^ k * M.d ^ (n - k))) / (1 + M.r) ^ n := by
  unfold Model.fairPrice
  congr 1
  have hprice : ∀ h : List Bool, M.price h = M.S₀ * M.u ^ h.count true * M.d ^ h.count false := by
    intro h
    induction h with
    | nil => simp [Model.price]
    | cons b h ih => cases b <;> simp [Model.price, Model.factor, ih, pow_succ] <;> ring
  have hprob : ∀ h : List Bool, M.prob h = M.q ^ h.count true * (1 - M.q) ^ h.count false := by
    intro h
    induction h with
    | nil => simp [Model.prob]
    | cons b h ih => cases b <;> simp [Model.prob, ih, pow_succ] <;> ring
  have key : ∀ (n : ℕ) (G : ℕ → ℕ → ℝ), ∑ h ∈ histories n, G (h.count true) (h.count false) =
      ∑ k ∈ range (n + 1), (n.choose k : ℝ) * G k (n - k) := by
    intro n
    induction n with
    | zero => intro G; simp [histories]
    | succ n ih =>
      intro G
      rw [sum_histories]
      simp only [List.count_cons_self, sum_add_distrib,
        List.count_cons_of_ne (show (false : Bool) ≠ true by decide),
        List.count_cons_of_ne (show (true : Bool) ≠ false by decide)]
      rw [ih fun a b => G (a + 1) b, ih fun a b => G a (b + 1), sum_range_succ' _ (n + 1)]
      have e1 : ∀ k ∈ range (n + 1), (((n + 1).choose (k + 1) : ℕ) : ℝ) * G (k + 1) (n + 1 - (k + 1)) =
          n.choose k * G (k + 1) (n - k) + n.choose (k + 1) * G (k + 1) (n - k) := by
        intro k _
        rw [Nat.choose_succ_succ, Nat.add_sub_add_right]; push_cast; ring
      rw [sum_congr rfl e1, sum_add_distrib, add_assoc]
      congr 1
      rw [sum_range_succ' _ n, sum_range_succ _ n]
      simp only [Nat.choose_succ_self, Nat.cast_zero, zero_mul, add_zero, Nat.choose_zero_right]
      congr 1
      refine sum_congr rfl fun k hk => ?_
      rw [mem_range] at hk
      have : n - (k + 1) + 1 = n - k := by omega
      rw [this]
  have := key n fun a b => M.q ^ a * (1 - M.q) ^ b * g (M.S₀ * M.u ^ a * M.d ^ b)
  simp_rw [hprice, hprob]
  rw [this]
  exact sum_congr rfl fun k _ => by ring

end Discipline.Binomial
