"""Numerical checks of Propositions 2 and 3 (linear-Gaussian two-route reporter).

Prop 2: population least-squares weight on the internal route.
Prop 3: gradient descent from zero init when both routes are exact copies.
Outputs: results/theory_check.json
"""
import json, os
import numpy as np

OUT = os.path.join(os.path.dirname(__file__), "..", "results")
rng = np.random.default_rng(0)


def a_star(sig2, tau2, rho2):
    num = sig2 + rho2 + sig2 * rho2
    return num / (num + tau2 * (1 + rho2))


def mse_star(sig2, tau2, rho2):
    # residual variance of the optimal two-route report
    S = np.array([[1 + sig2 + tau2, 1.0], [1.0, 1 + rho2]])
    c = np.array([1 + sig2, 1.0])
    w = np.linalg.solve(S, c)
    return (1 + sig2) - c @ w


def mse_do_theory(sig2, tau2, rho2):
    S = np.array([[1 + sig2 + tau2, 1.0], [1.0, 1 + rho2]])
    a, b = np.linalg.solve(S, np.array([1 + sig2, 1.0]))
    return (1 - a) ** 2 * (1 + sig2) + a ** 2 * tau2 + b ** 2 * (1 + rho2)


def simulate(sig2, tau2, rho2, n=400_000):
    s = rng.standard_normal(n)
    z = s + np.sqrt(sig2) * rng.standard_normal(n)       # internal state = target
    zt = z + np.sqrt(tau2) * rng.standard_normal(n)      # what the reporter reads
    u = s + np.sqrt(rho2) * rng.standard_normal(n)       # input-derived self-model
    X = np.stack([zt, u], 1)
    w, *_ = np.linalg.lstsq(X, z, rcond=None)
    r2 = 1 - np.mean((X @ w - z) ** 2) / np.var(z)
    # interventional check: do(z := z') with z' an independent draw, input fixed
    zp = rng.permutation(z)
    ztp = zp + np.sqrt(tau2) * rng.standard_normal(n)
    rep = np.stack([ztp, u], 1) @ w
    slope = np.cov(rep, zp)[0, 1] / np.var(zp)           # causal slope of report on do(z)
    mse_do = np.mean((rep - zp) ** 2)                    # report error about the intervened state
    return dict(a_hat=float(w[0]), b_hat=float(w[1]), r2=float(r2), do_slope=float(slope),
                mse_do=float(mse_do))


rows = []
for sig2 in [0.0, 0.01, 0.1, 1.0]:
    for tau2 in [0.01, 0.1, 1.0]:
        for rho2 in [0.0, 0.01, 0.1, 1.0]:
            if sig2 == 0 and rho2 == 0:
                # exactly collinear target/input route: a*=0 by formula
                pass
            sim = simulate(sig2, tau2, rho2)
            rows.append(dict(sig2=sig2, tau2=tau2, rho2=rho2,
                             a_theory=float(a_star(sig2, tau2, rho2)),
                             r2_theory=float(1 - mse_star(sig2, tau2, rho2) / (1 + sig2)),
                             mse_do_theory=float(mse_do_theory(sig2, tau2, rho2)),
                             **sim))
max_err_a = max(abs(r["a_theory"] - r["a_hat"]) for r in rows)
max_err_do = max(abs(r["a_theory"] - r["do_slope"]) for r in rows)
max_err_r2 = max(abs(r["r2_theory"] - r["r2"]) for r in rows)
max_err_msedo = max(abs(r["mse_do_theory"] - r["mse_do"]) for r in rows)

# Prop 3: both routes exact (zt = alpha*s, u = beta*s, target s); GD from zero.
prop3 = []
n = 20000
s = rng.standard_normal(n)
for alpha, beta in [(1, 1), (0.3, 1), (3, 1), (0.1, 1), (10, 1), (1, 3)]:
    a = b = 0.0
    lr = 0.5 / (alpha ** 2 + beta ** 2)
    for _ in range(4000):
        err = a * alpha * s + b * beta * s - s
        a -= lr * np.mean(err * alpha * s)
        b -= lr * np.mean(err * beta * s)
    g = a * alpha                      # causal slope on do(internal state)
    prop3.append(dict(alpha=alpha, beta=beta, grounding_gd=float(g),
                      grounding_theory=alpha ** 2 / (alpha ** 2 + beta ** 2),
                      final_mse=float(np.mean((a * alpha * s + b * beta * s - s) ** 2))))

json.dump(dict(prop2=rows, prop2_max_abs_err_a=max_err_a, prop2_max_abs_err_do_slope=max_err_do,
               prop2_max_abs_err_r2=max_err_r2, prop2_max_abs_err_mse_do=max_err_msedo, prop3=prop3),
          open(os.path.join(OUT, "theory_check.json"), "w"), indent=1)
print("prop2 max |a_theory-a_hat| =", max_err_a, " do-slope err =", max_err_do, " r2 err =", max_err_r2, " mse_do err =", max_err_msedo)
for r in prop3:
    print(r)
# a few illustrative cells
for r in rows:
    if (r["sig2"], r["tau2"], r["rho2"]) in [(0.0, 0.1, 0.0), (0.0, 0.1, 0.01), (0.01, 0.1, 0.01), (0.1, 0.1, 0.1), (1.0, 0.1, 0.0), (0.0, 0.01, 0.01), (1.0, 1.0, 1.0)]:
        print({k: round(v, 4) for k, v in r.items()})
