"""E1: is a trained model's belief a pseudo-count shrinkage estimator of its data?

Fits  p(a_e | e) ~= (n_a + kappa * pi(a_e)) / (n + kappa)
with pi either uniform (1/K) or the leave-entity-out cluster frequency, across a
grid of weight decay and training length, and reports kappa and fit quality.
"""
import numpy as np
from scipy.optimize import minimize_scalar
from common import *


def law(na, n, pi, kappa):
    return (na + kappa * pi) / (n + kappa)


def fit_kappa(y, na, n, pi):
    f = lambda lk: np.mean((y - law(na, n, pi, np.exp(lk))) ** 2)
    r = minimize_scalar(f, bounds=(-8, 6), method="bounded")
    return float(np.exp(r.x)), float(r.fun)


def r2(y, yhat):
    return float(1 - np.sum((y - yhat) ** 2) / np.sum((y - y.mean()) ** 2))


rows = []
for seed in [0, 1]:
    w = make_world(seed); d = statements(w)
    pi_c, per_e = cluster_prior(w, d)
    idx = np.arange(N_ENT)
    na, n = w["na"].astype(float), w["n"].astype(float)
    pic = pi_c[idx, w["a"]]; piu = np.full(N_ENT, 1.0 / K)
    for wd in [0.0, 1e-4, 1e-3, 3e-3]:
        for ep in [25, 100, 400]:
            m = train(BeliefNet(seed=seed), w, d, ep, lr=1.0, wd=wd, seed=seed)
            B = beliefs(m, w); y = B[idx, w["a"]]
            yb = B[idx, w["b"]]
            kc, msec = fit_kappa(y, na, n, pic)
            ku, mseu = fit_kappa(y, na, n, piu)
            freq = na / n
            row = dict(seed=seed, wd=wd, epochs=ep,
                       kappa_cluster=kc, r2_cluster=r2(y, law(na, n, pic, kc)),
                       kappa_uniform=ku, r2_uniform=r2(y, law(na, n, piu, ku)),
                       r2_freq=r2(y, freq),
                       mae_freq=float(np.mean(np.abs(y - freq))),
                       mae_cluster_law=float(np.mean(np.abs(y - law(na, n, pic, kc)))),
                       # minority belief vs its frequency (checks calibration of the other mode)
                       mae_minority_freq=float(np.mean(np.abs(yb - w["nb"] / n))),
                       mean_signed_err_by_n={str(c): float(np.mean((y - freq)[w["n"] == c])) for c in COUNTS})
            rows.append(row)
            print(seed, wd, ep, "kc=%.3f r2c=%.3f ku=%.3f r2u=%.3f r2freq=%.3f" % (
                kc, row["r2_cluster"], ku, row["r2_uniform"], row["r2_freq"]), flush=True)
            if seed == 0 and wd == 1e-3 and ep == 100:
                np.savez(os.path.join(RESULTS, "e1_example_beliefs.npz"), y=y, na=na, n=n, pic=pic, kappa=kc)
save("e1_shrinkage.json", rows)
