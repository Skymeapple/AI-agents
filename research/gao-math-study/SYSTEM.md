# An integrated system for AI-produced mathematics

This document follows from the audit in [README.md](README.md). It compares how Google DeepMind,
Anthropic and OpenAI produce and check mathematics, lists the failure modes the audit found, and
proposes one system that combines the best part of each lab's practice. The system has a ledger
with explicit acceptance tests, a pipeline, and a research loop. This folder already contains a
small, runnable reference implementation (§5), and the system's first outputs are new results (§6).

Every figure below is either observed in this study (a run, a count, a reading, with the file
named) or sourced from a lab's repository. None is estimated.

## 1. What the three labs built

| | OpenAI | Anthropic | Google DeepMind |
|---|---|---|---|
| Unit of release | 382 result families, 764 manuscripts (`openai/math`); 10 results (`ten-proofs`) | 7 projects, each a standalone Lean project | 71 Lean files (APN), informal agent output (Aletheia), numeric records (AlphaEvolve) |
| Who writes the statement | the lab (473 Comparator challenge files) | the lab (one `Statement`/`Challenge` per project) | for Erdős/OEIS items, a third-party registry (`formal-conjectures`, written before the proofs) |
| Trusted statement size (non-Mathlib code the challenge imports) | median 81 lines; 12 challenges over 1,000 lines; largest 22,404 lines (`catalog/openai_challenges.csv`) | 62–231 lines per project (ISP 62, VP≠VNP 131, ETH 199, zeta23 231) | the registry file, typically one theorem plus a few definitions |
| Second kernel (nanoda) enabled | 2 of 473 configs (`openai/math`); 12 of 12 (`ten-proofs`) | 10 of 10 configs | not used (no Comparator configs) |
| Packaging | one monorepo, 59 Lake packages in the manifest | one Lake project per result, pinned toolchain | one file per result against a pinned registry |
| Novelty check | per-family history file; no systematic search recorded | paper per project; human co-authors for zeta23, 3sum-apsp | Aletheia paper checked its own Erdős output: 9 of 13 already known |
| Deviations from the paper recorded | Lean docs per family | `DEVIATIONS.md` (ISP has a full one) | none |

Each lab is strong where the others are weak:
- **DeepMind's** statements are pre-registered by a third party, so the prover cannot shape them.
- **Anthropic's** trusted statements are small enough to read in full, and every config uses two
  kernels.
- **OpenAI's** breadth comes with a machine-readable Comparator config for every formal claim.

No lab has all three. That is the case for integrating them.

## 2. Failure modes the audit found

Each row is something observed in this study, with the evidence.

| Failure mode | Instance | Evidence |
|---|---|---|
| Rediscovery presented as discovery | 9 of 13 Aletheia Erdős outputs already in the literature; 21 of 58 DeepMind items REDUNDANT | `audits/deepmind.md`, `catalog/deepmind_items.csv` |
| Lean statement weaker than the headline | OpenAI 266 (claims exactly 3 MUBs in dimension 6; proves ≤ 5); 197 (torsion-free case unchecked) | `verification/fidelity_reviews.csv` |
| Trusted statement too large to review | OpenAI `EditApproximation`: 19,169 trusted lines, 1,155 definitions (it contains the algorithm being bounded) | `catalog/openai_challenges.csv` |
| Vacuous conjunct in a statement | OpenAI 293 requires the commutant to be SOT-closed, which holds for every operator | proved: `GAOStudy.ISPBridge.commutant_isClosed_sot` |
| Explicit bound vacuous in the practical range | OpenAI #183 explicit bound is below 1 for every k ≤ 10⁵¹ | proved: `GAOStudy.Ramsey183.explicitBound_lt_one` |
| Concurrent duplicates across labs | ETH false and VP ≠ VNP, OpenAI and Anthropic, same weeks | `README.md` §1 |
| "Duplicates" that are not comparable | Anthropic ISP vs OpenAI 293: neither statement implies the other as written | proved: `GAOStudy.ISPBridge.onL2_bridge`, `fullClaim_of_quasinilpotent` |
| Self-defined models of computation | ETH, 3SUM/APSP, VP ≠ VNP, lattices | `audits/anthropic.md`, `audits/openai.md` |
| Verification-toolchain fragility | the Comparator pinned by `ten-proofs` fails with current `landrun`, which swallows the `--` that lean4export needs (fixed in Comparator v4.34.0) | observed here; workaround in §5 |
| Nothing rebuilt outside the lab | before this study, no independent Comparator run was recorded for any of the three | `README.md` §4 |

## 3. The system

### 3.1 The ledger

Every claimed result is one ledger row. A row records the lab's own claim (sourced) and what an
independent party has checked (observed). Verification is a ladder. Each rung has an acceptance
test that a third party can rerun:

| Level | Meaning | Acceptance test |
|---|---|---|
| V0 | claim only | a manuscript or announcement exists |
| V1 | partial formalisation | some statement in Lean, but not the headline |
| V2 | lab-reported formal proof | the lab publishes a challenge, a solution and a Comparator config |
| V3 | independent rebuild | a third party builds the solution from a clean checkout at the pinned toolchain; `#print axioms` shows only `propext`, `Classical.choice`, `Quot.sound` |
| V4 | independent statement match | a third party runs Comparator (Lean kernel, and nanoda where the config enables it) and it accepts |
| V5 | statement fidelity | a human reads the whole trusted surface and records a verdict: faithful, weaker than the headline, vacuous somewhere, or too large to review |
| V6 | bridged | a Lean theorem relates the statement to an independent formulation (a registry statement, or another lab's statement) |

A rung counts only if the rungs below it hold. V4 implies V3, because Comparator rebuilds the
solution. V5 can fail, and a failed V5 is recorded as a finding, not hidden. V6 is what removes
the "self-authored statement" risk: it is the formal version of "this is the problem everyone
means".

There are two further axes:
- **Novelty**: known / rediscovery / new variant / new resolution of a named problem. Each
  verdict comes with the search that supports it.
- **Gap type**: unformalised / partial / repaired / weaker statement / large trusted surface /
  model-of-computation / asymptotic-only.

### 3.2 The pipeline

1. **Register.** The statement goes into a neutral registry, such as `formal-conjectures`, before
   any proof search. This is DeepMind's practice, and it stops the prover from shaping the question.
   If the statement exists already, the lab writes a bridge (V6) instead of a new statement.
2. **Keep the trusted surface small.** A challenge should import Mathlib and at most one statement
   module. A budget of a few hundred lines, Anthropic-style, is reviewable in an hour. Anything
   larger (an algorithm, a machine model) is published as a separate, separately reviewed
   *definition module* with its own tests and bridges to textbook definitions.
3. **Prove.** Any system, any lab.
4. **Verify (V3–V4).** Run Comparator with both kernels in a clean container, pinned to the
   challenge's toolchain. Run a **negative control** (perturb one statement and confirm that
   Comparator rejects it), so a green result is known to mean something.
5. **Review (V5).** A person reads the trusted surface against the paper and checks three things:
   the quantifiers, whether any conjunct is vacuous, and whether explicit bounds say anything in a
   meaningful range. The verdict goes into the ledger.
6. **Bridge (V6).** Relate the statement to every other formulation of the same problem: the
   registry's and other labs'. Duplicates between labs are settled formally, not by press release.
7. **Novelty check.** A recorded literature search; for Erdős problems, the erdosproblems.com
   status and its "not yet digested by a human" flag.
8. **Queue.** Every failed rung, open gap and adjacent open problem becomes a ranked work item.
   The ranking uses value (a named problem? used downstream?) and tractability (statement size,
   closure size, existing methods).

### 3.3 The research loop

The audit found that the original methods are reusable once someone isolates what each actually
uses:
- DeepMind's multiscale alignment;
- OpenAI's palette recursion;
- Anthropic's block construction;
- the tensor "prices" both OpenAI and Anthropic found.

The loop is:
1. take an original method;
2. state, in Lean, the abstract property it uses;
3. prove the general theorem;
4. read off new instances and adjacent open problems;
5. feed both into the queue.

Section 6 runs this loop three times.

## 4. What the ledger says now

`python -I tools/ledger.py` builds [`catalog/ledger.csv`](catalog/ledger.csv) from the committed
catalogs and verification records. Snapshot from this study:

| lab | V0 | V1 | V2 | V3 | V4 | V5 | V6 |
|---|---|---|---|---|---|---|---|
| Anthropic | 0 | 0 | 6 | 0 | 0 | 0 | 1 |
| Google DeepMind | 35 | 3 | 11 | 9 | 0 | 0 | 0 |
| Mathur–Gupta (ISP-LP, not a G/A/O lab) | 0 | 0 | 0 | 0 | 1 | 0 | 0 |
| OpenAI | 127 | 73 | 153 | 15 | 24 | 1 | 1 |
| this study | 0 | 0 | 0 | 0 | 25 | 0 | 0 |

Each item is counted once, at its highest level. For an `openai/math` family, V4 needs every
Comparator challenge of the family accepted, so a family with one accepted challenge out of two
(158, the plane-colouring pair) stays at V3. The Anthropic V6 item is ISP: it is V4 (Comparator
accepted it under both kernels) and V5 (statement read), and the bridge to OpenAI 293 adds V6.
"this study" counts its 25 Comparator configs, nearly all registry bridges (§7 item 6). Every
OpenAI run counted here was accepted by both kernels. There are 82 in all:
- the 12 `ten-proofs` challenges;
- the 61-challenge `openai/math` sample, rerun with nanoda enabled;
- 9 further `openai/math` challenges, OpenAI's own proofs of registry-linked results.

A bridge raises an item to V6 only after a human fidelity reading (V5),
so the registry bridges appear in the ledger's `bridge` column rather than as V6.

The OpenAI rows reach V3–V4 only through the families whose Comparator challenges we ran (§5 and
README §4). Every other formalised family stays at V2, the lab's own report. DeepMind's informal
outputs (Aletheia, AlphaEvolve) stay at V0 by construction. The V5 column is small because a
human reading is the scarce resource. That is the point of the trusted-surface budget in §3.2,
step 2.

## 5. Reference implementation in this folder

| Component | File | What it does |
|---|---|---|
| Trusted challenge for this study's own theorems | [`lean/GAOChallenge.lean`](lean/GAOChallenge.lean) | statements and definitions only, with `sorry` proofs; imports only Mathlib |
| Comparator configs | [`lean/comparator.json`](lean/comparator.json), [`lean/comparator-erdos183.json`](lean/comparator-erdos183.json) (challenge [`GAOChallenge183.lean`](lean/GAOChallenge183.lean)) | all 14 of this study's main theorems; nanoda enabled |
| Negative control | [`verification/comparator_runs.csv`](verification/comparator_runs.csv) | one perturbed statement (Erdős #125 with digits {0,1,2} in base 4): Comparator rejects it ("Challenge and solution theorem statement do not match") |
| Axiom guard | [`lean/GAOStudy/AxiomCheck.lean`](lean/GAOStudy/AxiomCheck.lean) | the build fails unless every main theorem uses only the three standard axioms |
| Bridges (V6) | [`ISPBridge.lean`](lean/GAOStudy/ISPBridge.lean), [`ISPLpBridge.lean`](lean/GAOStudy/ISPLpBridge.lean), [`Erdos183Bridge.lean`](lean/GAOStudy/Erdos183Bridge.lean) | Anthropic ISP ↔ OpenAI 293; Mathur–Gupta ℓ² ⇒ OpenAI 293; OpenAI ten-proofs #183 ↔ formal-conjectures #183 |
| Challenge census | [`tools/openai_challenges.py`](tools/openai_challenges.py) → [`catalog/openai_challenges.csv`](catalog/openai_challenges.csv) | trusted-surface size, proof-closure size, nanoda flag and family for all 473 OpenAI challenges |
| Ledger | [`tools/ledger.py`](tools/ledger.py) → [`catalog/ledger.csv`](catalog/ledger.csv) | merges catalogs, runs, reviews and bridges into V-levels |

Running Comparator here needed one workaround, recorded so others need not rediscover it. The
Comparator version that `ten-proofs` pins (`07bc4ea`, Lean 4.32) calls `landrun` without a `--`
before the sandboxed command. Current `landrun` main, and every release back to its switch to
urfave/cli v3 (we tested five), then takes the `--` meant for `lean4export` as its own
end-of-options marker and drops it. `lean4export` then reads the constant names as module names
("unknown module prefix 'Nat'"). Comparator's `v4.34.0` tag already passes `--` itself. For the
older version, the wrapper [`tools/landrun-sep`](tools/landrun-sep) inserts the `--` and passes every sandbox flag through
unchanged. A second pitfall, also observed here: Lean reuses identical auxiliary proofs within one file.
Copying definitions into a challenge file after other definitions can therefore change their
elaborated terms, and Comparator rejects them ("Const does not match"). Copying the #183
definitions after `explicitBase` did exactly this, which is why they have their own challenge
file. Comparator's other stated assumptions were not all met: it ran as root in a
container, without `systemd-run`. This study's own solutions had been compiled before Comparator
ran, which its README says to avoid for adversarial solutions; we wrote them, so that risk does
not apply to them.

## 6. First outputs of the loop

1. **Method transfer (DeepMind → general theorem).** The multiscale argument for Erdős #125 uses
   one property of a digit set: every element is y·P + r with y in the set and r ≤ c + s·y. That
   property (`Covers`) is closed under sums. With a simultaneous Dirichlet theorem proved here from
   the pigeonhole principle (Mathlib has only the one-number version), the argument extends to
   **any finite number of summands**: if Σ dᵢ/(pᵢ − 1) < 1, the set of sums has lower density 0
   (`lowerDensity_sum_digitSet_eq_zero`). Instance: digits {0,1} in bases 4, 5, 6 and 7 have
   dimensions summing to about 1.67, yet their four-fold sum set has lower density 0
   (`base4567_lowerDensity`).
2. **Bridge (Anthropic ↔ OpenAI).** The audit's first pass called Anthropic's ISP result
   "strictly stronger" than OpenAI family 293. The bridge shows the true relation:
   - `OnL2` gives every conjunct of OpenAI's `FullClaim` except quasinilpotence
     (`onL2_bridge`);
   - one of those conjuncts holds for every operator (`commutant_isClosed_sot`);
   - quasinilpotence is the only missing piece (`fullClaim_of_quasinilpotent`).
3. **A research step from the bridge.** Norm limits of nilpotents that converge fast enough are
   quasinilpotent (`tendsto_norm_pow_root_zero_of_nilpotent_approx`, any normed ring). Anthropic's
   construction (paper §3) builds T as such a limit, with ‖T − T̂ₙ‖ ≤ 2τₙ₊₁ and T̂ₙ^{dim Kₙ} = 0. It
   only bounds τₙ₊₁ from above, so the extra choice τₙ₊₁ ≤ 2^{−(n+1)·dim Kₙ − 1} appears
   admissible. With it, T would be quasinilpotent, and `fullClaim_of_noInvariant_of_nilpotent_approx`
   would give OpenAI 293's `FullClaim` on ℓ². A quasinilpotent counterexample on ℓ² is already
   claimed by Mathur–Gupta ([arXiv:2612.12033](https://arxiv.org/abs/2612.12033)), who adapt
   Anthropic's step lemma to Lᵖ. Our step's contribution is therefore the short route and the formal
   link to OpenAI 293, not the result. The novelty check (pipeline step 7) caught this. **The Lean
   part is proved. That the construction tolerates the extra choice is our reading of the paper,
   not a machine-checked fact.** Anthropic's Lean development builds T differently (its
   `DEVIATIONS.md`), so checking this against that code is the next work item.
4. **Bridge (OpenAI ↔ registry).** formal-conjectures marks Erdős #183 solved by citing
   ten-proofs. The two repositories define R(3;k) independently. We proved that the definitions are
   equal (`multicolourTriangleRamsey_eq`, by `rfl`), so the registry's statements follow from
   OpenAI's theorems (`erdos_183_iff`, `fc_of_oai_explicit`).

All of these are in [`lean/`](lean/). They pass the axiom guard, and Comparator accepts them under
both kernels against `GAOChallenge.lean` (`verification/comparator_runs.csv`).

## 7. The queue this produces

Ranked by value, then tractability. Each item names what would close it.

1. **Close OpenAI 293 fully** (§6.3). Done at the statement level:
   `GAOStudy.ISPLpBridge.openai293_of_ispLp` proves that Mathur–Gupta's ℓ² statement
   (arXiv:2612.12033, github.com/DaidipyaMathur/ISP-LP) implies OpenAI 293's `FullClaim`, and
   Comparator accepts it under both kernels. **Done end to end:** their proof (`ac770d0`) was
   rebuilt here at Lean 4.35.0 / Mathlib v4.35.0. Their `comparator.json` was then accepted by
   Comparator v4.35.0, both as published and with nanoda enabled. The only seam is the Mathlib
   version: v4.35.0 for their proof, v4.32.0 for the bridge (README §3.5).
2. **OpenAI 266, MUB = 3 in dimension 6**: a Lean statement of the headline (attainable n ↔ n ≤ 3),
   not ≤ 5. The registry likewise lists `μ(6) = 3` as open. The `≤ 5` bound is now bridged to the
   registry's `upper_five`.
3. **OpenAI 197, torsion-free Kaplansky**: a challenge with a torsion-free hypothesis.
4. **Large trusted surfaces**: split the 12 OpenAI challenges over 1,000 trusted lines into a
   reviewed definition module plus a short statement, starting with `EditApproximation`
   (19,169 lines) and `CharacterVarietiesAllSeamsSupport` (22,404).
5. **nanoda on `openai/math`.** Done for the 61-challenge sample: rerun with `enable_nanoda` on,
   all 61 accepted by nanoda and by the Lean kernel (`verification/comparator_runs.csv`). Nine more
   `openai/math` challenges were run here with nanoda, all accepted. The remaining 401 of OpenAI's
   471 nanoda-less configs have not been run with the second kernel.
6. **Bridges for every registry claim.** formal-conjectures links an `openai/math` Lean proof for
   36 statements in 27 files (`verification/registry_worklist.csv`). 29 are bridged and
   Comparator-accepted under both kernels:
   - Erdős #3, #20, #138, #183, #184, #304, #431, #508, #952, #968, #970, #978 and #1150;
   - strong sensitivity, Zariski cancellation, circulant Hadamard, Sidorenko, Kaplansky zero
     divisors, Green 94, Gottschalk surjunctivity, Borsuk, Auslander–Reiten, `μ(6) ≤ 5` for
     mutually unbiased bases, and smooth Poincaré in dimension 4 (README §3.6–3.7).

   **Closed end to end** (OpenAI's own proof was also accepted here): #138, #184, #304, #952,
   #968, #1150, Sidorenko, strong sensitivity and Zariski cancellation.

   **Remaining:**
   - #371 needs a Mathlib with `Nat.maxPrimeFac`.
   - Brennan needs a boundedness argument linking the registry's real-valued `limsup` to OpenAI's
     `EReal` one.
   - #416 is not attempted.
   - Green 42 has a plan but no proof yet. Take `g(x) = f(x/2)` from OpenAI's Schwartz certificate.
     Decay comes from `SchwartzMap.one_add_le_sup_seminorm_apply` with `δ = 1`. `𝓕g(t) = 4·𝓕f(2t)`
     comes from `Measure.integral_comp_smul`. Then `g(0)/ĝ(0) = (2/√3)/4 = √3/6`.

   **Results the registry lacks:**
   - `fc_monoAP_guarantee_set_nonempty`, finite van der Waerden in the registry's form, from
     Mathlib's Hales–Jewett;
   - the continuity and shift-equivariance of OpenAI's surjunctivity counterexample, which the
     registry notes its linked proof lacks.
7. **Erdős #125, upper density**: still open. The alignment method gives only liminf. The upper
   density needs positive Lebesgue measure of K₃ + λK₄ at the specific λ the scales realise.
8. **Erdős #483, Schur numbers**: palette colourings are not sum-free. Can a palette recursion be
   made translation-invariant?
9. **Models of computation**: bridge each lab's machine model (ETH, 3SUM/APSP, lattices) to a
   shared, separately reviewed definition, or at least between the two labs' ETH statements.

## 8. Limits of this proposal

- The V-levels measure checkability, not truth beyond the kernel. A faithful V5 statement with a
  V4 proof is as reliable as Lean's kernel and nanoda, and no more.
- V5 depends on the reviewer. We record who read what and the verdict, but did not have a second
  reader.
- The OpenAI sample we took to V4 was the challenges with the smallest Mathlib-only proof
  closures. Small closures are cheap to check, not representative, so the sample's pass rate says
  nothing about the rest.
- Novelty verdicts remain search-based. The ledger records the search; it cannot certify that a
  result is new.

## 9. What "unification" this research can and cannot support

A request to build "a grand unified theory of mathematics" from this study was considered
(December 2026). It cannot be completed, and this section records why and what is achievable instead.

- **Not achievable.**
  - Gödel's incompleteness theorems rule out one consistent, effectively axiomatised theory that
    proves every true arithmetic statement. A "completed" unified theory in that sense does not
    exist.
  - The broad unifying programmes, such as Langlands and the links between number theory,
    geometry and representation theory, are open research areas. Nothing in the three labs'
    output settles them.
  - A theory that "resolves all conjectures" cannot exist in any effective form. This is
    machine-checked here:
    [`NoUniversalResolver.lean`](lean/GAOStudy/NoUniversalResolver.lean),
    `no_effective_resolver`, proves that no computable function correctly decides every
    conjecture of the form "program c halts". That family includes, for example, "Goldbach's
    conjecture is false". The proof restates Turing's theorem from Mathlib.
  - Claiming otherwise would break this study's own rule (§3.2 step 7, and §8): a claim must come
    with its evidence.
- **Already unified, in a narrower and checkable sense.**
  - Every result in this study, from every lab, is stated in one foundation: Lean 4's dependent
    type theory with Mathlib, using only the axioms `propext`, `Classical.choice` and `Quot.sound`.
  - The study's bridge theorems connect formulations across labs and registries: Anthropic ISP ↔
    OpenAI 293, and OpenAI #183 ↔ formal-conjectures #183.
  - The ledger (§3.1) puts every claim on one scale of verification.
  - That combination is a *unified practice*, not a unified theory: a single foundation, explicit
    bridges between statements, and a single ledger.
- **How to extend it.**
  - Grow the bridge graph. Every pair of formulations of the same problem should get a proved
    equivalence or a proved non-implication.
  - Abstract each original method into a general Lean theorem, as `Covers` did for multiscale
    alignment (§6.1).
  - Work through the queue (§7).
  - This is open-ended by design. It has no completion point, and the ledger measures progress.
