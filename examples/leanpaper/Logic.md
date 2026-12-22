# Propositional and predicate logic, step by step <!-- lp:title -->

Small results chosen to exercise the common proof moves: introducing
hypotheses, case analysis, intermediate claims, witnesses and term proofs. <!-- lp:intro -->

## Theorem 1 (`imp_trans`) <!-- lp:d1 -->

Implication is transitive. <!-- lp:d1.doc -->

**Statement.** Let $p\,q\,r : \mathrm{Prop}$. Then $(p \to q) \to (q \to r) \to p \to r$. <!-- lp:d1.stmt -->

**Proof.** <!-- lp:d1.proof -->

- Assume $p \to q$ (`hpq`), $q \to r$ (`hqr`) and $p$ (`hp`). It remains to show $r$. <!-- lp:s1 -->
- Apply `hqr`. It remains to show $q$. <!-- lp:s2 -->
- Apply `hpq`. It remains to show $p$. <!-- lp:s3 -->
- This is exactly `hp`. <!-- lp:s4 -->

∎ <!-- lp:d1.qed -->

## Theorem 2 (`or_swap`) <!-- lp:d2 -->

Disjunction is commutative. <!-- lp:d2.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p \lor q$ (`h`). Then $q \lor p$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- Consider the cases of `h`. <!-- lp:s5 -->
  - **Case** `inl`. Here $p$ (`hp`). We must show $q \lor p$. <!-- lp:s6 -->
    - We prove the right alternative. It remains to show $p$. <!-- lp:s7 -->
    - This is exactly `hp`. <!-- lp:s8 -->
  - **Case** `inr`. Here $q$ (`hq`). We must show $q \lor p$. <!-- lp:s9 -->
    - We prove the left alternative. It remains to show $q$. <!-- lp:s10 -->
    - This is exactly `hq`. <!-- lp:s11 -->

∎ <!-- lp:d2.qed -->

## Theorem 3 (`absurd_elim`) <!-- lp:d3 -->

From a contradiction, anything follows. <!-- lp:d3.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p$ (`hp`) and $\neg{}p$ (`hnp`). Then $q$. <!-- lp:d3.stmt -->

**Proof.** <!-- lp:d3.proof -->

- It suffices to derive a contradiction (`exfalso`). <!-- lp:s12 -->
- This is exactly `hnp hp`. <!-- lp:s13 -->

∎ <!-- lp:d3.qed -->

## Theorem 4 (`and_imp_elim`) <!-- lp:d4 -->

Modus ponens under a conjunction, via an intermediate claim. <!-- lp:d4.doc -->

**Statement.** Let $p\,q\,r : \mathrm{Prop}$. Assume $p \land (p \to q) \land (q \to r)$ (`h`). Then $r$. <!-- lp:d4.stmt -->

**Proof.** <!-- lp:d4.proof -->

- Decompose `h`. We now have $p$ (`hp`), $p \to q$ (`hpq`) and $q \to r$ (`hqr`). <!-- lp:s14 -->
- We claim $q$ (`hq`), by `hpq hp`. <!-- lp:s15 -->
- We claim $r$ (`hr`): <!-- lp:s16 -->
  - Apply `hqr`. It remains to show $q$. <!-- lp:s17 -->
  - This is exactly `hq`. <!-- lp:s18 -->
- This is exactly `hr`. <!-- lp:s19 -->

∎ <!-- lp:d4.qed -->

## Theorem 5 (`forall_to_exists`) <!-- lp:d5 -->

A universal statement gives an existential one over the naturals. <!-- lp:d5.doc -->

**Statement.** Let $P : \mathbb{N} \to \mathrm{Prop}$. Assume $\forall (n : \mathbb{N}), P\,n$ (`h`). Then $\exists (n : \mathbb{N}), P\,n$. <!-- lp:d5.stmt -->

**Proof.** <!-- lp:d5.proof -->

- Take the witness $0$. It remains to show $P\,0$. <!-- lp:s20 -->
- This is exactly `h 0`. <!-- lp:s21 -->

∎ <!-- lp:d5.qed -->

## Theorem 6 (`and_swap_term`) <!-- lp:d6 -->

The same fact as `and_swap`, written as a proof term. <!-- lp:d6.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p \land q$ (`h`). Then $q \land p$. <!-- lp:d6.stmt -->

**Proof.** <!-- lp:d6.proof -->

- The proof is the term `⟨h.2, h.1⟩`. <!-- lp:d6.term -->

∎ <!-- lp:d6.qed -->

## Theorem 7 (`two_mul_eq`) <!-- lp:d7 -->

Doubling is the same as adding a number to itself. <!-- lp:d7.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $2 \cdot n = n + n$. <!-- lp:d7.stmt -->

**Proof.** <!-- lp:d7.proof -->

- This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s22 -->

∎ <!-- lp:d7.qed -->

## Example 8 (`example`) <!-- lp:d8 -->

**Statement.** Let $a\,b : \mathbb{N}$. Assume $a \le b$ (`h`). Then $a < b + 1$. <!-- lp:d8.stmt -->

**Proof.** <!-- lp:d8.proof -->

- This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s23 -->

∎ <!-- lp:d8.qed -->

<!-- leanpaper-map: eNp9VU1v3DYQ/Suse7Eb26FISpSMpkCBokAPLQK0xwU2Q2roVauvFbV2jCT/vUNKWq9jrQ+LFd8bkW/ezFBfLmqE9uKOXby/+WHT/sg+Dl3f+WqsuhZqBm3J+gHLysKIrO7uK3vN/Ig9M0/xf9Nu2r8bqGs2oD/Uo2d213ls2dgx/IyDrTyycYfMdk3TtbRZ1znWdA/o71jVjkNXHmzV3m/a3VPfUaBHf80s0FtAAp58RUuKw6EhFUGEraFqCHysxhY9hUeRIWDa3N9u2pv3Qdf7mxv2R9PXQTylwyrPxgHakNwD3rIQRAd2Azasavpt5Nhlz/ZsYHfRiCv6J2BzEEkh2P5qebrcL0/DETuG0csfyJ5Ny6YE2a7fs91+oP+AQd/XT2F9suj3YYGfwY4xatL+W+X/PbR20R4cPIzwWnw3bP0j9JP0Rfjljh6jJiHyIP2O7ZdV/6wwOO3ZLri5C+uvpLkmDezDL2HJ2FDd78bp8VnfFEcZ7Y9xNbqXYfsljd+HrmFA8skMoE4K+VxT0Z7GHRWeua6uu0f/MiUw/jCUW6yr5vu0+pBXeGjD0+bAOdh+Su+YFX52UPvuxFQKfjb2T2o6z/quRSr4oS1xmPQtbl+zhwpI4UrjfSezLbehdZ51DqsF0K+6KGInXRQSOGmczoxQtYHWmO/669Ai17FpAlKEwFiuHTxgqMKcfey0/pkYXu76XfOdlur4PCwm/UrOUKsNnq4BT22HDbYjuycoTByFVzT/7VgRTUYymughDnoL42Eg91865TrC6u3YbeOLNGcfSdtfMC4WnJgW7OGcURk+svZqAeQMnFY57sRP1IfFJP8fkuKhQeYCAZ59CsUKc/KJ7o6hGkl8gGG+kkKhXxc3xG/j3XJ2uPSL4dJxuIKiuXa3gup2m0x1O052dzB1aP5wJS1Cg5iyDCiw9tCY4GfHqtFj7V4qGx+7bXOot7hnl+1kY5Ag2E9kzwf6vTu1qWvwHsLJ5BHdhsgugZnlrZgJRO2ZYuYqrn4m/h1LXm1xcc0uTN3Z/zx9ML5cjNVYY/h0ZKUwacqNTZQNMfHaC4TWJssdCJU4E4gyCShKw61SosidndDbsrOBsYlOtC4yaYtiZvzYjIHKQaVpJjSAWl6KhVvb0MdjZFmITDiepHkWURH3kUJiQW9kvIyojEK51SIrBEgRhXoVUIFGJwgJx1zOZ+6xXE1BrKNLYtwWeSZLrYVIZ2ZJTPIiswBghYSZOp9YGlCFDpTJ0CmlIpoF1ImcaqA5GcgjqgNaSI7cyTzjekosX0vMFwFN8wKNS8mHZIpNeISNkQq1Kpyb4WivhiRNwHKZazfrPmeOXEcXczSIRFsLaEs3M4s5vASClU1LgTP1RtVjEZzWMuOZE4ZPZU/i8ZAUVgFCWmTpvNM5uWodXeQ6zRWWgAITPjOLXESRgM5klqhipt6QO52TKknNJ1O0s9x0ahgQWpgMFCQTHItcZjZLC2dczmGC9WpTJ/laiXwS6wwG0ECJQpZLAuesSNfRxYrCZbmUiUwt6pk5Vq7gkqe5LbMSZ+q8FSI2WqaAjDPcqGlIvIiNllnqS5Vplxg+73RObraOLnJzlGmhZCpLm8zMIjd1WFoEmQsrZ+qsXOLCJyFeWDRbRsis4KaYqXPa9Dq6aEt4aqBwSqhCzMyizbkMRa6wSEHO1BtWxiEoDFfGQZnweTj1WV35Ono8XTkjqcpJKmb787dOl6un56unf/v2P6IcjMU= -->
