# sciscout

[![tests](https://github.com/Skymeapple/AI-agents/actions/workflows/tests.yml/badge.svg)](https://github.com/Skymeapple/AI-agents/actions/workflows/tests.yml)

A platform for tracking research directions across the basic and applied
sciences, scoring how much they matter and how quickly, estimating what it would
take to commercialise them, and modelling the investment case quantitatively.

It is built around one rule: **every number carries where it came from.** A
figure is `observed` (computed from ingested data), `sourced` (from a named
reference) or `assumed` (a judgement call with a stated rationale). That
distinction survives all the way through to the final ROI distribution, which
reports what share of its spread traces back to assumption rather than evidence.

This matters because the failure mode of a platform like this is not being
wrong — it is being confidently wrong in a way nobody can audit. A number that
looks quantitative carries authority whether or not it deserves any, and the
seed priors shipped here mostly do not deserve it yet. The provenance machinery
exists to keep that visible instead of letting it quietly disappear behind a
percentage.

## What it does

```
harvest  ->  cluster into      ->  score        ->  infer      ->  build         ->  simulate
(arXiv,      research               importance      technology     commercial        investment
 OpenAlex)   directions             and urgency     readiness      profile           scenarios
```

**Importance and urgency are scored separately**, then combined geometrically
into a priority. They are kept apart because they routinely disagree, and the
disagreement is the useful part: a foundational result in a slow field is
important and not urgent; a crowded race for a modest prize is urgent and not
important. Collapsing them hides exactly what a prioritisation decision turns on.

| Axis | Sub-scores |
| --- | --- |
| Importance | field-normalised citation impact, publication momentum, cross-disciplinary breadth, evidence strength, foundationality |
| Urgency | competitive density, acceleration against the track's own history, industry entry |

**Citation impact is normalised against the corpus itself** — the median
citations of works in the same discipline and age bucket — rather than against
an invented lookup table. That makes the normalisation reproducible from data
you hold, and it adapts as the corpus grows. When a bucket is too thin to trust,
the baseline says so rather than pretending.

**Technology readiness is a distribution, not a number.** Reading TRL off
abstracts is a weak signal. The inference returns a probability distribution over
TRL 1-9, and the Monte Carlo draws a starting TRL for every simulated world and
gives it the stages that TRL leaves ahead, so that uncertainty propagates into
the ROI spread instead of being discarded at the first step. An analyst who knows
the field can override it — and on abstracts alone should expect to, because the
inferred distribution is wide and the report says how much of the answer that
width accounts for.

**The investment model simulates staged abandonment.** Research programmes are a
sequence of gates, and a programme that dies at the first gate never spends the
money budgeted for the fifth. Modelling this correctly is the difference between
a usable number and a badly wrong one — multiplying a full development budget by
a cumulative success probability overstates expected cost by a large factor. That
abandonment option is also most of why early-stage research investment can be
rational despite single-digit success rates.

## Things this model gets right that are easy to get wrong

**Dilution is capital-weighted, not a fixed percentage.** Each stage is funded by
a round raising that stage's cost, at a valuation stepping up from the last. A
programme needing $700M of development capital dilutes an early investor to
near-nothing however well the science goes. A fixed-percentage dilution model
will happily report a 90x return on a $5M seed cheque into a company that
consumed three quarters of a billion dollars — which is not a return, it is an
accounting error. For capital-intensive hardware this effect, not technical risk,
is often what actually kills early-stage returns. The first stage is no
exception: a $5M cheque does not conjure the rest of a $140M pilot line, so
whatever the first stage costs beyond the entry round (`round_usd`, by default
the cheque itself) is raised afterwards and dilutes like any other round.

**The discount rate is a cost of capital, not a venture hurdle rate.** A 25-30%
VC target return is priced to compensate for programme failure. This model
already simulates that failure explicitly, draw by draw. Discounting the
survivors at a venture rate on top charges for the same risk twice, and over a
decade-long development path the double charge is enough to turn genuinely
attractive programmes negative. The default is 12%.

**Gate luck and input uncertainty are separated exactly.** Given a draw's inputs,
the mean and variance of its outcome over the gates have a closed form, so the
engine computes them per draw instead of estimating them from simulated coin
flips. Two things follow. The variance of project NPV splits, by the law of total
variance, into the part better information could remove and the part it could
not — and the first part is attributed to individual inputs by main-effect
(first-order Sobol) index, with what only combinations of inputs explain reported
as interactions rather than spread across them. And expected values are averaged
from exact per-draw expectations, which at a 2% success rate cuts the sampling
error of the expected multiple by roughly an order of magnitude. Every expected
multiple is reported with its sampling interval and with the share of it carried
by the top 1% of draws.

**Overlapping stages are a trade, not a free lunch.** A stage may declare an
`overlap` — the fraction of its duration run before the previous gate is known.
That shortens the path on success and loses the money already spent on the next
stage on failure. The shipped priors declare none, because an invented overlap
would be one more unfounded number; set it per stage in a scenario file.

## Scoring that does not flatter itself

**A track is never part of its own citation baseline.** When one direction makes
up most of a discipline in the corpus, the discipline median is that direction's
own median and every one of its works scores "1.0x expected" — the impact score
goes blind for exactly the directions that dominate their field. Each track is
scored against the baseline with its own works removed. A direction alone in its
discipline then has to be compared across fields, and its provenance says so.

**A ranking says how sure it is.** `rank --resamples 200` resamples each
direction's works and rescores it, giving a 90% interval for the priority and a
90% confidence set for the rank. Directions whose rank sets overlap are not
separated by the evidence, whatever order the table prints them in.

The rank sets are not percentiles of each direction's rank across resamples.
Those miss when scores are close: with eight directions tied on priority, they
cover a direction's true rank in 63% of trials rather than 90%, and all eight at
once in none (Hall and Miller, Annals of Statistics 2009, doi:10.1214/09-AOS699).
Instead every pairwise difference in priority is tested at once, following
Mogstad, Romano, Shaikh and Wilhelm (Review of Economic Studies,
doi:10.1093/restud/rdad006, the method of the R package `csranks`). A direction's
set runs from one plus the directions confidently above it to the total minus
those confidently below. On the same ties these cover 97% and 90%.

By default each set covers its own direction's rank. Add `--simultaneous` for
sets that cover every direction's rank at once: they are wider, and they are the
ones to use for a claim about the whole table, such as which directions are
confidently in the top five. On the demo corpus none is, under either kind of
set: even on its own, the leading direction's set runs from first to eighth.

**The ranking says how much it leans on the weights.** Every weight is graded
`assumed`, and rank sets hold them fixed. `sensitivity` redraws the weights
around their current values (a Dirichlet draw; `--concentration` sets how far,
and is itself an assumption), recombines each direction's sub-scores, and
reports each direction's 90% rank range and how often it is in the top five. It
then scales each weight alone by 0.5 and 1.5 to show which one the order rests
on. On the demo corpus the top five stays the same set in 44% of draws, and the
balance between importance and urgency moves the order most.

**Foundationality uses the citation graph where the corpus carries one.** Works
may carry `references` (the OpenAlex adapter fills them). When references resolve
to other tracked works, foundationality is how many other directions build on
this one, graded `observed`; otherwise it stays the lexical proxy, graded
`assumed`.

## Finding directions without labels

Watching science broadly rules out hand-labelling research directions. Nobody is
going to label all of it, and the labels you would write are the ones you already
know to look for — which excludes exactly the emerging directions worth catching.

`discover` clusters works into candidate directions from their text alone, then
routes each to a commercialisation model:

```bash
python -m sciscout.cli discover --corpus data/demo_corpus.json --evaluate --rank
```

TF-IDF, cosine similarity, average-linkage agglomerative clustering with a
similarity floor. No embeddings and no network, so it runs anywhere the corpus
does, and it is deterministic — the same corpus gives the same directions.
Average linkage rather than single linkage because single linkage chains: one
paper bridging two topics would otherwise fuse them into one direction.

**Shared references bridge a change of vocabulary.** Two groups describing one
idea in different words still cite the same prior work. Where works carry
reference lists, a pair's similarity is its lexical cosine plus
`--citation-weight` times the cosine of their reference lists (a work citing
another counts as sharing a reference with it). It only adds evidence, so a
corpus without references clusters exactly as before.

**It scales past the dense limit.** The mean pairwise cosine between two groups
of vectors is the dot product of their sums over the product of their sizes, so
average linkage can run exactly over small micro-clusters instead of over every
pair of works. Above 12,000 works `discover` cuts the corpus into micro-clusters
(spherical k-means on a random projection) and links those; memory is
micro-clusters x vocabulary instead of works x works. A 25,600-work version of
the demo corpus clusters in about a second. The micro-clustering step is the
approximation, and it is measured: on the demo corpus the two methods agree at an
adjusted Rand index of 1.00.

**Discovery is measured, not asserted.** `--evaluate` scores the clustering
against known labels where a corpus has them. On the shipped demo corpus — 1,174
works across 16 planted directions, including deliberately adjacent pairs like
quantum error correction beside topological qubits, and protein design beside
climate emulators — it recovers **16 of 16 at purity 1.00**.

Purity and recovery alone can be gamed: shattering every direction into pure
fragments scores perfectly on both. So `--evaluate` also reports completeness,
V-measure and the adjusted Rand index (all 1.00 here), and `--sensitivity`
reports, with no labels needed, how far the clustering moves as the threshold
does — the only quality signal available on a real corpus.

**Recovery is not evidence that discovery works, and is never reported alone.**
On real titles (`experiments/discovery_real/RESULTS.md`: 6,000-work samples of
PubMed and Microsoft Academic Graph titles) the shipped `discover` scored
`recovery_rate` 1.00 while splitting the titles into about 900 clusters and
leaving 20–28% unplaced. Delivering a map with 90% of works correctly assigned
from that output cost an analyst $2,481 and $2,592, against $1,240 and $1,214
to code every title by hand. So `--evaluate` prints, beside recovery, the two
measures that experiment pre-registered (`PROTOCOL.md`, sections 4 and 5;
`analyst_cost` in `sciscout/discovery.py` is tested to agree with the
experiment's `harness.py`):

| Measure | Detects | Cannot detect |
| --- | --- | --- |
| `recovery_rate` (each true direction is the majority of some cluster) | a direction that is lost entirely, merged into another | over-splitting; unplaced works; how many works are wrong. A thousand pure fragments score 1.00 |
| `first_pass_accuracy` (share of works in a cluster whose majority label is theirs; unplaced works are wrong) | mixed clusters, merged directions, unplaced works | over-splitting: pure fragments still score 1.00 (0.48 and 0.44 in the experiment came from unplaced and mixed works) |
| `analyst_cost_vs_manual` (analyst time to review every cluster, then screen and fix works until 90% are right, over the time to code every work by hand) | over-splitting, mislabelled and unplaced works, in one figure; above 1 the clustering costs more than it saves | whether the directions are *useful*; anything on a corpus without labels |

On the demo corpus: recovery 16 of 16, first-pass accuracy 1.00, and 0.53 analyst
hours against 4.45 by hand (0.12x). In the experiment the same code scored about
2.0x and 2.1x. The analyst times (120 s per cluster, 4 s per work screened, 10 s
per fix, 12 s per work coded by hand) and the $60/h rate are the protocol's, and
are **assumed, not measured**; they are provenance-carrying constants in
`sciscout/discovery.py`. The ratio does not depend on the rate. Machine cost is
left out; it rounded to $0.00 in the experiment.

**That number is weaker evidence than it looks**, and worth being plain about: the
demo corpus is synthetic and its vocabulary was written alongside the classifier's
keyword sets. It demonstrates the mechanism is sound and would catch a regression.
It does not tell you how the method performs on real abstracts, which are messier,
and where two groups pursuing one idea in different vocabularies will land in
separate clusters. On real titles it did not carry over (above). Embeddings were
measured there too: a small static embedding with k-means cut analyst cost
1.13–1.36x against a tuned classical baseline, while switching the shipped
method for that classical baseline (LSA and k-means, with the cluster count
tuned on labelled data) cut it 2.8–2.9x. Most of the gain is method choice.

### Routing, and admitting when it fails

The sector decides every downstream number — which stages lie ahead, their cost,
their duration, which constraints bite. Getting it wrong doesn't give a
slightly-off answer, it gives an answer about a different kind of technology. So
routing is graded `assumed`, never `observed`, and two conditions must both hold
before a sector is trusted: it must take a third of the total score *and* beat the
runner-up by 1.5x. Below that it routes to `generic` and `coverage_report` names
it.

That refusal is the point. The tempting design picks the best-scoring sector
regardless, so every direction lands somewhere and the pipeline never visibly
fails. On a corpus spanning all of science most directions will not match any
modelled archetype, and a platform that hides that is lying about its coverage.

Two rules stop a lexical classifier from quietly misrouting whole fields:

- **Ambiguous words are excluded even though they look discriminative.** `model`
  ("mouse model", "manufacturing model"), `cell` (a battery cell and a biological
  one), `yield` (fab yield and crop yield), `strain` (bacterial and mechanical).
- **A discipline label with no supporting vocabulary is discounted.**
  "Electrical engineering" covers battery packs and lithography alike. Before this
  rule, one incidental discipline label scored as highly as a direction saturated
  in a sector's actual vocabulary, and sent batteries, protein design and quantum
  error correction to `generic`.

## Scenarios

A single simulation answers "what does this look like?". The question that drives
a decision is "what would have to be true for this to work, and how far off are
we?" — so scenarios are first-class. A scenario file supplies the assumptions the
platform cannot derive from a research corpus, and runs several cases side by
side against the same science.

**Every value in a scenario file must carry a `source` block.** This is enforced,
not encouraged. A config loader that quietly accepted bare numbers would undo the
provenance discipline the rest of the system rests on, because a config file is
exactly where an unfounded figure would enter wearing the same clothes as a
measured one. A misspelled field name or a stage that isn't on the programme's
remaining path is an error too, so you can't believe you've overridden something
you haven't.

```yaml
track: solid-state-sodium
scenarios:
  - name: Conservative
    description: The case to beat — if it works here, the thesis needs no optimism.
    market:
      tam_usd:
        median: 4.0e9
        spread: 2.5              # p95 / median
        source:
          grade: assumed
          detail: grid storage niche where sodium's cost advantage is decisive
    stages:
      Pilot and scale-up:
        cost_usd:
          low: 60.0e6
          mode: 140.0e6
          high: 400.0e6
          source:
            grade: sourced
            detail: three comparable pilot lines
            reference: <your source, by name>
```

```bash
python -m sciscout.cli scenarios --file examples/sodium-battery-scenarios.yaml
```

Scenarios use **common random numbers**: each input draws from its own stream,
keyed by a stable hash of its name. Change one assumption and only that column
moves — every other draw is bit-identical across scenarios. This is not a
nicety. numpy's beta sampler uses rejection sampling and consumes a variable
number of underlying values, so on a single shared stream two scenarios differing
only in a stage cost come back with different success rates: a pure sampling
artefact, indistinguishable from a real effect. A worked three-scenario
comparison is in
[`examples/sodium-battery-comparison.md`](examples/sodium-battery-comparison.md).

## autoscout: a self-iterating research agent

`autoscout/` is a research project built on sciscout: an agent that keeps up
with the newest work on AI agents and improves itself as it goes. Each cycle
it gathers new papers, triages them into a digest, learns emerging vocabulary
from them, proposes changes to its own configuration, and keeps a change only
if a paired bootstrap on a labelled benchmark says it helps and a holdout
split agrees. A sealed split that no decision ever reads tracks whether the
gains are real. The research questions, first results and roadmap are in
[`docs/RESEARCH_PLAN.md`](docs/RESEARCH_PLAN.md).

```bash
python scripts/make_agent_corpus.py                 # synthetic stream + benchmark
python -m autoscout.cli run --cycles 12             # offline: replay 12 weeks
cat autoscout_runs/local/REPORT.md                  # trajectory: tune / holdout / sealed
python scripts/run_ablation.py --seeds 5            # frozen vs mutation vs literature vs full
python -m autoscout.cli cycle --live                # with egress: real arXiv papers
```

On the synthetic stream, where the field's vocabulary drifts week by week, the
agent's sealed triage utility goes from 0.735 (frozen seed) to 0.98. Tuning
parameters alone reaches 0.88 and cannot keep up with the drift. Learning from
the literature is what closes the gap ([ablation](examples/autoscout-ablation.md)).
The same caveat as the demo corpus applies, only more so: the drift was
planted by the author of the agent, so this shows the mechanism works, not
how it does on real papers. Real-paper evaluation comes from human labels
(`autoscout queue` / `autoscout label`), and in live mode the agent will not
modify itself until those exist.

The agent changes only a bounded, validated configuration, never its own
code. A Claude proposer (optional; set `ANTHROPIC_API_KEY`) can suggest code
changes, but they go to an ideas backlog for a person. The scheduled workflow
(`.github/workflows/autoscout.yml`) opens each cycle as a pull request, so a
human merge is the checkpoint.

## ladder: a six-level verification ladder for conjectures

`ladder/` generates conjectures automatically and makes each one climb six
levels of checking. It stops a conjecture at the first level it fails, and
writes every outcome, rejections included, to a ledger.

| Level | What it does | Rejects |
| --- | --- | --- |
| L1 propose | grammar sampler, repair of past failures, optional LLM (`--llm MODEL`) | nothing: proposers never judge |
| L2 refute | exact search over n <= 5,000; random-substitution tests | counterexamples, algebraic trivialities, bounds that are loose, attained only at small n, or attained everywhere. Marks (does not reject) consequences of catalogued facts |
| L3 Lean 4 | first a proof for every n with Mathlib, from a proved fact library; else a kernel-checked certificate for n < 120 with definitions independent of the Python; `#print axioms` inspected | anything Lean does not certify; a timeout or a missing Lean is a failure, never a pass |
| L4 numerics | every n <= 10^6, then ~190 extremal probes up to 6e17 (primorials, prime powers, large primes) | counterexamples, including ones no sieve reaches |
| L5 replicate | an independent trial-division implementation; comparison with `ladder/catalogue.yaml` | disagreement between implementations; a catalogue match is filed as a rediscovery |
| L6 review | a dossier per survivor; `ladder review` records a named expert's verdict | the system never confirms a result itself |

The domain is inequalities between arithmetic functions: tau, sigma, phi,
omega and rad of n. It was chosen because every claim in it is exactly
checkable, and both core Lean 4 and Mathlib can define all five functions.

Every candidate ends in one status. Only the last one counts towards
`--target`:

| status | meaning |
| --- | --- |
| `rejected_L2` ... `rejected_L5` | failed that level |
| `rediscovery` | equivalent to a catalogue entry |
| `proved_from_known` | proved in Lean 4 + Mathlib for every n >= n0, from the fact library: a theorem, derivable from known facts by construction |
| `derived_from_known` | holds at every random point satisfying the catalogued facts, but not proved |
| `awaiting_expert_review` | passed L1-L5, not derivable by either test, not in the catalogue |

```bash
export LADDER_LEAN=/path/to/lean          # Lean 4.22.0 (what ladder/lean pins); or lean on PATH
(cd ladder/lean && lake exe cache get && lake build)   # optional: Mathlib (~6 GB) + fact library
python -m ladder.cli validate              # Lean level on known true and false statements
python -m ladder.cli run --target 11       # until 11 await review, or --max-minutes
cat ladder_runs/local/REPORT.md            # outcomes, rejection reasons, dossier links
python -m ladder.cli review KEY --verdict rejected --reviewer "Name" --note "known: ..."
```

What a pass means, and what it does not:

- **A Mathlib proof is a theorem, and never a discovery.** `ladder/lean`
  pins Mathlib to Lean 4.22.0 and proves 24 facts (`LadderProofs/Facts.lean`,
  standard axioms only), such as sigma(n) >= n + tau(n) - 1 and
  phi(n) * 2^omega(n) >= n. Each round's candidates go into one Lean file;
  each is tried for every n >= n0 by evaluating n = 1 and running
  `nlinarith` over the facts. Whatever this proves follows from the facts,
  so it is filed as `proved_from_known`. Its value is a certificate: the
  sampling test only *suggests* derivability; the proof establishes it. In
  the example run ([`examples/ladder-run/`](examples/ladder-run/REPORT.md)),
  136 of 18,560 candidates were proved for every n when the run stopped (with
  the 18 facts it had then); the 11 survivors were each tried and not proved.
  A follow-up pass proved those 11 as well (next but one point).
- **Growing the fact library is how survivors get explained.** Before a
  fact is proved in Lean, its effect is measured: add it to the sampling
  test and count how many survivors become derivable. Of ten true candidate
  facts tried against the 11 survivors of the first Mathlib run, the classic
  bounds (Hardy-Wright, sigma + phi >= 2n, tau^2 <= 4n) explained none; two
  elementary ones, phi(n) rad(n) + n <= n rad(n) and
  2^(omega(n)+1) <= rad(n) + 2, explained 5. Those two and two helpers were
  proved and added. With them Lean proves 2 of the 11 outright. Three more
  follow from the new facts only by a degree-3 argument (e.g.
  n rad >= 4 phi reduces to n (rad - 2)^2 >= 0), beyond `nlinarith`'s
  pairwise products. More facts also make each attempt slower: about 10 s
  with 18 facts against 3 s with 14. A fresh run to 11 survivors then took
  18,080 candidates instead of 8,240, and 6 of its 11 survivors were the 6
  the measurement had said need other facts.
- **What the fact library cannot prove is tried again by a case split.**
  For prime powers (omega(n) = 1), `prime_power_facts` gives rad, phi and
  sigma exactly in terms of n and the prime p, and separates n = p from
  n >= p^2, so the goal is a polynomial inequality in n, p and tau. The case
  omega(n) >= 2 is tried with the fact library plus omega(n) >= 2. On the 11
  survivors of the previous run it proved 1
  (`4n - 2 <= 2 * 4^omega + rad * sigma - 8`, which the sampling test had
  not flagged: the first proof that test missed); it costs about 75 s per
  candidate. In the example run it proved 2 candidates, both survivors of
  the previous run; 10 of its 11 survivors carry over from that run, and the
  run took 79.6 min against 31.5. The obstacle is now the omega >= 2 case: the sampling test
  finds it derivable for only 3 of the 11, and bounds that would help there
  (rad at least the product of the first omega primes, phi / n at least
  prod (1 - 1/p_i)) explained at most 1 more each when measured.
- **The 11 survivors of the example run were then proved by hand; none was
  false.** A follow-up pass on that run (no new candidates) proved six more
  facts in `Facts.lean` for the omega >= 2 case: n <= (omega + 1) phi,
  2^omega omega <= rad + 2, rad tau <= 2^omega n,
  3 n 4^omega <= 4 rad sigma, 2 * 2^omega n <= phi rad + 3 omega n and
  3 rad + 5 <= 3 omega phi + 4 * 2^omega (the last two for n >= 2). The last
  two need the shape of a set of primes (`prime_set_shape`: up to four
  primes are x+2, y+3, z+5, v+7; five or more satisfy
  prod p <= card * prod (p - 1)), which is what `nlinarith` could not
  supply. With the 24 facts the automatic prover proves 8 of the 11 (three
  of them are one of the new facts restated); the other 3 have hand-written
  proofs (`survivor_<key>` in `Facts.lean`), one using
  `squarefree_or_tau` (rad = n, or 3 * 2^omega <= 2 tau). All 11 are filed
  as `proved_from_known`: theorems from elementary facts, not discoveries,
  and the example run now has none awaiting review. The 11 took 396 s
  through the automatic prover with 24 facts. Two of the new facts are in
  the catalogue; `catalogue.yaml` says why the other four are not.
- **The other survivors are checked only below 120 in Lean.** Without a
  proof, L3's outcome is `certified_bounded`: the kernel has checked n < 120
  with definitions independent of the Python code. That gives independence
  from Python bugs, not generality, and the dossier states the range.
- **Without Mathlib the ladder still runs.** L3 falls back to the bounded
  certificate, and consequences of the facts are filed as
  `derived_from_known` without a proof. The tests that need Mathlib skip.
- **"Awaiting expert review" is not "discovered".** A survivor is true where
  it was checked, sharp, not derivable from the catalogue by the
  random-substitution test, not proved from the fact library, and not in
  the catalogue. The catalogue holds 23 entries. In practice survivors are
  elementary inequalities that the catalogue happens not to cover. Novelty needs OEIS, MathSciNet and a
  person; significance needs a person.
- **Each filter in L2 and L4 was added because a run without it filled the
  queue with junk.** Without the consequence test, the first 12 "survivors"
  were catalogue results times a constant (`phi * 2**omega <= phi * tau`).
  Without the sharpness rule, a bound attained only at n = 3 and 4 passed.
  Without extremal probes, `2 * 2**omega + 1 < 4 * omega**2 + 2 * omega`
  passed n <= 10^5 and fails at n = 510510. The tests pin each of these.

## World problems model

`worldsim/` is a second, separate model that shares sciscout's provenance
machinery. It simulates ten global problems from 2025 to 2050 -- climate, war,
extreme poverty, hunger, pandemics and drug resistance, biodiversity, water and
sanitation, displacement, AI governance and inequality -- as one coupled system.

```bash
python -m worldsim.cli fetch     # refresh data/world from World Bank, OWID and NASA
python -m worldsim.cli run       # three scenarios -> examples/world-problems-simulation.md
python -m worldsim.cli run --lever peacebuilding=1 --lever development=0.5
```

Baseline rates of change are fitted from 18 global series in
`data/world/observed.csv`, each with its URL and retrieval date in
`manifest.json`. Figures that exist only in agency reports sit in
`data/world/sourced.yaml` with a citation each. The links between problems and
the effect of each policy lever are in `worldsim/params.yaml`, and almost all of
them are graded `assumed`.

**It is not a forecast.** 34 of its 43 uncertain inputs are judgement calls, and
the report says for every result how much of the spread rests on them. It is
built to answer two narrower questions: where measured trends lead if they
persist, and which conclusions would survive a change of assumptions. The worked
output, including where the model disagrees with published projections, is in
[`examples/world-problems-simulation.md`](examples/world-problems-simulation.md).

## formalize: propositions in words to Lean 4

`formalize/` turns a proposition stated in words, in any language and on any
subject, into a Lean 4 proposition.

```python
from formalize import formalize

result = formalize("Every even number greater than 2 is a sum of two primes.")
if result.ok:
    print(result.lean)         # a complete file: def statement : Prop := ...
    print(result.assumptions)  # choices the sentence left open
else:
    print(result.status, result.problems)
```

Claude drafts the statement, Lean checks it against Mathlib, a second request
that never sees the sentence puts the Lean code back into words, and a third
lists every difference in meaning. Any objection sends the draft back, up to
`max_rounds` times. Words with no mathematical definition become explicit
parameters: "All men are mortal" gives
`def statement (Person : Type) (Mortal : Person → Prop) : Prop := ∀ x, Mortal x`.
A false sentence translates to a false proposition. Nothing is proved.

**`ok` is strong evidence, not proof.** Lean decides whether a statement is well
formed. Whether it means what the sentence means cannot be decided by any
algorithm, and here the judge is a model that can share the drafter's blind
spots. Read `reading`, `assumptions` and `vocabulary` before relying on a result.
Generated terms are filtered for commands before Lean sees them, and Lean does not
inherit API keys, but this is not a sandbox: isolate it for untrusted input.

Setup needs [Lean 4](https://lean-lang.org/install/) and a built Mathlib project:

```bash
pip install -e ".[llm]"
git clone --depth 1 -b v4.37.1 https://github.com/leanprover-community/mathlib4
(cd mathlib4 && lake exe cache get)
export FORMALIZE_LEAN_PROJECT="$PWD/mathlib4"
ant auth login   # or set ANTHROPIC_API_KEY, ant CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart
```

The tests that use the real compiler run only when `FORMALIZE_LEAN_PROJECT` is set.

### What has been tested

The unit tests script the model. The request path to the Claude API
(`formalize.translate.claude`) has never been run: no API key was available.

One fidelity measurement has been made with the model roles played by Claude
agents outside the module (protocol below, fixed before any draft was scored;
results follow it).

**Protocol.** Benchmark: miniF2F, the 488 informal statements paired with Lean 4
statements in `datasets/minif2f.jsonl` of `deepseek-ai/DeepSeek-Prover-V1.5` at
commit `2c4ba9119eef74d0d611f494261b2c5bae98c69a`. Sample: 40 names drawn with
`random.Random(20261227).sample(sorted(names), 40)` before any drafting. The
reference Lean statement of an item was not read until that item's loop had
finished. `formalize()` itself ran, with `max_rounds=4`, real Lean
(v4.37.1, Mathlib `v4.37.1`) and an injected `ask` that replays recorded
answers. Drafts were written by the agent running the experiment under
`DRAFT_SYSTEM`; read-backs and reviews by fresh agent sessions that received
only the prompt the module built (`READ_BACK_SYSTEM`/`REVIEW_SYSTEM` plus the
module's prompt text), in batches.

Outcomes, defined in advance:

1. *Compiles*: the first draft, and the final draft, pass the module's Lean
   checks.
2. *Loop verdict*: `faithful` (`ok`), `failed`, or `not_a_proposition`.
3. *Agreement with the reference*, for every item with a final draft. The
   reference theorem's type is taken with `type_of%` and Lean is asked for
   `draft ↔ reference` with a fixed list of cheap tactics. A proof counts as
   *mechanical* agreement only if the same tactics do not prove the reference
   by itself, since any two provable statements are equivalent and every miniF2F
   reference is a theorem. All other items are compared by hand and reported
   as a separate, weaker class: *same* (identical up to binder order, naming and
   equivalent encodings of one domain), or *different* with a one-line
   diagnosis and a note on which side departs from the informal text.
4. *False accept*: verdict `ok` and meaning different from the reference.

Proportions are reported with 95% Clopper-Pearson intervals.

**Results** (2026-12-27, n = 40).

| Outcome | Count | 95% interval |
|---|---|---|
| Declined as `not_a_proposition` (never sent to Lean) | 2/40 | 1% to 17% |
| First draft passes the Lean checks, of drafts sent to Lean | 38/38 | 91% to 100% |
| Loop verdict `ok`, in round 1 | 38/40 | 83% to 99% |
| Loop verdict `failed` | 0/40 | 0% to 9% |
| `ok` and mechanically equivalent to the reference | 8/38 | 10% to 37% |
| `ok` and same as the reference by hand | 12/38 | 18% to 49% |
| `ok` and equivalent to the reference only by an argument | 7/38 | 8% to 34% |
| `ok` and different in meaning from the reference | 11/38 | 15% to 46% |
| ...of which the draft, not the reference, departs from the text | 1/38 | 0% to 14% |

The two declined items (`imo_1990_p3`, `imo_1961_p1`) are instructions whose
informal text contains no answer; their references assert one.

Lean proved `draft ↔ reference` for 21 items, but for 13 of them the same
tactics prove the reference alone, so only 8 count as mechanical. One reference
(`induction_pord1p1on2powklt5on2`) does not elaborate on this Mathlib even after
a syntax-only port (`∑ x in s` to `∑ x ∈ s`, `Complex.abs` to the norm) and is
counted as same by its evident intention. The class "equivalent only by an
argument" was not in the protocol; it was added because seven pairs differ in
form but not in content: `mathd_numbertheory_780` (reference assumes `0 ≤ x`
and uses `%`), `mathd_numbertheory_690` (reference adds a redundant `0 < a`),
`mathd_algebra_55` (ℝ variables against a ℚ literal), `mathd_algebra_433` and
`mathd_algebra_139` (draft requires the defining formula only on its domain),
`imo_1968_p5_1` (draft adds `0 ≤ f x - f x ^ 2`, which the equation implies),
`amc12a_2003_p5` (draft adds `0 < A`; `Nat.ofDigits` against the expansion).

The 11 false accepts measured against the reference:

| Item | Diagnosis |
|---|---|
| `mathd_numbertheory_320` | Draft: `n` satisfies the conditions iff `n = 34`. Reference: only that any such `n` is 34. Reference weaker. |
| `mathd_numbertheory_13` | Draft asserts that the two smallest solutions exist; reference takes them as hypotheses. |
| `mathd_numbertheory_765` | Draft `IsGreatest`; reference only the upper bound. Reference drops attainment. |
| `amc12a_2020_p15` | Same: reference drops attainment. |
| `mathd_algebra_28` | Same, and the reference assumes `f x ≤ 0` for some `x`, not a root. |
| `amc12a_2010_p22` | Draft `IsLeast`; reference only the lower bound. |
| `amc12a_2020_p10` | Draft states unique existence and requires the logarithms to be defined. Reference has neither and is false at `n = 1` (`log 0 = 0`). |
| `induction_sum_odd` | Reference is `(∑ 2k) + 1 = n²` with no `0 < n`: false at `n = 2`. |
| `mathd_numbertheory_343` | Reference parses as `(∏ 2k) + 1`: false. |
| `mathd_numbertheory_35` | Reference assumes `∀ n, n ∣ Nat.sqrt 196` and sums an arbitrary set: vacuous. |
| `amc12a_2020_p7` | Both replace the solids by arithmetic. Reference applies `a` to `k ^ 2`: false. The draft, `Σ 6k² − 2 Σ k² = 658`, is a formula derived from the text and not a statement about the tower, and the review accepted it. |

The five defects of references stated as false or vacuous were confirmed in
Lean. So the disagreement rate with the reference (29%) mostly measures the
reference. The diagnoses in the last column of the first table were made by the
agent that wrote the drafts and are not independent.

Two checks were added after the results were seen. The review had accepted all
38 drafts, so 8 drafts with planted errors (dropped hypothesis, strict for
non-strict, bound without attainment, ℕ division, swapped terms, dropped
positivity, ℤ for ℕ, swapped quantifiers) and 2 unchanged drafts went through
the same loop: the review rejected 8/8 (63% to 100%) with the planted error
named, accepted 2/2, and the loop returned `ok` in round 2 once the draft was
corrected (the round-2 read-back and review prompts were byte-identical to
ones already answered, and those answers were replayed). Four contested drafts
were also reviewed one per session, with `REVIEW_SYSTEM` appended to the
session's system prompt; all four were accepted again.

**Limits.** The roles were played by Claude agents in a harness, not by API
requests from the module: `claude()`, its structured output and its effort
setting were not exercised. Read-backs and reviews were answered 6 to 10 per
session, with the module's system text given inside the user message. The
drafter and both readers are the same model family, and miniF2F is public, so
the drafter may have seen these statements in training: the figures are an
upper bound on fidelity for unseen statements. All texts are short competition
problems; none needed vocabulary parameters or auxiliary definitions. No draft
failed Lean or review in the main run, so retries were exercised only by the
planted errors. With n = 40 a true false-accept rate of up to 14% is compatible
with the one case observed. Recorded answers, prompts and Lean reports were not
committed; the sample is reproducible from the seed and commit above.

## Quick start

```bash
pip install numpy pyyaml requests pytest

# Generate a synthetic demo corpus (no network required)
python scripts/make_demo_corpus.py

# Find research directions with no labels, route and rank them
python -m sciscout.cli discover --corpus data/demo_corpus.json --evaluate --rank

# Rank research directions, with intervals on priority and rank
python -m sciscout.cli rank --corpus data/demo_corpus.json --resamples 200
python -m sciscout.cli sensitivity --corpus data/demo_corpus.json

# Model one direction's investment case
python -m sciscout.cli model --corpus data/demo_corpus.json \
    --track solid-state-sodium --tam 12e9 --check 5e6 --ownership 0.15

# Full markdown report
python -m sciscout.cli report --corpus data/demo_corpus.json --out report.md

# Compare scenarios for one direction
python -m sciscout.cli scenarios --file examples/sodium-battery-scenarios.yaml

# What commercialisation priors exist, and how well sourced they are
python -m sciscout.cli sectors
```

With outbound network access, harvest real data instead:

```bash
python -m sciscout.cli harvest --source openalex \
    --query "solid state sodium battery electrolyte" \
    --track solid-state-sodium --sector energy_hardware \
    --out data/sodium.json --limit 500
```

A worked example produced entirely from the synthetic corpus is in
[`data/example_report.md`](data/example_report.md).

## Honest limitations

These are the things most likely to mislead you. None are hidden in the code.

1. **The shipped priors are mostly seed values, not findings.** Stage durations,
   costs and success rates in `sciscout/priors/sectors.yaml` are marked
   `assumed` where they are judgement calls and `sourced` where they come from a
   named reference. Even the sourced ones are flagged `needs_review` — the
   biopharma clinical transition rates are well-known headline figures, but a
   figure you have not checked against its original is one you are borrowing,
   not one you know. Any ROI number produced on the defaults will report itself
   as resting almost entirely on assumption wherever it rests on inputs at all.
   That is the system working, not failing.

2. **The demo corpus is synthetic.** All 1,174 records in
   `data/demo_corpus.json` are machine-generated, with `synthetic:` identifiers and
   placeholder authors, spanning 16 planted directions across energy, biopharma,
   semiconductors, software and agriculture. It exercises the pipeline and gives
   discovery something measurable to be scored against. It tells you nothing about
   any real field.

3. **Clustering is mostly lexical.** `discover` groups papers that use the same
   words, so a shared methods vocabulary can pull unrelated work together, and one
   idea pursued in two vocabularies splits unless the works carry reference lists
   that tie them. The shared-reference signal and the scalable method are both
   tested on synthetic corpora only; neither has been run on real abstracts,
   because this was built without network access. `--sensitivity` is the check to
   run first on real data.

   **On real titles the shipped `discover` over-splits badly enough to cost more
   than coding by hand**, and `recovery_rate` did not show it: 1.00 on a
   clustering of about 900 clusters per 6,000 titles that cost an analyst about
   twice the manual figure (`experiments/discovery_real/RESULTS.md`). That
   experiment used titles only, two corpora, and the dense method without
   reference lists. The "16 of 16" on the demo corpus is a regression check, not
   evidence of performance. `--evaluate` now reports first-pass accuracy and
   analyst cost against manual coding beside recovery; both need labels, and the
   cost rests on assumed analyst times. The default threshold has not been
   re-tuned in response.

4. **Foundationality is a lexical proxy unless the corpus carries references**,
   and even then it sees only citations between tracked directions.

5. **Stages are sequential unless you say otherwise.** No overlap is assumed by
   default, so default timelines are biased long.

6. **Market models are placeholders until you supply real ones.** `MarketModel`
   and `DealTerms` ship with clearly-labelled defaults so a track can be modelled
   end to end the moment it is ingested. They are scaffolding.

7. **Mean NPV can rank an early-stage programme above a late-stage one**, because
   failing at discovery is cheap and failing in Phase III is not. This is real,
   not a bug, and it is why the platform reports NPV and MOIC side by side rather
   than collapsing to one figure of merit. There is a test pinning this
   behaviour so nobody later "fixes" it into agreeing with intuition.

8. **Inferred readiness is wide, and it now shows.** From abstracts alone the TRL
   belief is close to its prior. Because every draw starts at a sampled TRL, a few
   percent of draws start with nothing left to develop, at the same entry terms
   as the rest — an early-stage price for a finished technology. On the demo
   corpus those draws carry between 9% and 45% of the expected multiple. The report
   prints that share for each direction; an analyst `trl_override` removes it.

9. **The variance attribution is for NPV in dollars.** It is dominated by
   whatever has the heaviest tail, and the per-input shares are estimated by
   binning, so small shares are noisy. The gate-luck / input split is exact.

## Layout

```
sciscout/
  provenance.py          Grade / Provenance / Estimate / ProvenanceLedger
  models.py              Work and Track
  pipeline.py            corpus -> ranked investment cases
  discovery.py           unsupervised clustering into candidate directions
  classify.py            routing to a commercialisation model, and coverage gaps
  scenarios.py           named scenarios, provenance-enforced config, comparison
  report.py              markdown rendering
  cli.py                 discover / harvest / rank / model / report / scenarios / sectors
  sources/               arxiv, openalex, local JSON corpus
  scoring/               citation baseline, importance and urgency, TRL inference
  commercial/            TRL -> stages, costs, timelines, constraints
  invest/                distributions, investment case, Monte Carlo engine
  priors/sectors.yaml    commercialisation priors, graded by provenance
autoscout/
  config.py              the bounded configuration the agent may change
  scout.py               gather: arXiv (live) or replayed stream (offline)
  triage.py              flag new papers for reading, by topic
  mining.py              learn emerging vocabulary from new papers
  proposers.py           mutation / literature / Claude proposers, bandit
  bench.py               per-item benchmarks, tune/holdout/sealed splits
  gate.py                paired-bootstrap acceptance gate
  loop.py                the self-iteration cycle
  cli.py                 init / cycle / run / status / queue / label
docs/RESEARCH_PLAN.md    research questions, results, roadmap for autoscout
ladder/
  conjecture.py          whitelisted grammar, exact evaluation, Lean rendering
  functions.py           tau, sigma, phi, omega, rad: sieve and trial division
  l1_propose.py          enumerative, repair and LLM proposers; shared memory
  l2_refute.py           counterexamples, triviality, consequence and sharpness tests
  l3_lean.py             Mathlib proofs for all n; Lean 4 bounded certificate
  lean/                  Lake project: Mathlib pin and the proved fact library
  l4_numerics.py         range to 10^6, extremal probes, equality-set classes
  l5_replicate.py        independent replication, catalogue comparison
  l6_review.py           dossiers and recorded expert verdicts
  catalogue.yaml         known results, each with provenance
  pipeline.py, cli.py    the loop and its run-until stopping rule
examples/                worked scenario file and its comparison output
scripts/                 synthetic corpus generators, autoscout ablation
tests/                   206 tests across sciscout, autoscout, airadar, worldsim, cosmos
worldsim/
  fetch.py               download the observed global series
  model.py               trend fitting, the coupled simulation, lever experiments
  report.py              markdown and JSON output
  params.yaml            couplings, lever effects and scenarios, graded by provenance
formalize/
  translate.py           draft, elaborate, read back, compare
  lean.py                run Lean in a Mathlib project
data/world/              observed series, manifest, cited report figures, results
airadar/                 self-tuning radar for the fastest-growing AI apps
cosmos/                  data and simulations for ten open problems in cosmology
open-problems-sim/       numerical experiments for ten open mathematical problems
aisci-verifiers/         verifier suite and autonomous-science prototypes
world-understanding/     study: how learning machines model a complex world
ai2035/                  20 foundational AI science questions for 2035
research/                AI-100 question papers and Human Frontier Mission projects
experiments/             discovery validated on real titles
reports/, research_notes/  frontier technology trends and 2027-2031 forecasts
```

## Tests

```bash
python -m pytest tests/ -q
```

The suite asserts the modelling claims directly, not just that the code runs:
abandoned programmes accrue no downstream cost, capital-hungry programmes dilute
early investors, sensitivity analysis recovers a driver that was deliberately
planted, missing citation data is scored as absent rather than zero, a two-year
publication history is refused as a trend, a scenario file cannot introduce a
number without saying where it came from, and discovery recovers 16 of 16 planted
directions on a corpus built with adjacent topic pairs. Also: a draw starting at
a higher TRL does not pay for the stages below it, a first stage larger than the
entry round dilutes, overlap saves time on success and costs money on failure,
the exact variance split matches the simulated variance, a track that dominates
its discipline is not scored against itself, shattering every direction keeps
purity at 1.0 but not the adjusted Rand index, and the scalable clustering agrees
with the exact one.


# airadar: the AI app radar

A second tool in this repo, built on the same provenance discipline. It collects
signals on AI applications every day, ranks the fastest-growing ones, groups
them into directions, generates innovation hypotheses, and **grades its own
forecasts and tunes itself on the result**.

```
collect             ->  score growth   ->  directions,     ->  forecast and    ->  tune one knob
(live APIs, inbox       (measured,         emergent           score matured       by backtest,
 from agent web         stated,            groupings,         forecasts           if the evidence
 research)              reported)          hypotheses                             clears the bar)
```

**Growth is derived, never stored.** Observations are append-only and dated;
every score is recomputed from them with an `asof` date that hides the future.
That is what makes backtesting honest: replaying a past day sees exactly what
was known that day.

**Three grades of growth evidence.** A *delta* between two of the radar's own
snapshots is measured. A *period* gain ("+4,774 stars this week") is stated by a
source. A *reported* growth rate ("ARR tripled") is a company's chosen framing.
Each carries a trust weight, and every number reaches the report labelled with
how it was obtained.

**Comparable across kinds by percentile.** Stars and revenue cannot be compared
directly. Relative growth (log-growth per day) is ranked across everything;
absolute velocity is ranked only within its own metric family. Thin evidence is
shrunk toward the median, so one page-read claim cannot top the table. A gain of
more than half an app's total in a week is flagged as possible extraction error
or star farming, and discounted rather than dropped.

**Self-iteration is measured, not asserted.** Every day's ranking is recorded as
a forecast. Once its 7-day horizon passes, it is scored against the growth that
followed: Spearman rank correlation, precision@k and rank-biased overlap (RBO,
weighted so the top 25 carry 90%, ties counted at their expected overlap, and
also given rescaled against a random order so pools of 50 and 2,500 apps
compare). RBO is reported, not tuned on. The tuner nudges each
knob one step up and down, replays every matured day with each candidate, and
adopts the best only if it beats the current settings by 0.02 on mean Spearman,
across at least 3 days, winning on two-thirds of them. The yardstick is computed
with fixed default parameters, so the tuner can never move its own target. A
test plants a noisy source in a synthetic world and checks the tuner learns to
discount it, and that it holds still when nothing is wrong.

**Collection works around a sandbox.** Live collectors (GitHub search, Hugging
Face, Hacker News, npm, PyPI) run wherever outbound network is open, such as the
included GitHub Actions workflow. A daily Claude Code session collects through
web tools into a strictly validated inbox (`airadar/INBOX.md`): every
observation needs a source URL and a method, and a malformed file is rejected
whole, not partially loaded. The session then writes the prose analysis and makes
one tested improvement to the system. The procedure and its guardrails are in
`airadar/DAILY_AGENT.md`.

```bash
python -m airadar.cli collect                          # live APIs (needs network)
python -m airadar.cli validate data/radar/inbox/*.json # check inbox files
python -m airadar.cli daily                            # the full daily cycle
python -m airadar.cli recheck                          # apps to re-observe today
```

Reports land in `data/radar/reports/`: `DATE.md` is the radar's own output,
`DATE-analysis.md` the agent's researched commentary on it.
The daily run also refreshes a shared web page of the latest report
(`python -m airadar.cli dashboard` exports its data files; the page template is
`airadar/dashboard_page.html`, and the refresh procedure is step 7 of the
runbook).

### Limitations

1. **The first week has no measured growth.** Until apps are re-observed, every
   signal is a stated period gain or a reported rate, graded `sourced`. The
   report says so. The forecast scorecard and the tuner need about 10 days of
   history before either says anything.
2. **Page reads go through a model.** Numbers read off rendered pages by the
   agent's fetch tool can be mangled; they are graded `sourced`, flagged
   `needs_review`, and re-observation corrects them over time.
3. **Coverage follows the sources.** Open-source repos are easy to measure daily;
   commercial apps are mostly seen through what companies choose to report. A
   direction with no open-source footprint is under-represented.
4. **Opportunities are heuristics.** "Fast and uncrowded" or "open source ahead
   of product" are patterns in the radar's own table, graded `assumed`. They
   generate research questions; the agent's analysis is where they are tested.
