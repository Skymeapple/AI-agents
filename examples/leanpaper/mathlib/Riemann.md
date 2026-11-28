# Around the Riemann Hypothesis <!-- lp:title -->

What Lean and Mathlib can currently say about the zeros of the Riemann zeta
function. Everything here is proved except the last theorem, which is the
Riemann Hypothesis itself: it is stated, its proof is started, and it ends in
`sorry`. It is included to check that an unproved claim is reported as unproved. <!-- lp:intro -->

```lean
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.Nonvanishing
```
<!-- lp:pre -->

## Theorem 1 (`zeta_trivial_zero`) <!-- lp:d1 -->

The zeta function vanishes at every negative even integer (the trivial zeros). <!-- lp:d1.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $\mathrm{riemannZeta}\,(-2 \cdot (\uparrow{}n + 1)) = 0$. <!-- lp:d1.stmt -->

**Proof.** <!-- lp:d1.proof -->

- This is exactly `riemannZeta_neg_two_mul_nat_add_one n`. <!-- lp:s1 -->

∎ <!-- lp:d1.qed -->

## Theorem 2 (`zeta_neg_two`) <!-- lp:d2 -->

The first trivial zero. <!-- lp:d2.doc -->

**Statement.** We have $\mathrm{riemannZeta}\,(-2) = 0$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- We claim $\mathrm{riemannZeta}\,(-2 \cdot (\uparrow0 + 1)) = 0$ (`h`), by `riemannZeta_neg_two_mul_nat_add_one 0`. <!-- lp:s2 -->
- This follows by simplification (`simpa using h`). <!-- lp:s3 -->

∎ <!-- lp:d2.qed -->

## Theorem 3 (`zero_re_lt_one`) <!-- lp:d3 -->

Every zero of the zeta function lies strictly left of the line `Re s = 1`. <!-- lp:d3.doc -->

**Statement.** Let $s : \mathbb{C}$. Assume $\mathrm{riemannZeta}\,s = 0$ (`hz`). Then $\mathrm{s.re} < 1$. <!-- lp:d3.stmt -->

**Proof.** <!-- lp:d3.proof -->

- Suppose the contrary (`by_contra hge`). We now have $\neg\mathrm{s.re} < 1$ (`hge`). It remains to show $\mathrm{False}$. <!-- lp:s4 -->
- We claim $1 \le \mathrm{s.re}$ (`h1`), by `not_lt.mp hge`. <!-- lp:s5 -->
- This is exactly `riemannZeta_ne_zero_of_one_le_re h1 hz`. <!-- lp:s6 -->

∎ <!-- lp:d3.qed -->

## Theorem 4 (`zeta_one_ne_zero`) <!-- lp:d4 -->

The zeta function does not vanish at `1`. <!-- lp:d4.doc -->

**Statement.** We have $\mathrm{riemannZeta}\,1 \ne 0$. <!-- lp:d4.stmt -->

**Proof.** <!-- lp:d4.proof -->

- Apply `riemannZeta_ne_zero_of_one_le_re`. It remains to show $1 \le \mathrm{Complex.re}\,1$. <!-- lp:s7 -->
- This follows by simplification (`simp`). <!-- lp:s8 -->

∎ <!-- lp:d4.qed -->

## Theorem 5 (`rh_iff`) <!-- lp:d5 -->

The Riemann Hypothesis, spelled out: every zero that is neither a trivial
zero nor at `1` has real part one half. <!-- lp:d5.doc -->

**Statement.** We have $\mathrm{RiemannHypothesis} \leftrightarrow \forall (s : \mathbb{C}), \mathrm{riemannZeta}\,s = 0 \to (\neg\exists (n : \mathbb{N}), s = -2 \cdot (\uparrow{}n + 1)) \to s \ne 1 \to \mathrm{s.re} = 1 / 2$. <!-- lp:d5.stmt -->

**Proof.** <!-- lp:d5.proof -->

- This follows by reflexivity: both sides are equal by definition (`rfl`). <!-- lp:s9 -->

∎ <!-- lp:d5.qed -->

## Theorem 6 (`critical_line_of_rh`) <!-- lp:d6 -->

Assuming the Riemann Hypothesis, every non-trivial zero is on the critical line. <!-- lp:d6.doc -->

**Statement.** Assume $\mathrm{RiemannHypothesis}$ (`hRH`). Let $s : \mathbb{C}$. Assume $\mathrm{riemannZeta}\,s = 0$ (`hz`) and $\neg\exists (n : \mathbb{N}), s = -2 \cdot (\uparrow{}n + 1)$ (`hnt`). Then $\mathrm{s.re} = 1 / 2$. <!-- lp:d6.stmt -->

**Proof.** <!-- lp:d6.proof -->

- We claim $s \ne 1$ (`hne`): <!-- lp:s10 -->
  - Assume $s = 1$ (`h1`). It remains to show $\mathrm{False}$. <!-- lp:s11 -->
  - Rewrite with `h1` in `hz`. We now have $\mathrm{riemannZeta}\,1 = 0$ (`hz`). <!-- lp:s12 -->
  - This is exactly `zeta_one_ne_zero hz`. <!-- lp:s13 -->
- This is exactly `hRH s hz hnt hne`. <!-- lp:s14 -->

∎ <!-- lp:d6.qed -->

## Theorem 7 (`riemann_hypothesis_attempt`) <!-- lp:d7 -->

The Riemann Hypothesis. **Not proved**: the argument stops at `sorry`. <!-- lp:d7.doc -->

**Statement.** We have $\mathrm{RiemannHypothesis}$. <!-- lp:d7.stmt -->

**Proof.** <!-- lp:d7.proof -->

- Let $s : \mathbb{C}$ be arbitrary. Assume $\mathrm{riemannZeta}\,s = 0$ (`hz`), $\neg\exists (n : \mathbb{N}), s = -2 \cdot (\uparrow{}n + 1)$ (`hnt`) and $s \ne 1$ (`hne`). It remains to show $\mathrm{s.re} = 1 / 2$. <!-- lp:s15 -->
- We claim $\mathrm{s.re} < 1$ (`hlt`), by `zero_re_lt_one s hz`. <!-- lp:s16 -->
- **This step is not proved** (`sorry`). <!-- lp:s17 -->

∎ <!-- lp:d7.qed -->

<!-- leanpaper-map: eNqNVt9v2zYQ/ldu2UuSJa6o3zLWhz4M6ICuD12BAZsHhSJPkVCZ8kg6mVP0f9+RohwnsbsAAWLdHY/f9913sr+eDcjV2RLO+vVm1BZ+47Yb+mbxcbtuUH/ucNS7xYffUfdoFp96XHOl/kTLV+o1Bz6O6o6r3nS9ul2plXpz/cNK/Qjv9LhVEmyHEFrC+91mpGfTG1f3R8ctfCBkwKkuXAGCnsVWa1R22IHhO+DNuLW+zwPq0cDYPmn64IG2WyVsP6oF/HKHemcdGOhQI/QGNnq8Qwn4r8DN1Gngxn8YNa6v4L7rRecKKbJSL9FCbw0O7ZL+uypjuUV55aKuNeGZgtpHHRmqQyXpHNG8MaPWu5sF/OoP90oMW0lo7AiiQ/GFLiUdiPVWBZxi4P3a1Wp06lOEm312sVLXbyaZr+GzF8VymOnDNAk0QD3RKQEKb7nt79A9Krre4i1qOHcqWN3f9XyYdL1YgGscRPFt61BQuwI4V7CE1TZmLLugT/rRJ3B+HcOlK/gJ2MUFvIUIlm+h2a0UkOpc2MPqmhDV9n6s19uhVtzWXMp6VAjqkFbbazeiA4RH8IVOL9E8w9Bx4t+559fgiNwRQ9bnsDXeRzMw7y0PZnbhU/UH2gdygu6FM++ArZ3rhp4a33xCMISM3TznosdaYz1Yf/+5CUJHxOO8e3hGz3WI3ATMguz9M7BHns2uFqOymkN3i4/EqYKqqGOcp9MpOqFGSxcu1pu59tig/OTrsXW46gEJpOvWPZw2oBxJAuodnOh8ePOSLzV3HcMFzwgGqNHhBPlmQ4r+H7h5cIfwXq7zFZgNDgPtFb1YlmFNPA6/irR4Cnsq1cBnA66Uz6tRB0KkrNtPsuaG9h7c2Do+tE956q7u25bYBQwHbxQ33ip1eMGzjSJ4nPrVy3lPB2I4X22jiAt/JIHHjbzyZU/XMBwxs5xsH3EWIBvCG4gfJdbtMOv2zpjt2jnfnhAwvFpGdX24oU46soA7JHRve0FxZ/ynqsyp2qXc+HRHLv/0/phOF69bhknH805ZX/xqhZYnpJjWhma6PFRvnwb3GiW6HZue9D381bG/nTXcarjQtEwvjD6lp6SjbCgCDjZd9n3TLuDy8iOt1fQtcHm59DJzfbtd01clvXTGjX/p779unhhxald3+3Y1txbXG3vUnHuiE82nIGd1BvvsFfTsLWYCWY9npc6u4KwZRvHF0A+Rr2e2twO6nyRxxJICWZKmkrkaf6VLYCkzFEXeSJm6xEb7+oSngkeJjNoodmE65YqTJhJpGldlK6boQo7CZao4y2OWN1i1ecgYu7YulWeNbLjkbZunIeW/zo81NP4awpoXsmqjrMFw4h+URwHEx6N7WJWUcYEZ+boNmRlWKnL6wxzLeE6dhuWvkTJhBU8izLknYhJ/RcTigmMT5WUe+pwCmxyPzmALost5UaUZK0Jmr2HDmiKKYrciIXUabOrBVqyNeMGQNZmPZi6aYdHEUUljLbyyJvfRiMm2oMKCzxefopAej84UyF+kadJgETchs6cQlSiR5sATGVKnKRTes1WUZ22ap3HpT5jSRdtKSC4azJMMQ59TYLPj0RksS5Jc0NwyzmTIzGCFjEuel0mc8Dl1GmzlwRaZJJsXuYxZOHEKVn48uteQ2tAuNXnCWMjMsGh0NDwuEl4VIfWdVYpcmGfEsm2yOG7iKTytWB5xeiOwomwmbZm3OI9LkZRCJpWsprD3bCOquJGCFMmLKex90JJdWVJWZYoY4JziXByPzpwFa1tkecHLOA+ZmTOtVpaQM2kBspD6Dmc/choDT6sUs7blUzifloieK86Rz+Q8qpLWSuZFmrCkChccY/Ht239wVTWZ -->
