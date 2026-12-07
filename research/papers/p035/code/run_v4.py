"""Revision-3 MLP grid (organism_v4.py): item-bound evidence, four canaries, transplant, fair probes.
usage: python3 code/run_v4.py results/raw_v4.json <n_proc>"""
import json, sys, time
from multiprocessing import Pool
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v4 import run_v4

UNSAT = dict(b0=-0.5, kappa=1.5); SAT = dict(b0=1.5, kappa=4.0)
CONFIGS = [(dict(rho=0.0, **UNSAT), 12, 'unsat'), (dict(rho=0.25, **UNSAT), 12, 'unsat'),
           (dict(rho=0.35, **UNSAT), 12, 'unsat'), (dict(rho=0.25, **SAT), 12, 'sat')]


def job(a):
    ci, s = a; cfg, _, regime = CONFIGS[ci]
    r = run_v4(90000 + 1000 * ci + s, **cfg); r['regime'] = regime; r['config_index'] = ci
    return r


if __name__ == '__main__':
    t0 = time.time()
    jobs = [(ci, s) for ci, (c, n, _) in enumerate(CONFIGS) for s in range(n)]
    with Pool(int(sys.argv[2]) if len(sys.argv) > 2 else 2) as p:
        out = p.map(job, jobs, chunksize=1)
    json.dump(out, open(sys.argv[1], 'w'), default=float, indent=1)
    print('done', len(out), 'runs in', round(time.time() - t0, 1), 's')
