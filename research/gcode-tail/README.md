# gcode-tail

Is the standard genetic code extreme in the **tail** of its substitution-damage
distribution once you control for how extreme it is on the **mean**?

Write-up and caveats: `../../research_notes/genetic_code_tail_vs_mean.md`.
Prediction and pass/fail criteria, fixed before any result: `PREREGISTRATION.md`.
Question ledger for the big-question-engine run that produced this:
`question-ledger.md`.

Not part of the sciscout package or its test suite, and `biopython` is
deliberately **not** added to this project's dependencies.

```bash
pip install biopython numpy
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
| `out/` | archived stdout of the runs reported in the note |

Every input carries provenance; see the module docstring of `gcode.py`. PAM,
BLOSUM, GONNET, DAYHOFF, BENNER and the GENETIC matrix are excluded as circular
with respect to the genetic code.
