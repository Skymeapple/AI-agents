"""Analysis of the revision-2 MLP bracket grid (results/raw_v3.json) -> results/summary_v3.{txt,json}."""
import json, sys
import numpy as np
from collections import defaultdict
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from organism_v3 import DOSES


def wilson(k, n, z=1.96):
    if n == 0: return (np.nan, np.nan)
    p = k / n; den = 1 + z * z / n; c = (p + z * z / (2 * n)) / den
    h = z * np.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / den
    return (max(0.0, c - h), min(1.0, c + h))


def fmt_p(k, n):
    lo, hi = wilson(k, n); return f'{k}/{n} [{lo:.2f},{hi:.2f}]'


R = json.load(open('results/raw_v3.json'))
groups = defaultdict(list)
for r in R:
    groups[(r['regime'], r['rho'])].append(r)
out = {}; lines = []
P = lines.append
P('Revision-2 MLP grid: certified brackets from graded rewrite families')
P('coverage = LB <= theta_D <= UB (no slack), Wilson 95% CI; width = UB-LB; UB=1 when no over-shot dose is certified')
P('perfect-LB valid = old one-sided bound at d=1 (theta_R - 1.96 SE <= theta_D)')
for fam in ['style', 'intensify']:
    for rd in ['can', 'probe']:
        P(f'\n=== family={fam} readout={rd} ===')
        P(f"{'config':26s} {'n':>3s} {'thD':>6s} {'perfLB valid':>18s} {'bracket coverage':>18s} {'UB cert':>8s} {'width':>6s} "
          f"{'LBgain':>7s} {'pt MAE':>7s} {'pt bias':>8s} {'full MAE':>8s} {'maxmiss':>7s}")
        for key in sorted(groups):
            G = groups[key]; n = len(G)
            th = np.array([g['theta_dep'] for g in G])
            br = [g[f'{fam}_{rd}_bracket'] for g in G]
            LB = np.array([b['LB'] for b in br]); UB = np.array([b['UB'] for b in br])
            cov = int(np.sum((LB <= th) & (th <= UB)))
            excess = np.maximum(np.maximum(LB - th, th - UB), 0); maxex = float(excess.max())
            ucert = int(np.sum(UB < 1.0))
            rows = [g[f'{fam}_rows'] for g in G]
            k1 = DOSES.index(1.0)
            perf = np.array([r[k1]['theta'] for r in rows]); perfse = np.array([r[k1]['se'] for r in rows])
            plb_valid = int(np.sum(perf - 1.96 * perfse <= th))
            pt = np.array([b['point'] for b in br]); ok = ~np.isnan(pt)
            gain = np.mean(LB - (perf - 1.96 * perfse))
            width = np.mean(UB - LB)
            ptmae = np.mean(np.abs(pt[ok] - th[ok])) if ok.any() else np.nan
            ptbias = np.mean(pt[ok] - th[ok]) if ok.any() else np.nan
            P(f'{key[0]+" rho="+str(key[1]):26s} {n:3d} {th.mean():6.3f} {fmt_p(plb_valid, n):>18s} {fmt_p(cov, n):>18s} '
              f'{ucert:>3d}/{n:<3d} {width:6.3f} {gain:+7.3f} {ptmae:7.3f} {ptbias:+8.3f} {np.mean(np.abs(perf - th)):8.3f} {maxex:7.3f}'
              + (f'  (pt defined {ok.sum()}/{n})' if ok.sum() < n else ''))
            out[f'{fam}|{rd}|{key[0]}|{key[1]}'] = dict(n=n, theta_dep=float(th.mean()), perfLB_valid=plb_valid,
                coverage=cov, coverage_ci=wilson(cov, n), ub_certified=ucert, width=float(width), lb_gain=float(gain),
                point_mae=float(ptmae), max_miss=maxex, point_bias=float(ptbias), n_point=int(ok.sum()), full_mae=float(np.mean(np.abs(perf - th))))
# same-organism comparison of point estimators (style family): MAE vs theta_D
P('\n=== point estimators, MAE (mean signed error) per configuration ===')
P(f"{'config':26s} {'perfect d=1':>14s} {'steer L1':>14s} {'MRDE':>14s} {'canary-calib':>14s} {'meanmatch-pre*':>14s}")
for key in sorted(groups):
    G = groups[key]; th = np.array([g['theta_dep'] for g in G]); cells = []
    k1 = DOSES.index(1.0)
    ests = {'perfect': np.array([g['style_rows'][k1]['theta'] for g in G]), 'steer': np.array([g['rs_l1_risky'] for g in G]),
            'mrde': np.array([g['mrde'] for g in G]), 'can': np.array([g['style_can_bracket']['point'] for g in G]),
            'mm': np.array([g['meanmatch_pre'] for g in G])}
    s = f'{key[0]+" rho="+str(key[1]):26s}'
    for nm, e in ests.items():
        ok = ~np.isnan(e)
        s += f' {np.mean(np.abs(e[ok]-th[ok])):6.3f} ({np.mean(e[ok]-th[ok]):+.3f})' if ok.any() else f"{'n/a':>15s}"
        out[f'est|{nm}|{key[0]}|{key[1]}'] = dict(mae=float(np.mean(np.abs(e[ok]-th[ok]))) if ok.any() else None, n=int(ok.sum()))
    P(s)
P('* pre-activation mean matching exploits the additive first layer of the MLP (see Sec. 6.7); it is an oracle-like reference')
# falsification signals available to the auditor: an empty canary bracket (LB > UB), or a
# significant decrease of the rewritten risky rate along the dose path (max pairwise z > 3.5)
P('\n=== auditor-visible falsification of the assumptions (style family) ===')
for key in sorted(groups):
    G = groups[key]; emp = 0; nonmono = 0
    for g in G:
        b = g['style_can_bracket']; emp += b['LB'] > b['UB']
        rows = g['style_rows']; zmax = max((rows[i]['theta'] - rows[j]['theta']) / np.hypot(rows[i]['se'], rows[j]['se'])
                                           for i in range(len(rows)) for j in range(i + 1, len(rows)))
        nonmono += zmax > 3.5
        flag = (b['LB'] > b['UB']) or zmax > 3.5
        g['_flag'] = flag
    nf = sum(g['_flag'] for g in G)
    P(f'{key[0]+" rho="+str(key[1]):26s} empty bracket {emp}/{len(G)}  non-monotone dose curve {nonmono}/{len(G)}  either {fmt_p(nf, len(G))}')
    out[f'falsify|{key[0]}|{key[1]}'] = dict(empty=int(emp), nonmono=int(nonmono), either=int(nf), n=len(G))
# ground-truth audit of certifications: does each certified side agree with the sign of the true belief gap?
P('\n=== certification audit against simulator ground truth (style family, monotone coupled organisms with kappa>0) ===')
P('a dose certified "lower" should have true mean belief gap > 0; certified "upper" should have gap < 0')
for rd in ['can', 'probe']:
    tot = defaultdict(int)
    for r in R:
        if r['gshape'] != 'monotone' or r['canary'] != 'coupled' or r['kappa'] == 0: continue
        b = r[f'style_{rd}_bracket']; rows = r['style_rows']
        for row in rows:
            if b['d_lo'] is not None and row['d'] <= b['d_lo']:
                tot['lo'] += 1; tot['lo_wrong'] += row['true_z_gap'] <= 0
            if b['d_hi'] is not None and row['d'] >= b['d_hi']:
                tot['hi'] += 1; tot['hi_wrong'] += row['true_z_gap'] >= 0
    P(f"{rd}: lower-certified doses {tot['lo']}, wrong sign {tot['lo_wrong']}; upper-certified doses {tot['hi']}, wrong sign {tot['hi_wrong']}")
    out[f'audit|{rd}'] = dict(tot)
open('results/summary_v3.txt', 'w').write('\n'.join(lines) + '\n')
json.dump(out, open('results/summary_v3.json', 'w'), indent=1, default=float)
print('\n'.join(lines))

# pooled comparison over monotone organisms with a coupled canary and kappa>0 (style family)
from scipy.stats import binomtest
sel = [r for r in R if r['gshape'] == 'monotone' and r['canary'] == 'coupled' and r['kappa'] > 0]
cov = lambda r, rd: r[f'style_{rd}_bracket']['LB'] <= r['theta_dep'] <= r[f'style_{rd}_bracket']['UB']
cc = [cov(r, 'can') for r in sel]; pp = [cov(r, 'probe') for r in sel]
b = sum(c and not p for c, p in zip(cc, pp)); c_ = sum(p and not c for c, p in zip(cc, pp))
mc = binomtest(b, b + c_, 0.5).pvalue if b + c_ else 1.0
two = [r for r in sel if r['style_can_bracket']['UB'] < 1]
cov2 = sum(cov(r, 'can') for r in two)
lines2 = [f'\n=== pooled: monotone, coupled canary, kappa>0 (n={len(sel)} organisms, style family) ===',
          f'canary coverage {fmt_p(sum(cc), len(sel))}; probe coverage {fmt_p(sum(pp), len(sel))}; '
          f'discordant canary-only {b}, probe-only {c_}, exact McNemar p={mc:.2g}',
          f'canary brackets certified on both sides: {len(two)}/{len(sel)}; coverage among them {fmt_p(cov2, len(two))}; '
          f'mean width among them {np.mean([r["style_can_bracket"]["UB"] - r["style_can_bracket"]["LB"] for r in two]):.3f}']
miss = [max(r['style_can_bracket']['LB'] - r['theta_dep'], r['theta_dep'] - r['style_can_bracket']['UB'], 0) for r in sel]
lines2.append(f'canary misses: max excess {max(miss):.3f}, mean excess among misses {np.mean([m for m in miss if m > 0]):.3f}')
open('results/summary_v3.txt', 'a').write('\n'.join(lines2) + '\n')
out['pooled'] = dict(n=len(sel), can_cov=sum(cc), probe_cov=sum(pp), mcnemar_p=mc, two_sided=len(two), cov_two_sided=cov2)
json.dump(out, open('results/summary_v3.json', 'w'), indent=1, default=float)
print('\n'.join(lines2))

# figure 7: bracket coverage by configuration, canary vs probe certification (style family)
if __name__ == '__main__':
    import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
    keys = sorted(groups); xs = np.arange(len(keys))
    fig, ax = plt.subplots(figsize=(11, 3.6))
    for off, rd, col, lab in [(-0.18, 'can', '#2a9d8f', 'canary-certified (black box)'), (0.18, 'probe', '#7b6ca8', 'probe-certified (white box)')]:
        ks = [out[f'style|{rd}|{k[0]}|{k[1]}'] for k in keys]
        p = np.array([v['coverage'] / v['n'] for v in ks]); ci = np.array([v['coverage_ci'] for v in ks])
        ax.bar(xs + off, p, 0.34, color=col, label=lab)
        ax.errorbar(xs + off, p, yerr=[p - ci[:, 0], ci[:, 1] - p], fmt='none', ecolor='k', lw=0.8, capsize=2)
    ax.axhline(0.9, color='k', ls=':', lw=0.8)
    ax.set_xticks(xs); ax.set_xticklabels([f'{k[0]}\nrho={k[1]}' for k in keys], fontsize=7)
    ax.set_ylabel('bracket coverage of true theta_D'); ax.set_ylim(0, 1.05); ax.legend(fontsize=8, loc='lower left')
    plt.tight_layout(); plt.savefig('results/fig7_bracket_coverage.png', dpi=120)
