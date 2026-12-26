"""E8: robustness of the 'short trials cannot see the harm' result over random parameter draws.
Usage: python3 e8_robustness.py   (about 1 minute). Output: ../results/e8_robustness.json
For each draw (delta, kappa, n, h0, S0*, q, rho) we simulate the deterministic myopic user from the
no-AI steady state and record (i) whether the long-run experienced connection falls below the no-AI
level, and (ii) if so, the first week t at which U_t < U_noAI (the 'sign-flip week').
"""
import json, os
import numpy as np
from model import BASE, h, simulate

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
rng = np.random.default_rng(8)
N = 20000
delta = rng.uniform(0.005, 0.05, N)          # weekly depreciation of social capital (assumed range)
kappa = rng.uniform(0.3, 1.2, N)
n = rng.uniform(1.5, 6, N)
h0 = rng.uniform(0.05, 0.4, N)
S0 = rng.uniform(0.3, 1.5, N)
eta = delta * S0
q = rng.uniform(0.02, 1.0, N)
rho = rng.uniform(-0.5, 1.5, N)

T = 3000
flip = np.full(N, -1)
harm = np.zeros(N, bool)
# group by nothing: vectorised over users with per-user params via a manual loop over time
S = S0.copy()
p_vec = dict(h0=h0, kappa=kappa, n=n)
def hv(S):
    S = np.maximum(S, 0)
    return p_vec["h0"] + (1 - p_vec["h0"]) * S ** p_vec["n"] / (S ** p_vec["n"] + p_vec["kappa"] ** p_vec["n"])
U0 = hv(S0)
for t in range(T):
    hh = hv(S)
    a = q ** 2 / (q ** 2 + hh ** 2)
    U = np.sqrt(q ** 2 + hh ** 2)
    new = (U < U0 - 1e-12) & (flip < 0)
    flip[new] = t
    S = (1 - delta) * S + eta * (1 - a) + rho * eta * a
harm = U < U0 - 1e-12
fw = flip[harm]
half_life = np.log(2) / delta  # weeks
# Proposition 4 lower bound: t_flip >= q^2 / (2 h(S0) Lh S0 (1-rho) delta), Lh = sup_{S in [0,S0]} h'(S)
Sg = np.linspace(0, 1, 2001)[:, None] * S0[None, :]
hg = p_vec["h0"] + (1 - p_vec["h0"]) * Sg ** n / (Sg ** n + kappa ** n)
Lh = (np.diff(hg, axis=0) / np.diff(Sg, axis=0)).max(0)
bound = q ** 2 / (2 * U0 * Lh * S0 * np.maximum(1 - rho, 1e-12) * delta)
res = dict(
    prop4_bound_holds_all_harm_cases=bool(np.all(fw >= np.floor(bound[harm]))),
    prop4_bound_over_actual_median=float(np.median(bound[harm] / fw)),
    n_draws=N, T_weeks=T,
    frac_longrun_harm=float(harm.mean()),
    frac_longrun_harm_rho_lt_1=float(harm[rho < 1].mean()),
    frac_longrun_harm_rho_ge_1=float(harm[rho >= 1].mean()),
    flip_week_quantiles_among_harm={str(k): float(np.quantile(fw, k)) for k in [0.0, 0.01, 0.05, 0.25, 0.5, 0.75, 0.95]},
    frac_harm_cases_flip_by_week4=float((fw <= 4).mean()),
    frac_harm_cases_flip_by_week8=float((fw <= 8).mean()),
    frac_harm_cases_flip_by_week26=float((fw <= 26).mean()),
    frac_harm_cases_flip_by_week52=float((fw <= 52).mean()),
    flip_over_halflife_quantiles={str(k): float(np.quantile(fw / half_life[harm], k)) for k in [0.01, 0.05, 0.5, 0.95]},
    corr_log_flip_log_halflife=float(np.corrcoef(np.log(fw + 1), np.log(half_life[harm]))[0, 1]),
)
json.dump(res, open(os.path.join(OUT, "e8_robustness.json"), "w"), indent=1)
print(json.dumps(res, indent=1))
