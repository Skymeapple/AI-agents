# Candidate fbc4fc5c02bb: omega * omega - 1 <= 3 * omega * rad - 6  (n >= 3)

**Status:** proved_from_known  
**Holds:** for every n >= 3 (Lean 4 proof, checked by the kernel)  
**Proposed by:** repair (repair of 76d760578db5)

Proposer's rationale: true but loose by 5; tightened by that slack

## Evidence by level

- **L2 refutation search:** no counterexample on 4,998 values; bound attained 11 times (first: [4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048]).
- **L3 Lean 4:** `proved_general` by Lean 4 + Mathlib, from the fact library (28.2 s).
- **L4 numerics:** no counterexample for n <= 1,000,000; bound attained 18 times, **exactly on the powers of 2**. extreme lhs/rhs in the last decade is 0.055556: sharp for small n only, room to improve.

  | decade | extreme lhs/rhs |
  | --- | --- |
  | [1, 9] | 0.1 |
  | [10, 99] | 0.1 |
  | [100, 999] | 0.1 |
  | [1000, 9999] | 0.1 |
  | [10000, 99999] | 0.1 |
  | [100000, 999999] | 0.1 |
  | [1000000, 1000000] | 0.055556 |

- **L5 replication:** independent trial-division implementation agrees on 1,998 consecutive and 300 random values.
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
theorem conj_fbc4fc5c02bb (n : ℕ) (hn : 3 ≤ n) : ((((momega n : Nat) : Int) * ((momega n : Nat) : Int)) - (1 : Int)) ≤ ((((3 : Int) * ((momega n : Nat) : Int)) * ((mrad n : Nat) : Int)) - (6 : Int)) := by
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
  zify at *
  first | nlinarith | linarith | positivity
#print axioms conj_fbc4fc5c02bb
```
