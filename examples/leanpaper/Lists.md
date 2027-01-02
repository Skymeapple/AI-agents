# Appending lists <!-- lp:title -->

Two facts about `++` proved by induction on the first list. <!-- lp:intro -->

## Theorem 1 (`append_nil'`) <!-- lp:d1 -->

Appending the empty list on the right changes nothing. <!-- lp:d1.doc -->

**Statement.** Let $\mathrm{xs} : \mathrm{List}\,\mathbb{N}$. Then $\mathrm{xs} ++ [] = \mathrm{xs}$. <!-- lp:d1.stmt -->

**Proof.** <!-- lp:d1.proof -->

- We argue by induction on $\mathrm{xs}$. <!-- lp:s1 -->
  - **Case** `nil`. We must show $[] ++ [] = []$. <!-- lp:s2 -->
    - This follows by reflexivity: both sides are equal by definition (`rfl`). <!-- lp:s3 -->
  - **Case** `cons`. Here $x : \mathbb{N}$, $\mathrm{xs} : \mathrm{List}\,\mathbb{N}$ and $\mathrm{xs} ++ [] = \mathrm{xs}$ (`ih`). We must show $x :: \mathrm{xs} ++ [] = x :: \mathrm{xs}$. <!-- lp:s4 -->
    - Rewrite with `List.cons_append`, `ih`; the two sides then agree. <!-- lp:s5 -->

∎ <!-- lp:d1.qed -->

## Theorem 2 (`length_append'`) <!-- lp:d2 -->

The length of an appended list is the sum of the lengths. <!-- lp:d2.doc -->

**Statement.** Let $\mathrm{xs}\,\mathrm{ys} : \mathrm{List}\,\mathbb{N}$. Then $(\mathrm{xs} ++ \mathrm{ys}).\mathrm{length} = \mathrm{xs.length} + \mathrm{ys.length}$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- We argue by induction on $\mathrm{xs}$. <!-- lp:s6 -->
  - **Case** `nil`. We must show $([] ++ \mathrm{ys}).\mathrm{length} = [].\mathrm{length} + \mathrm{ys.length}$. <!-- lp:s7 -->
    - This follows by simplification (`simp`). <!-- lp:s8 -->
  - **Case** `cons`. Here $x : \mathbb{N}$, $\mathrm{xs} : \mathrm{List}\,\mathbb{N}$ and $(\mathrm{xs} ++ \mathrm{ys}).\mathrm{length} = \mathrm{xs.length} + \mathrm{ys.length}$ (`ih`). We must show $(x :: \mathrm{xs} ++ \mathrm{ys}).\mathrm{length} = (x :: \mathrm{xs}).\mathrm{length} + \mathrm{ys.length}$. <!-- lp:s9 -->
    - Simplify (`simp [List.length_cons, ih]`). It remains to show $\mathrm{xs.length} + \mathrm{ys.length} + 1 = \mathrm{xs.length} + 1 + \mathrm{ys.length}$. <!-- lp:s10 -->
    - This follows by linear arithmetic over the integers and natural numbers (`omega`). <!-- lp:s11 -->

∎ <!-- lp:d2.qed -->

<!-- leanpaper-map: eNqNkl9v0zAUxb/KpTww1LWLncR2Jg2Jd8TT3tZp8780FqlTYo+tGvvu+DrpNFBBKHlwzjm59/5sPy96K/3iEhYXq3cb/x4+7/fWG+e30LsQw8Zv/PXjAK3UMYBUw0OE++XyHvbj8MMaUAdw3jzo6AYP6Y2dhdaNIebf1xu/usASF6vVm8oYsrt9POTQ8bfRbbsIupN+awP4IXYpuwYskOxhtDuQucSdd/0HOHsKcAlfsMBXGT+mdRKWS7i5hStcXl6l4TYe3syX1EcXOxR/QioCV59gbPvpWw8+wBNmXJcMFAHGR7jBFmt076b25ylwe4S6ToP31m9jB0ML0s8jpp3JaC5ktPCwQzu+hsPvXJM415/QDn/SnU14h/BxPTdEzOMajeP6P8mD2+3/gY72DD+Ph7EZHgPDzm7lxi/OYaH6QX8L6RY9L6KLvcX7VLRVbSprjW4tZpyP44BGbY1VtqG1YBwNQ1C1pSp0VdFGtHpS12bQ6FBlipqoRhVSzE6Iu5hLqXQvRWOFrNhspXs5tKcKhtxGt4YpW3JDaZ1VimpFjdCWCFXWuU4oc2NeG6MkZ4aSrFaoMk5azQgViuRxQo2q4YKSqqRaihlq/d2ak2D0tHrEbUpmJGkaUTM2O6+4LAFXnNek5LP1d1x2EpdPYOkh3HBSVFkVqLaNNlIry8o6H1hoUE30rCyloSWZVFLksDWqqZRuhSgmOW9vOqQqnYkhBW/nCU9tw8vLL+dQTr8= -->
