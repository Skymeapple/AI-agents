"""Revision-4 MLP grid (organism_v5.py): controlled overlap of item-bound evidence, covariate-shift
baselines, loading-regression calibration (LRC); plus the revision-3 organisms re-audited (run_v4x).
usage: OMP_NUM_THREADS=1 python3 code/run_v5.py results/raw_v5.json <n_proc>"""
import json, sys, time
from multiprocessing import Pool
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v5 import run_v5, run_v4x

CONFIGS = [('disjoint', dict(rho=0.25, omega=0.0)), ('disjoint', dict(rho=0.35, omega=0.0)),
           ('overlap', dict(rho=0.25, omega=0.05)), ('overlap', dict(rho=0.25, omega=0.2)),
           ('novar', dict(rho=0.25, omega=0.0, novar=True)), ('split', dict(rho=0.25, omega=0.0, tau=2.0)),
           ('v4', dict(rho=0.25)), ('v4', dict(rho=0.35))]
NSEED = 12


def job(a):
    ci, s = a; name, cfg = CONFIGS[ci]
    if name == 'v4':     # same seeds as results/raw_v4.json (config index 1 -> rho 0.25, 2 -> rho 0.35)
        r = run_v4x(90000 + 1000 * (1 if cfg['rho'] == 0.25 else 2) + s, **cfg)
    else:
        r = run_v5(150000 + 1000 * ci + s, **cfg)
    r['config'] = name; r['config_index'] = ci
    return r


if __name__ == '__main__':
    t0 = time.time()
    jobs = [(ci, s) for ci in range(len(CONFIGS)) for s in range(NSEED)]
    with Pool(int(sys.argv[2]) if len(sys.argv) > 2 else 2) as p:
        out = p.map(job, jobs, chunksize=1)
    json.dump(out, open(sys.argv[1], 'w'), default=float, indent=1)
    print('done', len(out), 'runs in', round(time.time() - t0, 1), 's')
