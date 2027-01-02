import Mathlib
import Undergrad.NumericalExtraRK4

/-! # Explicit linear multistep methods (entries 162-165)

Consistency, the root condition, zero-stability, and Dahlquist's theorem that consistency and
zero-stability imply convergence. -/

set_option linter.unusedSectionVars false

namespace Undergrad.Multistep

open Set Filter Topology Finset Polynomial

/-- An **explicit linear `k`-step method**
`uₙ₊ₖ = ∑_{i<k} αᵢ uₙ₊ᵢ + h ∑_{i<k} βᵢ v(tₙ₊ᵢ, uₙ₊ᵢ)`. -/
structure Method where
  /-- the number of steps -/
  k : ℕ
  /-- coefficients of the values -/
  α : Fin k → ℝ
  /-- coefficients of the field -/
  β : Fin k → ℝ

namespace Method

variable (M : Method)

/-- The first characteristic polynomial `ρ(X) = X^k - ∑ αᵢ X^i`, over `ℂ`. -/
noncomputable def rho : ℂ[X] := X ^ M.k - ∑ i : Fin M.k, C (M.α i : ℂ) * X ^ (i : ℕ)

/-- The **root condition**: all complex roots of `ρ` lie in the closed unit disc, and those on the
unit circle are simple. -/
def RootCondition : Prop :=
  ∀ z : ℂ, M.rho.IsRoot z → ‖z‖ ≤ 1 ∧ (‖z‖ = 1 → M.rho.derivative.eval z ≠ 0)

/-- **Zero-stability**: every real solution of `uₙ₊ₖ = ∑ αᵢ uₙ₊ᵢ` (the method for `v = 0`) is
bounded. -/
def ZeroStable : Prop :=
  ∀ u : ℕ → ℝ, (∀ n, u (n + M.k) = ∑ i, M.α i * u (n + i)) → ∃ C, ∀ n, |u n| ≤ C

/-- The **consistency conditions** `∑ αᵢ = 1` and `∑ i αᵢ + ∑ βᵢ = k`, that is `ρ(1) = 0` and
`ρ'(1) = σ(1)`. -/
def Consistent : Prop :=
  ∑ i, M.α i = 1 ∧ ∑ i : Fin M.k, ((i : ℕ) : ℝ) * M.α i + ∑ i, M.β i = M.k

/-! ### The root condition is equivalent to zero-stability -/

section Roots

/-- The shift of sequences. -/
def shift : Module.End ℂ (ℕ → ℂ) where
  toFun u n := u (n + 1)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

lemma ap_sub (f g : Module.End ℂ (ℕ → ℂ)) (u : ℕ → ℂ) (n : ℕ) : (f - g) u n = f u n - g u n := rfl

lemma ap_mul (f g : Module.End ℂ (ℕ → ℂ)) (u : ℕ → ℂ) (n : ℕ) : (f * g) u n = f (g u) n := rfl

lemma ap_one (u : ℕ → ℂ) (n : ℕ) : (1 : Module.End ℂ (ℕ → ℂ)) u n = u n := rfl

lemma ap_alg (c : ℂ) (u : ℕ → ℂ) (n : ℕ) :
    algebraMap ℂ (Module.End ℂ (ℕ → ℂ)) c u n = c * u n := rfl

lemma ap_sum {ι : Type*} (s : Finset ι) (f : ι → Module.End ℂ (ℕ → ℂ)) (u : ℕ → ℂ) (n : ℕ) :
    (∑ i ∈ s, f i) u n = ∑ i ∈ s, f i u n := by
  rw [LinearMap.sum_apply, Finset.sum_apply]

lemma shift_pow (i : ℕ) (u : ℕ → ℂ) (n : ℕ) : (shift ^ i) u n = u (n + i) := by
  induction i generalizing n with
  | zero => rfl
  | succ i ih =>
    rw [pow_succ', ap_mul]
    change (shift ^ i) u (n + 1) = _
    rw [ih]; congr 1; ring

lemma aeval_rho (u : ℕ → ℂ) (n : ℕ) :
    aeval shift M.rho u n = u (n + M.k) - ∑ i, (M.α i : ℂ) * u (n + i) := by
  simp only [rho, map_sub, map_sum, map_mul, aeval_X_pow, aeval_C, ap_sub, ap_sum, ap_mul, ap_alg,
    shift_pow]

lemma aeval_X_sub (z : ℂ) (P : ℂ[X]) (u : ℕ → ℂ) (n : ℕ) :
    aeval shift ((X - C z) * P) u n = aeval shift P u (n + 1) - z * aeval shift P u n := by
  simp only [map_mul, map_sub, aeval_X, aeval_C, ap_mul, ap_sub, ap_alg]
  rfl

lemma summable_of_inner {z : ℂ} (hz : ‖z‖ < 1) {u w : ℕ → ℂ} (h : ∀ n, u (n + 1) - z * u n = w n)
    (hw : Summable fun n => ‖w n‖) : Summable fun n => ‖u n‖ := by
  refine summable_of_sum_range_le (c := (‖u 0‖ + ∑' n, ‖w n‖) / (1 - ‖z‖)) (fun n => norm_nonneg _)
    fun n => ?_
  rw [le_div_iff₀ (by linarith)]
  have h1 : ∑ i ∈ range n, ‖u i‖ ≤ ‖u 0‖ + ∑ i ∈ range n, ‖u (i + 1)‖ := by
    have := Finset.sum_range_succ' (fun i => ‖u i‖) n
    rw [Finset.sum_range_succ] at this
    linarith [norm_nonneg (u n)]
  have h2 : ∑ i ∈ range n, ‖u (i + 1)‖ ≤ ∑ i ∈ range n, (‖z‖ * ‖u i‖ + ‖w i‖) :=
    Finset.sum_le_sum fun i _ => by
      rw [show u (i + 1) = z * u i + w i by rw [← h]; ring, ← norm_mul]
      exact norm_add_le _ _
  rw [Finset.sum_add_distrib, ← Finset.mul_sum] at h2
  have h3 := hw.sum_le_tsum (range n) fun i _ => norm_nonneg _
  linarith

lemma bounded_of_unit {z : ℂ} (hz : ‖z‖ ≤ 1) {u w : ℕ → ℂ} (h : ∀ n, u (n + 1) - z * u n = w n)
    (hw : Summable fun n => ‖w n‖) : ∃ C, ∀ n, ‖u n‖ ≤ C := by
  refine ⟨‖u 0‖ + ∑' n, ‖w n‖, fun n => ?_⟩
  have h1 : ‖u n‖ ≤ ‖u 0‖ + ∑ i ∈ range n, ‖w i‖ := by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [show u (n + 1) = z * u n + w n by rw [← h]; ring, Finset.sum_range_succ]
      have h2 := norm_add_le (z * u n) (w n)
      rw [norm_mul] at h2
      have := mul_le_of_le_one_left (norm_nonneg (u n)) hz
      linarith
  linarith [hw.sum_le_tsum (range n) fun i _ => norm_nonneg _]

lemma summable_of_inner_prod (m : Multiset ℂ) (hm : ∀ z ∈ m, ‖z‖ < 1) (u : ℕ → ℂ)
    (h : Summable fun n => ‖aeval shift (m.map fun a => X - C a).prod u n‖) :
    Summable fun n => ‖u n‖ := by
  induction m using Multiset.induction_on with
  | empty => simpa using h
  | cons a m ih =>
    rw [Multiset.map_cons, Multiset.prod_cons] at h
    exact ih (fun z hz => hm z (Multiset.mem_cons_of_mem hz))
      (summable_of_inner (hm a (Multiset.mem_cons_self a m)) (fun n => (aeval_X_sub a _ u n).symm) h)

/-- Simple roots on the unit circle give bounded solutions. -/
lemma bounded_of_unit_prod (s : Finset ℂ) (hs : ∀ z ∈ s, ‖z‖ ≤ 1) (u : ℕ → ℂ)
    (h : Summable fun n => ‖aeval shift (∏ a ∈ s, (X - C a)) u n‖) : ∃ C, ∀ n, ‖u n‖ ≤ C := by
  rcases s.eq_empty_or_nonempty with rfl | hne
  · have h1 : Summable fun n => ‖u n‖ := by simpa using h
    exact ⟨∑' n, ‖u n‖, fun n => h1.le_tsum n fun _ _ => norm_nonneg _⟩
  have hq : ∀ a ∈ s, ∃ B, ∀ n, ‖aeval shift (∏ b ∈ s.erase a, (X - C b)) u n‖ ≤ B := fun a ha => by
    rw [← Finset.mul_prod_erase s _ ha] at h
    exact bounded_of_unit (hs a ha) (fun n => (aeval_X_sub a _ u n).symm) h
  choose! B hB using hq
  let c : ℂ → ℂ := fun a => ∏ b ∈ s.erase a, (a - b)⁻¹
  have h1 : ∑ a ∈ s, C (c a) * ∏ b ∈ s.erase a, (X - C b) = (1 : ℂ[X]) := by
    rw [← Lagrange.sum_basis (v := fun z : ℂ => z) (s := s) (fun _ _ _ _ h => h) hne]
    refine Finset.sum_congr rfl fun a _ => ?_
    simp only [Lagrange.basis, Lagrange.basisDivisor, Finset.prod_mul_distrib, c, map_prod]
  clear_value c
  refine ⟨∑ a ∈ s, ‖c a‖ * B a, fun n => ?_⟩
  have h2 : u n = ∑ a ∈ s, c a * aeval shift (∏ b ∈ s.erase a, (X - C b)) u n := by
    have h3 := congrArg (fun P : ℂ[X] => aeval shift P u n) h1
    simp only [map_sum (aeval shift), map_mul (aeval shift), aeval_C, ap_sum, ap_mul, ap_alg, map_one,
      ap_one] at h3
    exact h3.symm
  rw [h2]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun a ha => ?_)
  rw [norm_mul]
  exact mul_le_mul_of_nonneg_left (hB a ha n) (norm_nonneg _)

lemma rho_monic : M.rho.Monic := by
  refine monic_X_pow_sub ?_
  rw [Polynomial.degree_lt_iff_coeff_zero]
  intro m hm
  rw [finsetSum_coeff]
  refine Finset.sum_eq_zero fun i _ => ?_
  rw [coeff_C_mul_X_pow, ite_eq_right]
  have := i.2
  exact fun h => by omega

/-- The root condition gives bounded complex solutions of the homogeneous recurrence. -/
lemma bounded_of_rootCondition (h : M.RootCondition) (u : ℕ → ℂ)
    (hu : ∀ n, u (n + M.k) = ∑ i, (M.α i : ℂ) * u (n + i)) : ∃ C, ∀ n, ‖u n‖ ≤ C := by
  classical
  have h0 := M.rho_monic.ne_zero
  set m := M.rho.roots with hm
  have hroot : ∀ z ∈ m, M.rho.IsRoot z := fun z hz => isRoot_of_mem_roots hz
  have hfac : M.rho = (m.map fun a => X - C a).prod :=
    ((IsAlgClosed.splits M.rho).eq_prod_roots_of_monic M.rho_monic)
  set s := (m.filter fun z => ¬ ‖z‖ < 1) with hsdef
  have hnd : s.Nodup := by
    rw [Multiset.nodup_iff_count_le_one]
    intro z
    by_cases hz : z ∈ s
    · obtain ⟨hzm, hz1⟩ := Multiset.mem_filter.1 hz
      obtain ⟨g1, g2⟩ := h z (hroot z hzm)
      have g3 := g2 (le_antisymm g1 (not_lt.1 hz1))
      refine (Multiset.count_le_of_le z (Multiset.filter_le _ _)).trans ?_
      rw [hm, count_roots]
      by_contra hcon
      exact g3 ((one_lt_rootMultiplicity_iff_isRoot h0).1 (not_le.1 hcon)).2
    · rw [Multiset.count_eq_zero_of_notMem hz]; exact zero_le_one
  have hfac2 : M.rho = ((m.filter fun z => ‖z‖ < 1).map fun a => X - C a).prod *
      ∏ a ∈ s.toFinset, (X - C a) := by
    rw [Finset.prod, Multiset.toFinset_val, hnd.dedup, ← Multiset.prod_add, ← Multiset.map_add,
      Multiset.filter_add_not, ← hfac]
  refine bounded_of_unit_prod s.toFinset (fun z hz => ?_) u ?_
  · exact (h z (hroot z (Multiset.mem_filter.1 (Multiset.mem_toFinset.1 hz)).1)).1
  · refine summable_of_inner_prod (m.filter fun z => ‖z‖ < 1)
      (fun z hz => (Multiset.mem_filter.1 hz).2) _ ?_
    have h1 : ∀ n, aeval shift ((m.filter fun z => ‖z‖ < 1).map fun a => X - C a).prod
        (aeval shift (∏ a ∈ s.toFinset, (X - C a)) u) n = 0 := fun n => by
      rw [← ap_mul, ← map_mul, ← hfac2, aeval_rho, hu, sub_self]
    simp only [h1, norm_zero]
    exact summable_zero

lemma isRoot_iff (z : ℂ) : M.rho.IsRoot z ↔ z ^ M.k = ∑ i, (M.α i : ℂ) * z ^ (i : ℕ) := by
  rw [IsRoot, rho, eval_sub, eval_finsetSum, sub_eq_zero]
  simp

/-- Entry 163: **zero-stability is equivalent to the root condition**. -/
theorem zeroStable_iff : M.ZeroStable ↔ M.RootCondition := by
  constructor
  · intro h
    -- bounded complex solutions
    have hC : ∀ u : ℕ → ℂ, (∀ n, u (n + M.k) = ∑ i, (M.α i : ℂ) * u (n + i)) →
        ∃ C, ∀ n, ‖u n‖ ≤ C := fun u hu => by
      obtain ⟨A, hA⟩ := h (fun n => (u n).re) fun n => by
        simp only [hu n, Complex.re_sum, Complex.re_ofReal_mul]
      obtain ⟨B, hB⟩ := h (fun n => (u n).im) fun n => by
        simp only [hu n, Complex.im_sum, Complex.im_ofReal_mul]
      exact ⟨A + B, fun n => (Complex.norm_le_abs_re_add_abs_im _).trans (add_le_add (hA n) (hB n))⟩
    intro z hz
    rw [isRoot_iff] at hz
    have h1 : ‖z‖ ≤ 1 := by
      by_contra hcon
      obtain ⟨A, hA⟩ := hC (fun n => z ^ n) fun n => by
        simp only [pow_add, hz, Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => by ring
      obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt A (not_le.1 hcon)
      have := hA n
      rw [norm_pow] at this
      linarith
    refine ⟨h1, fun hz1 hd => ?_⟩
    have hd' : (M.k : ℂ) * z ^ M.k = ∑ i, (M.α i : ℂ) * ((i : ℕ) * z ^ (i : ℕ)) := by
      have hp : ∀ n : ℕ, (n : ℂ) * z ^ (n - 1) * z = n * z ^ n := fun n => by
        cases n with
        | zero => simp
        | succ n => rw [Nat.add_sub_cancel, pow_succ]; ring
      have h2 := congrArg (· * z) hd
      simp only [rho, derivative_sub, derivative_X_pow, derivative_sum, derivative_mul,
        derivative_C, zero_mul, zero_add, eval_sub, eval_mul, eval_finsetSum, eval_C, eval_pow,
        eval_X, sub_mul, Finset.sum_mul, sub_eq_zero, eval_natCast, map_natCast] at h2
      rw [hp] at h2
      rw [h2]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [mul_assoc, hp]
    obtain ⟨A, hA⟩ := hC (fun n => n * z ^ n) fun n => by
      have e : ∀ i : Fin M.k, (M.α i : ℂ) * (((n + i : ℕ) : ℂ) * z ^ (n + (i : ℕ))) =
          n * z ^ n * (M.α i * z ^ (i : ℕ)) + z ^ n * (M.α i * ((i : ℕ) * z ^ (i : ℕ))) :=
        fun i => by push_cast; ring
      simp only [e, Finset.sum_add_distrib, ← Finset.mul_sum, ← hz, ← hd']
      push_cast; ring
    obtain ⟨n, hn⟩ := exists_nat_gt A
    have := hA n
    simp only [norm_mul, norm_pow, hz1, one_pow, mul_one, Complex.norm_natCast] at this
    linarith
  · intro h u hu
    obtain ⟨A, hA⟩ := M.bounded_of_rootCondition h (fun n => (u n : ℂ)) fun n => by
      rw [hu n]; push_cast; rfl
    exact ⟨A, fun n => by simpa using hA n⟩

end Roots

/-! ### Stability of the perturbed recurrence -/

section Stability

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The homogeneous recurrence, as a Mathlib linear recurrence. -/
def homog : LinearRecurrence ℝ := ⟨M.k, M.α⟩

/-- Fundamental solutions: the `j`-th one has the initial values `δ_{ij}`. -/
def fund (j : Fin M.k) : ℕ → ℝ := M.homog.mkSol (Pi.single j 1)

lemma fund_rec (j : Fin M.k) (n : ℕ) : M.fund j (n + M.k) = ∑ i, M.α i * M.fund j (n + i) :=
  M.homog.is_sol_mkSol _ n

lemma fund_init (j i : Fin M.k) : M.fund j i = if i = j then 1 else 0 := by
  exact (M.homog.mkSol_eq_init (Pi.single j 1) i).trans (Pi.single_apply j 1 i)

/-- Variation of constants for a perturbed recurrence. -/
lemma variation (hk : 0 < M.k) {u w : ℕ → E} {N : ℕ}
    (hu : ∀ n, n + M.k ≤ N → u (n + M.k) = ∑ i, M.α i • u (n + i) + w n) :
    ∀ n ≤ N, u n = ∑ j : Fin M.k, M.fund j n • u j +
      ∑ m ∈ range (n + 1 - M.k), M.fund ⟨M.k - 1, by omega⟩ (n - 1 - m) • w m := by
  set G := M.fund ⟨M.k - 1, by omega⟩ with hG
  have G0 : ∀ i, i + 1 < M.k → G i = 0 := fun i hi => by
    have := M.fund_init ⟨M.k - 1, by omega⟩ ⟨i, by omega⟩
    rw [hG]
    refine this.trans (ite_eq_right fun h => ?_)
    have := congrArg Fin.val h
    simp only at this
    omega
  have G1 : G (M.k - 1) = 1 := by
    have := M.fund_init ⟨M.k - 1, by omega⟩ ⟨M.k - 1, by omega⟩
    rw [hG]
    exact this.trans (ite_eq_left rfl)
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro hn
    rcases lt_or_ge n M.k with h | h
    · rw [show n + 1 - M.k = 0 by omega, range_zero, sum_empty, add_zero]
      have : ∀ j : Fin M.k, M.fund j n • u j = if (⟨n, h⟩ : Fin M.k) = j then u n else 0 := fun j => by
        have := M.fund_init j ⟨n, h⟩
        simp only at this
        rw [this]
        split_ifs with h1
        · rw [one_smul, ← h1]
        · rw [zero_smul]
      simp only [this, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
    · obtain ⟨n, rfl⟩ := Nat.exists_eq_add_of_le' h
      have h1 : ∀ i : Fin M.k, u (n + i) = ∑ j : Fin M.k, M.fund j (n + i) • u j +
          ∑ m ∈ range n, G (n - 1 - m + i) • w m := fun i => by
        have hi := i.2
        rw [ih (n + i) (by omega) (by omega)]
        congr 1
        have h2 : range (n + i + 1 - M.k) ⊆ range n := Finset.range_subset_range.2 (by omega)
        rw [← Finset.sum_subset h2 fun m hm hm' => ?_]
        · refine Finset.sum_congr rfl fun m hm => ?_
          have := Finset.mem_range.1 (h2 hm)
          rw [show n + (i : ℕ) - 1 - m = n - 1 - m + i by omega]
        · have h3 := Finset.mem_range.1 hm
          have h4 : ¬ m < n + i + 1 - M.k := fun h => hm' (Finset.mem_range.2 h)
          rw [G0 _ (by omega), zero_smul]
      rw [hu n hn, show n + M.k + 1 - M.k = n + 1 by omega, Finset.sum_range_succ,
        show n + M.k - 1 - n = M.k - 1 by omega, G1, one_smul, ← add_assoc]
      congr 1
      simp only [h1, smul_add, Finset.sum_add_distrib, Finset.smul_sum, smul_smul]
      congr 1
      · rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun j _ => ?_
        rw [← Finset.sum_smul, M.fund_rec]
      · rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun m hm => ?_
        have := Finset.mem_range.1 hm
        rw [← Finset.sum_smul, show n + M.k - 1 - m = n - 1 - m + M.k by omega, hG, M.fund_rec]

/-- For a zero-stable method, solutions of the perturbed recurrence are bounded by the initial
values and the sum of the perturbations. -/
lemma perturbed_bound (h0 : M.ZeroStable) (hk : 0 < M.k) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (u w : ℕ → E) (N : ℕ),
      (∀ n, n + M.k ≤ N → u (n + M.k) = ∑ i, M.α i • u (n + i) + w n) →
      ∀ n ≤ N, ‖u n‖ ≤ C * (∑ j : Fin M.k, ‖u j‖ + ∑ m ∈ range (n + 1 - M.k), ‖w m‖) := by
  choose B hB using fun j => h0 (M.fund j) (M.fund_rec j)
  have hB0 : ∀ j, 0 ≤ B j := fun j => (abs_nonneg _).trans (hB j 0)
  have hle : ∀ j, B j ≤ ∑ j, B j := fun j =>
    Finset.single_le_sum (fun j _ => hB0 j) (Finset.mem_univ j)
  refine ⟨∑ j, B j, Finset.sum_nonneg fun j _ => hB0 j, fun u w N hu n hn => ?_⟩
  rw [M.variation hk hu n hn, mul_add, Finset.mul_sum, Finset.mul_sum]
  refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
  · refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ => ?_)
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_right ((hB j n).trans (hle j)) (norm_nonneg _)
  · refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ => ?_)
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_right ((hB _ _).trans (hle _)) (norm_nonneg _)

lemma discrete_gronwall {a : ℕ → ℝ} {A D : ℝ} (hD : 0 ≤ D) {N : ℕ}
    (h : ∀ n ≤ N, a n ≤ A + D * ∑ i ∈ range n, a i) : ∀ n ≤ N, a n ≤ A * (1 + D) ^ n := by
  have key : ∀ n, A + D * ∑ i ∈ range n, A * (1 + D) ^ i = A * (1 + D) ^ n := fun n => by
    induction n with
    | zero => simp
    | succ n ih => rw [Finset.sum_range_succ, mul_add, ← add_assoc, ih, pow_succ]; ring
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro hn
    refine (h n hn).trans ((add_le_add_right (mul_le_mul_of_nonneg_left
      (Finset.sum_le_sum fun i hi => ?_) hD) A).trans_eq (key n))
    have := Finset.mem_range.1 hi
    exact ih i this (by omega)

/-- `u` satisfies the method with step `h` up to the node with index `N`. -/
def IsSol (v : ℝ → E → E) (t₀ h : ℝ) (N : ℕ) (u : ℕ → E) : Prop :=
  ∀ n, n + M.k ≤ N → u (n + M.k) = ∑ i : Fin M.k, M.α i • u (n + i) +
    h • ∑ i : Fin M.k, M.β i • v (t₀ + ((n + i : ℕ) : ℝ) * h) (u (n + i))

/-- The **local error** of the method along `y` at step `n`. -/
def defect (v : ℝ → E → E) (y : ℝ → E) (t₀ h : ℝ) (n : ℕ) : E :=
  y (t₀ + ((n + M.k : ℕ) : ℝ) * h) - (∑ i : Fin M.k, M.α i • y (t₀ + ((n + i : ℕ) : ℝ) * h) +
    h • ∑ i : Fin M.k, M.β i • v (t₀ + ((n + i : ℕ) : ℝ) * h) (y (t₀ + ((n + i : ℕ) : ℝ) * h)))

/-- The method is explicit: for given starting values the sequence exists. -/
theorem exists_isSol (v : ℝ → E → E) (t₀ h : ℝ) (s : Fin M.k → E) :
    ∃ u : ℕ → E, (∀ j : Fin M.k, u j = s j) ∧ ∀ N, M.IsSol v t₀ h N u := by
  let F : (n : ℕ) → ((m : ℕ) → m < n → E) → E := fun n rec =>
    if hn : n < M.k then s ⟨n, hn⟩ else
      ∑ i : Fin M.k, M.α i • rec (n - M.k + i) (by have := i.2; omega) +
      h • ∑ i : Fin M.k, M.β i • v (t₀ + ((n - M.k + i : ℕ) : ℝ) * h)
        (rec (n - M.k + i) (by have := i.2; omega))
  let u : ℕ → E := WellFounded.fix Nat.lt_wfRel.wf F
  have hu : ∀ n, u n = F n fun m _ => u m := fun n => WellFounded.fix_eq Nat.lt_wfRel.wf F n
  refine ⟨u, fun j => ?_, fun N n _ => ?_⟩
  · rw [hu]; exact dite_eq_left j.2
  · rw [hu]
    refine (dite_eq_right (by omega)).trans ?_
    simp only [Nat.add_sub_cancel]

/-- Entry 163, **stability of a zero-stable multistep method**: on a fixed time interval of length
`τ`, the difference between a sequence of the method and any sequence `z` that satisfies it up to
errors `h δ` per step is at most `C (η + δ)`, where `η` bounds the differences of the starting
values. The constant does not depend on the step. -/
theorem stability (h0 : M.ZeroStable) (hk : 0 < M.k) (K : NNReal) {τ : ℝ} (hτ : 0 ≤ τ) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ (v : ℝ → E → E) (t₀ h η δ : ℝ) (N : ℕ) (u z : ℕ → E), 0 ≤ h → 0 ≤ η → 0 ≤ δ →
      N * h ≤ τ → (∀ n < N, LipschitzWith K (v (t₀ + n * h))) → M.IsSol v t₀ h N u →
      (∀ n, n + M.k ≤ N → ‖z (n + M.k) - (∑ i : Fin M.k, M.α i • z (n + i) +
        h • ∑ i : Fin M.k, M.β i • v (t₀ + ((n + i : ℕ) : ℝ) * h) (z (n + i)))‖ ≤ h * δ) →
      (∀ j : Fin M.k, ‖z j - u j‖ ≤ η) → ∀ n ≤ N, ‖z n - u n‖ ≤ C * (η + δ) := by
  obtain ⟨C, hC, hb⟩ := M.perturbed_bound (E := E) h0 hk
  set b := ∑ i, |M.β i| with hbdef
  have hb0 : 0 ≤ b := Finset.sum_nonneg fun _ _ => abs_nonneg _
  refine ⟨C * (M.k + τ) * Real.exp (τ * (C * K * b)), by positivity,
    fun v t₀ h η δ N u z hh hη hδ hN hv hu hz hs => ?_⟩
  set e : ℕ → E := fun n => z n - u n with he
  set d : ℕ → E := fun n => z (n + M.k) - (∑ i : Fin M.k, M.α i • z (n + i) +
        h • ∑ i : Fin M.k, M.β i • v (t₀ + ((n + i : ℕ) : ℝ) * h) (z (n + i))) with hd
  set w : ℕ → E := fun n => h • ∑ i : Fin M.k, M.β i • (v (t₀ + ((n + i : ℕ) : ℝ) * h) (z (n + i)) -
    v (t₀ + ((n + i : ℕ) : ℝ) * h) (u (n + i))) + d n with hw
  have hrec : ∀ n, n + M.k ≤ N → e (n + M.k) = ∑ i, M.α i • e (n + i) + w n := fun n hn => by
    simp only [he, hw, hd]
    rw [hu n hn]
    simp only [smul_sub, Finset.sum_sub_distrib]
    abel
  have hwb : ∀ n, n + M.k ≤ N → ‖w n‖ ≤ h * (K * ∑ i : Fin M.k, |M.β i| * ‖e (n + i)‖) + h * δ :=
    fun n hn => by
    refine (norm_add_le _ _).trans (add_le_add ?_ (hz n hn))
    rw [norm_smul, Real.norm_of_nonneg hh]
    refine mul_le_mul_of_nonneg_left ((norm_sum_le _ _).trans ?_) hh
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun i _ => ?_
    rw [norm_smul, Real.norm_eq_abs]
    have := (hv (n + i) (by have := i.2; omega)).norm_sub_le (z (n + i)) (u (n + i))
    calc _ ≤ |M.β i| * (K * ‖e (n + i)‖) := mul_le_mul_of_nonneg_left this (abs_nonneg _)
      _ = _ := by ring
  have hshift : ∀ n (i : Fin M.k), ∑ m ∈ range (n + 1 - M.k), ‖e (m + i)‖ ≤
      ∑ j ∈ range n, ‖e j‖ := fun n i => by
    rw [← Finset.sum_image (f := fun j => ‖e j‖) (g := fun m => m + (i : ℕ))
      fun a _ b _ h => by simpa using h]
    refine Finset.sum_le_sum_of_subset_of_nonneg (fun j hj => ?_) fun _ _ _ => norm_nonneg _
    obtain ⟨m, hm, rfl⟩ := Finset.mem_image.1 hj
    have h1 := Finset.mem_range.1 hm
    have h2 := i.2
    exact Finset.mem_range.2 (by omega)
  have hmain : ∀ n ≤ N, ‖e n‖ ≤ C * (M.k * η + τ * δ) + C * (h * K * b) * ∑ i ∈ range n, ‖e i‖ :=
    fun n hn => by
    refine (hb e w N hrec n hn).trans ?_
    rw [mul_assoc C, ← mul_add C]
    refine mul_le_mul_of_nonneg_left ?_ hC
    have h1 : ∑ j : Fin M.k, ‖e j‖ ≤ M.k * η :=
      (Finset.sum_le_sum fun j _ => hs j).trans_eq (by simp)
    have h2 : ∑ m ∈ range (n + 1 - M.k), ‖w m‖ ≤
        ∑ m ∈ range (n + 1 - M.k), (h * (K * ∑ i : Fin M.k, |M.β i| * ‖e (m + i)‖) + h * δ) :=
      Finset.sum_le_sum fun m hm => hwb m (by have := Finset.mem_range.1 hm; omega)
    have h3 : ∑ m ∈ range (n + 1 - M.k), ∑ i : Fin M.k, |M.β i| * ‖e (m + i)‖ ≤
        b * ∑ i ∈ range n, ‖e i‖ := by
      rw [Finset.sum_comm, hbdef, Finset.sum_mul]
      refine Finset.sum_le_sum fun i _ => ?_
      rw [← Finset.mul_sum]
      exact mul_le_mul_of_nonneg_left (hshift n i) (abs_nonneg _)
    have h4 : ((n + 1 - M.k : ℕ) : ℝ) * h ≤ τ :=
      (mul_le_mul_of_nonneg_right (by exact_mod_cast (by omega : n + 1 - M.k ≤ N)) hh).trans hN
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, Finset.sum_const, card_range,
      nsmul_eq_mul, ← mul_assoc _ h δ] at h2
    have h5 := mul_le_mul_of_nonneg_left h3 (show 0 ≤ h * K by positivity)
    have h6 := mul_le_mul_of_nonneg_right h4 hδ
    linarith
  intro n hn
  have hD : 0 ≤ C * (h * K * b) := by positivity
  refine (discrete_gronwall hD hmain n hn).trans ?_
  have h1 : (1 + C * (h * K * b)) ^ n ≤ Real.exp (τ * (C * K * b)) := by
    calc _ ≤ Real.exp (C * (h * K * b)) ^ n := by
          refine pow_le_pow_left₀ (by positivity) ?_ n
          rw [add_comm]; exact Real.add_one_le_exp _
      _ = Real.exp (n * h * (C * K * b)) := by rw [← Real.exp_natCast_mul]; congr 1; ring
      _ ≤ _ := by
          refine Real.exp_le_exp.2 (mul_le_mul_of_nonneg_right ?_ (by positivity))
          exact (mul_le_mul_of_nonneg_right (by exact_mod_cast hn) hh).trans hN
  have h2 : C * (M.k * η + τ * δ) ≤ C * (M.k + τ) * (η + δ) := by
    rw [mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ hC
    have : 0 ≤ (M.k : ℝ) * δ := by positivity
    have : 0 ≤ τ * η := by positivity
    linarith
  calc _ ≤ C * (M.k + τ) * (η + δ) * Real.exp (τ * (C * K * b)) :=
        mul_le_mul h2 h1 (by positivity) (by positivity)
    _ = _ := by ring

/-! ### Consistency and Dahlquist's theorem -/

lemma Consistent.pos {M : Method} (h : M.Consistent) : 0 < M.k := by
  rcases Nat.eq_zero_or_pos M.k with h1 | h1
  · have := h.1
    have he : IsEmpty (Fin M.k) := by rw [h1]; infer_instance
    simp at this
  · exact h1

/-- Entry 162: under the **consistency conditions** the local error along a solution with continuous
derivative is `o(h)`, uniformly in the step number. -/
theorem defect_small (hM : M.Consistent) {v : ℝ → E → E} {y : ℝ → E} {t₀ T : ℝ}
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hc : ContinuousOn (fun t => v t (y t)) (Icc t₀ T)) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ h, 0 ≤ h → h < δ → ∀ n : ℕ, t₀ + ((n + M.k : ℕ) : ℝ) * h ≤ T →
      ‖M.defect v y t₀ h n‖ ≤ h * ε := by
  set a := ∑ i, |M.α i|
  set b := ∑ i, |M.β i|
  have ha : 0 ≤ a := Finset.sum_nonneg fun _ _ => abs_nonneg _
  have hb : 0 ≤ b := Finset.sum_nonneg fun _ _ => abs_nonneg _
  set κ : ℝ := M.k + a * M.k + b with hκ
  have hκ0 : 0 ≤ κ := by positivity
  set ε' := ε / (κ + 1) with hε'
  have hε'0 : 0 < ε' := by positivity
  obtain ⟨δ, hδ, hu⟩ := Metric.uniformContinuousOn_iff.1
    (isCompact_Icc.uniformContinuousOn_of_continuous hc) ε' hε'0
  refine ⟨δ / (M.k + 1), by positivity, fun h hh hlt n hn => ?_⟩
  have hkh : M.k * h < δ := by
    rw [lt_div_iff₀ (by positivity)] at hlt; nlinarith
  set c := t₀ + (n : ℝ) * h with hcdef
  set g : ℝ → E := fun t => v t (y t) with hg
  have hnh : 0 ≤ (n : ℝ) * h := by positivity
  have hend : c + M.k * h ≤ T := by rw [hcdef]; push_cast at hn; linarith
  have hkh0 : 0 ≤ (M.k : ℝ) * h := by positivity
  have hsub : Icc c (c + M.k * h) ⊆ Icc t₀ T := Icc_subset_Icc (by linarith) hend
  have hcm : c ∈ Icc c (c + M.k * h) := ⟨le_rfl, by linarith⟩
  have hgs : ∀ s ∈ Icc c (c + M.k * h), ‖g s - g c‖ ≤ ε' := fun s hs => by
    have := (hu s (hsub hs) c (hsub hcm) (by
      rw [Real.dist_eq, abs_of_nonneg (by linarith [hs.1])]; linarith [hs.2])).le
    rwa [dist_eq_norm] at this
  have hys := Euler.integrate_bound (F := fun t => y t - y c - (t - c) • g c)
    (F' := fun t => g t - g c) (A := ε') (c := c) (d := c + M.k * h) 0 (by simp) (fun s hs => by
      have h4 : HasDerivWithinAt (fun t : ℝ => (t - c) • g c) (g c) (Icc c (c + M.k * h)) s := by
        simpa using (((hasDerivAt_id s).sub_const c).smul_const (g c)).hasDerivWithinAt
      exact (((hy s (hsub hs)).mono hsub).sub_const (y c)).sub h4)
    (fun s hs => by simpa using hgs s hs)
  -- remainders at the nodes
  set r : ℕ → E := fun i => y (c + i * h) - y c - ((i : ℝ) * h) • g c with hr
  have hmem : ∀ i ≤ M.k, c + (i : ℝ) * h ∈ Icc c (c + M.k * h) := fun i hi => by
    have : (i : ℝ) * h ≤ M.k * h := mul_le_mul_of_nonneg_right (by exact_mod_cast hi) hh
    exact ⟨by have : 0 ≤ (i : ℝ) * h := by positivity
              linarith, by linarith⟩
  have hrb : ∀ i ≤ M.k, ‖r i‖ ≤ ε' * (M.k * h) := fun i hi => by
    have h1 := hys _ (hmem i hi)
    simp only [add_sub_cancel_left] at h1
    refine h1.trans ?_
    have : (i : ℝ) * h ≤ M.k * h := mul_le_mul_of_nonneg_right (by exact_mod_cast hi) hh
    simp only [Nat.cast_zero, zero_add, pow_one, div_one]
    gcongr
  have hnode : ∀ i : ℕ, t₀ + ((n + i : ℕ) : ℝ) * h = c + i * h := fun i => by
    rw [hcdef]; push_cast; ring
  have e1 : ∑ i : Fin M.k, M.α i • y (c + ((i : ℕ) : ℝ) * h) = y c +
      ((∑ i : Fin M.k, ((i : ℕ) : ℝ) * M.α i) * h) • g c + ∑ i : Fin M.k, M.α i • r i := by
    have : ∀ i : Fin M.k, M.α i • y (c + ((i : ℕ) : ℝ) * h) = M.α i • y c +
        ((((i : ℕ) : ℝ) * M.α i) * h) • g c + M.α i • r i := fun i => by
      simp only [hr]; module
    simp only [this, Finset.sum_add_distrib, ← Finset.sum_smul, hM.1, one_smul, ← Finset.sum_mul]
  have e2 : ∑ i : Fin M.k, M.β i • g (c + ((i : ℕ) : ℝ) * h) = (∑ i, M.β i) • g c +
      ∑ i : Fin M.k, M.β i • (g (c + ((i : ℕ) : ℝ) * h) - g c) := by
    rw [Finset.sum_smul, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by module
  have e : M.defect v y t₀ h n = r M.k - ∑ i : Fin M.k, M.α i • r i -
      h • ∑ i : Fin M.k, M.β i • (g (c + ((i : ℕ) : ℝ) * h) - g c) := by
    have h3 : y (c + M.k * h) = r M.k + y c + ((M.k : ℝ) * h) • g c := by simp only [hr]; abel
    rw [defect]
    simp only [hnode]
    change y (c + M.k * h) - (∑ i : Fin M.k, M.α i • y (c + ((i : ℕ) : ℝ) * h) +
      h • ∑ i : Fin M.k, M.β i • g (c + ((i : ℕ) : ℝ) * h)) = _
    rw [e1, e2, h3, ← hM.2]
    module
  have b1 : ‖∑ i : Fin M.k, M.α i • r i‖ ≤ a * (ε' * (M.k * h)) := by
    refine (norm_sum_le _ _).trans ?_
    rw [Finset.sum_mul]
    refine Finset.sum_le_sum fun i _ => ?_
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_left (hrb i i.2.le) (abs_nonneg _)
  have b2 : ‖h • ∑ i : Fin M.k, M.β i • (g (c + ((i : ℕ) : ℝ) * h) - g c)‖ ≤ h * (b * ε') := by
    rw [norm_smul, Real.norm_of_nonneg hh]
    refine mul_le_mul_of_nonneg_left ((norm_sum_le _ _).trans ?_) hh
    rw [Finset.sum_mul]
    refine Finset.sum_le_sum fun i _ => ?_
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_left (hgs _ (hmem i i.2.le)) (abs_nonneg _)
  rw [e]
  refine (norm_sub_le _ _).trans ((add_le_add ((norm_sub_le _ _).trans
    (add_le_add (hrb M.k le_rfl) b1)) b2).trans ?_)
  have h5 : κ * ε' ≤ ε := by
    rw [hε', ← mul_div_assoc, div_le_iff₀ (by positivity)]; nlinarith
  calc _ = h * (κ * ε') := by rw [hκ]; ring
    _ ≤ _ := mul_le_mul_of_nonneg_left h5 hh

/-- Entry 164, **Dahlquist's theorem** (consistency and zero-stability imply convergence): let the
explicit linear multistep method be consistent and zero-stable, `v` Lipschitz in space uniformly on
`[t₀, T]`, and `y` a solution of `y' = v t y` on `[t₀, T]` with continuous derivative. If the step
and the errors of the starting values tend to `0`, then the error tends to `0`, uniformly over all
nodes in `[t₀, T]`. (If `N < k - 1`, the condition on the starting values also concerns `y` beyond the node `N`.) -/
theorem dahlquist (hM : M.Consistent) (h0 : M.ZeroStable) {v : ℝ → E → E} {y : ℝ → E} {K : NNReal}
    {t₀ T : ℝ} (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hc : ContinuousOn (fun t => v t (y t)) (Icc t₀ T)) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ h, 0 ≤ h → h < δ → ∀ (N : ℕ) (u : ℕ → E), t₀ + N * h ≤ T → M.IsSol v t₀ h N u →
      (∀ j : Fin M.k, ‖y (t₀ + ((j : ℕ) : ℝ) * h) - u j‖ ≤ δ) →
      ∀ n ≤ N, ‖y (t₀ + n * h) - u n‖ ≤ ε := by
  rcases lt_or_ge T t₀ with hT | hT
  · refine ⟨1, one_pos, fun h hh _ N u hN => ?_⟩
    have : 0 ≤ (N : ℝ) * h := by positivity
    linarith
  obtain ⟨C, hC, hs⟩ := M.stability (E := E) h0 hM.pos K (sub_nonneg.2 hT)
  have hη : 0 < ε / (2 * (C + 1)) := by positivity
  obtain ⟨δ, hδ, hd⟩ := M.defect_small hM hy hc hη
  refine ⟨min δ (ε / (2 * (C + 1))), by positivity, fun h hh hlt N u hN hu hst n hn => ?_⟩
  have hle : ∀ m ≤ N, t₀ + (m : ℝ) * h ≤ T := fun m hm => by
    have : (m : ℝ) * h ≤ N * h := mul_le_mul_of_nonneg_right (by exact_mod_cast hm) hh
    linarith
  have := hs v t₀ h _ _ N u (fun n => y (t₀ + n * h)) hh hη.le hη.le (by linarith)
    (fun n hn => hv _ ⟨by have : 0 ≤ (n : ℝ) * h := by positivity
                          linarith, hle n hn.le⟩) hu
    (fun n hn => hd h hh (hlt.trans_le (min_le_left _ _)) n (hle _ hn))
    (fun j => (hst j).trans (min_le_right _ _)) n hn
  refine this.trans ?_
  rw [← two_mul, show C * (2 * (ε / (2 * (C + 1)))) = C * ε / (C + 1) by field_simp,
    div_le_iff₀ (by positivity)]
  nlinarith

/-- Entry 165: a zero-stable multistep method with local errors `≤ A h^(p+1)` and starting errors
`≤ A h^p` has global error `≤ C A h^p`, with `C` independent of the step. -/
theorem order (h0 : M.ZeroStable) (hk : 0 < M.k) {v : ℝ → E → E} {y : ℝ → E} {K : NNReal}
    {t₀ T : ℝ} (hT : t₀ ≤ T) (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t)) (p : ℕ) :
    ∃ C, 0 ≤ C ∧ ∀ A h, 0 ≤ A → 0 ≤ h → ∀ (N : ℕ) (u : ℕ → E), t₀ + N * h ≤ T →
      M.IsSol v t₀ h N u → (∀ n, n + M.k ≤ N → ‖M.defect v y t₀ h n‖ ≤ A * h ^ (p + 1)) →
      (∀ j : Fin M.k, ‖y (t₀ + ((j : ℕ) : ℝ) * h) - u j‖ ≤ A * h ^ p) →
      ∀ n ≤ N, ‖y (t₀ + n * h) - u n‖ ≤ C * A * h ^ p := by
  obtain ⟨C, hC, hs⟩ := M.stability (E := E) h0 hk K (sub_nonneg.2 hT)
  refine ⟨2 * C, by positivity, fun A h hA hh N u hN hu hd hst n hn => ?_⟩
  have hle : ∀ m ≤ N, t₀ + (m : ℝ) * h ≤ T := fun m hm => by
    have : (m : ℝ) * h ≤ N * h := mul_le_mul_of_nonneg_right (by exact_mod_cast hm) hh
    linarith
  have := hs v t₀ h (A * h ^ p) (A * h ^ p) N u (fun n => y (t₀ + n * h)) hh (by positivity)
    (by positivity) (by linarith)
    (fun n hn => hv _ ⟨by have : 0 ≤ (n : ℝ) * h := by positivity
                          linarith, hle n hn.le⟩) hu
    (fun n hn => (hd n hn).trans_eq (by ring)) hst n hn
  exact this.trans_eq (by ring)

end Stability

end Method

/-! ### Examples -/

open Method

/-- The **two-step Adams-Bashforth method** `uₙ₊₂ = uₙ₊₁ + h (3/2 vₙ₊₁ - 1/2 vₙ)`. -/
noncomputable def adamsBashforth2 : Method := ⟨2, ![0, 1], ![-1 / 2, 3 / 2]⟩

theorem adamsBashforth2_consistent : adamsBashforth2.Consistent := by
  constructor
  · change ∑ i : Fin 2, (![0, 1] : Fin 2 → ℝ) i = 1
    simp
  · change ∑ i : Fin 2, ((i : ℕ) : ℝ) * (![0, 1] : Fin 2 → ℝ) i +
      ∑ i : Fin 2, (![-1 / 2, 3 / 2] : Fin 2 → ℝ) i = ((2 : ℕ) : ℝ)
    simp [Fin.sum_univ_two]; norm_num

theorem adamsBashforth2_zeroStable : adamsBashforth2.ZeroStable := by
  intro u hu
  have h1 : ∀ n, u (n + 2) = u (n + 1) := fun n => by
    have : u (n + 2) = ∑ i : Fin 2, (![0, 1] : Fin 2 → ℝ) i * u (n + i) := hu n
    simpa [Fin.sum_univ_two] using this
  refine ⟨max |u 0| |u 1|, fun n => ?_⟩
  have h2 : ∀ n, u (n + 1) = u 1 := fun n => by
    induction n with
    | zero => rfl
    | succ n ih => rw [h1, ih]
  cases n with
  | zero => exact le_max_left _ _
  | succ n => rw [h2]; exact le_max_right _ _

section AB2

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The two-step Adams-Bashforth method written out. -/
theorem adamsBashforth2_isSol {v : ℝ → E → E} {t₀ h : ℝ} {N : ℕ} {u : ℕ → E} :
    adamsBashforth2.IsSol v t₀ h N u ↔ ∀ n, n + 2 ≤ N → u (n + 2) = u (n + 1) +
      h • ((3 / 2 : ℝ) • v (t₀ + (n + 1) * h) (u (n + 1)) - (1 / 2 : ℝ) • v (t₀ + n * h) (u n)) := by
  refine forall_congr' fun n => imp_congr_right fun _ => ?_
  have e : ∑ i : Fin 2, (![0, 1] : Fin 2 → ℝ) i • u (n + i) +
      h • ∑ i : Fin 2, (![-1 / 2, 3 / 2] : Fin 2 → ℝ) i • v (t₀ + ((n + i : ℕ) : ℝ) * h) (u (n + i)) =
      u (n + 1) + h • ((3 / 2 : ℝ) • v (t₀ + (n + 1) * h) (u (n + 1)) -
        (1 / 2 : ℝ) • v (t₀ + n * h) (u n)) := by
    simp [Fin.sum_univ_two]; module
  change u (n + 2) = ∑ i : Fin 2, (![0, 1] : Fin 2 → ℝ) i • u (n + i) +
      h • ∑ i : Fin 2, (![-1 / 2, 3 / 2] : Fin 2 → ℝ) i • v (t₀ + ((n + i : ℕ) : ℝ) * h) (u (n + i)) ↔
    _
  rw [e]

/-- Entry 165: the **two-step Adams-Bashforth method has order two**: if the solution `y` has
derivatives `y' = v(t, y)`, `y''`, `y'''` on `[t₀, T]` with `‖y'''‖ ≤ B`, and the starting values
have errors `≤ A h²`, the error at all nodes of `[t₀, T]` is `≤ C (A + 3 B) h²`, with `C`
independent of the step, the number of steps, `A`, `B` and the starting values. -/
theorem adamsBashforth2_order {v : ℝ → E → E} {y y₂ y₃ : ℝ → E} {K : NNReal} {t₀ T : ℝ} (hT : t₀ ≤ T)
    (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hy₂ : ∀ t ∈ Icc t₀ T, HasDerivWithinAt (fun t => v t (y t)) (y₂ t) (Icc t₀ T) t)
    (hy₃ : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y₂ (y₃ t) (Icc t₀ T) t) :
    ∃ C, 0 ≤ C ∧ ∀ A B h, 0 ≤ A → 0 ≤ B → (∀ t ∈ Icc t₀ T, ‖y₃ t‖ ≤ B) → 0 ≤ h →
      ∀ (N : ℕ) (u : ℕ → E), t₀ + N * h ≤ T → adamsBashforth2.IsSol v t₀ h N u →
      ‖y t₀ - u 0‖ ≤ A * h ^ 2 → ‖y (t₀ + h) - u 1‖ ≤ A * h ^ 2 →
      ∀ n ≤ N, ‖y (t₀ + n * h) - u n‖ ≤ C * (A + 3 * B) * h ^ 2 := by
  obtain ⟨C, hC, hC'⟩ := adamsBashforth2.order (y := y) adamsBashforth2_zeroStable
    (show 0 < 2 by norm_num) hT hv 2
  refine ⟨C, hC, fun A B h hA hB h3 hh N u hN hu s0 s1 n hn => ?_⟩
  have hA' : A * h ^ 2 ≤ (A + 3 * B) * h ^ 2 := by gcongr; linarith
  refine hC' (A + 3 * B) h (by positivity) hh N u hN hu (fun m hm => ?_) (fun j => ?_) n hn
  · have hm' : m + 2 ≤ N := hm
    set c := t₀ + (m : ℝ) * h with hc
    have hmh : 0 ≤ (m : ℝ) * h := by positivity
    have hend : c + 2 * h ≤ T := by
      have : ((m + 2 : ℕ) : ℝ) * h ≤ N * h := mul_le_mul_of_nonneg_right (by exact_mod_cast hm') hh
      push_cast at this; rw [hc]; linarith
    let d : ℕ → ℝ → E := fun i => match i with
      | 0 => y
      | 1 => fun t => v t (y t)
      | 2 => y₂
      | _ => y₃
    have hd : ∀ i < 3, ∀ t ∈ Icc t₀ T, HasDerivWithinAt (d i) (d (i + 1) t) (Icc t₀ T) t :=
      fun i hi t ht => by
      interval_cases i
      · exact hy t ht
      · exact hy₂ t ht
      · exact hy₃ t ht
    have t1 := Euler.taylor_chain 3 hd h3 (c := c) (by linarith) (c + h) ⟨by linarith, by linarith⟩
    have t2 := Euler.taylor_chain 3 hd h3 (c := c) (by linarith) (c + 2 * h)
      ⟨by linarith, by linarith⟩
    have t3 := Euler.taylor_chain 2 (d := fun i => d (i + 1)) (fun i hi => hd (i + 1) (by omega)) h3
      (c := c) (by linarith) (c + h) ⟨by linarith, by linarith⟩
    simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add,
      add_sub_cancel_left, pow_zero, pow_one, Nat.factorial, Nat.cast_one, d] at t1 t2 t3
    set R1 := y (c + h) - _ with hR1
    set R2 := y (c + 2 * h) - _ with hR2
    set R3 := v (c + h) (y (c + h)) - _ with hR3
    have e : adamsBashforth2.defect v y t₀ h m = R2 - R1 - ((3 / 2 : ℝ) * h) • R3 := by
      have e1 : adamsBashforth2.defect v y t₀ h m = y (t₀ + ((m + 2 : ℕ) : ℝ) * h) -
          (∑ i : Fin 2, (![0, 1] : Fin 2 → ℝ) i • y (t₀ + ((m + i : ℕ) : ℝ) * h) +
          h • ∑ i : Fin 2, (![-1 / 2, 3 / 2] : Fin 2 → ℝ) i •
            v (t₀ + ((m + i : ℕ) : ℝ) * h) (y (t₀ + ((m + i : ℕ) : ℝ) * h))) := rfl
      have n1 : t₀ + ((m : ℝ) + 1) * h = c + h := by rw [hc]; ring
      have n2 : t₀ + ((m : ℝ) + 2) * h = c + 2 * h := by rw [hc]; ring
      rw [e1, hR1, hR2, hR3]
      simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, Fin.val_zero,
        Fin.val_one, Nat.cast_add, Nat.cast_one, Nat.cast_ofNat, Nat.cast_zero, add_zero, n1, n2,
        ← hc]
      module
    rw [e]
    have q1 := norm_sub_le (R2 - R1) (((3 / 2 : ℝ) * h) • R3)
    have q2 := norm_sub_le R2 R1
    rw [norm_smul, Real.norm_of_nonneg (by positivity)] at q1
    have q3 := mul_le_mul_of_nonneg_left t3 (show 0 ≤ (3 / 2 : ℝ) * h by positivity)
    have q4 : 0 ≤ A * h ^ 3 := by positivity
    have q5 : 0 ≤ B * h ^ 3 := by positivity
    norm_num at t1 t2 q3 ⊢
    nlinarith
  · have hj : ∀ j : Fin 2, ‖y (t₀ + ((j : ℕ) : ℝ) * h) - u j‖ ≤ (A + 3 * B) * h ^ 2 := by
      intro j
      fin_cases j
      · simpa using s0.trans hA'
      · simpa using s1.trans hA'
    exact hj j

end AB2

/-- The consistent method `uₙ₊₂ = -4 uₙ₊₁ + 5 uₙ + h (4 vₙ₊₁ + 2 vₙ)`. -/
noncomputable def unstableMethod : Method := ⟨2, ![5, -4], ![2, 4]⟩

theorem unstableMethod_consistent : unstableMethod.Consistent := by
  constructor
  · change ∑ i : Fin 2, (![5, -4] : Fin 2 → ℝ) i = 1
    simp [Fin.sum_univ_two]; norm_num
  · change ∑ i : Fin 2, ((i : ℕ) : ℝ) * (![5, -4] : Fin 2 → ℝ) i +
      ∑ i : Fin 2, (![2, 4] : Fin 2 → ℝ) i = ((2 : ℕ) : ℝ)
    simp [Fin.sum_univ_two]

lemma unstable_seq (a : ℝ) (n : ℕ) : a * (1 - (-5) ^ (n + 2)) =
    ∑ i : Fin 2, (![5, -4] : Fin 2 → ℝ) i * (a * (1 - (-5) ^ (n + (i : ℕ)))) := by
  simp [Fin.sum_univ_two]; ring

lemma tendsto_five : Tendsto (fun n : ℕ => (1 / (n : ℝ)) / 6 * (5 ^ n - 1)) atTop atTop := by
  refine tendsto_atTop_mono' atTop (f₁ := fun n : ℕ => (n : ℝ) / 6) ?_
    (tendsto_natCast_atTop_atTop.atTop_div_const (by norm_num))
  filter_upwards [eventually_gt_atTop 0] with n hn
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  have h1 : (n : ℝ) ^ 2 + 1 ≤ 5 ^ n := by
    have : ∀ n : ℕ, n ^ 2 + 1 ≤ 5 ^ n := fun n => by
      induction n with
      | zero => simp
      | succ n ih => have h1 : n ≤ n ^ 2 := Nat.le_self_pow (by norm_num) n
                     rw [pow_succ 5]; nlinarith
    exact_mod_cast this n
  rw [div_mul_eq_mul_div, div_le_div_iff_of_pos_right (by norm_num), one_div, inv_mul_eq_div,
    le_div_iff₀ hn']
  nlinarith

lemma five_le (n : ℕ) : (5 : ℝ) ^ n - 1 ≤ |1 - (-5) ^ n| := by
  have h3 := abs_sub_abs_le_abs_sub ((-5 : ℝ) ^ n) 1
  rw [abs_sub_comm]
  simpa [abs_pow] using h3

/-- Entry 163: the method is **not zero-stable** (`-5` is a root of `ρ`). -/
theorem unstableMethod_not_zeroStable : ¬ unstableMethod.ZeroStable := by
  intro h
  obtain ⟨C, hC⟩ := h (fun n => 1 * (1 - (-5) ^ n)) fun n => unstable_seq 1 n
  have h1 : ∀ n : ℕ, (5 : ℝ) ^ n ≤ C + 1 := fun n => by
    have h2 : |1 * (1 - (-5 : ℝ) ^ n)| ≤ C := hC n
    rw [one_mul] at h2
    linarith [five_le n]
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (C + 1) (by norm_num : (1 : ℝ) < 5)
  linarith [h1 n]

/-- Entry 164: **a consistent method that does not converge.** For `y' = 0`, `y = 0` on `[0, 1]` and
the step `h = 1/N`, the starting values `0` and `h` tend to the exact ones, but the computed values
at `t = 1` are unbounded as `N → ∞`. -/
theorem unstableMethod_diverges : ∃ u : ℕ → ℕ → ℝ,
    (∀ N : ℕ, unstableMethod.IsSol (fun _ _ => (0 : ℝ)) 0 (1 / (N : ℝ)) N (u N)) ∧
    (∀ N : ℕ, u N 0 = 0 ∧ u N 1 = 1 / N) ∧ Tendsto (fun N => |u N N|) atTop atTop := by
  refine ⟨fun N n => (1 / (N : ℝ)) / 6 * (1 - (-5) ^ n), fun N n _ => ?_, fun N => ⟨by simp, by ring⟩,
    ?_⟩
  · have h1 := unstable_seq ((1 / (N : ℝ)) / 6) n
    have h2 : ∀ (S : ℝ) (b : Fin unstableMethod.k → ℝ),
        S + (1 / (N : ℝ)) • ∑ i : Fin unstableMethod.k, b i • (0 : ℝ) = S := by simp
    exact h1.trans (h2 _ unstableMethod.β).symm
  · refine tendsto_atTop_mono (fun n => ?_) tendsto_five
    rw [abs_mul, abs_of_nonneg (show (0 : ℝ) ≤ 1 / (n : ℝ) / 6 by positivity)]
    exact mul_le_mul_of_nonneg_left (five_le n) (by positivity)

end Undergrad.Multistep
