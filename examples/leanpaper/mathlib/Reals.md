# Two small facts using Mathlib <!-- lp:title -->

```lean glue
import Mathlib.Tactic
```
<!-- lp:pre -->

## Theorem 1 (`sq_add_sq_nonneg`) <!-- lp:d1 -->

A sum of two squares of real numbers is non-negative. <!-- lp:d1.doc -->

**Statement.** Let $a\,b : \mathbb{R}$. Then $0 \le a^{2} + b^{2}$. <!-- lp:d1.stmt -->

**Proof.** <!-- lp:d1.proof -->

- We claim $0 \le a^{2}$ (`ha`), by `sq_nonneg a`. <!-- lp:s1 -->
- We claim $0 \le b^{2}$ (`hb`), by `sq_nonneg b`. <!-- lp:s2 -->
- This follows by linear arithmetic (`linarith`). <!-- lp:s3 -->

∎ <!-- lp:d1.qed -->

## Theorem 2 (`even_two_mul'`) <!-- lp:d2 -->

Twice a natural number is even. <!-- lp:d2.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $\mathrm{Even}\,(2 \cdot n)$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- Take the witness $n$. It remains to show $2 \cdot n = n + n$. <!-- lp:s4 -->
- This follows by the ring axioms (`ring`). <!-- lp:s5 -->

∎ <!-- lp:d2.qed -->

<!-- leanpaper-map: eNp1Uk1zmzAQ/StbeqiT1I4kBAjP9NBDj735yNSjj1XMFISDhDOdTP57JWzqduJe0PLe28e+Fa9Zh9JlW8ja/jiMAb7LcOhatdlJHVrduMY9rj807iPsXgbwvew6sJHyMPnWPS3yxq0fz9o1fAU/9TBYCKnjeZIj+vQ6ouzATb3C0UPrwQ1u7fBJhvaEG0j94YDDiH1s2ktj9vGImiiBlQQFW2gmRqm5ixVJNSs5SPgBDB4inc7tF1C/GgdwkCeMj/fKqLjayqtU/S1V76UqSbvWybENhyXp7qXVGI2dDNP4J1zKhid0/2ZKyD5uZN9P3SdYuSVOkeJ8iySsGNyDu7uGmDyCS8UYN9247DNkqhv0Tx+v6zULbegwXRxHrHXcC+e5SJrjOMMFRUl4XmtNZIINTSjmimjOWS2sPqMbM+jEWMVMznLBiqq4MD70IVHaSkpFRXJBL1ab4zgM9pahnz+jZGGsqUur6tnMs3nSMpqTUltGqhnN50FJIWrM0VbUXNyf0dwclt1Glwi8YiRXJS1KQS7MEgHjT2sLoZWlC/X/CDyhQudGaOTcVme0mIdlNbM5I5RxcfG5Nezb22+OofJB -->
