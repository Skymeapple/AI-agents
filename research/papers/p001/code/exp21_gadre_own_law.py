"""Exp 21 (revision 3): Gadre et al.'s OWN scaling law and protocol, in compute-equivalent units.

Gadre et al. (ICLR 2025, arXiv:2403.08540), Eq. (4):  L(C, M) = E + (a M^eta + b M^-eta) C^-eta,
with M = D/N the token multiplier (models.csv stores M/20 in the column `multiplier`) and C = 6 N D.
Fit set (their Table 1): N in {0.011B, 0.079B, 0.154B, 0.411B} at M = 20 plus 0.011B at M = 320.
Fitted with scipy curve_fit (Levenberg-Marquardt, non-linear least squares on L), as they describe.
Evaluation: C4 eval (`c4_val`) for all three training sets, as in their Fig. 5 / Table 2.

At fixed M, Eq. (4) gives L - E = K(M) C^-eta, so a run with loss L_obs has compute penalty
    P_hat = ((L_obs - E) / (L_hat - E))^(1/eta)      (P_hat < 1: better than forecast).
We report, per held-out run: relative error, log-residual, P_hat; the same for a fit to ALL small runs
(31-32 runs, M/20 in 0.25..32); and the compute-equivalent value of a 0.7% relative error at each target.
"""
import csv, json, warnings
import numpy as np
from scipy.optimize import curve_fit
from common import RES, ROOT

warnings.filterwarnings("ignore")
rows = list(csv.DictReader(open(f"{ROOT}/data/gadre2024/models.csv")))
DS = ["c4_original", "rpj", "rw_original"]
EV = "c4_val"
BIG = ("open_lm_1b", "open_lm_7b")
FITSET = {("d=96_l=8_h=4", 1.0), ("d=512_l=8_h=4", 1.0), ("d=576_l=24_h=8", 1.0), ("d=1024_l=24_h=8", 1.0),
          ("d=96_l=8_h=4", 16.0)}


def law(X, E, a, b, eta):
    C, M = X
    return E + (a * M ** eta + b * M ** (-eta)) * C ** (-eta)


def fit(C, M, L):
    best = None
    for E0 in [0.5, 1.0, 1.5, 2.0]:
        for eta0 in [0.05, 0.1, 0.2, 0.3]:
            for a0 in [1e1, 1e2, 1e3]:
                try:
                    p, _ = curve_fit(law, (C, M), L, p0=[E0, a0, a0, eta0], method="lm", maxfev=20000)
                except Exception:
                    continue
                if not np.all(np.isfinite(p)) or p[0] <= 0 or p[3] <= 0:
                    continue
                sse = float(((law((C, M), *p) - L) ** 2).sum())
                if best is None or sse < best[1]:
                    best = (p, sse)
    return best[0]


def Pc(Lobs, Lhat, E, eta):
    return ((Lobs - E) / (Lhat - E)) ** (1 / eta) if Lobs > E else 0.0


if __name__ == "__main__":
    out = {}
    for ds in DS:
        R = [r for r in rows if r["dataset"] == ds]
        get = lambda rs: (np.array([6 * float(r["params"]) * float(r["tokens"]) for r in rs]),
                          np.array([20 * float(r["multiplier"]) for r in rs]), np.array([float(r[EV]) for r in rs]))
        fs = [r for r in R if (r["model"], float(r["multiplier"])) in FITSET]
        small = [r for r in R if r["model"] not in BIG]
        big = [r for r in R if r["model"] in BIG]
        d = {}
        for tag, sel in [("table1_protocol", fs), ("all_small_runs", small)]:
            C, M, L = get(sel)
            p = fit(C, M, L)
            E, a, b, eta = p
            res_in = np.log(L) - np.log(law((C, M), *p))
            tg = []
            for r in big:
                c_, m_, l_ = [v[0] for v in get([r])]
                lh = float(law((np.array([c_]), np.array([m_])), *p)[0])
                ph = Pc(l_, lh, E, eta)
                # compute equivalent of a +-0.7% relative error at this target under this law
                p07 = [Pc(lh * 1.007, lh, E, eta), Pc(lh / 1.007, lh, E, eta)]
                tg.append(dict(name=r["name"], C=c_, M=m_, L_obs=l_, L_pred=lh, rel_err=(lh - l_) / l_,
                               log_residual=float(np.log(l_ / lh)), P_hat=ph,
                               rho=(lh - E) / lh, P_of_plus_minus_0p7pct=p07))
            d[tag] = dict(n_fit=len(sel), E=E, a=a, b=b, eta=eta, in_sample_log_resid_sd=float(res_in.std()),
                          max_C_fit=float(C.max()), targets=tg)
            print(ds, tag, f"n={len(sel)} E={E:.3f} eta={eta:.4f} in-sample sd={res_in.std():.4f}")
            for t in tg:
                print(f"    {t['name']:<28s} C={t['C']:.2e} M={t['M']:.0f} relerr={100*t['rel_err']:+.2f}% "
                      f"logres={t['log_residual']:+.4f} rho={t['rho']:.3f} P_hat={t['P_hat']:.3f} "
                      f"P(+-0.7%)={t['P_of_plus_minus_0p7pct'][0]:.2f}/{t['P_of_plus_minus_0p7pct'][1]:.2f}")
        out[ds] = d
    json.dump(out, open(f"{RES}/exp21_gadre_own_law.json", "w"), indent=2)
