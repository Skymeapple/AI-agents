"""Round 6: Figure 4 (fig_r6_bracket.png) and r6_summary.json from cutoff_alt.json, agnostic_ccai.json,
r6_factorised.json, r6_cutbound-like columns of r6_factorised.json and the realised U_cut of cutoff_alt.json."""
import os, json
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results')
ag = json.load(open(os.path.join(RES, 'agnostic_ccai.json')))['seats']
alt = json.load(open(os.path.join(RES, 'cutoff_alt.json')))
fac = json.load(open(os.path.join(RES, 'r6_factorised.json')))
seats = alt['seats']; F = {d['rank']: d for d in fac['seats']}
top = [d['rank'] for d in ag if d['theorem1_avg'] >= 0.5]
agn = {d['rank']: min(d['agnostic'], d['theorem1_avg']) for d in ag}
summ = dict(
    pooled_expected=alt['summary']['cutoff_expected'], count_binom_expected_r6draws=alt['summary']['count_binom_expected'],
    pooled_max_seat=alt['summary']['cutoff_max'], top_ranks=top,
    pooled_top=float(sum(seats[r]['cutoff_correct'] for r in top)),
    count_top_r6draws=float(sum(seats[r]['count_binom_correct'] for r in top)),
    count_top_r5=float(sum(d['count_binom_correct'] for d in ag if d['rank'] in top)),
    th1avg_top=float(sum(ag[r]['theorem1_avg'] for r in top)), agnostic_top=float(sum(agn[r] for r in top)),
    factorised_top=float(sum(min(F[r]['factorised_max'], agn[r]) for r in top if r in F)),
    factorised_top_raw=float(sum(F[r]['factorised_max'] for r in top if r in F)),
    factorised_by_split={a: float(sum(F[r]['factorised'][a] for r in top if r in F)) for a in F[top[0]]['factorised']},
    factorised_power80=int(sum(min(F[r]['factorised_max'], agn[r]) >= .8 for r in top if r in F)),
    factorised_power50=int(sum(min(F[r]['factorised_max'], agn[r]) >= .5 for r in top if r in F)),
    ucut_minus_q_se_median_top=float(np.median([seats[r]['ucut_minus_q_se'][0] for r in top])),
    per_seat=[dict(rank=r, p=ag[r]['p'], m=ag[r]['m'], th1avg=ag[r]['theorem1_avg'], agnostic=agn[r],
                   factorised=F[r]['factorised_max'] if r in F else None, pooled=seats[r]['cutoff_correct'],
                   count=ag[r]['count_binom_correct']) for r in top])
json.dump(summ, open(os.path.join(RES, 'r6_summary.json'), 'w'), indent=1)
print(json.dumps({k: v for k, v in summ.items() if k != 'per_seat'}, indent=1))

fig, ax = plt.subplots(1, 2, figsize=(11, 4))
x = np.arange(len(top))
for key, lab, mk in (('th1avg', 'Theorem 1 averaged', 'o'), ('agnostic', 'Theorem 3 (agnostic)', 's'),
                     ('factorised', 'Corollary 7(b): comparison procedures', 'D'), ('pooled', 'pooled test (achieved)', '^'),
                     ('count', 'count test (achieved)', 'v')):
    ax[0].plot(x, [d[key] for d in summ['per_seat']], marker=mk, label=lab)
ax[0].set_xlabel('seat (the 15 strongest, in EB order)'); ax[0].set_ylabel('power under $\\Pi_{alt}$'); ax[0].set_ylim(0, 1)
ax[0].legend(fontsize=7)
ts = np.array(fac['t_se']); j = fac['a_cuts'].index(0.01)
b = np.array(F[0]['beta_cut'])[:, j]
ax[1].plot(ts, np.minimum(b, 1), 'k-o', label='bound on P(U < c), any valid 99% bound (Cor. 7a)')
u = np.sort(np.array([seats[0]['ucut_minus_q_se'][0]]))
q10, q50, q90 = seats[0]['ucut_minus_q_se'][1], seats[0]['ucut_minus_q_se'][0], seats[0]['ucut_minus_q_se'][2]
ax[1].axvspan(q10, q90, color='C3', alpha=.2, label='pooled test U_cut, 10-90% (top seat)')
ax[1].axvline(q50, color='C3')
ax[1].set_xlabel('c - cutoff (competitor SEs)'); ax[1].set_ylabel('probability'); ax[1].legend(fontsize=7)
plt.tight_layout(); plt.savefig(os.path.join(RES, 'fig_r6_bracket.png'), dpi=150)
