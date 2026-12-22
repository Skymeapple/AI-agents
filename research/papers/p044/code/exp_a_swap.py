"""Exp A: swap test. Hold the model fixed and swap the data, or hold the data fixed and swap the
model; measure how much each unit-finder's units (as functions of the input) change."""
import json, itertools, numpy as np
from common import *

A = embedding(0)
RHOS, READERS, SEEDS, N = [0.0, 0.9, 1.0], ["sum", "single"], [0, 1, 2], 24
probe = sample_z(20000, 0.5, np.random.default_rng(999)) @ A.T
W = {k: reader_W(k, A) for k in READERS}
units = {}
for ri, k in enumerate(READERS):
    for rho in RHOS:
        for seed in SEEDS:
            rng = np.random.default_rng(2000 + 10 * ri + seed)
            a_fn = lambda n: sample_z(n, rho, rng) @ A.T
            sae = train_units(a_fn, lambda a: a, N, None, 100 * ri + seed)
            tc = train_units(a_fn, lambda a: model_out(W[k], a), N, NP, 100 * ri + seed, lam=0.01)
            units["sae", k, rho, seed] = run(sae, probe)[1]
            units["transcoder", k, rho, seed] = run(tc, probe)[1]
            units["neurons", k, rho, seed] = model_out(W[k], probe)
        print(k, rho, flush=True)

def mean_sim(method, cond, thr=None):
    v = [unit_similarity(units[method, *x], units[method, *y], thr)
         for x, y in itertools.combinations([(k, r, s) for k in READERS for r in RHOS for s in SEEDS], 2)
         if cond(x, y)]
    return float(np.mean(v)), float(np.std(v)), len(v)

out = {}
for m in ["sae", "transcoder", "neurons"]:
    conds = {
        "seed_only": lambda x, y: x[0] == y[0] and x[1] == y[1],
        "data_swap_0_vs_1": lambda x, y: x[0] == y[0] and {x[1], y[1]} == {0.0, 1.0},
        "data_swap_0_vs_0.9": lambda x, y: x[0] == y[0] and {x[1], y[1]} == {0.0, 0.9},
        "model_swap": lambda x, y: x[0] != y[0] and x[1] == y[1],
    }
    out[m] = {}
    for name, c in conds.items():
        mu, sd, n = mean_sim(m, c)
        out[m][name] = {"similarity": mu, "sd": sd, "n_pairs": n}
    f = out[m]["seed_only"]["similarity"]
    for name in ["data_swap_0_vs_1", "data_swap_0_vs_0.9", "model_swap"]:
        out[m][name]["sensitivity_above_seed_floor"] = f - out[m][name]["similarity"]
    # per-reader breakdown of the full data swap
    for k in READERS:
        mu, sd, n = mean_sim(m, lambda x, y: x[0] == y[0] == k and {x[1], y[1]} == {0.0, 1.0})
        out[m][f"data_swap_0_vs_1_reader_{k}"] = {"similarity": mu, "sd": sd, "n_pairs": n}
    for rho in RHOS:   # seed floor separately for each training distribution
        mu, sd, n = mean_sim(m, lambda x, y: x[0] == y[0] and x[1] == y[1] == rho)
        out[m][f"seed_only_rho_{rho}"] = {"similarity": mu, "sd": sd, "n_pairs": n}
    # stricter metric: fraction of units with a near-identical counterpart (|r| > 0.95)
    allc = dict(conds)
    for rho in RHOS:
        allc[f"seed_only_rho_{rho}"] = (lambda rho: lambda x, y: x[0] == y[0] and x[1] == y[1] == rho)(rho)
    for k in READERS:
        allc[f"data_swap_0_vs_1_reader_{k}"] = (lambda k: lambda x, y: x[0] == y[0] == k and {x[1], y[1]} == {0.0, 1.0})(k)
    for name, c in allc.items():
        mu, sd, n = mean_sim(m, c, 0.95)
        out[m][name]["matched_fraction_r95"] = mu
        out[m][name]["matched_fraction_r95_sd"] = sd
json.dump(out, open("../results/exp_a_swap.json", "w"), indent=1)
print(json.dumps(out, indent=1))
