# Candidate 65e5c7e7bdad: phi * omega + 2 >= rad - 2 * tau + 5  (n >= 2)

**Status:** proved_from_known  
**Holds:** for every n >= 2 (Lean 4 proof, checked by the kernel)  
**Proposed by:** repair (repair of 2e2fd8ef800b)

Proposer's rationale: true but loose by 3; tightened by that slack

## Evidence by level

- **L2 refutation search:** no counterexample on 4,999 values; bound attained 669 times (first: [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]).
- **L3 Lean 4:** `proved_general` by Lean 4 + Mathlib, from the fact library (36.0 s).
- **L4 numerics:** no counterexample for n <= 1,000,000; bound attained 78,498 times, **exactly on the primes**. extreme lhs/rhs in the last decade is -9638.578313: sharp for small n only, room to improve.

  | decade | extreme lhs/rhs |
  | --- | --- |
  | [1, 9] | -6.0 |
  | [10, 99] | -34.0 |
  | [100, 999] | -650.0 |
  | [1000, 9999] | -8194.0 |
  | [10000, 99999] | -90114.0 |
  | [100000, 999999] | -935714.0 |
  | [1000000, 1000000] | -9638.578313 |

- **L5 replication:** independent trial-division implementation agrees on 1,999 consecutive and 300 random values.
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
theorem conj_65e5c7e7bdad (n : ℕ) (hn : 2 ≤ n) : ((((mphi n : Nat) : Int) * ((momega n : Nat) : Int)) + (2 : Int)) ≥ ((((mrad n : Nat) : Int) - ((2 : Int) * ((mtau n : Nat) : Int))) + (5 : Int)) := by
  have h2 : 2 ≤ n := by omega
  have f_tau_pos := tau_pos n (by omega)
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
  have f_phi_omega_succ := phi_omega_succ n
  have f_rad_mul_omega_pow := rad_mul_omega_pow n
  have f_tau_rad := tau_rad n (by omega)
  have f_sigma_rad := sigma_rad n (by omega)
  have f_phi_rad_omega := phi_rad_omega n h2
  have f_rad_phi_omega := rad_phi_omega n h2
  zify at *
  first | nlinarith | linarith | positivity
#print axioms conj_65e5c7e7bdad
```
