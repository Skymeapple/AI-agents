"""T4 -- Planning with a latent (JEPA) world model vs a pixel world model.

World: a point agent in [0,1]^2 shown as a small Gaussian blob on a 16x16 image; an action
moves it by at most 0.08 per axis (clipped at the walls). Optional distractor: i.i.d.
uniform "TV static" added to a 5x5 corner patch of every frame.

World models, trained on random-walk data with a 3-step rollout loss:
  jepa : encoder E (MLP -> 16-d), action-conditioned residual predictor in latent space,
         no EMA / stop-grad; SIGReg on E's outputs prevents collapse (LeJEPA / LeWM style)
  pixel: predicts the next image directly (MSE)
Planner: CEM model-predictive control (horizon 5, 200 samples, 20 elites, 4 iterations),
executing the first action and replanning each step. Cost = sum over the horizon of the
L1 latent distance to the goal embedding (jepa, as in V-JEPA 2-AC) or the pixel MSE to
the goal image (pixel). Bounds: oracle (true dynamics, true distance) and random actions.
Success = true distance to goal < 0.05 within 30 steps.
"""
from __future__ import annotations

import sys

import jax
import jax.numpy as jnp
import numpy as np
import optax

from .common import Timer, init_mlp, load_json, mlp, save_json, sigreg

RES, SIG, AMAX = 16, 0.7, 0.08
ZDIM, H, POP, ELITE, ITERS, MAXSTEPS, TOL = 16, 5, 200, 20, 4, 30, 0.05
SIGREG_LAMBDA = 0.05
COORDS = np.stack(np.meshgrid(np.arange(RES), np.arange(RES), indexing="ij"), -1).reshape(-1, 2)


def render(s, static=None):
    """s: (..., 2) in [0,1] -> (..., 256) images; static: (..., 25) noise or None."""
    c = jnp.asarray(COORDS, jnp.float32)
    d2 = ((s[..., None, :] * (RES - 1) - c) ** 2).sum(-1)
    img = jnp.exp(-d2 / (2 * SIG ** 2))
    if static is not None:
        img = img.reshape(img.shape[:-1] + (RES, RES))
        img = img.at[..., :5, :5].add(static.reshape(static.shape[:-1] + (5, 5)))
        img = img.reshape(img.shape[:-2] + (RES * RES,))
    return img


def step_env(s, a):
    return jnp.clip(s + jnp.clip(a, -AMAX, AMAX), 0.0, 1.0)


def make_data(rng, n_traj=3000, T=16):
    s = np.zeros((n_traj, T + 1, 2), np.float32)
    a = rng.uniform(-AMAX, AMAX, (n_traj, T, 2)).astype(np.float32)
    s[:, 0] = rng.uniform(0, 1, (n_traj, 2))
    for t in range(T):
        s[:, t + 1] = np.clip(s[:, t] + a[:, t], 0, 1)
    return s, a


def obs(s, key, distractor):
    static = jax.random.uniform(key, s.shape[:-1] + (25,)) if distractor else None
    return render(s, static)


# ----------------------------------------------------------------------------- models
def init_model(kind, key):
    k1, k2 = jax.random.split(key)
    if kind == "jepa":
        return {"E": init_mlp(k1, [RES * RES, 256, 256, ZDIM]), "P": init_mlp(k2, [ZDIM + 2, 256, 256, ZDIM])}
    return {"P": init_mlp(k2, [RES * RES + 2, 512, 512, RES * RES])}


def embed(kind, p, o):
    return mlp(p["E"], o) if kind == "jepa" else o


def advance(kind, p, z, a):
    return z + mlp(p["P"], jnp.concatenate([z, a / AMAX], -1))


def train_model(kind, seed, distractor, steps=8000, K=3, B=256):
    rng = np.random.default_rng(seed)
    S, A = make_data(rng)
    key = jax.random.PRNGKey(seed)
    p = init_model(kind, key)
    opt = optax.adam(optax.cosine_decay_schedule(1e-3, steps, 0.05))
    st = opt.init(p)

    def loss(p, s, a, k):
        o = obs(s, k, distractor)                                # (B, K+1, 256)
        z = embed(kind, p, o)
        zh, l = z[:, 0], 0.0
        for t in range(K):
            zh = advance(kind, p, zh, a[:, t])
            l = l + jnp.abs(zh - z[:, t + 1]).mean() if kind == "jepa" else l + ((zh - o[:, t + 1]) ** 2).mean()
        l = l / K
        if kind == "jepa":
            l = (1 - SIGREG_LAMBDA) * l + SIGREG_LAMBDA * sigreg(z.reshape(-1, ZDIM)[:512], jax.random.fold_in(k, 7))
        return l

    @jax.jit
    def update(p, st, s, a, k):
        l, g = jax.value_and_grad(loss)(p, s, a, k)
        u, st = opt.update(g, st, p)
        return optax.apply_updates(p, u), st, l

    for i in range(steps):
        n = rng.integers(0, len(S), B)
        t0 = rng.integers(0, S.shape[1] - K, B)
        s = np.stack([S[n, t0 + j] for j in range(K + 1)], 1)
        a = np.stack([A[n, t0 + j] for j in range(K)], 1)
        p, st, l = update(p, st, jnp.asarray(s), jnp.asarray(a), jax.random.PRNGKey(seed * 100000 + i))
    return p, float(l)


# ----------------------------------------------------------------------------- planning
def make_planner(kind, p):
    """Returns plan(state_obs (N,256) or states (N,2), goal_obs/goal_state, key) -> actions (N,2)."""
    def cost_fn(z0, zg, acts):                                   # acts: (H, 2)
        def body(z, a):
            if kind == "oracle":
                z = step_env(z, a)
                return z, jnp.linalg.norm(z - zg)
            z = advance(kind, p, z, a)
            d = jnp.abs(z - zg).sum() if kind == "jepa" else ((z - zg) ** 2).mean()
            return z, d
        return jax.lax.scan(body, z0, acts)[1].sum()

    def plan_one(z0, zg, key):
        mu, sd = jnp.zeros((H, 2)), jnp.full((H, 2), AMAX)

        def it(c, k):
            mu, sd = c
            acts = jnp.clip(mu + sd * jax.random.normal(k, (POP, H, 2)), -AMAX, AMAX)
            costs = jax.vmap(cost_fn, (None, None, 0))(z0, zg, acts)
            el = acts[jnp.argsort(costs)[:ELITE]]
            return (el.mean(0), el.std(0) + 1e-3), None
        (mu, _), _ = jax.lax.scan(it, (mu, sd), jax.random.split(key, ITERS))
        return mu[0]

    return jax.jit(jax.vmap(plan_one, (0, 0, 0)))


def evaluate(kind, p, seed, distractor, n_ep=100):
    rng = np.random.default_rng(10_000 + seed)
    s = rng.uniform(0, 1, (n_ep, 2)).astype(np.float32)
    g = rng.uniform(0, 1, (n_ep, 2)).astype(np.float32)
    dist0 = np.linalg.norm(s - g, axis=1)
    key = jax.random.PRNGKey(20_000 + seed)
    planner = None if kind == "random" else make_planner(kind, p)
    if kind in ("jepa", "pixel"):
        zg = embed(kind, p, obs(jnp.asarray(g), jax.random.fold_in(key, 1), distractor))
    else:
        zg = jnp.asarray(g)
    done = np.zeros(n_ep, bool)
    st = jnp.asarray(s)
    t_plan = 0.0
    for t in range(MAXSTEPS):
        k = jax.random.fold_in(key, 100 + t)
        if kind == "random":
            a = jax.random.uniform(k, (n_ep, 2), minval=-AMAX, maxval=AMAX)
        else:
            z0 = st if kind == "oracle" else embed(kind, p, obs(st, jax.random.fold_in(k, 1), distractor))
            with Timer() as tm:
                a = planner(z0, zg, jax.random.split(k, n_ep)).block_until_ready()
            if t > 0:                                            # exclude compile time
                t_plan += tm.elapsed
        st = jnp.where(jnp.asarray(done)[:, None], st, step_env(st, a))
        done |= np.linalg.norm(np.asarray(st) - g, axis=1) < TOL
    return {"success": done, "dist0": dist0, "plan_sec_per_step_per_episode": t_plan / (MAXSTEPS - 1) / n_ep}


def bins(r):
    d, ok = np.asarray(r["dist0"]), np.asarray(r["success"])
    out = {"all": float(ok.mean())}
    for name, m in (("near<0.2", d < 0.2), ("mid0.2-0.5", (d >= 0.2) & (d <= 0.5)), ("far>0.5", d > 0.5)):
        out[name] = float(ok[m].mean()) if m.any() else None
        out["n_" + name] = int(m.sum())
    return out


def main(quick=False):
    steps = 800 if quick else 8000
    seeds = (0,) if quick else (0, 1, 2)
    res = []
    for distractor in (False, True):
        for seed in seeds:
            for kind in ("oracle", "random", "jepa", "pixel"):
                name = f"t4/{kind}_d{int(distractor)}_s{seed}" + ("_quick" if quick else "")
                try:                                             # resume: each run is cached
                    res.append(load_json(name))
                    continue
                except FileNotFoundError:
                    pass
                p, final_loss = (train_model(kind, seed, distractor, steps) if kind in ("jepa", "pixel")
                                 else (None, None))
                r = evaluate(kind, p, seed, distractor)
                b = bins(r)
                res.append({"kind": kind, "seed": seed, "distractor": distractor, "train_loss": final_loss,
                            "plan_sec": r["plan_sec_per_step_per_episode"], **b,
                            "success": r["success"], "dist0": r["dist0"]})
                save_json(name, res[-1])
                print(f"distractor={distractor} seed={seed} {kind:6s} " +
                      " ".join(f"{k}={v:.2f}" for k, v in b.items() if not k.startswith("n_") and v is not None) +
                      f" plan_ms={1000 * r['plan_sec_per_step_per_episode']:.3f}", flush=True)
    save_json("t4_planning" + ("_quick" if quick else ""), res)


if __name__ == "__main__":
    main(quick="--quick" in sys.argv)
