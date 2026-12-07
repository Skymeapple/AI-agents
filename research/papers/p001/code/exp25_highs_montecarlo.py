"""Exp 25 (revision 3): Monte Carlo of the forecast check in the HIGH-s regime of the public claims.

Design: the actual 240 Chinchilla (N, D) points.  Truth: the refit law (Exp. 1).  Noise: iid Gaussian on
log-loss with sigma = 7.52e-3 (the refit's residual SD).  Each replicate is fitted exactly as the real data
(Huber 1e-3 on log-loss, BFGS from the refit and two perturbed starts).  For frontier runs at 5e26 and 9.4e26 FLOP
(measured without noise) we record: the forecast error SD and sd(ln E_hat) (vs. the delta-method / Cramer-Rao
value), the size of the residual test that uses the GLS delta-method s, and its power against penalties
P in {5, 20, 50} compared with Theorem 1's closed form.  1,000 replicates. Also the same test with the
estimator's own (Monte Carlo) forecast SD in place of the Cramer-Rao s, since the Huber fit with delta=1e-3 is
not the efficient (GLS) estimator at this noise level.
"""
import json, time
import numpy as np
from multiprocessing import Pool
from scipy.optimize import minimize
from scipy.stats import norm
from common import RES, load_chinchilla, epoch_keep, obj_base, OPT
import horizon as H

P = json.load(open(f"{RES}/exp1_fit.json"))["fit240"]
TH = np.array([np.log(P["A"]), np.log(P["B"]), np.log(P["E"]), P["alpha"], P["beta"]])
SIG = json.load(open(f"{RES}/exp1_fit.json"))["residual_sd_log"]
N, D, C, L = load_chinchilla(); k = epoch_keep(L)
lN, lD = np.log(N[k]), np.log(D[k])
MU = H.log_pred(TH, lN, lD)
INITS = [TH, TH + np.array([0.5, -0.5, 0.02, 0.02, -0.02]), TH + np.array([-0.5, 0.5, -0.02, -0.02, 0.02])]
CF = [5e26, 9.4e26]


def rep(seed):
    rng = np.random.default_rng(seed)
    y = MU + SIG * rng.standard_normal(len(MU))
    th = min((minimize(obj_base, x0, args=(lN, lD, y), method="BFGS", jac=True, options=OPT) for x0 in INITS),
             key=lambda r: r.fun).x
    return th


if __name__ == "__main__":
    t0 = time.time()
    with Pool(3) as pool:
        ths = np.array(pool.map(rep, range(25000, 26000)))
    cov = H.cov_theta(TH, lN, lD, np.arange(len(lN)), SIG, 0.0, estimator="gls")
    out = dict(sigma=SIG, n_rep=len(ths), sd_lnE_mc=float(ths[:, 2].std()), sd_lnE_CR=float(np.sqrt(cov[2, 2])),
               frac_E_hat_dev=float(np.mean(np.abs(ths[:, 2] - TH[2]) > 3 * np.sqrt(cov[2, 2]))), cells=[])
    z = norm.ppf(0.95)
    for cf in CF:
        s_cr = float(H.forecast_sd(TH, cov, cf)[0])
        lf_hat = np.array([np.log(H.Lstar(t, cf)) for t in ths])
        err = lf_hat - np.log(H.Lstar(TH, cf))
        row = dict(C=cf, s_CR=s_cr, fc_err_sd_mc=float(err.std()), fc_err_mean=float(err.mean()))
        for Ppen in [1, 5, 20, 50]:
            obs = np.log(H.Lstar(TH, cf / Ppen))  # noiseless frontier run with penalty P
            # oracle s: GLS (Cramer-Rao) delta-method SD at the true theta, known sigma; s_mc: the estimator's own MC SD
            rate = float(np.mean(obs - lf_hat > z * s_cr))
            s_mc = float(err.std())
            rate_mc = float(np.mean(obs - lf_hat > z * s_mc))
            row[f"P{Ppen}"] = dict(rate=rate, predicted=float(H.residual_power(TH, cf, s_cr, Ppen)) if Ppen > 1 else 0.05,
                                   rate_own_s=rate_mc,
                                   predicted_own_s=float(H.residual_power(TH, cf, s_mc, Ppen)) if Ppen > 1 else 0.05)
        out["cells"].append(row)
        print(json.dumps(row), flush=True)
    print({k: v for k, v in out.items() if k != "cells"}, f"{time.time()-t0:.0f}s")
    json.dump(out, open(f"{RES}/exp25_highs_mc.json", "w"), indent=2)
