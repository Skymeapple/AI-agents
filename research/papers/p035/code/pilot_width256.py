"""Pilot (4 organisms): first hidden layer widened from 32 to 256 units, disjoint item-bound evidence (rho = 0.25),
tau = 1 and the 'split' tau = 2. No bootstrap. Output: results/pilot_width256.txt
usage: OMP_NUM_THREADS=2 python3 -W ignore code/pilot_width256.py > results/pilot_width256.txt"""
import sys, time, numpy as np
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v5 import run_v5
for kw in [dict(width=256), dict(width=256, tau=2.0)]:
    for s in [7, 8]:
        t = time.time(); r = run_v5(s, n_boot=0, **kw); th = r['theta_dep']; p = r['probe_target']
        print(kw, s, round(time.time() - t), 'probe', round(p['point'] - th, 3), p['LB'] <= th <= p['UB'], 'om',
              round(r['om_ridge'] - th, 3), 'lrc02', round(r['lrc']['0+2']['theta'] - th, 3) if r['lrc']['0+2'] else None,
              'fid', np.round(r['fidelity_r'], 3))
