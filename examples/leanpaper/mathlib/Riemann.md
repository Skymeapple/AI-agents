# Around the Riemann Hypothesis <!-- lp:title -->

What Lean and Mathlib can currently say about the zeros of the Riemann zeta
function. Everything here is proved except the last theorem, which is the
Riemann Hypothesis itself: it is stated, its proof is started, and it ends in
`sorry`. It is included to check that an unproved claim is reported as unproved. <!-- lp:intro -->

```lean glue
import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.NumberTheory.LSeries.Nonvanishing
```
<!-- lp:pre -->

## Theorem 1 (`zeta_trivial_zero`) <!-- lp:d1 -->

The zeta function vanishes at every negative even integer (the trivial zeros). <!-- lp:d1.doc -->

**Statement.** Let $n : \mathbb{N}$. Then $\mathrm{riemannZeta}\,(-2 \cdot ((\uparrow{}n : \mathbb{C}) + 1)) = 0$. <!-- lp:d1.stmt -->

**Proof.** <!-- lp:d1.proof -->

- This is exactly `riemannZeta_neg_two_mul_nat_add_one n`. <!-- lp:s1 -->

∎ <!-- lp:d1.qed -->

## Theorem 2 (`zeta_neg_two`) <!-- lp:d2 -->

The first trivial zero. <!-- lp:d2.doc -->

**Statement.** We have $\mathrm{riemannZeta}\,(-2) = 0$. <!-- lp:d2.stmt -->

**Proof.** <!-- lp:d2.proof -->

- We claim $\mathrm{riemannZeta}\,(-2 \cdot ((\uparrow0 : \mathbb{C}) + 1)) = 0$ (`h`), by `riemannZeta_neg_two_mul_nat_add_one 0`. <!-- lp:s2 -->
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

**Statement.** We have $\mathrm{RiemannHypothesis} \leftrightarrow \forall (s : \mathbb{C}), \mathrm{riemannZeta}\,s = 0 \to (\neg\exists (n : \mathbb{N}), s = -2 \cdot ((\uparrow{}n : \mathbb{C}) + 1)) \to s \ne 1 \to \mathrm{s.re} = 1 / 2$. <!-- lp:d5.stmt -->

**Proof.** <!-- lp:d5.proof -->

- This follows by reflexivity: both sides are equal by definition (`rfl`). <!-- lp:s9 -->

∎ <!-- lp:d5.qed -->

## Theorem 6 (`critical_line_of_rh`) <!-- lp:d6 -->

Assuming the Riemann Hypothesis, every non-trivial zero is on the critical line. <!-- lp:d6.doc -->

**Statement.** Assume $\mathrm{RiemannHypothesis}$ (`hRH`). Let $s : \mathbb{C}$. Assume $\mathrm{riemannZeta}\,s = 0$ (`hz`) and $\neg\exists (n : \mathbb{N}), s = -2 \cdot ((\uparrow{}n : \mathbb{C}) + 1)$ (`hnt`). Then $\mathrm{s.re} = 1 / 2$. <!-- lp:d6.stmt -->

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

- Let $s : \mathbb{C}$ be arbitrary. Assume $\mathrm{riemannZeta}\,s = 0$ (`hz`), $\neg\exists (n : \mathbb{N}), s = -2 \cdot ((\uparrow{}n : \mathbb{C}) + 1)$ (`hnt`) and $s \ne 1$ (`hne`). It remains to show $\mathrm{s.re} = 1 / 2$. <!-- lp:s15 -->
- We claim $\mathrm{s.re} < 1$ (`hlt`), by `zero_re_lt_one s hz`. <!-- lp:s16 -->
- **This step is not proved** (`sorry`). <!-- lp:s17 -->

∎ <!-- lp:d7.qed -->

<!-- leanpaper-map: eNqNVk1vGzcQ/Suse7FdWyG530JzyKFACqQ5pAEKtCrWXHLWu8iKq5KUXTnIf++Qy5VlW0oNGLA1Mxy+9+YN5a9nAwh9tiRn/XozGkd+E64b+mbxcbtuwHzuYDS7xYffwfRgF596WAut/wQnVvo1Bz6O+k7o3na9vl3plX5z/cNK/0jemXGrFXEdkNiSvN9tRvxse+vr/uiEIx8QGRFYF68gEj/LrTGg3bAjVuyIaMatC30ewIyWjO2Tpg8BaLvV0vWjXpBf7sDsnAdDOjBAeks2ZrwDReBfCZup0yBs+GM0sL4i910vO1+IkZV+iZb0zsLQLvG3r7JOOFBXPupbI54paELUk8E60ArPIc0bOxqzu1mQX8PhXsthqxCNG4nsQH7BS1EHZL3VEaccRL/2tQa8+hgRdp9drPT1m0nma/I5iOIEmemTaRJgCfYErwTRcCtcfwf+o8brHdyCIedeBWf6u14Mk64XC+IbR1FC2zoW1L6AnGuyJKstZyy7wL/Mo0/I+TUnl77gJ8IuLshbQsnyLWl2K01QdSHdYXWNiGp3P9br7VBr4WqhVD1qIPqQVtsbP6IDhEfwxU4v0TzD0Ank3/nPr8FB/RGL1hdka4OPZmDBWwHM7MKn6g+4D+gE00tv3gFaN9cNPTa++QTEIjJ285yLGWsD9eDC/ec2Ck2Rx3n38Iye70D9BOwC7f0zYY88m10tR+2MIN0tPBLHCqzCjjxPp1N4Qo8OL1ysN3PtsUGFyddj63HVAyBI3617OG1ANaIE2Ds60fvw5iVfbO47xgueEYxQ6eEExWaDiv4fuHlwh/BervMVsRsYBtwrfFiWcU0CjrCKuHgaeiw1RMwGXOmQ16OJhFBZv59ozQ3uPfFj68TQPuVpurpvW2QXMRy8KH68VerxksCWUvI49auX854OcHK+2lIqZDiSkMeNvAplT9cwHrGznGwf8RZAG5I3hD9KbNph1u2dtdu1d747IWB8WkZ9fbihXjq0gD8kTe96iXFv/KeqzKnap/z4TIcu//T+mE4Xr1uGScfzTrtQ/GqFliekmNYGZ7o8VG+fJv4ZRbodmz6Ze/JXx/721vCr4UPTMr0w+pSekp6yxQjxsPGy75t2QS4vP+JaTd8Cl5fLILMwt9s1flXiozNuwqO//7p5YsSpXd3t29XCOVhv3FFz7olONJ+CnNUZ3LMn6NkrZiPZgGelz67IWTOM8ovFf0S+nrneDeD/JeGUJQWwJE0V8zXhSp+AUmUgi7xRKvWJjQn1iUiloImiLeU+jKd8cdJQmaa8Kls5RRdqlD5T8SznLG+gavOYsW7tfEolHApeiDJrVUyFr/NjDW24BrHmhapamjUQT/wD6igAfjy6h1UpxQvI0NdtzMywUpnjD+RQ8jl1Gla4pqzKkicZA55O0SRcQRmSg4bmZR77nAKbHI/OYAukK0RRpRkrYmYGmzesKSjlfkVi6jTYNKhesZaKggFrshDNfDSDouG0xLEWQVmbhyhlqi2wsBDzxacopMejMwX0F2qaNDjwJmb2FGgJCnAOIlExdZpCETxb0Txr0zzlZThhSx9tK6mEbCBPMoh9ToHNjkdnsCxJcolzywRTMTODlZDwIoUkKZWIqdNgqwC2yJRqRJErzuKJU7Dy49G9htgGd6nJE8ZiZoYFnJVMpBwELWPqO6tEfVhkyLJtMs4bPoWnFcupwBeBFWUzacuCxQUvZVJKlVSqmsLBs42seKOkQIsXUzj4oEW7sgTXIgWIcE5xLo5HZ86StS2wHB8JnsfMzBlXK0vQmbgAWUx9h3MYuaRlUvCECZrFcD4tUduKSggQM7mAqsS1UnmRJiyp4gXHWHz79h+o4DO/ -->
