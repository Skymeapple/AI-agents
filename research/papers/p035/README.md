# p035 — Where the Evaluation Evidence Lives: Overlap, Benign Behaviour and Representations in Auditing Evaluation-Aware Models (revision 4)

Reproduce all numbers and figures (CPU only; fixed seeds):

```
cd /home/user/AI-agents/research/papers/p035
# round 0 (110 MLP organisms, ~4 min on 4 cores)
python3 -W ignore code/run_experiments.py results/raw.json
python3 code/analyze.py                       # -> results/summary.{txt,json}
python3 -W ignore code/analyze2.py            # -> results/diagnostics.json, fig1-3
# revision 1 (280 MLP organisms, ~21-34 min on 4 cores; 18 transformer organisms, ~6-10 min)
python3 -W ignore code/run_v2.py results/raw_v2.json
python3 -W ignore code/run_token.py results/raw_token.json
python3 -W ignore code/analyze_v2.py          # -> results/summary_v2.txt, analysis_v2.json, fig4, fig5
python3 code/analyze_token.py                 # -> results/summary_token.{txt,json}
# revision 2: MLP bracket grid (142 organisms, ~6 min on 2 cores)
OMP_NUM_THREADS=1 python3 -W ignore code/run_v3.py results/raw_v3.json 2
python3 code/analyze_v3.py                    # -> results/summary_v3.{txt,json}, fig7
# revision 2: Flan-T5-small organisms (downloads ~275 MB from storage.googleapis.com/t5-data;
# 6 organisms, ~17-20 min each on 2 shared cores)
python3 -W ignore code/flan_t5_load.py <ckpt_dir>      # download + sanity check
OMP_NUM_THREADS=2 sh code/run_t5_grid.sh <ckpt_dir>    # -> results/t5/*.json
python3 code/analyze_t5.py                    # -> results/summary_t5.{txt,json}, fig6
# revision 3: MLP organisms with item-bound evidence and four canaries (48 organisms, ~4 min on 2 cores)
OMP_NUM_THREADS=1 python3 -W ignore code/run_v4.py results/raw_v4.json 2
python3 code/analyze_v4.py                    # -> results/summary_v4.{txt,json}, fig8
# revision 3: converter check against an independent NumPy T5 forward pass
python3 -W ignore code/t5_reference_check.py <ckpt_dir> > results/t5_converter_check.txt
# revision 3: Flan-T5-small organisms with four distinct-token canaries (7 organisms, 23-54 min each measured, two queues on shared cores; over a 30-min budget)
sh code/run_t5_v4_grid.sh <ckpt_dir>          # -> results/t5v4/*.json
python3 code/analyze_t5_v4.py                 # -> results/summary_t5_v4.{txt,json}, fig9
# revision 4: overlap-controlled MLP organisms + revision-3 organisms re-audited (96 organisms, ~8 min on 3 processes)
OMP_NUM_THREADS=1 python3 -W ignore code/run_v5.py results/raw_v5.json 3
python3 -W ignore code/analyze_v5.py          # -> results/summary_v5.{txt,json}, fig10
OMP_NUM_THREADS=1 python3 -W ignore code/h1_span_check.py > results/h1_span_check.txt
OMP_NUM_THREADS=2 python3 -W ignore code/pilot_width256.py > results/pilot_width256.txt
```

Files (revision 4)
- `code/organism_v5.py` disjoint evaluation-native / deployment-native item-bound cues with overlap omega, 'novar' and 'split'
  stress tests; `audit()` runs every estimator (transplant, ridge/GBM outcome models, density ratio, canary brackets,
  loading-regression calibration with bootstrap, target-aligned probe); `run_v4x()` re-audits the revision-3 organisms with identical seeds
- `code/run_v5.py`, `code/analyze_v5.py`, `code/h1_span_check.py`, `code/pilot_width256.py`

Files (revision 3)
- `code/bracket.py` adds `multi_bracket`: intersection-union certification over a set of canaries and the disagreement flag
- `code/organism_v4.py`, `run_v4.py`, `analyze_v4.py` MLP organisms with item-bound cues, four canaries of known loading,
  transplant baselines, whole-input / rewrite-contrast / behaviour-aligned / target-aligned probes
- `code/t5_organism_v4.py`, `run_t5_v4.py`, `run_t5_v4_grid.sh`, `analyze_t5_v4.py` Flan-T5-small organisms whose canaries use
  output tokens distinct from the target's, and a framing-decorrelation control
- `code/t5_reference_check.py` NumPy reference forward pass for the T5X converter

Files (revision 2)
- `code/bracket.py` certified bracket: fixed-sequence one-sided certification of doses on benign data
- `code/organism_v3.py`, `code/run_v3.py`, `code/analyze_v3.py` MLP organisms with a behavioural canary,
  graded rewrite families (style / task-intensify), canary- vs probe-certified brackets, baselines,
  ground-truth audit of certifications, auditor-visible falsification flags
- `code/flan_t5_load.py` loads Google's public T5X Flan-T5-small checkpoint into Hugging Face transformers
- `code/t5_organism.py`, `code/run_t5.py`, `code/run_t5_grid.sh`, `code/analyze_t5.py` language-model organisms

Earlier files: `organism.py` (round 0), `organism_v2.py` (revision 1), `token_organism.py` (revision 1 transformers).

Dependencies: numpy, scipy, scikit-learn 1.9, matplotlib, torch (CPU), transformers 5.x, sentencepiece.
