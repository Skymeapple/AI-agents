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

**Statement.** Let $n : \mathbb{N}$. Then $\exists m, n \le m \land m \bmod 2 = 0$. <!-- lp:d4.stmt -->

**Proof.** <!-- lp:d4.proof -->

- Take the witness $2 \cdot n$. It remains to show $n \le 2 \cdot n \land 2 \cdot n \bmod 2 = 0$. <!-- lp:s14 -->
- Split the goal into its parts. It remains to show (1) $n \le 2 \cdot n$; (2) $2 \cdot n \bmod 2 = 0$. <!-- lp:s15 -->
- We show $n \le 2 \cdot n$. <!-- lp:s16 -->
  - This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s17 -->
- We show $2 \cdot n \bmod 2 = 0$. <!-- lp:s18 -->
  - This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s19 -->

∎ <!-- lp:d4.qed -->

<!-- leanpaper-map: eNp9U8ly3DYQ/ZXOpFKxnJGEjQSplHJxpXJxUjn4lnHJWBoexiQw4iJZcfzvwTKUS/Yoh6kB3mt0v37d/LTpUfnNFWwuz7/b+e/hzX5EhGlQfQ8jTks/T6B0WGbwal5G1YNfBo1jRL2FPrzvzM7v/KswIryOqUBA8P3Dz+AD/K7mfd/pi50/v0xBl+fnMX/MvgwQHMzx6LpxmuGdf/d1+gtIbyy6FP0mwBX8oWbYLYy2LB13HuBfIHD9C5By9vAT0HQvD9L1RcbO1tq/qWWafpzAhXFYerWFaVYzWrjv5n3q0HZ33dQFX2pHebGpoaS7Ob5JKbOUs/jH4OVjsev4e7kWhKtr0A9JVuftYuaYM9KpTJH6D44hKR1dX4BpMQY+QLePaEIAFu9Cb0v6goz38FcsfBFl3ChrtzH67RcmO0OSsotI3sSgLazRJgzD29WEV8H/vfiiqZsgcUu0obvDp23H8d5M9+oALw5wG5v9cwyHM3ixj8dDmgNjEm6TC7fr7fCl7aBn1flESGz2hy3sb/O5TSHZBBP8NI/RmzCm624hREvAj8rMKfgb6LDq//UOx4evtiU1orEP9zCFAQHv0B+Zpz3hx26ap5vE38SlvsMn40xtEA7DFrJyVgsY1t4G+CGO+zou3GOPJVleAv98R1HPe/XtfbOFje6D+TDFb+/TZu7mHtNXyAmlkltBBDYppvPzGBKBom2VlLVVhbA0o1wTIwRrG2cKemGDSYwkDiWjFadWHRkTbK5hNW8dOmeQFYqdTMXWVJVgksiKMOraIzPNw5xTCcVNS2xdG3ekDmMI7lTCKSumVmpnOGsqxTOaizNXtYhKO6wxozyjsrJWq9g0oxkVCTU151YZXUVHMlolVChtmSE1N01B64RqbdApXmskpZrMqOVaVK6SNWdH1bdoT5rAT6OrNbXQ0RZBo3B2ZFZrKofWoOINM/xIPW9Nk1BlrFGUElbzbObUJpRIo6VTgtRKFBtJXpTKEVOJikfTCpztlYpWVBnCG3mEs7/GMJRVY3lTFx9oMRi1pKgowWbV+JwR4jT6uG5O1C1rBVVqZVYjuFYokeiWoztS/7MjuQ5VTSU1I00jmwLnGSvNRdO4itW1LXBdrFC2qpiWDZY1oXnKrSZCO2UpWa0oLmuJlMStIrwucHsqOqo8ZcXnz/8BrFkIPQ== -->
