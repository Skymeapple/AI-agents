"""T1 -- What does a JEPA learn first? Deep linear self-distillation (Littwin et al. 2024).

Six independent features. In the paper's notation lambda_i = E[y_i x_i] (cross-covariance)
and rho_i = lambda_i / E[x_i^2] (regression coefficient). We anti-align them ("distribution
2" of the paper): lambda increasing, rho decreasing, so "high covariance first" and "high
influence first" predict opposite learning orders. Input variance lambda/rho increases with
lambda, so "high variance first" and "high covariance first" coincide here. We train on the population
loss (exact covariances, so no sampling noise) with small-step gradient descent:

  MAE : 1/2 E|| V W x - y ||^2
  JEPA: 1/2 E|| V W x - sg(W) y ||^2          W = W_L ... W_1

and record when each feature's encoder amplitude |W e_i| reaches half its final value.
"""
from __future__ import annotations

import sys

import jax
import jax.numpy as jnp
import numpy as np
from scipy.stats import spearmanr

from .common import save_json

# Two anti-aligned distributions (see PROTOCOL.md, amendment 1):
#  "wide"  : lambda spans 8x -- the paper's critical-time formula predicts lambda order even for JEPA
#  "narrow": lambda spans 1.5x -- the formula predicts rho order for deep JEPA, lambda order for MAE
DISTS = {"wide": np.array([0.5, 0.8, 1.2, 1.8, 2.7, 4.0]),
         "narrow": np.array([1.0, 1.1, 1.2, 1.3, 1.4, 1.5])}
LAM = DISTS["wide"]                                    # cross-covariance: increasing
RHO = np.array([0.95, 0.9, 0.8, 0.7, 0.6, 0.5])        # regression coefficient: decreasing
D = len(LAM)
EPS = 0.01                                             # initial encoder amplitude |W e_i|


def covariances():
    Sxx = np.diag(LAM / RHO)                              # input variance sigma^2 = lambda / rho
    Sxy = np.diag(LAM)                                    # E[x y^T]
    return jnp.asarray(Sxx), jnp.asarray(Sxy)


def product(Ws):
    W = Ws[0]
    for M in Ws[1:]:
        W = M @ W
    return W


def loss(params, kind, Sxx, Sxy):
    W = product(params["W"])
    A = params["V"] @ W
    if kind == "mae":
        T = jnp.eye(D)
    else:
        T = jax.lax.stop_gradient(W)
    # 1/2 tr(A Sxx A^T) - tr(A Sxy T^T)   (the T Syy T^T term carries no gradient)
    return 0.5 * jnp.trace(A @ Sxx @ A.T) - jnp.trace(A @ Sxy @ T.T)


def init(kind, L, mode, seed):
    """Paper's Assumption 4.1: W^a = eps^(1/L) U^a, V = eps^(1/L) U^v with U orthogonal; U^v
    diagonal for JEPA, U^v (prod U^a) diagonal for MAE. mode: 'diag' (U^a = I), 'orth'
    (random orthogonal U^a), 'gauss' (small Gaussian, violates the assumption)."""
    s = EPS ** (1.0 / L)
    rng = np.random.default_rng(seed)
    if mode == "gauss":
        return {"W": [jnp.asarray(s * rng.normal(size=(D, D)) / np.sqrt(D)) for _ in range(L)],
                "V": jnp.asarray(s * rng.normal(size=(D, D)) / np.sqrt(D))}

    def orth():
        if mode == "diag":
            return np.eye(D)
        q, r = np.linalg.qr(rng.normal(size=(D, D)))
        return q * np.sign(np.diag(r))
    U = [orth() for _ in range(L)]
    P = np.eye(D)
    for M in U:
        P = M @ P
    Uv = np.eye(D) if kind == "jepa" else P.T
    return {"W": [jnp.asarray(s * M) for M in U], "V": jnp.asarray(s * Uv)}


def theory_tstar(kind, L, lam=None):
    """Leading-order critical times: Theorem 4.5 (JEPA) and 4.7 (MAE, L > 1)."""
    lam = LAM if lam is None else lam
    if kind == "jepa":
        return np.array([sum(L / (n * r ** (2 * L - n - 1) * EPS ** (n / L)) for n in range(1, 2 * L))
                         for r in RHO]) / lam
    if L == 1:
        return np.full(D, np.nan)
    return L / (lam * (L - 1) * EPS ** ((L - 1) / L))


def ode_fixed_point(kind, L):
    """Corollary 4.3: MAE -> rho^(L/(L+1)), JEPA -> rho^L."""
    return RHO ** (L / (L + 1)) if kind == "mae" else RHO ** L


def run(kind, L, mode="diag", seed=0, lr=0.02, steps=400000, every=200):
    Sxx, Sxy = covariances()
    params = init(kind, L, mode, seed)
    g = jax.grad(loss)

    @jax.jit
    def chunk(p):
        def body(p, _):
            gr = g(p, kind, Sxx, Sxy)
            return jax.tree.map(lambda a, b: a - lr * b, p, gr), None
        p, _ = jax.lax.scan(body, p, None, length=every)
        return p, jnp.linalg.norm(product(p["W"]), axis=0)

    amps = []
    for _ in range(steps // every):
        params, a = chunk(params)
        amps.append(np.asarray(a))
    amps = np.array(amps)                                 # (T, D)
    final = amps[-1]
    # a feature counts as learned only if it grew well above its initial amplitude
    tstar = np.array([every * (1 + np.argmax(amps[:, i] >= 0.5 * final[i])) if final[i] > 4 * EPS
                      else np.inf for i in range(D)])
    return amps, final, tstar


def main(quick=False, dist="wide"):
    global LAM
    LAM = DISTS[dist]
    steps = 40000 if quick else 400000
    out = {"dist": dist, "lambda": LAM, "rho": RHO, "eps": EPS, "runs": []}
    for kind in ("mae", "jepa"):
        for L in (1, 2, 3, 4):
            for mode, seed in (("diag", 0), ("orth", 0), ("orth", 1), ("orth", 2),
                               ("gauss", 0), ("gauss", 1), ("gauss", 2)):
                amps, final, tstar = run(kind, L, mode, seed, steps=steps)
                fin = np.isfinite(tstar)
                t_rank = np.where(fin, tstar, 1e12)
                r_lam = spearmanr(t_rank, LAM).correlation
                r_rho = spearmanr(t_rank, RHO).correlation
                order = [int(i) for i in np.argsort(t_rank)]
                th = theory_tstar(kind, L)
                r_theory = spearmanr(t_rank, th).correlation if np.isfinite(th).all() else None
                out["runs"].append({"kind": kind, "L": L, "init": f"{mode}{seed}",
                                    "theory_tstar": th, "spearman_t_theory": r_theory,
                                    "fixed_point_theory": ode_fixed_point(kind, L),
                                    "tstar": tstar, "final_amp": final, "spearman_t_lambda": r_lam,
                                    "spearman_t_rho": r_rho, "order": order,
                                    "converged": bool(np.allclose(amps[-1], amps[-len(amps) // 10], rtol=1e-2)),
                                    "amp_trace": amps[:: max(1, len(amps) // 300)]})
                print(f"{kind:4s} L={L} init={mode}{seed}: order={order} "
                      f"rho(t,lam)={r_lam:+.2f} rho(t,rho)={r_rho:+.2f} final={np.round(final, 2)}", flush=True)
    save_json("t1_linear_bias" + ("" if dist == "wide" else "_" + dist), out)


if __name__ == "__main__":
    main(quick="--quick" in sys.argv, dist="narrow" if "--narrow" in sys.argv else "wide")
