"""E2: does *when* a statement is seen change how much it counts?

Phase 1 trains on the base corpus. 100 'updated' entities (n >= 8) then receive
m in {1,2,4,8,16} new statements supporting their minority value b_e. We compare
  joint : one run from scratch on base + new (order-free reference)
  late  : phase-1 model continued on new statements (+ a replay fraction r of base)
and fit a recency multiplier rho in
  p(a_e) ~= (n_a + kappa*pi_a) / (n + rho*m + kappa)
using kappa fitted on the joint run (rho = 1 means a late statement counts like
any other statement). Also measures collateral drift on non-updated entities.
"""
import copy
import numpy as np
from scipy.optimize import minimize_scalar
from common import *

EP1, LR1, WD = 100, 1.0, 1e-3
MS = [1, 2, 4, 8, 16]


def fit_scalar(f, lo, hi):
    r = minimize_scalar(f, bounds=(lo, hi), method="bounded")
    return float(np.exp(r.x))


def setup(seed):
    w = make_world(seed)
    rng = np.random.default_rng(100 + seed)
    cand = np.where(w["n"] >= 8)[0]
    upd = rng.choice(cand, 100, replace=False)
    m = np.zeros(N_ENT, int); m[upd] = np.repeat(MS, 20)
    new = np.array([(e, w["b"][e], 2) for e in upd for _ in range(m[e])], dtype=np.int64)
    return w, upd, m, new


def run(seed):
    w, upd, m, new = setup(seed)
    base = statements(w)
    idx = np.arange(N_ENT)
    na, n = w["na"].astype(float), w["n"].astype(float)
    out = dict(seed=seed, conditions={})

    # joint reference
    joint_data = np.concatenate([base, new])
    pi, _ = cluster_prior(w, joint_data)
    mj = train(BeliefNet(seed=seed), w, joint_data, EP1, lr=LR1, wd=WD, seed=seed)
    Bj = beliefs(mj, w)
    # kappa from non-updated entities on the joint run
    nu = np.setdiff1d(idx, upd)
    pia = pi[idx, w["a"]]
    kappa = fit_scalar(lambda lk: np.mean((Bj[nu, w["a"][nu]] - (na[nu] + np.exp(lk) * pia[nu]) / (n[nu] + np.exp(lk))) ** 2), -8, 6)
    out["kappa_joint"] = kappa

    m1 = train(BeliefNet(seed=seed), w, base, EP1, lr=LR1, wd=WD, seed=seed)
    B1 = beliefs(m1, w)

    def summarize(B, name):
        ya = B[upd, w["a"][upd]]
        f = lambda lr_: np.mean((ya - (na[upd] + kappa * pia[upd]) / (n[upd] + np.exp(lr_) * m[upd] + kappa)) ** 2)
        rho = fit_scalar(f, -6, 8)
        same_cluster = np.isin(w["cluster"], w["cluster"][upd]) & ~np.isin(idx, upd)
        drift = np.abs(B[idx, w["a"]] - B1[idx, w["a"]])
        res = dict(rho=rho,
                   mean_pa_by_m={str(k): float(ya[m[upd] == k].mean()) for k in MS},
                   mean_pb_by_m={str(k): float(B[upd, w["b"][upd]][m[upd] == k].mean()) for k in MS},
                   count_law_pa_by_m={str(k): float(((na[upd] + kappa * pia[upd]) / (n[upd] + k + kappa))[m[upd] == k].mean()) for k in MS},
                   drift_nonupdated=float(drift[nu].mean()),
                   drift_nonupdated_max=float(drift[nu].max()))
        out["conditions"][name] = res
        print(seed, name, "rho=%.2f" % rho, "drift=%.4f" % res["drift_nonupdated"],
              {k: round(v, 3) for k, v in res["mean_pa_by_m"].items()}, flush=True)

    summarize(Bj, "joint")
    rng = np.random.default_rng(7 + seed)
    for r in [0.0, 0.1, 1.0]:
        for lr2 in [0.1, 0.5]:
            for ep2 in [5, 20]:
                rep = base[rng.random(len(base)) < r] if r > 0 else base[:0]
                d2 = np.concatenate([new, rep])
                mm = copy.deepcopy(m1)
                train(mm, w, d2, ep2, lr=lr2, wd=WD, seed=seed + 1)
                summarize(beliefs(mm, w), f"late_r{r}_lr{lr2}_ep{ep2}")
    return out


if __name__ == "__main__":
    save("e2_recency.json", [run(s) for s in [0, 1]])
