# leanpaper

Lean 4 proofs and human-readable papers, converted in both directions and
linked line by line, with Lean checking the result.

![The viewer on a paper with one wrong formula](../examples/leanpaper/viewer.png)

It rests on one rule: **only Lean can mark a line verified.** Every formula in a
generated sentence is copied from the goal state Lean reports at that step, and
every sentence of a paper, however it was written, is checked against the Lean
step it is linked to. Wording is labelled by where it came from: `lean` (Lean's
own output), `rule` (a fixed template around it), `llm` (Claude), `author`.

## What it does

| | |
|---|---|
| **Lean → paper** | One sentence per tactic step, in Markdown (LaTeX math) or a LaTeX article. Statements become "Let … Assume … Then …". |
| **Paper → Lean** | Rebuilds the Lean file from a paper, Markdown or LaTeX, and sends it through Lean. |
| **Line-by-line link** | Every Lean character range belongs to at most one paper sentence, and the reverse. Click either side in the viewer. |
| **Call display** | For the selected step: the tactic, the goal before and after (each rewrite of a `rw [...]` separately), and the lemmas it uses with their types. |
| **Code verification** | Lean compiles the file; errors land on the step that caused them; `sorry` is never verified; the axioms a theorem uses are listed. |
| **Inference verification** | Each formula a sentence states must be one Lean has at that step. A formula that is reworded gets a second chance: Lean is asked to prove it equivalent in the step's context. Lemmas a sentence names must be the ones the step uses. |

## Quick start

```bash
scripts/install_lean.sh          # Lean 4.36.0 from GitHub releases
pip install -e .                 # add ".[llm]" for the optional Claude backend
leanpaper doctor

leanpaper to-paper examples/leanpaper/Basics.lean -o Basics.md
leanpaper to-paper examples/leanpaper/Basics.lean --format tex -o Basics.tex
leanpaper to-lean  examples/leanpaper/handwritten.tex -o Handwritten.lean
leanpaper verify   examples/leanpaper/*.lean examples/leanpaper/*.md
leanpaper serve    # the viewer, at http://127.0.0.1:8765
leanpaper export   examples/leanpaper/Basics.lean -o Basics.html   # one shareable file
```

`verify` prints one row per checkable line with its Lean line and paper line,
and exits non-zero unless everything is verified:

```
FAIL   lean:18  paper:29   Rewrite with `Nat.mul_add`, `ih`. It remains to show $k \cdot (k + 1) + 2 \cdot k = …
                           ↳ … does not match Lean's state at this step. Lean has: `k * (k + 1) + 2 * (k + 1) = …`
Basics_flawed.md: 25 verified, 1 failed, 0 unchecked  (Lean accepted the file)
```

## How each direction works

**Lean → paper.** `lean/Extract.lean` is a Lean metaprogram that elaborates the
file and prints, for every tactic, the goals before and after it, plus the
constants it refers to, the declarations and all messages. `analyze.py` keeps
the nodes a person would call a step and nests them. `verbalize.py` writes each
sentence as a *lead* chosen by the tactic's first word ("We argue by induction
on n") followed by an *effect* computed only from Lean's goals ("It remains to
show …"). A tactic it has no template for is quoted and its effect stated, so
unknown tactics still produce a correct sentence. Formulas are translated to
LaTeX token by token (`exprfmt.py`), which cannot reorder or drop anything and
is exactly invertible.

**Paper → Lean**, in decreasing order of trust:

1. *A paper this tool wrote* carries a footer with its Lean source. Untouched
   sentences keep their Lean code exactly, so an unedited paper returns the
   identical file. An edited sentence is re-read (change "by linear arithmetic"
   to "by simplification" and `omega` becomes `simp`); a deleted sentence
   deletes its tactic; an added one inserts a tactic; an edited statement
   rewrites the theorem statement.
2. *A paper without the footer* is rebuilt from scratch by reading each sentence
   with the inverse of the templates. Ordinary phrasing is understood where it
   is unambiguous ("Let $a$ and $b$ be natural numbers. Suppose …").
3. *Free prose* that the patterns do not cover becomes `sorry` and is reported
   as unchecked, unless a Claude credential is configured. Then Claude proposes
   the tactic or statement, Lean compiles it, and Lean's errors are sent back
   for up to three repair rounds.

In every case the Lean text is re-analysed and each paper block is linked to the
exact position of the code written for it, so Lean's verdict lands on the right
line of the paper.

## Lean version and Mathlib

Pinned to **Lean 4.36.0** (`lean/lean-toolchain`), the newest stable release
when this was written; the extractor also runs unchanged on 4.24.0. Inside a
Lake project (a `lakefile` in a parent directory, or `--project DIR`) Lean runs
under `lake env`, so project dependencies resolve as they do for the project's
own build. 

Mathlib was tested by hand against Mathlib `v4.36.0`. The papers and viewer
screenshots are in `examples/leanpaper/mathlib/`.

| File | Lean → paper | Paper with footer → Lean | Paper without footer → Lean |
|---|---|---|---|
| `Reals.lean` (2 theorems) | 10 / 10 verified | identical file | 10 / 10 verified |
| `Riemann.lean` (7 theorems) | 29 verified, 3 unchecked | identical file | 29 verified, 3 unchecked |
| Mathlib's own `RiemannZeta.lean` (262 lines, 35 declarations) | 144 / 144 verified | identical file | 106 verified, 18 failed, 20 unchecked |

- **`Riemann.lean`** proves facts about the zeros of the zeta function (the
  trivial zeros, no zeros with real part at least 1, a consequence derived
  *assuming* the Riemann Hypothesis) and states the Riemann Hypothesis itself
  with a proof ending in `sorry`. No proof of the Riemann Hypothesis exists;
  the 3 unchecked lines are that theorem's statement, its `sorry` step and its
  end of proof, and `sorryAx` is listed among its axioms.
- **`RiemannZeta.lean`** is Mathlib's file defining ζ and stating
  `RiemannHypothesis`, run unmodified. Its 67 tactic steps got 57 template
  sentences and 10 generic "Run …" sentences; 10 proofs are terms and are shown
  as one block each. The same paper is identical from Markdown and LaTeX.
- **Without the footer**, the file has to be rebuilt from the prose alone.
  That is the hardest test, and 18 lines still fail on this file. The causes
  left: tactic blocks nested inside a term argument (`rw [h, f (by grind)]`)
  come back on separate lines; `simp` calls whose behaviour depended on context
  the prose does not state; and failures that cascade from those. They are
  reported as failed, never verified.

Defects these files exposed, all fixed with tests:

- Lean prints `∃ n, …` without the type of `n` and `↑n` without the coercion's
  target, so a paper rebuilt from scratch re-read formulas over the wrong type.
  The extractor now prints both (`∃ (n : ℕ), …`, `(↑n : ℂ)`).
- Implicit and instance arguments (`{s : ℂ}`, `[Field K]`) were rebuilt as
  explicit ones. They are now written with their brackets in the statement.
- Top-level Lean outside any declaration (`module`, imports, `namespace … end`,
  `open`) was dropped from papers; it is now carried as Lean code blocks.
- A rewrite citing a lemma with a nested `(by …)` argument was falsely flagged.
- A theorem whose proof ends in `sorry` had its statement shown as verified.
- Author comments containing Markdown headings were misread as theorem headings.

To repeat these runs:

```bash
cd examples/leanpaper/mathlib
lake update && lake exe cache get      # several GB; needs github.com and cache.mathlib.org
cp .lake/packages/mathlib/Mathlib/NumberTheory/LSeries/RiemannZeta.lean .
leanpaper verify Reals.lean Riemann.lean RiemannZeta.lean RiemannZeta.md
```

Runs take 6–20 seconds once Mathlib's files are cached by the OS, and a few
minutes on a cold disk. The automated tests do not cover Mathlib.

## Honest limitations

- **The prose is correct, not elegant.** Sentences are templates; formulas are
  token-level translations (`2 \cdot \mathrm{sumTo}\,n`, not typeset by taste).
  About thirty tactic families have a dedicated lead; the rest are quoted.
- **"Verified" has a precise, limited meaning:** Lean accepted the linked code,
  and the sentence's formulas and citations match Lean's state there. A
  theorem's statement is verified only if its proof is complete; otherwise it
  is shown as well-formed but not proved. Whether a
  statement means what its author intended is not something this can check.
- **The equivalence check is a fixed tactic** (`first | exact Iff.rfl | omega |
  simp | decide`). A correct rewording it cannot prove is reported as failed,
  with Lean's actual goal shown, never as verified.
- **Free-form papers need Claude**, and the Claude paths (`llm.py`) are tested
  here only against a fake client; no live API call was made while building this.
- **Term-mode proofs** are shown as one block ("The proof is the term …"), not
  explained step by step. `calc`, `conv` and `match` get generic sentences.
- **LaTeX output was not compiled** in development (no TeX installed). It uses
  `\verb` for Lean text, so it needs XeLaTeX or LuaLaTeX when the source has
  Unicode symbols. The LaTeX parser handles theorem-like and `proof`
  environments, not arbitrary macros.
- **Speed:** about two seconds per uncached Lean run on core-Lean files; results
  are cached by content hash, so repeat conversions are instant. Mathlib files
  cost whatever their imports cost to load.

## Layout

```
leanpaper/
  lean/Extract.lean   Lean metaprogram: goals, references, messages as JSON
  lean/runner.py      runs Lean (under `lake env` in a project), caches results
  analyze.py          extractor JSON -> declarations and nested proof steps
  exprfmt.py          Lean expression <-> LaTeX, token by token
  verbalize.py        proof steps -> sentences
  render_md.py, render_tex.py   paper <-> Markdown / LaTeX
  formalize.py        sentences -> tactics, statements -> Lean, edit merging
  verify.py           code and inference verification
  llm.py              optional Claude backend
  core.py             the two conversions end to end
  server.py, static/  viewer and self-contained HTML export
  cli.py              to-paper, to-lean, verify, serve, export, doctor
```

## Tests

`pytest tests -k leanpaper`. The tests replay recorded Lean 4.36.0 output
(`tests/fixtures/leanpaper/lean_runs.json.gz`), so they pass without Lean
installed; with Lean present one test also compares live output to the
recording. `LEANPAPER_RECORD=1 pytest` refreshes the recording. They assert the
claims above: every tactic step has exactly one sentence, no Lean text is
claimed twice, an unedited paper returns the identical Lean file from both
formats, a footer-less paper rebuilds into Lean that Lean accepts, a wrong
formula fails on its own line and nowhere else, an equivalent rewording is
proved equivalent, `sorry` is never verified, and a wrong answer from the model
is caught by Lean.
