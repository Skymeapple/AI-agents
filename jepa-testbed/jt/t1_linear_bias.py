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

from .common import load_json, save_json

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


# ----------------------------------------------------------------------------- amendment 3
# Long runs that decide whether the features a Gaussian-initialised run leaves at amplitude
# ~0 are slow or stuck. Every threshold below is fixed in PROTOCOL.md, amendment 3.
CONV_MAX_STEPS = 40_000_000        # 100x the original 400k-step runs
CONV_ZERO = 1e-3                   # class Z: amplitude below this (10x under the initial EPS) ...
CONV_LEARNED = 4 * EPS             # class F: amplitude above the existing "learned" threshold ...
CONV_RTOL = 1e-4                   # ... and changed by less than this fraction over the last half
CONV_KICK_STEPS = 2_000_000        # length of the stability ("kick") test
FP_RTOL = 0.03                     # "equals rho^L": same tolerance as the fixed-point unit test


def classify(a_half, a_end):
    """Per-feature class from the amplitude at T/2 and at T (amendment 3):
    'F' settled at a non-zero value, 'Z' at or still falling to zero, 'U' undecided."""
    out = []
    for h, e in zip(np.asarray(a_half, float), np.asarray(a_end, float)):
        if e > CONV_LEARNED and abs(e - h) <= CONV_RTOL * e:
            out.append("F")
        elif e < CONV_ZERO and e <= h:
            out.append("Z")
        else:
            out.append("U")
    return out


def run_batch(kind, params_list, lams, checkpoints, lr=0.02, chunk=1000):
    """Plain gradient descent (same rule and step size as `run`) for several runs at once.
    Returns the final params, {step: amplitudes (R, D)} at the checkpoints, and the largest
    gradient entry of each run at the end."""
    P = jax.tree.map(lambda *a: jnp.stack(a), *params_list)
    Sxx = jnp.stack([jnp.diag(jnp.asarray(l / RHO)) for l in lams])
    Sxy = jnp.stack([jnp.diag(jnp.asarray(l)) for l in lams])
    g = jax.grad(loss)

    def one(p, sxx, sxy):
        def body(p, _):
            gr = g(p, kind, sxx, sxy)
            return jax.tree.map(lambda a, b: a - lr * b, p, gr), None
        p, _ = jax.lax.scan(body, p, None, length=chunk)
        gmax = jnp.max(jnp.stack([jnp.abs(x).max() for x in jax.tree.leaves(g(p, kind, sxx, sxy))]))
        return p, jnp.linalg.norm(product(p["W"]), axis=0), gmax

    step = jax.jit(jax.vmap(one))
    assert all(c % chunk == 0 for c in checkpoints)
    amps, a, gmax = {}, None, None
    for s in range(chunk, max(checkpoints) + 1, chunk):
        P, a, gmax = step(P, Sxx, Sxy)
        if s in checkpoints:
            amps[s] = np.asarray(a)
    return P, amps, np.asarray(gmax)


def kick(P, r, i, key):
    """Add a random vector to column i of the first layer of run r, scaled so that feature
    i's encoder amplitude |W e_i| becomes EPS again (its size at initialisation)."""
    W = [np.array(w[r]) for w in P["W"]]
    d = np.asarray(jax.random.normal(key, (D,)))
    rest = np.eye(D)
    for M in W[1:]:
        rest = M @ rest
    W[0][:, i] += d * EPS / np.linalg.norm(rest @ d)
    return {"W": [jnp.asarray(w) for w in W], "V": jnp.asarray(np.array(P["V"][r]))}


def main_converge(kinds=("jepa", "mae"), Ls=(1, 2, 3, 4), seeds=(0, 1, 2), max_steps=CONV_MAX_STEPS):
    """Amendment 3: Gaussian-init runs continued to 40M steps in float64, each feature
    classified F / Z / U, and a kick test on the features that ended in Z."""
    jax.config.update("jax_enable_x64", True)
    grid = np.unique((np.round(np.geomspace(1e3, max_steps, 80) / 1000) * 1000).astype(int))
    checkpoints = sorted(set(grid.tolist()) | {400_000, max_steps // 2, max_steps})
    out = {"rho": RHO, "eps": EPS, "max_steps": max_steps, "lr": 0.02, "dtype": "float64", "runs": []}
    try:                                   # resume: keep the (objective, depth) groups already saved
        prev = load_json("t1_convergence")
        if prev["max_steps"] == max_steps:
            out["runs"] = prev["runs"]
    except FileNotFoundError:
        pass
    done = {(x["kind"], x["L"]) for x in out["runs"]}
    for kind in kinds:
        for L in Ls:
            if (kind, L) in done:
                continue
            tags = [(dist, seed) for dist in ("wide", "narrow") for seed in seeds]
            plist = [init(kind, L, "gauss", seed) for _, seed in tags]
            P, amps, gmax = run_batch(kind, plist, [DISTS[d] for d, _ in tags], checkpoints)
            steps = sorted(amps)
            kicked, kick_tags = [], []
            for r, (dist, seed) in enumerate(tags):
                cls = classify(amps[max_steps // 2][r], amps[max_steps][r])
                for i, c in enumerate(cls):
                    if c == "Z":
                        kicked.append(kick(P, r, i, jax.random.PRNGKey(1000 * seed + i)))
                        kick_tags.append((r, i, dist, float(jnp.linalg.norm(product(kicked[-1]["W"])[:, i]))))
                fp = ode_fixed_point(kind, L)
                a400, aT = amps[400_000][r], amps[max_steps][r]
                out["runs"].append({
                    "kind": kind, "L": L, "dist": dist, "init": f"gauss{seed}",
                    "amp_400k": a400, "amp_half": amps[max_steps // 2][r], "amp_final": aT,
                    "class": cls, "unlearned_at_400k": [bool(x < CONV_LEARNED) for x in a400],
                    "fixed_point_theory": fp,
                    "at_theory_fixed_point": [bool(c == "F" and abs(x - f) <= FP_RTOL * f)
                                              for c, x, f in zip(cls, aT, fp)],
                    "grad_max_final": float(gmax[r]), "kick": {},
                    "trace_steps": steps, "amp_trace": np.array([amps[s][r] for s in steps])})
            if kicked:
                kc = sorted({CONV_KICK_STEPS // 100, CONV_KICK_STEPS // 10, CONV_KICK_STEPS})
                _, kamps, _ = run_batch(kind, kicked, [DISTS[d] for _, _, d, _ in kick_tags], kc)
                base = len(out["runs"]) - len(tags)
                for j, (r, i, _, a0) in enumerate(kick_tags):
                    out["runs"][base + r]["kick"][str(i)] = {
                        "amp_after_kick": a0, "steps": kc, "amp": [float(kamps[s][j][i]) for s in kc]}
            for x in out["runs"][-len(tags):]:
                ks = {i: f"{v['amp'][-1]:.1e}" for i, v in x["kick"].items()}
                print(f"{kind:4s} L={L} {x['dist']:6s} {x['init']}: class={''.join(x['class'])} "
                      f"400k={np.round(x['amp_400k'], 3)} final={np.round(x['amp_final'], 4)} "
                      f"theory={np.round(x['fixed_point_theory'], 3)} |grad|max={x['grad_max_final']:.1e} "
                      f"kick->{ks}", flush=True)
            save_json("t1_convergence", out)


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
    if "--converge" in sys.argv:
        main_converge(kinds=tuple(a for a in sys.argv[1:] if a in ("jepa", "mae")) or ("jepa", "mae"))
        sys.exit()
    main(quick="--quick" in sys.argv, dist="narrow" if "--narrow" in sys.argv else "wide")
