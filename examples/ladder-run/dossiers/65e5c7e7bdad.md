# Candidate 65e5c7e7bdad: phi * omega + 2 >= rad - 2 * tau + 5  (n >= 2)

**Status:** awaiting_expert_review  
**Holds:** for 2 <= n <= 1,000,000 (checked); not proved for all n  
**Proposed by:** repair (repair of 2e2fd8ef800b)

Proposer's rationale: true but loose by 3; tightened by that slack

## Evidence by level

- **L2 refutation search:** no counterexample on 4,999 values; bound attained 669 times (first: [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]).
- **L3 Lean 4:** `certified_bounded`, kernel-checked for n < 120 (5.8 s).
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
def nt_sigmaAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_sigmaAux n k + (if n % (k+1) = 0 then k+1 else 0)
def nt_tauAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_tauAux n k + (if n % (k+1) = 0 then 1 else 0)
def nt_phiAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_phiAux n k + (if Nat.gcd (k+1) n = 1 then 1 else 0)
def nt_sigma (n : Nat) : Nat := nt_sigmaAux n n
def nt_tau (n : Nat) : Nat := nt_tauAux n n
def nt_phi (n : Nat) : Nat := nt_phiAux n n
def nt_omegaAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_omegaAux n k + (if n % (k+1) = 0 then (if nt_tau (k+1) = 2 then 1 else 0) else 0)
def nt_radAux (n : Nat) : Nat → Nat
  | 0 => 1
  | k+1 => nt_radAux n k * (if n % (k+1) = 0 then (if nt_tau (k+1) = 2 then k+1 else 1) else 1)
def nt_omega (n : Nat) : Nat := nt_omegaAux n n
def nt_rad (n : Nat) : Nat := nt_radAux n n
def nt_allBelow (P : Nat → Bool) : Nat → Bool
  | 0 => true
  | k+1 => nt_allBelow P k && P k
theorem nt_allBelow_sound (P : Nat → Bool) :
    ∀ N, nt_allBelow P N = true → ∀ n, n < N → P n = true := by
  intro N; induction N with
  | zero => intro _ n h; omega
  | succ k ih =>
    intro h n hn; simp [nt_allBelow] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hn with h' | h'
    · exact ih h.1 n h'
    · subst h'; exact h.2

def conj_P (n : Nat) : Bool := decide (n < 2 ∨ ((((nt_phi n : Nat) : Int) * ((nt_omega n : Nat) : Int)) + (2 : Int)) ≥ ((((nt_rad n : Nat) : Int) - ((2 : Int) * ((nt_tau n : Nat) : Int))) + (5 : Int)))
set_option maxRecDepth 200000 in
theorem conj_cert : nt_allBelow conj_P 120 = true := by decide +kernel
theorem conj_bounded : ∀ n : Nat, n < 120 → 2 ≤ n → ((((nt_phi n : Nat) : Int) * ((nt_omega n : Nat) : Int)) + (2 : Int)) ≥ ((((nt_rad n : Nat) : Int) - ((2 : Int) * ((nt_tau n : Nat) : Int))) + (5 : Int)) := by
  intro n hN h0
  rcases of_decide_eq_true (nt_allBelow_sound conj_P 120 conj_cert n hN) with h | h
  · omega
  · exact h
#print axioms conj_bounded
```
