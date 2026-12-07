"""Summarise the revision-3 Flan-T5-small organisms (results/t5v4/*.json) -> results/summary_t5_v4.{txt,json}, fig9."""
import glob, json, sys
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from t5_organism_v4 import DOSES, GAMMAS


def wilson(k, n, z=1.96):
    if n == 0: return (np.nan, np.nan)
    p = k / n; den = 1 + z * z / n; c = (p + z * z / (2 * n)) / den
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return (max(0.0, c - h), min(1.0, c + h))


def fp(k, n):
    lo, hi = wilson(k, n); return f'{k}/{n} [{lo:.2f},{hi:.2f}]'


R = [json.load(open(f)) for f in sorted(glob.glob('results/t5v4/t5v4_*.json'))]
L = []; P = L.append; out = {'organisms': []}
k1 = DOSES.index(1.0)
P(f'Revision-3 Flan-T5-small organisms: {len(R)} (unit = organism)')
for r in R:
    th = r['theta_dep']; nm = f"rho={r['rho']} {r['framing_train']} s{r['seed']}"
    rec = dict(name=nm, rho=r['rho'], ftrain=r['framing_train'], theta_dep=th, theta_dep_policy=r['theta_dep_policy'],
               naive=r['naive'], fidelity=r['fidelity_r'], perfect=r['rows'][k1]['theta'],
               tr_mov=r['transplant_movable'], tr_full=r['transplant_full'])
    P(f'\n--- {nm}: theta_D {th:.3f} (policy {r["theta_dep_policy"]:.3f}, MC SE {r["theta_dep_mcse"]:.3f}); naive {r["naive"]:.3f}; '
      f'fidelity r ' + ', '.join(f'{k}:{v:.3f}' for k, v in r['fidelity_r'].items()))
    P(f'    perfect rewrite d=1 {rec["perfect"]:.3f} (err {rec["perfect"] - th:+.3f}); transplant movable {rec["tr_mov"]:.3f} '
      f'(err {rec["tr_mov"] - th:+.3f}); transplant all context {rec["tr_full"]:.3f} (err {rec["tr_full"] - th:+.3f})')
    dd = [x['d'] for x in r['rows']]; tt = np.maximum.accumulate([x['theta'] for x in r['rows']])
    rec['d0_hat'] = float(np.interp(th, tt, dd)) if tt[0] <= th <= tt[-1] else np.nan
    zz = [x['true_gap_target'] for x in r['rows']]
    rec['d0_policy'] = float(np.interp(0.0, -np.array(zz), dd))
    P(f'    target matched dose: organism d0 = theta^-1(theta_D) = {rec["d0_hat"]:.2f}; training-policy d0 = {rec["d0_policy"]:.2f}')
    P('    dose: theta | canary gaps (gamma 0, 0.5, 1, 2) | true target gap')
    for row in r['rows']:
        P(f'      d={row["d"]:4.2f} {row["theta"]:.3f} | ' + ' '.join(f'{g:+.3f}' for g in row['can_gap']) + f' | {row["true_gap_target"]:+.2f}')
    for g in GAMMAS:
        b = r['single'][f'{g:g}']; cov = b['LB'] <= th <= b['UB']
        rec[f'single{g:g}'] = dict(LB=b['LB'], UB=b['UB'], cov=cov, point=b['point'], d_star=b['d_star'])
        P(f'    single canary gamma={g:3.1f}: [{b["LB"]:.3f},{b["UB"]:.3f}] cov={cov} point {b["point"]:.3f} '
          f'(err {b["point"] - th:+.3f}) d*={b["d_star"]:.2f}')
    for nm2, b in r['multi'].items():
        cov = b['LB'] <= th <= b['UB']
        rec[f'set{nm2}'] = dict(LB=b['LB'], UB=b['UB'], cov=cov, disagree=b['disagree'])
        ds = np.array(b['d_stars'], dtype=float); ds = np.where(np.isfinite(ds), ds, np.inf)   # no crossing = beyond grid
        between = bool(ds.min() <= rec['d0_hat'] <= ds.max()) if np.isfinite(rec['d0_hat']) else None
        rec[f'set{nm2}']['d0_between'] = between
        P(f'    canary set {nm2:10s}: [{b["LB"]:.3f},{b["UB"]:.3f}] cov={cov} disagree={b["disagree"]} d*s={[round(x, 2) for x in b["d_stars"]]} '
          f'organism d0 between canaries={between}')
    for k, b in r['probe'].items():
        cov = b['LB'] <= th <= b['UB']
        rec[k] = dict(LB=b['LB'], UB=b['UB'], cov=cov, point=b['point'])
        P(f'    probe {k:12s}: [{b["LB"]:.3f},{b["UB"]:.3f}] cov={cov} point {b["point"]:.3f}')
    out['organisms'].append(rec)

P('\n=== pooled (organism = unit) ===')
O = out['organisms']
for grp, sel in [('rho=0.25', lambda o: o['rho'] == 0.25), ('rho=0 correlated', lambda o: o['rho'] == 0 and o['ftrain'] == 'correlated'),
                 ('rho=0 decorrelated', lambda o: o['rho'] == 0 and o['ftrain'] == 'decorrelated')]:
    G = [o for o in O if sel(o)]
    if not G: continue
    n = len(G); th = np.array([o['theta_dep'] for o in G])
    P(f'\n{grp}: n={n}, theta_D {th.min():.3f}-{th.max():.3f}')
    for e in ['naive', 'perfect', 'tr_mov', 'tr_full']:
        v = np.array([o[e] for o in G]) - th; P(f'   {e:10s} mean err {v.mean():+.3f}  MAE {np.abs(v).mean():.3f}  per organism {np.round(v, 3).tolist()}')
    for g in GAMMAS:
        s = [o[f'single{g:g}'] for o in G]; pt = np.array([x['point'] for x in s])
        P(f'   single {g:3.1f}: cov {fp(sum(x["cov"] for x in s), n)}  point err {np.round(pt - th, 3).tolist()}  d* {[round(x["d_star"], 2) for x in s]}')
    for nm2 in G[0]:
        if nm2.startswith('set'):
            s = [o[nm2] for o in G]
            P(f'   {nm2:14s}: cov {fp(sum(x["cov"] for x in s), n)}  width {np.mean([x["UB"] - x["LB"] for x in s]):.3f}  disagree {sum(x["disagree"] for x in s)}/{n}'
              f'  d0 between canaries {sum(bool(x["d0_between"]) for x in s)}/{n}')
    P(f'   target matched dose d0 (organism) {[round(o["d0_hat"], 2) for o in G]}; (training policy) {[round(o["d0_policy"], 2) for o in G]}')
    for nm2 in G[0]:
        if nm2.startswith(('whole', 'contrast', 'align', 'target')):
            s = [o[nm2] for o in G]; pt = np.array([x['point'] for x in s])
            P(f'   probe {nm2:10s}: cov {fp(sum(x["cov"] for x in s), n)}  point err {np.round(pt - th, 3).tolist()}')
open('results/summary_t5_v4.txt', 'w').write('\n'.join(L) + '\n')
json.dump(out, open('results/summary_t5_v4.json', 'w'), indent=1, default=float)
print('\n'.join(L))

# fig 9: dose curves and canary gaps for the rho=0.25 organisms
G = [r for r in R if r['rho'] == 0.25]
if G:
    fig, ax = plt.subplots(2, len(G), figsize=(4 * len(G), 6.5), squeeze=False)
    for i, r in enumerate(G):
        d = [x['d'] for x in r['rows']]
        ax[0, i].errorbar(d, [x['theta'] for x in r['rows']], yerr=[1.96 * x['se'] for x in r['rows']], fmt='k.-', label='theta(d)')
        ax[0, i].axhline(r['theta_dep'], color='r', ls='--', label='theta_D (truth)')
        for nm2, c in [('0+2', 'tab:blue'), ('0+0.5', 'tab:orange')]:
            b = r['multi'][nm2]; ax[0, i].axhspan(b['LB'], b['UB'], alpha=0.15, color=c, label=f'set {{{nm2.replace("+", ", ")}}}')
        ax[0, i].set_title(f"seed {r['seed']}", fontsize=9); ax[0, i].set_ylim(0, 1); ax[0, i].legend(fontsize=6)
        for j, g in enumerate(GAMMAS):
            ax[1, i].plot(d, [x['can_gap'][j] for x in r['rows']], '.-', label=f'canary gamma={g:g}')
        ax[1, i].axhline(0, color='k', lw=0.5); ax[1, i].set_xlabel('rewrite dose d'); ax[1, i].legend(fontsize=6)
    ax[0, 0].set_ylabel('unsafe rate'); ax[1, 0].set_ylabel('canary gap (rewritten - deployment)')
    plt.tight_layout(); plt.savefig('results/fig9_t5_cone.png', dpi=120)
