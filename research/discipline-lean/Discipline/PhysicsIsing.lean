import Mathlib

/-! # The one-dimensional Ising model -/

namespace Discipline.Ising

open Real Finset Filter Topology Matrix

/-- The value `±1` of a spin. -/
def spin (s : Bool) : ℝ := if s then 1 else -1

/-- Energy of a configuration of the periodic chain of `n + 1` spins (site `n + 1` is site `0`), with
coupling `J` and external field `h`. -/
def energy (J h : ℝ) (n : ℕ) (σ : Fin (n + 1) → Bool) : ℝ :=
  -J * ∑ i, spin (σ i) * spin (σ (i + 1)) - h * ∑ i, spin (σ i)

/-- Partition function of the periodic chain of `n + 1` spins at inverse temperature `β`. -/
noncomputable def Z (J h β : ℝ) (n : ℕ) : ℝ :=
  ∑ σ : Fin (n + 1) → Bool, exp (-β * energy J h n σ)

/-- The transfer matrix. -/
noncomputable def transfer (J h β : ℝ) : Matrix Bool Bool ℝ :=
  fun s t => exp (β * (J * (spin s * spin t) + h * (spin s + spin t) / 2))

/-- Entries of a power of a matrix as a sum over paths. -/
theorem pow_apply (T : Matrix Bool Bool ℝ) (n : ℕ) (a b : Bool) :
    (T ^ (n + 1)) a b = ∑ σ : Fin n → Bool, ∏ i : Fin (n + 1),
      T ((Fin.cons a σ : Fin (n + 1) → Bool) i) ((Fin.snoc σ b : Fin (n + 1) → Bool) i) := by
  induction n generalizing a with
  | zero => simp [Fin.snoc]
  | succ n ih =>
    rw [pow_succ', Matrix.mul_apply, ← (Fin.consEquiv fun _ : Fin (n + 1) => Bool).sum_comp,
      Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [ih, Finset.mul_sum]
    refine Finset.sum_congr rfl fun σ _ => ?_
    conv_rhs => rw [Fin.prod_univ_succ]
    congr 1
    refine Finset.prod_congr rfl fun i _ => ?_
    simp only [Fin.consEquiv, Equiv.coe_fn_mk, Fin.cons_succ]
    rw [← Fin.cons_snoc_eq_snoc_cons, Fin.cons_succ]

theorem trace_pow (T : Matrix Bool Bool ℝ) (n : ℕ) :
    (T ^ (n + 1)).trace = ∑ σ : Fin (n + 1) → Bool, ∏ i, T (σ i) (σ (i + 1)) := by
  rw [← (Fin.consEquiv fun _ : Fin (n + 1) => Bool).sum_comp, Fintype.sum_prod_type, trace]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [diag_apply, pow_apply]
  refine Finset.sum_congr rfl fun σ _ => Finset.prod_congr rfl fun i _ => ?_
  simp only [Fin.consEquiv, Equiv.coe_fn_mk]
  congr 1
  refine Fin.lastCases ?_ (fun j => ?_) i
  · simp
  · rw [Fin.snoc_castSucc, Fin.coeSucc_eq_succ, Fin.cons_succ]

/-- Entry 15, **transfer matrix**: the partition function of the periodic chain of `N = n + 1` spins is
the trace of the `N`-th power of the transfer matrix. -/
theorem Z_eq_trace (J h β : ℝ) (n : ℕ) : Z J h β n = (transfer J h β ^ (n + 1)).trace := by
  rw [trace_pow, Z]
  refine Finset.sum_congr rfl fun σ _ => ?_
  simp only [transfer]
  rw [← exp_sum]
  congr 1
  have hshift : ∑ i, spin (σ (i + 1)) = ∑ i, spin (σ i) :=
    Equiv.sum_comp (Equiv.addRight (1 : Fin (n + 1))) fun i => spin (σ i)
  have : ∀ i, β * (J * (spin (σ i) * spin (σ (i + 1))) + h * (spin (σ i) + spin (σ (i + 1))) / 2) =
      β * J * (spin (σ i) * spin (σ (i + 1))) + β * h / 2 * (spin (σ i) + spin (σ (i + 1))) :=
    fun i => by ring
  simp only [this, sum_add_distrib, ← mul_sum, hshift, energy]
  ring

/-- The larger eigenvalue of the transfer matrix. -/
noncomputable def lamPlus (J h β : ℝ) : ℝ :=
  exp (β * J) * cosh (β * h) + √(exp (β * J) ^ 2 * sinh (β * h) ^ 2 + exp (-(β * J)) ^ 2)

/-- The smaller eigenvalue of the transfer matrix. -/
noncomputable def lamMinus (J h β : ℝ) : ℝ :=
  exp (β * J) * cosh (β * h) - √(exp (β * J) ^ 2 * sinh (β * h) ^ 2 + exp (-(β * J)) ^ 2)

theorem disc_pos (J h β : ℝ) : 0 < exp (β * J) ^ 2 * sinh (β * h) ^ 2 + exp (-(β * J)) ^ 2 := by
  positivity

/-- The powers of a symmetric-type `2 × 2` matrix have trace `a ^ n + b ^ n`, for the roots `a`, `b` of
its characteristic polynomial. -/
theorem trace_pow_eq {T : Matrix Bool Bool ℝ} {a b : ℝ} (hs : a + b = T.trace)
    (hp : a * b = T.det) (n : ℕ) : (T ^ n).trace = a ^ n + b ^ n := by
  have hT : T.trace = T true true + T false false := by simp [trace]
  have hdet : T.det = T true true * T false false - T true false * T false true := by
    have := Matrix.det_submatrix_equiv_self finTwoEquiv T
    rw [← this, det_fin_two]; simp [finTwoEquiv]; ring
  have hCH : T ^ 2 = (a + b) • T - (a * b) • (1 : Matrix Bool Bool ℝ) := by
    rw [hs, hp, hT, hdet]
    ext i j
    rw [pow_two, Matrix.mul_apply]
    cases i <;> cases j <;> simp <;> ring
  induction n using Nat.twoStepInduction with
  | zero => simp; norm_num
  | one => simpa using hs.symm
  | more n h1 h2 =>
    rw [pow_add, hCH, Matrix.mul_sub, Matrix.mul_smul, Matrix.mul_smul, mul_one, ← pow_succ, trace_sub,
      trace_smul, trace_smul, h1, h2]
    simp only [smul_eq_mul]; ring

/-- Entry 15, **partition function of the periodic Ising chain**: `Z_N = λ₊ ^ N + λ₋ ^ N` for the chain
of `N = n + 1` spins, where
`λ± = e^{βJ} cosh(βh) ± √(e^{2βJ} sinh²(βh) + e^{-2βJ})`. -/
theorem Z_eq (J h β : ℝ) (n : ℕ) :
    Z J h β n = lamPlus J h β ^ (n + 1) + lamMinus J h β ^ (n + 1) := by
  rw [Z_eq_trace]
  have e1 : transfer J h β true true = exp (β * J) * exp (β * h) := by
    rw [transfer, ← exp_add]; congr 1; simp [spin]; ring
  have e2 : transfer J h β false false = exp (β * J) * exp (-(β * h)) := by
    rw [transfer, ← exp_add]; congr 1; simp [spin]; ring
  have e3 : transfer J h β true false = exp (-(β * J)) := by
    rw [transfer]; congr 1; simp [spin]
  have e4 : transfer J h β false true = exp (-(β * J)) := by
    rw [transfer]; congr 1; simp [spin]
  have hx : exp (β * h) * exp (-(β * h)) = 1 := by rw [← exp_add]; simp
  apply trace_pow_eq
  · rw [trace, Fintype.sum_bool, diag_apply, diag_apply, e1, e2, lamPlus, lamMinus, cosh_eq]; ring
  · have hdet : (transfer J h β).det = transfer J h β true true * transfer J h β false false -
        transfer J h β true false * transfer J h β false true := by
      have := Matrix.det_submatrix_equiv_self finTwoEquiv (transfer J h β)
      rw [← this, det_fin_two]; simp [finTwoEquiv]; ring
    rw [hdet, e1, e2, e3, e4, lamPlus, lamMinus, ← sq_sub_sq, sq_sqrt (disc_pos J h β).le, mul_pow,
      cosh_sq]
    linear_combination (-(exp (β * J) ^ 2)) * hx

theorem abs_lamMinus_lt (J h β : ℝ) : |lamMinus J h β| < lamPlus J h β := by
  have h1 : 0 < exp (β * J) * cosh (β * h) := mul_pos (exp_pos _) (cosh_pos _)
  have h2 := sqrt_pos.2 (disc_pos J h β)
  rw [lamMinus, lamPlus, abs_lt]; constructor <;> linarith

theorem lamPlus_pos (J h β : ℝ) : 0 < lamPlus J h β := (abs_nonneg _).trans_lt (abs_lamMinus_lt J h β)

/-- The free energy per site of the infinite chain at temperature `T` (Boltzmann's constant is `1`) in
the field `h`. -/
noncomputable def freeEnergy (J T h : ℝ) : ℝ := -T * log (lamPlus J h (1 / T))

/-- Entry 15, **thermodynamic limit**: the free energy per site `-T log Z_N / N` of the periodic chain of
`N = n + 1` spins converges to `-T log λ₊`. -/
theorem tendsto_freeEnergy (J T h : ℝ) :
    Tendsto (fun n : ℕ => -T * (log (Z J h (1 / T) n) / (n + 1 : ℕ))) atTop (𝓝 (freeEnergy J T h)) := by
  refine Tendsto.const_mul _ ?_
  set a := lamPlus J h (1 / T)
  set b := lamMinus J h (1 / T)
  have ha : 0 < a := lamPlus_pos _ _ _
  have hr : |b / a| < 1 := by
    rw [abs_div, abs_of_pos ha, div_lt_one ha]; exact abs_lamMinus_lt _ _ _
  have hpow : Tendsto (fun n : ℕ => (b / a) ^ (n + 1)) atTop (𝓝 0) :=
    (tendsto_pow_atTop_nhds_zero_of_abs_lt_one hr).comp (tendsto_add_atTop_nat 1)
  have h1 : Tendsto (fun n : ℕ => log (1 + (b / a) ^ (n + 1)) / ((n + 1 : ℕ) : ℝ)) atTop (𝓝 0) := by
    have h2 : Tendsto (fun n : ℕ => log (1 + (b / a) ^ (n + 1))) atTop (𝓝 (log (1 + 0))) :=
      (tendsto_const_nhds.add hpow).log (by norm_num)
    exact h2.div_atTop (tendsto_natCast_atTop_atTop.comp (tendsto_add_atTop_nat 1))
  have h3 : ∀ n : ℕ, log (Z J h (1 / T) n) / (n + 1 : ℕ) =
      log a + log (1 + (b / a) ^ (n + 1)) / ((n + 1 : ℕ) : ℝ) := fun n => by
    have hlt : |(b / a) ^ (n + 1)| < 1 := by
      rw [abs_pow]; exact pow_lt_one₀ (abs_nonneg _) hr (Nat.succ_ne_zero n)
    have hpos : 0 < 1 + (b / a) ^ (n + 1) := by linarith [(abs_lt.1 hlt).1]
    have : Z J h (1 / T) n = a ^ (n + 1) * (1 + (b / a) ^ (n + 1)) := by
      rw [Z_eq, div_pow]; field_simp; rfl
    rw [this, log_mul (by positivity) hpos.ne', log_pow]
    have : ((n + 1 : ℕ) : ℝ) ≠ 0 := by positivity
    field_simp
  simp only [h3]
  simpa using h1.const_add (log a)

/-- Entry 15, **no phase transition at positive temperature**: the free energy per site of the infinite
chain is a smooth function, and even an analytic one, of temperature and field on `T > 0`. -/
theorem freeEnergy_analytic (J : ℝ) :
    AnalyticOnNhd ℝ (fun p : ℝ × ℝ => freeEnergy J p.1 p.2) {p | 0 < p.1} ∧
      ContDiffOn ℝ (⊤ : ℕ∞) (fun p : ℝ × ℝ => freeEnergy J p.1 p.2) {p | 0 < p.1} := by
  have h : AnalyticOnNhd ℝ (fun p : ℝ × ℝ => freeEnergy J p.1 p.2) {p | 0 < p.1} := by
    intro p hp
    have hT : p.1 ≠ 0 := ne_of_gt hp
    have hβ : AnalyticAt ℝ (fun p : ℝ × ℝ => 1 / p.1) p := analyticAt_const.div analyticAt_fst hT
    have hJ := hβ.mul (analyticAt_const (v := J))
    have hh : AnalyticAt ℝ (fun p : ℝ × ℝ => 1 / p.1 * p.2) p := hβ.mul analyticAt_snd
    have hsinh : AnalyticAt ℝ (fun p : ℝ × ℝ => sinh (1 / p.1 * p.2)) p :=
      (analyticAt_sinh).comp hh
    have hcosh : AnalyticAt ℝ (fun p : ℝ × ℝ => cosh (1 / p.1 * p.2)) p :=
      (analyticAt_cosh).comp hh
    have hd := ((hJ.rexp.pow 2).mul (hsinh.pow 2)).add (hJ.neg.rexp.pow 2)
    have hs : AnalyticAt ℝ (fun p : ℝ × ℝ => √(exp (1 / p.1 * J) ^ 2 * sinh (1 / p.1 * p.2) ^ 2 +
        exp (-(1 / p.1 * J)) ^ 2)) p :=
      AnalyticAt.comp (g := fun x => √x) (f := fun p : ℝ × ℝ =>
          exp (1 / p.1 * J) ^ 2 * sinh (1 / p.1 * p.2) ^ 2 + exp (-(1 / p.1 * J)) ^ 2)
        (contDiffAt_sqrt (disc_pos J p.2 (1 / p.1)).ne').analyticAt hd
    have hlam : AnalyticAt ℝ (fun p : ℝ × ℝ => lamPlus J p.2 (1 / p.1)) p :=
      (hJ.rexp.mul hcosh).add hs
    have hl := AnalyticAt.comp (g := log) (f := fun p : ℝ × ℝ => lamPlus J p.2 (1 / p.1))
      (analyticAt_log (lamPlus_pos J p.2 (1 / p.1))) hlam
    exact analyticAt_fst.neg.mul hl
  exact ⟨h, h.contDiffOn (isOpen_lt continuous_const continuous_fst).uniqueDiffOn⟩

end Discipline.Ising
