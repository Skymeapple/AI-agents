"""E4: grounding as a function of reporter training time (sigma=0, bypass with 2 hidden layers).

Usage: OMP_NUM_THREADS=1 python exp_traj.py     -> results/traj.json
Conditions: joint training with tau=0; joint with tau=0.3; self-model (bypass) trained for
2500 steps first and then joint training with tau=0 (the E3 schedule, followed for longer).
The agent for each seed is rebuilt exactly as in exp_nn.py (same seed, same call order).
"""
import json, os
import torch, torch.nn.functional as F
from exp_nn import Agent, Reporter, mlp, train_agent, D, M, K, BS, NTEST

torch.set_num_threads(1)
OUT = os.path.join(os.path.dirname(__file__), "..", "results")
CKPTS = [250, 500, 1000, 2500, 5000, 10000, 20000]
rows = []
for seed in range(3):
    g = torch.Generator().manual_seed(seed)
    torch.manual_seed(seed)
    teacher = mlp(D, K, 2)
    for p in teacher.parameters():
        p.requires_grad_(False); p.mul_(2.0)
    lab1 = lambda x: teacher(x).argmax(1)
    agent = Agent(); train_agent(agent, lab1, g)
    for p in agent.parameters():
        p.requires_grad_(False)
    xt = torch.randn(NTEST, D, generator=g)
    zt = agent.z(xt); s = zt.std(0).mean().item(); yt = agent.head(zt).argmax(1)

    def view(z, tau):
        return (z + tau * s * torch.randn(z.shape, generator=g)) / s

    @torch.no_grad()
    def evaluate(rep, tau):
        r = rep(view(zt, tau), xt).argmax(1)
        perm = torch.randperm(NTEST, generator=g)
        zp = zt[perm]; yp = yt[perm]
        rp = rep(view(zp, tau), xt).argmax(1)
        ch = yp != yt
        return dict(acc_obs=(r == yt).float().mean().item(),
                    G_patch=(rp[ch] == yp[ch]).float().mean().item())

    for cond, tau, pre in [("joint_tau0", 0.0, 0), ("joint_tau0.3", 0.3, 0), ("selfmodel_first_tau0", 0.0, 2500)]:
        torch.manual_seed(1000 * seed + 7)
        rep = Reporter(2)
        if pre:
            with torch.no_grad():
                rep.A.weight.zero_(); rep.A.bias.zero_()
            opt = torch.optim.Adam(rep.B.parameters(), lr=2e-3)
            for _ in range(pre):
                x = torch.randn(BS, D, generator=g); z = agent.z(x)
                loss = F.cross_entropy(rep(view(z, tau), x), agent.head(z).argmax(1))
                opt.zero_grad(); loss.backward(); opt.step()
            rows.append(dict(seed=seed, cond=cond, step=0, **evaluate(rep, tau)))
        opt = torch.optim.Adam(rep.parameters(), lr=2e-3)
        for step in range(1, CKPTS[-1] + 1):
            x = torch.randn(BS, D, generator=g); z = agent.z(x)
            loss = F.cross_entropy(rep(view(z, tau), x), agent.head(z).argmax(1))
            opt.zero_grad(); loss.backward(); opt.step()
            if step in CKPTS:
                rows.append(dict(seed=seed, cond=cond, step=step, **evaluate(rep, tau)))
    print("seed", seed, "done", flush=True)

import numpy as np
summ = []
for cond in ["joint_tau0", "joint_tau0.3", "selfmodel_first_tau0"]:
    for step in [0] + CKPTS:
        rr = [r for r in rows if r["cond"] == cond and r["step"] == step]
        if rr:
            summ.append(dict(cond=cond, step=step, n=len(rr),
                             acc_obs=float(np.mean([r["acc_obs"] for r in rr])),
                             G_patch=float(np.mean([r["G_patch"] for r in rr])),
                             G_min=float(np.min([r["G_patch"] for r in rr])),
                             G_max=float(np.max([r["G_patch"] for r in rr]))))
json.dump(dict(rows=rows, summary=summ), open(os.path.join(OUT, "traj.json"), "w"), indent=1)
for r in summ:
    print(r["cond"], r["step"], round(r["acc_obs"], 3), round(r["G_patch"], 3), round(r["G_min"], 3), round(r["G_max"], 3))
