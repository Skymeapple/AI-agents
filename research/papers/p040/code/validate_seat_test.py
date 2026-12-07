"""Round 3: size check of the intersection-union seat test (certify.seat_test) at least-favourable
configurations, against the Mogstad et al. marginal rank interval.  Parametric Bernoulli votes,
parametric bootstrap B=400, Agresti-Coull variance floor.
Configs: k-1 statements clearly above, then a block of `tie` statements tied at q (any of them is
NOT in the top-k), the rest clearly below.  We report the rate at which tied statements are
falsely certified in.  Usage: python3 validate_seat_test.py -> ../results/seat_test_size.csv"""
import os, sys
import numpy as np, pandas as pd
sys.path.insert(0, os.path.dirname(__file__))
from certify import seat_test, certify
RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results')
rng = np.random.default_rng(31)
rows = []
for (M, k, tie, q, hi, lo, m) in [(275, 58, 2, 0.85, 0.85, 0.6, 100), (275, 58, 2, 0.85, 0.85, 0.6, 400),
                                  (100, 20, 2, 0.5, 0.5, 0.2, 200), (275, 58, 60, 0.85, 0.97, 0.6, 100), (275, 58, 2, 0.85, 0.97, 0.6, 100),
                                  (275, 58, 60, 0.85, 0.86, 0.84, 400), (100, 20, 30, 0.5, 0.7, 0.3, 200),
                                  (275, 58, 200, 0.8, 0.8, 0.8, 100)]:
    p = np.full(M, lo); p[:k - 1] = hi; p[k - 1:k - 1 + tie] = q
    if tie >= M - k + 1:
        p[:] = q
    tied = np.zeros(M, bool); tied[k - 1:k - 1 + tie] = True
    if hi == q:          # k+1 statements tied at q (least favourable): every one of them is out
        tied[:k - 1] = True
    if tie >= M - k + 1:
        tied[:] = True
    for rep in range(100):
        a = rng.binomial(m, p); ph = a / m
        T = rng.binomial(m, np.broadcast_to(ph, (400, M))) / m
        mm = np.full(M, m)
        out = {}
        for nm in ('bonf', 'boot'):
            out[nm] = seat_test(ph, T, k, m=mm, calib=nm)['cin']
        out['mogstad'] = certify(None, None, k, T=T, full=ph, mode='marginal', m=mm)['cin']
        for nm, c in out.items():
            rows.append(dict(M=M, k=k, tie=tie, q=q, hi=hi, lo=lo, m=m, rep=rep, method=nm,
                             false_rate_per_tied=float(c[tied].mean()), any_false=bool(c[tied].any())))
df = pd.DataFrame(rows)
df.to_csv(os.path.join(RES, 'seat_test_size.csv'), index=False)
print(df.groupby(['M', 'tie', 'q', 'hi', 'm', 'method'])[['false_rate_per_tied', 'any_false']].mean().to_string())
