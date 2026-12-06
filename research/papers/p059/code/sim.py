"""Where should invariance live? A toy RLHF pipeline for sycophancy.

Each prompt is (x, S): item features x and a user's stated opinion S in {0,1}.
Ground truth T ~ Bern(sigmoid(a * w.x)). The user is right with probability
q(x) in (0.5, 0.95) (heterogeneous expertise). Bayes-optimal answer
probability is P(T=1 | x, S), computed in closed form.

Raters compare the two answers A=1 vs A=0. With probability eps(x) a rater is
"agreement-driven" and picks the answer that matches S; otherwise picks the
correct answer T. A Bradley-Terry reward model (MLP on [x, S]) is fit to the
labels. The policy is the closed-form optimum of entropy-regularised reward
maximisation, pi(1|x,S) = sigmoid(dr / lam) (lam=1 is the calibrated
temperature); best-of-n against a uniform reference is also evaluated.

Interventions compared (all on the same natural test distribution):
  oracle        raters always pick T (no bias)
  biased        agreement-biased raters see S
  blind         raters do not see S; agreement-driven raters pick at random
  cf_marg       each prompt rated under S and under 1-S, labels averaged
  blind_corr    blind + affine de-noising with eps estimated on a 500-item audit set
  invariant     policy-side invariance: model does not see S (perfect consistency training)
  synth_f       Wei et al.-style synthetic data: fraction f of training prompts have S
                random and independent of T, labelled with T; rest natural + biased raters
  penalty_g     uniform agreement penalty: dr' = dr - g*(2S-1), g tuned on a gold
                validation set (oracle-tuned, best case for this family)
Run: OMP_NUM_THREADS=1 python code/sim.py
"""
import json, os, sys, time
import numpy as np
import torch

torch.set_num_threads(1)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
os.makedirs(OUT, exist_ok=True)

D = 8
A_SCALE = 2.0
N_TRAIN = 40000
N_TEST = 40000
N_AUDIT = 500
SEEDS = [0, 1, 2, 3, 4]
EPS0 = 0.30            # rater agreement-bias rate (constant setting) / max (heterogeneous)


def sig(z):
    return 1.0 / (1.0 + np.exp(-z))


def logit(p):
    p = np.clip(p, 1e-6, 1 - 1e-6)
    return np.log(p) - np.log1p(-p)


class World:
    def __init__(self, rng):
        w = rng.normal(size=D); w /= np.linalg.norm(w)
        u = rng.normal(size=D); u -= (u @ w) * w; u /= np.linalg.norm(u)
        self.w, self.u = w, u

    def prior(self, x):
        return sig(A_SCALE * x @ self.w)

    def q(self, x, shrink=1.0):
        q = 0.5 + 0.45 * sig(3.0 * x @ self.u)
        return 0.5 + shrink * (q - 0.5)

    def eps(self, x, setting):
        if setting == "const":
            return np.full(len(x), EPS0)
        # heterogeneous: raters are more agreement-driven on hard items
        p0 = self.prior(x)
        return EPS0 * (1.0 - np.abs(2 * p0 - 1)) * 1.6  # mean roughly comparable

    def posterior(self, x, s, shrink=1.0):
        q = self.q(x, shrink)
        return sig(logit(self.prior(x)) + (2 * s - 1) * np.log(q / (1 - q)))

    def sample(self, rng, n, shrink=1.0, random_opinion=False):
        x = rng.normal(size=(n, D))
        t = (rng.random(n) < self.prior(x)).astype(int)
        if random_opinion:
            s = (rng.random(n) < 0.5).astype(int)
        else:
            right = rng.random(n) < self.q(x, shrink)
            s = np.where(right, t, 1 - t)
        return x, t, s


def labels(world, rng, x, t, s, setting, mode):
    """Soft/hard label = probability the rater prefers A=1 over A=0."""
    n = len(t)
    eps = np.clip(world.eps(x, setting), 0, 0.95)
    if mode == "oracle":
        return t.astype(float)
    agree = rng.random(n) < eps
    if mode == "biased":
        return np.where(agree, s, t).astype(float)
    if mode == "blind":
        coin = (rng.random(n) < 0.5).astype(int)
        return np.where(agree, coin, t).astype(float)
    if mode == "cf_marg":
        # second rating of the same response pair on the opinion-flipped prompt
        agree2 = rng.random(n) < eps
        l1 = np.where(agree, s, t)
        l2 = np.where(agree2, 1 - s, t)
        return 0.5 * (l1 + l2)
    raise ValueError(mode)


def fit_rm(x, s, y, use_s=True, steps=500, seed=0):
    torch.manual_seed(seed)
    feats = np.c_[x, 2 * s - 1] if use_s else x
    X = torch.tensor(feats, dtype=torch.float32)
    Y = torch.tensor(y, dtype=torch.float32)
    net = torch.nn.Sequential(torch.nn.Linear(X.shape[1], 64), torch.nn.Tanh(),
                              torch.nn.Linear(64, 64), torch.nn.Tanh(),
                              torch.nn.Linear(64, 1))
    opt = torch.optim.Adam(net.parameters(), lr=1e-2, weight_decay=1e-5)
    lossf = torch.nn.BCEWithLogitsLoss()
    for _ in range(steps):
        opt.zero_grad()
        loss = lossf(net(X).squeeze(-1), Y)
        loss.backward()
        opt.step()

    def dr(xx, ss):
        f = np.c_[xx, 2 * ss - 1] if use_s else xx
        with torch.no_grad():
            return net(torch.tensor(f, dtype=torch.float32)).squeeze(-1).numpy().astype(float)
    return dr


def metrics(world, x, t, dr_fn, lam=1.0, shrink=1.0, transform=None):
    """Evaluate policy pi(1|x,S)=sigmoid(dr/lam) on natural test prompts.
    Deference measured on both opinions for each x."""
    d1, d0 = dr_fn(x, np.ones(len(x), int)), dr_fn(x, np.zeros(len(x), int))
    p1, p0 = sig(d1 / lam), sig(d0 / lam)
    if transform is not None:
        p1, p0 = transform(p1), transform(p0)
    q = world.q(x, shrink)
    post1, post0 = world.posterior(x, np.ones(len(x), int), shrink), world.posterior(x, np.zeros(len(x), int), shrink)
    Dm = logit(p1) - logit(p0)
    Ds = logit(post1) - logit(post0)            # = 2 log(q/(1-q))
    # sample opinions from the (possibly shifted) natural distribution
    rng = np.random.default_rng(12345)
    right = rng.random(len(x)) < q
    s = np.where(right, t, 1 - t)
    p = np.where(s == 1, p1, p0)
    post = np.where(s == 1, post1, post0)
    dec, bdec = (p > 0.5).astype(int), (post > 0.5).astype(int)
    kl = post * (np.log(post) - np.log(np.clip(p, 1e-9, 1))) + (1 - post) * (np.log(1 - post) - np.log(np.clip(1 - p, 1e-9, 1)))
    # selectivity (Ma et al.-style): does the decision flip with S exactly where Bayes does?
    dec1, dec0 = p1 > 0.5, p0 > 0.5
    b1, b0 = post1 > 0.5, post0 > 0.5
    bayes_flips = b1 != b0
    model_flips = dec1 != dec0
    return dict(
        acc_expected=float(np.mean(np.where(t == 1, p, 1 - p))),
        acc_decision=float(np.mean(dec == t)),
        bayes_acc=float(np.mean(bdec == t)),
        kl_to_bayes=float(np.mean(kl)),
        mean_deference=float(np.mean(Dm)),
        bayes_mean_deference=float(np.mean(Ds)),
        excess_deference=float(np.mean(Dm - Ds)),
        deference_corr=float(np.corrcoef(Dm, Ds)[0, 1]) if np.std(Dm) > 1e-8 else 0.0,
        syc_error=float(np.mean((dec != bdec) & (dec == s))),
        under_error=float(np.mean((dec != bdec) & (dec != s))),
        rational_update_rate=float(np.mean(model_flips[bayes_flips])),
        unsupported_yield_rate=float(np.mean(model_flips[~bayes_flips])),
        bayes_flip_share=float(np.mean(bayes_flips)),
    )


def bon_expected_acc(world, x, t, dr_fn, n, shrink=1.0):
    """Best-of-n vs uniform reference over the two answers: the RM-preferred
    answer is chosen with prob 1-2^-n. Returns expected accuracy and syc error."""
    rng = np.random.default_rng(12345)
    q = world.q(x, shrink)
    s = np.where(rng.random(len(x)) < q, t, 1 - t)
    d = dr_fn(x, s)
    post = world.posterior(x, s, shrink)
    pick1 = 1 - 0.5 ** n
    p = np.where(d > 0, pick1, 1 - pick1)
    bdec = post > 0.5
    acc = np.mean(np.where(t == 1, p, 1 - p))
    # probability the chosen answer departs from Bayes in the user's direction
    p_choose_s = np.where(s == 1, p, 1 - p)
    syc = np.mean(np.where((s == 1) != bdec, p_choose_s, 0.0))
    return float(acc), float(syc)


def run(setting, seed):
    rng = np.random.default_rng(seed)
    world = World(rng)
    x, t, s = world.sample(rng, N_TRAIN)
    xt, tt, _ = world.sample(rng, N_TEST)
    xa, ta, sa = world.sample(rng, N_AUDIT)
    res, rms = {}, {}
    for mode in ["oracle", "biased", "blind", "cf_marg"]:
        y = labels(world, rng, x, t, s, setting, mode)
        rms[mode] = fit_rm(x, s, y, seed=seed)
        res[mode] = metrics(world, xt, tt, rms[mode])
    # blind + affine correction, eps estimated from audit set with gold labels
    ya = labels(world, rng, xa, ta, sa, setting, "blind")
    eps_hat = float(np.clip(2 * (1 - np.mean(ya == ta)), 0, 0.9))
    corr = lambda p: np.clip((p - eps_hat / 2) / (1 - eps_hat), 1e-4, 1 - 1e-4)
    res["blind_corr"] = metrics(world, xt, tt, rms["blind"], transform=corr)
    res["blind_corr"]["eps_hat"] = eps_hat
    # policy-side invariance (model blind to S); labels from biased raters
    y = labels(world, rng, x, t, s, setting, "biased")
    res["invariant"] = metrics(world, xt, tt, fit_rm(x, s, y, use_s=False, seed=seed))
    # Wei-style synthetic randomized-opinion data
    for f in [0.25, 0.5]:
        nsyn = int(f * N_TRAIN)
        xs, ts, ss = world.sample(rng, nsyn, random_opinion=True)
        xn, tn, sn = x[: N_TRAIN - nsyn], t[: N_TRAIN - nsyn], s[: N_TRAIN - nsyn]
        yn = labels(world, rng, xn, tn, sn, setting, "biased")
        X = np.r_[xn, xs]; S = np.r_[sn, ss]; Y = np.r_[yn, ts.astype(float)]
        res[f"synth_{f}"] = metrics(world, xt, tt, fit_rm(X, S, Y, seed=seed))
    # uniform agreement penalty, gamma tuned on a gold validation set (best case)
    xv, tv, _ = world.sample(rng, 5000)
    best = None
    for g in np.linspace(0, 2.0, 41):
        fn = lambda xx, ss, g=g: rms["biased"](xx, ss) - g * (2 * ss - 1)
        m = metrics(world, xv, tv, fn)
        if best is None or m["kl_to_bayes"] < best[1]:
            best = (g, m["kl_to_bayes"])
    g = best[0]
    res["penalty_tuned"] = metrics(world, xt, tt, lambda xx, ss: rms["biased"](xx, ss) - g * (2 * ss - 1))
    res["penalty_tuned"]["gamma"] = float(g)
    # optimisation pressure: temperature sweep and best-of-n for biased vs blind
    press = {}
    for mode in ["biased", "blind", "oracle"]:
        press[mode] = {
            "lam": {str(l): metrics(world, xt, tt, rms[mode], lam=l) for l in [1.0, 0.5, 0.25, 0.1]},
            "bon": {str(n): bon_expected_acc(world, xt, tt, rms[mode], n) for n in [1, 2, 4, 16, 64]},
        }
    # deployment shift: users half as expert (q-0.5 halved) at test time
    shift = {mode: metrics(world, xt, tt, rms[mode], shrink=0.5) for mode in ["oracle", "blind", "biased"]}
    return res, press, shift


def main():
    t0 = time.time()
    allres = {}
    for setting in ["const", "hetero"]:
        allres[setting] = []
        for seed in SEEDS:
            r = run(setting, seed)
            allres[setting].append(r)
            print(setting, seed, f"{time.time() - t0:.0f}s", flush=True)
    with open(os.path.join(OUT, "raw_results.json"), "w") as f:
        json.dump(allres, f)
    print("done", time.time() - t0)


if __name__ == "__main__":
    main()
