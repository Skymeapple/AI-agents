import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fin.Tuple.Basic

/-!
# The Crooks fluctuation theorem

A system with finitely many states is in contact with a heat bath at inverse temperature `β`. Its energy is `E 0` at the beginning and is changed by an
external protocol in `N` steps to `E N`. In the step `k → k + 1` the energy function is switched from `E k` to `E (k + 1)` at a fixed state (the work done
on the system is the change of the energy), then the state changes randomly with the transition matrix `M (k + 1)`, for which the Gibbs distribution of
`E (k + 1)` is stationary. In the reversed process the protocol is run backwards, with the time-reversed dynamics.
-/

set_option autoImplicit false

open Finset Real

namespace Thousand.Crooks

variable {S : Type*} [Fintype S]

/-- A driven system: inverse temperature, number of steps, energies, and the transition probabilities `M k x y` from `x` to `y` and `R k y x` from `y`
to `x` of the dynamics and of the reversed dynamics at the stage `k` of the protocol. The condition `reversible` is microscopic reversibility with respect
to the Gibbs distribution of `E k`; for `R = M` it is the detailed balance condition. -/
structure System (S : Type*) [Fintype S] where
  β : ℝ
  β_pos : 0 < β
  N : ℕ
  E : ℕ → S → ℝ
  M : ℕ → S → S → ℝ
  R : ℕ → S → S → ℝ
  M_nonneg : ∀ k x y, 0 ≤ M k x y
  M_sum : ∀ k x, ∑ y, M k x y = 1
  R_nonneg : ∀ k x y, 0 ≤ R k x y
  R_sum : ∀ k x, ∑ y, R k x y = 1
  reversible : ∀ k x y, exp (-β * E k x) * M k x y = exp (-β * E k y) * R k y x

namespace System

variable (s : System S)

/-- The partition function. -/
noncomputable def Z (k : ℕ) : ℝ := ∑ x, exp (-s.β * s.E k x)

/-- The free energy `F = -β⁻¹ log Z`. -/
noncomputable def F (k : ℕ) : ℝ := -(log (s.Z k)) / s.β

/-- The Gibbs distribution. -/
noncomputable def gibbs (k : ℕ) (x : S) : ℝ := exp (-s.β * s.E k x) / s.Z k

/-- The probability of the path `x` in the forward process, which starts in equilibrium for `E 0`. -/
noncomputable def forward (x : Fin (s.N + 1) → S) : ℝ := s.gibbs 0 (x 0) * ∏ k : Fin s.N, s.M (k + 1) (x k.castSucc) (x k.succ)

/-- The work done on the system along the path `x` in the forward process. -/
def work (x : Fin (s.N + 1) → S) : ℝ := ∑ k : Fin s.N, (s.E (k + 1) (x k.castSucc) - s.E k (x k.castSucc))

/-- The probability of the path `y` in the reversed process, which starts in equilibrium for `E N`: in the step `j → j + 1` the state changes with the
reversed dynamics at the stage `N - j`, then the energy is switched from `E (N - j)` to `E (N - j - 1)`. -/
noncomputable def backward (y : Fin (s.N + 1) → S) : ℝ := s.gibbs s.N (y 0) * ∏ j : Fin s.N, s.R (s.N - j) (y j.castSucc) (y j.succ)

/-- The work done on the system along the path `y` in the reversed process. -/
def backwardWork (y : Fin (s.N + 1) → S) : ℝ := ∑ j : Fin s.N, (s.E (s.N - j - 1) (y j.succ) - s.E (s.N - j) (y j.succ))

/-- The probability that the work in the forward process is `w`. -/
noncomputable def probForward (w : ℝ) : ℝ := by classical exact ∑ x with s.work x = w, s.forward x

/-- The probability that the work in the reversed process is `w`. -/
noncomputable def probBackward (w : ℝ) : ℝ := by classical exact ∑ y with s.backwardWork y = w, s.backward y

theorem Z_pos [Nonempty S] (k : ℕ) : 0 < s.Z k := sum_pos (fun _ _ => exp_pos _) univ_nonempty

theorem sum_gibbs [Nonempty S] (k : ℕ) : ∑ x, s.gibbs k x = 1 := by
  simp only [gibbs, ← sum_div]; exact div_self (s.Z_pos k).ne'

/-- The path probabilities of a Markov chain add up to the initial mass. -/
theorem sum_paths (n : ℕ) : ∀ (p : S → ℝ) (Q : ℕ → S → S → ℝ), (∀ k x, ∑ y, Q k x y = 1) →
    ∑ x : Fin (n + 1) → S, p (x 0) * ∏ k : Fin n, Q k (x k.castSucc) (x k.succ) = ∑ x, p x := by
  induction n with
  | zero =>
    intro p Q _
    simp only [univ_eq_empty, prod_empty, mul_one]
    exact Fintype.sum_equiv (Equiv.funUnique (Fin 1) S) _ _ fun x => rfl
  | succ n ih =>
    intro p Q hQ
    have h1 : ∑ x : Fin (n + 2) → S, p (x 0) * ∏ k : Fin (n + 1), Q k (x k.castSucc) (x k.succ) =
        ∑ z : S × (Fin (n + 1) → S), p z.1 * (Q 0 z.1 (z.2 0) * ∏ k : Fin n, Q (k + 1) (z.2 k.castSucc) (z.2 k.succ)) := by
      refine (Fintype.sum_equiv (Fin.consEquiv fun _ => S) _ _ fun z => ?_).symm
      rw [Fin.prod_univ_succ]
      rfl
    rw [h1, Fintype.sum_prod_type]
    refine sum_congr rfl fun a _ => ?_
    dsimp only
    rw [← mul_sum, ih (fun y => Q 0 a y) (fun k => Q (k + 1)) fun k => hQ (k + 1), hQ, mul_one]

theorem sum_forward [Nonempty S] : ∑ x, s.forward x = 1 := by
  rw [← s.sum_gibbs 0]; exact sum_paths s.N (s.gibbs 0) (fun k => s.M (k + 1)) fun k => s.M_sum _

theorem sum_backward [Nonempty S] : ∑ x, s.backward x = 1 := by
  rw [← s.sum_gibbs s.N]; exact sum_paths s.N (s.gibbs s.N) (fun k => s.R (s.N - k)) fun k => s.R_sum _

theorem forward_nonneg [Nonempty S] (x : Fin (s.N + 1) → S) : 0 ≤ s.forward x :=
  mul_nonneg (div_nonneg (exp_pos _).le (s.Z_pos 0).le) (prod_nonneg fun _ _ => s.M_nonneg _ _ _)

theorem backward_nonneg [Nonempty S] (x : Fin (s.N + 1) → S) : 0 ≤ s.backward x :=
  mul_nonneg (div_nonneg (exp_pos _).le (s.Z_pos _).le) (prod_nonneg fun _ _ => s.R_nonneg _ _ _)

/-- The reversed path has the opposite work. -/
theorem backwardWork_rev (x : Fin (s.N + 1) → S) : s.backwardWork (x ∘ Fin.rev) = -s.work x := by
  rw [backwardWork, work, ← sum_neg_distrib]
  refine Fintype.sum_equiv Fin.revPerm _ _ fun j => ?_
  have h2 : s.N - (j : ℕ) = (Fin.rev j : ℕ) + 1 := by rw [Fin.val_rev]; omega
  simp only [Function.comp_apply, Fin.revPerm_apply, Fin.rev_succ, h2, Nat.add_sub_cancel]
  ring

theorem alg {e₀ X e₁ W Z₀ Z₁ R : ℝ} (h₀ : Z₀ ≠ 0) (h₁ : Z₁ ≠ 0) (h : e₀ * X = e₁ * W) : e₀ / Z₀ * (X * R) = e₁ / Z₁ * R * (W * (Z₁ / Z₀)) := by
  field_simp; linear_combination R * h

/-- The ratio of the probabilities of a path and of the reversed path. -/
theorem forward_eq [Nonempty S] (x : Fin (s.N + 1) → S) :
    s.forward x = s.backward (x ∘ Fin.rev) * exp (s.β * (s.work x - (s.F s.N - s.F 0))) := by
  have h1 : ∏ j : Fin s.N, s.R (s.N - j) ((x ∘ Fin.rev) j.castSucc) ((x ∘ Fin.rev) j.succ) = ∏ k : Fin s.N, s.R (k + 1) (x k.succ) (x k.castSucc) := by
    refine Fintype.prod_equiv Fin.revPerm _ _ fun j => ?_
    have h2 : s.N - (j : ℕ) = (Fin.rev j : ℕ) + 1 := by rw [Fin.val_rev]; omega
    simp only [Function.comp_apply, Fin.revPerm_apply, Fin.rev_succ, Fin.rev_castSucc, h2]
  have h2 (k : Fin s.N) : s.M (k + 1) (x k.castSucc) (x k.succ) =
      exp (-s.β * (s.E (k + 1) (x k.succ) - s.E (k + 1) (x k.castSucc))) * s.R (k + 1) (x k.succ) (x k.castSucc) := by
    have h3 := s.reversible (k + 1) (x k.castSucc) (x k.succ)
    rw [mul_sub, exp_sub, div_mul_eq_mul_div, ← h3, mul_div_cancel_left₀ _ (exp_pos _).ne']
  -- the telescoping sum
  have h3 : ∑ k : Fin s.N, (s.E (k + 1) (x k.succ) - s.E k (x k.castSucc)) = s.E s.N (x (Fin.last _)) - s.E 0 (x 0) := by
    have h4 := Fin.sum_univ_castSucc fun i : Fin (s.N + 1) => s.E i (x i)
    have h5 := Fin.sum_univ_succ fun i : Fin (s.N + 1) => s.E i (x i)
    simp only [Fin.val_succ, Fin.val_castSucc, Fin.val_last, Fin.val_zero] at h4 h5
    rw [sum_sub_distrib]; linarith
  have h4 : ∑ k : Fin s.N, (s.E (k + 1) (x k.succ) - s.E (k + 1) (x k.castSucc)) = s.E s.N (x (Fin.last _)) - s.E 0 (x 0) - s.work x := by
    rw [← h3, work, ← sum_sub_distrib]; exact sum_congr rfl fun k _ => by ring
  have hF : exp (-(s.β * (s.F s.N - s.F 0))) = s.Z s.N / s.Z 0 := by
    have : -(s.β * (s.F s.N - s.F 0)) = log (s.Z s.N) - log (s.Z 0) := by
      have := s.β_pos.ne'
      simp only [F]; field_simp; ring
    rw [this, exp_sub, exp_log (s.Z_pos _), exp_log (s.Z_pos _)]
  have hZ := (s.Z_pos s.N).ne'
  have hZ0 := (s.Z_pos 0).ne'
  rw [forward, backward, h1, prod_congr rfl fun k _ => h2 k, prod_mul_distrib, ← exp_sum, ← mul_sum, h4, mul_sub s.β, sub_eq_add_neg (s.β * s.work x), exp_add, hF]
  simp only [gibbs, Function.comp_apply, Fin.rev_zero]
  have h6 : exp (-s.β * s.E 0 (x 0)) * exp (-s.β * (s.E s.N (x (Fin.last _)) - s.E 0 (x 0) - s.work x)) =
      exp (-s.β * s.E s.N (x (Fin.last _))) * exp (s.β * s.work x) := by
    rw [← exp_add, ← exp_add]; congr 1; ring
  exact alg hZ0 hZ h6

/-- Q5187911, **Crooks fluctuation theorem**: let a system with finitely many states be driven by a protocol in discrete time, starting in thermal
equilibrium, with microscopically reversible dynamics. The probability that the work in the forward process is `w` and the probability that the work in the
reversed process is `-w` satisfy `P_F(W = w) = P_R(W = -w) exp (β (w - ΔF))`, where `ΔF` is the difference of the free energies. (Consequently
Jarzynski's equality holds: the mean of `exp (-β W)` is `exp (-β ΔF)`.) -/
theorem crooks [Nonempty S] : (∀ w, s.probForward w = s.probBackward (-w) * exp (s.β * (w - (s.F s.N - s.F 0)))) ∧
    ∑ x, s.forward x * exp (-s.β * s.work x) = exp (-s.β * (s.F s.N - s.F 0)) := by
  classical
  have hinv : Function.Involutive fun x : Fin (s.N + 1) → S => x ∘ Fin.rev := fun x => by funext i; simp
  constructor
  · intro w
    simp only [probForward, probBackward, sum_mul]
    refine sum_bij (fun x _ => x ∘ Fin.rev) (fun x hx => ?_) (fun x _ y _ h => hinv.injective h) (fun y hy => ⟨y ∘ Fin.rev, ?_, hinv y⟩) fun x hx => ?_
    · rw [mem_filter] at hx ⊢
      exact ⟨mem_univ _, by rw [backwardWork_rev, hx.2]⟩
    · rw [mem_filter] at hy ⊢
      refine ⟨mem_univ _, ?_⟩
      have := s.backwardWork_rev (y ∘ Fin.rev)
      rw [show (y ∘ Fin.rev) ∘ Fin.rev = y from hinv y, hy.2] at this
      linarith
    · rw [mem_filter] at hx
      rw [s.forward_eq x, hx.2]
  · have h1 (x : Fin (s.N + 1) → S) : s.forward x * exp (-s.β * s.work x) = s.backward (x ∘ Fin.rev) * exp (-s.β * (s.F s.N - s.F 0)) := by
      rw [s.forward_eq x, mul_assoc, ← exp_add]; congr 2; ring
    simp only [h1, ← sum_mul]
    rw [Fintype.sum_equiv hinv.toPerm (fun x => s.backward (x ∘ Fin.rev)) s.backward fun x => rfl, s.sum_backward, one_mul]

end System

/-- The conditions can be met for all energies: the heat bath dynamics, in which the next state is drawn from the Gibbs distribution. -/
noncomputable def heatBath [Nonempty S] (β : ℝ) (hβ : 0 < β) (N : ℕ) (E : ℕ → S → ℝ) : System S where
  β := β
  β_pos := hβ
  N := N
  E := E
  M := fun k _ y => exp (-β * E k y) / ∑ z, exp (-β * E k z)
  R := fun k _ y => exp (-β * E k y) / ∑ z, exp (-β * E k z)
  M_nonneg := fun _ _ _ => div_nonneg (exp_pos _).le (sum_nonneg fun _ _ => (exp_pos _).le)
  R_nonneg := fun _ _ _ => div_nonneg (exp_pos _).le (sum_nonneg fun _ _ => (exp_pos _).le)
  M_sum := fun k _ => by rw [← sum_div]; exact div_self (sum_pos (fun _ _ => exp_pos _) univ_nonempty).ne'
  R_sum := fun k _ => by rw [← sum_div]; exact div_self (sum_pos (fun _ _ => exp_pos _) univ_nonempty).ne'
  reversible := fun k x y => by ring

end Thousand.Crooks
