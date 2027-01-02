"""E2b: test the prediction rho -> 1/r as late training on (new + replay fraction r) converges.

Proposition 1 (paper Sec. 3) says that at the optimum of late training, a model
with enough capacity reports the weighted-count belief of the late data, so the
recency multiplier tends to 1/r. Here we run phase 2 to (near) convergence and
also check the per-entity law using the *actual* replay counts.
"""
import copy
import numpy as np
from common import *
from e2_recency import setup, fit_scalar, EP1, LR1, WD

rows = []
for seed in [0, 1]:
    w, upd, m, new = setup(seed)
    base = statements(w)
    idx = np.arange(N_ENT)
    na, n = w["na"].astype(float), w["n"].astype(float)
    m1 = train(BeliefNet(seed=seed), w, base, EP1, lr=LR1, wd=WD, seed=seed)
    rng = np.random.default_rng(11 + seed)
    for r in [0.1, 0.3, 0.5]:
        rep = base[rng.random(len(base)) < r]
        na_r = np.zeros(N_ENT); n_r = np.zeros(N_ENT)
        np.add.at(n_r, rep[:, 0], 1); np.add.at(na_r, rep[:, 0][rep[:, 2] == 0], 1)
        d2 = np.concatenate([new, rep])
        pi, _ = cluster_prior(w, d2); pia = pi[idx, w["a"]]
        for ep2 in [5, 20, 100]:
            mm = copy.deepcopy(m1)
            train(mm, w, d2, ep2, lr=0.5, wd=WD, seed=seed + 1)
            B = beliefs(mm, w); ya = B[upd, w["a"][upd]]
            kappa = 0.33  # E1 value at wd=1e-3 (cluster prior); only enters as a small pseudo-count
            rho = fit_scalar(lambda lr_: np.mean((ya - (na[upd] + kappa * pia[upd]) / (n[upd] + np.exp(lr_) * m[upd] + kappa)) ** 2), -6, 8)
            pred_rep = (na_r[upd] + kappa * pia[upd]) / (n_r[upd] + m[upd] + kappa)
            mae_rep = float(np.mean(np.abs(ya - pred_rep)))
            row = dict(seed=seed, r=r, ep2=ep2, rho=rho, inv_r=1 / r, mae_replaycount_law=mae_rep)
            rows.append(row)
            print(row, flush=True)
save("e2b_replay_limit.json", rows)
