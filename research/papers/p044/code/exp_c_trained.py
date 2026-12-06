"""Exp C: mismatch window. An MLP is TRAINED on D_rho to compute y_j = relu(z_i - BIAS) (first
factor of each pair). Did the model learn to tell the pair apart (from weights/behaviour off-
distribution), and do units fitted on the same D_rho let us see that?"""
import json, numpy as np, torch
from common import *

A = embedding(0)
RHOS = [0.0, 0.25, 0.5, 0.75, 0.9, 0.95, 0.99, 1.0]
Csingle = reader_C("single")
target = lambda z: np.maximum(z @ Csingle.T - BIAS, 0.0)
prng = np.random.default_rng(999)
z_split = sample_z(20000, 0.0, prng)
T = lambda x: torch.tensor(x, dtype=torch.float32)

def train_mlp(rho, seed, steps=3000, bs=512):
    torch.manual_seed(seed); rng = np.random.default_rng(3000 + seed)
    net = torch.nn.Sequential(torch.nn.Linear(D, 64), torch.nn.ReLU(), torch.nn.Linear(64, NP))
    opt = torch.optim.Adam(net.parameters(), lr=3e-3)
    for t in range(steps):
        z = sample_z(bs, rho, rng)
        loss = ((net(T(z @ A.T)) - T(target(z))) ** 2).sum(1).mean()
        opt.zero_grad(); loss.backward(); opt.step()
    return lambda a: net(T(a)).detach().numpy()

rows = []
for rho in RHOS:
    z_on = sample_z(20000, rho, np.random.default_rng(555))
    for seed in [0, 1]:
        f = train_mlp(rho, seed)
        # behaviour on isolated factors: response of output j to its own factor vs the partner
        m = np.linspace(0.5, 1.5, 21)
        own = np.mean([f(np.outer(m, A[:, i]))[:, j].mean() for j, (i, i2) in enumerate(PAIRS)])
        partner = np.mean([f(np.outer(m, A[:, i2]))[:, j].mean() for j, (i, i2) in enumerate(PAIRS)])
        r = {"rho": rho, "seed": seed,
             "model_nmse_ondist": nmse(f(z_on @ A.T), target(z_on)),
             "model_nmse_split_vs_intended": nmse(f(z_split @ A.T), target(z_split)),
             "resp_own": float(own), "resp_partner": float(partner),
             "distinction_index": float((own - partner) / np.maximum(m - BIAS, 0).mean())}
        rng = np.random.default_rng(1000 + seed)
        a_fn = lambda n: sample_z(n, rho, rng) @ A.T
        for N in [12, 24, 36]:
            sae = train_units(a_fn, lambda a: a, N, None, seed)
            cl = classify_atoms(sae.dec.detach().numpy(), A)
            r[f"sae{N}_split_frac"] = cl["split"] + cl["split_and_merged"]
            for name, zz in [("ondist", z_on), ("split", z_split)]:
                a = zz @ A.T
                r[f"sae{N}_splice_nmse_{name}"] = nmse(f(run(sae, a)[0]), f(a))
        tc = train_units(a_fn, f, 24, NP, seed, lam=0.01)
        for name, zz in [("ondist", z_on), ("split", z_split)]:
            a = zz @ A.T
            r[f"tc24_nmse_{name}"] = nmse(run(tc, a)[0], f(a))
        rows.append(r)
    print(rho, {k: round(v, 3) for k, v in rows[-1].items()}, flush=True)
json.dump(rows, open("../results/exp_c_trained.json", "w"), indent=1)
