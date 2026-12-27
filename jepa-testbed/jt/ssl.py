"""Self-supervised pretraining methods on MNIST with one shared ViT encoder, and the
frozen-feature evaluation used by T2 and T3.

Methods (all: same encoder, batch, steps, optimiser):
  ijepa      I-JEPA: multi-block masking, predictor, EMA target + stop-grad, LN'd targets
  ijepa_noema       stop-grad target = current online encoder (momentum 0)
  ijepa_nosg        target = online encoder, gradients flow into it (no EMA, no stop-grad)
  ijepa_sigreg      as nosg, plus LeJEPA's SIGReg on target embeddings
  ijepa_vicreg      as nosg, plus VICReg variance/covariance terms on target embeddings
  mae        masked autoencoder: 75% of patches masked, decoder predicts normalised pixels
  vicreg     two augmented views, projector, VICReg loss (augmentation-based joint embedding)
  lejepa     four augmented views, projector, invariance to the view mean + SIGReg
             (first attempt, never completed; differs from the reference, see lejepa_ref)
  lejepa_ref LeJEPA as in the official minimal example (PROTOCOL amendment 3): four views,
             BatchNorm projector to 16-d, per-dimension-mean invariance, SIGReg per view
  random     untrained encoder
"""
from __future__ import annotations

import jax
import jax.numpy as jnp
import numpy as np
import optax

from .common import (GRID, NTOK, Timer, effective_rank, encode, init_encoder, init_mlp,
                     init_predictor, load_json, mlp, patchify, predict, probe_linear,
                     probe_mlp, ridge_r2, save_json, sigreg, vicreg_terms, load_mnist)

D_ENC, N_LAYERS = 64, 3
BATCH, STEPS, LR, WD = 128, 4000, 1e-3, 0.04
N_TGT_BLOCKS, BLOCK, N_CTX = 4, 2, 24
MAE_VISIBLE = 12                       # 49 * 0.25
SIGREG_LAMBDA = 0.05                   # LeJEPA default
EMA_START = 0.996


# ----------------------------------------------------------------------------- masks
def ijepa_masks(rng, B):
    """4 non-overlapping 2x2 target blocks (16 tokens) and a 24-token context drawn from
    the rest. Fixed counts so the batch is rectangular."""
    tgt = np.zeros((B, N_TGT_BLOCKS * BLOCK * BLOCK), np.int32)
    ctx = np.zeros((B, N_CTX), np.int32)
    for b in range(B):
        used = np.zeros((GRID, GRID), bool)
        cells, nb = [], 0
        while nb < N_TGT_BLOCKS:
            r, c = rng.integers(0, GRID - BLOCK + 1, 2)
            if used[r:r + BLOCK, c:c + BLOCK].any():
                continue
            used[r:r + BLOCK, c:c + BLOCK] = True
            nb += 1
            cells += [(r + i) * GRID + c + j for i in range(BLOCK) for j in range(BLOCK)]
        tgt[b] = cells
        rest = np.flatnonzero(~used.ravel())
        ctx[b] = np.sort(rng.choice(rest, N_CTX, replace=False))
    return ctx, tgt


def mae_masks(rng, B):
    perm = np.argsort(rng.random((B, NTOK)), axis=1)
    return np.sort(perm[:, :MAE_VISIBLE], 1).astype(np.int32), np.sort(perm[:, MAE_VISIBLE:], 1).astype(np.int32)


def augment(rng, X):
    """Shift by up to 3 px, random contrast, a random 8x8 erasure, light noise."""
    B = len(X)
    out = np.zeros_like(X)
    pad = np.pad(X, ((0, 0), (3, 3), (3, 3)))
    dx, dy = rng.integers(0, 7, B), rng.integers(0, 7, B)
    for b in range(B):
        out[b] = pad[b, dy[b]:dy[b] + 28, dx[b]:dx[b] + 28]
    out *= rng.uniform(0.6, 1.0, (B, 1, 1))
    ex, ey = rng.integers(0, 21, B), rng.integers(0, 21, B)
    for b in range(B):
        if rng.random() < 0.5:
            out[b, ey[b]:ey[b] + 8, ex[b]:ex[b] + 8] = 0
    return np.clip(out + rng.normal(0, 0.05, out.shape), 0, 1).astype(np.float32)


# ----------------------------------------------------------------------------- losses
def _lnorm(x):
    mu = x.mean(-1, keepdims=True)
    return (x - mu) / jnp.sqrt(x.var(-1, keepdims=True) + 1e-6)


def ijepa_loss(params, tparams, batch, key, variant):
    P, ctx, tgt = batch["P"], batch["ctx"], batch["tgt"]
    if variant == "ijepa":
        full = jax.lax.stop_gradient(encode(tparams, P))
    elif variant == "ijepa_noema":
        full = jax.lax.stop_gradient(encode(params["enc"], P))
    else:
        full = encode(params["enc"], P)
    tgt_emb = jnp.take_along_axis(full, tgt[..., None], axis=1)
    pred = predict(params["pred"], encode(params["enc"], P, ctx), ctx, tgt)
    if variant in ("ijepa", "ijepa_noema", "ijepa_nosg"):
        return ((pred - _lnorm(tgt_emb)) ** 2).mean()
    pl = ((pred - tgt_emb) ** 2).mean()
    z = full.reshape(-1, full.shape[-1])
    z = z[jax.random.choice(key, z.shape[0], (512,), replace=False)]   # LeJEPA-sized sample
    if variant == "ijepa_sigreg":
        return (1 - SIGREG_LAMBDA) * pl + SIGREG_LAMBDA * sigreg(z, jax.random.fold_in(key, 1))
    var, cov = vicreg_terms(z)
    return 25 * pl + 25 * var + cov


def mae_loss(params, tparams, batch, key, variant):
    P, vis, msk = batch["P"], batch["ctx"], batch["tgt"]
    pred = predict(params["pred"], encode(params["enc"], P, vis), vis, msk)
    target = jnp.take_along_axis(P, msk[..., None], axis=1)
    target = (target - target.mean(-1, keepdims=True)) / jnp.sqrt(target.var(-1, keepdims=True) + 1e-6)
    return ((pred - target) ** 2).mean()


def view_embed(params, V):
    """V: (n_views, B, 28, 28) -> projector outputs (n_views, B, k)."""
    n, B = V.shape[:2]
    h = encode(params["enc"], patchify(V.reshape(n * B, 28, 28))).mean(1)
    return mlp(params["proj"], h).reshape(n, B, -1)


def vicreg_loss(params, tparams, batch, key, variant):
    z = view_embed(params, batch["views"])
    inv = ((z[0] - z[1]) ** 2).mean()
    v0, c0 = vicreg_terms(z[0])
    v1, c1 = vicreg_terms(z[1])
    return 25 * inv + 25 * (v0 + v1) + (c0 + c1)


def lejepa_loss(params, tparams, batch, key, variant):
    z = view_embed(params, batch["views"])
    inv = ((z - z.mean(0, keepdims=True)) ** 2).sum(-1).mean()
    keys = jax.random.split(key, z.shape[0])
    sr = jnp.mean(jnp.stack([sigreg(z[i], keys[i]) for i in range(z.shape[0])]))
    return (1 - SIGREG_LAMBDA) * inv + SIGREG_LAMBDA * sr


# LeJEPA reference settings (rbalestr-lab/lejepa MINIMAL.md; PROTOCOL amendment 3)
LEJEPA_REF_VIEWS = 4                   # V = 4
LEJEPA_REF_PROJ = 16                   # proj_dim = 16
LEJEPA_REF_HIDDEN = 4 * D_ENC          # reference: 2048 hidden for a 512-d backbone output
LEJEPA_REF_SIGREG = dict(n_dirs=256, n_t=17, t_max=3.0)   # 256 slices, 17 knots on [0, 3]


def init_bn_mlp(key, sizes):
    """Linear -> BatchNorm -> ReLU per hidden layer, then a plain Linear (torchvision MLP
    with norm_layer=BatchNorm1d, as the reference projector)."""
    ks = jax.random.split(key, len(sizes) - 1)
    return [{**_d, "g": jnp.ones(b), "beta": jnp.zeros(b)} if i < len(sizes) - 2 else _d
            for i, (k, a, b) in enumerate(zip(ks, sizes[:-1], sizes[1:]))
            for _d in [init_mlp(k, [a, b])[0]]]


def bn_mlp(p, x):
    """x: (N, d). BatchNorm uses the statistics of the N rows it is given (training mode);
    the projector is discarded before evaluation, so no running statistics are kept."""
    for l in p[:-1]:
        x = x @ l["w"] + l["b"]
        x = (x - x.mean(0)) / jnp.sqrt(x.var(0) + 1e-5) * l["g"] + l["beta"]
        x = jax.nn.relu(x)
    return x @ p[-1]["w"] + p[-1]["b"]


def lejepa_ref_terms(params, views, key):
    """(invariance, SIGReg) of the reference LeJEPA loss. views: (V, B, 28, 28)."""
    n, B = views.shape[:2]
    h = encode(params["enc"], patchify(views.reshape(n * B, 28, 28))).mean(1)
    z = bn_mlp(params["proj"], h).reshape(n, B, -1)          # BatchNorm over all V*B rows
    inv = ((z.mean(0) - z) ** 2).mean()                      # mean over views, samples and dims
    # one set of slices per step, shared by the views; the statistic is taken per view over
    # its B samples and averaged over views and slices
    sr = jnp.mean(jnp.stack([sigreg(z[i], key, **LEJEPA_REF_SIGREG) for i in range(n)]))
    return inv, sr


def lejepa_ref_loss(params, tparams, batch, key, variant):
    inv, sr = lejepa_ref_terms(params, batch["views"], key)
    return (1 - SIGREG_LAMBDA) * inv + SIGREG_LAMBDA * sr


LOSSES = {"mae": mae_loss, "vicreg": vicreg_loss, "lejepa": lejepa_loss, "lejepa_ref": lejepa_ref_loss}


# ----------------------------------------------------------------------------- training
def pretrain(method, seed, Xtr, steps=STEPS, log=print):
    key = jax.random.PRNGKey(seed)
    k1, k2, k3 = jax.random.split(key, 3)
    params = {"enc": init_encoder(k1, D_ENC, N_LAYERS)}
    if method.startswith("ijepa"):
        params["pred"] = init_predictor(k2, D_ENC, 32, 2)
        loss_fn = lambda p, t, b, k: ijepa_loss(p, t, b, k, method)
    elif method == "mae":
        params["pred"] = init_predictor(k2, D_ENC, 32, 2, d_out=16)
        loss_fn = lambda p, t, b, k: mae_loss(p, t, b, k, method)
    else:
        params["proj"] = (init_bn_mlp(k2, [D_ENC, LEJEPA_REF_HIDDEN, LEJEPA_REF_HIDDEN, LEJEPA_REF_PROJ])
                          if method == "lejepa_ref" else init_mlp(k2, [D_ENC, 256, 256]))
        loss_fn = lambda p, t, b, k: LOSSES[method](p, t, b, k, method)
    tparams = jax.tree.map(lambda a: a, params["enc"])
    if method == "random":
        return params["enc"], {"sec_per_step": 0.0, "loss": []}

    sched = optax.warmup_cosine_decay_schedule(0.0, LR, steps // 10, steps, LR * 0.05)
    opt = optax.chain(optax.clip_by_global_norm(1.0), optax.adamw(sched, weight_decay=WD))
    state = opt.init(params)

    @jax.jit
    def step(params, tparams, state, batch, key, m):
        loss, g = jax.value_and_grad(loss_fn)(params, tparams, batch, key)
        upd, state = opt.update(g, state, params)
        params = optax.apply_updates(params, upd)
        tparams = jax.tree.map(lambda t, o: m * t + (1 - m) * o, tparams, params["enc"])
        return params, tparams, state, loss

    rng = np.random.default_rng(seed)
    losses, terms = [], []
    ref_terms = jax.jit(lejepa_ref_terms)
    with Timer() as tm:
        for s in range(steps):
            idx = rng.integers(0, len(Xtr), BATCH)
            X = Xtr[idx]
            if method in ("vicreg", "lejepa", "lejepa_ref"):
                n = 2 if method == "vicreg" else LEJEPA_REF_VIEWS if method == "lejepa_ref" else 4
                batch = {"views": jnp.asarray(np.stack([augment(rng, X) for _ in range(n)]))}
            else:
                ctx, tgt = (ijepa_masks if method.startswith("ijepa") else mae_masks)(rng, BATCH)
                batch = {"P": jnp.asarray(patchify(X)), "ctx": jnp.asarray(ctx), "tgt": jnp.asarray(tgt)}
            m = EMA_START + (1 - EMA_START) * s / steps
            params, tparams, state, loss = step(params, tparams, state, batch, jax.random.fold_in(key, s), m)
            if s % 250 == 0 or s == steps - 1:
                losses.append((s, float(loss)))
                log(f"  {method} seed={seed} step {s} loss {float(loss):.4f}")
                if method == "lejepa_ref":          # the two terms, on this batch after the update
                    inv, sr = ref_terms(params, batch["views"], jax.random.fold_in(key, s))
                    terms.append((s, float(inv), float(sr)))
    info = {"sec_per_step": tm.elapsed / steps, "loss": losses}
    if terms:
        info["inv_sigreg"] = terms
    return params["enc"], info


def features(enc, X, bs=2000):
    f = jax.jit(lambda P: encode(enc, P).mean(1))
    return np.concatenate([np.asarray(f(jnp.asarray(patchify(X[i:i + bs])))) for i in range(0, len(X), bs)])


def evaluate(enc, data, seed):
    Xtr, ytr, Xte, yte = data
    Ztr, Zte = features(enc, Xtr), features(enc, Xte)
    rng = np.random.default_rng(100 + seed)
    low = []
    for _ in range(3):                                   # 1% labels, 3 draws
        i = rng.choice(len(Ztr), 600, replace=False)
        low.append(probe_linear(Ztr[i], ytr[i], Zte, yte))
    sub = rng.choice(len(Ztr), 10000, replace=False)
    return {"eff_rank": effective_rank(Zte), "feat_std": float(Zte.std(0).mean()),
            "linear": probe_linear(Ztr, ytr, Zte, yte),
            "linear_1pct": float(np.mean(low)), "linear_1pct_draws": low,
            "mlp": probe_mlp(Ztr, ytr, Zte, yte, seed=seed),
            "pixel_r2": ridge_r2(Ztr[sub], Xtr[sub].reshape(-1, 784), Zte, Xte.reshape(-1, 784))}


def run_or_load(method, seed, data, steps=STEPS, log=print):
    name = f"ssl_{method}_s{seed}"
    try:
        r = load_json(name)
        if r.get("steps") == steps:
            return r
    except FileNotFoundError:
        pass
    enc, info = pretrain(method, seed, data[0], steps, log)
    r = {"method": method, "seed": seed, "steps": steps, **info, **evaluate(enc, data, seed)}
    save_json(name, r)
    log(f"{method} seed={seed}: " + ", ".join(f"{k}={r[k]:.3f}" for k in
        ("eff_rank", "linear", "linear_1pct", "mlp", "pixel_r2", "sec_per_step")))
    return r
