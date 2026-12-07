"""Exp 29 (revision 4): floor-exponent confounding on one-recipe ladders (Theorem 3), and robustness of the
four-rung test to scale-dependent allocation (round-4 review, Major 2).

Ladder model (x = log10 C, u = x - mean(x), y = ln L, iid noise sigma on y):
    M1:  L(u) = E + 10^(a - g u - (d/2) u^2)     local exponent of the reducible loss = g + d u
    M0:  d = 0  (contains every E, every exponent, every constant compute penalty)
Theorem 3: at d = 0 the score for E is exactly (1/R0) rho(u) e^{kappa u}, kappa = g ln 10, while the scores
for (a, g, d) are rho(u) * (1, u, u^2) up to constants (rho = R/L).  Hence E and d are confounded up to the cubic
term of e^{kappa u}.  We check:
 (a) exact Fisher variance inflation phi = sd(d_hat | E free) / sd(d_hat | E known) against the leading-order
     closed forms phi ~ 3 ||u2_perp||/(kappa ||u3_perp||) (discrete) and 11.83/(kappa W) (continuous uniform);
     and the E-free resolution sd(d_hat) ~ 6 sigma / (ln10 kappa ||rho u3_perp||);
 (b) Monte Carlo of the M1 least-squares fit (sd of d_hat) against the Fisher prediction;
 (c) the floor-exponent equivalence: data with drift d are fitted by M0 with E raised by ~ -d R0 ln10 / kappa^2;
 (d) four-rung V under scale-dependent allocation (tokens-per-parameter ratio drifting along the ladder, or only
     the top rung over-trained) on the refit Chinchilla law: exact V and the size/power of the one-sided test;
 (e) unknown sigma: k-rung M0-vs-M1 F test (k-4 residual dof), size and power by Monte Carlo.
"""
import json, time
import numpy as np
from scipy.optimize import least_squares
from scipy.stats import norm, f as fdist
from common import RES
import horizon as H

t0 = time.time()
rng = np.random.default_rng(29)
P = json.load(open(f"{RES}/exp1_fit.json"))["fit240"]
TH = np.array([np.log(P["A"]), np.log(P["B"]), np.log(P["E"]), P["alpha"], P["beta"]])
A, B, E0, AL, BE = P["A"], P["B"], P["E"], P["alpha"], P["beta"]
GAM = H.gam(TH); LN10 = np.log(10); Z = norm.ppf(0.95)
out = {}


def jac(E, a, g, u, d=0.0):
    R = 10 ** (a - g * u - 0.5 * d * u ** 2); L = E + R; rho = R / L
    return np.column_stack([1 / L, LN10 * rho, -LN10 * rho * u, -0.5 * LN10 * rho * u ** 2]), L, rho


def sd_d(J, sigma, E_known=False):
    Jx = J[:, 1:] if E_known else J
    return sigma * np.sqrt(np.linalg.inv(Jx.T @ Jx)[-1, -1])


def perp(v, basis, w):
    Bm = np.column_stack(basis) * w[:, None]; vv = v * w
    c, *_ = np.linalg.lstsq(Bm, vv, rcond=None)
    return vv - Bm @ c


def leading(u, rho, kappa, sigma):
    one = np.ones_like(u)
    p2 = perp(u ** 2, [one, u], rho); p3 = perp(u ** 3, [one, u, u ** 2], rho)
    phi = 3 * np.linalg.norm(p2) / (kappa * np.linalg.norm(p3))
    sdd = 6 * sigma / (LN10 * kappa * np.linalg.norm(p3))
    return phi, sdd


def chin_ladder(Ctop, k, W):
    C = Ctop * 10 ** np.linspace(-W, 0, k)
    L = H.Lstar(TH, C); R = L - E0
    x = np.log10(C); u = x - x.mean()
    a = float(np.log10(R[0]) + GAM * u[0])
    return u, a, L


# ---------------- (a) exact vs leading order ----------------
print("(a) Theorem 3: variance inflation of d_hat from leaving E free (exact Fisher vs leading order)")
rows = []
for Ctop in [1e22, 5e26]:
    for k in [4, 6, 12]:
        for W in [1.0, 2.0, 3.0, 4.0, 6.0]:
            u, a, L = chin_ladder(Ctop, k, W)
            J, Lm, rho = jac(E0, a, GAM, u)
            assert np.allclose(Lm, L, rtol=1e-10)
            sig = 1e-4
            sfree, sknown = sd_d(J, sig), sd_d(J, sig, True)
            phi_lo, sdd_lo = leading(u, rho, GAM * LN10, sig)
            r = dict(Ctop=Ctop, k=k, W=W, rho_top=float(rho[-1]), rho_bottom=float(rho[0]), phi_exact=float(sfree / sknown),
                     phi_leading=float(phi_lo), phi_uniform_formula=float(11.83 / (GAM * LN10 * W)),
                     sd_d_Efree_sig1e4=float(sfree), sd_d_leading_sig1e4=float(sdd_lo), sd_d_Eknown_sig1e4=float(sknown))
            rows.append(r)
            print(f"  Ctop={Ctop:.0e} k={k:2d} W={W:.0f}: rho {rho[0]:.3f}->{rho[-1]:.3f}  phi exact {r['phi_exact']:7.2f} "
                  f"leading {phi_lo:7.2f} uniform {r['phi_uniform_formula']:6.2f} | sd(d) E free {sfree:.2e} "
                  f"(leading {sdd_lo:.2e}), E known {sknown:.2e}  [sigma=1e-4]")
out["a_inflation"] = rows
# dependence on gamma at fixed design (constant rho for clarity)
rows = []
for g in [0.05, 0.1, 0.18, 0.3, 0.5]:
    for W in [2.0, 3.0]:
        u = np.linspace(-W / 2, W / 2, 12)
        # choose a so that rho at centre is 0.1 with E = 2
        Ec = 2.0; a = np.log10(Ec * 0.1 / 0.9)
        J, Lm, rho = jac(Ec, a, g, u)
        phi = sd_d(J, 1.0) / sd_d(J, 1.0, True)
        rows.append(dict(gamma=g, W=W, phi_exact=float(phi), phi_uniform_formula=float(11.83 / (g * LN10 * W))))
        print(f"  gamma={g:.2f} W={W:.0f} k=12 rho_mid=0.1: phi exact {phi:7.2f}, 11.83/(kappa W) = {11.83/(g*LN10*W):7.2f}")
out["a_gamma"] = rows

# ---------------- (b) Monte Carlo of the M1 fit ----------------
from horizon import ladder_model as model, fit_ladder as fitM


# ---------------- (c) equivalence ----------------
print("(c) floor-exponent equivalence: fit M0 (d=0) to noiseless data with drift d")
rows = []
for Ctop, W in [(1e22, 3.0), (5e26, 3.0)]:
    u, a, L = chin_ladder(Ctop, 12, W)
    R0 = 10 ** a; kap = GAM * LN10
    for d in [-0.005, -0.01, -0.02]:
        y = model([E0, a, GAM, d], u)
        f0 = fitM(u, y, [E0, a, GAM], False)
        dE_pred = -d * R0 * LN10 / kap ** 2
        res = y - model(f0.x, u, False)
        rows.append(dict(Ctop=Ctop, W=W, d=d, R0=float(R0), dE_fit=float(f0.x[0] - E0), dE_pred=float(dE_pred),
                         max_abs_resid=float(np.abs(res).max()), gamma_fit=float(f0.x[2]),
                         max_abs_drift_effect=float(np.abs(y - np.log(E0 + 10 ** (a - GAM * u))).max())))
        print(f"  Ctop={Ctop:.0e} d={d:+.3f}/dec: E raised by {f0.x[0]-E0:+.4f} (pred {dE_pred:+.4f}; R0={R0:.4f}), "
              f"max |resid| after refit {np.abs(res).max():.2e} vs drift effect {rows[-1]['max_abs_drift_effect']:.2e}")
out["c_equivalence"] = rows

# ---------------- (d) four-rung V under allocation drift ----------------
def L_alloc(C, M, brk=0.0, Cb=None):
    N = np.sqrt(C / (6 * M)); D = M * N
    R = A * N ** -AL + B * D ** -BE
    if brk:
        R = R * np.where(C >= Cb, (C / Cb) ** brk, 1.0)
    return E0 + R


def Vsd(L):
    g = -np.diff(L)
    V = np.log(g[0]) + np.log(g[2]) - 2 * np.log(g[1])
    dV = np.array([1 / g[0], -1 / g[0] - 2 / g[1], 2 / g[1] + 1 / g[2], -1 / g[2]])
    return V, np.sqrt(np.sum((L * dV) ** 2))


print("(d) four-rung V under scale-dependent allocation, C_top = 5e26 (rungs 5e23..5e26)")
Ctop = 5e26; C = Ctop * 10.0 ** np.arange(-3, 1)
_, _, Nopt, Dopt = H.frontier_parts(TH, C)
Mopt = Dopt / Nopt
scen = {}
for M in [20, 100, 1000]:
    scen[f"fixed M={M}"] = np.full(4, float(M))
scen["compute-optimal (refit)"] = Mopt
for Mt in [100, 200, 600]:
    scen[f"drift 20->{Mt}"] = 20 * (Mt / 20) ** np.linspace(0, 1, 4)
for f in [2, 5]:
    m = Mopt.copy(); m[-1] *= f; scen[f"top rung over-trained {f}x"] = m
rows = {}
for nm, M in scen.items():
    L = L_alloc(C, M)
    V, sdv = Vsd(L)
    r = dict(M=[float(x) for x in M], V=float(V))
    for sig in [1e-4, 3e-4]:
        r[f"size_{sig:g}"] = float(1 - norm.cdf(Z - V / (sdv * sig)))
        # power against the Table-6 50%-power break (delta at the second rung) under this allocation
        dl = {1e-4: 0.0060, 3e-4: 0.018}[sig]
        Lb = L_alloc(C, M, brk=dl, Cb=C[1]); Vb, sdb = Vsd(Lb)
        r[f"power_at_table6_delta50_{sig:g}"] = float(1 - norm.cdf(Z - Vb / (sdb * sig)))
    rows[nm] = r
    print(f"  {nm:28s} M={np.round(M,1)}  V={V:+.5f}  size(1e-4)={r['size_0.0001']:.3f} size(3e-4)={r['size_0.0003']:.3f} "
          f"power@delta50: {r['power_at_table6_delta50_0.0001']:.3f} / {r['power_at_table6_delta50_0.0003']:.3f}")
out["d_allocation"] = rows

# ---------------- (b)+(e) Monte Carlo of drift estimates and tests (global E-profile fits) ----------------
def mc_task(args):
    Ctop, k, sig, dmult, nrep, seed = args
    rg = np.random.default_rng(seed)
    u, a, L = chin_ladder(Ctop, k, 3.0)
    J, _, rho = jac(E0, a, GAM, u)
    sdF = sd_d(J, sig)
    d = -dmult * sdF
    mu = model([E0, a, GAM, d], u)
    dh, LR, F = [], [], []
    for rep in range(nrep):
        y = mu + sig * rg.standard_normal(k)
        f1 = fitM(u, y, None, True); f0 = fitM(u, y, None, False)
        dh.append(f1.x[3]); LR.append(max(2 * f0.cost - 2 * f1.cost, 0.0) / sig ** 2)
        F.append(max(2 * f0.cost - 2 * f1.cost, 0.0) / (2 * f1.cost / (k - 4)) if k > 4 else np.nan)
    return dict(Ctop=Ctop, k=k, sigma=sig, d=float(d), d_over_sdF=dmult, sd_fisher=float(sdF), d_hat=[float(x) for x in dh],
                LR=[float(x) for x in LR], F=[float(x) for x in F])


if __name__ == "__main__":
    from multiprocessing import Pool
    from scipy.stats import chi2
    cfg = [(1e22, 6, 1e-3), (1e22, 12, 1e-3), (1e22, 12, 3e-4), (5e26, 6, 1e-4), (5e26, 12, 1e-4), (5e26, 12, 3e-5)]
    tasks = [(c, k, s, dm, 400, 1000 + 10 * i + j) for i, (c, k, s) in enumerate(cfg) for j, dm in enumerate([0.0, 2.0])]
    with Pool(4) as pool:
        res = pool.map(mc_task, tasks, chunksize=1)
    print("(b) Monte Carlo of the global least-squares drift estimate (E free) and of tests of d = 0; W = 3 decades")
    rows = []
    for r in res:
        dh = np.array(r["d_hat"]); LR = np.array(r["LR"]); F = np.array(r["F"]); sdF = r["sd_fisher"]
        row = {k_: v for k_, v in r.items() if k_ not in ("d_hat", "LR", "F")}
        row.update(mean_dhat=float(dh.mean()), median_dhat=float(np.median(dh)), sd_dhat=float(dh.std()),
                   frac_dhat_neg=float(np.mean(dh < 0)),
                   wald_false_or_true_slowdown_rate=float(np.mean(dh / sdF < -norm.ppf(0.95))),
                   LR_chi2_reject=float(np.mean(LR > chi2.ppf(0.95, 1))),
                   F_reject=float(np.mean(F > fdist.ppf(0.95, 1, r["k"] - 4))),
                   LR_q95=float(np.quantile(LR, 0.95)))
        rows.append(row)
    # size-adjusted LR power: use the null 95% quantile of the matching configuration
    for i in range(0, len(rows), 2):
        q = rows[i]["LR_q95"]; alt = res[i + 1]
        rows[i + 1]["LR_size_adjusted_power"] = float(np.mean(np.array(alt["LR"]) > q))
        rows[i + 1]["known_sigma_wald_two_sided_power"] = float(norm.cdf(2.0 - norm.ppf(0.975)) + norm.cdf(-2.0 - norm.ppf(0.975)))
    for row in rows:
        print(f"  Ctop={row['Ctop']:.0e} k={row['k']:2d} sigma={row['sigma']:.0e} d={row['d']:+.4f} ({row['d_over_sdF']:.0f} Fisher sd={row['sd_fisher']:.4f}): "
              f"median d_hat {row['median_dhat']:+.4f} mean {row['mean_dhat']:+.4f} sd {row['sd_dhat']:.4f} P(d_hat<0) {row['frac_dhat_neg']:.2f} | "
              f"Wald 'slowdown' rate {row['wald_false_or_true_slowdown_rate']:.3f}  LR-chi2 reject {row['LR_chi2_reject']:.3f}  "
              f"F reject {row['F_reject']:.3f}" + (f"  size-adj LR power {row['LR_size_adjusted_power']:.3f}" if 'LR_size_adjusted_power' in row else ""))
    out["b_mc"] = rows
    json.dump(out, open(f"{RES}/exp29_floor_exponent.json", "w"), indent=2)
    print("done", f"{time.time()-t0:.0f}s")
