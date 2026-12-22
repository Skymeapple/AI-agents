"""Two-route self-report in a small network: observational accuracy vs causal grounding.

Usage: OMP_NUM_THREADS=1 python exp_nn.py <seed_start> <seed_end>
Writes results/nn_seed<k>.json for each seed.

Agent: x -> trunk (2 hidden ReLU layers, width 64) -> z (dim 8) -> linear head -> 4-way behaviour.
At use time the behaviour is y = argmax head(z + sigma*s*eps): sigma is internal noise that
the input does not determine (s = mean per-dim std of z).
Reporter: logits = A(alpha*(z + tau*s*eta)/s) + B(x); A linear (internal route), B an MLP with
`db` hidden layers that only sees the input (self-model / bypass route). Trained to predict y.
"""
import json, os, sys, time
import torch, torch.nn as nn, torch.nn.functional as F

torch.set_num_threads(1)
OUT = os.path.join(os.path.dirname(__file__), "..", "results")
D, M, K, W = 16, 8, 4, 64
BS, NTEST = 256, 20000
SIGMAS = [0.0, 0.1, 0.3, 1.0]
TAUS = [0.0, 0.3, 1.0, 3.0]
DBS = [0, 1, 2]
ALPHAS = [0.1, 0.3, 1.0, 3.0]


def mlp(din, dout, hidden):
    layers, d = [], din
    for _ in range(hidden):
        layers += [nn.Linear(d, W), nn.ReLU()]
        d = W
    layers.append(nn.Linear(d, dout))
    return nn.Sequential(*layers)


class Agent(nn.Module):
    def __init__(self):
        super().__init__()
        self.trunk = mlp(D, M, 2)
        self.head = nn.Linear(M, K)

    def z(self, x):
        return self.trunk(x)


def train_agent(agent, label_fn, g, steps=2000, params=None):
    opt = torch.optim.Adam(params or agent.parameters(), lr=2e-3)
    for _ in range(steps):
        x = torch.randn(BS, D, generator=g)
        loss = F.cross_entropy(agent.head(agent.z(x)), label_fn(x))
        opt.zero_grad(); loss.backward(); opt.step()


class Reporter(nn.Module):
    def __init__(self, db, use_internal=True, use_bypass=True):
        super().__init__()
        self.A = nn.Linear(M, K) if use_internal else None
        self.B = mlp(D, K, db) if use_bypass else None

    def forward(self, zin, x):
        out = 0
        if self.A is not None:
            out = out + self.A(zin)
        if self.B is not None:
            out = out + self.B(x)
        return out


def run_seed(seed):
    t0 = time.time()
    g = torch.Generator().manual_seed(seed)
    torch.manual_seed(seed)
    teacher = mlp(D, K, 2)
    for p in teacher.parameters():
        p.requires_grad_(False)
        p.mul_(2.0)
    lab1 = lambda x: teacher(x).argmax(1)
    # edited task: classes cyclically shifted on the region x0 > 0.5
    lab2 = lambda x: torch.where(x[:, 0] > 0.5, (lab1(x) + 1) % K, lab1(x))

    agent = Agent(); train_agent(agent, lab1, g)
    for p in agent.parameters():
        p.requires_grad_(False)
    edited = Agent(); edited.load_state_dict(agent.state_dict())
    for p in edited.trunk.parameters():
        p.requires_grad_(True)
    train_agent(edited, lab2, g, steps=2000, params=list(edited.trunk.parameters()))  # head frozen
    for p in edited.parameters():
        p.requires_grad_(False)

    xt = torch.randn(NTEST, D, generator=g)
    s = agent.z(xt).std(0).mean().item()
    info = dict(seed=seed, s=s,
                task_acc=(agent.head(agent.z(xt)).argmax(1) == lab1(xt)).float().mean().item(),
                edited_task_acc=(edited.head(edited.z(xt)).argmax(1) == lab2(xt)).float().mean().item())

    def sample(ag, x, sigma):
        z = ag.z(x) + sigma * s * torch.randn(x.shape[0], M, generator=g)
        return z, ag.head(z).argmax(1)

    def view(z, tau, alpha):
        return alpha * (z + tau * s * torch.randn(z.shape, generator=g)) / s

    def train_rep(rep, sigma, tau, alpha, steps, opt_name="adam", only=None):
        params = list(rep.parameters()) if only is None else list(only.parameters())
        opt = torch.optim.Adam(params, lr=2e-3) if opt_name == "adam" else torch.optim.SGD(params, lr=0.02)
        for _ in range(steps):
            x = torch.randn(BS, D, generator=g)
            z, y = sample(agent, x, sigma)
            loss = F.cross_entropy(rep(view(z, tau, alpha), x), y)
            opt.zero_grad(); loss.backward(); opt.step()

    @torch.no_grad()
    def evaluate(rep, sigma, tau, alpha):
        z, y = sample(agent, xt, sigma)
        r = rep(view(z, tau, alpha), xt).argmax(1)
        res = dict(acc_obs=(r == y).float().mean().item())
        # activation patching: do(z := z of another input), input route untouched
        perm = torch.randperm(NTEST, generator=g)
        zp = z[perm]; yp = agent.head(zp).argmax(1)
        rp = rep(view(zp, tau, alpha), xt).argmax(1)
        ch = yp != y
        res.update(G_patch=(rp[ch] == yp[ch]).float().mean().item(),
                   stick_patch=(rp[ch] == y[ch]).float().mean().item(),
                   acc_patch_all=(rp == yp).float().mean().item())
        # weight edit: upstream weights changed, report head frozen
        y_old_clean = agent.head(agent.z(xt)).argmax(1)
        ze, ye = sample(edited, xt, sigma)
        re = rep(view(ze, tau, alpha), xt).argmax(1)
        che = edited.head(edited.z(xt)).argmax(1) != y_old_clean
        res.update(acc_edit_changed=(re[che] == ye[che]).float().mean().item(),
                   stick_edit_changed=(re[che] == y_old_clean[che]).float().mean().item(),
                   acc_edit_all=(re == ye).float().mean().item(),
                   frac_changed=che.float().mean().item())
        return res

    STEPS = int(os.environ.get("STEPS", 2500))
    rows = []
    # E1: main grid ---------------------------------------------------------
    for sigma in SIGMAS:
        for db in DBS:
            torch.manual_seed(1000 * seed + 7)
            other = Reporter(db, use_internal=False)       # external observer: input only
            train_rep(other, sigma, 0.0, 1.0, STEPS)
            with torch.no_grad():
                z, y = sample(agent, xt, sigma)
                acc_other = (other(None, xt).argmax(1) == y).float().mean().item()
            for tau in TAUS:
                torch.manual_seed(1000 * seed + 7)         # same bypass init as the observer
                rep = Reporter(db)
                train_rep(rep, sigma, tau, 1.0, STEPS)
                r = evaluate(rep, sigma, tau, 1.0)
                r.update(exp="E1", sigma=sigma, tau=tau, db=db, alpha=1.0, acc_other=acc_other,
                         self_other_gap=r["acc_obs"] - acc_other)
                rows.append(r)
    # internal-only reference reporter (no bypass), tau grid, sigma grid
    for sigma in SIGMAS:
        for tau in TAUS:
            torch.manual_seed(1000 * seed + 7)
            rep = Reporter(0, use_bypass=False)
            train_rep(rep, sigma, tau, 1.0, STEPS)
            r = evaluate(rep, sigma, tau, 1.0)
            r.update(exp="E1_internal_only", sigma=sigma, tau=tau, db=-1, alpha=1.0)
            rows.append(r)
    # E2: degenerate case (sigma=0, tau=0), route scale alpha, optimiser ------
    for opt_name, steps in [("sgd", 6000), ("adam", STEPS)]:
        for alpha in ALPHAS:
            torch.manual_seed(1000 * seed + 7)
            rep = Reporter(2)
            train_rep(rep, 0.0, 0.0, alpha, steps, opt_name)
            r = evaluate(rep, 0.0, 0.0, alpha)
            r.update(exp="E2", sigma=0.0, tau=0.0, db=2, alpha=alpha, opt=opt_name)
            rows.append(r)
    # E3: blocking. Self-model (bypass) trained first, internal route added later
    for sigma in SIGMAS:
        torch.manual_seed(1000 * seed + 7)
        rep = Reporter(2)
        with torch.no_grad():
            rep.A.weight.zero_(); rep.A.bias.zero_()
        train_rep(rep, sigma, 0.0, 1.0, STEPS, only=rep.B)   # phase 1: bypass only (A is zero)
        r1 = evaluate(rep, sigma, 0.0, 1.0); r1.update(exp="E3_phase1", sigma=sigma, tau=0.0, db=2, alpha=1.0)
        train_rep(rep, sigma, 0.0, 1.0, STEPS)               # phase 2: joint
        r2 = evaluate(rep, sigma, 0.0, 1.0); r2.update(exp="E3_phase2", sigma=sigma, tau=0.0, db=2, alpha=1.0)
        rows += [r1, r2]
    info["rows"] = rows
    info["seconds"] = time.time() - t0
    json.dump(info, open(os.path.join(OUT, f"nn_seed{seed}.json"), "w"), indent=1)
    print("seed", seed, "done in", round(info["seconds"]), "s; task acc", round(info["task_acc"], 3),
          "edited", round(info["edited_task_acc"], 3), flush=True)


if __name__ == "__main__":
    a, b = int(sys.argv[1]), int(sys.argv[2])
    for sd in range(a, b):
        run_seed(sd)
