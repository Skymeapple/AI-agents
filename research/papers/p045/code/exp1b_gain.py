"""Experiment 1b: erasure-fidelity trade-off. Sweep the gain g of the linear reader
r = mu_i + g * sigma^2 w_i^T Sigma^-1 (h - mu_h) (g=1: LMMSE, g=1/rho^2: LEACE) and
measure (a) fidelity error FER and (b) R^2 of a linear probe refit on the edited
activations. Run: OMP_NUM_THREADS=1 python exp1b_gain.py"""
import json, os
import numpy as np
from common import sample_features, feature_moments
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
D, M, N_S = 32, 16, 200000
res = []
for ratio in [2.0, 4.0]:
    for seed in range(3):
        rng = np.random.default_rng(50 + seed + int(10 * ratio)); n = int(ratio * D); p = 0.05
        W = rng.standard_normal((D, n)); W /= np.linalg.norm(W, axis=0)
        U = rng.standard_normal((M, D)) / np.sqrt(D)
        mu, m2, var = feature_moments(np.full(n, p))
        Sig = (W * var) @ W.T; Sinv = np.linalg.inv(Sig); mu_h = W @ mu
        F = sample_features(rng, N_S, np.full(n, p)); H = F @ W.T
        wi = W[:, 0]; f = F[:, 0]; rho2 = float(var[0] * wi @ Sinv @ wi)
        r0 = (H - mu_h) @ (var[0] * Sinv @ wi)
        for gain in [0.0, 0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 0.5 * (1 + 1 / rho2), 1 / rho2, 1.25 / rho2]:
            r = mu[0] + gain * r0
            Hp = H - np.outer(r, wi)
            E = np.outer(f - r, U @ wi)
            fer = float(np.sum(E ** 2, axis=1).mean() / (np.sum((U @ wi) ** 2) * m2[0]))
            Hc = Hp - Hp.mean(0); fc = f - f.mean()
            beta = np.linalg.lstsq(Hc, fc, rcond=None)[0]
            probe_r2 = float(1 - np.sum((fc - Hc @ beta) ** 2) / np.sum(fc ** 2))
            res.append(dict(ratio=ratio, seed=seed, rho2=rho2, gain=float(gain), gain_times_rho2=float(gain * rho2),
                            fer=fer, fer_pred=float(var[0] * (1 - 2 * gain * rho2 + gain ** 2 * rho2) / m2[0]),
                            probe_r2_after=probe_r2))
json.dump(res, open(os.path.join(OUT, "exp1b_gain.json"), "w"), indent=0)
lines = ["ratio seed rho2   gain  gain*rho2  FER    FER_pred  probe_R2_after_edit"]
for r in res:
    lines.append(f"{r['ratio']:<5} {r['seed']}   {r['rho2']:.3f}  {r['gain']:.3f}  {r['gain_times_rho2']:.3f}    {r['fer']:.3f}  {r['fer_pred']:.3f}   {r['probe_r2_after']:.4f}")
open(os.path.join(OUT, "exp1b_summary.txt"), "w").write("\n".join(lines) + "\n"); print("\n".join(lines))
