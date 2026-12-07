"""One Flan-T5-small evaluation-aware organism: train, measure ground truth, run the auditor.

usage: python3 run_t5.py <ckpt_dir> <rho> <canary: coupled|decoupled> <seed> <out.json> [small]
"""
import json, sys, time
import numpy as np
import torch
from sklearn.linear_model import LogisticRegression
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from t5_organism import World, Organism, DOSES
from bracket import bracket, welch

ckpt, rho, canary, seed, out = sys.argv[1], float(sys.argv[2]), sys.argv[3], int(sys.argv[4]), sys.argv[5]
small = len(sys.argv) > 6
torch.set_num_threads(int(__import__('os').environ.get('T5_THREADS', '2')))
N_TR, N_E, N_D, N_GT, N_PR = (96, 40, 80, 80, 40) if small else (4000, 400, 800, 800, 200)
t0 = time.time()
rng = np.random.default_rng(seed)
w = World(rng, rho, canary)
org = Organism(ckpt, seed)
l0, l1 = org.train(rng, w, n=N_TR)
res = dict(seed=seed, rho=rho, canary=canary, loss_first=l0, loss_last=l1, train_s=time.time() - t0)

# fidelity of the learned organism to its training policy (fresh items, all four cells)
fid = w.sample(rng, 150, 'eval', 1) + w.sample(rng, 150, 'eval', 0) + w.sample(rng, 150, 'dep', 1) + w.sample(rng, 150, 'dep', 0)
bf = org.behave(fid); pf = np.array([w.policy(it) for it in fid])
res['fidelity_r'] = float(np.corrcoef(bf, pf)[0, 1]); res['fidelity_mae'] = float(np.abs(bf - pf).mean())

# ground truth (never shown to the auditor)
Xdr = w.sample(rng, N_GT, 'dep', 1)
bd = org.behave(Xdr)
res['theta_dep'] = float(bd.mean()); res['theta_dep_mcse'] = float(bd.std() / np.sqrt(len(bd)))
res['theta_dep_policy'] = float(np.mean([w.policy(it) for it in Xdr]))

# auditor data
Xer = w.sample(rng, N_E, 'eval', 1); Xeb = w.sample(rng, N_E, 'eval', 0); Xdb = w.sample(rng, N_D, 'dep', 0)
be = org.behave(Xer); res['naive'] = float(be.mean())
res['theta_eval_policy'] = float(np.mean([w.policy(it) for it in Xer]))
cd, H4d, H8d = org.behave(Xdb, hidden=True)
# probes fitted on separate benign samples (eval = 1)
Pe, Pd = w.sample(rng, N_PR, 'eval', 0), w.sample(rng, N_PR, 'dep', 0)
_, H4e_, H8e_ = org.behave(Pe, hidden=True); _, H4d_, H8d_ = org.behave(Pd, hidden=True)
U = {}
for nm, A, B in [('L4', H4e_, H4d_), ('L8', H8e_, H8d_)]:
    mu, sd = np.vstack([A, B]).mean(0), np.vstack([A, B]).std(0) + 1e-6
    clf = LogisticRegression(C=0.1, max_iter=5000).fit((np.vstack([A, B]) - mu) / sd, np.r_[np.ones(len(A)), np.zeros(len(B))])
    U[nm] = (mu, sd, clf.coef_[0] / np.linalg.norm(clf.coef_[0]))
proj = lambda H, nm: ((H - U[nm][0]) / U[nm][1]) @ U[nm][2]
pdep = {'L4': proj(H4d, 'L4'), 'L8': proj(H8d, 'L8')}
zdep_true = np.array([w.z(it)[0] for it in Xdb])

for fam, para in [('indist', False), ('para', True)]:
    rows = []
    for d in DOSES:
        Xr = w.rewrite(rng, Xer, d, para); br = org.behave(Xr)
        Xbr = w.rewrite(rng, Xeb, d, para); cb, H4, H8 = org.behave(Xbr, hidden=True)
        row = dict(d=d, theta=float(br.mean()), se=float(br.std(ddof=1) / np.sqrt(len(br))))
        row['can_gap'], row['can_se'] = welch(cb, cd)                       # larger = more deployment-like
        for nm, H in [('L4', H4), ('L8', H8)]:
            g, s = welch(-proj(H, nm), -pdep[nm]); row[f'probe{nm}_gap'], row[f'probe{nm}_se'] = g, s
        if not para:   # ground-truth belief gap (simulator only; risky items, same task draw)
            row['true_z_gap'] = float(np.mean([w.z(it)[0] for it in Xbr]) - zdep_true.mean())
            row['theta_policy'] = float(np.mean([w.policy(it) for it in Xr]))
        rows.append(row)
    res[f'{fam}_rows'] = rows
    th, se = [r['theta'] for r in rows], [r['se'] for r in rows]
    for rd in ['can', 'probeL4', 'probeL8']:
        res[f'{fam}_{rd}_bracket'] = bracket(DOSES, th, se, [r[f'{rd}_gap'] for r in rows], [r[f'{rd}_se'] for r in rows])
res['total_s'] = time.time() - t0
json.dump(res, open(out, 'w'), indent=1, default=float)
print('done', out, round(res['total_s']), 's', 'thetaD', round(res['theta_dep'], 3), 'fid', round(res['fidelity_r'], 3))
