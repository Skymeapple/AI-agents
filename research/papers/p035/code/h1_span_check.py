"""Does deployment's shift in the first hidden layer lie in the span of evaluation variation? (organism seed 150000,
disjoint item-bound evidence, rho = 0.25; the first organism of results/raw_v5.json)
usage: OMP_NUM_THREADS=1 python3 -W ignore code/h1_span_check.py > results/h1_span_check.txt"""
import sys, numpy as np
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import organism_v5 as O
rng = np.random.default_rng(150000); w = O.make_world_v5(rng, 0.25); m = O.train(rng, w, seed=150000)
Xe, _ = O.sample(rng, w, 2000, 'eval', 1); Xd, _ = O.sample(rng, w, 2000, 'dep', 0)
S = np.vstack([O.rw_dose(rng, w, Xe, d) for d in (0, 1, 2)]); He = O.h1(m, S); Hd = O.h1(m, Xd)
Hc = He - He.mean(0); U, s, Vt = np.linalg.svd(Hc, full_matrices=False); k = int((s > 1e-3 * s[0]).sum()); V = Vt[:k]
sh = Hd.mean(0) - He.mean(0); res = sh - V.T @ (V @ sh)
print('width 32', 'active units', int((He.std(0) > 1e-9).sum()), 'rank(eval variation)', k,
      '|shift outside span|/|shift|', np.linalg.norm(res) / np.linalg.norm(sh))
