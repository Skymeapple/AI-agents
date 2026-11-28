# Three small results about natural numbers and logic <!-- lp:title -->

Core Lean 4 only; no Mathlib. <!-- lp:intro -->

## Definition 1 (`sumTo`) <!-- lp:d1 -->

The sum of the first `n` natural numbers. <!-- lp:d1.doc -->

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)
```
<!-- lp:d1.code -->

## Theorem 2 (`sumTo_formula`) <!-- lp:d2 -->

Gauss's formula, stated without division. <!-- lp:d2.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $2 \cdot \mathrm{sumTo}\,n = n \cdot (n + 1)$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- We argue by induction on $n$. <!-- lp:s1 -->
  - **Case** `zero`. We must show $2 \cdot \mathrm{sumTo}\,0 = 0 \cdot (0 + 1)$. <!-- lp:s2 -->
    - This follows by reflexivity: both sides are equal by definition (`rfl`). <!-- lp:s3 -->
  - **Case** `succ`. Here $k : \mathbb{N}$ and $2 \cdot \mathrm{sumTo}\,k = k \cdot (k + 1)$ (`ih`). We must show $2 \cdot \mathrm{sumTo}\,(k + 1) = (k + 1) \cdot (k + 1 + 1)$. <!-- lp:s4 -->
    - Unfold the definition of `sumTo`. It remains to show $2 \cdot (\mathrm{sumTo}\,k + (k + 1)) = (k + 1) \cdot (k + 1 + 1)$. <!-- lp:s5 -->
    - Rewrite with `Nat.mul_add`, `ih`. It remains to show $k \cdot (k + 1) + 2 \cdot (k + 1) = (k + 1) \cdot (k + 1 + 1)$. <!-- lp:s6 -->
    - Rewrite with `← Nat.add_mul`, `Nat.mul_comm`; the two sides then agree. <!-- lp:s7 -->

∎ <!-- lp:d2.qed -->

## Theorem 3 (`and_swap`) <!-- lp:d3 -->

Conjunction is commutative. <!-- lp:d3.doc -->

**Statement.** Let $p\,q : \mathrm{Prop}$. Assume $p \land q$ (`h`). Then $q \land p$. <!-- lp:d3.stmt -->

**Proof.** <!-- lp:d3.proof -->

- Decompose `h`. We now have $p$ (`hp`) and $q$ (`hq`). <!-- lp:s8 -->
- Split the goal into its parts. It remains to show (1) $q$; (2) $p$. <!-- lp:s9 -->
- We show $q$. <!-- lp:s10 -->
  - This is exactly `hq`. <!-- lp:s11 -->
- We show $p$. <!-- lp:s12 -->
  - This is exactly `hp`. <!-- lp:s13 -->

∎ <!-- lp:d3.qed -->

## Theorem 4 (`exists_even_above`) <!-- lp:d4 -->

Every natural number is below some even number. <!-- lp:d4.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $\exists (m : \mathbb{N}), n \le m \land m \bmod 2 = 0$. <!-- lp:d4.stmt -->

**Proof.** <!-- lp:d4.proof -->

- Take the witness $2 \cdot n$. It remains to show $n \le 2 \cdot n \land 2 \cdot n \bmod 2 = 0$. <!-- lp:s14 -->
- Split the goal into its parts. It remains to show (1) $n \le 2 \cdot n$; (2) $2 \cdot n \bmod 2 = 0$. <!-- lp:s15 -->
- We show $n \le 2 \cdot n$. <!-- lp:s16 -->
  - This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s17 -->
- We show $2 \cdot n \bmod 2 = 0$. <!-- lp:s18 -->
  - This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s19 -->

∎ <!-- lp:d4.qed -->

<!-- leanpaper-map: eNp9U9ty2zYQ/ZWtOp3aqSzjRoJ0x33JdPqSdvKQtyqj4BqxIQGJBO24af49uIjOOJH7oBFwzmL37Nnlp1VvhFvdwOr66oet+xHe7EdjYBpE38NoprkPEwjp5wBOhHkUPbh5kGaMqNPQ+/ed2rqte+lHA69iKmDgXf/wKzgPf4qw7zu52bqr6xR0fXUV88fs8wDeQohH241TgHfu3bfpN5DeaGNT9BsPN/CXCLCdCW5JOm4dwH+A4PY3QOXs4BfA6V4epOtFxi6X2n+IeZp+nsD6cZh7sYYpiGA03HdhnzrU3V03dd6V2lFebGoo6XanNylllnIZ/wi8eCx2G38vloJwcwvyIcnqnJ5ViDkjncoUqf+a0Selo+0LMM1KwQfo9hFNCMDsrO91SV+Q8R7+joU3UcZOaL2O0W+/MtkZlJRtIrmLQWtYopUfhreLCS+9+2d2RVM3QeLmaEN3Z562Hce7m+7FAS4OcIzNvh794RIu9vF4SHMghMMxuXBcboevbXsZROcSwU2zP6xhf8znNoVkE5R3UxijN35M1+2MkORgPgoVUvB30GHR//udGR++2ZbUiDS9v4fJDwbMnXEn5mlP5mM3hWmX+F1c6jvzZJypDURhWENWTmoGw9LbAD/Fcd/GhXvssSTLS+Ce7yjqeS++v6/WsJK9Vx+m+O19WoUu9CZ9hRRhzKlmiJkmxXQujD4RhrWt4LzWohAaZ5RKpBgjbWNVQTfaq8RwZA0nuKJYixOjvM41tKStNdYqQwpFzqYiS6qKEY54hQi27YmZwhByKiaoapGua2VP1GH03p5LOGXFWHNpFSVNJWhGc3Fiq9YYIa2pTUZpRnmltRSxaYIzyhKqakq1ULKKjmS0SigTUhOFaqqagtYJlVIZK2gtDSrVeEY1layyFa8pOak+Gn3WBHoeXaypmYy2MByFkxOzWFNZo5URtCGKnqjnrWkSKpRWAmNEaprNnNqEIq4kt4KhWrBiI8qLUlmkKlbRaFqBs71c4AoLhWjDT3D2VylieNVo2tTFB1wMNpJjIzAyzaLxOSPYefRx3SyrW9IyLMTCLEZQownnutGM8RP1PzuS62DRVFwS1DS8KXCesZCUNY2tSF3rAtfFCqGrikjemLImOE+5lYhJKzRGixXFZckNRnGrEK0L3J6LjirPWfH58xdEwAe4 -->
