"""Exp 28 (revision 4): how much of the public Chinchilla residual is noise, and Theorem 2 at that noise level.

Round-4 review, Major 1: Table 3b used the full residual SD (7.52e-3) as the sweep noise, but ~73% of the
residual variance is smooth misfit (Exp. 9).  Treating misfit as iid noise inflates Sigma and makes the bound
too pessimistic.  Here we
 (a) estimate the non-smooth ("rough") part of the residual in three ways:
       - richer model classes: Chinchilla form + a tensor-product polynomial in (log N, log D) of total degree
         k = 2..6 fitted to the Chinchilla residuals (ddof-corrected residual SD; AIC/BIC choice);
       - the nearest-neighbour difference estimator of Exp. 9 (re-read from its output);
 (b) recompute the exact two-point bound of Theorem 2 (code of Exp. 22) at the rough-noise levels;
 (c) recompute the Gadre et al. Table-1 band at the ddof-corrected in-sample noise (one residual dof).
"""
import json, time
import numpy as np
from numpy.polynomial import polynomial as Pl
import exp22_lecam_bound as X
from common import RES

t0 = time.time()
out = dict(richer_class={}, bound={}, gadre={})

# ---------------- (a) richer classes ----------------
th = X.TH
y = np.log(X._L[X._k])
r0 = y - X.mu_c(th)
n = len(r0)
u = (X.lN - X.lN.mean()) / X.lN.std(); v = (X.lD - X.lD.mean()) / X.lD.std()
print(f"(a) n={n}, Chinchilla-form residual SD (ddof=5) {np.sqrt(np.sum(r0**2)/(n-5)):.5f}")
for k in range(2, 7):
    cols = [u ** i * v ** j for i in range(k + 1) for j in range(k + 1 - i) if i + j >= 1]
    Z = np.column_stack([np.ones(n)] + cols)
    b, *_ = np.linalg.lstsq(Z, r0, rcond=None)
    rr = r0 - Z @ b
    p = 5 + Z.shape[1]
    sd = float(np.sqrt(np.sum(rr ** 2) / (n - p)))
    ll = -0.5 * n * np.log(np.sum(rr ** 2) / n)
    out["richer_class"][f"poly_deg{k}"] = dict(n_params=p, resid_sd_ddof=sd, AIC=float(-2 * ll + 2 * p),
                                               BIC=float(-2 * ll + p * np.log(n)),
                                               frac_var_noise=float(sd ** 2 / (np.sum(r0 ** 2) / (n - 5))))
    print(f"    + poly deg {k}: params {p:3d} resid SD {sd:.5f}  AIC {out['richer_class'][f'poly_deg{k}']['AIC']:.1f} "
          f"BIC {out['richer_class'][f'poly_deg{k}']['BIC']:.1f}")
ex9 = json.load(open(f"{RES}/exp9_real_inference.json"))["noise_decomposition"]
out["nn_rough_sd"] = ex9["rough_sd_nearest_neighbour"]; out["quantisation_sd"] = ex9["sd_quantisation_log"]
bic = min(out["richer_class"], key=lambda q: out["richer_class"][q]["BIC"])
out["bic_choice"] = bic
print(f"    nearest-neighbour rough SD (Exp. 9) {out['nn_rough_sd']:.5f}; BIC choice {bic} "
      f"SD {out['richer_class'][bic]['resid_sd_ddof']:.5f}")

# ---------------- (b) Theorem 2 at the rough-noise levels ----------------
levels = {"nn_rough": out["nn_rough_sd"], "bic_richer": out["richer_class"][bic]["resid_sd_ddof"]}
for nm, s in levels.items():
    X.NOISE[f"iid_{nm}"] = (s, 0.0)
CF = [1e25, 1e26, 5e26, 9.4e26, 1e28]

if __name__ == "__main__":
    from multiprocessing import Pool
    tasks = [(f"iid_{nm}", c) for nm in levels for c in CF]
    tb = [(ds, "table1_protocol", 0.0026 * np.sqrt(5 / 1)) for ds in ["c4_original", "rpj", "rw_original"]]
    with Pool(4) as pool:
        rb = pool.map_async(X.task_b, tb)
        for name, Cf, row in pool.map(X.task_a, tasks, chunksize=1):
            d = out["bound"].setdefault(name, dict(sigma=X.NOISE[name][0], rows={}))
            d["rows"][f"{Cf:.1e}"] = row
            d["sd_lnE_CR"] = row["sd_lnE_CR"]
        for ds, tag, sw, nn, Ct, res in rb.get():
            out["gadre"][ds] = dict(sigma=sw, **res)
    print("(c) Gadre band at ddof-corrected noise 0.0026*sqrt(5):",
          {k: [round(v["P_undetectable_below"], 3), round(v["P_undetectable_above"], 3)] for k, v in out["gadre"].items()})
    json.dump(out, open(f"{RES}/exp28_noise_calibrated_bound.json", "w"), indent=2)
    print("done", f"{time.time()-t0:.0f}s")
