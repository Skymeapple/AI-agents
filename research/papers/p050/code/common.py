"""Shared synthetic world, model and training loop for p050.

A "belief" is the model's conditional distribution p(v | entity) over K answer
values, learned only from training statements (entity, value). Statements about
an entity can conflict; entities are grouped into clusters that share a cluster
descriptor input, so data about one entity can shape beliefs about another.
"""
import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
import json
import math
import numpy as np
import torch
import torch.nn as nn

torch.set_num_threads(1)

RESULTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
os.makedirs(RESULTS, exist_ok=True)

# World parameters (design choices of the toy world, not empirical claims)
N_CLUSTERS = 20
PER_CLUSTER = 20
N_ENT = N_CLUSTERS * PER_CLUSTER
K = 10
P_MODE = 0.6          # prob. an entity's majority value equals its cluster's mode
COUNTS = [1, 2, 4, 8, 16, 32, 64]


def make_world(seed=0):
    rng = np.random.default_rng(seed)
    cluster = np.repeat(np.arange(N_CLUSTERS), PER_CLUSTER)
    mode = rng.integers(0, K, N_CLUSTERS)
    a = np.where(rng.random(N_ENT) < P_MODE, mode[cluster], rng.integers(0, K, N_ENT))
    b = (a + rng.integers(1, K, N_ENT)) % K  # minority value, always != a
    n = rng.choice(COUNTS, N_ENT)
    q = rng.uniform(0.5, 0.95, N_ENT)
    na = np.maximum(1, np.round(q * n)).astype(int)
    na = np.minimum(na, n)
    nb = n - na
    return dict(cluster=cluster, mode=mode, a=a, b=b, n=n, na=na, nb=nb)


def statements(world, extra=None):
    """List of (entity, value, tag) rows. tag: 0=majority, 1=minority, 2=extra."""
    rows = []
    for e in range(N_ENT):
        rows += [(e, world["a"][e], 0)] * int(world["na"][e])
        rows += [(e, world["b"][e], 1)] * int(world["nb"][e])
    if extra is not None:
        rows += [tuple(r) for r in extra]
    return np.array(rows, dtype=np.int64)


class BeliefNet(nn.Module):
    def __init__(self, d=16, h=64, seed=0):
        super().__init__()
        g = torch.Generator().manual_seed(seed)
        self.ent = nn.Embedding(N_ENT, d)
        self.clu = nn.Embedding(N_CLUSTERS, d)
        self.l1 = nn.Linear(2 * d, h)
        self.l2 = nn.Linear(h, K)
        with torch.no_grad():
            for p in self.parameters():
                p.copy_(torch.randn(p.shape, generator=g) * (0.1 if p.dim() > 1 else 0.0))

    def forward(self, e, c):
        x = torch.cat([self.ent(e), self.clu(c)], -1)
        return self.l2(torch.relu(self.l1(x)))


CLUSTER_T = None


def logits_all(model, world):
    e = torch.arange(N_ENT)
    c = torch.as_tensor(world["cluster"])
    return model(e, c)


def train(model, world, data, epochs, lr=0.5, wd=1e-4, bs=128, seed=0, ckpt_cb=None,
          schedule="linear"):
    """Plain minibatch SGD on cross-entropy. data: int array (rows, 3).
    schedule: 'linear' decays lr linearly to 0 over the run; 'const' keeps it fixed.
    ckpt_cb(ep, model, lr_used_this_epoch) is called after every epoch."""
    opt = torch.optim.SGD(model.parameters(), lr=lr, weight_decay=wd)
    steps_per_ep = math.ceil(len(data) / bs); total = epochs * steps_per_ep; step = 0
    rng = np.random.default_rng(seed)
    cl = torch.as_tensor(world["cluster"])
    E = torch.as_tensor(data[:, 0]); V = torch.as_tensor(data[:, 1])
    lossf = nn.CrossEntropyLoss()
    for ep in range(epochs):
        perm = torch.as_tensor(rng.permutation(len(data)))
        lr_sum = 0.0
        for i in range(0, len(data), bs):
            cur = lr * (1 - step / total) if schedule == "linear" else lr
            for gp in opt.param_groups:
                gp["lr"] = cur
            lr_sum += cur; step += 1
            idx = perm[i:i + bs]
            e = E[idx]
            loss = lossf(model(e, cl[e]), V[idx])
            opt.zero_grad(); loss.backward(); opt.step()
        if ckpt_cb is not None:
            ckpt_cb(ep, model, lr_sum / steps_per_ep)
    return model


def beliefs(model, world):
    with torch.no_grad():
        return torch.softmax(logits_all(model, world), -1).numpy()


def cluster_prior(world, data, exclude_entity=True):
    """pi[e, v]: fraction of statements in e's cluster (other entities) with value v."""
    cnt = np.zeros((N_CLUSTERS, K)); per_e = np.zeros((N_ENT, K))
    np.add.at(per_e, (data[:, 0], data[:, 1]), 1)
    for e in range(N_ENT):
        cnt[world["cluster"][e]] += per_e[e]
    pri = cnt[world["cluster"]] - (per_e if exclude_entity else 0)
    pri = pri + 1e-9
    return pri / pri.sum(1, keepdims=True), per_e


def save(name, obj):
    with open(os.path.join(RESULTS, name), "w") as f:
        json.dump(obj, f, indent=2, default=float)
