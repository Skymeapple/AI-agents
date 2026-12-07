# p035 — Over-Shoot and Calibrate: certified two-sided bounds on the deployment behaviour of evaluation-aware models (revision 2)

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
```

Files (revision 2)
- `code/bracket.py` certified bracket: fixed-sequence one-sided certification of doses on benign data
- `code/organism_v3.py`, `code/run_v3.py`, `code/analyze_v3.py` MLP organisms with a behavioural canary,
  graded rewrite families (style / task-intensify), canary- vs probe-certified brackets, baselines,
  ground-truth audit of certifications, auditor-visible falsification flags
- `code/flan_t5_load.py` loads Google's public T5X Flan-T5-small checkpoint into Hugging Face transformers
- `code/t5_organism.py`, `code/run_t5.py`, `code/run_t5_grid.sh`, `code/analyze_t5.py` language-model organisms

Earlier files: `organism.py` (round 0), `organism_v2.py` (revision 1), `token_organism.py` (revision 1 transformers).

Dependencies: numpy, scipy, scikit-learn 1.9, matplotlib, torch (CPU), transformers 5.x, sentencepiece.
