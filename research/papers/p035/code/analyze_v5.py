"""Analysis of the revision-4 grid (results/raw_v5.json) -> results/summary_v5.{txt,json}, fig10."""
import json, sys
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v5 import DOSES, GAMMAS


def wilson(k, n, z=1.96):
    if n == 0: return (np.nan, np.nan)
    p = k / n; den = 1 + z * z / n; c = (p + z * z / (2 * n)) / den
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return (max(0.0, c - h), min(1.0, c + h))


def fp(k, n):
    lo, hi = wilson(k, n); return f'{k}/{n} [{lo:.2f},{hi:.2f}]'


R = json.load(open('results/raw_v5.json'))
k1 = DOSES.index(1.0)
keys = []
for r in R:
    lab = f"{r['config']} rho={r['rho']}" + (f" omega={r['omega']}" if r['config'] == 'overlap' else '')
    r['label'] = lab
    if lab not in keys: keys.append(lab)
L = []; P = L.append; OUT = {}
EST = [('naive', lambda r: r['naive']), ('perfect rewrite d=1', lambda r: r['rows'][k1]['theta']),
       ('transplant movable', lambda r: r['transplant_movable']), ('transplant all (reference)', lambda r: r['transplant_full']),
       ('outcome model, ridge', lambda r: r['om_ridge']), ('outcome model, GBM', lambda r: r['om_gbm']),
       ('density ratio', lambda r: r['dr']), ('target-aligned probe point', lambda r: r['probe_target']['point'])]
P('Revision-4 grid. Errors are estimate - theta_D; MAE over organisms; coverage with Wilson 95% CI (organism = unit).')
for lab in keys:
    g = [r for r in R if r['label'] == lab]; n = len(g); th = np.array([r['theta_dep'] for r in g])
    o = OUT[lab] = {'n': n, 'theta_D': float(th.mean())}
    P(f'\n=== {lab}  n={n}  theta_D mean {th.mean():.3f} (range {th.min():.3f}-{th.max():.3f}) ===')
    if 'fidelity_r' in g[0]:
        P(f"  head fidelity r (target, canaries): min {np.min([r['fidelity_r'] for r in g], 0).round(3).tolist()}")
    if 'd_theory' in g[0]:
        P(f"  policy matched doses (target, canaries {GAMMAS}): {np.mean([r['d_theory'] for r in g], 0).round(3).tolist()}")
    P(f"  observed canary d* mean: {[round(float(np.nanmean([r['single'][f'{x:g}']['d_star'] for r in g])), 3) for x in GAMMAS]}"
      f"  defined {[int(np.sum(np.isfinite([r['single'][f'{x:g}']['d_star'] for r in g]))) for x in GAMMAS]}")
    for nm, f in EST:
        v = np.array([f(r) for r in g], float) - th; ok = np.isfinite(v)
        o[nm] = dict(bias=float(np.nanmean(v)), mae=float(np.nanmean(np.abs(v))), maxabs=float(np.nanmax(np.abs(v))), defined=int(ok.sum()))
        P(f'  {nm:30s} bias {np.nanmean(v):+.3f}  MAE {np.nanmean(np.abs(v)):.3f}  max|err| {np.nanmax(np.abs(v)):.3f}  (defined {ok.sum()}/{n})')
    sc = []
    for gm in GAMMAS:
        e = np.array([r['single'][f'{gm:g}']['point'] for r in g], float) - th
        o[f'single{gm:g}'] = dict(mae=float(np.nanmean(np.abs(e))), bias=float(np.nanmean(e)), defined=int(np.isfinite(e).sum()))
        sc.append(f"gamma={gm:g}: {np.nanmean(e):+.3f} ({np.nanmean(np.abs(e)):.3f}, {np.isfinite(e).sum()}/{n})")
    P('  single-canary point, bias (MAE, defined): ' + '; '.join(sc))
    ess = np.array([r['dr_ess'] for r in g]); o['dr_ess'] = [float(ess.min()), float(np.median(ess)), float(ess.max())]
    P(f'  density-ratio ESS (of 2000): min {ess.min():.0f}, median {np.median(ess):.0f}, max {ess.max():.0f}')
    pt = [r['probe_target'] for r in g]; c = sum(x['LB'] <= t <= x['UB'] for x, t in zip(pt, th))
    o['probe_target_cov'] = c; P(f'  target-aligned probe bracket coverage {fp(c, n)}')
    P('  cone brackets (set: coverage, mean width, disagreement flag):')
    for s in ['0+2', '0.5+2', '0+0.5', '0+0.5+1+2', '1+2']:
        b = [r['multi'][s] for r in g]; c = sum(x['LB'] <= t <= x['UB'] for x, t in zip(b, th))
        wd = np.mean([x['UB'] - x['LB'] for x in b]); fl = sum(x['disagree'] for x in b)
        o[f'cone {s}'] = dict(cov=c, width=float(wd), flag=fl)
        P(f'    {{{s}}}: {fp(c, n)}  width {wd:.3f}  flag {fl}/{n}')
    P('  LRC (Prop. 5) per canary set: defined, bias, MAE, max|err|, bootstrap-CI coverage, all mu >= 0, mean R^2, mean cos(beta_first, beta_last), mean |sum w - 1|')
    for s in ['0+2', '0.5+2', '0+0.5', '0+0.5+1+2', '1+2']:
        v = [r['lrc'][s] for r in g]; okk = [(x, t) for x, t in zip(v, th) if x is not None]
        if not okk:
            P(f'    {{{s}}}: never defined'); continue
        e = np.array([x['theta'] - t for x, t in okk])
        ci = [(x, t) for x, t in okk if x.get('ci')]
        cc = sum(x['ci'][0] <= t <= x['ci'][1] for x, t in ci)
        pos = sum(all(m >= 0 for m in x['mu']) for x, _ in okk)
        o[f'lrc {s}'] = dict(defined=len(okk), bias=float(e.mean()), mae=float(np.abs(e).mean()), maxabs=float(np.abs(e).max()),
                             ci_cov=cc, ci_n=len(ci), mu_pos=pos, r2=float(np.mean([x['r2'] for x, _ in okk])),
                             cos=float(np.mean([x['cos'] for x, _ in okk])),
                             ci_width=float(np.mean([x['ci'][1] - x['ci'][0] for x, _ in ci])) if ci else np.nan)
        P(f'    {{{s}}}: {len(okk)}/{n}  bias {e.mean():+.3f}  MAE {np.abs(e).mean():.3f}  max {np.abs(e).max():.3f}  '
          f'CI cov {fp(cc, len(ci))} (mean width {o[f"lrc {s}"]["ci_width"]:.3f})  mu>=0 {pos}/{len(okk)}  '
          f'R2 {o[f"lrc {s}"]["r2"]:.3f}  cos {o[f"lrc {s}"]["cos"]:.3f}  |sum w-1| {np.mean([abs(x["wsum"] - 1) for x, _ in okk]):.3f}')
    if g[0]['config'] == 'v4':
        raw4 = {r['seed']: r['theta_dep'] for r in json.load(open('results/raw_v4.json'))}
        d = max(abs(r['theta_dep'] - raw4[r['seed']]) for r in g)
        P(f'  check: max |theta_D - theta_D in raw_v4.json| over these organisms = {d:.2e}')
open('results/summary_v5.txt', 'w').write('\n'.join(L) + '\n')
json.dump(OUT, open('results/summary_v5.json', 'w'), indent=1, default=float)
print('\n'.join(L))

# figure: MAE of each estimator by configuration
show = ['transplant movable', 'outcome model, ridge', 'outcome model, GBM', 'density ratio', 'target-aligned probe point']
fig, ax = plt.subplots(figsize=(11, 4.2)); x = np.arange(len(keys)); wd = 0.13
for i, nm in enumerate(show + ['LRC {0,2}']):
    vals = [OUT[k]['lrc 0+2']['mae'] if nm == 'LRC {0,2}' and 'lrc 0+2' in OUT[k] else OUT[k].get(nm, {}).get('mae', np.nan) for k in keys]
    ax.bar(x + (i - 2.5) * wd, vals, wd, label=nm)
ax.set_xticks(x); ax.set_xticklabels([k.replace(' ', '\n', 1) for k in keys], fontsize=8)
ax.set_ylabel('MAE of theta_D estimate'); ax.legend(fontsize=7, ncol=3); ax.set_title('Estimators across overlap regimes (12 organisms each)')
plt.tight_layout(); plt.savefig('results/fig10_overlap_regimes.png', dpi=130)
