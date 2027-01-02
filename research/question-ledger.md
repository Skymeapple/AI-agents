# Question ledger

Append-only. A status change gets a new row; old rows stay. Status values are
the big-question-engine's own: 存活（未试）surviving, untested / 存活（已试）
surviving, piloted / 远景 long-range / 未核实 novelty unverified / 淘汰
eliminated / 子问题 sub-question / 已被他人提出 already posed by others.

"Surviving" means the process did not eliminate the question. It does not mean
the question is important or correct.

## Run 1 — 2026-12-26 (new run)

**Scope (inferred; confirmed by the user on 2026-12-26, after the run).** The request was "major issues
at the global forefront", which is too wide to search. Narrowed to *what limits
AI-driven scientific discovery*, because this repository's own work
(`aisci-verifiers`, `open-problems-sim`, the Lean projects) sits there. Two
narrowings not taken: measuring frontier AI research ability; coupled global
systemic risks.

**Review.** The adversarial review in step 5 was done by the same model that
generated the questions. It is not an independent review.

**Novelty calibration.** Two known papers were rewritten without their own
vocabulary and searched the same way: Hao et al. (AI expands impact, contracts
focus) and Si et al. (ideation-execution gap). Original found 2/2; same
question found 2/2. With n=2 this is a weak check; "not found in search" still
never means "nobody has studied it".

**User ranking.** Not ranked at step 7 (user was not present). Afterwards the
user chose Q1b to take forward first; Q2 and Q3 remain unranked.

| Date | ID | Field | Question | Operator | Status | Reason or next step | User rank | Model rank | Outcome |
|---|---|---|---|---|---|---|---|---|---|
| 2026-12-26 | Q1 | AI for science / formal maths | Is the backlog of machine-checked but human-undigested solutions transient (median age under 30 days)? | C (obstacle as theorem), found in the data | 淘汰 | Criterion failed stress test 1 (change of measure): age says "transient", flow says "growing". Rewritten as Q1b. | — | — | |
| 2026-12-26 | Q1b | AI for science / formal maths | Are later results built on machine-checked theorems that no human has digested at the same rate as on digested ones? | A + C | 存活（已试） | Same bet as Q1, so a rewrite, not a sub-question. Novelty: partial overlap. Next: dependency-graph reuse rates in a Lean corpus, with digested solutions as positive control. | 未排序 | 1 | |
| 2026-12-26 | Q2 | Science of science | Across fields, does the cost of verifying a claim predict where AI concentrates research better than data availability does? | D (unify anomalies) | 存活（未试） | Novelty: not found in 3 term sets. No pilot: needs field-level bibliometrics (OpenAlex), not reachable this session. Needs fields where data richness and verification cost separate. | 未排序 | 2 | |
| 2026-12-26 | Q3 | AI for mathematics | Holding pre-AI difficulty fixed, is an open problem's chance of AI solution independent of how much human attention it had? | A (negate "low-hanging fruit") | 远景 | Pilot ran; criterion is underpowered (1 event among 76 prize problems). Missing: a pre-AI difficulty proxy with enough events. | 未排序 | 3 | |
| 2026-12-26 | Q4 | AI for science | With a perfect verifier versus a perfect question selector, which raises discovery yield more? | A (negate "verification is the bottleneck") | 已被他人提出 | arXiv 2611.04420 pre-registers verifier strength against discovery quality. | — | — | |
| 2026-12-26 | Q5 | Formal maths | What share of machine-checked AI results prove a statement other than the intended one? | A | 已被他人提出 | Aletheia case study (arXiv 2601.22401) and MechAlign (arXiv 2610.35269) address it. | — | — | |
| 2026-12-26 | Q6 | LLM evaluation | Is the false-pass floor of a panel of LLM judges set by cross-model error correlation? | C | 已被他人提出 | "Nine Judges, Two Effective Votes" (arXiv 2605.29800); arXiv 2609.22512. | — | — | |
| 2026-12-26 | Q7 | LLM peer review | Does the flag-but-accept behaviour of LLM reviewers scale with the base rate of integrity violations in their training reviews? | C | 未核实 | Not searched beyond the map; cannot be eliminated on novelty. No handle found. | — | — | |
| 2026-12-26 | Q8 | Formal maths | Is there a checkable criterion for whether a formal statement matches the intended problem? | C | 淘汰 | Not decidable as written: no falsifying result could be stated. | — | — | |
| 2026-12-26 | Q9 | Mathematics | Is the share of "open" problems already solved in the literature constant across curated problem lists? | E (cost inversion) | 淘汰 | One-sided value: a "no" changes nothing. Done for the Erdős list in arXiv 2601.22401. | — | — | |
| 2026-12-26 | Q10 | AI for science | If execution is 1000x cheaper, what is the base rate at which human-proposed ideas survive execution? | E | 淘汰 | One-sided value; answer predictable from Si et al. (arXiv 2506.20803). | — | — | |
| 2026-12-26 | K1 | AI for science | Can AI agents make novel discoveries without human steering? | control (no operator) | 淘汰 | Not decidable as written; it is the centre of the literature. | — | — | |
| 2026-12-26 | K2 | AI for science | How can automated reviewers of AI-written papers be made reliable? | control (no operator) | 淘汰 | "How" question with no falsifier; already the subject of several 2026 papers. | — | — | |
| 2026-12-26 | Q1b | AI for science / formal maths | (same wording) | A + C | 进行中 | User chose Q1b to take forward. Reuse pilot ran: measure works (positive control 20%), but only 18 undigested proofs were reachable, so the comparison is underpowered. Next: repeat on the Palomar-registered proofs. | 1 | 1 | |
| 2026-12-26 | Q1b | AI for science / formal maths | (same wording) | A + C | 存活（已试） | Not answerable on the Erdős corpus: across authors, 1 of 326 registered proofs is built on by another, digested or not. Needs a corpus whose results depend on one another. Candidates not yet examined: Mathlib contributions, Lean Pool (arXiv 2609.25199). | 1 | 1 | |
| 2026-12-26 | Q1c | AI for science / formal maths | Is reuse of machine-checked results that no human has reviewed confined to the pipeline that produced them, while reviewed results are also built on by other parties? | A + C | 存活（已试） | Rewrite of Q1b after three pilots; same bet, so not a sub-question. Q1b stays open as worded. Novelty: partial overlap (Lean Pool's reuse taxonomy separates maintainer-controlled reuse). Three corpora agree in direction; the reviewed group is tiny (2 libraries). Next: a corpus with many reviewed libraries, and file-level imports instead of package manifests. | 1 | 1 | |
| 2026-12-26 | Q1c | AI for science / formal maths | (same wording) | A + C | 存活（已试） | Correction: the registry pilot undercounted reuse (see the correction note). Corrected figures: used by another owner, digested 6 of 80, not digested 8 of 245, p = 0.12. Direction still fits Q1c; the claim "almost never by anyone else" was too strong. Earlier rows citing "1 of 326" are superseded. | 1 | 1 | |

### Tally

13 rows, 12 distinct candidates (Q1 and Q1b are one question). Surviving 2,
long-range 1, unverified 1, already posed 3, eliminated 5 (plus Q1's original
wording). Both controls were eliminated. Criterion failures on first contact
with data: 2 of 2 pilots (Q1, Q3).

### Pilot record

Data: `teorth/erdosproblems` at commit `73d784c` and its wiki at `c8ad430`
(wiki frozen at 30 June 2026), both read on 2026-12-26. Every figure below is
`observed` from those two files.

**Q1.** Prediction written before looking at ages or history: if formal
verification settles a result, the "open (Lean)" backlog is transient, with a
median age under 30 days and no growth. The count of 83 had already been seen
when the criterion was written; ages and history had not.

- 83 problems carry a Lean-checked solution while their human-assessed status
  is still open. Median age 27 days, so the prediction passed on its own terms.
- By flow it fails. 72 of the 83 are under 60 days old. Over roughly the same
  window (end of October to 26 December) the human-assessed solved count rose
  by 14, from 579 to 593, while Lean-checked solutions rose from 318 to 550.
  The backlog is young because inflow surged, not because it is being cleared.
- Confound found: on 6 October 2026 the site stopped displaying statuses and
  its founder paused new proof claims. The human-assessed status field may have
  slowed for that reason. So this field cannot serve as the digestion measure,
  and Q1b measures reuse in a dependency graph instead.
- The 550 Lean figure mostly covers problems already solved by people (462);
  it is not 550 new results.

**Q3.** Prediction written before running: if AI successes are low-hanging
fruit, prize problems (a pre-AI marker of difficulty set by Erdős) are solved
by AI alone at no more than 0.3 times the rate of non-prize problems.

- Wiki section 1(a), full solutions: 1 of 76 prize problems against 16 of 864
  non-prize problems that were open at the start, a ratio of 0.71.
- With one event the ratio is uninformative; 76 prize problems at a 2% base
  rate give about 1.5 expected events. The criterion cannot separate the two
  hypotheses. Widening to sections 1(a)-1(d) gives 0.15, but those sections mix
  in literature finds and human collaboration.

**Q1b reuse pilot (same day, after the user chose Q1b).** Data:
`google-deepmind/formal-conjectures` at `685248b`, `plby/lean-proofs` at
`8822f7dd`, and five smaller proof repositories, read on 2026-12-26. Figures
are `observed`.

Prediction written before running: Erdős proofs are isolated, so reuse is near
zero in both groups (about 70% confident). The corpus counts as usable only if
the positive control (digested problems) shows at least 5% of proofs imported
by another problem's proof.

- The prediction was wrong. In `plby/lean-proofs` (`src/latest`), 90 of 447
  digested problems with a Lean-checked solution (20%) have a proof file that
  another problem's proof imports. The positive control passes.
- Undigested problems in the same repository: 2 of 18 (11%). Fisher exact
  p = 0.55; within proofs under 60 days old it is 1 of 14 against 25 of 141,
  p = 0.47. The difference cannot be distinguished from zero.
- The five other repositories (463 problem-level proof units) show no
  cross-problem imports at all.
- Limits. All observed reuse is inside one maintainer's repository, so it shows
  a pipeline reusing its own files, not a field building on results. An import
  may reach a helper lemma, not the problem's main theorem. Proof age is the
  database's status date, not the file's date. 791 of the proof links in
  formal-conjectures point to the Palomar registry, which this session could
  not reach; most undigested proofs are there.
- What it says about the question: nothing yet. It shows the reuse measure is
  sensitive on this corpus, which was the open doubt, and that the undigested
  group must come from Palomar to have enough cases.

**Q1b registry pilot (same day).** The user approved network access to the
Palomar registry. Data: the 326 registry entries linked from
`formal-conjectures` at `685248b`, latest version of each, read on 2026-12-26.
Figures are `observed`.

Prediction written before analysis: digested proofs reused at 5-20%,
undigested lower; rates called different only if Fisher's exact test gives
p < 0.05 within an age band holding at least 30 undigested proofs.

- The prediction was wrong in the other direction from the first pilot. Only
  1 of 326 entries is depended on or built on by another entry: 0 of 80 among
  entries for digested problems, 1 of 246 among the rest.
- Every entry depends on Mathlib and its toolchain libraries; a handful add
  one or two utility libraries. The 516 "builds-on" links all point to formal
  statements in `formal-conjectures`, not to another proof.
- The positive control fails (0 of 80, below the 5% bar), so this measure
  cannot detect a difference on this corpus.
- Reading the two pilots together: one maintainer's pipeline reuses its own
  proofs (20%), but independent authors do not build on each other's Erdős
  proofs at all, whether or not a person has digested them. On this corpus
  results compound through Mathlib, not through each other. This is a finding
  about the corpus, not an answer to Q1b.
- 246 of the 326 entries are attached to problems whose human-assessed status
  is not solved; many of these are partial or variant results on open
  problems, so "undigested" here is broader than the database's 83.

**Q1b census pilot (same day, after the user asked for another corpus).** Data:
the 49 libraries pinned in `project-numina/lean-census` `corpora.toml` (2
human-written, 47 AI-generated), each library's `lake-manifest.json` at the
pinned commit, read on 2026-12-26. Figures are `observed`. "Undigested" is
proxied here by "AI-generated", a weaker proxy than the Erdős status field and
one that confounds review with authorship.

Prediction written before looking: both human libraries are required by at
least one other library in the set; at most 2 of the 47 AI libraries are.

- Wrong for the AI libraries: 29 of 47 are required by another library in the
  set. All 29 are FormalFrontier libraries required only by other
  FormalFrontier libraries, i.e. by the pipeline that produced them.
- Required by a library from a different organisation: 2 of 2 human libraries
  (CSLib by Atlas and CSLib Frontier; PhysLib by Atlas), 0 of 47 AI libraries.
  Fisher exact p = 0.0009, but the human group is two libraries and the set
  was chosen by the census authors for another purpose.
- Manifests list transitive packages, so "required" includes indirect
  dependence and does not prove a theorem is actually used.

**Reading the three pilots together.** In each corpus, machine-checked work
that no person has reviewed is reused inside the pipeline that made it (20% in
one Erdős repository; 29 of 47 libraries here) and almost never by anyone else
(1 of 326 registry entries; 0 of 47 libraries). Q1b's wording did not separate
who does the reusing, which is why its first two pilots pointed in opposite
directions. Q1c makes that split the question. This is a pattern in three
convenience samples, not an answer: none has enough reviewed, independently
authored work to compare against.

Predictions made before each pilot were wrong in all three cases (too low, too
high, too low). Criterion failures on first contact with data now stand at 5
of 5 pilots.

**Correction to the registry pilot (same day, found when the scripts were
re-run from scratch for committing).** The registry pilot matched an entry to
its repository by the entry's title. Most titles are descriptive text, so the
match failed for most entries and reuse between entries was undercounted. The
statement that all 516 "builds-on" links point to formal statements was also
wrong; it was read off the most frequent targets only. The original text above
is left as written; these figures replace it. All are `observed`, same data.

- Each entry's own repository is now taken as the one repository it preserves
  but does not list as a dependency (identified for 325 of 326 entries, 234
  distinct repositories).
- Used by a repository belonging to another owner: 6 of 80 entries for
  digested problems (7.5%), 8 of 245 for the rest (3.3%). Fisher exact
  p = 0.12. The positive control now passes the 5% bar, so the measure does
  work on this corpus; the difference is in the direction Q1c predicts but is
  not distinguishable from zero.
- Of the "builds-on" links, 440 point to formal statements and 75 to other
  repositories, among them Mathlib, human-led projects and other proof
  repositories.
- Effect on the reading of the three pilots: cross-party reuse of unreviewed
  proofs is low, not absent (3.3% in the registry, 0 of 47 in the census set).
  "Almost never by anyone else" overstated it. Q1c stands as a question; the
  evidence for it is weaker than first recorded.
- Unit caveat: several entries can share one repository, so an entry counts
  as reused when its repository is used, not necessarily its own theorem.

**Correction to "Reading the three pilots together" (2026-12-27, found while
writing a lay summary).** That passage gives 20% as the in-pipeline reuse of
proofs no person has reviewed. The 20% (90 of 447) is the digested group; the
undigested group in that repository is 2 of 18 (11%). The original text is left
as written.

- Evidence that unreviewed work is reused inside its own pipeline therefore
  rests on the census set (29 of 47 libraries), where "unreviewed" is only
  proxied by "AI-generated". The Erdős repository adds two cases.
- Only two of the three pilots (registry, census) measure reuse by another
  party, so "in each corpus" was also too strong.

**Reproducing the pilots.** `research/question_ledger_pilots.py fetch DIR`
then `analyse DIR`. Re-run from an empty directory on 2026-12-26, it
reproduced every other figure in this ledger.

### Sources

- Survey, verification gap: https://arxiv.org/html/2608.05179v1
- Surveys of AI scientists: https://arxiv.org/html/2507.23276v2 , https://arxiv.org/html/2510.23045v5
- Hao et al., AI contracts science's focus: https://arxiv.org/abs/2412.07727
- AI research agents narrow exploration: https://arxiv.org/pdf/2605.27905
- AI in Science survey coverage (streetlight effect): https://campustechnology.com/articles/2026/09/23/ais-productivity-gains-in-science-tempered-by-time-spent-validating-outputs.aspx
- Ideation-execution gap: https://arxiv.org/abs/2506.20803
- EurekaBench: https://arxiv.org/html/2610.00492
- Station: https://arxiv.org/html/2610.08927v1
- BadScientist: https://arxiv.org/abs/2510.18003v1
- FARS: https://arxiv.org/abs/2606.31651
- Aletheia Erdős case study: https://arxiv.org/abs/2601.22401
- FrontierMath Erdős: https://arxiv.org/pdf/2609.25050
- Verifier strength does not buy discovery quality: https://arxiv.org/pdf/2611.04420
- Nine Judges, Two Effective Votes: https://arxiv.org/pdf/2605.29800
- Agreement Overstates Evidence: https://arxiv.org/pdf/2609.22512
- Human Understanding at Machine Speed: https://arxiv.org/pdf/2612.13798
- Hamilton three-manifold formalization: https://arxiv.org/pdf/2608.21502
- Gleaner: https://arxiv.org/pdf/2612.18066
- Lean Census: https://arxiv.org/pdf/2611.28430
- Rebalancing generation and verification costs: https://arxiv.org/pdf/2605.10425
- Erdős site changes: https://terrytao.wordpress.com/2026/10/06/changes-to-the-erdos-problems-web-site/
- Erdős database: https://github.com/teorth/erdosproblems
- Formal statements and proof links: https://github.com/google-deepmind/formal-conjectures
- Proof repository: https://github.com/plby/lean-proofs
- Palomar registry: https://palomar-registry.org
- Lean Census: https://arxiv.org/abs/2611.28430 , https://github.com/project-numina/lean-census
- Lean Pool: https://arxiv.org/abs/2609.25199

Most of these are preprints read through search summaries, not in full.
