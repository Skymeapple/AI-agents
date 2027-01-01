import Mathlib.SetTheory.Ordinal.Exponential
import Mathlib.SetTheory.Ordinal.Arithmetic
import Mathlib.Data.Nat.Log
import Mathlib.Tactic

/-! # Goodstein's theorem -/

open Ordinal

namespace Thousand.Logic2Goodstein

theorem log_lt {b n : ℕ} (hn : n ≠ 0) : Nat.log b n < n := Nat.log_lt_self b hn

theorem mod_lt {b n : ℕ} (hn : n ≠ 0) : n % b ^ Nat.log b n < n := by
  rcases Nat.eq_zero_or_pos b with rfl | hb
  · simpa [Nat.mod_one] using Nat.pos_of_ne_zero hn
  · exact (Nat.mod_lt _ (pow_pos hb _)).trans_le (Nat.pow_log_le_self b hn)

/-- The base change of the Goodstein process: write `n` in hereditary base `b`, that is, as a sum of terms
`q * b ^ k` with digits `0 < q < b` in which the exponents `k` are written in hereditary base `b` too, and
replace every `b` by `b + 1`. The recursion splits off the leading term, of exponent `k = log_b n`. -/
def bump (b n : ℕ) : ℕ :=
  if h : n = 0 then 0 else
    (n / b ^ Nat.log b n) * (b + 1) ^ bump b (Nat.log b n) + bump b (n % b ^ Nat.log b n)
termination_by n
decreasing_by
  · exact log_lt h
  · exact mod_lt h

/-- The **Goodstein sequence** of `m`: it starts with `m`; the term with index `i` is written in hereditary
base `i + 2`, the base is changed to `i + 3`, and `1` is subtracted. -/
def goodstein (m : ℕ) : ℕ → ℕ
  | 0 => m
  | i + 1 => bump (i + 2) (goodstein m i) - 1

/-- `4 = 2 ^ 2` becomes `3 ^ 3`. -/
example : bump 2 4 = 27 := by
  have h2 : Nat.log 2 2 = 1 := by decide
  have h4 : Nat.log 2 4 = 2 := by decide
  simp [bump, h2, h4]

/-- The value of the hereditary base `b` representation of `n`, with `b` replaced by the ordinal `W`. -/
noncomputable def val (W : Ordinal.{0}) (b n : ℕ) : Ordinal.{0} :=
  if h : n = 0 then 0 else
    W ^ val W b (Nat.log b n) * (n / b ^ Nat.log b n : ℕ) + val W b (n % b ^ Nat.log b n)
termination_by n
decreasing_by
  · exact log_lt h
  · exact mod_lt h

theorem val_zero (W : Ordinal) (b : ℕ) : val W b 0 = 0 := by rw [val]; simp

theorem val_of_ne {W : Ordinal} {b n : ℕ} (h : n ≠ 0) : val W b n =
    W ^ val W b (Nat.log b n) * (n / b ^ Nat.log b n : ℕ) + val W b (n % b ^ Nat.log b n) := by
  conv_lhs => rw [val, dif_neg h]

theorem digit_pos {b n : ℕ} (hb : 2 ≤ b) (h : n ≠ 0) : 0 < n / b ^ Nat.log b n :=
  Nat.div_pos (Nat.pow_log_le_self b h) (by positivity)

theorem digit_lt {b n : ℕ} (hb : 2 ≤ b) : n / b ^ Nat.log b n < b := by
  rw [Nat.div_lt_iff_lt_mul (by positivity), ← pow_succ']
  exact Nat.lt_pow_succ_log_self (by omega) n

theorem block_lt {W e s : Ordinal} {q : ℕ} (hs : s < W ^ e) : W ^ e * q + s < W ^ e * (q + 1 : ℕ) := by
  rw [Nat.cast_succ, mul_add_one]
  exact add_lt_add_right hs _

theorem opow_log_le {W : Ordinal} {b : ℕ} (hb : 2 ≤ b) {n : ℕ} (h : n ≠ 0) :
    W ^ val W b (Nat.log b n) ≤ val W b n := by
  rw [val_of_ne h]
  refine le_trans ?_ le_self_add
  exact le_mul_of_one_le_right' (by exact_mod_cast digit_pos hb h)

/-- Numbers below `b ^ j` have a value below `W ^ val j`, if the values up to `j` increase. -/
theorem val_lt_opow {W : Ordinal} {b : ℕ} (hb : 2 ≤ b) (hW : (b : Ordinal) ≤ W) (x : ℕ) :
    ∀ j, (∀ i k, i < k → k ≤ j → val W b i < val W b k) → x < b ^ j → val W b x < W ^ val W b j := by
  have hW1 : 0 < W := lt_of_lt_of_le (by exact_mod_cast (by omega : 0 < b)) hW
  induction x using Nat.strong_induction_on with
  | _ x ih =>
    intro j hj hx
    rcases eq_or_ne x 0 with rfl | h0
    · rw [val_zero]; exact opow_pos _ hW1
    have hlog : Nat.log b x < j := (Nat.log_lt_iff_lt_pow (by omega) h0).2 hx
    rw [val_of_ne h0]
    refine (block_lt (ih _ (mod_lt h0) _ (fun i k h1 h2 => hj i k h1 (h2.trans hlog.le))
      (Nat.mod_lt _ (by positivity)))).trans_le ?_
    have h1 : ((x / b ^ Nat.log b x + 1 : ℕ) : Ordinal) ≤ W :=
      le_trans (by exact_mod_cast digit_lt hb) hW
    refine (mul_le_mul_right h1 _).trans ?_
    rw [← opow_succ]
    exact opow_le_opow_right hW1 (Order.succ_le_of_lt (hj _ _ hlog le_rfl))

theorem val_strictMono {W : Ordinal} {b : ℕ} (hb : 2 ≤ b) (hW : (b : Ordinal) ≤ W) :
    StrictMono (val W b) := by
  have hW1 : 0 < W := lt_of_lt_of_le (by exact_mod_cast (by omega : 0 < b)) hW
  intro m n
  induction n using Nat.strong_induction_on generalizing m with
  | _ n ih =>
    intro hmn
    have hn : n ≠ 0 := by omega
    rcases eq_or_ne m 0 with rfl | hm
    · rw [val_zero]; exact (opow_pos _ hW1).trans_le (opow_log_le hb hn)
    have hmono (j : ℕ) (hj : j < n) (i k : ℕ) (h1 : i < k) (h2 : k ≤ j) : val W b i < val W b k :=
      ih k (by omega) h1
    have hr : val W b (m % b ^ Nat.log b m) < W ^ val W b (Nat.log b m) :=
      val_lt_opow hb hW _ _ (hmono _ ((log_lt hm).trans hmn)) (Nat.mod_lt _ (by positivity))
    have hle : Nat.log b m ≤ Nat.log b n := Nat.log_mono_right hmn.le
    rcases hle.lt_or_eq with hlt | heq
    · refine (val_lt_opow hb hW m _ (hmono _ (log_lt hn)) ?_).trans_le (opow_log_le hb hn)
      exact (Nat.log_lt_iff_lt_pow (by omega) hm).1 hlt
    · rw [val_of_ne hm, val_of_ne hn]
      rw [heq] at hr ⊢
      have hq : m / b ^ Nat.log b n ≤ n / b ^ Nat.log b n := Nat.div_le_div_right hmn.le
      rcases hq.lt_or_eq with hq | hq
      · refine (block_lt hr).trans_le (le_trans ?_ le_self_add)
        exact mul_le_mul_right (by exact_mod_cast hq) _
      · rw [hq]
        refine add_lt_add_right (ih _ (mod_lt hn) ?_) _
        have h1 := Nat.div_add_mod m (b ^ Nat.log b n)
        have h2 := Nat.div_add_mod n (b ^ Nat.log b n)
        rw [hq] at h1
        omega

theorem bump_zero (b : ℕ) : bump b 0 = 0 := by rw [bump]; simp

theorem bump_of_ne {b n : ℕ} (h : n ≠ 0) : bump b n =
    (n / b ^ Nat.log b n) * (b + 1) ^ bump b (Nat.log b n) + bump b (n % b ^ Nat.log b n) := by
  conv_lhs => rw [bump, dif_neg h]

/-- The base change is the value at `W = b + 1`. -/
theorem val_natCast (b n : ℕ) : val (b + 1 : ℕ) b n = bump b n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases eq_or_ne n 0 with rfl | h
    · rw [val_zero, bump_zero]; simp
    · rw [val_of_ne h, bump_of_ne h, ih _ (log_lt h), ih _ (mod_lt h), opow_natCast]
      rw [mul_comm (n / b ^ Nat.log b n)]
      push_cast
      rfl

theorem bump_strictMono {b : ℕ} (hb : 2 ≤ b) : StrictMono (bump b) := fun m n h => by
  have := val_strictMono (W := (b + 1 : ℕ)) hb (by exact_mod_cast Nat.le_succ b) h
  rw [val_natCast, val_natCast] at this
  exact_mod_cast this

theorem bump_lt_pow {b : ℕ} (hb : 2 ≤ b) {x j : ℕ} (h : x < b ^ j) :
    bump b x < (b + 1) ^ bump b j := by
  have hW : ((b : ℕ) : Ordinal) ≤ (b + 1 : ℕ) := by exact_mod_cast Nat.le_succ b
  have := val_lt_opow (W := (b + 1 : ℕ)) hb hW x j (fun i k h _ => val_strictMono hb hW h) h
  rw [val_natCast, val_natCast, opow_natCast] at this
  exact_mod_cast this

/-- The ordinal does not change when the base does. -/
theorem val_bump (W : Ordinal) {b : ℕ} (hb : 2 ≤ b) (n : ℕ) :
    val W (b + 1) (bump b n) = val W b n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases eq_or_ne n 0 with rfl | h
    · rw [bump_zero, val_zero, val_zero]
    have hq := digit_pos hb h
    have hq' : n / b ^ Nat.log b n < b + 1 := (digit_lt hb).trans (Nat.lt_succ_self b)
    have hr : bump b (n % b ^ Nat.log b n) < (b + 1) ^ bump b (Nat.log b n) :=
      bump_lt_pow hb (Nat.mod_lt _ (by positivity))
    have hP : 0 < (b + 1) ^ bump b (Nat.log b n) := by positivity
    have hne : bump b n ≠ 0 := by
      have := bump_strictMono hb (Nat.pos_of_ne_zero h); omega
    have hdiv : bump b n / (b + 1) ^ bump b (Nat.log b n) = n / b ^ Nat.log b n := by
      rw [bump_of_ne h, mul_comm, Nat.mul_add_div hP, Nat.div_eq_of_lt hr, add_zero]
    have hmod : bump b n % (b + 1) ^ bump b (Nat.log b n) = bump b (n % b ^ Nat.log b n) := by
      rw [bump_of_ne h, mul_comm, Nat.mul_add_mod, Nat.mod_eq_of_lt hr]
    have hlog : Nat.log (b + 1) (bump b n) = bump b (Nat.log b n) := by
      have hdm := Nat.div_add_mod (bump b n) ((b + 1) ^ bump b (Nat.log b n))
      rw [hdiv, hmod] at hdm
      refine Nat.log_eq_of_pow_le_of_lt_pow ?_ ?_
      · rw [← hdm]; exact (Nat.le_mul_of_pos_right _ hq).trans (Nat.le_add_right _ _)
      · rw [← hdm, pow_succ]
        calc _ < (b + 1) ^ bump b (Nat.log b n) * (n / b ^ Nat.log b n + 1) := by
              rw [mul_add_one]; omega
          _ ≤ _ := Nat.mul_le_mul_left _ hq'
    rw [val_of_ne hne, hlog, hdiv, hmod, ih _ (log_lt h), ih _ (mod_lt h), ← val_of_ne h]

/-- Q1149185, **Goodstein's theorem**: every Goodstein sequence reaches `0`. -/
theorem goodstein_terminates (m : ℕ) : ∃ i, goodstein m i = 0 := by
  by_contra! h
  have hdec (i : ℕ) : val ω (i + 1 + 2) (goodstein m (i + 1)) < val ω (i + 2) (goodstein m i) := by
    have hb : 2 ≤ i + 2 := by omega
    rw [← val_bump ω hb (goodstein m i)]
    refine val_strictMono (by omega) (natCast_lt_omega0 _).le ?_
    have h1 := h (i + 1)
    change bump (i + 2) (goodstein m i) - 1 ≠ 0 at h1
    change bump (i + 2) (goodstein m i) - 1 < _
    omega
  exact (RelEmbedding.wellFounded_iff_isEmpty.1 (wellFounded_lt (α := Ordinal.{0}))).false
    (RelEmbedding.natGT (fun i => val ω (i + 2) (goodstein m i)) hdec)

/-- From then on the sequence stays at `0`. -/
theorem goodstein_eventually_zero (m : ℕ) : ∃ i, ∀ j ≥ i, goodstein m j = 0 := by
  obtain ⟨i, hi⟩ := goodstein_terminates m
  refine ⟨i, fun j hj => ?_⟩
  induction j, hj using Nat.le_induction with
  | base => exact hi
  | succ j _ ih => rw [goodstein, ih, bump_zero]

end Thousand.Logic2Goodstein
