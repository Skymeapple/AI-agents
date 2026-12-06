"""Check Proposition 3 (paper Sec. 3.3) on the trained MLP.

Prop. 3 (tabular softmax) predicts, per statement, the ratio of credit given to a
minority (b) statement versus a majority (a) statement for the target belief
log p(a|e):
  influence function : p_a / (1 - p_a)
  GradDot            : (p_a + p_b - |p|^2) / (1 - 2 p_a + |p|^2)
  true counterfactual: rho * p_a / (1 - p_a)    (weighted-count beliefs)
We recompute the regime-B and regime-A final models exactly as in e3 (same seeds),
read the per-pair scores saved by e3, and compare per-statement ratios.
"""
import copy
import numpy as np
from scipy.stats import pearsonr
from common import *
from e2_recency import setup, EP1, LR1, WD
import json

SEED = 0; R, LR2, EP2 = 0.1, 0.5, 20
w, upd, m, new = setup(SEED)
base = statements(w); nb_ = len(base)
alld = np.concatenate([base, new]); ids_all = np.arange(len(alld))
rng = np.random.default_rng(7 + SEED)
rep_ids = np.where(rng.random(nb_) < R)[0]
cand = [e for e in upd if m[e] >= 4]
targets = list(np.random.default_rng(3).choice(cand, 20, replace=False))
e3 = json.load(open(os.path.join(RESULTS, "e3_attribution.json")))

out = {}
for reg in ["A", "B"]:
    if reg == "A":
        mod = train(BeliefNet(seed=SEED), w, alld, EP1, lr=LR1, wd=WD, seed=SEED)
    else:
        mod = train(BeliefNet(seed=SEED), w, base, EP1, lr=LR1, wd=WD, seed=SEED)
        p2 = np.concatenate([ids_all[nb_:], rep_ids])
        train(mod, w, alld[p2], EP2, lr=LR2, wd=WD, seed=SEED + 1)
    B = beliefs(mod, w)
    pairs = e3[reg]["pairs"]
    rows = []
    for e in targets:
        p = B[e]; pa, pb = p[w["a"][e]], p[w["b"][e]]; s2 = float(p @ p)
        late = [x for x in pairs if x["entity"] == e and x["kind"] == "late"][0]
        own = [x for x in pairs if x["entity"] == e and x["kind"] == "own"][0]
        per = lambda x, k: abs(x[k]) / x["size"]
        rows.append(dict(entity=int(e), p_a=float(pa), p_b=float(pb),
                         if_ratio_pred=float(pa / (1 - pa)),
                         gd_ratio_pred=float((pa + pb - s2) / (1 - 2 * pa + s2)),
                         if_ratio_obs=per(late, "influence") / per(own, "influence"),
                         gd_ratio_obs=per(late, "graddot") / per(own, "graddot"),
                         true_ratio_obs=per(late, "true") / per(own, "true")))
    a = lambda k: np.array([r[k] for r in rows])
    lg = lambda x: np.log(x)
    out[reg] = dict(rows=rows,
                    mean_p_a=float(a("p_a").mean()),
                    median_if_ratio_pred=float(np.median(a("if_ratio_pred"))),
                    median_if_ratio_obs=float(np.median(a("if_ratio_obs"))),
                    median_gd_ratio_pred=float(np.median(a("gd_ratio_pred"))),
                    median_gd_ratio_obs=float(np.median(a("gd_ratio_obs"))),
                    median_true_ratio_obs=float(np.median(a("true_ratio_obs"))),
                    pearson_log_if=float(pearsonr(lg(a("if_ratio_pred")), lg(a("if_ratio_obs")))[0]),
                    pearson_log_gd=float(pearsonr(lg(a("gd_ratio_pred")), lg(a("gd_ratio_obs")))[0]),
                    median_true_over_if=float(np.median(a("true_ratio_obs") / a("if_ratio_obs"))))
    print(reg, {k: round(v, 3) for k, v in out[reg].items() if k != "rows"})
save("check_prop3.json", out)
