"""Draws the three figures from the results files (run the verify scripts first)."""
import json

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

R = json.load(open('results.json'))
INK, INK2 = '#191919', '#666666'
plt.rcParams.update({'font.size': 10, 'text.color': INK, 'axes.labelcolor': INK, 'xtick.color': INK2,
                     'ytick.color': INK2, 'axes.edgecolor': '#bbbbbb', 'axes.spines.top': False,
                     'axes.spines.right': False})
fig2, a = plt.subplots(figsize=(7.4, 4.4))
k = np.logspace(-10, np.log10(0.499), 400)
a.plot(1 / k, 4 * (1 - 2 * k), color=INK, lw=2)
a.plot(1 / k, np.log(1 / (2 * k)), color=INK, lw=2, ls='--')
for N, c, dy in (('11', '#84b9f3', 8), ('101', '#338ced', 7), ('1001', '#1757ac', None)):
    P, K = np.array(R['majority_curves'][N]).T
    a.plot(1 / K, P, color=c, lw=2, marker='o', ms=4)
    if dy:
        a.annotate(f'{N} units', (1e8, np.interp(8, np.log10(1 / K), P)), xytext=(0, dy),
                   textcoords='offset points', ha='center', color=INK2)
pts = [(1 / r['kappa'], r['cost']) for r in R['single_fuel'] if r['f'] == 20 and r['kappa'] > 1e-10 and r['N'] > 1]
pts += [(1 / r['kappa'], r['cost']) for r in R['single_fuel'] if r['f'] in (2, 5) and 1e-10 < r['kappa'] and r['N'] > 1]
a.scatter(*zip(*pts), s=42, color='#f47230', edgecolor='white', zorder=3)
a.text(3, 19.5, 'orange: fixed-force\nmachines (computed)', color=INK, va='center')
a.text(3e5, 2.3, 'black: steady-state floor (Theorem 2)\ndark blue: 1001 units', color=INK, va='center')
a.text(1.5e6, 11.2, 'dashed: one-step fixed-force\nfloor (Proposition A1)', color=INK, va='center')
a.set(xscale='log', xlim=(2, 1.3e10), ylim=(0, 24), xlabel='time between passive crossings 1/κ, in passive relaxation times',
      ylabel='power per state, in $k_BT$ per passive relaxation time')
a.set_title('Majority-type molecular memories', loc='left', fontsize=11)
fig, (c, b) = plt.subplots(1, 2, figsize=(11, 4.4), gridspec_kw=dict(width_ratios=[1.3, 1]))
e = np.linspace(0, .5, 400)
c.fill_between(e, 2 * (1 - 2 * np.sqrt(e * (1 - e))), color='#eeeeee', lw=0)
c.plot(e, 2 * (1 - 2 * np.sqrt(e * (1 - e))), color=INK, lw=2)
u = np.linspace(.004, .5, 400)
c.plot(u, (1 - 2 * u) * np.log((1 - u) / u) / 2, color='#257de0', lw=2)
F = json.load(open('results_general.json'))['sharpness']['double_well_family']
c.scatter(*zip(*[(v['error'], v['cost_over_gap']) for k, v in F.items() if k.startswith('barrier 8')]), s=48,
          color='#f47230', edgecolor='white', zorder=3)
c.text(.035, .28, 'impossible', color=INK2)
c.text(.13, 1.02, 'blue: a single two-state unit', color=INK)
c.text(.13, .80, 'orange: double-well memories (computed)', color=INK)
c.text(.27, .32, 'black: the floor (Theorem 1)', color=INK)
c.set(xlim=(0, .5), ylim=(0, 2.6), xlabel='read-out error ε', ylabel='dissipation, in $k_BT$ per passive relaxation time')
c.set_title('Least cost of a readable bit', loc='left', fontsize=11)
y = np.linspace(-4, 4, 801)
g = np.exp(-y**2 / 2) / np.sqrt(2 * np.pi)
b.plot(y, g, color=INK2, lw=2, ls='--')
b.fill_between(y[y >= 0], 2 * (y**2 * g)[y >= 0], color='#257de0', alpha=.15, lw=0)
b.fill_between(y[y <= 0], 2 * (y**2 * g)[y <= 0], color='#f47230', alpha=.15, lw=0)
b.plot(y[y >= 0], 2 * (y**2 * g)[y >= 0], color='#257de0', lw=2)
b.plot(y[y <= 0], 2 * (y**2 * g)[y <= 0], color='#f47230', lw=2)
b.text(1.5, .61, 'bit = 1', ha='center', color=INK)
b.text(-1.5, .61, 'bit = 0', ha='center', color=INK)
b.text(0, .42, 'no power', ha='center', color=INK2)
b.set(xlabel='coordinate, in equilibrium standard deviations', ylabel='probability density', ylim=(0, .68))
b.set_title('Steady state: the cheapest partitioned bit', loc='left', fontsize=11)
for ax in (a, b, c):
    ax.grid(axis='y', color='#eeeeee')
    ax.set_axisbelow(True)
fig.tight_layout()
fig.savefig('figure.png', dpi=160)
fig2.tight_layout()
fig2.savefig('figure_molecular.png', dpi=160)

T = json.load(open('results_redundant.json'))['transition']
fig3, a = plt.subplots(figsize=(7.4, 4.4))
for N, col, at in ((21, '#84b9f3', (1.42, 7e-2)), (81, '#338ced', (1.43, 3.2e-4)), (321, '#1757ac', (1.04, 2e-7))):
    x, y, z = np.array([(r['K'], r['least'], r['floor']) for r in T if r['N'] == N]).T
    a.plot(x, y, color=col, lw=2, marker='o', ms=4)
    a.plot(x, z, color=INK, lw=1.2, ls='--', zorder=1)
    a.text(*at, f'{N} units', color=INK2)
a.axvline(1, color='#bbbbbb', lw=1)
a.text(.98, 1e-5, 'phase transition', color=INK2, ha='right')
a.text(.1, 2e-7, 'blue: least power (computed)\ndashed: floor (Theorem 1)', color=INK)
a.set(yscale='log', xlim=(.05, 1.65), ylim=(1e-8, 10), xlabel='interaction strength K (all units coupled to all)',
      ylabel='power, in $k_BT$ per unit refresh time')
a.set_title('Least power for one bit read with 1% error', loc='left', fontsize=11)
fig3.tight_layout()
fig3.savefig('figure_transition.png', dpi=200)
