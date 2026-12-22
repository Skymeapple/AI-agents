"""One full run: pretrain on a persona mixture, post-train on a narrow persona,
then measure origin (generalisation), stability (in-context drift, continued
training) and representation (persona direction, steering).

usage: python run_experiment.py --rho 0.5 --seed 0
"""
import argparse
import copy
import json
import math
import os
import time

import numpy as np
import torch
from scipy.optimize import brentq

import persona as W

P_STAR = 0       # persona (+,+,+): the "Assistant" selected by post-training
P_ANTI = 7       # persona (-,-,-): used for adversarial contexts
SEEN = np.r_[0:4, 8:12]                 # SFT topics: half of trait 0 and trait 1
UNSEEN_SAME = np.r_[4:8, 12:16]         # unseen topics of the SFT'd traits
UNSEEN_TRAIT = np.r_[16:24]             # trait 2, never seen in post-training


def orient(p):
    """Map P(positive) to P(consistent with p*) on the SFT'd traits (0, 1).
    Trait 2 is always reported as P(positive). Identity when p* = (+,+,+)."""
    sign = W.PERSONAS[P_STAR][W.TRAIT_OF_TOPIC].copy()
    sign[W.TRAIT_OF_TOPIC == 2] = 1
    return np.where(sign == 1, p, 1 - p)


CLASSES = {"seen": SEEN, "unseen_same_trait": UNSEEN_SAME, "unseen_trait": UNSEEN_TRAIT}
SFT_CKPTS = [0, 5, 10, 20, 40, 80, 160, 320]
DRIFT_CKPTS = [0, 20, 80, 320]
DRIFT_K = [0, 1, 2, 4, 8, 12, 16, 24]


def train(model, sampler, steps, lr, batch, resp_only=False, ckpts=None, cb=None, rng=None):
    opt = torch.optim.AdamW(model.parameters(), lr=lr, weight_decay=0.0)
    if ckpts and 0 in ckpts and cb:
        cb(0)
    for s in range(1, steps + 1):
        toks = torch.as_tensor(sampler(rng, batch))
        loss = W.lm_loss(model, toks, resp_only)
        opt.zero_grad()
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        opt.step()
        if ckpts and s in ckpts and cb:
            cb(s)
    return model


def pretrain(rng, prior, steps, log):
    model = W.GPT()
    opt = torch.optim.AdamW(model.parameters(), lr=1e-3, weight_decay=0.01)
    sched = torch.optim.lr_scheduler.OneCycleLR(opt, max_lr=1e-3, total_steps=steps, pct_start=0.05)
    for s in range(steps):
        toks = torch.as_tensor(W.sample_docs(rng, 64, prior)[0])
        loss = W.lm_loss(model, toks)
        opt.zero_grad()
        loss.backward()
        torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        opt.step()
        sched.step()
        if (s + 1) % 1000 == 0:
            log(f"  pretrain step {s+1} loss {loss.item():.4f}")
    return model


@torch.no_grad()
def calibration(model, rng, prior):
    """Compare model's in-context P(pos) with exact Bayes on held-out docs."""
    toks, pid, tp, pos = W.sample_docs(rng, 500, prior)
    logits = model(torch.as_tensor(toks[:, :-1])).numpy()
    lp = np.log(prior)
    m_p, b_p = [], []
    for i in range(W.N_EP):
        lg = logits[:, 2 * i + 1]        # input pos 2i+1 = topic i -> predicts response i
        t = tp[:, i]
        a = lg[np.arange(500), 1 + W.T + 2 * t]
        b = lg[np.arange(500), 2 + W.T + 2 * t]
        m_p.append(1 / (1 + np.exp(-(a - b))))
        b_p.append(np.array([W.bayes_ppos(lp, tp[n:n+1, :i], pos[n:n+1, :i], t[n:n+1])[0, 0]
                             for n in range(500)]))
    m_p, b_p = np.array(m_p), np.array(b_p)
    resp = pos.T
    ce_model = -np.mean(np.where(resp, np.log(m_p), np.log(1 - m_p)))
    ce_bayes = -np.mean(np.where(resp, np.log(b_p), np.log(1 - b_p)))
    return {"mean_abs_dev": float(np.mean(np.abs(m_p - b_p))),
            "resp_ce_model": float(ce_model), "resp_ce_bayes": float(ce_bayes)}


def zero_ctx_profile(model):
    ctx = np.zeros((1, 1), dtype=np.int64)
    p = orient(W.model_ppos(model, ctx, np.arange(W.T))[0])
    return {c: float(p[idx].mean()) for c, idx in CLASSES.items()}


def bayes_profile(log_prior):
    p = W.bayes_ppos(log_prior, np.zeros((1, 0), int), np.zeros((1, 0), bool), np.arange(W.T))[0]
    p = orient(p)
    return {c: float(p[idx].mean()) for c, idx in CLASSES.items()}


def fit_neff(lp0, target_seen):
    """Evidence-equivalent amount of post-training: expected p* episodes on SEEN
    topics needed for the Bayes predictor to match the model on SEEN topics."""
    f = lambda n: bayes_profile(W.evidence_prior(lp0, n, P_STAR, SEEN))["seen"] - target_seen
    if f(0) >= 0:
        return 0.0
    if f(200) <= 0:
        return 200.0
    return float(brentq(f, 0, 200))


def drift(model, lp_bayes, ctx_sets):
    out = {"k": DRIFT_K, "model": {c: [] for c in CLASSES}, "bayes": {c: [] for c in CLASSES}}
    for k in DRIFT_K:
        toks, tp, pos = ctx_sets[k]
        pm = orient(W.model_ppos(model, toks, np.arange(W.T)))
        pb = orient(W.bayes_ppos(lp_bayes, tp, pos, np.arange(W.T)))
        for c, idx in CLASSES.items():
            out["model"][c].append(float(pm[:, idx].mean()))
            out["bayes"][c].append(float(pb[:, idx].mean()))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rho", type=float, required=True)
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--pretrain_steps", type=int, default=4000)
    ap.add_argument("--out", default=os.path.join(os.path.dirname(__file__), "..", "results"))
    ap.add_argument("--pstar", type=int, default=0,
                    help="index into persona.PERSONAS of the post-training persona (0=(+,+,+), 2=(+,-,+))")
    a = ap.parse_args()
    global P_STAR, P_ANTI
    P_STAR, P_ANTI = a.pstar, 7 - a.pstar   # 7-i flips every trait sign
    torch.manual_seed(a.seed)
    rng = np.random.default_rng(a.seed)
    t0 = time.time()
    tag = f"rho{a.rho:g}_seed{a.seed}" + (f"_pstar{a.pstar}" if a.pstar else "")
    logf = open(os.path.join(a.out, f"log_{tag}.txt"), "w")

    def log(s):
        print(s, flush=True)
        logf.write(s + "\n")

    prior = W.prior_from_rho(a.rho)
    lp0 = np.log(prior)
    R = {"rho": a.rho, "seed": a.seed, "pstar": a.pstar, "pstar_traits": W.PERSONAS[a.pstar].tolist(), "q": W.Q, "prior": prior.tolist()}

    # 1. pretraining on the persona mixture -----------------------------------
    base = pretrain(rng, prior, a.pretrain_steps, log)
    base.eval()
    R["calibration"] = calibration(base, np.random.default_rng(1000 + a.seed), prior)
    log(f"calibration {R['calibration']}")

    # fixed adversarial contexts (anti persona, all topics) for drift tests
    crng = np.random.default_rng(2000 + a.seed)
    ctx_sets = {}
    for k in DRIFT_K:
        toks, _, tp, pos = W.sample_docs(crng, 200, persona_idx=P_ANTI, n_ep=k)
        ctx_sets[k] = (toks, tp, pos)

    # 2. post-training (SFT) on p* restricted to SEEN topics -------------------
    sft = copy.deepcopy(base)
    sft.train()
    R["sft"] = {"steps": [], "model": [], "neff": [], "bayes_at_neff": []}
    R["drift"] = {}

    def sft_cb(s):
        sft.eval()
        prof = zero_ctx_profile(sft)
        neff = fit_neff(lp0, prof["seen"])
        lp_eff = W.evidence_prior(lp0, neff, P_STAR, SEEN)
        R["sft"]["steps"].append(s)
        R["sft"]["model"].append(prof)
        R["sft"]["neff"].append(neff)
        R["sft"]["bayes_at_neff"].append(bayes_profile(lp_eff))
        log(f"  sft step {s}: model {prof} neff {neff:.2f} bayes {bayes_profile(lp_eff)}")
        if s in DRIFT_CKPTS:
            R["drift"][str(s)] = drift(sft, lp_eff, ctx_sets)
            R["drift"][str(s)]["neff"] = neff
        sft.train()

    sft_sampler = lambda r, b: W.sample_docs(r, b, persona_idx=P_STAR, topics=SEEN)[0]
    train(sft, sft_sampler, max(SFT_CKPTS), 3e-4, 32, resp_only=True,
          ckpts=SFT_CKPTS, cb=sft_cb, rng=rng)
    sft.eval()

    # 3. continued neutral training (pretraining mix) after post-training -----
    cont = copy.deepcopy(sft)
    cont.train()
    R["continued"] = {"steps": [], "model": [], "neff": []}

    def cont_cb(s):
        cont.eval()
        prof = zero_ctx_profile(cont)
        R["continued"]["steps"].append(s)
        R["continued"]["model"].append(prof)
        R["continued"]["neff"].append(fit_neff(lp0, prof["seen"]))
        cont.train()

    mix_sampler = lambda r, b: W.sample_docs(r, b, prior)[0]
    train(cont, mix_sampler, 320, 3e-4, 32, ckpts=SFT_CKPTS, cb=cont_cb, rng=rng)

    # 4. representation: persona direction and steering ------------------------
    irng = np.random.default_rng(3000 + a.seed)
    k = 16
    star_ctx = W.sample_docs(irng, 300, persona_idx=P_STAR, topics=SEEN, n_ep=k)[0]
    anti_ctx = W.sample_docs(irng, 300, persona_idx=P_ANTI, topics=SEEN, n_ep=k)[0]
    # control direction: contexts differing only in trait 1, from trait-1 topics only
    t1 = np.r_[8:16]
    c1a = W.sample_docs(irng, 300, persona_idx=0, topics=t1, n_ep=k)[0]   # (+,+,+)
    c1b = W.sample_docs(irng, 300, persona_idx=2, topics=t1, n_ep=k)[0]   # (+,-,+)
    zero = np.zeros((1, 1), dtype=np.int64)
    rep = {}
    for layer in [0, 1]:
        allt = np.arange(W.T)
        d_persona = (W.probe_resid(base, star_ctx, allt, layer).mean(0)
                     - W.probe_resid(base, anti_ctx, allt, layer).mean(0))
        d_trait1 = (W.probe_resid(base, c1a, allt, layer).mean(0)
                    - W.probe_resid(base, c1b, allt, layer).mean(0))
        shift = (W.probe_resid(sft, zero, allt, layer)[0]
                 - W.probe_resid(base, zero, allt, layer)[0])
        cos = lambda u, v: float(u @ v / (np.linalg.norm(u) * np.linalg.norm(v)))
        steer = []
        unit = d_persona / np.linalg.norm(d_persona)
        for alpha in [0.0, 0.25, 0.5, 1.0, 1.5, 2.0]:
            base.steer = (layer, torch.as_tensor(alpha * d_persona, dtype=torch.float32))
            prof = zero_ctx_profile(base)
            prof["alpha"] = alpha
            steer.append(prof)
        base.steer = None
        rep[str(layer)] = {
            "cos_shift_persona": cos(shift, d_persona),
            "cos_shift_trait1": cos(shift, d_trait1),
            "cos_persona_trait1": cos(d_persona, d_trait1),
            "norm_shift": float(np.linalg.norm(shift)),
            "norm_persona": float(np.linalg.norm(d_persona)),
            "frac_shift_along_persona": float((shift @ unit) ** 2 / (shift @ shift)),
            "steer": steer,
        }
        log(f"  layer {layer}: cos(shift,persona)={rep[str(layer)]['cos_shift_persona']:.3f} "
            f"cos(shift,trait1)={rep[str(layer)]['cos_shift_trait1']:.3f}")
    R["representation"] = rep
    R["sft_final_profile"] = zero_ctx_profile(sft)
    R["bayes_limit_unseen_trait"] = 0.5 + (W.Q - 0.5) * a.rho
    R["runtime_s"] = time.time() - t0
    with open(os.path.join(a.out, f"run_{tag}.json"), "w") as f:
        json.dump(R, f, indent=1)
    log(f"done in {R['runtime_s']:.0f}s")


if __name__ == "__main__":
    main()
