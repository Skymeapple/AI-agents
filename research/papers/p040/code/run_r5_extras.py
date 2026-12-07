"""Round 5 extras: paired uncertainty for the count-test vs seat-test planning comparison (same
draws, count_planning.csv), false-certification shares, and the Theorem-2 reduction range on the
planning grid (crowding_planning.csv).  Output ../results/r5_extras.json"""
import os, json
import numpy as np, pandas as pd
from scipy.stats import t as tdist
RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results')
d = pd.read_csv(os.path.join(RES, 'count_planning.csv'))
rows = []
for m, g in d.groupby('m'):
    diff = (g.count_binom_in - g.seat_in).to_numpy(float); n = len(diff)
    se = diff.std(ddof=1) / np.sqrt(n); h = tdist.ppf(0.975, n - 1) * se
    rows.append(dict(m=int(m), reps=n, seat_mean=float(g.seat_in.mean()), seat_sd=float(g.seat_in.std(ddof=1)),
                     count_binom_mean=float(g.count_binom_in.mean()), count_binom_sd=float(g.count_binom_in.std(ddof=1)),
                     paired_diff_mean=float(diff.mean()), paired_diff_sd=float(diff.std(ddof=1)),
                     paired_diff_ci95=[float(diff.mean() - h), float(diff.mean() + h)],
                     reps_count_gt_seat=int((diff > 0).sum()),
                     count_binom_total=int(g.count_binom_in.sum()), count_binom_false=int(g.count_binom_false.sum()),
                     seat_total=int(g.seat_in.sum()), seat_false=int(g.seat_false.sum())))
cp = pd.read_csv(os.path.join(RES, 'crowding_planning.csv'))
red = (cp.theorem1 - cp.theorem2)
out = dict(planning_paired=rows, theorem2_reduction=dict(zip(cp.m.astype(int).astype(str), red.round(3).tolist())),
           theorem2_reduction_range=[float(red.min()), float(red.max())])
json.dump(out, open(os.path.join(RES, 'r5_extras.json'), 'w'), indent=1)
print(json.dumps(out, indent=1))
