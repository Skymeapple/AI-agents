"""Exp B: closure test. SAE / transcoder units trained on D_rho, spliced into two hand-built
readers (sum, single); faithfulness on-distribution vs under single-factor and co-firing probes."""
import json, sys, time, numpy as np
from common import *

A = embedding(0)
RHOS = [0.0, 0.25, 0.5, 0.75, 0.9, 0.95, 0.99, 1.0]
NS = [12, 24, 36]
SEEDS = [0, 1, 2]
prng = np.random.default_rng(999)
probes = {"split": sample_z(20000, 0.0, prng) @ A.T, "cofire": sample_z(20000, 1.0, prng) @ A.T}
W = {k: reader_W(k, A) for k in ("sum", "single")}
rows = []
t0 = time.time()
for rho in RHOS:
    ondist = sample_z(20000, rho, np.random.default_rng(555)) @ A.T
    for seed in SEEDS:
        rng = np.random.default_rng(1000 + seed)
        a_fn = lambda n: sample_z(n, rho, rng) @ A.T
        for N in NS:
            net = train_units(a_fn, lambda a: a, N, None, seed)
            dec = net.dec.detach().numpy()
            r = {"method": "sae", "rho": rho, "N": N, "seed": seed, **classify_atoms(dec, A)}
            for name, a in [("ondist", ondist), *probes.items()]:
                ahat, c = run(net, a)
                r[f"recon_nmse_{name}"] = nmse(ahat, a)
                if name == "ondist":
                    r["l0"] = float((c > 1e-6).sum(1).mean())
                    alive = (c > 1e-6).mean(0) > 1e-4
                    r["alive"] = int(alive.sum())
                for k in W:
                    r[f"splice_nmse_{k}_{name}"] = nmse(model_out(W[k], ahat), model_out(W[k], a))
            for k in W:   # circuit size: latents with non-negligible linear attribution to each output
                E = np.abs(W[k] @ dec[:, alive])
                r[f"edges_{k}"] = float((E > 0.2).sum(1).mean())
            rows.append(r)
        for k in W:       # transcoder for each reader, N=24
            net = train_units(a_fn, lambda a: model_out(W[k], a), 24, NP, seed, lam=0.01)
            r = {"method": "transcoder", "reader": k, "rho": rho, "N": 24, "seed": seed}
            for name, a in [("ondist", ondist), *probes.items()]:
                yhat, c = run(net, a)
                r[f"splice_nmse_{name}"] = nmse(yhat, model_out(W[k], a))
            rows.append(r)
    print(f"rho={rho} done {time.time()-t0:.0f}s", flush=True)
json.dump(rows, open("../results/exp_b_closure.json", "w"), indent=1)
