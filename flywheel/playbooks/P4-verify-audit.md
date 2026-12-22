# P4 Verify or audit a claim, paper or proof

**Use for:** lab math papers (Google, OpenAI, Anthropic, Axiom), Lean proofs, forecasts
(Gartner), a viral benchmark claim, our own earlier findings when due for re-check.
**Past runs:** Anthropic lattice papers (385 theorems pass Comparator and two kernels),
Google math papers (minor errors only), Axiom CFSG, Gartner 2027.
**Why it's ranked high:** produces checkable results every time (K5).

1. **List the claims** as atomic statements with page/line references.
2. **Pick the check per claim:** kernel build, independent recomputation, source lookup,
   or "cannot be checked here" (say why).
3. **Run the checks**, keep logs under `runs/<date>/`. For Lean, record toolchain and
   Mathlib versions; a build that needs more disk than available is "not run", not "passed".
4. **Verdict table:** claim, check, result (pass / minor error / error / unchecked).
5. **Write back:** one finding per material result; update the source finding's confidence
   if this was a re-check.

**Success criterion template:** every headline claim has a verdict or a stated reason it
couldn't be checked.
