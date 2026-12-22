"""E3: which data-attribution methods recover how training data shaped a belief?

Ground truth = actual leave-group-out retraining (same init and shuffle seed).
Two regimes:
  A 'joint' : all statements shuffled together (order carries no information)
  B 'late'  : phase 1 on base corpus, then phase 2 on the new statements plus a
              10% replay sample (the strong-recency condition of E2)
For 20 target entities and three groups each (G_late = the m new minority
statements, G_own = half of the entity's own majority statements, G_nbr = all
statements of 3 other entities in the same cluster) we compare the true change
in log p(a_e) with predictions from: an order-blind count law, an order-aware
count law (rho from E2), gradient dot product at the final parameters
(GradDot), an influence function with a damped Gauss-Newton Hessian (IF), and
TracIn over training checkpoints.
"""
import copy
import numpy as np
import torch
from torch.func import functional_call, vmap, grad, jvp, vjp
from scipy.stats import pearsonr, spearmanr
from common import *
from e2_recency import setup, EP1, LR1, WD

SEED = 0
R, LR2, EP2 = 0.1, 0.5, 20
CK1 = 5          # phase-1 checkpoint every CK1 epochs
KAPPA = 0.33     # E1, wd=1e-3, cluster prior
RHO_B = 13.11    # E2, seed 0, condition late_r0.1_lr0.5_ep20
DAMP = 1e-3

w, upd, m, new = setup(SEED)
base = statements(w)
nb_ = len(base)
alld = np.concatenate([base, new])            # row ids: base 0..nb_-1, new nb_..
ids_all = np.arange(len(alld))
rng = np.random.default_rng(7 + SEED)
rep_ids = np.where(rng.random(nb_) < R)[0]
cl = torch.as_tensor(w["cluster"])

# targets: updated entities with m >= 4
cand = [e for e in upd if m[e] >= 4]
targets = list(np.random.default_rng(3).choice(cand, 20, replace=False))
groups = []
grng = np.random.default_rng(5)
for e in targets:
    late = ids_all[(alld[:, 0] == e) & (alld[:, 2] == 2)]
    own = ids_all[(alld[:, 0] == e) & (alld[:, 2] == 0)]
    own = own[: max(1, len(own) // 2)]
    others = [x for x in np.where(w["cluster"] == w["cluster"][e])[0] if x != e and x not in upd]
    nbrs = grng.choice(others, 3, replace=False)
    nbr = ids_all[np.isin(alld[:, 0], nbrs) & (ids_all < nb_)]
    groups += [(e, "late", late), (e, "own", own), (e, "nbr", nbr)]


def logp_target(model, e):
    with torch.no_grad():
        return float(torch.log_softmax(model(torch.tensor([e]), cl[[e]]), -1)[0, w["a"][e]])


def train_A(keep, ckpt_cb=None):
    return train(BeliefNet(seed=SEED), w, alld[keep], EP1, lr=LR1, wd=WD, seed=SEED, ckpt_cb=ckpt_cb)


def train_B(keep, ckpt1=None, ckpt2=None, m1=None):
    if m1 is None:
        b_keep = keep[keep < nb_]
        m1 = train(BeliefNet(seed=SEED), w, alld[b_keep], EP1, lr=LR1, wd=WD, seed=SEED, ckpt_cb=ckpt1)
    mm = copy.deepcopy(m1)
    p2 = np.concatenate([ids_all[nb_:], rep_ids])
    p2 = p2[np.isin(p2, keep)]
    train(mm, w, alld[p2], EP2, lr=LR2, wd=WD, seed=SEED + 1, ckpt_cb=ckpt2)
    return mm, m1


# ---------- gradient machinery ----------
def params_of(model):
    return {k: v.detach().clone() for k, v in model.named_parameters()}


def flat_grads(model, rows):
    """Per-example gradients of log p(v|e) for rows (n,3) -> (n, P)."""
    P = params_of(model)

    def lp(p, e, c, v):
        out = functional_call(model, p, (e[None], c[None]))
        return torch.log_softmax(out, -1)[0].gather(0, v[None])[0]
    Et = torch.as_tensor(rows[:, 0])
    g = vmap(grad(lp), in_dims=(None, 0, 0, 0))(P, Et, cl[Et], torch.as_tensor(rows[:, 1]))
    return torch.cat([g[k].reshape(len(rows), -1) for k in P], 1)


def ggn_solve(model, rows, vecs, iters=150):
    """Solve (G + DAMP I) x = v with CG, G = mean Gauss-Newton matrix over rows."""
    P = params_of(model); keys = list(P); shapes = [P[k].shape for k in keys]
    sizes = [P[k].numel() for k in keys]
    E = torch.as_tensor(rows[:, 0]); C = cl[E]

    def unflat(x):
        out, i = {}, 0
        for k, s, n in zip(keys, shapes, sizes):
            out[k] = x[i:i + n].reshape(s); i += n
        return out

    def f(p):
        return functional_call(model, p, (E, C))
    with torch.no_grad():
        probs = torch.softmax(f(P), -1)
    _, vjp_fn = vjp(f, P)

    def Gv(x):
        _, Jx = jvp(f, (P,), (unflat(x),))
        Hz = probs * Jx - probs * (probs * Jx).sum(-1, keepdim=True)
        g = vjp_fn(Hz / len(rows))[0]
        return torch.cat([g[k].reshape(-1) for k in keys]) + DAMP * x

    sols = []
    for b in vecs:
        x = torch.zeros_like(b); r = b.clone(); p = r.clone(); rs = r @ r
        for _ in range(iters):
            Ap = Gv(p); a = rs / (p @ Ap); x = x + a * p; r = r - a * Ap
            rn = r @ r
            if rn.sqrt() < 1e-6 * b.norm():
                break
            p = r + (rn / rs) * p; rs = rn
        sols.append(x)
    return torch.stack(sols)


def target_rows():
    return np.array([(e, w["a"][e], 0) for e in targets], dtype=np.int64)


def static_scores(model, train_rows_ids):
    gt = flat_grads(model, target_rows())                       # (T, P)
    ihv = ggn_solve(model, alld[train_rows_ids], gt)            # (T, P)
    gd, inf = [], []
    for (e, kind, gid) in groups:
        t = targets.index(e)
        gz = flat_grads(model, alld[gid]).sum(0)
        gd.append(float(gt[t] @ gz)); inf.append(float(ihv[t] @ gz))
    return np.array(gd), np.array(inf)


def tracin_accumulate(store, phase_ids, lr_epochs):
    """Callback factory: at a checkpoint, add lr_weight * g_t . sum_{z in group ∩ phase} g_z."""
    def cb(model, weight):
        gt = flat_grads(model, target_rows())
        for j, (e, kind, gid) in enumerate(groups):
            gg = gid[np.isin(gid, phase_ids)]
            if len(gg) == 0:
                continue
            gz = flat_grads(model, alld[gg]).sum(0)
            store[j] += weight * float(gt[targets.index(e)] @ gz)
    return cb


def count_law(kind, e, gid, rho):
    pi, _ = cluster_prior(w, base)
    pia = pi[e, w["a"][e]]
    na, n, me = w["na"][e], w["n"][e], m[e]
    full = (na + KAPPA * pia) / (n + rho * me + KAPPA)
    if kind == "late":
        wo = (na + KAPPA * pia) / (n + KAPPA)
    elif kind == "own":
        k = len(gid); wo = (na - k + KAPPA * pia) / (n - k + rho * me + KAPPA)
    else:
        wo = full  # neighbours enter only through pi, negligible at this kappa
    return np.log(full) - np.log(wo)


results = {}
for regime in ["A", "B"]:
    full_keep = ids_all
    trc = np.zeros(len(groups))
    if regime == "A":
        cb_tr = tracin_accumulate(trc, ids_all, None)
        def ck(ep, model, lr_ep):
            if (ep + 1) % CK1 == 0:
                cb_tr(model, lr_ep * CK1)
        mfull = train_A(full_keep, ckpt_cb=ck)
        m1_full = None
    else:
        cb1 = tracin_accumulate(trc, np.arange(nb_), None)
        p2_ids = np.concatenate([ids_all[nb_:], rep_ids])
        cb2 = tracin_accumulate(trc, p2_ids, None)
        def ck1(ep, model, lr_ep):
            if (ep + 1) % CK1 == 0:
                cb1(model, lr_ep * CK1)
        def ck2(ep, model, lr_ep):
            cb2(model, lr_ep)
        mfull, m1_full = train_B(full_keep, ckpt1=ck1, ckpt2=ck2)
    base_lp = np.array([logp_target(mfull, e) for e in targets])
    gd, inf = static_scores(mfull, ids_all)

    # noise floor: same data, different shuffle seed
    noise = []
    for s in [1, 2]:
        if regime == "A":
            mm = train(BeliefNet(seed=SEED), w, alld, EP1, lr=LR1, wd=WD, seed=SEED + 100 * s)
        else:
            m1s = train(BeliefNet(seed=SEED), w, base, EP1, lr=LR1, wd=WD, seed=SEED + 100 * s)
            mm = copy.deepcopy(m1s)
            p2 = np.concatenate([ids_all[nb_:], rep_ids])
            train(mm, w, alld[p2], EP2, lr=LR2, wd=WD, seed=SEED + 1 + 100 * s)
        noise.append([logp_target(mm, e) for e in targets])
    noise_sd = float(np.std(np.array(noise) - base_lp[None], axis=None))

    true = []
    for (e, kind, gid) in groups:
        keep = np.setdiff1d(ids_all, gid)
        if regime == "A":
            mm = train_A(keep)
        else:
            mm, _ = train_B(keep, m1=m1_full if kind == "late" else None)
        true.append(base_lp[targets.index(e)] - logp_target(mm, e))
    true = np.array(true)
    cl1 = np.array([count_law(k, e, g, 1.0) for (e, k, g) in groups])
    clr = np.array([count_law(k, e, g, RHO_B if regime == "B" else 1.0) for (e, k, g) in groups])
    kinds = np.array([k for (_, k, _) in groups])
    preds = dict(count_law_order_blind=cl1, count_law_order_aware=clr, graddot=gd, influence=inf, tracin=trc)
    res = dict(noise_sd_logp=noise_sd, true_mean_by_kind={k: float(true[kinds == k].mean()) for k in ["late", "own", "nbr"]},
               true_abs_mean_by_kind={k: float(np.abs(true[kinds == k]).mean()) for k in ["late", "own", "nbr"]},
               methods={})
    for name, p in preds.items():
        # best single scale factor (least squares through origin) to compare magnitudes per kind
        s = float(p @ true / (p @ p)) if p @ p > 0 else 0.0
        late_own_true = float(np.mean(np.abs(true[kinds == "late"])) / np.mean(np.abs(true[kinds == "own"])))
        late_own_pred = float(np.mean(np.abs(p[kinds == "late"])) / max(1e-12, np.mean(np.abs(p[kinds == "own"]))))
        mask = kinds != "nbr"
        res["methods"][name] = dict(
            pearson=float(pearsonr(p, true)[0]), spearman=float(spearmanr(p, true)[0]),
            pearson_late_own=float(pearsonr(p[mask], true[mask])[0]),
            sign_agree=float(np.mean(np.sign(p) == np.sign(true))),
            scaled_mean_by_kind={k: float(s * p[kinds == k].mean()) for k in ["late", "own", "nbr"]},
            late_to_own_ratio_pred=late_own_pred, late_to_own_ratio_true=late_own_true,
            within_kind_spearman={k: float(spearmanr(p[kinds == k], true[kinds == k])[0]) for k in ["late", "own", "nbr"]})
        print(regime, name, {kk: (round(v, 3) if isinstance(v, float) else v) for kk, v in res["methods"][name].items() if kk in ["pearson", "spearman", "sign_agree", "late_to_own_ratio_pred", "late_to_own_ratio_true"]}, flush=True)
    print(regime, "noise_sd", noise_sd, "true by kind", res["true_mean_by_kind"], flush=True)
    res["pairs"] = [dict(entity=int(e), kind=k, size=int(len(g)), true=float(t), **{n: float(preds[n][j]) for n in preds})
                    for j, ((e, k, g), t) in enumerate(zip(groups, true))]
    results[regime] = res
save("e3_attribution.json", results)
