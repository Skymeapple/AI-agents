import GAOStudy.DigitSumDensity

/-!
# Sums of finitely many digit-restricted sets

`GAOStudy.DigitSums.lowerDensity_digitSet_add_eq_zero` handles two summands. Here the
argument is rebuilt so that it no longer depends on the number of summands:

* `Covers S P c s` abstracts the one property of a digit set the multiscale argument uses:
  every element is `y P + r` with `y ∈ S` and `0 ≤ r ≤ c + s y`. It is closed under `+`
  (`Covers.add`), so it passes to any finite sum of sets (`covers_sum`).
* `cnt_le_of_covers` is the counting step for any covered set.
* `exists_simultaneous_aligned` is a simultaneous Dirichlet approximation, proved from the
  pigeonhole principle: for any bases `p₀, …, pₙ₋₁ ≥ 2` there are arbitrarily large scales at
  which powers of *all* of them agree to within a factor `1 + η`. Mathlib has only the
  one-number version (`Real.exists_int_int_abs_mul_sub_le`), which suffices for two bases.

Main theorem: `lowerDensity_sum_digitSet_eq_zero`. If `∑ dᵢ / (pᵢ - 1) < 1`, the set of
sums `a₀ + ⋯ + aₙ₋₁`, where `aᵢ` has all base-`pᵢ` digits in `Dᵢ ⊆ [0, dᵢ]`, has lower
density `0`.
-/

open Filter
open scoped Pointwise

namespace GAOStudy.DigitSums

/-! ## Covered sets -/

/-- `S` is covered at scale `P` with slack `(c, s)`: every `x ∈ S` is `y P + r` for some
`y ∈ S` with `0 ≤ r ≤ c + s y`. -/
def Covers (S : Set ℕ) (P : ℕ) (c s : ℝ) : Prop :=
  ∀ x ∈ S, ∃ y ∈ S, y * P ≤ x ∧ (x : ℝ) ≤ y * P + c + s * y

lemma Covers.mono {S : Set ℕ} {P : ℕ} {c s c' s' : ℝ} (h : Covers S P c s) (hc : c ≤ c')
    (hs : s ≤ s') : Covers S P c' s' := by
  intro x hx
  obtain ⟨y, hy, h1, h2⟩ := h x hx
  refine ⟨y, hy, h1, ?_⟩
  have : s * y ≤ s' * y := mul_le_mul_of_nonneg_right hs (Nat.cast_nonneg y)
  linarith

lemma covers_zero (P : ℕ) (s : ℝ) : Covers (0 : Set ℕ) P 0 s := by
  intro x hx
  rw [Set.mem_zero] at hx
  subst hx
  exact ⟨0, Set.mem_zero.2 rfl, by simp, by simp⟩

lemma Covers.add {A B : Set ℕ} {P : ℕ} {c₁ c₂ s : ℝ} (hA : Covers A P c₁ s)
    (hB : Covers B P c₂ s) : Covers (A + B) P (c₁ + c₂) s := by
  intro x hx
  obtain ⟨a, ha, b, hb, rfl⟩ := Set.mem_add.mp hx
  obtain ⟨y, hy, h1, h2⟩ := hA a ha
  obtain ⟨z, hz, h3, h4⟩ := hB b hb
  refine ⟨y + z, Set.add_mem_add hy hz, by rw [add_mul]; exact Nat.add_le_add h1 h3, ?_⟩
  have e : ((y + z : ℕ) : ℝ) * P + (c₁ + c₂) + s * ((y + z : ℕ) : ℝ)
      = ((y : ℝ) * P + c₁ + s * y) + ((z : ℝ) * P + c₂ + s * z) := by push_cast; ring
  rw [e]
  push_cast
  linarith

lemma covers_sum {ι : Type*} (t : Finset ι) (A : ι → Set ℕ) (P : ℕ) (c : ι → ℝ) (s : ℝ)
    (h : ∀ i ∈ t, Covers (A i) P (c i) s) : Covers (∑ i ∈ t, A i) P (∑ i ∈ t, c i) s := by
  classical
  induction t using Finset.induction_on with
  | empty => simpa using covers_zero P s
  | insert i t hi ih =>
    rw [Finset.sum_insert hi, Finset.sum_insert hi]
    exact (h i (Finset.mem_insert_self i t)).add
      (ih fun j hj => h j (Finset.mem_insert_of_mem hj))

/-- The counting step: a covered set has at most `cnt S N · (c + s N + 1)` elements below
`N P`. -/
lemma cnt_le_of_covers {S : Set ℕ} {P : ℕ} {c s : ℝ} (hc : 0 ≤ c) (hs : 0 ≤ s)
    (h : Covers S P c s) (N : ℕ) :
    (cnt S (N * P) : ℝ) ≤ cnt S N * (c + s * N + 1) := by
  classical
  set M := ⌊c + s * N⌋₊
  have key : (Finset.range (N * P)).filter (· ∈ S) ⊆
      (((Finset.range N).filter (· ∈ S)) ×ˢ Finset.range (M + 1)).image
        (fun yz => yz.1 * P + yz.2) := by
    intro x hx
    simp only [Finset.mem_filter, Finset.mem_range] at hx
    obtain ⟨hxN, hxS⟩ := hx
    obtain ⟨y, hy, h1, h2⟩ := h x hxS
    have hyN : y < N := Nat.lt_of_mul_lt_mul_right (a := P) (lt_of_le_of_lt h1 hxN)
    have hz : x - y * P ≤ M := by
      apply Nat.le_floor
      rw [Nat.cast_sub h1]
      push_cast
      have : s * y ≤ s * N := mul_le_mul_of_nonneg_left (by exact_mod_cast hyN.le) hs
      linarith
    refine Finset.mem_image.mpr ⟨(y, x - y * P), ?_, Nat.add_sub_cancel' h1⟩
    simp only [Finset.mem_product, Finset.mem_filter, Finset.mem_range]
    exact ⟨⟨hyN, hy⟩, Nat.lt_succ_of_le hz⟩
  have hcard := (Finset.card_le_card key).trans Finset.card_image_le
  rw [Finset.card_product, Finset.card_range] at hcard
  have hcard' : (cnt S (N * P) : ℝ) ≤ cnt S N * ((M : ℝ) + 1) := by
    unfold cnt; exact_mod_cast hcard
  refine hcard'.trans (mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _))
  have := Nat.floor_le (by positivity : 0 ≤ c + s * N)
  linarith

/-- A digit set is covered at every scale `P ≤ p^k`, with slack `(α p^k, p^k - P)`,
`α = d / (p - 1)`. -/
lemma covers_digitSet {p : ℕ} {D : Finset ℕ} {d : ℕ} (hp : 2 ≤ p) (hd : ∀ x ∈ D, x ≤ d)
    (k P : ℕ) (hP : P ≤ p ^ k) :
    Covers (digitSet p D) P ((d : ℝ) / ((p : ℝ) - 1) * (p : ℝ) ^ k) ((p : ℝ) ^ k - P) := by
  intro x hx
  refine ⟨x / p ^ k, div_pow_mem_digitSet hp k hx, ?_, ?_⟩
  · exact (Nat.mul_le_mul_left _ hP).trans (Nat.div_mul_le_self x (p ^ k))
  · have hm := mod_pow_le hp hd k hx
    have e : (x : ℝ) = (p : ℝ) ^ k * ((x / p ^ k : ℕ) : ℝ) + ((x % p ^ k : ℕ) : ℝ) := by
      exact_mod_cast (Nat.div_add_mod x (p ^ k)).symm
    have e2 : ((x / p ^ k : ℕ) : ℝ) * P + (d : ℝ) / ((p : ℝ) - 1) * (p : ℝ) ^ k
        + ((p : ℝ) ^ k - P) * ((x / p ^ k : ℕ) : ℝ)
        = (p : ℝ) ^ k * ((x / p ^ k : ℕ) : ℝ) + (d : ℝ) / ((p : ℝ) - 1) * (p : ℝ) ^ k := by
      ring
    rw [e2, e]
    linarith

/-! ## Simultaneous alignment of powers -/

/-- Simultaneous Dirichlet approximation, in the form needed here: for positive reals
`a₀, …, aₙ₋₁` and any `c > 0`, `M ≥ 1`, some `D ≥ c` lies within `aᵢ / M` of an integer
multiple of every `aᵢ`. Pigeonhole on the boxes of side `1/M` in `[0,1)ⁿ`. -/
lemma exists_common_near_multiple {n : ℕ} (a : Fin n → ℝ) (ha : ∀ i, 0 < a i) {c : ℝ}
    (hc : 0 < c) {M : ℕ} (hM : 0 < M) :
    ∃ D : ℝ, c ≤ D ∧ ∀ i, ∃ k : ℤ, |D - k * a i| < a i / M := by
  classical
  have hMr : (0 : ℝ) < M := by exact_mod_cast hM
  let box : ℕ → (Fin n → Fin M) := fun j i =>
    ⟨⌊(M : ℝ) * Int.fract ((j : ℝ) * c / a i)⌋₊, by
      have h0 := Int.fract_nonneg ((j : ℝ) * c / a i)
      have h1 := Int.fract_lt_one ((j : ℝ) * c / a i)
      apply (Nat.floor_lt (by positivity)).2
      nlinarith⟩
  have key : ∀ j₁ j₂ : ℕ, j₁ < j₂ → box j₁ = box j₂ →
      ∃ D : ℝ, c ≤ D ∧ ∀ i, ∃ k : ℤ, |D - k * a i| < a i / M := by
    intro j₁ j₂ hlt hb
    refine ⟨((j₂ : ℝ) - j₁) * c, ?_, fun i => ?_⟩
    · have : ((j₁ : ℝ) + 1) ≤ j₂ := by exact_mod_cast hlt
      nlinarith
    · have hfl : ⌊(M : ℝ) * Int.fract ((j₁ : ℝ) * c / a i)⌋₊ =
          ⌊(M : ℝ) * Int.fract ((j₂ : ℝ) * c / a i)⌋₊ := congrArg Fin.val (congrFun hb i)
      have hu0 : 0 ≤ (M : ℝ) * Int.fract ((j₁ : ℝ) * c / a i) :=
        mul_nonneg hMr.le (Int.fract_nonneg _)
      have hv0 : 0 ≤ (M : ℝ) * Int.fract ((j₂ : ℝ) * c / a i) :=
        mul_nonneg hMr.le (Int.fract_nonneg _)
      have h1 := Nat.floor_le hu0
      have h2 := Nat.lt_floor_add_one ((M : ℝ) * Int.fract ((j₁ : ℝ) * c / a i))
      have h3 := Nat.floor_le hv0
      have h4 := Nat.lt_floor_add_one ((M : ℝ) * Int.fract ((j₂ : ℝ) * c / a i))
      rw [hfl] at h1 h2
      have huv : |(M : ℝ) * Int.fract ((j₂ : ℝ) * c / a i) -
          (M : ℝ) * Int.fract ((j₁ : ℝ) * c / a i)| < 1 :=
        abs_sub_lt_iff.2 ⟨by linarith, by linarith⟩
      refine ⟨⌊(j₂ : ℝ) * c / a i⌋ - ⌊(j₁ : ℝ) * c / a i⌋, ?_⟩
      have hai := ha i
      have e : ((j₂ : ℝ) - j₁) * c -
          ((⌊(j₂ : ℝ) * c / a i⌋ - ⌊(j₁ : ℝ) * c / a i⌋ : ℤ) : ℝ) * a i
          = a i / M * ((M : ℝ) * Int.fract ((j₂ : ℝ) * c / a i) -
              (M : ℝ) * Int.fract ((j₁ : ℝ) * c / a i)) := by
        rw [← Int.self_sub_floor, ← Int.self_sub_floor]
        push_cast
        field_simp
        ring
      rw [e, abs_mul, abs_of_pos (by positivity)]
      calc a i / M * |(M : ℝ) * Int.fract ((j₂ : ℝ) * c / a i) -
            (M : ℝ) * Int.fract ((j₁ : ℝ) * c / a i)| < a i / M * 1 :=
            mul_lt_mul_of_pos_left huv (by positivity)
        _ = a i / M := mul_one _
  have hcard : (Finset.univ : Finset (Fin n → Fin M)).card < (Finset.range (M ^ n + 1)).card := by
    simp [Finset.card_univ, Fintype.card_fin]
  obtain ⟨j₁, -, j₂, -, hne, heq⟩ :=
    Finset.exists_ne_map_eq_of_card_lt_of_maps_to hcard (f := box)
      (fun _ _ => Finset.mem_coe.2 (Finset.mem_univ _))
  rcases Nat.lt_or_gt_of_ne hne with h | h
  · exact key _ _ h heq
  · exact key _ _ h heq.symm

/-- For any finitely many bases `pᵢ ≥ 2` there are arbitrarily large `P` and exponents `kᵢ`
with `P ≤ pᵢ^kᵢ ≤ (1 + η) P` for every `i`. No independence hypothesis is needed. -/
lemma exists_simultaneous_aligned {n : ℕ} (p : Fin n → ℕ) (hp : ∀ i, 2 ≤ p i) {η : ℝ}
    (hη : 0 < η) (L : ℝ) :
    ∃ P : ℕ, L ≤ P ∧ 0 < P ∧ ∃ k : Fin n → ℕ,
      ∀ i, P ≤ p i ^ k i ∧ ((p i ^ k i : ℕ) : ℝ) ≤ (1 + η) * P := by
  set a : Fin n → ℝ := fun i => Real.log (p i)
  have hp0 : ∀ i, (0 : ℝ) < p i := fun i => by
    have := hp i; exact_mod_cast (by omega : 0 < p i)
  have ha : ∀ i, 0 < a i := fun i => Real.log_pos (by
    have := hp i; exact_mod_cast (by omega : 1 < p i))
  set A : ℝ := ∑ i, a i
  have hA : ∀ i, a i ≤ A := fun i =>
    Finset.single_le_sum (fun j _ => (ha j).le) (Finset.mem_univ i)
  have hA0 : 0 ≤ A := Finset.sum_nonneg fun j _ => (ha j).le
  set ε := Real.log (1 + η)
  have hε : 0 < ε := Real.log_pos (by linarith)
  set M : ℕ := ⌈2 * A / ε⌉₊ + 1
  have hM : 0 < M := by omega
  have hMr : (0 : ℝ) < M := by exact_mod_cast hM
  have hM1 : (1 : ℝ) ≤ M := by exact_mod_cast hM
  have hAM : 2 * A / M ≤ ε := by
    rw [div_le_iff₀ hMr]
    have h1 := Nat.le_ceil (2 * A / ε)
    have h2 : 2 * A / ε < M := by push_cast [M]; linarith
    rw [div_lt_iff₀ hε] at h2
    linarith
  obtain ⟨D, hD, hk⟩ := exists_common_near_multiple a ha (c := |L| + A + 1) (by positivity) hM
  set T := D - A / M
  have hAM' : A / M ≤ A := div_le_self hA0 hM1
  have hT : |L| + 1 ≤ T := by simp only [T]; linarith
  have hk' : ∀ i, ∃ k : ℕ, T ≤ k * a i ∧ k * a i ≤ T + ε := by
    intro i
    obtain ⟨k, hk⟩ := hk i
    have hb := abs_lt.1 hk
    have haiM : a i / M ≤ A / M := div_le_div_of_nonneg_right (hA i) hMr.le
    have hai := ha i
    have hpos : 0 < (k : ℝ) * a i := by linarith [abs_nonneg L]
    have hk0 : 0 ≤ k := by
      by_contra hcon
      push Not at hcon
      have : (k : ℝ) < 0 := by exact_mod_cast hcon
      nlinarith
    have hcast : ((k.toNat : ℕ) : ℝ) = (k : ℝ) := by exact_mod_cast Int.toNat_of_nonneg hk0
    have h2A : 2 * A / M = 2 * (A / M) := by ring
    refine ⟨k.toNat, ?_, ?_⟩
    · rw [hcast]; simp only [T]; linarith
    · rw [hcast]; simp only [T]; linarith
  choose k hk1 hk2 using hk'
  have hpow : ∀ i, ((p i ^ k i : ℕ) : ℝ) = Real.exp ((k i : ℝ) * a i) := fun i => by
    rw [show (k i : ℝ) * a i = Real.log ((p i : ℝ) ^ k i) from (Real.log_pow _ _).symm,
      Real.exp_log (pow_pos (hp0 i) _)]
    push_cast; rfl
  refine ⟨⌈Real.exp T⌉₊, ?_, Nat.ceil_pos.2 (Real.exp_pos T), k, fun i => ⟨?_, ?_⟩⟩
  · have h1 := Real.add_one_le_exp T
    have h2 := Nat.le_ceil (Real.exp T)
    linarith [le_abs_self L]
  · apply Nat.ceil_le.2
    rw [hpow i]
    exact Real.exp_le_exp.2 (hk1 i)
  · rw [hpow i]
    calc Real.exp ((k i : ℝ) * a i) ≤ Real.exp (T + ε) := Real.exp_le_exp.2 (hk2 i)
      _ = (1 + η) * Real.exp T := by rw [Real.exp_add, Real.exp_log (by linarith)]; ring
      _ ≤ (1 + η) * ⌈Real.exp T⌉₊ := mul_le_mul_of_nonneg_left (Nat.le_ceil _) (by linarith)

/-! ## The density argument for finitely many summands -/

section Multi

variable {n : ℕ} {p : Fin n → ℕ} {D : Fin n → Finset ℕ} {d : Fin n → ℕ}

lemma density_step_sum (hp : ∀ i, 2 ≤ p i) (hd : ∀ i, ∀ x ∈ D i, x ≤ d i)
    (hθ : ∑ i, (d i : ℝ) / ((p i : ℝ) - 1) < 1) {N : ℕ} (hN : 0 < N) :
    ∃ N' ≥ 2 * N, (cnt (∑ i, digitSet (p i) (D i)) N' : ℝ) / N' ≤
      (cnt (∑ i, digitSet (p i) (D i)) N : ℝ) / N *
        ((1 + ∑ i, (d i : ℝ) / ((p i : ℝ) - 1)) / 2) := by
  set α : Fin n → ℝ := fun i => (d i : ℝ) / ((p i : ℝ) - 1) with hαdef
  set θ := ∑ i, α i
  have hα : ∀ i, 0 ≤ α i := fun i => div_nonneg (Nat.cast_nonneg _) (by
    have : (2 : ℝ) ≤ p i := by exact_mod_cast hp i
    linarith)
  have hθ0 : 0 ≤ θ := Finset.sum_nonneg fun i _ => hα i
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  set η : ℝ := (1 - θ) / (2 * (N + 2))
  have hη : 0 < η := div_pos (by linarith) (by positivity)
  have hηN : η * ((N : ℝ) + 2) = (1 - θ) / 2 := by simp only [η]; field_simp
  obtain ⟨P, hLP, hP0, k, hk⟩ := exists_simultaneous_aligned p hp hη (max 2 (1 / η))
  have hP2 : (2 : ℝ) ≤ P := (le_max_left _ _).trans hLP
  have hηP : 1 ≤ η * P := by
    have := (le_max_right _ _).trans hLP
    rw [div_le_iff₀ hη] at this; linarith
  set S := ∑ i, digitSet (p i) (D i)
  have hcov : Covers S P (∑ i, α i * ((1 + η) * P)) (η * P) := by
    apply covers_sum
    intro i _
    have hk2 := (hk i).2
    push_cast at hk2
    apply (covers_digitSet (hp i) (hd i) (k i) P (hk i).1).mono
    · exact mul_le_mul_of_nonneg_left hk2 (hα i)
    · linarith
  have hc := cnt_le_of_covers (Finset.sum_nonneg fun i _ =>
    mul_nonneg (hα i) (by positivity)) (by positivity) hcov N
  rw [← Finset.sum_mul] at hc
  have hPr : (0 : ℝ) < P := by linarith
  refine ⟨N * P, ?_, ?_⟩
  · have : 2 ≤ P := by exact_mod_cast hP2
    nlinarith
  · push_cast
    rw [div_le_iff₀ (by positivity)]
    have e1 : θ * η * P ≤ η * P := by
      have : θ ≤ 1 := by linarith
      nlinarith
    have e2 : (P : ℝ) * (η * ((N : ℝ) + 2)) = P * ((1 - θ) / 2) := by rw [hηN]
    have hb : θ * ((1 + η) * P) + η * P * N + 1 ≤ P * ((1 + θ) / 2) := by nlinarith
    calc (cnt S (N * P) : ℝ) ≤ cnt S N * (θ * ((1 + η) * P) + η * P * N + 1) := hc
      _ ≤ cnt S N * (P * ((1 + θ) / 2)) := mul_le_mul_of_nonneg_left hb (Nat.cast_nonneg _)
      _ = cnt S N / N * ((1 + θ) / 2) * (N * P) := by field_simp

lemma density_iter_sum (hp : ∀ i, 2 ≤ p i) (hd : ∀ i, ∀ x ∈ D i, x ≤ d i)
    (hθ : ∑ i, (d i : ℝ) / ((p i : ℝ) - 1) < 1) (m : ℕ) :
    ∃ N ≥ 2 ^ m, (cnt (∑ i, digitSet (p i) (D i)) N : ℝ) / N ≤
      ((1 + ∑ i, (d i : ℝ) / ((p i : ℝ) - 1)) / 2) ^ m := by
  have hθ'0 : 0 ≤ (1 + ∑ i, (d i : ℝ) / ((p i : ℝ) - 1)) / 2 := by
    have : 0 ≤ ∑ i, (d i : ℝ) / ((p i : ℝ) - 1) := Finset.sum_nonneg fun i _ =>
      div_nonneg (Nat.cast_nonneg _) (by
        have : (2 : ℝ) ≤ p i := by exact_mod_cast hp i
        linarith)
    linarith
  induction m with
  | zero =>
    refine ⟨1, le_rfl, ?_⟩
    have := cnt_le (∑ i, digitSet (p i) (D i)) 1
    simp only [pow_zero, Nat.cast_one, div_one]
    exact_mod_cast this
  | succ m ih =>
    obtain ⟨N, hN, hNb⟩ := ih
    have hN0 : 0 < N := lt_of_lt_of_le (pow_pos (by norm_num) m) hN
    obtain ⟨N', hN', hN'b⟩ := density_step_sum hp hd hθ hN0
    refine ⟨N', ?_, ?_⟩
    · rw [pow_succ]; omega
    · rw [pow_succ]
      exact hN'b.trans (mul_le_mul_of_nonneg_right hNb hθ'0)

/-- **Main theorem.** Finitely many bases `pᵢ ≥ 2` and digit sets `Dᵢ` with largest digits
at most `dᵢ`, such that `∑ dᵢ / (pᵢ - 1) < 1`: the set of all sums `∑ aᵢ`, `aᵢ` having all
base-`pᵢ` digits in `Dᵢ`, has lower density `0`. -/
theorem lowerDensity_sum_digitSet_eq_zero (hp : ∀ i, 2 ≤ p i) (hd : ∀ i, ∀ x ∈ D i, x ≤ d i)
    (hθ : ∑ i, (d i : ℝ) / ((p i : ℝ) - 1) < 1) :
    lowerDensity (∑ i, digitSet (p i) (D i)) = 0 := by
  apply lowerDensity_eq_zero_of_frequently
  intro ε hε
  have hθ'0 : 0 ≤ (1 + ∑ i, (d i : ℝ) / ((p i : ℝ) - 1)) / 2 := by
    have : 0 ≤ ∑ i, (d i : ℝ) / ((p i : ℝ) - 1) := Finset.sum_nonneg fun i _ =>
      div_nonneg (Nat.cast_nonneg _) (by
        have : (2 : ℝ) ≤ p i := by exact_mod_cast hp i
        linarith)
    linarith
  have hθ'1 : (1 + ∑ i, (d i : ℝ) / ((p i : ℝ) - 1)) / 2 < 1 := by linarith
  obtain ⟨m0, hm0⟩ := exists_pow_lt_of_lt_one hε hθ'1
  rw [Filter.frequently_atTop]
  intro N0
  obtain ⟨N, hN, hNb⟩ := density_iter_sum hp hd hθ (max m0 N0)
  refine ⟨N, ?_, ?_⟩
  · exact (Nat.lt_two_pow_self.le.trans
      (Nat.pow_le_pow_right (by norm_num) (le_max_right _ _))).trans hN
  · exact hNb.trans ((pow_le_pow_of_le_one hθ'0 hθ'1.le (le_max_left _ _)).trans hm0.le)

end Multi

/-- Four summands, each with digits `{0, 1}`, in bases `4, 5, 6, 7`. Their Hausdorff
dimensions `log 2 / log p` sum to about `1.67`, so a dimension count predicts nothing, but
`θ = 1/3 + 1/4 + 1/5 + 1/6 = 19/20 < 1`, so the sum set has lower density `0`. -/
theorem base4567_lowerDensity :
    lowerDensity (digitSet 4 {0, 1} + digitSet 5 {0, 1} + digitSet 6 {0, 1} +
      digitSet 7 {0, 1}) = 0 := by
  have h := lowerDensity_sum_digitSet_eq_zero (n := 4) (p := ![4, 5, 6, 7])
    (D := fun _ => {0, 1}) (d := fun _ => 1)
    (by intro i; fin_cases i <;> simp)
    (by intro i x hx; simp at hx; omega)
    (by simp [Fin.sum_univ_four]; norm_num)
  simpa [Fin.sum_univ_four] using h

/-- Three summands with digits `{0, 1}` in bases `4, 5, 6` (`θ = 47/60`). -/
theorem base456_lowerDensity :
    lowerDensity (digitSet 4 {0, 1} + digitSet 5 {0, 1} + digitSet 6 {0, 1}) = 0 := by
  have h := lowerDensity_sum_digitSet_eq_zero (n := 3) (p := ![4, 5, 6])
    (D := fun _ => {0, 1}) (d := fun _ => 1)
    (by intro i; fin_cases i <;> simp)
    (by intro i x hx; simp at hx; omega)
    (by simp [Fin.sum_univ_three]; norm_num)
  simpa [Fin.sum_univ_three] using h

end GAOStudy.DigitSums
