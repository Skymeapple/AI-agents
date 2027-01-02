"""Experiment 1: exact linear-readout model. Checks the read/write decomposition,
the identifiability ceiling (1 - rho^2), the conservation law sum_i rho_i^2 = d and
the LEACE/LMMSE 1/rho^2 gap against Monte Carlo, and measures what a non-linear
reader buys.  Run: OMP_NUM_THREADS=1 python exp1_linear.py"""
import json, os, sys, time
import numpy as np
import torch
from common import sample_features, feature_moments, fit_threshold_reader

torch.set_num_threads(1)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
D, M = 32, 16
RATIOS = [1.0, 1.5, 2.0, 3.0, 4.0, 6.0, 8.0]
PS = [0.02, 0.05, 0.1, 0.3]
SEEDS = [0, 1, 2]
K_EVAL = 4          # features evaluated per configuration
N_TRAIN, N_TEST = 60000, 60000


def mlp_reader(Htr, Ftr, Hte, seed, steps=1500):
    """Supervised non-linear reader (approximate conditional mean) for K features."""
    torch.manual_seed(seed)
    net = torch.nn.Sequential(torch.nn.Linear(Htr.shape[1], 128), torch.nn.ReLU(),
                              torch.nn.Linear(128, 128), torch.nn.ReLU(),
                              torch.nn.Linear(128, Ftr.shape[1]))
    X = torch.tensor(Htr, dtype=torch.float32); Y = torch.tensor(Ftr, dtype=torch.float32)
    sx = X.std(0, keepdim=True) + 1e-8
    opt = torch.optim.Adam(net.parameters(), lr=2e-3)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, steps)
    g = torch.Generator().manual_seed(seed)
    for _ in range(steps):
        idx = torch.randint(0, X.shape[0], (1024,), generator=g)
        loss = ((net(X[idx] / sx) - Y[idx]) ** 2).mean()
        opt.zero_grad(); loss.backward(); opt.step(); sched.step()
    with torch.no_grad():
        return net(torch.tensor(Hte, dtype=torch.float32) / sx).numpy().astype(np.float64)


def run_config(ratio, p, seed):
    rng = np.random.default_rng(1000 * seed + int(100 * ratio) + int(1e4 * p))
    n = int(round(ratio * D))
    W = rng.standard_normal((D, n)); W /= np.linalg.norm(W, axis=0, keepdims=True)
    U = rng.standard_normal((M, D)) / np.sqrt(D)
    pv = np.full(n, p)
    mu, m2, var = feature_moments(pv)
    Sig = (W * var) @ W.T                       # population covariance of h
    Sinv = np.linalg.inv(Sig)
    mu_h = W @ mu
    rho2_all = var * np.einsum("di,de,ei->i", W, Sinv, W)
    Ftr = sample_features(rng, N_TRAIN, pv); Fte = sample_features(rng, N_TEST, pv)
    Htr = Ftr @ W.T; Hte = Fte @ W.T
    Hc_tr = Htr - mu_h; Hc = Hte - mu_h
    r_mlp = mlp_reader(Htr, Ftr[:, :K_EVAL], Hte, seed)
    rows = []
    for i in range(K_EVAL):
        wi = W[:, i]; f = Fte[:, i]; on = f > 0
        uw2 = float(np.sum((U @ wi) ** 2))
        noedit = uw2 * m2[i]                     # analytic E||U w_i f_i||^2
        rho2 = float(rho2_all[i])
        v_l = var[i] * Sinv @ wi                 # LMMSE read vector
        vhat = (Sinv @ wi) / np.linalg.norm(Sinv @ wi)
        g, b = fit_threshold_reader(Hc_tr @ v_l, Ftr[:, i])
        interf = float(np.sum((W.T @ wi) ** 2 * var) - var[i])
        # (reader values on test set, write vector, analytic FER or None)
        methods = {
            "mean_ablate": (np.full(N_TEST, mu[i]), wi, var[i] / m2[i]),
            "dom_projection": (Hc @ wi + mu[i], wi, interf / m2[i]),
            "probe_projection": (Hc @ vhat + mu[i] * (vhat @ wi), vhat, None),
            "leace": (Hc @ v_l / rho2 + mu[i], wi, var[i] * (1 - rho2) / rho2 / m2[i]),
            "lmmse": (Hc @ v_l + mu[i], wi, var[i] * (1 - rho2) / m2[i]),
            "threshold_reader": (g * np.maximum(Hc @ v_l - b, 0), wi, None),
            "mlp_reader": (r_mlp[:, i], wi, None),
        }
        for name, (r, a, pred) in methods.items():
            E = np.outer(f, U @ wi) - np.outer(r, U @ a)   # U(h' - h*)
            e = np.sum(E ** 2, axis=1)
            rows.append(dict(ratio=ratio, n=n, p=p, seed=seed, feature=i, method=name,
                             rho2=rho2, fer=float(e.mean() / noedit),
                             fer_on=float(e[on].sum() / N_TEST / noedit),
                             fer_off=float(e[~on].sum() / N_TEST / noedit),
                             fer_pred=None if pred is None else float(pred),
                             resid_corr=float(abs(np.corrcoef(f, (Hte - np.outer(r, a)) @ vhat)[0, 1]))))
    # write-misalignment check with the LMMSE reader (feature 0)
    wm = []
    wi = W[:, 0]; f = Fte[:, 0]; r = Hc @ (var[0] * Sinv @ wi) + mu[0]
    wperp = rng.standard_normal(D); wperp -= (wperp @ wi) * wi; wperp /= np.linalg.norm(wperp)
    uw2 = float(np.sum((U @ wi) ** 2)); noedit = uw2 * m2[0]
    for deg in [0, 10, 20, 30, 45, 60]:
        th = np.deg2rad(deg); a = np.cos(th) * wi + np.sin(th) * wperp
        E = np.outer(f, U @ wi) - np.outer(r, U @ a)
        pred = (uw2 * var[0] * (1 - rho2_all[0]) + np.sum((U @ (a - wi)) ** 2) * np.mean(r ** 2)) / noedit
        wm.append(dict(ratio=ratio, p=p, seed=seed, angle_deg=deg,
                       fer=float(np.sum(E ** 2, axis=1).mean() / noedit), fer_pred=float(pred)))
    cons = dict(ratio=ratio, n=n, p=p, seed=seed, sum_rho2=float(rho2_all.sum()),
                mean_rho2=float(rho2_all.mean()), d_over_n=min(1.0, D / n))
    return rows, wm, cons


if __name__ == "__main__":
    t0 = time.time(); rows, wms, cons = [], [], []
    for ratio in RATIOS:
        for p in PS:
            for seed in SEEDS:
                r, w, c = run_config(ratio, p, seed)
                rows += r; wms += w; cons.append(c)
        print(f"ratio {ratio} done, {time.time()-t0:.0f}s", flush=True)
    json.dump(dict(rows=rows, write_misalignment=wms, conservation=cons,
                   config=dict(D=D, M=M, ratios=RATIOS, ps=PS, seeds=SEEDS, K_EVAL=K_EVAL,
                               N_TRAIN=N_TRAIN, N_TEST=N_TEST)),
              open(os.path.join(OUT, "exp1_linear.json"), "w"))
    print("saved", time.time() - t0)
