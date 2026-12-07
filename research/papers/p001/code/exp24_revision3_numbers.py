"""Exp 24 (revision 3): small derived quantities quoted in the revised text.

 (a) Exp. 14 Monte Carlo: agreement of empirical and closed-form power restricted to NON-saturated cells
     (predicted power in [0.1, 0.9]) and the largest s(C) the Monte Carlo covers.
 (b) Frontier noise 1e-3 added to the compute-bin sd(ln E_hat): effect on C_dagger.
 (c) Compute equivalent of a 0.7% relative forecast error at the public-Chinchilla frontier (5e26, 9.4e26).
 (d) Table 6 Wilson intervals (read from Exp. 17).
"""
import json
import numpy as np
from scipy.stats import norm
from common import RES
import horizon as H

P = json.load(open(f"{RES}/exp1_fit.json"))["fit240"]
TH = np.array([np.log(P["A"]), np.log(P["B"]), np.log(P["E"]), P["alpha"], P["beta"]])
GAM = H.gam(TH); E = float(np.exp(TH[2]))
out = {}

mc = json.load(open(f"{RES}/exp14_design_law.json"))["monte_carlo"]
pairs = [(t["predicted"], t["rate"]) for c in mc for k, t in c["tests"].items() if k != "P1"]
pairs = np.array(pairs)
ns = (pairs[:, 0] >= 0.1) & (pairs[:, 0] <= 0.9)
out["a_exp14"] = dict(n_power_cells=int(len(pairs)), n_nonsaturated=int(ns.sum()),
                      median_abs_diff_all=float(np.median(np.abs(pairs[:, 0] - pairs[:, 1]))),
                      median_abs_diff_nonsat=float(np.median(np.abs(pairs[ns, 0] - pairs[ns, 1]))),
                      max_abs_diff_nonsat=float(np.max(np.abs(pairs[ns, 0] - pairs[ns, 1]))),
                      **{f"sigma_b={sb:g}": (lambda q: dict(n_nonsat=int(len(q)), median_abs_diff=float(np.median(np.abs(q[:, 0] - q[:, 1]))) if len(q) else None,
                                                             max_abs_diff=float(np.max(np.abs(q[:, 0] - q[:, 1]))) if len(q) else None))(
                         np.array([(t["predicted"], t["rate"]) for c in mc if c["sigma_b"] == sb for k, t in c["tests"].items()
                                   if k != "P1" and 0.1 <= t["predicted"] <= 0.9]).reshape(-1, 2))
                         for sb in sorted(set(c["sigma_b"] for c in mc))},
                      max_s_plugin_covered=float(max(c["s_tot_plugin_median"] for c in mc)))

ex16 = json.load(open(f"{RES}/exp16_audit_ceiling.json"))["b_chinchilla"]["240:compute_bins"]
G = float(H.frontier_parts(TH, 1.0)[1]); z = norm.ppf(0.95)
cd = lambda s: (G / (np.expm1(z * s) * E)) ** (1 / GAM)
s0 = ex16["sd_lnE"]; s1 = float(np.hypot(s0, 1e-3))
out["b_frontier_noise"] = dict(sd_lnE=s0, s_with_1e3=s1, C_dagger_without=float(cd(s0)), C_dagger_with=float(cd(s1)))

out["c_0p7pct"] = {f"{c:.1e}": dict(rho=float(H.rho(TH, c)),
                                    P_equiv=float((1 + 0.007 / H.rho(TH, c)) ** (1 / GAM)))
                   for c in [5.7e21, 5e26, 9.4e26]}

ex17 = json.load(open(f"{RES}/exp17_insweep_design.json"))["a_power_vs_K"]
out["d_table6_wilson"] = [dict(K=r["K"], M=r["M"], **{d: r["power"][d] for d in r["power"]}) for r in ex17]

json.dump(out, open(f"{RES}/exp24_numbers.json", "w"), indent=2)
print(json.dumps(out, indent=1))
