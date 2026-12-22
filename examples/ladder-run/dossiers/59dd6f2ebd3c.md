# Candidate 59dd6f2ebd3c: 3 * n * 2**omega - 3 * phi * omega > 3 * omega * rad + 2  (n >= 1)

**Status:** proved_from_known  
**Holds:** for every n >= 1 (Lean 4 proof, checked by the kernel)  
**Proposed by:** repair (repair of fbc979bf9048)

Proposer's rationale: true but loose by 2; tightened by that slack

## Evidence by level

- **L2 refutation search:** no counterexample on 5,000 values; bound attained 670 times (first: [1, 2, 3, 5, 7, 11, 13, 17, 19, 23]).
- **L3 Lean 4:** `proved_general` by Lean 4 + Mathlib, from the fact library (5.2 s).
- **L4 numerics:** no counterexample for n <= 1,000,000; bound attained 78,499 times, **exactly on the primes and 1**. extreme lhs/rhs in the last decade is 154838.709677: sharp for small n only, room to improve.

  | decade | extreme lhs/rhs |
  | --- | --- |
  | [1, 9] | 1.043478 |
  | [10, 99] | 1.003413 |
  | [100, 999] | 1.000334 |
  | [1000, 9999] | 1.000033 |
  | [10000, 99999] | 1.000003 |
  | [100000, 999999] | 1.0 |
  | [1000000, 1000000] | 154838.709677 |

- **L5 replication:** independent trial-division implementation agrees on 2,000 consecutive and 300 random values.
- **L5 literature:** no match in the local catalogue (this does not establish novelty).
- **L5 experiments:** not applicable: a statement about integers, checked by computation and proof.

## Not checked

- Novelty against the literature: the local catalogue is small. Search OEIS, MathSciNet/zbMATH and arXiv.
- Truth beyond the computed range, unless L3 reports proved_general.
- Whether the statement is an easy consequence of known results (e.g. a sum or product of catalogue inequalities).
- Significance: no automated check measures whether a result matters.

## Lean source

```lean
import LadderProofs.Facts
open Ladder
set_option linter.unusedSimpArgs false

set_option maxHeartbeats 400000 in
theorem conj_59dd6f2ebd3c (n : ℕ) (hn : 1 ≤ n) : ((((3 : Int) * (n : Int)) * ((2 : Int) ^ (momega n))) - (((3 : Int) * ((mphi n : Nat) : Int)) * ((momega n : Nat) : Int))) > ((((3 : Int) * ((momega n : Nat) : Int)) * ((mrad n : Nat) : Int)) + (2 : Int)) := by
  rcases Nat.lt_or_ge n 2 with h2 | h2
  · interval_cases n <;> simp [mtau, msigma, mphi, momega, mrad] <;> norm_num
  · have f_tau_pos := tau_pos n (by omega)
    have f_tau_le := tau_le n
    have f_tau_two := tau_two n h2
    have f_sigma_ge := sigma_ge n (by omega)
    have f_sigma_le := sigma_le n
    have f_phi_pos := phi_pos n (by omega)
    have f_phi_lt := phi_lt n h2
    have f_phi_le := phi_le n
    have f_omega_pos := omega_pos n h2
    have f_omega_lt_pow := omega_lt_pow n
    have f_pow_omega_le_rad := pow_omega_le_rad n
    have f_rad_le := rad_le n (by omega)
    have f_pow_omega_le_tau := pow_omega_le_tau n (by omega)
    have f_phi_pow_omega := phi_pow_omega n (by omega)
    have f_omega_two_mul := omega_two_mul n
    have f_phi_rad := phi_rad n h2
    have f_rad_pow_omega := rad_pow_omega n
    have f_sigma_le_half := sigma_le_half n (by omega)
    zify at *
    first | nlinarith | linarith | positivity
#print axioms conj_59dd6f2ebd3c
```
