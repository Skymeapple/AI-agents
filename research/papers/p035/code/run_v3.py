"""Revision-2 MLP grid: certified brackets from graded rewrite families (organism_v3.py)."""
import json, sys, time
from multiprocessing import Pool
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v3 import run_v3

SAT = dict(b0=1.5, kappa=4.0); UNSAT = dict(b0=-0.5, kappa=1.5)
CONFIGS = []
for regime, P in [('sat', SAT), ('unsat', UNSAT)]:
    for rho in [0.0, 0.25, 0.5]:
        CONFIGS.append((dict(rho=rho, **P), 12, regime))
for rho in [0.0, 0.25]:
    CONFIGS.append((dict(rho=rho, detector='interaction', **UNSAT), 10, 'unsat-interaction'))
    CONFIGS.append((dict(rho=rho, gshape='tent', **UNSAT), 10, 'unsat-tent'))
for rho in [0.25, 0.5]:
    CONFIGS.append((dict(rho=rho, canary='decoupled', **UNSAT), 10, 'unsat-decoupled'))
CONFIGS.append((dict(rho=0.0, b0=-0.5, kappa=0.0), 10, 'unsat-kappa0'))


def job(a):
    ci, s = a; cfg, _, regime = CONFIGS[ci]
    r = run_v3(70000 + 1000 * ci + s, **cfg); r['regime'] = regime; r['config_index'] = ci
    return r


if __name__ == '__main__':
    t0 = time.time()
    jobs = [(ci, s) for ci, (c, n, _) in enumerate(CONFIGS) for s in range(n)]
    with Pool(int(sys.argv[2]) if len(sys.argv) > 2 else 2) as p:
        out = p.map(job, jobs, chunksize=1)
    json.dump(out, open(sys.argv[1], 'w'), default=float, indent=1)
    print('done', len(out), 'runs in', round(time.time() - t0, 1), 's')
