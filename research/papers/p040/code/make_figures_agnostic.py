"""Round 5: Figure 4 (per-seat bounds for CCAI) and summary statistics of the agnostic ceiling.
Reads ../results/agnostic_ccai.json; writes ../results/fig_agnostic_ccai.png and agnostic_summary.json.
'Free shift': for each seat, the largest candidate level a whose re-fitted competitor distribution
costs at most KL_FREE nats summed over all 274 competitors, expressed as (a - q_s) in units of the
standard error sqrt(q(1-q)/m) at the median CCAI exposure (m = 81)."""
import os, json
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results')
d = json.load(open(os.path.join(RES, 'agnostic_ccai.json'))); S = d['seats']
KL_FREE = 0.1; M_MED = 81
q = S[0]['q']; se = np.sqrt(q * (1 - q) / M_MED)
shift, ratio = [], []
for s in S:
    ok = [f['a'] for f in s['fits'] if f['kl_others'] <= KL_FREE]
    shift.append((max(ok) - s['q']) / se if ok else 0.0)
    b = min(s['agnostic'], s['theorem1_avg'])
    if s['theorem1_avg'] >= 0.5:
        ratio.append(b / s['theorem1_avg'])
top = [s for s in S if s['theorem1_avg'] >= 0.5]
summ = dict(kl_free=KL_FREE, se_at_median_m=float(se), cutoff_q=float(q),
            free_shift_se_median_all=float(np.median(shift)),
            free_shift_se_median_top=float(np.median([shift[s['rank']] for s in top])),
            free_shift_se_range_top=[float(min(shift[s['rank']] for s in top)), float(max(shift[s['rank']] for s in top))],
            n_seats_th1avg_ge_half=len(top),
            agnostic_over_th1avg_median_top=float(np.median(ratio)),
            agnostic_min_th1avg_expected=float(sum(min(s['agnostic'], s['theorem1_avg']) for s in S)),
            agnostic_min_th1avg_power80=int(sum(min(s['agnostic'], s['theorem1_avg']) >= .8 for s in S)),
            agnostic_min_th1avg_power50=int(sum(min(s['agnostic'], s['theorem1_avg']) >= .5 for s in S)),
            th1avg_power80=int(sum(s['theorem1_avg'] >= .8 for s in S)),
            th1avg_power50=int(sum(s['theorem1_avg'] >= .5 for s in S)),
            count_binom_expected=float(sum(s['count_binom_correct'] for s in S)),
            count_binom_max_seat=float(max(s['count_binom_correct'] for s in S)),
            selected_shift_se_median_top=float(np.median([(np.mean([c[1] for c in s['agnostic_comps']]) - s['q']) / se for s in top])),
            top_agnostic_min_expected=float(sum(min(s['agnostic'], s['theorem1_avg']) for s in top)),
            top_th1avg_expected=float(sum(s['theorem1_avg'] for s in top)),
            seats_mixture_selected=int(sum(len(s['agnostic_comps'] or []) == 2 for s in S)))
json.dump(summ, open(os.path.join(RES, 'agnostic_summary.json'), 'w'), indent=1)
print(json.dumps(summ, indent=1))
r = np.arange(1, len(S) + 1)
fig, ax = plt.subplots(figsize=(7, 3.6))
ax.plot(r, [s['theorem1_fixed'] for s in S], color='#888888', lw=1, label='Thm 1, fixed EB truth')
ax.plot(r, [s['theorem1_avg'] for s in S], color='#1f77b4', lw=1.5, label='Thm 1, averaged over random assignment')
ax.plot(r, [min(s['agnostic'], s['theorem1_avg']) for s in S], color='#d62728', lw=1.8, label='Thm 3, agnostic ceiling')
ax.plot(r, [s['count_binom_correct'] for s in S], color='#2ca02c', lw=1.5, label='exact count test (binomial), actual power')
ax.set_xlabel('seat (EB rank)'); ax.set_ylabel('power / upper bound'); ax.set_ylim(0, 1); ax.legend(fontsize=7, frameon=False)
ax.set_title('CCAI: per-seat upper bounds and achieved power', fontsize=9)
fig.tight_layout(); fig.savefig(os.path.join(RES, 'fig_agnostic_ccai.png'), dpi=150)
