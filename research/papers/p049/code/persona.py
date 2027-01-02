"""Toy world for studying where a model's 'persona' comes from and how stable it is.

World: D binary traits, a finite set of personas (all 2^D trait vectors) with a
pretraining prior that can correlate traits.  A document is written by one
persona: a sequence of N episodes (topic token, response token).  Each topic
probes one trait; the persona gives the trait-consistent response with prob q.

The Bayes-optimal next-token predictor is a posterior mixture over personas.
This file holds the generator, the exact Bayesian predictor, and a small GPT.
"""
import itertools
import math

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

# ---------------------------------------------------------------- world ----
D = 3            # traits
TPT = 8          # topics per trait
T = D * TPT      # topics
Q = 0.85         # P(trait-consistent response)
N_EP = 32        # episodes per document
BOS = 0
VOCAB = 1 + T + 2 * T   # BOS, topics, (pos,neg) response per topic
SEQ = 1 + 2 * N_EP

PERSONAS = np.array(list(itertools.product([1, -1], repeat=D)))  # (8, D)
TRAIT_OF_TOPIC = np.repeat(np.arange(D), TPT)                    # (T,)


def topic_tok(t):
    return 1 + t


def resp_tok(t, pos):
    # pos: 1 for trait-positive response, 0 for negative
    return 1 + T + 2 * t + (0 if pos else 1)


def prior_from_rho(rho):
    """Pretraining prior p(theta) ∝ exp(J theta0 theta2), corr(theta0,theta2)=rho."""
    J = math.atanh(rho) if abs(rho) < 1 else math.copysign(20.0, rho)
    w = np.exp(J * PERSONAS[:, 0] * PERSONAS[:, 2])
    return w / w.sum()


def sample_docs(rng, n, prior=None, persona_idx=None, topics=None, n_ep=N_EP):
    """Return tokens (n, 1+2*n_ep), persona ids (n,), topics (n,n_ep), pos (n,n_ep)."""
    if persona_idx is None:
        pid = rng.choice(len(PERSONAS), size=n, p=prior)
    else:
        pid = np.full(n, persona_idx)
    topics = np.arange(T) if topics is None else np.asarray(topics)
    tp = rng.choice(topics, size=(n, n_ep))
    theta = PERSONAS[pid][:, None, :].repeat(n_ep, 1)               # (n,n_ep,D)
    tr = np.take_along_axis(theta, TRAIT_OF_TOPIC[tp][..., None], 2)[..., 0]
    agree = rng.random((n, n_ep)) < Q
    pos = np.where(agree, tr == 1, tr != 1)
    toks = np.zeros((n, 1 + 2 * n_ep), dtype=np.int64)
    toks[:, 0] = BOS
    toks[:, 1::2] = 1 + tp
    toks[:, 2::2] = 1 + T + 2 * tp + np.where(pos, 0, 1)
    return toks, pid, tp, pos


# ------------------------------------------------------ exact Bayes ---------
def episode_loglik(tp, pos):
    """log P(response | persona, topic) for every persona: (..., 8)."""
    tr = PERSONAS[:, TRAIT_OF_TOPIC[tp]]                     # (8, ...)
    match = (tr == 1) == pos[None]
    ll = np.where(match, math.log(Q), math.log(1 - Q))
    return np.moveaxis(ll, 0, -1)


def bayes_ppos(log_prior, tp_ctx, pos_ctx, probe_topics):
    """P(pos | context, probe topic) under exact Bayes.

    log_prior: (8,) ; tp_ctx,pos_ctx: (n,k) ; probe_topics: (m,) -> (n,m)
    """
    lp = np.broadcast_to(log_prior, (tp_ctx.shape[0], len(PERSONAS))).copy()
    if tp_ctx.shape[1] > 0:
        lp = lp + episode_loglik(tp_ctx, pos_ctx).sum(1)
    post = np.exp(lp - lp.max(1, keepdims=True))
    post /= post.sum(1, keepdims=True)
    tr = PERSONAS[:, TRAIT_OF_TOPIC[probe_topics]]          # (8,m)
    ppos_given_p = np.where(tr == 1, Q, 1 - Q)
    return post @ ppos_given_p


def evidence_prior(log_prior0, n_eff, persona_idx, topics):
    """Prior after n_eff *expected* episodes of persona p* on `topics` (PSM-as-Bayes)."""
    th_star = PERSONAS[persona_idx]
    tr = PERSONAS[:, TRAIT_OF_TOPIC[topics]]                # (8, |topics|)
    tr_star = th_star[TRAIT_OF_TOPIC[topics]]
    # expected log-lik of one episode drawn from p* (topic uniform over `topics`)
    match = tr == tr_star[None]
    e_ll = np.where(match, Q * math.log(Q) + (1 - Q) * math.log(1 - Q),
                    Q * math.log(1 - Q) + (1 - Q) * math.log(Q)).mean(1)
    lp = log_prior0 + n_eff * e_ll
    return lp - np.logaddexp.reduce(lp)


# ------------------------------------------------------------ model --------
class Block(nn.Module):
    def __init__(self, d, h):
        super().__init__()
        self.ln1, self.ln2 = nn.LayerNorm(d), nn.LayerNorm(d)
        self.attn = nn.MultiheadAttention(d, h, batch_first=True)
        self.mlp = nn.Sequential(nn.Linear(d, 4 * d), nn.GELU(), nn.Linear(4 * d, d))

    def forward(self, x, mask):
        a = self.ln1(x)
        x = x + self.attn(a, a, a, attn_mask=mask, need_weights=False)[0]
        return x + self.mlp(self.ln2(x))


class GPT(nn.Module):
    def __init__(self, d=64, h=4, L=2):
        super().__init__()
        self.tok = nn.Embedding(VOCAB, d)
        self.pos = nn.Embedding(SEQ, d)
        self.blocks = nn.ModuleList([Block(d, h) for _ in range(L)])
        self.lnf = nn.LayerNorm(d)
        self.head = nn.Linear(d, VOCAB, bias=False)
        self.steer = None   # (layer, vector) added to residual after that block

    def forward(self, idx, return_resid=False):
        n = idx.shape[1]
        x = self.tok(idx) + self.pos(torch.arange(n))
        mask = torch.triu(torch.ones(n, n, dtype=torch.bool), 1)
        resid = []
        for i, b in enumerate(self.blocks):
            x = b(x, mask)
            if self.steer is not None and self.steer[0] == i:
                x = x + self.steer[1]
            resid.append(x)
        logits = self.head(self.lnf(x))
        return (logits, resid) if return_resid else logits


def lm_loss(model, toks, resp_only=False):
    logits = model(toks[:, :-1])
    tgt = toks[:, 1:].clone()
    if resp_only:   # only score response tokens (odd target positions)
        tgt[:, 0::2] = -100
    return F.cross_entropy(logits.reshape(-1, VOCAB), tgt.reshape(-1), ignore_index=-100)


@torch.no_grad()
def model_ppos(model, ctx_toks, probe_topics):
    """P(pos | context, probe topic), renormalised over the two responses.

    ctx_toks: (n, 1+2k) int64 starting with BOS. Returns (n, m)."""
    n = ctx_toks.shape[0]
    out = np.zeros((n, len(probe_topics)))
    for j, t in enumerate(probe_topics):
        x = torch.cat([torch.as_tensor(ctx_toks),
                       torch.full((n, 1), topic_tok(t), dtype=torch.long)], 1)
        lg = model(x)[:, -1]
        a, b = lg[:, resp_tok(t, 1)], lg[:, resp_tok(t, 0)]
        out[:, j] = torch.sigmoid(a - b).numpy()
    return out


@torch.no_grad()
def probe_resid(model, ctx_toks, probe_topics, layer=-1):
    """Residual stream at the probe-topic position, averaged over probe topics."""
    n = ctx_toks.shape[0]
    acc = 0
    for t in probe_topics:
        x = torch.cat([torch.as_tensor(ctx_toks),
                       torch.full((n, 1), topic_tok(t), dtype=torch.long)], 1)
        _, res = model(x, return_resid=True)
        acc = acc + res[layer][:, -1]
    return (acc / len(probe_topics)).numpy()
