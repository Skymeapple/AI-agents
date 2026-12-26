"""Shared pieces: MNIST loading, a bidirectional ViT in pure JAX, the anti-collapse
regularisers (SIGReg, VICReg), and the evaluation probes.

Dependency-light on purpose (jax, optax, numpy, scipy) so each experiment can be read
end to end.
"""
from __future__ import annotations

import gzip
import hashlib
import json
import time
import urllib.request
from pathlib import Path

import jax
import jax.numpy as jnp
import numpy as np
import optax

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
DATA = ROOT / "data"
RESULTS.mkdir(exist_ok=True)

# ----------------------------------------------------------------------------- I/O
def save_json(name, obj):
    def default(o):
        if isinstance(o, (np.floating, np.integer)):
            return o.item()
        if isinstance(o, np.ndarray):
            return o.tolist()
        raise TypeError(type(o))
    p = RESULTS / f"{name}.json"
    p.write_text(json.dumps(obj, indent=1, default=default))
    return p


def load_json(name):
    return json.loads((RESULTS / f"{name}.json").read_text())


class Timer:
    def __enter__(self):
        self.t = time.time()
        return self

    def __exit__(self, *a):
        self.elapsed = time.time() - self.t


# ----------------------------------------------------------------------------- MNIST
MNIST_URL = "https://ossci-datasets.s3.amazonaws.com/mnist/"
MNIST_SHA256 = {
    "train-images-idx3-ubyte.gz": "440fcabf73cc546fa21475e81ea370265605f56be210a4024d2ca8f203523609",
    "train-labels-idx1-ubyte.gz": "3552534a0a558bbed6aed32b30c495cca23d567ec52cac8be1a0730e8010255c",
    "t10k-images-idx3-ubyte.gz": "8d422c7b0a1c1c79245a5bcf07fe86e33eeafee792b84584aec276f5a2dbc4e6",
    "t10k-labels-idx1-ubyte.gz": "f7ae60f92e00ec6debd23a6088c31dbd2371eca3ffa0defaefb259924204aec6",
}


def _fetch(name):
    DATA.mkdir(exist_ok=True)
    path = DATA / name
    if not path.exists():
        urllib.request.urlretrieve(MNIST_URL + name, path)
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    if digest != MNIST_SHA256[name]:
        raise RuntimeError(f"{name}: sha256 mismatch ({digest})")
    with gzip.open(path) as f:
        return f.read()


def load_mnist():
    """Returns Xtr (60000, 28, 28) float32 in [0, 1], ytr, Xte, yte."""
    def images(n):
        b = _fetch(n)
        return np.frombuffer(b, np.uint8, offset=16).reshape(-1, 28, 28).astype(np.float32) / 255.0

    def labels(n):
        return np.frombuffer(_fetch(n), np.uint8, offset=8).astype(np.int32)

    return (images("train-images-idx3-ubyte.gz"), labels("train-labels-idx1-ubyte.gz"),
            images("t10k-images-idx3-ubyte.gz"), labels("t10k-labels-idx1-ubyte.gz"))


PATCH = 4
GRID = 28 // PATCH            # 7 x 7 patches
NTOK = GRID * GRID            # 49
PDIM = PATCH * PATCH          # 16


def patchify(X):
    """(B, 28, 28) -> (B, 49, 16), row-major patch order."""
    B = X.shape[0]
    return X.reshape(B, GRID, PATCH, GRID, PATCH).transpose(0, 1, 3, 2, 4).reshape(B, NTOK, PDIM)


# ----------------------------------------------------------------------------- ViT
def _dense(key, n_in, n_out, scale=None):
    scale = (1.0 / np.sqrt(n_in)) if scale is None else scale
    return {"w": jax.random.normal(key, (n_in, n_out)) * scale, "b": jnp.zeros((n_out,))}


def _lnp(d):
    return {"g": jnp.ones(d), "b": jnp.zeros(d)}


def ln(p, x):
    mu = x.mean(-1, keepdims=True)
    var = ((x - mu) ** 2).mean(-1, keepdims=True)
    return (x - mu) / jnp.sqrt(var + 1e-5) * p["g"] + p["b"]


def init_blocks(key, d, n_layers):
    out = []
    for k in jax.random.split(key, n_layers):
        k = jax.random.split(k, 4)
        out.append({"ln1": _lnp(d), "qkv": _dense(k[0], d, 3 * d),
                    "o": _dense(k[1], d, d, scale=0.02 / np.sqrt(2 * n_layers)),
                    "ln2": _lnp(d), "fc1": _dense(k[2], d, 4 * d),
                    "fc2": _dense(k[3], 4 * d, d, scale=0.02 / np.sqrt(2 * n_layers))})
    return out


def run_blocks(blocks, h, n_heads):
    """Bidirectional pre-LN transformer blocks on h: (B, T, D)."""
    B, T, D = h.shape
    hd = D // n_heads
    for p in blocks:
        z = ln(p["ln1"], h)
        q, k, v = jnp.split(z @ p["qkv"]["w"] + p["qkv"]["b"], 3, axis=-1)
        q, k, v = (a.reshape(B, T, n_heads, hd).transpose(0, 2, 1, 3) for a in (q, k, v))
        att = jax.nn.softmax(q @ k.transpose(0, 1, 3, 2) / np.sqrt(hd), axis=-1)
        h = h + (att @ v).transpose(0, 2, 1, 3).reshape(B, T, D) @ p["o"]["w"] + p["o"]["b"]
        z = ln(p["ln2"], h)
        h = h + jax.nn.gelu(z @ p["fc1"]["w"] + p["fc1"]["b"]) @ p["fc2"]["w"] + p["fc2"]["b"]
    return h


def init_encoder(key, d=64, n_layers=3):
    k = jax.random.split(key, 3)
    return {"read_in": _dense(k[0], PDIM, d), "pos": jax.random.normal(k[1], (NTOK, d)) * 0.02,
            "blocks": init_blocks(k[2], d, n_layers), "ln_f": _lnp(d)}


def encode(p, patches, idx=None, n_heads=4):
    """patches: (B, 49, 16). idx: optional (B, K) token indices to keep (I-JEPA context /
    MAE visible set). Returns (B, K or 49, d)."""
    h = patches @ p["read_in"]["w"] + p["read_in"]["b"] + p["pos"]
    if idx is not None:
        h = jnp.take_along_axis(h, idx[..., None], axis=1)
    return ln(p["ln_f"], run_blocks(p["blocks"], h, n_heads))


def init_predictor(key, d_in=64, d=32, n_layers=2, d_out=None):
    """Narrow ViT that fills in mask tokens at given positions (I-JEPA predictor and MAE
    decoder share this shape)."""
    k = jax.random.split(key, 5)
    return {"proj_in": _dense(k[0], d_in, d), "mask": jax.random.normal(k[1], (d,)) * 0.02,
            "pos": jax.random.normal(k[2], (NTOK, d)) * 0.02, "blocks": init_blocks(k[3], d, n_layers),
            "ln_f": _lnp(d), "proj_out": _dense(k[4], d, d_out or d_in)}


def predict(p, ctx, ctx_idx, tgt_idx, n_heads=4):
    """ctx: (B, Kc, d_in) context embeddings at ctx_idx; returns predictions at tgt_idx."""
    B, Kt = tgt_idx.shape
    hc = ctx @ p["proj_in"]["w"] + p["proj_in"]["b"] + p["pos"][ctx_idx]
    ht = p["mask"][None, None, :] + p["pos"][tgt_idx]
    h = run_blocks(p["blocks"], jnp.concatenate([hc, ht], 1), n_heads)[:, -Kt:]
    return ln(p["ln_f"], h) @ p["proj_out"]["w"] + p["proj_out"]["b"]


def init_mlp(key, sizes):
    ks = jax.random.split(key, len(sizes) - 1)
    return [_dense(k, a, b) for k, a, b in zip(ks, sizes[:-1], sizes[1:])]


def mlp(p, x):
    for i, l in enumerate(p):
        x = x @ l["w"] + l["b"]
        if i < len(p) - 1:
            x = jax.nn.gelu(x)
    return x


# ----------------------------------------------------------------------------- regularisers
def sigreg(z, key, n_dirs=256, n_t=17, t_max=4.0):
    """LeJEPA's SIGReg: project embeddings z (N, D) on random unit directions and score each
    1-D marginal against N(0, 1) with the Epps-Pulley characteristic-function statistic
    (weight exp(-t^2/2), trapezoid quadrature on [0, t_max], symmetric in t)."""
    a = jax.random.normal(key, (z.shape[1], n_dirs))
    a = a / jnp.linalg.norm(a, axis=0, keepdims=True)
    h = z @ a                                        # (N, M)
    t = jnp.linspace(0.0, t_max, n_t)
    th = h[None] * t[:, None, None]                  # (T, N, M)
    cos_m, sin_m = jnp.cos(th).mean(1), jnp.sin(th).mean(1)
    phi0 = jnp.exp(-t ** 2 / 2)[:, None]
    err = (cos_m - phi0) ** 2 + sin_m ** 2           # |phi_N(t) - phi_0(t)|^2
    w = jnp.exp(-t ** 2 / 2)[:, None]
    integ = jnp.trapezoid(err * w, t, axis=0) * 2    # symmetric over t
    return integ.mean() * z.shape[0]


def vicreg_terms(z):
    """Variance hinge (std >= 1) and off-diagonal covariance penalty of z (N, D)."""
    z = z - z.mean(0)
    std = jnp.sqrt(z.var(0) + 1e-4)
    var = jax.nn.relu(1.0 - std).mean()
    c = (z.T @ z) / (z.shape[0] - 1)
    off = (c ** 2).sum() - (jnp.diag(c) ** 2).sum()
    return var, off / z.shape[1]


# ----------------------------------------------------------------------------- probes
def effective_rank(z):
    """exp(entropy) of the normalised singular-value spectrum of centred z."""
    s = np.linalg.svd(z - z.mean(0), compute_uv=False)
    p = s / s.sum()
    p = p[p > 0]
    return float(np.exp(-(p * np.log(p)).sum()))


def probe_linear(Ztr, ytr, Zte, yte, n_classes=10, l2=1e-4, steps=500, lr=0.05):
    """Multinomial logistic regression on standardised features (full-batch Adam)."""
    mu, sd = Ztr.mean(0), Ztr.std(0) + 1e-6
    Xs, Xt = jnp.asarray((Ztr - mu) / sd), jnp.asarray((Zte - mu) / sd)
    y = jnp.asarray(ytr)
    p = {"W": jnp.zeros((Ztr.shape[1], n_classes)), "b": jnp.zeros(n_classes)}
    opt = optax.adam(lr)

    def loss(p):
        lp = jax.nn.log_softmax(Xs @ p["W"] + p["b"], -1)
        return -jnp.take_along_axis(lp, y[:, None], -1).mean() + l2 * (p["W"] ** 2).sum()

    @jax.jit
    def run(p):
        def body(c, _):
            p, st = c
            u, st = opt.update(jax.grad(loss)(p), st, p)
            return (optax.apply_updates(p, u), st), None
        return jax.lax.scan(body, (p, opt.init(p)), None, length=steps)[0][0]

    p = run(p)
    return float(((Xt @ p["W"] + p["b"]).argmax(-1) == jnp.asarray(yte)).mean())


def probe_mlp(Ztr, ytr, Zte, yte, n_classes=10, hidden=256, steps=1500, lr=3e-3, seed=0, batch=1024):
    """One-hidden-layer MLP probe (minibatch Adam) on standardised features."""
    mu, sd = Ztr.mean(0), Ztr.std(0) + 1e-6
    Xs, Xt = (Ztr - mu) / sd, jnp.asarray((Zte - mu) / sd)
    p = init_mlp(jax.random.PRNGKey(seed), [Ztr.shape[1], hidden, n_classes])
    opt = optax.adamw(lr, weight_decay=1e-4)
    st = opt.init(p)

    @jax.jit
    def step(p, st, x, y):
        def loss(p):
            lp = jax.nn.log_softmax(mlp(p, x), -1)
            return -jnp.take_along_axis(lp, y[:, None], -1).mean()
        u, st = opt.update(jax.grad(loss)(p), st, p)
        return optax.apply_updates(p, u), st

    rng = np.random.default_rng(seed)
    for _ in range(steps):
        i = rng.integers(0, len(Xs), min(batch, len(Xs)))
        p, st = step(p, st, jnp.asarray(Xs[i]), jnp.asarray(ytr[i]))
    return float((mlp(p, Xt).argmax(-1) == jnp.asarray(yte)).mean())


def ridge_r2(Ztr, Ytr, Zte, Yte, lam=1e-3):
    """Linear (ridge) decoding of Y from Z; returns test R^2 pooled over all outputs."""
    mu = Ztr.mean(0)
    Zc = Ztr - mu
    W = np.linalg.solve(Zc.T @ Zc + lam * len(Zc) * np.eye(Zc.shape[1]), Zc.T @ (Ytr - Ytr.mean(0)))
    pred = (Zte - mu) @ W + Ytr.mean(0)
    return float(1 - ((Yte - pred) ** 2).sum() / ((Yte - Yte.mean(0)) ** 2).sum())
