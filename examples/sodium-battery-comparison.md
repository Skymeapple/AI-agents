# Scenario comparison: Solid-state sodium batteries

_20,000 draws per scenario, shared seed 20260918 so differences reflect assumptions rather than sampling noise._

| Scenario | P(market) | NPV P10 | NPV P50 | NPV P90 | E[MOIC] | MOIC if it works | P(loss) | Spread from gate luck | Of the rest, from assumptions |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Conservative | 30% | -$550M | -$143M | -$5M | 0.87x | 2.89x | 96% | 34% | 56% |
| Base case | 30% | -$418M | -$53M | $1.07B | 6.16x | 20.51x | 75% | 56% | 71% |
| Breakthrough | 30% | -$396M | -$45M | $16.48B | 71.81x | 239.28x | 70% | 52% | 53% |

- **Conservative** — Sodium competes only where lithium is supply-constrained, and scale-up costs run at the high end of the prior. This is the case to beat: if the investment still works here, the thesis does not depend on optimism.
- **Base case** — Sodium takes a real but bounded share of stationary storage, and scale-up lands near the middle of the shipped prior.
- **Breakthrough** — Cycle life and cost land well enough that sodium displaces lithium in stationary storage broadly. Note what this case does NOT do: it leaves the technical success probabilities at their priors. Better science does not make scale-up more likely to work, it makes the prize bigger.

Expected multiple ranges from **0.87x** (Conservative) to **71.81x** (Breakthrough). The gap between scenarios is the part of the answer that comes from your assumptions rather than from the science, so it is the first thing to narrow if the decision is close.

Difference between them: +70.94x, 90% sampling interval +69.60x to +72.28x — resolved at this draw count.
