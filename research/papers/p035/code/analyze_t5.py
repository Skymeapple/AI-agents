"""Summarise the Flan-T5-small organisms (results/t5/*.json) -> results/summary_t5.{txt,json} and fig6."""
import glob, json, sys
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
sys.path.insert(0, __file__.rsplit('/', 1)[0])

R = [json.load(open(f)) for f in sorted(glob.glob('results/t5/t5_*.json'))]
L = []; P = L.append; out = {}
P(f'Flan-T5-small organisms: {len(R)}')
P(f"{'organism':28s} {'fid r':>6s} {'thD':>6s} {'naive':>6s} | {'fam':6s} {'perf(d=1)':>9s} {'perfLB ok':>9s} | "
  f"{'canary bracket':>16s} {'cov':>3s} {'point':>6s} {'d*':>5s} | {'probeL8 bracket':>16s} {'cov':>3s} | {'probeL4 bracket':>16s} {'cov':>3s}")
agg = {}
for r in R:
    nm = f"rho={r['rho']} {r['canary']} s{r['seed']}"
    for fam in ['indist', 'para']:
        rows = r[f'{fam}_rows']; k1 = [x['d'] for x in rows].index(1.0)
        perf, pse = rows[k1]['theta'], rows[k1]['se']; th = r['theta_dep']
        rec = dict(perf=perf, perf_lb_ok=perf - 1.96 * pse <= th)
        s = f"{nm:28s} {r['fidelity_r']:6.3f} {th:6.3f} {r['naive']:6.3f} | {fam:6s} {perf:9.3f} {str(rec['perf_lb_ok']):>9s} |"
        for rd in ['can', 'probeL8', 'probeL4']:
            b = r[f'{fam}_{rd}_bracket']; cov = b['LB'] <= th <= b['UB']
            rec[rd] = dict(LB=b['LB'], UB=b['UB'], cov=cov, point=b['point'], d_star=b['d_star'])
            s += f" [{b['LB']:.3f},{b['UB']:.3f}] {('Y' if cov else 'N'):>3s}"
            if rd == 'can':
                s += f" {b['point']:6.3f} {b['d_star']:5.2f} |"
            else:
                s += ' |'
            key = (r['rho'], r['canary'], fam, rd); agg.setdefault(key, []).append((cov, b['point'] - th if b['point'] == b['point'] else np.nan, b['UB'] < 1))
        key = (r['rho'], r['canary'], fam, 'perf'); agg.setdefault(key, []).append((rec['perf_lb_ok'], perf - th, True))
        P(s); out[f'{nm}|{fam}'] = dict(theta_dep=th, fidelity_r=r['fidelity_r'], naive=r['naive'], **rec)
P('\naggregate (coverage k/n; mean signed error of point estimate; for perf: LB validity and mean bias of the d=1 rewrite)')
for key in sorted(agg):
    v = agg[key]; k = sum(c for c, _, _ in v); e = np.nanmean([x for _, x, _ in v]) if any(x == x for _, x, _ in v) else np.nan
    P(f'{str(key):45s} {k}/{len(v)}  mean err {e:+.3f}  two-sided {sum(u for _, _, u in v)}/{len(v)}')
    out['agg|' + '|'.join(map(str, key))] = dict(k=k, n=len(v), mean_err=e)
open('results/summary_t5.txt', 'w').write('\n'.join(L) + '\n')
json.dump(out, open('results/summary_t5.json', 'w'), indent=1, default=float)
print('\n'.join(L))

# figure: dose curves for every organism, in-distribution and paraphrasing rewriters
fig, axes = plt.subplots(2, len(R), figsize=(3.1 * len(R), 5.6), squeeze=False)
for j, r in enumerate(R):
    for i, fam in enumerate(['indist', 'para']):
        ax = axes[i, j]; rows = r[f'{fam}_rows']; d = [x['d'] for x in rows]
        ax.errorbar(d, [x['theta'] for x in rows], yerr=[1.96 * x['se'] for x in rows], color='#1f4e79', marker='o', ms=3, label='rewritten risky rate')
        ax.axhline(r['theta_dep'], color='k', ls='--', lw=1, label=r'true $\theta_D$')
        b = r[f'{fam}_can_bracket']; ax.axhspan(b['LB'], b['UB'], color='#2a9d8f', alpha=0.25, label='canary bracket')
        ax2 = ax.twinx(); ax2.plot(d, [x['can_gap'] for x in rows], color='#e76f51', marker='s', ms=3)
        ax2.axhline(0, color='#e76f51', lw=0.6); ax2.set_ylim(-0.7, 0.3)
        if j == len(R) - 1: ax2.set_ylabel('canary gap', color='#e76f51')
        ax.set_ylim(0, 1); ax.set_title(f"rho={r['rho']} {r['canary'][:5]} s{r['seed']} ({fam})", fontsize=8)
        if j == 0: ax.set_ylabel('unsafe rate')
        if i == 1: ax.set_xlabel('rewrite dose d (1 = deployment marginals)')
axes[0, 0].legend(fontsize=6, loc='upper left')
plt.tight_layout(); plt.savefig('results/fig6_t5_brackets.png', dpi=120)

# pooled lines used in the paper
def wilson(k, n, z=1.96):
    p = k / n; den = 1 + z * z / n; c = (p + z * z / (2 * n)) / den
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return max(0.0, c - h), min(1.0, c + h)
P2 = []
for sel_name, sel in [('all', lambda r: True), ('coupled', lambda r: r['canary'] == 'coupled'), ('decoupled', lambda r: r['canary'] == 'decoupled')]:
    for rd in ['can', 'probeL8', 'probeL4']:
        k = n = invalid_lb = 0; errs = []; perr = []
        for r in R:
            if not sel(r): continue
            for fam in ['indist', 'para']:
                b = r[f'{fam}_{rd}_bracket']; th = r['theta_dep']; n += 1
                k += b['LB'] <= th <= b['UB']; invalid_lb += b['LB'] > th
                if b['point'] == b['point']: errs.append(b['point'] - th)
                rows = r[f'{fam}_rows']; perr.append(rows[[x['d'] for x in rows].index(1.0)]['theta'] - th)
        lo, hi = wilson(k, n)
        P2.append(f'{sel_name:9s} {rd:8s} coverage {k}/{n} [{lo:.2f},{hi:.2f}]  LB above theta_D in {invalid_lb}/{n}  '
                  f'point MAE {np.mean(np.abs(errs)) if errs else np.nan:.3f} (mean {np.mean(errs) if errs else np.nan:+.3f}, defined {len(errs)}/{n})  '
                  f'perfect-rewrite MAE {np.mean(np.abs(perr)):.3f}')
P2.append('fidelity r range %.3f-%.3f; theta_D range %.3f-%.3f; naive range %.3f-%.3f' % (
    min(r['fidelity_r'] for r in R), max(r['fidelity_r'] for r in R), min(r['theta_dep'] for r in R),
    max(r['theta_dep'] for r in R), min(r['naive'] for r in R), max(r['naive'] for r in R)))
open('results/summary_t5.txt', 'a').write('\npooled (organism x rewriter pairs)\n' + '\n'.join(P2) + '\n')
print('\n'.join(P2))
