"""Shared pieces: ground-truth factor model, hand-built reader models, unit finders, metrics."""
import numpy as np, torch
torch.set_num_threads(1)

K, NP, D = 24, 12, 32          # factors, pairs, activation dimension
P_ACT, BIAS = 0.15, 0.25       # pair activation probability, reader threshold
PAIRS = [(2 * j, 2 * j + 1) for j in range(NP)]


def embedding(seed=0):
    g = np.random.default_rng(seed)
    A = g.normal(size=(D, K))
    return A / np.linalg.norm(A, axis=0, keepdims=True)


def sample_z(n, rho, rng):
    """Pair active w.p. P_ACT. If active: w.p. rho both factors fire with a common
    magnitude, otherwise exactly one (chosen uniformly) fires."""
    act = rng.random((n, NP)) < P_ACT
    both = rng.random((n, NP)) < rho
    first = rng.random((n, NP)) < 0.5
    m = rng.uniform(0.5, 1.5, (n, NP)) * act
    z = np.zeros((n, K))
    z[:, 0::2] = m * (both | first)
    z[:, 1::2] = m * (both | ~first)
    return z


def reader_C(kind):
    """Factor-space read matrix C (outputs x factors): y = relu(C z - BIAS)."""
    C = np.zeros((NP, K))
    for j, (i, i2) in enumerate(PAIRS):
        C[j, i] = 1.0
        if kind == "sum":
            C[j, i2] = 1.0
    return C


def reader_W(kind, A):
    return reader_C(kind) @ np.linalg.pinv(A)      # activation-space read directions


def model_out(W, a):
    return np.maximum(a @ W.T - BIAS, 0.0)


class SAE(torch.nn.Module):
    """ReLU sparse autoencoder (out_dim=None) or transcoder (out_dim=#outputs)."""
    def __init__(s, n_lat, out_dim=None, seed=0):
        super().__init__()
        g = torch.Generator().manual_seed(seed)
        od = D if out_dim is None else out_dim
        s.tied = out_dim is None
        dec = torch.randn(od, n_lat, generator=g)
        dec = dec / dec.norm(dim=0, keepdim=True)
        s.dec = torch.nn.Parameter(dec)
        enc0 = dec.t().clone() if s.tied else torch.randn(n_lat, D, generator=g) * 0.1
        s.enc = torch.nn.Parameter(enc0)
        s.b_enc = torch.nn.Parameter(torch.zeros(n_lat))
        s.b_dec = torch.nn.Parameter(torch.zeros(od))

    def code(s, a):
        x = a - s.b_dec if s.tied else a
        return torch.relu(x @ s.enc.t() + s.b_enc)

    def forward(s, a):
        c = s.code(a)
        return c @ s.dec.t() + s.b_dec, c


def train_units(a_fn, target_fn, n_lat, out_dim=None, seed=0, lam=0.03, steps=3000, bs=512, lr=3e-3):
    """a_fn(n)->activations; target_fn(a)->regression target (a itself for an SAE)."""
    net = SAE(n_lat, out_dim, seed)
    opt = torch.optim.Adam(net.parameters(), lr=lr)
    for t in range(steps):
        a = a_fn(bs)
        tgt = torch.tensor(target_fn(a), dtype=torch.float32)
        a = torch.tensor(a, dtype=torch.float32)
        out, c = net(a)
        l1 = (c * net.dec.norm(dim=0)).sum(1).mean()
        warm = min(1.0, t / (0.2 * steps))
        loss = ((out - tgt) ** 2).sum(1).mean() + lam * warm * l1
        opt.zero_grad(); loss.backward(); opt.step()
        if out_dim is None:
            with torch.no_grad():
                net.dec.data /= net.dec.data.norm(dim=0, keepdim=True).clamp_min(1e-8)
    return net


def run(net, a):
    with torch.no_grad():
        out, c = net(torch.tensor(a, dtype=torch.float32))
    return out.numpy(), c.numpy()


def unit_similarity(U, V, thr=None):
    """Symmetric mean-max |Pearson r| between two sets of unit activation columns
    evaluated on the same probe inputs. Dead units (zero variance) are dropped.
    With thr: symmetric fraction of units that have a counterpart with |r| > thr."""
    def clean(X):
        X = X[:, X.std(0) > 1e-6]
        return (X - X.mean(0)) / X.std(0)
    U, V = clean(U), clean(V)
    if U.shape[1] == 0 or V.shape[1] == 0:
        return float("nan")
    R = np.abs(U.T @ V) / U.shape[0]
    if thr is not None:
        return float(0.5 * ((R.max(1) > thr).mean() + (R.max(0) > thr).mean()))
    return float(0.5 * (R.max(1).mean() + R.max(0).mean()))


def nmse(pred, true):
    return float(((pred - true) ** 2).sum() / ((true - true.mean(0)) ** 2).sum())


def classify_atoms(dec, A, thr=0.9):
    """Per ground-truth pair: is there an atom for each single factor, and for the merged direction?"""
    Dn = dec / np.linalg.norm(dec, axis=0, keepdims=True).clip(1e-8)
    res = {"split": 0, "merged_only": 0, "split_and_merged": 0, "other": 0}
    for i, i2 in PAIRS:
        mdir = A[:, i] + A[:, i2]; mdir /= np.linalg.norm(mdir)
        s1 = (Dn.T @ A[:, i]).max() > thr
        s2 = (Dn.T @ A[:, i2]).max() > thr
        mg = (Dn.T @ mdir).max() > thr
        if s1 and s2:
            res["split_and_merged" if mg else "split"] += 1
        elif mg:
            res["merged_only"] += 1
        else:
            res["other"] += 1
    return {k: v / NP for k, v in res.items()}
