"""Train small decoder-only transformers on two synthetic tasks and log
item-level, teacher-forced answer log-probabilities at geometrically spaced
checkpoints.

Tasks
-----
mem  : Zipf-weighted memorisation. Each of K keys maps to a fixed random code of
       L answer tokens. Sequence: [key, SEP, a1..aL]. Items = keys.
mqar : Multi-query associative recall (Arora et al. 2023, "Zoology").
       P key/value pairs followed by L queries; answer = value bound to the
       queried key. Fresh random sequences each step; items = a fixed held-out
       set of sequences.

For every checkpoint and item we store, per answer position j, the
teacher-forced log-probability of the correct token and whether it is the
argmax. From these the analysis computes per-item cross-entropy CE_i, sampled
exact match SEM_i = prod_j p_ij = exp(-L * CE_i), and greedy exact match.

Usage: python train.py --task mem --d 32 --steps 4000 --seed 0 --out ../results/runs
"""
import argparse
import math
import os
import time

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F


class Block(nn.Module):
    def __init__(self, d, h):
        super().__init__()
        self.ln1 = nn.LayerNorm(d)
        self.attn = nn.MultiheadAttention(d, h, batch_first=True)
        self.ln2 = nn.LayerNorm(d)
        self.mlp = nn.Sequential(nn.Linear(d, 4 * d), nn.GELU(), nn.Linear(4 * d, d))

    def forward(self, x, mask):
        a = self.ln1(x)
        x = x + self.attn(a, a, a, attn_mask=mask, need_weights=False)[0]
        return x + self.mlp(self.ln2(x))


class GPT(nn.Module):
    def __init__(self, vocab, T, d, n_layer=2, n_head=2):
        super().__init__()
        self.tok = nn.Embedding(vocab, d)
        self.pos = nn.Embedding(T, d)
        self.blocks = nn.ModuleList([Block(d, n_head) for _ in range(n_layer)])
        self.ln = nn.LayerNorm(d)
        self.head = nn.Linear(d, vocab, bias=False)
        self.register_buffer("mask", torch.triu(torch.ones(T, T, dtype=torch.bool), 1))

    def forward(self, idx):
        T = idx.shape[1]
        x = self.tok(idx) + self.pos(torch.arange(T, device=idx.device))
        for b in self.blocks:
            x = b(x, self.mask[:T, :T])
        return self.head(self.ln(x))


# ---------------------------------------------------------------- tasks
class MemTask:
    """Zipf memorisation of random L-token codes."""

    def __init__(self, K=2048, L=6, V=16, zipf=1.0, seed=1234):
        g = np.random.default_rng(seed)
        self.K, self.L, self.V = K, L, V
        self.codes = torch.tensor(g.integers(0, V, size=(K, L)))
        w = 1.0 / np.arange(1, K + 1) ** zipf
        self.freq = w / w.sum()
        self.cdf = np.cumsum(self.freq)
        self.vocab = K + V + 1  # keys | values | SEP
        self.SEP = K + V
        self.T = L + 1  # inputs: key, SEP, a1..a_{L-1}  (targets a1..aL)

    def seqs(self, keys):
        n = len(keys)
        full = torch.cat([keys[:, None], torch.full((n, 1), self.SEP),
                          self.codes[keys] + self.K], 1)  # length L+2
        x, y = full[:, :-1], full[:, 1:]
        ans_mask = torch.zeros_like(y, dtype=torch.bool)
        ans_mask[:, 1:] = True  # targets a1..aL
        return x, y, ans_mask

    def batch(self, B, g):
        keys = torch.tensor(np.minimum(np.searchsorted(self.cdf, g.random(B)), self.K - 1))
        return self.seqs(keys)

    def eval_set(self):
        return self.seqs(torch.arange(self.K)), {"freq": self.freq}


class MQARTask:
    """Multi-query associative recall."""

    def __init__(self, nk=64, nv=64, P=8, L=4, seed=1234):
        self.nk, self.nv, self.P, self.L = nk, nv, P, L
        self.vocab = nk + nv
        self.T = 2 * P + 2 * L - 1
        self.eval_g = np.random.default_rng(seed)

    def _make(self, B, g):
        keys = np.argsort(g.random((B, self.nk)), 1)[:, :self.P]
        vals = g.integers(0, self.nv, size=(B, self.P))
        qi = np.argsort(g.random((B, self.P)), 1)[:, :self.L]
        qk = np.take_along_axis(keys, qi, 1)
        qv = np.take_along_axis(vals, qi, 1)
        ctx = np.stack([keys, vals + self.nk], 2).reshape(B, -1)
        qa = np.stack([qk, qv + self.nk], 2).reshape(B, -1)
        full = torch.tensor(np.concatenate([ctx, qa], 1))
        x, y = full[:, :-1], full[:, 1:]
        ans_mask = torch.zeros_like(y, dtype=torch.bool)
        ans_mask[:, 2 * self.P::2] = True  # targets = answer values
        return x, y, ans_mask

    def batch(self, B, g):
        return self._make(B, g)

    def eval_set(self, n=512):
        return self._make(n, self.eval_g), {}


def evaluate(model, x, y, m, bs=1024):
    model.eval()
    lps, cors = [], []
    with torch.no_grad():
        for i in range(0, len(x), bs):
            logits = model(x[i:i + bs])
            lp = F.log_softmax(logits.float(), -1)
            tgt = y[i:i + bs]
            mm = m[i:i + bs]
            lpc = lp.gather(-1, tgt[..., None])[..., 0]
            cor = lp.argmax(-1) == tgt
            L = int(mm[0].sum())
            lps.append(lpc[mm].view(-1, L).numpy())
            cors.append(cor[mm].view(-1, L).numpy())
    model.train()
    return np.concatenate(lps).astype(np.float32), np.concatenate(cors)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--task", choices=["mem", "mqar"], required=True)
    ap.add_argument("--d", type=int, default=32)
    ap.add_argument("--steps", type=int, default=4000)
    ap.add_argument("--bs", type=int, default=128)
    ap.add_argument("--lr", type=float, default=3e-3)
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--n_ckpt", type=int, default=48)
    ap.add_argument("--out", default="../results/runs")
    a = ap.parse_args()

    torch.manual_seed(a.seed)
    torch.set_num_threads(1)
    g = np.random.default_rng(a.seed)
    task = MemTask() if a.task == "mem" else MQARTask()
    model = GPT(task.vocab, task.T, a.d, n_head=2)
    n_params = sum(p.numel() for p in model.parameters())
    n_nonemb = n_params - model.tok.weight.numel() - model.pos.weight.numel()
    opt = torch.optim.AdamW(model.parameters(), lr=a.lr, weight_decay=0.0)
    warm = max(1, a.steps // 50)
    sched = torch.optim.lr_scheduler.LambdaLR(opt, lambda s: min(1.0, (s + 1) / warm))
    (ex, ey, em), meta = task.eval_set()
    ck = sorted(set(np.unique(np.geomspace(10, a.steps, a.n_ckpt).astype(int)).tolist()))
    steps_l, lp_l, cor_l, tl = [], [], [], []
    t0 = time.time()
    for step in range(1, a.steps + 1):
        x, y, m = task.batch(a.bs, g)
        logits = model(x)
        loss = F.cross_entropy(logits[m], y[m])
        opt.zero_grad(set_to_none=True)
        loss.backward()
        opt.step()
        sched.step()
        if step in ck:
            lp, cor = evaluate(model, ex, ey, em)
            steps_l.append(step); lp_l.append(lp); cor_l.append(cor); tl.append(loss.item())
    os.makedirs(a.out, exist_ok=True)
    tokens_per_step = a.bs * task.T
    fn = os.path.join(a.out, f"{a.task}_d{a.d}_s{a.seed}.npz")
    np.savez_compressed(
        fn, steps=np.array(steps_l), lp=np.stack(lp_l), cor=np.stack(cor_l),
        train_loss=np.array(tl), n_params=n_params, n_nonemb=n_nonemb,
        compute=6.0 * n_nonemb * tokens_per_step * np.array(steps_l),
        d=a.d, seed=a.seed, L=task.L, **meta)
    print(f"{fn} params={n_params} nonemb={n_nonemb} time={time.time()-t0:.0f}s "
          f"final_loss={tl[-1]:.4f} final_tokacc={cor_l[-1].mean():.3f} "
          f"final_EM={cor_l[-1].all(1).mean():.3f}")


if __name__ == "__main__":
    main()
