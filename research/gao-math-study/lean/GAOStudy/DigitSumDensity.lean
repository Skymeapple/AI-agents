import Mathlib

/-!
# Lower density of sums of digit-restricted sets (generalising Erdős Problem 125)

Erdős Problem 125 asks about `A + B`, where `A` is the set of naturals whose base-3 digits
lie in `{0, 1}` and `B` the set of naturals whose base-4 digits lie in `{0, 1}`. AlphaProof
Nexus (Google DeepMind, `APNOutputs/ErdosProblems/erdos_125.variants.positive_lower_density.lean`)
proved that `A + B` has lower density `0`, by a multiscale argument: pick `k, m` with
`4^m ≈ 3^k` (Diophantine approximation), split every summand into a high part and a low part
at that scale, and observe that the high parts of `a + b` again form an element of `A + B`
while the low parts fill at most a `1/2 + 1/3 = 5/6` fraction of each block.

This file isolates what that argument really uses and proves the general statement:

* any two bases `p, q ≥ 2` (no multiplicative-independence hypothesis: Dirichlet's
  approximation theorem gives the needed alignment `p^k ≈ q^m` for every real ratio
  `log q / log p`);
* any digit sets `D, E`, provided their largest digits `d, e` satisfy
  `d / (p - 1) + e / (q - 1) < 1`.

`lowerDensity_digitSet_add_eq_zero` is the main theorem. `erdos_125_lowerDensity` recovers the
AlphaProof Nexus result as the case `p = 3, q = 4, D = E = {0, 1}`.

The density vocabulary (`partialDensity`, `lowerDensity`) copies the definitions of
`FormalConjecturesForMathlib/Data/Set/Density.lean` in google-deepmind/formal-conjectures,
specialised to `ℕ`, so the statement can be compared with that repository verbatim.
-/

open Filter
open scoped Pointwise

namespace GAOStudy.DigitSums

/-- Naturals all of whose base-`p` digits lie in `D`. -/
def digitSet (p : ℕ) (D : Finset ℕ) : Set ℕ := {x | (Nat.digits p x).toFinset ⊆ D}

/-! ## Digits -/

section Digits

variable {p : ℕ} {D : Finset ℕ}

lemma zero_mem_digitSet : 0 ∈ digitSet p D := by simp [digitSet]

lemma mod_mem_and_div_mem (hp : 2 ≤ p) {x : ℕ} (hx : x ∈ digitSet p D) (hx0 : 0 < x) :
    x % p ∈ D ∧ x / p ∈ digitSet p D := by
  have h := Nat.digits_def' (by omega : 1 < p) hx0
  simp only [digitSet, Set.mem_setOf_eq, h, List.toFinset_cons, Finset.insert_subset_iff] at hx ⊢
  exact hx

lemma div_mem_digitSet (hp : 2 ≤ p) {x : ℕ} (hx : x ∈ digitSet p D) : x / p ∈ digitSet p D := by
  rcases Nat.eq_zero_or_pos x with rfl | h
  · simpa using (zero_mem_digitSet : 0 ∈ digitSet p D)
  · exact (mod_mem_and_div_mem hp hx h).2

lemma add_mul_mem_digitSet (hp : 2 ≤ p) {r y : ℕ} (hr : r < p) (hrD : r ∈ D)
    (hy : y ∈ digitSet p D) : r + p * y ∈ digitSet p D := by
  rcases Nat.eq_zero_or_pos (r + p * y) with h | h
  · rw [h]; exact zero_mem_digitSet
  · have hne : r ≠ 0 ∨ y ≠ 0 := by
      by_contra hc
      push Not at hc
      simp [hc.1, hc.2] at h
    simp only [digitSet, Set.mem_setOf_eq, Nat.digits_add p (by omega) r y hr hne,
      List.toFinset_cons, Finset.insert_subset_iff]
    exact ⟨hrD, hy⟩

lemma div_pow_mem_digitSet (hp : 2 ≤ p) (k : ℕ) {x : ℕ} (hx : x ∈ digitSet p D) :
    x / p ^ k ∈ digitSet p D := by
  induction k generalizing x with
  | zero => simpa using hx
  | succ k ih =>
    rw [pow_succ', ← Nat.div_div_eq_div_mul]
    exact ih (div_mem_digitSet hp hx)

lemma mod_pow_mem_digitSet (hp : 2 ≤ p) (k : ℕ) {x : ℕ} (hx : x ∈ digitSet p D) :
    x % p ^ k ∈ digitSet p D := by
  induction k generalizing x with
  | zero => rw [pow_zero, Nat.mod_one]; exact zero_mem_digitSet
  | succ k ih =>
    rcases Nat.eq_zero_or_pos x with rfl | hx0
    · simpa using (zero_mem_digitSet : 0 ∈ digitSet p D)
    obtain ⟨hr, hy⟩ := mod_mem_and_div_mem hp hx hx0
    rw [pow_succ', Nat.mod_mul]
    exact add_mul_mem_digitSet hp (Nat.mod_lt _ (by omega)) hr (ih hy)

/-- The low part bound: an element of `digitSet p D` below `p ^ k` is at most
`d (p^k - 1) / (p - 1)`, where `d` bounds the digits. -/
lemma low_bound (hp : 2 ≤ p) {d : ℕ} (hd : ∀ e ∈ D, e ≤ d) (k : ℕ) {x : ℕ}
    (hx : x ∈ digitSet p D) (hxk : x < p ^ k) : x * (p - 1) + d ≤ d * p ^ k := by
  obtain ⟨c, rfl⟩ : ∃ c, p = c + 1 := ⟨p - 1, by omega⟩
  simp only [Nat.add_sub_cancel]
  induction k generalizing x with
  | zero =>
    have : x = 0 := by simpa using hxk
    subst this; simp
  | succ k ih =>
    rcases Nat.eq_zero_or_pos x with rfl | hx0
    · simpa using Nat.le_mul_of_pos_right d (pow_pos (by omega) _)
    obtain ⟨hr, hy⟩ := mod_mem_and_div_mem hp hx hx0
    have hrd : x % (c + 1) ≤ d := hd _ hr
    have hylt : x / (c + 1) < (c + 1) ^ k := by
      rw [Nat.div_lt_iff_lt_mul (by omega), ← pow_succ]; exact hxk
    have ih' := ih hy hylt
    have hx_eq : x = x % (c + 1) + (c + 1) * (x / (c + 1)) := (Nat.mod_add_div x (c + 1)).symm
    have h1 := Nat.mul_le_mul_right c hrd
    have h2 := Nat.mul_le_mul_left (c + 1) ih'
    rw [hx_eq, pow_succ]
    nlinarith [h1, h2]

/-- Real form of the low-part bound, with `α = d / (p - 1)`. -/
lemma mod_pow_le (hp : 2 ≤ p) {d : ℕ} (hd : ∀ e ∈ D, e ≤ d) (k : ℕ) {x : ℕ}
    (hx : x ∈ digitSet p D) :
    ((x % p ^ k : ℕ) : ℝ) ≤ (d / ((p : ℝ) - 1)) * (p : ℝ) ^ k := by
  have h := low_bound hp hd k (mod_pow_mem_digitSet hp k hx)
    (Nat.mod_lt _ (pow_pos (by omega) _))
  have hp1 : (0 : ℝ) < (p : ℝ) - 1 := by
    have : (2 : ℝ) ≤ p := by exact_mod_cast hp
    linarith
  have h' : ((x % p ^ k : ℕ) : ℝ) * ((p : ℝ) - 1) ≤ d * (p : ℝ) ^ k := by
    have hc : ((p - 1 : ℕ) : ℝ) = (p : ℝ) - 1 := by
      rw [Nat.cast_sub (by omega)]; simp
    have := (Nat.cast_le (α := ℝ)).2 h
    push_cast at this
    rw [hc] at this
    linarith [(Nat.cast_nonneg d : (0 : ℝ) ≤ d)]
  rw [div_mul_eq_mul_div, le_div_iff₀ hp1]
  linarith

end Digits

/-! ## Counting -/

open Classical in
/-- Number of elements of `S` below `N`. -/
noncomputable def cnt (S : Set ℕ) (N : ℕ) : ℕ := ((Finset.range N).filter (· ∈ S)).card

lemma cnt_le (S : Set ℕ) (N : ℕ) : cnt S N ≤ N := by
  classical
  unfold cnt
  exact (Finset.card_filter_le _ _).trans (by simp)

/-- The scaling step. If every `a ∈ A` splits as `(a / P) * P + a % P` with `a / P ∈ A` and
`a % P ≤ α P`, and similarly for `B` at a scale `Q ≥ P`, then the elements of `A + B` below
`N P` are covered by `cnt (A + B) N` intervals of length about `α P + β Q + N (Q - P)`. -/
lemma cnt_scale {A B : Set ℕ} {P Q : ℕ} (N : ℕ) (hPQ : P ≤ Q) {α β : ℝ} (hα : 0 ≤ α)
    (hβ : 0 ≤ β)
    (hA : ∀ a ∈ A, a / P ∈ A ∧ ((a % P : ℕ) : ℝ) ≤ α * P)
    (hB : ∀ b ∈ B, b / Q ∈ B ∧ ((b % Q : ℕ) : ℝ) ≤ β * Q) :
    (cnt (A + B) (N * P) : ℝ) ≤
      cnt (A + B) N * (α * P + β * Q + N * ((Q : ℝ) - P) + 1) := by
  classical
  obtain ⟨t, rfl⟩ : ∃ t, Q = P + t := ⟨Q - P, by omega⟩
  set R : ℝ := α * P + β * ((P + t : ℕ) : ℝ) + N * (((P + t : ℕ) : ℝ) - P) with hR
  have hR0 : 0 ≤ R := by
    have : (0 : ℝ) ≤ ((P + t : ℕ) : ℝ) - P := by push_cast; linarith [(Nat.cast_nonneg t : (0:ℝ) ≤ t)]
    positivity
  set M := ⌊R⌋₊
  have key : (Finset.range (N * P)).filter (· ∈ A + B) ⊆
      (((Finset.range N).filter (· ∈ A + B)) ×ˢ Finset.range (M + 1)).image
        (fun yz => yz.1 * P + yz.2) := by
    intro x hx
    simp only [Finset.mem_filter, Finset.mem_range] at hx
    obtain ⟨hxN, hxS⟩ := hx
    obtain ⟨a, ha, b, hb, rfl⟩ := Set.mem_add.mp hxS
    obtain ⟨ha1, ha0⟩ := hA a ha
    obtain ⟨hb1, hb0⟩ := hB b hb
    have ea := Nat.div_add_mod' a P
    have eb := Nat.div_add_mod' b (P + t)
    set a1 := a / P
    set a0 := a % P
    set b1 := b / (P + t)
    set b0 := b % (P + t)
    have hsum : a + b = (a1 + b1) * P + (a0 + b0 + b1 * t) := by
      rw [← ea, ← eb]; ring
    have hy : a1 + b1 ∈ A + B := Set.add_mem_add ha1 hb1
    have hyN : a1 + b1 < N := by
      apply Nat.lt_of_mul_lt_mul_right (a := P)
      calc (a1 + b1) * P ≤ a + b := by rw [hsum]; exact Nat.le_add_right _ _
        _ < N * P := hxN
    have hz : a0 + b0 + b1 * t ≤ M := by
      apply Nat.le_floor
      have hb1N : (b1 : ℝ) ≤ N := by exact_mod_cast (Nat.le_add_left b1 a1).trans hyN.le
      have : ((b1 * t : ℕ) : ℝ) ≤ N * (((P + t : ℕ) : ℝ) - P) := by
        push_cast
        have : (P : ℝ) + t - P = t := by ring
        rw [this]
        exact mul_le_mul_of_nonneg_right hb1N (Nat.cast_nonneg t)
      rw [hR]
      push_cast at this hb0 ⊢
      linarith
    refine Finset.mem_image.mpr ⟨(a1 + b1, a0 + b0 + b1 * t), ?_, hsum.symm⟩
    simp only [Finset.mem_product, Finset.mem_filter, Finset.mem_range]
    exact ⟨⟨hyN, hy⟩, by omega⟩
  have hcard := (Finset.card_le_card key).trans Finset.card_image_le
  rw [Finset.card_product, Finset.card_range] at hcard
  have hcard' : (cnt (A + B) (N * P) : ℝ) ≤ cnt (A + B) N * ((M : ℝ) + 1) := by
    unfold cnt; exact_mod_cast hcard
  refine hcard'.trans (mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _))
  have := Nat.floor_le hR0
  linarith

/-! ## Alignment of powers -/

/-- For any bases `p, q ≥ 2` there are arbitrarily large powers `p^k` and `q^m` whose ratio
is within `1 + η`. This is Dirichlet's approximation theorem applied to `log q / log p`;
no irrationality is needed. -/
lemma exists_aligned_powers {p q : ℕ} (hp : 2 ≤ p) (hq : 2 ≤ q) {η : ℝ} (hη : 0 < η) (L : ℝ) :
    ∃ k m : ℕ, L ≤ (p : ℝ) ^ k ∧ L ≤ (q : ℝ) ^ m ∧
      (p : ℝ) ^ k ≤ (1 + η) * (q : ℝ) ^ m ∧ (q : ℝ) ^ m ≤ (1 + η) * (p : ℝ) ^ k := by
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp
  have hq2 : (2 : ℝ) ≤ q := by exact_mod_cast hq
  have hp0 : (0 : ℝ) < p := by linarith
  have hq0 : (0 : ℝ) < q := by linarith
  set lp := Real.log p
  set lq := Real.log q
  have hlp : 0 < lp := Real.log_pos (by linarith)
  have hlq : 0 < lq := Real.log_pos (by linarith)
  set ε0 := Real.log (1 + η)
  have hε0 : 0 < ε0 := Real.log_pos (by linarith)
  set t : ℕ := ⌈L⌉₊ + 1
  have htL : L < t := by
    have := Nat.le_ceil L
    push_cast [t]; linarith
  have ht1 : (1 : ℝ) ≤ t := by push_cast [t]; linarith [(Nat.cast_nonneg ⌈L⌉₊ : (0 : ℝ) ≤ _)]
  set n : ℕ := ⌈t * lp / ε0 + lp / lq⌉₊ + 1
  have hn0 : 0 < n := by omega
  have hn1 : t * lp / ε0 + lp / lq < (n : ℝ) + 1 := by
    have := Nat.le_ceil (t * lp / ε0 + lp / lq)
    push_cast [n]; linarith
  have hpos1 : (0 : ℝ) < (n : ℝ) + 1 := by positivity
  have hA : t * lp / ((n : ℝ) + 1) < ε0 := by
    rw [div_lt_iff₀ hpos1]
    have h1 : t * lp / ε0 < (n : ℝ) + 1 := by
      have : 0 ≤ lp / lq := by positivity
      linarith
    rw [div_lt_iff₀ hε0] at h1
    linarith
  have hB : 1 / ((n : ℝ) + 1) < lq / lp := by
    rw [div_lt_div_iff₀ hpos1 hlp]
    have h1 : lp / lq < (n : ℝ) + 1 := by
      have : 0 ≤ t * lp / ε0 := by positivity
      linarith
    rw [div_lt_iff₀ hlq] at h1
    linarith
  obtain ⟨j, m0, hm0, -, hjm⟩ := Real.exists_int_int_abs_mul_sub_le (lq / lp) hn0
  -- `j` is positive
  have hj : 0 < j := by
    by_contra hcon
    push Not at hcon
    have hm1 : (1 : ℝ) ≤ m0 := by exact_mod_cast hm0
    have : lq / lp ≤ (m0 : ℝ) * (lq / lp) - j := by
      have : (j : ℝ) ≤ 0 := by exact_mod_cast hcon
      have : lq / lp ≤ (m0 : ℝ) * (lq / lp) := by
        have : 0 < lq / lp := by positivity
        nlinarith
      linarith
    have := (le_abs_self _).trans hjm
    linarith
  obtain ⟨j', rfl⟩ : ∃ j' : ℕ, j = j' := ⟨j.toNat, (Int.toNat_of_nonneg hj.le).symm⟩
  obtain ⟨m', rfl⟩ : ∃ m' : ℕ, m0 = m' := ⟨m0.toNat, (Int.toNat_of_nonneg hm0.le).symm⟩
  have hj1 : 1 ≤ j' := by exact_mod_cast hj
  have hm1 : 1 ≤ m' := by exact_mod_cast hm0
  -- the logarithmic error
  have herr : |((t * m' : ℕ) : ℝ) * lq - ((t * j' : ℕ) : ℝ) * lp| ≤ ε0 := by
    have e : ((t * m' : ℕ) : ℝ) * lq - ((t * j' : ℕ) : ℝ) * lp
        = t * lp * ((m' : ℝ) * (lq / lp) - j') := by
      push_cast; field_simp
    rw [e, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < t * lp)]
    have hjm' : |(m' : ℝ) * (lq / lp) - j'| ≤ 1 / ((n : ℝ) + 1) := by exact_mod_cast hjm
    calc t * lp * |(m' : ℝ) * (lq / lp) - j'| ≤ t * lp * (1 / ((n : ℝ) + 1)) :=
          mul_le_mul_of_nonneg_left hjm' (by positivity)
      _ = t * lp / ((n : ℝ) + 1) := by ring
      _ ≤ ε0 := hA.le
  refine ⟨t * j', t * m', ?_, ?_, ?_, ?_⟩
  · -- `L < t ≤ 2^t ≤ p^(t j')`
    have h1 : (t : ℝ) ≤ (2 : ℝ) ^ t := by exact_mod_cast (Nat.lt_two_pow_self).le
    have h2 : (2 : ℝ) ^ t ≤ (p : ℝ) ^ t := pow_le_pow_left₀ (by norm_num) hp2 t
    have h3 : (p : ℝ) ^ t ≤ (p : ℝ) ^ (t * j') :=
      pow_le_pow_right₀ (by linarith) (Nat.le_mul_of_pos_right t hj1)
    linarith
  · have h1 : (t : ℝ) ≤ (2 : ℝ) ^ t := by exact_mod_cast (Nat.lt_two_pow_self).le
    have h2 : (2 : ℝ) ^ t ≤ (q : ℝ) ^ t := pow_le_pow_left₀ (by norm_num) hq2 t
    have h3 : (q : ℝ) ^ t ≤ (q : ℝ) ^ (t * m') :=
      pow_le_pow_right₀ (by linarith) (Nat.le_mul_of_pos_right t hm1)
    linarith
  · rw [← Real.log_le_log_iff (by positivity) (by positivity), Real.log_mul (by linarith)
      (by positivity), Real.log_pow, Real.log_pow]
    have := neg_abs_le (((t * m' : ℕ) : ℝ) * lq - ((t * j' : ℕ) : ℝ) * lp)
    linarith
  · rw [← Real.log_le_log_iff (by positivity) (by positivity), Real.log_mul (by linarith)
      (by positivity), Real.log_pow, Real.log_pow]
    have := le_abs_self (((t * m' : ℕ) : ℝ) * lq - ((t * j' : ℕ) : ℝ) * lp)
    linarith

/-! ## The density step -/

/-- Real-arithmetic core of the density step. -/
lemma ratio_bound {c c' u v η θ N R R' : ℝ} (hc : 0 ≤ c) (_hu : 0 ≤ u) (hv : 0 ≤ v)
    (hv1 : v ≤ 1) (hθ : u + v ≤ θ) (hN : 0 < N) (hR : 0 < R) (hRR' : R ≤ R')
    (hR'R : R' ≤ (1 + η) * R) (hRη : 1 ≤ η * R) (hc' : c' ≤ c * (u * R + v * R' + N * (R' - R) + 1)) :
    c' / (N * R) ≤ c / N * (θ + (N + 2) * η) := by
  have hη : 0 ≤ η := by
    by_contra h; push Not at h; nlinarith
  have hbound : u * R + v * R' + N * (R' - R) + 1 ≤ R * (θ + (N + 2) * η) := by
    have h1 : v * R' ≤ v * R + η * R := by nlinarith
    have h2 : N * (R' - R) ≤ N * (η * R) := by
      apply mul_le_mul_of_nonneg_left _ hN.le; linarith
    nlinarith
  rw [div_le_iff₀ (by positivity)]
  calc c' ≤ c * (u * R + v * R' + N * (R' - R) + 1) := hc'
    _ ≤ c * (R * (θ + (N + 2) * η)) := mul_le_mul_of_nonneg_left hbound hc
    _ = c / N * (θ + (N + 2) * η) * (N * R) := by field_simp

section Main

variable {p q : ℕ} {D E : Finset ℕ} {d e : ℕ}

/-- One application of the scaling step lowers the density at some larger scale by the
factor `(1 + θ) / 2`, where `θ = d / (p - 1) + e / (q - 1) < 1`. -/
lemma density_step (hp : 2 ≤ p) (hq : 2 ≤ q) (hd : ∀ x ∈ D, x ≤ d) (he : ∀ x ∈ E, x ≤ e)
    (hθ : (d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1) < 1) {N : ℕ} (hN : 0 < N) :
    ∃ N' ≥ 2 * N,
      (cnt (digitSet p D + digitSet q E) N' : ℝ) / N' ≤
        (cnt (digitSet p D + digitSet q E) N : ℝ) / N *
          ((1 + ((d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1))) / 2) := by
  set α : ℝ := (d : ℝ) / ((p : ℝ) - 1)
  set β : ℝ := (e : ℝ) / ((q : ℝ) - 1)
  set θ := α + β
  have hp1 : (0 : ℝ) < (p : ℝ) - 1 := by
    have : (2 : ℝ) ≤ p := by exact_mod_cast hp
    linarith
  have hq1 : (0 : ℝ) < (q : ℝ) - 1 := by
    have : (2 : ℝ) ≤ q := by exact_mod_cast hq
    linarith
  have hα : 0 ≤ α := by positivity
  have hβ : 0 ≤ β := by positivity
  have hα1 : α ≤ 1 := by linarith
  have hβ1 : β ≤ 1 := by linarith
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  set η : ℝ := (1 - θ) / (2 * (N + 2))
  have hη : 0 < η := by
    apply div_pos (by linarith) (by positivity)
  have hηN : ((N : ℝ) + 2) * η = (1 - θ) / 2 := by
    simp only [η]; field_simp
  obtain ⟨k, m, hLk, hLm, hkm, hmk⟩ := exists_aligned_powers hp hq hη (max 2 (1 / η))
  have hA : ∀ a ∈ digitSet p D, a / p ^ k ∈ digitSet p D ∧
      ((a % p ^ k : ℕ) : ℝ) ≤ α * ((p ^ k : ℕ) : ℝ) := fun a ha =>
    ⟨div_pow_mem_digitSet hp k ha, by push_cast; exact mod_pow_le hp hd k ha⟩
  have hB : ∀ b ∈ digitSet q E, b / q ^ m ∈ digitSet q E ∧
      ((b % q ^ m : ℕ) : ℝ) ≤ β * ((q ^ m : ℕ) : ℝ) := fun b hb =>
    ⟨div_pow_mem_digitSet hq m hb, by push_cast; exact mod_pow_le hq he m hb⟩
  set S := digitSet p D + digitSet q E
  have hc0 : (0 : ℝ) ≤ cnt S N := Nat.cast_nonneg _
  have hfinal : (θ + (N + 2) * η) = (1 + θ) / 2 := by rw [hηN]; ring
  rcases le_total (p ^ k) (q ^ m) with hPQ | hQP
  · -- `P = p^k ≤ Q = q^m`
    have hscale := cnt_scale N hPQ hα hβ hA hB
    have hP2 : (2 : ℝ) ≤ ((p ^ k : ℕ) : ℝ) := by push_cast; exact (le_max_left _ _).trans hLk
    refine ⟨N * p ^ k, ?_, ?_⟩
    · have : 2 ≤ p ^ k := by exact_mod_cast hP2
      nlinarith
    · have hb := ratio_bound (c := cnt S N) (c' := cnt S (N * p ^ k)) (u := α) (v := β) (η := η)
        (θ := θ) (N := N) (R := ((p ^ k : ℕ) : ℝ)) (R' := ((q ^ m : ℕ) : ℝ)) hc0 hα hβ hβ1 le_rfl
        hNr (by linarith) (by exact_mod_cast hPQ) (by push_cast; linarith)
        (by
          have := (le_max_right _ _).trans hLk
          push_cast
          rw [div_le_iff₀ hη] at this; linarith)
        hscale
      push_cast at hb ⊢
      rw [hfinal] at hb
      exact hb
  · -- `Q = q^m ≤ P = p^k`: swap the roles of the two digit sets
    have hscale := cnt_scale (A := digitSet q E) (B := digitSet p D) N hQP hβ hα hB hA
    rw [add_comm (digitSet q E)] at hscale
    have hQ2 : (2 : ℝ) ≤ ((q ^ m : ℕ) : ℝ) := by push_cast; exact (le_max_left _ _).trans hLm
    refine ⟨N * q ^ m, ?_, ?_⟩
    · have : 2 ≤ q ^ m := by exact_mod_cast hQ2
      nlinarith
    · have hb := ratio_bound (c := cnt S N) (c' := cnt S (N * q ^ m)) (u := β) (v := α) (η := η)
        (θ := θ) (N := N) (R := ((q ^ m : ℕ) : ℝ)) (R' := ((p ^ k : ℕ) : ℝ)) hc0 hβ hα hα1
        (by simp only [θ]; linarith)
        hNr (by linarith) (by exact_mod_cast hQP) (by push_cast; linarith)
        (by
          have := (le_max_right _ _).trans hLm
          push_cast
          rw [div_le_iff₀ hη] at this; linarith)
        hscale
      push_cast at hb ⊢
      rw [hfinal] at hb
      exact hb

/-- Iterating the step: at scales `N ≥ 2^n` the density drops to `((1 + θ) / 2)^n`. -/
lemma density_iter (hp : 2 ≤ p) (hq : 2 ≤ q) (hd : ∀ x ∈ D, x ≤ d) (he : ∀ x ∈ E, x ≤ e)
    (hθ : (d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1) < 1) (n : ℕ) :
    ∃ N ≥ 2 ^ n, (cnt (digitSet p D + digitSet q E) N : ℝ) / N ≤
      ((1 + ((d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1))) / 2) ^ n := by
  set θ' := (1 + ((d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1))) / 2
  have hθ'0 : 0 ≤ θ' := by
    have hp1 : (0 : ℝ) < (p : ℝ) - 1 := by
      have : (2 : ℝ) ≤ p := by exact_mod_cast hp
      linarith
    have hq1 : (0 : ℝ) < (q : ℝ) - 1 := by
      have : (2 : ℝ) ≤ q := by exact_mod_cast hq
      linarith
    positivity
  induction n with
  | zero =>
    refine ⟨1, le_rfl, ?_⟩
    have := cnt_le (digitSet p D + digitSet q E) 1
    simp only [pow_zero, Nat.cast_one, div_one]
    exact_mod_cast this
  | succ n ih =>
    obtain ⟨N, hN, hNb⟩ := ih
    have hN0 : 0 < N := lt_of_lt_of_le (pow_pos (by norm_num) n) hN
    obtain ⟨N', hN', hN'b⟩ := density_step hp hq hd he hθ hN0
    refine ⟨N', ?_, ?_⟩
    · rw [pow_succ]; omega
    · rw [pow_succ]
      exact hN'b.trans (mul_le_mul_of_nonneg_right hNb hθ'0)

/-- For every `ε > 0` there are arbitrarily large `N` with at most `ε N` elements of
`digitSet p D + digitSet q E` below `N`. -/
theorem frequently_cnt_le (hp : 2 ≤ p) (hq : 2 ≤ q) (hd : ∀ x ∈ D, x ≤ d) (he : ∀ x ∈ E, x ≤ e)
    (hθ : (d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1) < 1) {ε : ℝ} (hε : 0 < ε) :
    ∃ᶠ N in atTop, (cnt (digitSet p D + digitSet q E) N : ℝ) / N ≤ ε := by
  set θ' := (1 + ((d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1))) / 2
  have hp1 : (0 : ℝ) < (p : ℝ) - 1 := by
    have : (2 : ℝ) ≤ p := by exact_mod_cast hp
    linarith
  have hq1 : (0 : ℝ) < (q : ℝ) - 1 := by
    have : (2 : ℝ) ≤ q := by exact_mod_cast hq
    linarith
  have hθ'0 : 0 ≤ θ' := by positivity
  have hθ'1 : θ' < 1 := by simp only [θ']; linarith
  obtain ⟨n0, hn0⟩ := exists_pow_lt_of_lt_one hε hθ'1
  rw [Filter.frequently_atTop]
  intro N0
  obtain ⟨N, hN, hNb⟩ := density_iter hp hq hd he hθ (max n0 N0)
  refine ⟨N, ?_, ?_⟩
  · exact (Nat.lt_two_pow_self.le.trans (Nat.pow_le_pow_right (by norm_num) (le_max_right _ _))).trans hN
  · exact hNb.trans ((pow_le_pow_of_le_one hθ'0 hθ'1.le (le_max_left _ _)).trans hn0.le)

end Main

/-! ## Densities, in the vocabulary of google-deepmind/formal-conjectures -/

/-- `Set.partialDensity` of formal-conjectures, specialised to `ℕ` and `A = univ`. -/
noncomputable def partialDensity (S : Set ℕ) (b : ℕ) : ℝ :=
  ((S ∩ Set.univ) ∩ Set.Iio b).ncard / (Set.univ ∩ Set.Iio b).ncard

/-- `Set.lowerDensity` of formal-conjectures, specialised to `ℕ` and `A = univ`. -/
noncomputable def lowerDensity (S : Set ℕ) : ℝ := atTop.liminf (partialDensity S)

lemma partialDensity_eq (S : Set ℕ) (b : ℕ) : partialDensity S b = (cnt S b : ℝ) / b := by
  classical
  have h1 : (S ∩ Set.univ) ∩ Set.Iio b = ↑((Finset.range b).filter (· ∈ S)) := by
    ext x; simp [and_comm]
  have h2 : Set.univ ∩ Set.Iio b = ↑(Finset.range b) := by ext x; simp
  rw [partialDensity, h1, h2, Set.ncard_coe_finset, Set.ncard_coe_finset, Finset.card_range]
  rfl

lemma lowerDensity_eq_zero_of_frequently {S : Set ℕ}
    (h : ∀ ε > 0, ∃ᶠ N in atTop, (cnt S N : ℝ) / N ≤ ε) : lowerDensity S = 0 := by
  have hnonneg : ∀ b, 0 ≤ partialDensity S b := fun b => by
    rw [partialDensity_eq]; positivity
  have hle1 : ∀ b, partialDensity S b ≤ 1 := fun b => by
    rw [partialDensity_eq]
    rcases Nat.eq_zero_or_pos b with rfl | hb
    · simp
    · exact div_le_one_of_le₀ (by exact_mod_cast cnt_le S b) (Nat.cast_nonneg _)
  have hbdd : IsBoundedUnder (· ≥ ·) atTop (partialDensity S) :=
    isBoundedUnder_of ⟨0, hnonneg⟩
  have hcobdd : IsCoboundedUnder (· ≥ ·) atTop (partialDensity S) :=
    (isBoundedUnder_of ⟨1, hle1⟩).isCoboundedUnder_flip
  apply le_antisymm
  · apply le_of_forall_pos_le_add
    intro ε hε
    rw [zero_add]
    apply liminf_le_of_frequently_le _ hbdd
    simpa [partialDensity_eq] using h ε hε
  · exact le_liminf_of_le hcobdd (Eventually.of_forall hnonneg)

/-- **Main theorem.** Let `p, q ≥ 2`, let `D, E` be digit sets whose digits are at most `d`
and `e`, and suppose `d / (p - 1) + e / (q - 1) < 1`. Then the set of sums `a + b`, where
`a` has all base-`p` digits in `D` and `b` has all base-`q` digits in `E`, has lower
density `0`. -/
theorem lowerDensity_digitSet_add_eq_zero {p q : ℕ} {D E : Finset ℕ} {d e : ℕ} (hp : 2 ≤ p)
    (hq : 2 ≤ q) (hd : ∀ x ∈ D, x ≤ d) (he : ∀ x ∈ E, x ≤ e)
    (hθ : (d : ℝ) / ((p : ℝ) - 1) + (e : ℝ) / ((q : ℝ) - 1) < 1) :
    lowerDensity (digitSet p D + digitSet q E) = 0 :=
  lowerDensity_eq_zero_of_frequently fun _ hε => frequently_cnt_le hp hq hd he hθ hε

/-- Erdős Problem 125, lower-density variant (first proved in Lean by AlphaProof Nexus):
numbers with base-3 digits in `{0,1}` plus numbers with base-4 digits in `{0,1}` have lower
density `0`. Here `θ = 1/2 + 1/3 = 5/6`. -/
theorem erdos_125_lowerDensity :
    lowerDensity (digitSet 3 {0, 1} + digitSet 4 {0, 1}) = 0 :=
  lowerDensity_digitSet_add_eq_zero (d := 1) (e := 1) (by norm_num) (by norm_num)
    (by intro x hx; simp at hx; omega) (by intro x hx; simp at hx; omega) (by norm_num)

/-- A new instance in which the trivial dimension count gives nothing: base 3 with digits
`{0,1}` (dimension `log 2 / log 3 ≈ 0.631`) plus base 7 with digits `{0,1,2}`
(dimension `log 3 / log 7 ≈ 0.565`); dimensions sum to about `1.196 > 1`, yet
`θ = 1/2 + 2/6 = 5/6 < 1`. -/
theorem base3_base7_lowerDensity :
    lowerDensity (digitSet 3 {0, 1} + digitSet 7 {0, 1, 2}) = 0 :=
  lowerDensity_digitSet_add_eq_zero (d := 1) (e := 2) (by norm_num) (by norm_num)
    (by intro x hx; simp at hx; omega) (by intro x hx; simp at hx; omega) (by norm_num)

/-- Another: base 3 digits `{0,1}` plus base 5 digits `{0,1}` (dimensions `0.631 + 0.431`). -/
theorem base3_base5_lowerDensity :
    lowerDensity (digitSet 3 {0, 1} + digitSet 5 {0, 1}) = 0 :=
  lowerDensity_digitSet_add_eq_zero (d := 1) (e := 1) (by norm_num) (by norm_num)
    (by intro x hx; simp at hx; omega) (by intro x hx; simp at hx; omega) (by norm_num)

end GAOStudy.DigitSums
