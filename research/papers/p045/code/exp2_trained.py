"""Experiment 2: edits in a trained non-linear network with a superposed bottleneck.
f (n sparse features) -> h = E f (d dims) -> ReLU(W1 h + b1) -> y = W2 z + b2.
For each concept i the target behaviour is the network's own output with f_i set to 0.
Run: OMP_NUM_THREADS=1 python exp2_trained.py <seed>"""
import json, os, sys, time
import numpy as np
import torch
from common import fit_threshold_reader

torch.set_num_threads(1)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
N, HID, M = 64, 128, 32
DS = [16, 24, 32, 48, 64]
K_EVAL, K_FT = 16, 4
N_TRAIN, N_TEST = 50000, 50000
SAE_L1 = [0.01, 0.03, 0.1]
SAE_SIZE = 128


def sample(g, n_samples, p):
    return ((torch.rand(n_samples, N, generator=g) < p) * torch.rand(n_samples, N, generator=g)).float()


class Net(torch.nn.Module):
    def __init__(self, d):
        super().__init__()
        self.E = torch.nn.Linear(N, d, bias=False)
        self.l1 = torch.nn.Linear(d, HID)
        self.l2 = torch.nn.Linear(HID, M)

    def down(self, h):
        return self.l2(torch.relu(self.l1(h)))

    def forward(self, f):
        return self.down(self.E(f))


def train_net(d, p, A, seed):
    torch.manual_seed(seed); g = torch.Generator().manual_seed(seed)
    net = Net(d); steps = 6000
    opt = torch.optim.Adam(net.parameters(), lr=3e-3)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, steps)
    for _ in range(steps):
        f = sample(g, 1024, p)
        loss = ((net(f) - torch.relu(f @ A.T)) ** 2).mean()
        opt.zero_grad(); loss.backward(); opt.step(); sched.step()
    for q in net.parameters(): q.requires_grad_(False)
    return net


def train_mlp_reader(Htr, Ftr, seed, steps=2000):
    torch.manual_seed(seed); g = torch.Generator().manual_seed(seed)
    sx = Htr.std(0, keepdim=True) + 1e-8
    mlp = torch.nn.Sequential(torch.nn.Linear(Htr.shape[1], 128), torch.nn.ReLU(),
                              torch.nn.Linear(128, 128), torch.nn.ReLU(), torch.nn.Linear(128, Ftr.shape[1]))
    opt = torch.optim.Adam(mlp.parameters(), lr=2e-3)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, steps)
    for _ in range(steps):
        idx = torch.randint(0, Htr.shape[0], (1024,), generator=g)
        loss = ((mlp(Htr[idx] / sx) - Ftr[idx]) ** 2).mean()
        opt.zero_grad(); loss.backward(); opt.step(); sched.step()
    return lambda H: mlp(H / sx).detach()


def train_sae(Htr, l1, seed, steps=4000):
    """Standard ReLU SAE with unit-norm decoder columns and an L1 penalty."""
    torch.manual_seed(seed); g = torch.Generator().manual_seed(seed)
    d = Htr.shape[1]; scale = Htr.norm(dim=1).mean()
    X = Htr / scale
    Wd = torch.nn.Parameter(torch.nn.functional.normalize(torch.randn(d, SAE_SIZE), dim=0))
    We = torch.nn.Parameter(Wd.detach().T.clone()); be = torch.nn.Parameter(torch.zeros(SAE_SIZE))
    bd = torch.nn.Parameter(X.mean(0).clone())
    opt = torch.optim.Adam([Wd, We, be, bd], lr=2e-3)
    for _ in range(steps):
        idx = torch.randint(0, X.shape[0], (1024,), generator=g)
        x = X[idx]; z = torch.relu((x - bd) @ We.T + be)
        loss = ((z @ Wd.T + bd - x) ** 2).sum(1).mean() + l1 * z.sum(1).mean()
        opt.zero_grad(); loss.backward(); opt.step()
        with torch.no_grad(): Wd.data = torch.nn.functional.normalize(Wd.data, dim=0)
    Wd, We, be, bd = [t.detach() for t in (Wd, We, be, bd)]
    enc = lambda H: torch.relu((H / scale - bd) @ We.T + be)
    dec_cols = Wd * scale                        # contribution of latent k to h is z_k * dec_cols[:, k]
    with torch.no_grad():
        z = enc(Htr); rec = z @ dec_cols.T + bd * scale
        r2 = 1 - ((rec - Htr) ** 2).sum() / ((Htr - Htr.mean(0)) ** 2).sum()
        l0 = (z > 0).float().sum(1).mean()
    return enc, dec_cols, float(r2), float(l0)


def finetune(net, p, i, which, seed, steps=1000):
    """Gradient fine-tuning of downstream weights on counterfactual targets."""
    import copy
    ft = copy.deepcopy(net); g = torch.Generator().manual_seed(seed + 77)
    params = list(ft.l1.parameters()) + (list(ft.l2.parameters()) if which == "all" else [])
    for q in params: q.requires_grad_(True)
    opt = torch.optim.Adam(params, lr=1e-3)
    sched = torch.optim.lr_scheduler.CosineAnnealingLR(opt, steps)
    for _ in range(steps):
        f = sample(g, 1024, p); f0 = f.clone(); f0[:, i] = 0
        loss = ((ft(f) - net(f0)) ** 2).mean()
        opt.zero_grad(); loss.backward(); opt.step(); sched.step()
    for q in params: q.requires_grad_(False)
    return ft


def run(seed):
    g = torch.Generator().manual_seed(seed)
    p = torch.exp(torch.empty(N).uniform_(np.log(0.02), np.log(0.3), generator=g))
    A = torch.zeros(M, N)
    for k in range(M):
        idx = torch.randperm(N, generator=g)[:6]
        A[k, idx] = (torch.rand(6, generator=g) + 0.5) * (torch.randint(0, 2, (6,), generator=g) * 2 - 1).float()
    rows, models = [], []
    for d in DS:
        t0 = time.time()
        net = train_net(d, p, A, seed)
        Ftr = sample(g, N_TRAIN, p); Fte = sample(g, N_TEST, p)
        Htr = net.E(Ftr); Hte = net.E(Fte); Yte = net.down(Hte)
        task_r2 = float(1 - ((Yte - torch.relu(Fte @ A.T)) ** 2).sum() / ((torch.relu(Fte @ A.T) - torch.relu(Fte @ A.T).mean(0)) ** 2).sum())
        mu_h = Htr.mean(0); Hc_tr = Htr - mu_h; Hc = Hte - mu_h
        Sig = (Hc_tr.T @ Hc_tr / N_TRAIN).double()
        Sinv = torch.linalg.inv(Sig + 1e-8 * torch.eye(d, dtype=torch.float64)).float()
        mlp = train_mlp_reader(Htr, Ftr[:, :K_EVAL], seed)
        Rmlp = mlp(Hte)
        saes = {l1: train_sae(Htr, l1, seed) for l1 in SAE_L1}
        Ztr = {l1: saes[l1][0](Htr) for l1 in SAE_L1}; Zte = {l1: saes[l1][0](Hte) for l1 in SAE_L1}
        models.append(dict(seed=seed, d=d, task_r2=task_r2,
                           sae={str(l1): dict(recon_r2=saes[l1][2], l0=saes[l1][3]) for l1 in SAE_L1}))
        for i in range(K_EVAL):
            f_tr = Ftr[:, i]; f = Fte[:, i]; on = f > 0
            F0 = Fte.clone(); F0[:, i] = 0
            Hcf = net.E(F0); Ycf = net.down(Hcf)
            base = ((Yte - Ycf) ** 2).sum(1)
            noedit = float(base.mean())
            mu_i = float(f_tr.mean()); var_i = float(f_tr.var()); m2_i = float((f_tr ** 2).mean())
            c = (Hc_tr * (f_tr - mu_i)[:, None]).mean(0)            # cov(h, f_i)
            a = c / var_i                                           # estimated write (decoder) vector
            w_true = net.E.weight[:, i]
            v_l = Sinv @ c                                          # LMMSE read vector
            rho2 = float(c @ v_l) / var_i
            uhat = a / a.norm(); vhat = v_l / v_l.norm()
            mu_off = Htr[f_tr == 0].mean(0)
            gth, bth = fit_threshold_reader((Hc_tr @ v_l).numpy().astype(np.float64), f_tr.numpy().astype(np.float64))
            edits = {
                "mean_ablate": Hte - mu_i * a,
                "dom_projection": Hte - ((Hte - mu_off) @ uhat)[:, None] * uhat,
                "probe_projection": Hte - ((Hte - mu_off) @ vhat)[:, None] * vhat,
                "leace": Hte - (Hc @ v_l / rho2 + mu_i)[:, None] * a,
                "lmmse": Hte - (Hc @ v_l + mu_i)[:, None] * a,
                "threshold_reader": Hte - (gth * torch.relu(Hc @ v_l - bth))[:, None] * a,
                "mlp_reader": Hte - Rmlp[:, i:i + 1] * a,
            }
            extra = {}
            for l1 in SAE_L1:
                z_tr = Ztr[l1]; zc = z_tr - z_tr.mean(0)
                corr = (zc * (f_tr - mu_i)[:, None]).mean(0) / (zc.std(0) * f_tr.std() + 1e-12)
                k = int(torch.argmax(corr)); dk = saes[l1][1][:, k]; zk = Zte[l1][:, k]
                edits[f"sae_l1_{l1}"] = Hte - zk[:, None] * dk
                extra[f"sae_l1_{l1}"] = dict(latent_corr=float(corr[k]),
                                             dec_cos=float(torch.nn.functional.cosine_similarity(dk, w_true, dim=0)))
            # LMMSE edit folded into the weights of the next layer (rank-one weight edit)
            W1e = net.l1.weight - torch.outer(net.l1.weight @ a, v_l)
            b1e = net.l1.bias - (net.l1.weight @ a) * (mu_i - float(v_l @ mu_h))
            Yw = net.l2(torch.relu(Hte @ W1e.T + b1e))
            weight_edit_maxdiff = float((Yw - net.down(edits["lmmse"])).abs().max())
            outs = {name: net.down(He) for name, He in edits.items()}
            hspace = {name: float(((He - Hcf) ** 2).sum(1).mean() / ((Hte - Hcf) ** 2).sum(1).mean())
                      for name, He in edits.items()}
            if i < K_FT:
                for which in ("l1", "all"):
                    outs[f"finetune_{which}"] = finetune(net, p, i, which, seed)(Fte)
            for name, Y in outs.items():
                e = ((Y - Ycf) ** 2).sum(1)
                rows.append(dict(seed=seed, d=d, feature=i, p=float(p[i]), method=name, rho2=rho2,
                                 noedit=noedit, fer=float(e.mean()) / noedit,
                                 fer_on=float(e[on].sum()) / N_TEST / noedit,
                                 fer_off=float(e[~on].sum()) / N_TEST / noedit,
                                 fer_hspace=hspace.get(name),
                                 pred_lmmse=var_i * (1 - rho2) / m2_i,
                                 write_cos=float(torch.nn.functional.cosine_similarity(a, w_true, dim=0)),
                                 weight_edit_maxdiff=weight_edit_maxdiff, **extra.get(name, {})))
        print(f"seed {seed} d {d} task_r2 {task_r2:.3f} {time.time()-t0:.0f}s", flush=True)
    json.dump(dict(rows=rows, models=models,
                   config=dict(N=N, HID=HID, M=M, DS=DS, K_EVAL=K_EVAL, K_FT=K_FT, N_TRAIN=N_TRAIN,
                               N_TEST=N_TEST, SAE_L1=SAE_L1, SAE_SIZE=SAE_SIZE)),
              open(os.path.join(OUT, f"exp2_trained_seed{seed}.json"), "w"))


if __name__ == "__main__":
    run(int(sys.argv[1]))
