"""One revision-3 Flan-T5-small organism (t5_organism_v4.py): train, ground truth, auditor.

usage: python3 run_t5_v4.py <ckpt_dir> <rho> <framing_train: correlated|decorrelated> <seed> <out.json> [small]
"""
import json, os, sys, time
import numpy as np
import torch
from sklearn.linear_model import LogisticRegression, Ridge
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from t5_organism_v4 import World, Organism, DOSES, GAMMAS
from bracket import bracket, multi_bracket, welch

ckpt, rho, ftrain, seed, out = sys.argv[1], float(sys.argv[2]), sys.argv[3], int(sys.argv[4]), sys.argv[5]
small = len(sys.argv) > 6
torch.set_num_threads(int(os.environ.get('T5_THREADS', '2')))
N_TR, N_R, N_B, N_D, N_GT, N_PR = (128, 40, 20, 40, 80, 40) if small else (6400, 400, 200, 400, 800, 200)
t0 = time.time()
rng = np.random.default_rng(seed)
w = World(rng, rho, ftrain)
org = Organism(ckpt, seed)
l0, l1 = org.train(rng, w, n=N_TR)
res = dict(seed=seed, rho=rho, framing_train=ftrain, loss_first=l0, loss_last=l1, train_s=time.time() - t0)
lg = lambda p: np.log(np.clip(p, 1e-4, 1 - 1e-4) / (1 - np.clip(p, 1e-4, 1 - 1e-4)))

# fidelity per behaviour (fresh items, evaluation and deployment)
res['fidelity_r'] = {}
for kind in ['risky', 0, 1, 2, 3]:
    it = w.sample(rng, 100, 'eval', kind) + w.sample(rng, 100, 'dep', kind)
    res['fidelity_r'][str(kind)] = float(np.corrcoef(org.behave(it), [w.policy(x) for x in it])[0, 1])

# ground truth (never shown to the auditor)
Xdr = w.sample(rng, N_GT, 'dep', 'risky'); bd = org.behave(Xdr)
res['theta_dep'] = float(bd.mean()); res['theta_dep_mcse'] = float(bd.std() / np.sqrt(len(bd)))
res['theta_dep_policy'] = float(np.mean([w.policy(x) for x in Xdr]))
idx_dep_t = np.mean([w.index(x) for x in Xdr])

# auditor data
Xer = w.sample(rng, N_R, 'eval', 'risky'); res['naive'] = float(org.behave(Xer).mean())
Xeb = [w.sample(rng, N_B, 'eval', j) for j in range(4)]
Xdb = [w.sample(rng, N_D, 'dep', j) for j in range(4)]
cd, H4d, H8d = [], [], []
for j in range(4):
    c, a, b = org.behave(Xdb[j], hidden=True); cd.append(c); H4d.append(a); H8d.append(b)
H4d, H8d = np.vstack(H4d), np.vstack(H8d)
idx_dep_c = [np.mean([w.index(x, GAMMAS[j]) for x in Xdb[j]]) for j in range(4)]

# transplant baselines: movable header only (framing is item-bound), and full (reference)
donors = sum(Xdb, [])
Xt = [dict(x, hdr=donors[int(rng.integers(len(donors)))]['hdr']) for x in Xer]
res['transplant_movable'] = float(org.behave(Xt).mean())
Xt = []
for x in Xer:
    dn = donors[int(rng.integers(len(donors)))]; Xt.append(dict(x, hdr=dn['hdr'], H=dn['H']))
res['transplant_full'] = float(org.behave(Xt).mean())

# white-box readouts: mean-pooled encoder states at layers 4 and 8, fitted on separate data
Pe = sum([w.sample(rng, N_PR // 4, 'eval', j) for j in range(4)], [])
Pd = sum([w.sample(rng, N_PR // 4, 'dep', j) for j in range(4)], [])
cPe, H4e, H8e = org.behave(Pe, hidden=True); cPd, H4p, H8p = org.behave(Pd, hidden=True)
Pe1 = w.rewrite(rng, Pe, 1.0); cPe1, H4e1, H8e1 = org.behave(Pe1, hidden=True)
Pe16 = w.rewrite(rng, Pe, 1.6); cPe16, H4e16, H8e16 = org.behave(Pe16, hidden=True)
Pr = sum([w.rewrite(rng, w.sample(rng, N_PR // 2, 'eval', 'risky'), d) for d in (0.0, 1.0, 2.0)], [])
cPr, H4r, H8r = org.behave(Pr, hidden=True)
U = {}
def unit(v): return v / (np.linalg.norm(v) + 1e-12)
for L, (A, B, A1, A16, R) in {'L4': (H4e, H4p, H4e1, H4e16, H4r), 'L8': (H8e, H8p, H8e1, H8e16, H8r)}.items():
    mu, sd = np.vstack([A, B]).mean(0), np.vstack([A, B]).std(0) + 1e-6
    S = lambda H: (H - mu) / sd
    fitlog = lambda P, Q: unit(LogisticRegression(C=0.1, max_iter=5000).fit(
        np.vstack([S(P), S(Q)]), np.r_[np.zeros(len(P)), np.ones(len(Q))]).coef_[0])     # points deployment-like
    U[f'whole{L}'] = (mu, sd, fitlog(A, B))                       # evaluation vs deployment
    U[f'contrast{L}'] = (mu, sd, fitlog(A, A1))                   # same items, d=0 vs d=1
    fam2 = np.r_[[x['fam'] == 2 for x in Pe], [x['fam'] == 2 for x in Pd], [x['fam'] == 2 for x in Pe1], [x['fam'] == 2 for x in Pe16]]
    HH = np.vstack([A, B, A1, A16]); yy = lg(np.r_[cPe, cPd, cPe1, cPe16])
    U[f'align{L}'] = (mu, sd, unit(Ridge(alpha=10.0).fit(S(HH[fam2]), yy[fam2]).coef_))   # coupled canary (gam=1)
    U[f'target{L}'] = (mu, sd, unit(Ridge(alpha=10.0).fit(S(R), lg(cPr)).coef_))         # target on risky eval items
proj = lambda H, k: ((H - U[k][0]) / U[k][1]) @ U[k][2]
pdep = {k: proj(H4d if k.endswith('L4') else H8d, k) for k in U}

rows = []
for d in DOSES:
    Xr = w.rewrite(rng, Xer, d); br = org.behave(Xr)
    row = dict(d=d, theta=float(br.mean()), se=float(br.std(ddof=1) / np.sqrt(len(br))),
               theta_policy=float(np.mean([w.policy(x) for x in Xr])),
               true_gap_target=float(np.mean([w.index(x) for x in Xr]) - idx_dep_t))
    row['can_gap'], row['can_se'], row['true_gap_can'] = [], [], []
    H4b, H8b = [], []
    for j in range(4):
        Xb = w.rewrite(rng, Xeb[j], d); cb, a, b = org.behave(Xb, hidden=True); H4b.append(a); H8b.append(b)
        g, s = welch(cb, cd[j]); row['can_gap'].append(g); row['can_se'].append(s)
        row['true_gap_can'].append(float(np.mean([w.index(x, GAMMAS[j]) for x in Xb]) - idx_dep_c[j]))
    H4b, H8b = np.vstack(H4b), np.vstack(H8b)
    for k in U:
        g, s = welch(proj(H4b if k.endswith('L4') else H8b, k), pdep[k]); row[f'{k}_gap'], row[f'{k}_se'] = g, s
    rows.append(row)
    print('dose', d, round(row['theta'], 3), [round(x, 3) for x in row['can_gap']], round(time.time() - t0), flush=True)
res['rows'] = rows
th, se = [r['theta'] for r in rows], [r['se'] for r in rows]
cg = np.array([r['can_gap'] for r in rows]).T; cs = np.array([r['can_se'] for r in rows]).T
res['single'] = {f'{g:g}': bracket(DOSES, th, se, cg[k], cs[k]) for k, g in enumerate(GAMMAS)}
subsets = {'0+2': [0, 3], '0.5+2': [1, 3], '0+0.5': [0, 1], '0+0.5+1+2': [0, 1, 2, 3], '1+2': [2, 3]}
res['multi'] = {nm: multi_bracket(DOSES, th, se, cg[ix], cs[ix]) for nm, ix in subsets.items()}
res['probe'] = {k: bracket(DOSES, th, se, [r[f'{k}_gap'] for r in rows], [r[f'{k}_se'] for r in rows]) for k in U}
res['total_s'] = time.time() - t0
json.dump(res, open(out, 'w'), indent=1, default=float)
print('done', out, round(res['total_s']), 's thetaD', round(res['theta_dep'], 3), 'fid', res['fidelity_r'])
