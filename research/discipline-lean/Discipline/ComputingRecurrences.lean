import Mathlib

/-! # Dynamic arrays and the master theorem (80) -/

namespace Discipline.Recurrences

open Filter Asymptotics Topology

/-! ### Dynamic arrays -/

/-- A dynamic array: the stored elements and the number of cells that are allocated. -/
structure DynArray (α : Type*) where
  /-- contents -/
  items : List α
  /-- allocated cells -/
  capacity : ℕ

namespace DynArray

variable {α : Type*}

/-- The array without cells. -/
def empty : DynArray α := ⟨[], 0⟩

/-- Append `x`, and count the writes to cells. If there is a free cell, `x` is written to it. Otherwise
an array of twice the capacity (at least one cell) is allocated, all elements are copied, and `x` is
written. -/
def push (A : DynArray α) (x : α) : DynArray α × ℕ :=
  if A.items.length < A.capacity then (⟨A.items ++ [x], A.capacity⟩, 1)
  else (⟨A.items ++ [x], max 1 (2 * A.capacity)⟩, A.items.length + 1)

/-- Append the elements of a list one after the other, and add up the costs. -/
def pushAll : DynArray α → List α → DynArray α × ℕ
  | A, [] => (A, 0)
  | A, x :: xs => ((pushAll (A.push x).1 xs).1, (A.push x).2 + (pushAll (A.push x).1 xs).2)

/-- The elements fit, and at least half of the cells are in use. -/
def Good (A : DynArray α) : Prop := A.items.length ≤ A.capacity ∧ A.capacity ≤ 2 * A.items.length

/-- The potential used to pay for copying: twice the number of elements minus the capacity. -/
def potential (A : DynArray α) : ℤ := 2 * A.items.length - A.capacity

theorem Good.push {A : DynArray α} (h : A.Good) (x : α) : (A.push x).1.Good := by
  obtain ⟨h1, h2⟩ := h
  unfold DynArray.push
  split_ifs with h3 <;> simp only [Good, List.length_append, List.length_singleton] <;> omega

/-- Entry 80: the amortised cost of one insertion, that is, its cost plus the change of the potential, is
at most `3`. -/
theorem amortised_push {A : DynArray α} (h : A.Good) (x : α) :
    ((A.push x).2 : ℤ) + (A.push x).1.potential - A.potential ≤ 3 := by
  obtain ⟨h1, h2⟩ := h
  unfold DynArray.push potential
  split_ifs with h3 <;> simp <;> omega

theorem pushAll_spec (xs : List α) : ∀ A : DynArray α, A.Good →
    (A.pushAll xs).1.Good ∧ (A.pushAll xs).1.items = A.items ++ xs ∧
      ((A.pushAll xs).2 : ℤ) + (A.pushAll xs).1.potential ≤ 3 * xs.length + A.potential := by
  induction xs with
  | nil => intro A h; simpa [pushAll] using h
  | cons x xs ih =>
    intro A h
    obtain ⟨h1, h2, h3⟩ := ih _ (h.push x)
    have h4 := amortised_push h x
    have h5 : (A.push x).1.items = A.items ++ [x] := by unfold DynArray.push; split_ifs <;> rfl
    refine ⟨h1, by rw [pushAll]; simp [h2, h5], ?_⟩
    rw [pushAll]
    push_cast [List.length_cons]
    linarith

/-- Entry 80, **dynamic array insertion costs `O(1)` amortised**: appending `n` elements to an empty array
stores these elements and takes at most `3 n` writes in total, copying included. -/
theorem total_cost_le (xs : List α) : ((empty : DynArray α).pushAll xs).1.items = xs ∧
    ((empty : DynArray α).pushAll xs).2 ≤ 3 * xs.length := by
  obtain ⟨h1, h2, h3⟩ := pushAll_spec xs (empty : DynArray α) (by simp [Good, empty])
  refine ⟨by simpa [empty] using h2, ?_⟩
  have h4 : 0 ≤ ((empty : DynArray α).pushAll xs).1.potential := by
    have := h1.2; unfold potential; omega
  have h5 : (empty : DynArray α).potential = 0 := by simp [potential, empty]
  omega

end DynArray

/-! ### The master theorem -/

/-- A divide-and-conquer recurrence `T n = ∑ i, a i * T (r i n) + f n` for `n ≥ n₀`, where each size
`r i n` is `n / b` rounded down or up, for a real number `b > 1`. With one term this is
`T n = a T (n / b) + f n`; with two terms it covers `T n = a₁ T ⌊n / b⌋ + a₂ T ⌈n / b⌉ + f n`. The
coefficients are positive real numbers with sum `∑ i, a i ≥ 1`, the recurrence leads to smaller arguments,
the initial values are positive, and `f` is not negative. -/
structure Recurrence {ι : Type*} [Fintype ι] (a : ι → ℝ) (b : ℝ) (r : ι → ℕ → ℕ) (f T : ℕ → ℝ)
    (n₀ : ℕ) : Prop where
  a_pos : ∀ i, 0 < a i
  one_le_a : 1 ≤ ∑ i, a i
  one_lt_b : 1 < b
  size : ∀ i n, r i n = ⌊(n : ℝ) / b⌋₊ ∨ r i n = ⌈(n : ℝ) / b⌉₊
  size_lt : ∀ i n, n₀ ≤ n → r i n < n
  init_pos : ∀ n < n₀, 0 < T n
  f_nonneg : ∀ n, n₀ ≤ n → 0 ≤ f n
  eq : ∀ n, n₀ ≤ n → T n = ∑ i, a i * T (r i n) + f n

/-- The usual form `T n = a T (n / b) + f n` is the case of one term. -/
theorem Recurrence.of_single {a b : ℝ} {r : ℕ → ℕ} {f T : ℕ → ℝ} {n₀ : ℕ} (ha : 1 ≤ a) (hb : 1 < b)
    (hr : ∀ n, r n = ⌊(n : ℝ) / b⌋₊ ∨ r n = ⌈(n : ℝ) / b⌉₊) (hlt : ∀ n, n₀ ≤ n → r n < n)
    (hT : ∀ n < n₀, 0 < T n) (hf : ∀ n, n₀ ≤ n → 0 ≤ f n)
    (h : ∀ n, n₀ ≤ n → T n = a * T (r n) + f n) :
    Recurrence (fun _ : Unit => a) b (fun _ => r) f T n₀ where
  a_pos _ := zero_lt_one.trans_le ha
  one_le_a := by simpa using ha
  one_lt_b := hb
  size _ := hr
  size_lt _ := hlt
  init_pos := hT
  f_nonneg := hf
  eq n hn := by simpa using h n hn

variable {ι : Type*} [Fintype ι]

open Classical in
/-- The solution of the recurrence with the term `g`, which agrees with `T` below `N`. -/
noncomputable def sol (a : ι → ℝ) (r : ι → ℕ → ℕ) (g T : ℕ → ℝ) (N n : ℕ) : ℝ :=
  if n < N then T n else if _h : ∀ i, r i n < n then ∑ i, a i * sol a r g T N (r i n) + g n else 0
  termination_by n
  decreasing_by exact _h i

variable {a : ι → ℝ} {b : ℝ} {r : ι → ℕ → ℕ} {f T : ℕ → ℝ} {n₀ : ℕ}

theorem sol_of_lt {g : ℕ → ℝ} {N n : ℕ} (h : n < N) : sol a r g T N n = T n := by
  rw [sol, if_pos h]

theorem sol_of_le {g : ℕ → ℝ} {N n : ℕ} (h : N ≤ n) (hr : ∀ i, r i n < n) :
    sol a r g T N n = ∑ i, a i * sol a r g T N (r i n) + g n := by
  rw [sol, if_neg (not_lt.2 h), dif_pos hr]

/-- The critical exponent `log_b a`; below, `a` is the sum of all coefficients. -/
noncomputable def crit (a b : ℝ) : ℝ := Real.logb b a

namespace Recurrence

variable (R : Recurrence a b r f T n₀)
include R

theorem nonempty : Nonempty ι := by
  by_contra h
  have h1 := R.one_le_a
  rw [not_nonempty_iff] at h
  rw [Fintype.sum_empty] at h1
  norm_num at h1

theorem n₀_pos : 0 < n₀ := by
  by_contra h
  obtain ⟨i⟩ := R.nonempty
  exact absurd (R.size_lt i 0 (by omega)) (Nat.not_lt_zero _)

theorem crit_nonneg : 0 ≤ crit (∑ i, a i) b := Real.logb_nonneg R.one_lt_b R.one_le_a

theorem pos (n : ℕ) : 0 < T n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases lt_or_ge n n₀ with h | h
    · exact R.init_pos n h
    · rw [R.eq n h]
      have := Finset.sum_nonneg fun i (_ : i ∈ Finset.univ) =>
        (mul_pos (R.a_pos i) (ih _ (R.size_lt i n h))).le
      obtain ⟨i⟩ := R.nonempty
      have := Finset.sum_pos (fun i (_ : i ∈ Finset.univ) =>
        mul_pos (R.a_pos i) (ih _ (R.size_lt i n h))) ⟨i, Finset.mem_univ i⟩
      linarith [R.f_nonneg n h]

theorem sol_le {g : ℕ → ℝ} {N : ℕ} (hN : n₀ ≤ N) (h : ∀ n, N ≤ n → g n ≤ f n) (n : ℕ) :
    sol a r g T N n ≤ T n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases lt_or_ge n N with hn | hn
    · rw [sol_of_lt hn]
    · have hr := fun i => R.size_lt i n (hN.trans hn)
      rw [sol_of_le hn hr, R.eq n (hN.trans hn)]
      have := Finset.sum_le_sum fun i (_ : i ∈ Finset.univ) =>
        mul_le_mul_of_nonneg_left (ih _ (hr i)) (R.a_pos i).le
      linarith [h n hn]

theorem le_sol {g : ℕ → ℝ} {N : ℕ} (hN : n₀ ≤ N) (h : ∀ n, N ≤ n → f n ≤ g n) (n : ℕ) :
    T n ≤ sol a r g T N n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases lt_or_ge n N with hn | hn
    · rw [sol_of_lt hn]
    · have hr := fun i => R.size_lt i n (hN.trans hn)
      rw [sol_of_le hn hr, R.eq n (hN.trans hn)]
      have := Finset.sum_le_sum fun i (_ : i ∈ Finset.univ) =>
        mul_le_mul_of_nonneg_left (ih _ (hr i)) (R.a_pos i).le
      linarith [h n hn]

theorem size_isLittleO (i : ι) :
    (fun n => (r i n : ℝ) - 1 / b * n) =o[atTop] fun n : ℕ => (n : ℝ) / Real.log n ^ 2 := by
  have h1 : ∀ n, ‖(r i n : ℝ) - 1 / b * n‖ ≤ 1 * ‖(1 : ℝ)‖ := by
    intro n
    have h0 : 0 ≤ (n : ℝ) / b := div_nonneg n.cast_nonneg (by linarith [R.one_lt_b])
    have e : 1 / b * (n : ℝ) = n / b := by ring
    rw [e, Real.norm_eq_abs, norm_one, one_mul, abs_le]
    rcases R.size i n with h | h <;> rw [h]
    · constructor <;> linarith [Nat.floor_le h0, Nat.lt_floor_add_one ((n : ℝ) / b)]
    · constructor <;> linarith [Nat.le_ceil ((n : ℝ) / b), Nat.ceil_lt_add_one h0]
  refine (IsBigO.of_bound 1 (Eventually.of_forall h1)).trans_isLittleO ?_
  rw [isLittleO_iff]
  intro c hc
  have h2 : ∀ᶠ x : ℝ in atTop, ‖Real.log x ^ 2‖ ≤ c * ‖x‖ :=
    (isLittleO_iff.1 (Real.isLittleO_pow_log_id_atTop (n := 2))) hc
  have h3 := tendsto_natCast_atTop_atTop (R := ℝ) |>.eventually h2
  filter_upwards [h3, eventually_ge_atTop 2] with n hn hn2
  have hn2' : (2 : ℝ) ≤ n := by exact_mod_cast hn2
  have hlog : 0 < Real.log n ^ 2 := pow_pos (Real.log_pos (by linarith)) 2
  rw [Real.norm_of_nonneg hlog.le, Real.norm_of_nonneg (by linarith)] at hn
  rw [norm_one, Real.norm_of_nonneg (by positivity), ← mul_div_assoc, le_div_iff₀ hlog, one_mul]
  exact hn

/-- The modified recurrences satisfy the conditions of the Akra-Bazzi theorem in Mathlib. -/
theorem akraBazzi {g : ℝ → ℝ} (hg : ∀ x ≥ 0, 0 ≤ g x) (hg' : AkraBazziRecurrence.GrowsPolynomially g)
    {N : ℕ} (hN : n₀ ≤ N) :
    (sol a r (fun n => g n) T N) =Θ[atTop] fun n : ℕ =>
      (n : ℝ) ^ crit (∑ i, a i) b * (1 + ∑ u ∈ Finset.range n, g u / (u : ℝ) ^ (crit (∑ i, a i) b + 1)) := by
  have hb0 : 0 < b := zero_lt_one.trans R.one_lt_b
  have ha0 : 0 < ∑ i, a i := zero_lt_one.trans_le R.one_le_a
  haveI := R.nonempty
  have A : AkraBazziRecurrence (sol a r (fun n => g n) T N) g a (fun _ => 1 / b) r :=
    { n₀ := N
      n₀_gt_zero := R.n₀_pos.trans_le hN
      a_pos := R.a_pos
      b_pos := fun _ => by positivity
      b_lt_one := fun _ => by rw [div_lt_one hb0]; exact R.one_lt_b
      g_nonneg := hg
      g_grows_poly := hg'
      h_rec := fun n hn => sol_of_le hn fun i => R.size_lt i n (hN.trans hn)
      T_gt_zero' := fun n hn => by rw [sol_of_lt hn]; exact R.pos n
      r_lt_n := fun i n hn => R.size_lt i n (hN.trans hn)
      dist_r_b := R.size_isLittleO }
  have hp : AkraBazziRecurrence.p a (fun _ => 1 / b) = crit (∑ i, a i) b := by
    have h1 := A.sumCoeffsExp_p_eq_one
    set q := AkraBazziRecurrence.p a (fun _ => 1 / b)
    rw [← Finset.sum_mul] at h1
    rw [one_div, Real.inv_rpow hb0.le] at h1
    have h2 : b ^ q = ∑ i, a i := by
      have : b ^ q ≠ 0 := (Real.rpow_pos_of_pos hb0 q).ne'
      field_simp at h1
      exact h1.symm
    rw [crit, ← h2, Real.logb_rpow hb0 R.one_lt_b.ne']
  have h := A.isTheta_asympBound
  have e : AkraBazziRecurrence.asympBound g a (fun _ => 1 / b) = fun n : ℕ =>
      (n : ℝ) ^ crit (∑ i, a i) b * (1 + ∑ u ∈ Finset.range n, g u / (u : ℝ) ^ (crit (∑ i, a i) b + 1)) := by
    funext n
    rw [AkraBazziRecurrence.asympBound_def', hp]
  rwa [e] at h

/-- `T` grows at least like `n ^ log_b a`. -/
theorem crit_isBigO : (fun n : ℕ => (n : ℝ) ^ crit (∑ i, a i) b) =O[atTop] T := by
  have h := R.akraBazzi (g := fun _ => 0) (fun _ _ => le_rfl)
    AkraBazziRecurrence.growsPolynomially_const le_rfl
  simp only [zero_div, Finset.sum_const_zero, add_zero, mul_one] at h
  refine h.2.trans (IsBigO.of_bound 1 (Eventually.of_forall fun n => ?_))
  have h1 := R.sol_le le_rfl (g := fun _ => 0) (fun n hn => R.f_nonneg n hn) n
  have h0 : 0 ≤ sol a r (fun _ => 0) T n₀ n := by
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      rcases lt_or_ge n n₀ with hn | hn
      · rw [sol_of_lt hn]; exact (R.pos n).le
      · have hr := fun i => R.size_lt i n hn
        rw [sol_of_le hn hr, add_zero]
        exact Finset.sum_nonneg fun i _ => mul_nonneg (R.a_pos i).le (ih _ (hr i)
          (R.sol_le le_rfl (fun n hn => R.f_nonneg n hn) _))
  rw [one_mul, Real.norm_of_nonneg h0, Real.norm_of_nonneg (R.pos n).le]
  exact h1

/-- Upper bounds for `f` give upper bounds for `T`. -/
theorem isBigO_of_le {q : ℝ} (hf : f =O[atTop] fun n : ℕ => (n : ℝ) ^ q) :
    ∃ C : ℝ, 0 ≤ C ∧ T =O[atTop] fun n : ℕ =>
      (n : ℝ) ^ crit (∑ i, a i) b * (1 + ∑ u ∈ Finset.range n, C * (u : ℝ) ^ q / (u : ℝ) ^ (crit (∑ i, a i) b + 1)) := by
  obtain ⟨C, hC, hCf⟩ := hf.exists_pos
  obtain ⟨N, hN⟩ := eventually_atTop.1 hCf.bound
  have h := R.akraBazzi (g := fun x => C * x ^ q) (fun x hx => mul_nonneg hC.le (Real.rpow_nonneg hx q))
    (AkraBazziRecurrence.growsPolynomially_rpow q).const_mul (le_max_left n₀ N)
  refine ⟨C, hC.le, IsBigO.trans (IsBigO.of_bound 1 (Eventually.of_forall fun n => ?_)) h.1⟩
  have h1 := R.le_sol (le_max_left n₀ N) (g := fun n => C * (n : ℝ) ^ q) (fun n hn => by
    have := hN n ((le_max_right _ _).trans hn)
    rw [Real.norm_of_nonneg (Real.rpow_nonneg n.cast_nonneg q)] at this
    exact (Real.le_norm_self _).trans this) n
  rw [one_mul, Real.norm_of_nonneg (R.pos n).le, Real.norm_of_nonneg ((R.pos n).le.trans h1)]
  exact h1

/-- Entry 80, **master theorem, case 1**: if `f n = O(n ^ (log_b a - ε))` for some `ε > 0`, then
`T n = Θ(n ^ log_b a)`. -/
theorem master_case1 {ε : ℝ} (hε : 0 < ε) (hf : f =O[atTop] fun n : ℕ => (n : ℝ) ^ (crit (∑ i, a i) b - ε)) :
    T =Θ[atTop] fun n : ℕ => (n : ℝ) ^ crit (∑ i, a i) b := by
  refine ⟨?_, R.crit_isBigO⟩
  obtain ⟨C, hC, h⟩ := R.isBigO_of_le hf
  refine h.trans ?_
  have hs : Summable fun u : ℕ => C * (u : ℝ) ^ (-1 - ε) :=
    (Real.summable_nat_rpow.2 (by linarith)).mul_left C
  have hterm : ∀ u : ℕ, C * (u : ℝ) ^ (crit (∑ i, a i) b - ε) / (u : ℝ) ^ (crit (∑ i, a i) b + 1) =
      C * (u : ℝ) ^ (-1 - ε) := by
    intro u
    rcases Nat.eq_zero_or_pos u with rfl | hu
    · have h1 : crit (∑ i, a i) b + 1 ≠ 0 := by linarith [R.crit_nonneg]
      simp [Real.zero_rpow h1, Real.zero_rpow (by linarith : (-1 - ε) ≠ 0)]
    · rw [mul_div_assoc, ← Real.rpow_sub (by exact_mod_cast hu)]
      congr 2; ring
  refine IsBigO.of_bound (1 + ∑' u : ℕ, C * (u : ℝ) ^ (-1 - ε)) (Eventually.of_forall fun n => ?_)
  simp only [hterm]
  have h0 : ∀ u : ℕ, 0 ≤ C * (u : ℝ) ^ (-1 - ε) := fun u => by positivity
  have h1 := hs.sum_le_tsum (Finset.range n) fun u _ => h0 u
  have h2 : 0 ≤ ∑ u ∈ Finset.range n, C * (u : ℝ) ^ (-1 - ε) := Finset.sum_nonneg fun u _ => h0 u
  have h3 : 0 ≤ (n : ℝ) ^ crit (∑ i, a i) b := by positivity
  rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg h3, mul_comm]
  gcongr

omit R in
theorem sum_inv_eq (C q : ℝ) (hq : q + 1 ≠ 0) (n : ℕ) :
    ∑ u ∈ Finset.range (n + 1), C * (u : ℝ) ^ q / (u : ℝ) ^ (q + 1) = C * harmonic n := by
  induction n with
  | zero => simp [Real.zero_rpow hq]
  | succ n ih =>
    have h : (0 : ℝ) < (n + 1 : ℕ) := by positivity
    rw [Finset.sum_range_succ, ih, harmonic_succ, mul_div_assoc, ← Real.rpow_sub h]
    have : q - (q + 1) = -1 := by ring
    rw [this, Real.rpow_neg_one]
    push_cast
    ring

/-- Entry 80, **master theorem, case 2**: if `f n = Θ(n ^ log_b a)`, then
`T n = Θ(n ^ log_b a * log n)`. -/
theorem master_case2 (hf : f =Θ[atTop] fun n : ℕ => (n : ℝ) ^ crit (∑ i, a i) b) :
    T =Θ[atTop] fun n : ℕ => (n : ℝ) ^ crit (∑ i, a i) b * Real.log n := by
  have hq : crit (∑ i, a i) b + 1 ≠ 0 := by linarith [R.crit_nonneg]
  have hlog : ∀ᶠ n : ℕ in atTop, 1 ≤ Real.log n :=
    (Real.tendsto_log_atTop.comp (tendsto_natCast_atTop_atTop (R := ℝ))).eventually_ge_atTop 1
  constructor
  · obtain ⟨C, hC, h⟩ := R.isBigO_of_le hf.1
    refine h.trans (IsBigO.of_bound (1 + 2 * C) ?_)
    filter_upwards [hlog, eventually_ge_atTop 1] with n hl hn
    obtain ⟨n, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
    rw [sum_inv_eq C _ hq]
    have h1 : (harmonic n : ℝ) ≤ 1 + Real.log (n + 1 : ℕ) := by
      have h2 := harmonic_le_one_add_log n
      have h3 : (harmonic n : ℝ) ≤ harmonic (n + 1) := by
        rw [harmonic_succ]; push_cast; linarith [show (0 : ℝ) ≤ ((n : ℝ) + 1)⁻¹ by positivity]
      exact h3.trans (harmonic_le_one_add_log (n + 1))
    have h0 : (0 : ℝ) ≤ harmonic n := by
      have : (0 : ℚ) ≤ harmonic n := Finset.sum_nonneg fun i _ => by positivity
      exact_mod_cast this
    have h3 : 0 ≤ ((n + 1 : ℕ) : ℝ) ^ crit (∑ i, a i) b := by positivity
    rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg (by positivity), mul_left_comm]
    refine mul_le_mul_of_nonneg_left ?_ h3
    nlinarith
  · obtain ⟨K, hK, hKf⟩ := hf.2.exists_pos
    obtain ⟨N, hN⟩ := eventually_atTop.1 hKf.bound
    have hlow : ∀ n, max n₀ N ≤ n → K⁻¹ * (n : ℝ) ^ crit (∑ i, a i) b ≤ f n := fun n hn => by
      have := hN n ((le_max_right _ _).trans hn)
      rw [Real.norm_of_nonneg (by positivity),
        Real.norm_of_nonneg (R.f_nonneg n ((le_max_left _ _).trans hn))] at this
      rwa [inv_mul_le_iff₀ hK]
    have h := R.akraBazzi (g := fun x => K⁻¹ * x ^ crit (∑ i, a i) b)
      (fun x hx => mul_nonneg (by positivity) (Real.rpow_nonneg hx _))
      (AkraBazziRecurrence.growsPolynomially_rpow _).const_mul (le_max_left n₀ N)
    have h1 : (fun n : ℕ => (n : ℝ) ^ crit (∑ i, a i) b * Real.log n) =O[atTop] fun n : ℕ =>
        (n : ℝ) ^ crit (∑ i, a i) b * (1 + ∑ u ∈ Finset.range n,
          K⁻¹ * (u : ℝ) ^ crit (∑ i, a i) b / (u : ℝ) ^ (crit (∑ i, a i) b + 1)) := by
      refine IsBigO.of_bound K ?_
      filter_upwards [hlog, eventually_ge_atTop 1] with n hl hn
      obtain ⟨n, rfl⟩ : ∃ k, n = k + 1 := ⟨n - 1, by omega⟩
      rw [sum_inv_eq _ _ hq]
      have h2 : Real.log (n + 1 : ℕ) ≤ harmonic n := by exact_mod_cast log_add_one_le_harmonic n
      have h3 : 0 ≤ ((n + 1 : ℕ) : ℝ) ^ crit (∑ i, a i) b := by positivity
      have h0 : (0 : ℝ) ≤ harmonic n := by linarith
      rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg (by positivity), mul_left_comm]
      refine mul_le_mul_of_nonneg_left ?_ h3
      rw [mul_add, mul_one, mul_inv_cancel_left₀ hK.ne']
      linarith
    refine (h1.trans h.2).trans (IsBigO.of_bound 1 (Eventually.of_forall fun n => ?_))
    have h2 := R.sol_le (le_max_left n₀ N) hlow n
    have h0 : ∀ n, 0 ≤ sol a r (fun n : ℕ => K⁻¹ * (n : ℝ) ^ crit (∑ i, a i) b) T (max n₀ N) n := by
      intro n
      induction n using Nat.strong_induction_on with
      | _ n ih =>
        rcases lt_or_ge n (max n₀ N) with hn | hn
        · rw [sol_of_lt hn]; exact (R.pos n).le
        · have hr := fun i => R.size_lt i n ((le_max_left _ _).trans hn)
          rw [sol_of_le hn hr]
          exact add_nonneg (Finset.sum_nonneg fun i _ => mul_nonneg (R.a_pos i).le (ih _ (hr i)))
            (by positivity)
    rw [one_mul, Real.norm_of_nonneg (h0 n), Real.norm_of_nonneg (R.pos n).le]
    exact h2

/-- Entry 80, **master theorem, case 3**: if `f n = Ω(n ^ (log_b a + ε))` for some `ε > 0`, and the
regularity condition `∑ i, a i * f (r i n) ≤ c * f n` (for one term: `a f(n / b) ≤ c f(n)`) holds with some `c < 1` for all large `n`, then
`T n = Θ(f n)`. -/
theorem master_case3 {ε c : ℝ} (hε : 0 < ε)
    (hf : (fun n : ℕ => (n : ℝ) ^ (crit (∑ i, a i) b + ε)) =O[atTop] f) (hc : c < 1)
    (hreg : ∀ᶠ n in atTop, ∑ i, a i * f (r i n) ≤ c * f n) : T =Θ[atTop] f := by
  constructor
  · obtain ⟨K, hK, hKf⟩ := hf.exists_pos
    obtain ⟨N₁, hN₁⟩ := eventually_atTop.1 hKf.bound
    obtain ⟨N₂, hN₂⟩ := eventually_atTop.1 hreg
    set N := max n₀ (max N₁ N₂)
    have hN0 : n₀ ≤ N := le_max_left _ _
    have hlow : ∀ n, N ≤ n → K⁻¹ ≤ f n := fun n hn => by
      have h1 := hN₁ n (((le_max_left _ _).trans (le_max_right _ _)).trans hn)
      have h2 : (1 : ℝ) ≤ n := by exact_mod_cast (R.n₀_pos.trans_le (hN0.trans hn))
      have h3 : 1 ≤ (n : ℝ) ^ (crit (∑ i, a i) b + ε) :=
        Real.one_le_rpow h2 (by linarith [R.crit_nonneg])
      rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg (R.f_nonneg n (hN0.trans hn))] at h1
      rw [inv_le_iff_one_le_mul₀ hK]
      linarith
    -- from `N'` on, all subproblems have size at least `N`
    obtain ⟨N', hN'⟩ : ∃ N', ∀ n, N' ≤ n → ∀ i, N ≤ r i n := by
      have hb0 : 0 < b := zero_lt_one.trans R.one_lt_b
      refine ⟨⌈b * N⌉₊, fun n hn i => ?_⟩
      have h1 : (N : ℝ) ≤ n / b := by
        rw [le_div_iff₀ hb0, mul_comm]; exact Nat.ceil_le.1 hn
      have h2 : N ≤ ⌊(n : ℝ) / b⌋₊ := Nat.le_floor h1
      rcases R.size i n with h | h <;> rw [h]
      exacts [h2, h2.trans (Nat.floor_le_ceil _)]
    set M := ∑ m ∈ Finset.range N', T m
    have hM : ∀ m < N', T m ≤ M := fun m hm =>
      Finset.single_le_sum (fun i _ => (R.pos i).le) (Finset.mem_range.2 hm)
    have hM0 : 0 ≤ M := Finset.sum_nonneg fun i _ => (R.pos i).le
    have hc1 : 0 < 1 - c := by linarith
    have hMK : 0 ≤ M * K := mul_nonneg hM0 hK.le
    have hinv : 0 < 1 / (1 - c) := by positivity
    set D := 1 / (1 - c) + M * K
    have hD2 : 1 ≤ D * (1 - c) := by
      have : 1 / (1 - c) ≤ D := by linarith
      rwa [div_le_iff₀ hc1] at this
    have hD0 : 0 ≤ D := by linarith
    have key : ∀ n, N ≤ n → T n ≤ D * f n := by
      intro n
      induction n using Nat.strong_induction_on with
      | _ n ih =>
        intro hn
        have hfn := hlow n hn
        have hfpos : 0 < f n := (inv_pos.2 hK).trans_le hfn
        rcases lt_or_ge n N' with h | h
        · have h1 : 1 ≤ K * f n := by rwa [inv_le_iff_one_le_mul₀ hK, mul_comm] at hfn
          calc T n ≤ M * 1 := by rw [mul_one]; exact hM n h
            _ ≤ M * (K * f n) := by gcongr
            _ = M * K * f n := by ring
            _ ≤ D * f n := mul_le_mul_of_nonneg_right (by linarith) hfpos.le
        · have h1 : ∑ i, a i * T (r i n) ≤ D * ∑ i, a i * f (r i n) := by
            rw [Finset.mul_sum]
            refine Finset.sum_le_sum fun i _ => ?_
            rw [mul_left_comm]
            exact mul_le_mul_of_nonneg_left
              (ih _ (R.size_lt i n (hN0.trans hn)) (hN' n h i)) (R.a_pos i).le
          have h2 := hN₂ n (((le_max_right _ _).trans (le_max_right _ _)).trans hn)
          have h3 := mul_le_mul_of_nonneg_left h2 hD0
          have h4 := mul_le_mul_of_nonneg_right hD2 hfpos.le
          rw [R.eq n (hN0.trans hn)]
          linarith
    refine IsBigO.of_bound D (eventually_atTop.2 ⟨N, fun n hn => ?_⟩)
    rw [Real.norm_of_nonneg (R.pos n).le, Real.norm_of_nonneg (R.f_nonneg n (hN0.trans hn))]
    exact key n hn
  · refine IsBigO.of_bound 1 (eventually_atTop.2 ⟨n₀, fun n hn => ?_⟩)
    rw [one_mul, Real.norm_of_nonneg (R.f_nonneg n hn), Real.norm_of_nonneg (R.pos n).le, R.eq n hn]
    linarith [Finset.sum_nonneg fun i (_ : i ∈ Finset.univ) =>
      (mul_pos (R.a_pos i) (R.pos (r i n))).le]

end Recurrence

/-- Entry 80, an instance with both roundings: the merge sort recurrence
`T n = T ⌊n / 2⌋ + T ⌈n / 2⌉ + n` has the solution `T n = Θ(n log n)`. -/
theorem merge_sort_recurrence {T : ℕ → ℝ} (h0 : 0 < T 0) (h1 : 0 < T 1)
    (h : ∀ n, 2 ≤ n → T n = T (n / 2) + T ((n + 1) / 2) + n) :
    T =Θ[atTop] fun n : ℕ => (n : ℝ) * Real.log n := by
  have hfloor : ∀ n : ℕ, ⌊(n : ℝ) / 2⌋₊ = n / 2 := fun n => by
    exact_mod_cast Nat.floor_div_natCast (n : ℝ) 2 |>.trans (by rw [Nat.floor_natCast])
  have hceil : ∀ n : ℕ, ⌈(n : ℝ) / 2⌉₊ = (n + 1) / 2 := fun n => by
    refine le_antisymm (Nat.ceil_le.2 ?_) ?_
    · rw [div_le_iff₀ (by norm_num)]
      exact_mod_cast (by omega : n ≤ (n + 1) / 2 * 2)
    · have h2 := Nat.le_ceil ((n : ℝ) / 2)
      rw [div_le_iff₀ (by norm_num)] at h2
      have h3 : n ≤ ⌈(n : ℝ) / 2⌉₊ * 2 := by exact_mod_cast h2
      omega
  have R : Recurrence (fun _ : Bool => 1) 2 (fun i n => if i then n / 2 else (n + 1) / 2)
      (fun n => (n : ℝ)) T 2 :=
    { a_pos := fun _ => one_pos
      one_le_a := by simp
      one_lt_b := by norm_num
      size := fun i n => by
        cases i
        · right; simpa using (hceil n).symm
        · left; simpa using (hfloor n).symm
      size_lt := fun i n hn => by cases i <;> simp <;> omega
      init_pos := fun n hn => by interval_cases n <;> assumption
      f_nonneg := fun n _ => n.cast_nonneg
      eq := fun n hn => by simpa using h n hn }
  have hp : crit (∑ _ : Bool, (1 : ℝ)) 2 = 1 := by
    rw [crit]; simp
  have := R.master_case2 (by rw [hp]; simpa using isTheta_refl _ _)
  rw [hp] at this
  simpa using this

end Discipline.Recurrences
