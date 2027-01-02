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
| 2026-12-27 | Q1c | AI for science / formal maths | (same wording) | A + C | 进行中 | Fourth pilot pre-registered before any import was parsed: Lean Pool (`Vilin97/lean-pool` at `01db1d7`), 289 project cards, file-level imports. Prediction, criteria and minimum sizes are in "Q1c Lean Pool pilot" below. | 1 | 1 | |
| 2026-12-27 | Q1c | AI for science / formal maths | (same wording) | A + C | 存活（已试） | Lean Pool pilot is uninformative by its own rule: 4 projects built on by another party in the two groups (minimum 10), and 13 of 289 projects imported by any other project (4.5%, bar 5%). Human 2 of 71, AI 2 of 167, difference +1.6 points (95% -2.1 to +8.6). 8 of the 9 cross-party import lines were committed by the archive maintainer, so an archive's import graph does not show who chose to build on a result. Neither supported nor refuted. Next: reuse by separate repositories (needs a package index or code search, not reachable here) and a review label that is not authorship. | 1 | 1 | Uninformative |
| 2026-12-27 | Q2 | Science of science | (same wording) | D (unify anomalies) | 进行中 | First pilot pre-registered before any AI share was pulled: 74 OpenAlex subfields, two hand-coded (`assumed`) predictors, keyword-based AI share. Coding, prediction, criteria and minimum sizes are in "Q2 OpenAlex pilot" below. | 未排序 | 2 | |
| 2026-12-27 | Q2 | Science of science | (same wording) | D (unify anomalies) | 存活（已试） | OpenAlex pilot is inconclusive by its pre-registered rule; controls pass. 74 subfields: rank correlation of AI share with verification cheapness +0.08 (95% -0.17 to +0.32), with data availability +0.22 (-0.01 to +0.44), difference -0.14 (-0.50 to +0.22). Discordant units (12 cheap-to-verify and data-poor against 15 data-rich and costly): AUC 0.45 (0.21 to 0.69). Every point estimate leans against Q2; none excludes zero. Both predictors are hand-coded (`assumed`) by the model that posed Q2. Next: predictors coded by someone else or taken from a measured proxy, and more units. | 未排序 | 2 | Inconclusive |
| 2026-12-27 | Q1c | AI for science / formal maths | (same wording) | A + C | 存活（已试） | Reservoir index checked (1,026 packages): it gives cross-owner dependencies but no review or provenance label, so the pre-registered groups cannot be formed. No pilot run; see "Q1c Reservoir check" below. | 1 | 1 | |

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

**Reproducing the pilots.** `research/question_ledger_pilots.py fetch DIR`
then `analyse DIR`. Re-run from an empty directory on 2026-12-26, it
reproduced every other figure in this ledger.

### Q1c Lean Pool pilot — 2026-12-27

**Pre-registration (written before any `import` line was parsed or counted).**
What had been seen when this was written: the Lean Pool paper's HTML (sections
1-4, appendices A and G.1, Figure 6), the repository layout, and
`LeanPool/projects.yml` (card fields, provenance counts, author and upstream
owner lists). No reuse count of any kind had been computed.

*Corpus.* `Vilin97/lean-pool` at commit
`01db1d7049cf9668bda1e9e106875ee1278b43e6` (committed 2026-10-07; default
branch head when cloned on 2026-12-27). One repository, 289 project cards, each
project in its own directory `LeanPool/<Project>/`. Each card declares
`provenance`: human 71, AI 167, mix 51 (`observed`). Mathlib contributions were
not used: Mathlib is one library under one human review process, so it cannot
supply a machine-checked-only group.

*What the paper already measured.* In the parts read, Lean Pool reports five
recorded reuse cases (its Table 24) and cites an external declaration-matching
audit (LeanEval) for reuse by outside repositories. It does not split reuse by
provenance or by who does the reusing. Its Table 24 taxonomy is used below:
applying an archived result by import, attributed source copying, explicit
package dependency, and use in later projects controlled by the maintainer.

*Definitions.*

- Unit: one project card. `LeanPool/Basic` (shared utilities, no card) is not
  a unit.
- "Reviewed by a human" is proxied by `provenance: human` (the proofs were
  written by people, so a person has gone through each one). "Machine-checked
  only" is proxied by `provenance: AI` (admission needs only the kernel,
  linters and an LLM review). This is the same kind of proxy as in the census
  pilot and confounds review with authorship; at least one AI card
  (`sendov-conjecture`) says a mathematician directed and reviewed the work.
  `mix` is reported but is not part of the primary contrast.
- Party: the set of names in a card's `authors` and `contributors`, plus the
  owner of `source.github_repo`. Two projects belong to the same party (the
  same producing pipeline) if these sets intersect. AI systems and
  organisations named as authors (for example "OpenAI", "Aristotle") stay in
  the set, so two projects sharing one count as one pipeline.
- Reuse edge: a `.lean` file under project B's directory has an `import` line
  naming a module under project A's directory, A ≠ B. Index files
  (`LeanPool.lean`, `LeanPool/<Project>.lean`, `Imports.lean`) are read like
  any other file only if they sit inside a project directory; the root
  `LeanPool.lean` is outside all projects and is ignored.
- Primary outcome for a project: built on by another party = at least one
  reuse edge from a project of a different party. Also reported: reused only
  inside its own party.
- Not measured: copied source (the paper's "attributed source copying") and
  repositories outside Lean Pool that depend on it. Both make this an
  undercount of reuse.

*Prediction (Q1c's).* Human-written projects are built on by another party at
a higher rate than AI-written ones; and among projects that are reused at all,
AI-written ones are more often reused only inside their own party.

*My own guess, for the record of calibration:* cross-party reuse is under 5%
in both groups, human somewhat higher, and the pilot ends uninformative or
inconclusive for lack of events (about 60% confident).

*Criteria.*

- Effect size: risk difference (human minus AI) in the primary outcome, with a
  Newcombe 95% interval, and Fisher's exact two-sided p.
- Support: the risk difference is positive and its interval excludes 0; and
  among reused projects the share reused only inside their own party is at
  least as high for AI as for human.
- Refutation: the risk difference is zero or negative and the upper end of its
  interval is below 5 percentage points.
- Anything else: inconclusive; status stays as it is.
- Uninformative (declared regardless of the numbers above) if any of: a group
  has fewer than 30 projects; fewer than 10 projects in the two groups
  together are built on by another party; a positive control fails.
- Positive controls: (a) the parser recovers at least one of the two reuse
  cases the paper describes as building on archived results (the Kurosh
  development on the finite-graph project; polynomial Freiman-Ruzsa on the
  entropy library); (b) at least 5% of all 289 projects are imported by some
  other project, the same bar as in the earlier pilots.

*Declared in advance as secondary, not part of the verdict:* the `mix` group;
a stricter party definition that drops AI-system and organisation names; the
contrast with every edge whose importing project belongs to the archive
maintainer's party removed (the paper's "maintainer-controlled" reuse); a split
by project size (file count, at the median); and, if the repository history
can be fetched, who introduced each cross-party import line.

**Outcome (same day, after the pre-registration above was written).** Figures
are `observed` from `Vilin97/lean-pool` at `01db1d7`; commit authorship is
`observed` from that repository's history up to the same commit.

- Verdict: **uninformative**, by the rule set in advance. Group sizes pass
  (human 71, AI 167). Events fail: 4 projects in the two groups are built on
  by another party, against a minimum of 10. Positive control (b) fails
  narrowly: 13 of 289 projects (4.5%) are imported by any other project,
  against a bar of 5%. Positive control (a) passes: the parser finds Kurosh
  importing the finite-graph project. Q1c is neither supported nor refuted;
  its status does not change.
- Primary contrast, reported because it was promised, not because it decides
  anything: built on by another party, human 2 of 71 (2.8%), AI 2 of 167
  (1.2%), mix 3 of 51 (5.9%). Risk difference human minus AI +1.6 points, 95%
  interval -2.1 to +8.6, Fisher p = 0.58. The interval contains zero and also
  contains differences large enough to matter, so it does not meet the
  refutation criterion either.
- Reused only inside its own party, among projects reused at all: AI 5 of 7,
  human 1 of 3, mix 0 of 3. The direction is the one Q1c predicts; with 10
  projects it is an anecdote.
- The whole archive has 16 project-to-project import edges: 7 inside one
  party, 9 across parties. The script prints all of them.
- Secondary analyses change nothing: the stricter party definition, dropping
  edges into the maintainer's own projects, and dropping edges made only by
  index files all give the same counts. By size, projects with at least 16
  files: human 1 of 25, AI 2 of 96; smaller ones: human 1 of 46, AI 0 of 71.
- Who wrote the import lines. For each of the 9 cross-party edges, the first
  commit adding the import: 8 are by the archive maintainer's account (7 in
  the commit that imported the consuming project into the archive, 1 in a
  build-cost refactor), 1 is by the consuming project's own author
  (`PaperIVCliqueTree` importing the AI-written `BrillNoetherGraphs`). So in
  this archive a cross-project import mostly records the maintainer's
  pipeline joining code up, which is the paper's "maintainer-controlled"
  class. It does not show that the consuming party chose to build on the
  result. A commit author is also not the same as the decision: the paper
  records that Feige's authors had copied the isoperimetry code upstream, and
  the archive turned the copy into an import.
- My own guess (under 5% in both groups, pilot uninformative) was right. This
  is the first of six pilot predictions to hold, and it was a prediction of
  failure.
- Criterion record: the minimum-size rule worked as intended and stopped a
  p-value from being read. But the outcome definition did not survive contact
  with the data: "imported by a project of another party" was meant to
  capture another party's choice, and in a maintained archive it mostly does
  not. Criterion failures on first contact stand at 6 of 6 pilots.

*Deviations from the pre-registration, both made before any count was seen.*
Author names are compared by first and last word, because the cards spell the
same people differently ("David Barros Hulak", "David Hulak"). A project's
entry file `LeanPool/<Project>.lean` is attributed to that project, which the
pre-registration text stated ambiguously; dropping edges that exist only
through index files leaves every count unchanged.

*Limits.* Review is proxied by authorship, as in the census pilot. One
repository and one maintainer, at a commit dated 2026-10-07. Copied code and
repositories outside the archive are not counted. Project age was not
controlled; the size split is the only stratification. The party of a project
comes from its card, which is self-declared.

*What an informative pilot needs, and why it was not run here.* Consumers
that are separate repositories, so that an import is the consumer's own act:
the dependents of many Lean libraries, read from their source files. That
needs a package index (Reservoir) or code search across GitHub; neither was
reachable in this session. It also needs a label for human review that is
not authorship, for instance a recorded review of an AI-written project, as
the `sendov-conjecture` card has. No reachable source offered such a label
for more than a few libraries, so no further corpus was assembled.

*Reproducing.* `python research/question_ledger_pilots.py leanpool DIR`
fetches the pinned commit (about 600 MB) and the commit history, and prints
every figure above. Re-run from an empty directory on 2026-12-27.

### Q2 OpenAlex pilot — 2026-12-27

**Pre-registration (written before any AI share was pulled for a sampled
unit).** What had been seen when this was written: the OpenAlex list of 26
fields and 252 subfields (names only), and one test of the query syntax on
the subfield "Software" (1712), which is in Computer Science and outside the
sample. No count for any sampled subfield, and none for the two control
subfields, had been requested.

*Why this is weak evidence whatever it shows.* Verification cost and data
availability are not in OpenAlex. Both are coded here by judgement, by the
same model that posed Q2. Every code below is `assumed`. The coder was blind
to the counts but not to the world: it already knows, from general reading,
that AI is prominent in fields such as medical imaging or protein structure,
and that knowledge can leak into the codes and into the choice of units. A
hand-coded predictor by the author of the hypothesis is the weakest kind of
test. The bias runs in favour of Q2, so a result for Q2 means little and a
result against it means somewhat more.

*Units.* OpenAlex subfields (each work has one primary topic, each topic one
subfield). 74 of the 252 were chosen by judgement, to spread across the four
domains and to include units where the two predictors disagree. All of
Computer Science is left out, because there AI is the subject, not a tool.
Fields (26 units) were not used: too few, and verification cost varies too
much inside one field (compare radiology and psychiatry inside Medicine).

*Predictors (`assumed`, ordinal 1-5).*

- D, data availability: how much open, standardised, machine-readable data
  exists for a typical research question without new collection. 5 = large
  public archives are the field's default; 1 = data are scarce, private,
  bespoke or not digitised.
- V, verification cost: what it costs an independent party to check a
  typical new claim. 1 = minutes to days on a computer (held-out data, a
  re-run, a proof check); 3 = weeks to months at the bench; 5 = years, a
  trial, or not repeatable at all. "Cheapness" below is 6 - V.
- Discordant units, fixed now: group B (cheap to verify, data-poor) has
  cheapness - D >= 2; group A (data-rich, costly to verify) has
  D - cheapness >= 2. As coded: B has 12 units, A has 15. Spearman
  correlation between D and cheapness across the 74 units is -0.07, so the
  two predictors do come apart in this sample.

| Subfield (OpenAlex id) | D | V | Rationale |
|---|---|---|---|
| Astronomy and Astrophysics (3103) | 5 | 2 | public sky surveys are the default; a classification or detection is checked against archived or follow-up observations |
| Nuclear and High Energy Physics (3106) | 4 | 3 | large collision and simulation datasets, partly open; a claim is checked inside a collaboration analysis chain over months |
| Condensed Matter Physics (3104) | 3 | 3 | some computed databases, most measurements bespoke; a claim needs a sample and a measurement |
| Statistical and Nonlinear Physics (3109) | 2 | 2 | little shared data; most claims are checked by simulation |
| Atmospheric Science (1902) | 5 | 2 | reanalyses and satellite records are public; a forecast is scored against observations within days |
| Global and Planetary Change (2306) | 5 | 5 | the same public climate records; projections are verified only over decades |
| Geophysics (1908) | 4 | 4 | open seismic waveform archives; subsurface and earthquake claims need drilling or waiting |
| Oceanography (1910) | 4 | 3 | float and satellite archives are open; checking needs ship time or seasons |
| Paleontology (1911) | 2 | 4 | specimens are few and physical; claims rest on new finds |
| Organic Chemistry (1605) | 3 | 3 | reaction databases exist but are mostly proprietary; a route is checked by weeks of synthesis |
| Physical and Theoretical Chemistry (1606) | 4 | 2 | large computed quantum-chemistry datasets; a prediction is checked by a higher-level calculation |
| Catalysis (1503) | 3 | 3 | some open computed sets; a catalyst claim needs synthesis and testing |
| Materials Chemistry (2505) | 4 | 3 | open computed materials databases; a material must be made and measured |
| Metals and Alloys (2506) | 2 | 3 | data scattered in papers and firms; checking needs casting and mechanical tests |
| Polymers and Plastics (2507) | 2 | 3 | few open structured datasets; checking needs synthesis and characterisation |
| Algebra and Number Theory (2602) | 2 | 2 | little data beyond small formal libraries; a proof can be checked mechanically or by a referee in weeks |
| Geometry and Topology (2608) | 1 | 2 | almost no datasets; proofs are checked as in algebra |
| Discrete Mathematics and Combinatorics (2607) | 2 | 1 | few datasets; constructions and counterexamples are checked by direct computation |
| Numerical Analysis (2612) | 2 | 1 | no data archives; a method is checked by running it against a reference solution |
| Applied Mathematics (2604) | 2 | 2 | no data archives; claims are checked by proof or computation |
| Mathematical Physics (2610) | 1 | 2 | no data; claims are checked by proof or computation |
| Theoretical Computer Science (2614) | 2 | 1 | few datasets; proofs and algorithms are checked mechanically or by running them |
| Management Science and Operations Research (1803) | 2 | 1 | benchmark instances are small; a solution is checked by evaluating the objective |
| Computational Mechanics (2206) | 2 | 2 | training data must be simulated first; a surrogate is checked against a high-fidelity run |
| Fluid Flow and Transfer Processes (1507) | 2 | 2 | few open datasets; checked against simulation or a rig |
| Control and Systems Engineering (2207) | 2 | 2 | plant data are private; a controller is checked in simulation |
| Electrical and Electronic Engineering (2208) | 3 | 2 | signal and circuit benchmarks exist; designs are checked by simulation or bench test in days |
| Civil and Structural Engineering (2205) | 2 | 4 | monitoring data are sparse and private; full-scale tests are costly and failures rare |
| Aerospace Engineering (2202) | 2 | 3 | little open data; simulation is cheap but wind-tunnel and flight tests are not |
| Renewable Energy, Sustainability and the Environment (2105) | 3 | 3 | weather and grid data are partly open; device and system claims need build and test |
| Nuclear Energy and Engineering (2104) | 1 | 5 | data are restricted; experiments are slow, regulated and expensive |
| Water Science and Technology (2312) | 3 | 3 | gauge and satellite records are partly open; checking needs seasons of field data |
| Structural Biology (1315) | 5 | 3 | the Protein Data Bank is open and standardised; a structure is checked by months of experiment |
| Genetics (1311) | 5 | 4 | sequence archives and biobanks are very large; a variant-effect or causal claim needs slow functional work |
| Molecular Biology (1312) | 4 | 3 | omics archives are open; mechanisms are checked at the bench over months |
| Cell Biology (1307) | 3 | 3 | imaging and single-cell data are growing; claims are checked at the bench |
| Developmental Biology (1309) | 3 | 4 | atlases exist; checking needs organisms and generations |
| Ecology, Evolution, Behavior and Systematics (1105) | 3 | 4 | occurrence databases are open but uneven; field claims need seasons or years |
| Plant Science (1110) | 3 | 3 | genomes and phenotype images are open; checking needs growth cycles |
| Agronomy and Crop Science (1102) | 2 | 4 | trial data are local and private; a claim needs field trials over growing seasons |
| Cognitive Neuroscience (2805) | 4 | 4 | open imaging repositories are large; brain-behaviour claims are costly to replicate |
| Cellular and Molecular Neuroscience (2804) | 3 | 3 | some open atlases; claims are checked at the bench |
| Drug Discovery (3002) | 4 | 5 | open bioactivity databases are large; whether a compound works is known only after years of trials |
| Toxicology (3005) | 3 | 4 | screening datasets are open; in-vivo confirmation is slow |
| Virology (2406) | 4 | 3 | sequence archives are very large; phenotype claims need containment-lab work |
| Microbiology (2404) | 4 | 3 | genome and metagenome archives are open; claims need culture work |
| Radiology, Nuclear Medicine and Imaging (2741) | 4 | 2 | large image archives, access partly restricted; a reading is scored against labels or readers |
| Pathology and Forensic Medicine (2734) | 3 | 2 | slide archives are growing; a diagnosis is scored against a pathologist |
| Ophthalmology (2731) | 3 | 2 | public fundus image sets; grading is scored against labels |
| Dermatology (2708) | 3 | 2 | public lesion image sets; a diagnosis is scored against biopsy or expert |
| Oncology (2730) | 4 | 5 | open cancer genome atlases; treatment claims are verified by survival over years |
| Cardiology and Cardiovascular Medicine (2705) | 3 | 5 | registries and signal sets exist, access restricted; outcome claims need trials |
| Epidemiology (2713) | 4 | 5 | surveillance and registry data are extensive; causal claims need trials or long cohorts |
| Psychiatry and Mental health (2738) | 2 | 5 | data are small and sensitive; outcomes are soft and slow |
| Surgery (2746) | 2 | 4 | data sit in hospital records; outcome claims need prospective series |
| Pharmacology (medical) (2736) | 3 | 5 | trial and adverse-event registries exist; claims are verified by trials |
| Public Health, Environmental and Occupational Health (2739) | 3 | 5 | survey and administrative data exist; intervention claims take years |
| Economics and Econometrics (2002) | 4 | 5 | national statistics and panels are public; causal claims can rarely be tested by experiment |
| Finance (2003) | 5 | 2 | market prices are abundant and standardised; a prediction is scored out of sample within days |
| Sociology and Political Science (3312) | 3 | 5 | public surveys exist; claims about societies cannot be re-run |
| Demography (3317) | 4 | 4 | censuses and vital statistics are public; forecasts are verified over decades |
| Education (3304) | 2 | 4 | data are local and protected; an intervention claim needs a school year or more |
| Law (3308) | 3 | 4 | statutes and judgments are public text; there is no agreed quick check of a legal claim |
| Linguistics and Language (3310) | 4 | 2 | large text and speech corpora; an analysis is checked against annotation |
| History (1202) | 2 | 4 | sources are partly digitised; a claim is checked by archival work |
| Philosophy (1211) | 1 | 5 | no data; no agreed procedure settles a claim |
| Archeology (3302) | 1 | 4 | finds are sparse and physical; a claim needs excavation |
| Experimental and Cognitive Psychology (3205) | 2 | 3 | datasets are small; an online replication takes weeks |
| Social Psychology (3207) | 2 | 4 | datasets are small; replications are slow and often fail |
| Clinical Psychology (3203) | 2 | 5 | data are small and sensitive; treatment claims need trials |
| Marketing (1406) | 3 | 3 | behavioural data are abundant but held by firms; a field test takes weeks |
| Accounting (1402) | 3 | 4 | filings are public; claims about firm behaviour cannot be re-run |
| Transportation (3313) | 4 | 2 | traffic and trajectory data are abundant; a prediction is scored against the next day's flows |
| Geography, Planning and Development (3305) | 4 | 4 | remote sensing is open and global; planning and development claims play out over years |

*Outcome (`observed` once pulled).* AI share of a subfield = works published
2022-2025 with an abstract whose title or abstract matches any of "machine
learning", "deep learning", "artificial intelligence", "artificial neural
network", "convolutional neural network", "large language model" (OpenAlex
`title_and_abstract.search`, stemmed phrases), divided by all works published
2022-2025 with an abstract, both restricted to works whose primary topic is in
the subfield. Bare "neural network" is left out of the primary term set
because in neuroscience it names the object of study. Secondary outcome:
growth, the same share minus the share for 2014-2017, in percentage points.
A sampled subfield with fewer than 2,000 works with an abstract in 2022-2025
is dropped.

*Prediction (Q2's).* AI share rises with verification cheapness; cheapness
is the stronger predictor of the two; and among discordant units, the
cheap-to-verify, data-poor group B has higher AI share than the data-rich,
costly-to-verify group A. The data-availability account predicts the
opposite ordering of A and B.

*My own guess, for the record of calibration:* both correlations positive and
modest (cheapness about +0.3 to +0.4, data about +0.2 to +0.3), their
difference not distinguishable from zero, discordant contrast near even
because pure mathematics pulls group B down; verdict inconclusive (about 60%
confident).

*Statistics.* Spearman rank correlation of AI share with cheapness and with
D; their difference; each partial rank correlation holding the other
predictor fixed; and for the discordant units the probability that a random
B unit has a higher AI share than a random A unit (AUC; 0.5 = no
difference), with a two-sided permutation p. Intervals are 95% percentile
bootstrap over units, 10,000 resamples, seed 20261227.

*Criteria.*

- Support: all three of: correlation with cheapness positive with interval
  excluding 0; cheapness minus data correlation positive with interval
  excluding 0; discordant AUC above 0.5 with interval excluding 0.5.
- Refutation: the cheapness minus data difference has an interval entirely
  below 0, or the discordant AUC has an interval entirely below 0.5.
- Anything else: inconclusive.
- Uninformative (declared regardless of the above) if any of: fewer than 30
  units kept; fewer than 8 units kept in either discordant group; the
  absolute rank correlation between D and cheapness among kept units is 0.8
  or more; a control fails. Controls for the outcome measure, both outside
  the sample: the AI share of the subfield "Artificial Intelligence" (1702)
  is at least 3 times the sample median; the AI share of "Classics" (1205)
  is at or below the sample median.
- Status rule, fixed now: support or inconclusive leaves Q2 at 存活（已试）,
  because of the hand coding. Refutation with controls passing moves Q2 as
  worded to 淘汰, since the coding bias favours Q2.

*Declared in advance as secondary, not part of the verdict:* the growth
outcome; the wider term set that adds bare "neural network"; the sample
without the Mathematics field and Management Science (most of group B is
mathematical, so "close to computer science" is a rival explanation of
anything group B shows); AI share ranked within each of the four domains.

*Not controlled, known in advance.* Closeness to computer science; field
size; how often a field's abstracts name their method; OpenAlex topic
assignment errors; abstract coverage differing by field. A keyword share
measures how much a field writes about AI, which is not the same as where
AI does the research.

**Outcome (same day, after the pre-registration above was written).** OpenAlex
was queried on 2026-12-27 UTC (24 grouped-count requests). Counts and shares
are `observed` from those responses; D and V remain `assumed`. OpenAlex counts
change daily, so a fresh fetch will not reproduce the figures to the last
digit.

- Verdict: **inconclusive**, by the rule set in advance. Q2 is neither
  supported nor refuted; status 存活（已试）.
- The pilot is informative by its own rule. All 74 coded subfields were kept
  (the smallest, Developmental Biology, has 2,141 works with an abstract).
  Discordant groups: B 12, A 15. Rank correlation between the two predictors
  -0.07. Controls: "Artificial Intelligence" has an AI share of 40.78%, 17.8
  times the sample median of 2.29%; "Classics" has 0.02%.
- Primary outcome, AI share 2022-2025 (rank correlations, 95% bootstrap):
  with verification cheapness +0.08 (-0.17 to +0.32); with data availability
  +0.22 (-0.01 to +0.44); cheapness minus data -0.14 (-0.50 to +0.22).
  Partial correlations: cheapness given data +0.10 (-0.15 to +0.34); data
  given cheapness +0.23 (-0.01 to +0.46).
- Discordant units, which carry the test: the probability that a
  cheap-to-verify, data-poor subfield has a higher AI share than a data-rich,
  costly-to-verify one is 0.45 (0.21 to 0.69), permutation p = 0.69. Q2
  predicted above 0.5.
- No support criterion is met; no refutation criterion is met. Every point
  estimate leans against Q2 and toward the data-availability account, and no
  interval excludes zero (or 0.5). Neither hand-coded predictor explains
  much: the larger correlation is +0.22.
- Secondary analyses, none part of the verdict. Growth in AI share (73
  units): cheapness +0.05, data +0.23, AUC 0.44; the 2014-2017 shares are
  all near zero, so growth is almost the same variable as the share. Wider
  term set: cheapness +0.13, data +0.20, AUC 0.50. Without the Mathematics
  field and Management Science (66 units): cheapness +0.17, data +0.19,
  difference -0.02 (-0.34 to +0.30); the discordant AUC becomes 0.72 (0.38
  to 1.00) but group B is then 4 units, below the minimum of 8. AI share
  ranked within domain: cheapness +0.00, data +0.20, AUC 0.42.
- Where group B went: Management Science, Statistical and Nonlinear Physics
  and Control and Systems Engineering have AI shares of 10-13%; Algebra,
  Geometry, Discrete Mathematics and Mathematical Physics are under 1%.
  "Cheap to verify" as coded lumps together fields where a prediction is
  scored against data and fields where a proof is checked. Those behave
  differently here. This is a post hoc reading, not a result.
- Rows that do not fit either predictor and that I cannot explain from the
  counts alone: Drug Discovery 23.42% (coded costly to verify), Nuclear
  Energy and Engineering 12.96% (coded data-poor and costly), Dermatology
  and Pathology under 1% (coded cheap to verify). Topic assignment in
  OpenAlex may put AI-heavy topics in unexpected subfields; this was not
  checked.
- My own guess (verdict inconclusive, difference not distinguishable from
  zero, discordant contrast near even) held. The guessed sizes did not: I
  expected cheapness at +0.3 to +0.4 and it is +0.08.
- Criterion record: the criteria gave a verdict without being changed, the
  first pilot of seven where that happened. They were also too demanding for
  the sample: with 74 units the interval on the difference is about 0.36
  wide on each side, so only a very large gap between the predictors could
  have produced support or refutation.

*Deviations from the pre-registration.* None in the analysis. The "sample
median" for an even count is the upper of the two middle values (2.29%); the
controls pass under either.

*Limits.* The predictors are judgement codes by the author of the
hypothesis, on a coarse 5-point scale, never checked by a second coder. The
74 units were chosen by the same judgement. A keyword share measures how
often abstracts name AI, not where AI does the research, and fields differ
in how they name methods. Subfields are large and mixed. Closeness to
computer science, field size and abstract coverage are not controlled.
Units are not independent (neighbouring subfields share journals and
authors), so the bootstrap intervals are, if anything, too narrow.

*What a better test needs.* A verification-cost measure not coded by the
person posing the question: for instance a second, blind coder, or a
measured proxy such as the share of a field's AI papers evaluated on a
shared benchmark, or typical time from submission to a published
replication. Finer units (topics, about 4,500 in OpenAlex) would give more
power but make hand coding impractical, which again points to a measured
proxy. None of these was attempted here.

*Reproducing.* `python research/question_ledger_pilots.py q2 DIR` fetches the
counts into `DIR/q2_openalex_counts.json` with the query date and prints
every figure above; with that file present it re-analyses without the
network. The codes are in `Q2_CODING` in the script.

### Q1c Reservoir check — 2026-12-27

The Lean Pool pilot asked for reuse measured across separate repositories.
Reservoir's package index is public as `leanprover/reservoir-index`; read at
commit `fdec9ae` (2026-12-25). Figures are `observed` from that commit,
computed by a one-off script that is not in `question_ledger_pilots.py`. The
index holds 1,026 packages (the registry pilot had 325 entries, the census
49). It records each package's direct dependencies, which the earlier
manifests did not separate from transitive ones. 822 packages list a direct
dependency; 132 are a direct dependency of some other indexed package; 72 of
a package with a different owner, 32 of those by exactly one. So the index
does supply the cross-repository reuse edges that were missing. It does not
supply the other thing Q1c needs: its metadata (name, owner, description,
keywords, licence, stars, dates) has no field for provenance or human
review. A search of descriptions and keywords for AI or review terms finds
25 packages, self-described and not a review label; 2 of them are used by
another owner and both are tools, not results. By my reading of the
descriptions (`assumed`), most of the 72 are tooling or infrastructure
(Mathlib 605 dependents, checkdecls 80, doc-gen4 62, Batteries 41), and
about a dozen are libraries of results. The pre-registered Q1c minimums (30
units per group, 10 reuse events across the two groups) therefore cannot be
met from Reservoir alone: there is no way to form the two groups. No pilot
was run and the earlier registry pilot was not redone. What would make
Reservoir usable: joining it to an outside label of review, such as Lean
Pool's provenance cards or the census list, for packages present in both.
That join was not attempted.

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

Added 2026-12-27:

- Lean Pool repository: https://github.com/Vilin97/lean-pool
- Lean Pool paper, read in HTML (sections 1-4, appendices A and G.1, Figure 6): https://arxiv.org/html/2609.25199
- OpenAlex API (fields, subfields, grouped work counts), queried 2026-12-27: https://api.openalex.org
- Reservoir package index: https://reservoir.lean-lang.org , https://github.com/leanprover/reservoir-index
