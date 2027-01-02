# gcode-tail

Is the standard genetic code extreme in the **tail** of its substitution-damage
distribution once you control for how extreme it is on the **mean**?

Short answer: the question dissolves. The code is broad and shallow - it exposes
more codons to moderate damage and fewer to severe damage than codes matching its
mean - which is what minimising the average produces. See the note.

Write-up and caveats: `../../research_notes/genetic_code_tail_vs_mean.md`.
Prediction and pass/fail criteria, fixed before any result: `PREREGISTRATION.md`.
Question ledger for the big-question-engine run that produced this:
`question-ledger.md`.

Not part of the sciscout package or its test suite, and `biopython` is
deliberately **not** added to this project's dependencies.

```bash
pip install biopython numpy aaindex
python3 -I tailfamily.py 10000000    # the tail-measure family, ~5 min
python3 -I tailfamily.py 10000000 sq # same under MS0
python3 -I aaindex_sweep.py 200000   # polar requirement + all 548 scales, ~20 min
python3 -I polar_deep.py 10000000    # conditional test on polar requirement, ~7 min
python3 -I polar_deep.py 10000000 sq # same, MS0 as Haig & Hurst
python3 -I variants.py 30             # the 27 natural codes
python3 -I compact_out.py              # tidy out/*.json after a rerun
python3 -I verify_note.py              # check the note against out/, seconds
python3 -I diag.py        # headline numbers, N=1e6, seeded, ~3 min
python3 -I run2.py 50000 200000   # full grid: 3 nulls x 4 metrics + controls
python3 -I jackknife.py   # leave-one-amino-acid-out robustness
python3 -I robust.py 150       # ruler x mistranslation sweep, ~7 min
python3 -I robust_jack.py 20   # localisation across rulers, ~4 min
```

| file | what it is |
|---|---|
| `gcode.py` | code table, distance metrics, codon-graph/block structure, statistics |
| `run2.py` | null ensembles, band-matched and residual tests, annealed positive controls |
| `diag.py` | the headline band-matched comparison and the actual worst-case substitutions |
| `jackknife.py` | bars each amino acid in turn from being the worst-case culprit |
| `robust.py` | sweeps the ruler family x mistranslation-weighting family, in place of constants that could not be obtained |
| `robust_jack.py` | repeats the leave-one-out across that family; this is where the Arg/Ser result comes from |
| `aaindex_sweep.py` | Woese polar requirement + a sweep over all 548 usable published AAindex1 scales |
| `polar_deep.py` | two-pass conditional test on polar requirement at N=1e7, where the band is too sparse at 2e5 |
| `variants.py` | the 27 natural codes, against the (refuted) late-addition reading |
| `tailfamily.py` | CVaR / quantile / gmax / cmax family; this is what overturned the headline |
| `tailfamily_allscales.py` | the tail-measure family across all 548 published rulers |
| `decompose.py` | splits `cmax` into breadth of exposure vs depth of exposure; explains the whole pattern |
| `compact_out.py` | reformats `out/*.json` one record per line, idempotent and lossless; run after any rerun |
| `verify_note.py` | cross-checks the 41 numbers quoted in the note against the archived outputs |
| `out/` | archived stdout and JSON of the runs reported in the note |

Every input carries provenance; see the module docstring of `gcode.py`. PAM,
BLOSUM, GONNET, DAYHOFF, BENNER and the GENETIC matrix are excluded as circular
with respect to the genetic code.
