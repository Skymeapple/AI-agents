"""Exp 22 (revision 3): an exact, test-free (Le Cam two-point) bound on what ANY analysis of a sweep plus a
perfectly measured frontier run can resolve (Theorem 2 in the paper).

Model: sweep log-losses y ~ N(mu(theta), Sigma) with known Sigma (iid sigma_w plus a shared offset sigma_b per
group).  A frontier run at compute C is observed WITHOUT noise.  H0: penalty P = 1.  H1: penalty P > 1 relative
to the true law.  If theta1 satisfies ln L*_theta1(C/P) = ln L*_theta0(C), the frontier observation has the same
distribution under (theta0, P=1) and (theta1, P), and the sweep distributions differ by the Mahalanobis distance
d(theta0, theta1).  By Neyman-Pearson, every level-a test has power <= Phi(d - z_{1-a}) at (theta1, P).
We minimise d over theta1 (exact non-linear model, SLSQP, multi-start) and report the largest penalty that NO
level-5% test can detect with power above 50% (80%), i.e. the best possible resolvable effective compute
C_res^any(C) = C / P_any(C), and compare it with the local (linearised, Cramer-Rao) prediction of Theorem 1
with s = s_CR(C), and with the bootstrap numbers of Exp. 16.

Parts:
 (a) public Chinchilla design (240 runs, refit law as theta0) under three noise models;
 (b) Gadre et al. Table-1 design (5 runs, their Eq. 4 fitted in Exp. 21), target the 6.9B M=20 run:
     two-sided undetectable penalty interval at sigma in {1e-3, 2.6e-3};
 (c) the same for the 31-32 small Gadre runs under Eq. 4.
"""
import json, time, csv
import numpy as np
from scipy.optimize import minimize, brentq
from scipy.stats import norm
from common import RES, ROOT, load_chinchilla, epoch_keep
import horizon as H

t0 = time.time()
ZA = norm.ppf(0.95)


class Problem:
    def __init__(self, mu, logf, th0, Sigma):
        self.mu, self.logf, self.th0 = mu, logf, np.asarray(th0, float)
        self.Si = np.linalg.inv(Sigma)
        self.m0 = mu(self.th0)

    def d2(self, th):
        r = self.mu(th) - self.m0
        return float(r @ self.Si @ r)

    def dmin(self, Ce, target, starts=None):
        """min_theta d(theta0, theta) s.t. logf(theta, Ce) = target."""
        cons = dict(type="eq", fun=lambda th: self.logf(th, Ce) - target)
        best = None
        rng = np.random.default_rng(0)
        x0s = [self.th0] + [self.th0 + 0.02 * rng.standard_normal(len(self.th0)) * np.maximum(np.abs(self.th0), 0.1)
                            for _ in range(3)] + (starts or [])
        for x0 in x0s:
            r = minimize(self.d2, x0, method="SLSQP", constraints=[cons], options=dict(maxiter=500, ftol=1e-14))
            if abs(self.logf(r.x, Ce) - target) < 1e-7 and (best is None or r.fun < best.fun):
                best = r
        return (np.sqrt(max(best.fun, 0.0)), best.x) if best is not None else (np.inf, None)


def undetectable_penalty(pb, C, zt, side=+1, Pmax=None):
    """Largest P (side=+1: P>1; side=-1: 1/P for P<1) such that d_min <= zt (no level-5% test reaches the
    power Phi(zt - z_a))."""
    target = pb.logf(pb.th0, C)
    if Pmax is None:
        Pmax = max(1e8, C / 1e19) if side > 0 else 1e8
    f = lambda lp: pb.dmin(C * np.exp(-side * lp), target)[0] - zt
    hi = np.log(Pmax)
    if f(hi) < 0:
        return np.inf
    return float(np.exp(brentq(f, 1e-6, hi, xtol=1e-4)))


# ---------------- (a) Chinchilla setup (module level so worker processes share it) ----------------
_P = json.load(open(f"{RES}/exp1_fit.json"))["fit240"]
TH = np.array([np.log(_P["A"]), np.log(_P["B"]), np.log(_P["E"]), _P["alpha"], _P["beta"]])
_N, _D, _C, _L = load_chinchilla(); _k = epoch_keep(_L)
lN, lD, lC = np.log(_N[_k]), np.log(_D[_k]), np.log10(_C[_k])
grp = np.unique(np.round(lC, 1), return_inverse=True)[1]
ZM = (grp[:, None] == np.unique(grp)[None, :]).astype(float)
NOISE = {"iid_7.5e-3": (7.52e-3, 0.0), "bins_7.5e-3+3.9e-4": (7.5e-3, 3.9e-4), "iid_3e-3": (3e-3, 0.0),
         "iid_1e-3": (1e-3, 0.0)}
CF = [1e22, 1e24, 1e25, 1e26, 5e26, 9.4e26, 1e28, 1e30]


def mu_c(th):
    return H.log_pred(th, lN, lD)


def logf_c(th, c):
    return float(np.log(H.Lstar(th, c)))


def task_a(args):
    name, Cf = args
    sw, sb = NOISE[name]
    Sig = sw ** 2 * np.eye(len(lN)) + sb ** 2 * ZM @ ZM.T
    pb = Problem(mu_c, logf_c, TH, Sig)
    cov = H.cov_theta(TH, lN, lD, grp, sw, sb, estimator="gls")  # Cramer-Rao
    s_cr = float(H.forecast_sd(TH, cov, Cf)[0])
    row = dict(s_CR=s_cr, P_thm1_CR_50=float(H.p_min(TH, Cf, s_cr)), P_thm1_CR_80=float(H.p_min(TH, Cf, s_cr, power=0.8)),
               sd_lnE_CR=float(np.sqrt(cov[2, 2])))
    for pw in [0.5, 0.8]:
        Pany = undetectable_penalty(pb, Cf, ZA + norm.ppf(pw))
        row[f"P_any_{int(pw*100)}"] = Pany
        row[f"Cres_any_{int(pw*100)}"] = Cf / Pany
    print(f"(a) {name} C={Cf:.1e} s_CR={s_cr:.4f} P_any50={row['P_any_50']:.3g} (Thm1-CR {row['P_thm1_CR_50']:.3g}) "
          f"P_any80={row['P_any_80']:.3g} (Thm1-CR {row['P_thm1_CR_80']:.3g}) Cres50={row['Cres_any_50']:.3g} "
          f"[{time.time()-t0:.0f}s]", flush=True)
    return name, Cf, row


def task_b(args):
    ds, tag, sw = args
    from exp21_gadre_own_law import FITSET, BIG
    ex21 = json.load(open(f"{RES}/exp21_gadre_own_law.json"))
    rows_g = list(csv.DictReader(open(f"{ROOT}/data/gadre2024/models.csv")))
    R = [r for r in rows_g if r["dataset"] == ds]
    tgt = [r for r in R if r["model"] == "open_lm_7b"][0]
    Ct, Mt = 6 * float(tgt["params"]) * float(tgt["tokens"]), 20 * float(tgt["multiplier"])
    sel = ([r for r in R if (r["model"], float(r["multiplier"])) in FITSET] if tag == "table1_protocol"
           else [r for r in R if r["model"] not in BIG])
    f = ex21[ds][tag]
    th0 = np.array([np.log(f["E"]), np.log(f["a"]), np.log(f["b"]), f["eta"]])
    Cs = np.array([6 * float(r["params"]) * float(r["tokens"]) for r in sel])
    Ms = np.array([20 * float(r["multiplier"]) for r in sel])

    def mu_g(th):
        E, a, b, eta = np.exp(th[0]), np.exp(th[1]), np.exp(th[2]), th[3]
        return np.log(E + (a * Ms ** eta + b * Ms ** -eta) * Cs ** -eta)

    def logf_g(th, c):
        E, a, b, eta = np.exp(th[0]), np.exp(th[1]), np.exp(th[2]), th[3]
        return float(np.log(E + (a * Mt ** eta + b * Mt ** -eta) * c ** -eta))

    pb = Problem(mu_g, logf_g, th0, sw ** 2 * np.eye(len(Cs)))
    up = undetectable_penalty(pb, Ct, ZA, +1)
    dn = undetectable_penalty(pb, Ct, ZA, -1)
    print(f"(b) {ds} {tag} n={len(sel)} sigma={sw:g}: no level-5% test has power>50% for P in [{1/dn:.3g}, {up:.3g}] "
          f"[{time.time()-t0:.0f}s]", flush=True)
    return ds, tag, sw, len(sel), Ct, dict(P_undetectable_above=up, P_undetectable_below=1 / dn)


if __name__ == "__main__":
    from multiprocessing import Pool
    out = dict(a_chinchilla={k: dict(sigma_w=v[0], sigma_b=v[1], rows={}) for k, v in NOISE.items()}, b_gadre={})
    tb = [(ds, tag, sw) for ds in ["c4_original", "rpj", "rw_original"] for tag in ["table1_protocol", "all_small_runs"]
          for sw in [1e-3, 2.6e-3]]
    ta = [(n, c) for n in NOISE for c in CF]
    with Pool(4) as pool:
        rb = pool.map_async(task_b, tb)
        ra = pool.map_async(task_a, ta, chunksize=1)
        for name, Cf, row in ra.get():
            out["a_chinchilla"][name]["rows"][f"{Cf:.1e}"] = row
            out["a_chinchilla"][name]["sd_lnE_CR"] = row["sd_lnE_CR"]
        for ds, tag, sw, n, Ct, res in rb.get():
            d = out["b_gadre"].setdefault(f"{ds}:{tag}", dict(n=n, target="open_lm_7b M=20", C=Ct, res={}))
            d["res"][f"sigma_{sw:g}"] = res
    json.dump(out, open(f"{RES}/exp22_lecam.json", "w"), indent=2)
    print("done", f"{time.time()-t0:.0f}s")
