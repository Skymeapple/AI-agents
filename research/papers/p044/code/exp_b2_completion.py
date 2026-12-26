"""Exp B2: off-support completion of merged latents.
(i) Analytic check of Proposition 3: a merged dictionary whose encoder weights the two factors of
    a pair by (alpha, 1-alpha) is spliced into both readers and tested on single-factor probes.
(ii) What completion do trained SAEs actually pick when the pair is (almost) never seen apart?"""
import json, numpy as np
from common import *

A = embedding(0)
Apinv = np.linalg.pinv(A)
W = {k: reader_W(k, A) for k in ("sum", "single")}
prng = np.random.default_rng(999)
probes = {"split": sample_z(20000, 0.0, prng) @ A.T, "cofire": sample_z(20000, 1.0, prng) @ A.T}
out = {"analytic": [], "trained": []}
Dm = A[:, 0::2] + A[:, 1::2]                         # merged write directions (not normalised)
for alpha in [0.0, 0.25, 0.5, 0.75, 1.0]:
    E = alpha * Apinv[0::2] + (1 - alpha) * Apinv[1::2]   # encoder rows; exact on co-firing inputs
    r = {"alpha": alpha}
    for name, a in probes.items():
        ahat = np.maximum(a @ E.T, 0) @ Dm.T
        for k in W:
            r[f"splice_nmse_{k}_{name}"] = nmse(model_out(W[k], ahat), model_out(W[k], a))
    out["analytic"].append(r)

for rho in [0.95, 0.99, 1.0]:
    for N in [12, 24]:
        for seed in [0, 1, 2]:
            rng = np.random.default_rng(1000 + seed)
            net = train_units(lambda n: sample_z(n, rho, rng) @ A.T, lambda a: a, N, None, seed)
            dec = net.dec.detach().numpy()
            Dn = dec / np.linalg.norm(dec, axis=0, keepdims=True).clip(1e-8)
            al, tot, extra = [], [], []
            for i, i2 in PAIRS:
                md = A[:, i] + A[:, i2]
                l = int(np.argmax(Dn.T @ md / np.linalg.norm(md)))     # the pair's merged latent
                c_both = run(net, md[None])[1][0]
                c_1 = run(net, A[:, i][None])[1][0]
                c_2 = run(net, A[:, i2][None])[1][0]
                al.append(c_1[l] / max(c_1[l] + c_2[l], 1e-9))
                tot.append((c_1[l] + c_2[l]) / max(c_both[l], 1e-9))
                extra.append(((c_1 > 1e-3).sum() - (c_1[l] > 1e-3) + (c_2 > 1e-3).sum() - (c_2[l] > 1e-3)) / 2)
            out["trained"].append({"rho": rho, "N": N, "seed": seed,
                                   "alpha_mean": float(np.mean(al)), "alpha_sd_over_pairs": float(np.std(al)),
                                   "additivity_ratio": float(np.mean(tot)),
                                   "other_latents_active_on_single_factor": float(np.mean(extra))})
            print(out["trained"][-1], flush=True)
json.dump(out, open("../results/exp_b2_completion.json", "w"), indent=1)
for r in out["analytic"]:
    print({k: round(v, 4) for k, v in r.items()})
