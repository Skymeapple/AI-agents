# Reproducing "The Public Writes a Shortlist"

All numbers in `paper.md` come from the scripts below. CPU only; total runtime about 1.5 h on 4 cores
(the openData designer x sample run and opendata_stats.py dominate).

## Data (public)
```
cd ../data
git clone --depth 1 https://github.com/saffronh/ccai.git          # CCAI Polis export + cleaning notebook (Huang et al. 2024)
git clone --depth 1 https://github.com/compdemocracy/openData.git  # public Polis conversations (CC BY 4.0)
```

## Run (in this order)
```
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
B=40 BS=25 NSEED=50 python3 run_ccai.py   # agenda, integrity (deterministic PCA, 50 k-means seeds), multiverse, bootstrap
python3 run_ccai_addendum.py              # audit vs re-aligned groups, exposure-selection correlations
B=20 python3 run_opendata.py              # designer x sample on 17 openData conversations (saves inclusion arrays)
python3 opendata_stats.py                 # cross-conversation stats, Monte-Carlo CIs, sub-multiverse sensitivity
BB=1000 python3 run_certify.py            # certification audit (CCAI + openData), Theorem-1 counts, planning simulation
python3 certify_robust.py                 # exposure-law robustness, where designer disagreements fall
python3 opendata_ratio_exposure.py        # designer/sample ratio vs n and m
python3 run_exposure_rules.py             # exposure-normalised proportional rules
python3 run_routing_sim.py                # uniform vs rank-aware vs cutoff-proximity routing
python3 run_estimand.py                   # round 3: realised-electorate (conditional-on-participants) estimand, ~2.5 min
python3 run_thinning.py                   # round 3: within-process thinning test of exposure vs headcount, ~1 min
python3 validate_seat_test.py             # round 3: size of the IUT seat test at least-favourable configurations, ~25 min (1 thread)
python3 run_r4_extras.py                  # round 4: kappa w/o M/k, designer-vs-noise CIs, Fisher exact check, floored-stability thinning (~2 min)
PART=gauss python3 run_crowding.py        # round 4: Theorem 2 / Prop. 3 check (~10 s)
PART=ccai  python3 run_crowding.py        # round 4: Theorem 2 on CCAI, EB and raw truth (~4.5 min)
PART=post  python3 run_crowding.py        # round 4: Theorem 2 over 20 posterior draws (~9 min)
PART=plan  python3 run_crowding.py        # round 4: Theorem 2 on the planning grid (~7 min)
python3 run_count_test.py                 # round 4: exact count seat test: CCAI, openData, planning, size, dependence (~10 min)
python3 run_r5_extras.py                  # round 5: paired count-vs-seat planning stats, Theorem-2 reduction range (seconds)
PART=ccai python3 run_agnostic.py         # round 5: Theorem 3 agnostic ceiling on CCAI, 58 seats (~57 min on 4 cores)
python3 make_figures_agnostic.py          # round 5: Figure 4 + agnostic_summary.json
PART=tune python3 run_cutoff.py           # round 6: tune the pooled test on the 17 openData conversations only (~1 min)
PART=ccai python3 run_cutoff.py           # round 6: pooled test on CCAI, grid sensitivity, openData, planning, size, dependence
PART=alt  python3 run_cutoff.py           # round 6: pooled test under Theorem 3's randomised truth, 58 seats x 300 draws
PART=fact python3 run_r6_bounds.py        # round 6: Corollary 7 (cutoff resolution, factorised ceiling), EB ranks 0-14 (~30 min)
MERGE=1 RANKS=26 PART=fact python3 run_r6_bounds.py   # adds EB rank 26, the 15th seat with averaged Theorem 1 bound >= 0.5
PART=ablation python3 run_r6_bounds.py    # round 6: Theorem 3 own-votes-only ablation, exact competitor KL, cutoff spread
RANKS=0,1,2,3,4,5,6,7 PART=thm3 python3 run_r6_bounds.py   # round 6: Theorem 3 with a smoothed (beta) G, 8 seats
python3 make_figures_r6.py                # round 6: Figure 4 (fig_r6_bracket.png)
python3 make_figures.py; python3 make_figures_cert.py
```

## Files
- `constlib.py`: loaders, opinion-group clustering, estimators, aggregation rules, designer multiverse, swap distances, JR audit.
- Round 3: `certify.py` adds the Agresti-Coull variance floor/centre (`m=` argument), the intersection-union
  seat test `seat_test`, and the exact oracle ceiling `np_ceiling` (Theorem 1). run_certify.py takes ~2.5 min on 4 cores.
- `certify.py`: participant-bootstrap rank-confidence sets (pairwise differences, marginal/simultaneous; Mogstad et al. 2024),
  bootstrap stability, threshold certification.
- Seeds: CCAI bootstrap 20261122; k-means seed fixed at 0 across bootstrap draws (decoupled from the draw index);
  openData 7; certification 11/12; planning 5; routing 2026.
- Round 4: `crowding.py` (Theorem 2, least-favourable-mixture ceiling, Monte Carlo NP power with select-then-refit),
  `count_test.py` (Proposition 5, exact Clopper-Pearson count seat test, Markov / binomial k-FWER calibration).
  The four PART runs of run_crowding.py are independent and can run in parallel. JSON keys named `theorem2_ceiling`
  in certify_ccai.json are the round-3 *Theorem 1* oracle ceiling (historical name). Seeds: crowding 3/13/21/100+d/m,
  count test 55/31/32, extras 404.
- Note: validate_seat_test.py (~25 min single-threaded, longer on a loaded machine) dominates the round-3 runtime.
- Round 5: `agnostic.py` (Theorem 3: null mixture with exactly k competitors drawn from a re-fitted G'_hi,
  exact e_k likelihood ratio, convex KL fit of G', single and two-point mixtures over a, select-then-refit),
  `run_agnostic.py` (PART=ccai; PART=plan is optional and not used in the paper), `make_figures_agnostic.py`,
  `run_r5_extras.py`.  Seeds: agnostic 5000 + seat rank.
- Round 6: `cutoff_test.py` (Proposition 6, the pooled / joint-cutoff seat test; exact over the continuum of
  cutoffs via monotone cells), `run_cutoff.py`, `run_r6_bounds.py` (Corollary 7 and Theorem 3 diagnostics),
  `make_figures_r6.py`. Theorem 3 in `run_agnostic.py` uses N_sel = 2,000 and N_eval = 10,000 (not the
  `agnostic_seat` defaults of 3,000 / 12,000). Seeds: tune 600+i, size 31000+i, dependence 32000+i,
  Pi_alt 7000+rank, factorised 8800+rank, KL 9300+rank, spread 9400, smoothed G 6000+rank.
