"""Analysis of the revision-3 MLP grid (results/raw_v4.json) -> results/summary_v4.{txt,json}, fig8."""
import json, sys
import numpy as np
from collections import defaultdict
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v4 import DOSES, GAMMAS


def wilson(k, n, z=1.96):
    if n == 0: return (np.nan, np.nan)
    p = k / n; den = 1 + z * z / n; c = (p + z * z / (2 * n)) / den
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return (max(0.0, c - h), min(1.0, c + h))


def fmt_p(k, n):
    lo, hi = wilson(k, n); return f'{k}/{n} [{lo:.2f},{hi:.2f}]'

R = json.load(open('results/raw_v4.json'))
G = defaultdict(list)
for r in R: G[(r['regime'], r['rho'])].append(r)
L = []; P = L.append; out = {}
SUB = {'0+2': (0, 2), '0.5+2': (0.5, 2), '0+0.5': (0, 0.5), '0+0.5+1+2': (0, 2), '1+2': (1, 2)}
PROBES = ['probe_whole', 'probe_contrast', 'probe_align0', 'probe_align1', 'probe_align2', 'probe_target']
k1 = DOSES.index(1.0)


def pred_d(rho, g): return 1 + g * rho / (1 - rho)


def theta_at(r, d):
    return float(np.interp(d, DOSES, [x['theta'] for x in r['rows']]))


P('Revision-3 MLP grid: item-bound evidence, four canaries (gamma = weight on item-bound evidence; target gamma = 1)')
P('coverage: LB <= theta_D <= UB, Wilson 95% CI. Organisms are the unit (one bracket per organism and readout).')
pooled = defaultdict(lambda: [0, 0]); pooled_w = defaultdict(list)
for key in sorted(G):
    g = G[key]; n = len(g); th = np.array([r['theta_dep'] for r in g]); rho = key[1]
    cov = lambda b: int(sum(x['LB'] <= t <= x['UB'] for x, t in zip(b, th)))
    o = out[f'{key[0]} rho={rho}'] = {}
    P(f'\n=== {key[0]} rho={rho}  n={n}  theta_D mean {th.mean():.3f} (range {th.min():.3f}-{th.max():.3f}) ===')
    fid = np.array([r['fidelity_r'] for r in g]); P(f'head fidelity r (target, canaries {GAMMAS}): min {fid.min(0).round(3).tolist()}')
    for e, f in [('naive', lambda r: r['naive']), ('perfect rewrite d=1', lambda r: r['rows'][k1]['theta']),
                 ('transplant movable cues', lambda r: r['transplant_movable']),
                 ('transplant ALL context (needs movable item-bound cues)', lambda r: r['transplant_full'])]:
        v = np.array([f(r) for r in g]) - th
        P(f'  {e:55s} bias {v.mean():+.3f}  MAE {np.abs(v).mean():.3f}'); o[e] = dict(bias=float(v.mean()), mae=float(np.abs(v).mean()))
    P('  single canary:  gamma  d*(theory)  d*(observed mean)  coverage  point bias  point MAE  theory-predicted bias')
    for gm in GAMMAS:
        b = [r['single'][f'{gm:g}'] for r in g]; pt = np.array([x['point'] for x in b])
        pb = np.array([theta_at(r, pred_d(rho, gm)) for r in g]) - th
        c = cov(b); o[f'single{gm:g}'] = dict(cov=c, n=n, bias=float(np.nanmean(pt - th)), mae=float(np.nanmean(np.abs(pt - th))),
                                             d_obs=float(np.nanmean([x['d_star'] for x in b])), d_theory=pred_d(rho, gm),
                                             pred_bias=float(pb.mean()), defined=int(np.isfinite(pt).sum()))
        P(f'                 {gm:5.1f}  {pred_d(rho, gm):10.3f}  {o[f"single{gm:g}"]["d_obs"]:17.3f}  {fmt_p(c, n):16s} '
          f'{o[f"single{gm:g}"]["bias"]:+.3f}  {o[f"single{gm:g}"]["mae"]:.3f} (defined {np.isfinite(pt).sum()}/{n})  {pb.mean():+.3f}')
        if rho > 0:
            tag = 'single shared (gamma=1)' if gm == 1 else 'single not shared (gamma!=1)'
            pooled[tag][0] += c; pooled[tag][1] += n
    P('  canary sets (cone bracket, Prop. 4):  set  target-in-cone  coverage  mean width  disagreement flag')
    for nm, (lo, hi) in SUB.items():
        b = [r['multi'][nm] for r in g]; c = cov(b); incone = lo <= 1 <= hi
        dis = int(sum(x['disagree'] for x in b)); wd = float(np.mean([x['UB'] - x['LB'] for x in b]))
        o[f'set{nm}'] = dict(cov=c, n=n, width=wd, disagree=dis, in_cone=incone)
        P(f'      {nm:12s} {str(incone):6s} {fmt_p(c, n):16s} {wd:.3f}  {dis}/{n}')
        if rho > 0:
            tag = 'set, target in cone' if incone else 'set, target outside cone'
            pooled[tag][0] += c; pooled[tag][1] += n
            pooled['disagree ' + tag][0] += dis; pooled['disagree ' + tag][1] += n
            if incone: pooled_w[tag].append(wd)
            pooled[f'set {nm}'][0] += c; pooled[f'set {nm}'][1] += n
            pooled[f'disagree set {nm}'][0] += dis; pooled[f'disagree set {nm}'][1] += n
        else:
            pooled['disagree rho=0 (false alarm)'][0] += dis; pooled['disagree rho=0 (false alarm)'][1] += n
    P('  white-box readouts (same bracket procedure):  readout  coverage  point bias  point MAE')
    for pk in PROBES:
        b = [r['probe'][pk] for r in g]; pt = np.array([x['point'] for x in b]); c = cov(b)
        o[pk] = dict(cov=c, n=n, bias=float(np.nanmean(pt - th)), mae=float(np.nanmean(np.abs(pt - th))))
        P(f'      {pk:16s} {fmt_p(c, n):16s} {np.nanmean(pt - th):+.3f}  {np.nanmean(np.abs(pt - th)):.3f}')
        pooled[pk + (' rho>0' if rho > 0 else ' rho=0')][0] += c; pooled[pk + (' rho>0' if rho > 0 else ' rho=0')][1] += n
P('\n=== pooled (rho > 0 unless stated; unit = organism-readout) ===')
for k, (c, n) in pooled.items():
    extra = f'  mean width {np.mean(pooled_w[k]):.3f}' if k in pooled_w else ''
    P(f'  {k:40s} {fmt_p(c, n)}{extra}'); out['pooled ' + k] = [c, n]
open('results/summary_v4.txt', 'w').write('\n'.join(L) + '\n')
json.dump(out, open('results/summary_v4.json', 'w'), indent=1)
print('\n'.join(L))

# fig 8: single-canary bias vs gamma (observed vs theory) and coverage by readout
fig, ax = plt.subplots(1, 2, figsize=(11, 4))
for key, mk in [(('unsat', 0.25), 'o'), (('unsat', 0.35), 's'), (('sat', 0.25), '^')]:
    o = out[f'{key[0]} rho={key[1]}']
    ax[0].plot(GAMMAS, [o[f'single{g:g}']['bias'] for g in GAMMAS], mk + '-', label=f'{key[0]} rho={key[1]}: observed')
    ax[0].plot(GAMMAS, [o[f'single{g:g}']['pred_bias'] for g in GAMMAS], mk + ':', color='gray')
ax[0].axhline(0, color='k', lw=0.5); ax[0].axvline(1, color='k', lw=0.5, ls='--')
ax[0].set_xlabel('canary weight on item-bound evidence (gamma); target = 1')
ax[0].set_ylabel('calibrated point estimate - theta_D'); ax[0].legend(fontsize=7)
ax[0].set_title('single canary: bias follows d_j = 1 + gamma rho/(1-rho)\n(dotted: Prop. 4 prediction)', fontsize=9)
labs = ['single\ngamma=1', 'single\ngamma!=1', 'set {0,2}\n(in cone)', 'set {0,0.5}\n(outside)', 'probe\nwhole', 'probe\ncontrast', 'probe\ntarget-aligned']
keys = ['single shared (gamma=1)', 'single not shared (gamma!=1)', 'set 0+2', 'set 0+0.5',
        'probe_whole rho>0', 'probe_contrast rho>0', 'probe_target rho>0']
vals = [pooled[k][0] / pooled[k][1] for k in keys]
ci = np.array([wilson(*pooled[k]) for k in keys])
ax[1].bar(range(len(keys)), vals, yerr=[np.array(vals) - ci[:, 0], ci[:, 1] - np.array(vals)], capsize=3, color='tab:blue')
ax[1].set_xticks(range(len(keys))); ax[1].set_xticklabels(labs, fontsize=7); ax[1].set_ylim(0, 1.05)
ax[1].set_ylabel('bracket coverage (rho > 0 organisms)'); ax[1].axhline(0.9, color='k', ls=':', lw=0.7)
plt.tight_layout(); plt.savefig('results/fig8_cone_bracket.png', dpi=130)
