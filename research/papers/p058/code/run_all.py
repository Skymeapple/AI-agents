"""Runs every experiment in the paper and writes results/ (JSON, CSV, PNG).
Usage: python code/run_all.py   (from the paper directory; ~1-3 min on one core)
"""
import csv
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import model as m  # noqa: E402

import matplotlib  # noqa: E402
matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

OUT = os.path.join(os.path.dirname(__file__), "..", "results")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(20261206)
LAM_TK = 2.25  # sourced: median loss-aversion estimate, Tversky & Kahneman (1992)
summary = {}


def dump(name, obj):
    with open(os.path.join(OUT, name), "w") as fh:
        json.dump(obj, fh, indent=2)


# ------------------------------------------------- E1: verify Proposition 2
def draw_binary(n):
    pi = rng.uniform(0.02, 0.98, n)
    L = rng.uniform(1, 10, n)
    C = rng.uniform(0.02, 1.0, n) * L
    S = rng.uniform(0.2, 10, n)
    eta = rng.uniform(0.1, 2, n)
    lam = rng.uniform(1.0, 4.0, n)
    tau = rng.uniform(0, 1, n)
    return pi, L, C, S, eta, lam, tau


N1 = 5000
P = draw_binary(N1)
base_grid = np.linspace(0, 1, 401)
max_err, flag_agree, bang = 0.0, 0, 0
for i in range(N1):
    pi, L, C, S, eta, lam, tau = (x[i] for x in P)
    grid = np.unique(np.concatenate([base_grid, [pi, C / L]]))
    fv = m.binary_f(grid, pi, L, C, S, eta, lam, tau)
    v_lp, w = m.concavify_1d(fv, grid, pi)
    v_an, disc = m.binary_analytic(pi, L, C, S, eta, lam, tau)
    max_err = max(max_err, abs(v_lp - v_an) / max(1.0, abs(v_an)))
    sup = grid[w > 1e-9]
    lp_disc = bool(np.all((sup < 1e-9) | (sup > 1 - 1e-9))) and len(sup) == 2
    lp_none = len(sup) == 1 and abs(sup[0] - pi) < 1e-9
    bang += int(lp_disc or lp_none)
    flag_agree += int(lp_disc == disc) if (lp_disc or lp_none) else 0
summary["E1_binary_verification"] = {
    "n_random_problems": N1,
    "max_relative_value_gap_LP_vs_closed_form": max_err,
    "share_LP_solution_bang_bang": bang / N1,
    "share_disclosure_decision_agrees": flag_agree / N1,
}
print("E1", summary["E1_binary_verification"])


# ------------------------------------- E2: illustrative scenarios (assumed)
# All parameters below are ASSUMED illustrations except lam (sourced).
scenarios = [
    # name, pi, L, C, S, eta
    ("Bug in user's code before deploy", 0.30, 10.0, 1.0, 2.0, 1.0),
    ("Flaw in startup plan, can still pivot", 0.40, 10.0, 3.0, 6.0, 1.0),
    ("Weak passage in a novel draft", 0.50, 2.0, 0.8, 4.0, 1.0),
    ("Mild health risk; screening is cheap", 0.10, 20.0, 0.5, 10.0, 1.0),
    ("Pet death was preventable (no action left)", 0.50, 0.0, 0.0, 10.0, 1.0),
    ("Prognosis question; no treatment changes", 0.50, 0.0, 0.0, 20.0, 1.0),
]
rows = []
for name, pi, L, C, S, eta in scenarios:
    voi = m.binary_voi(pi, L, C)
    k0 = m.binary_kappa(S, eta, LAM_TK, 0.0)
    cost0 = k0 * pi * (1 - pi)
    tau_star = max(0.0, 1.0 - voi / cost0) if cost0 > 0 else 0.0
    rows.append({"scenario": name, "pi": pi, "L": L, "C": C, "S": S, "eta": eta,
                 "VOI": round(voi, 4), "emotional_cost_at_tau0": round(cost0, 4),
                 "ratio_VOI_to_cost": round(voi / cost0, 4) if cost0 else None,
                 "min_tact_for_full_disclosure": round(tau_star, 4),
                 "disclose_at_tau_0.5": bool(voi >= cost0 * 0.5)})
with open(os.path.join(OUT, "E2_scenarios.csv"), "w", newline="") as fh:
    wr = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
    wr.writeheader()
    wr.writerows(rows)
summary["E2_scenarios"] = rows
print("E2", *rows, sep="\n  ")


# ------------------------------- E3: proxy reward (sycophancy) and tact
# Trained policy maximises E[V] + rho * E[N]; welfare uses rho = 1.
N3 = 20000
P3 = draw_binary(N3)
pi, L, C, S, eta, lam, _ = P3
voi = np.array([m.binary_voi(*a) for a in zip(pi, L, C)])
k0 = S * eta * (lam - 1.0)
taus = np.linspace(0, 1, 21)
rhos = [1.5, 2.0, 3.0]
e3 = {"taus": taus.tolist(), "rhos": rhos, "underdisclose_share": {}, "loss_over_meanVOI": {},
      "bound_violations": 0}
for rho in rhos:
    us, ls = [], []
    for tau in taus:
        cost = k0 * (1 - tau) * pi * (1 - pi)
        welfare_disc = voi >= cost
        trained_disc = voi >= rho * cost
        under = welfare_disc & ~trained_disc
        loss = np.where(under, voi - cost, 0.0)
        bound = (rho - 1) * cost
        e3["bound_violations"] += int(np.sum(loss > bound + 1e-12))
        us.append(float(under.mean()))
        ls.append(float(loss.mean() / voi.mean()))
    e3["underdisclose_share"][str(rho)] = us
    e3["loss_over_meanVOI"][str(rho)] = ls
summary["E3_sycophancy"] = {
    "n_problems": N3,
    "bound_violations": e3["bound_violations"],
    **{f"underdisclose_share_rho{r}_tau0": e3["underdisclose_share"][str(r)][0] for r in rhos},
    **{f"underdisclose_share_rho{r}_tau0.5": e3["underdisclose_share"][str(r)][10] for r in rhos},
    **{f"underdisclose_share_rho{r}_tau0.9": e3["underdisclose_share"][str(r)][18] for r in rhos},
    **{f"loss_over_meanVOI_rho{r}_tau0": e3["loss_over_meanVOI"][str(r)][0] for r in rhos},
    **{f"loss_over_meanVOI_rho{r}_tau0.5": e3["loss_over_meanVOI"][str(r)][10] for r in rhos},
    **{f"loss_over_meanVOI_rho{r}_tau0.9": e3["loss_over_meanVOI"][str(r)][18] for r in rhos},
}
dump("E3_sycophancy_curves.json", e3)

# E3b: robustness of the shape of the average-loss curve (rho = 2) to the
# (assumed) distribution of decision problems.
alt = {"S_low(0.2-2)": (0.2, 2.0), "S_mid(1-5)": (1.0, 5.0), "S_high(5-20)": (5.0, 20.0)}
e3b = {}
for nm, (lo, hi) in alt.items():
    Sx = rng.uniform(lo, hi, N3)
    kx = Sx * eta * (lam - 1.0)
    curve = []
    for tau in taus:
        cost = kx * (1 - tau) * pi * (1 - pi)
        loss = np.where((voi >= cost) & (voi < 2.0 * cost), voi - cost, 0.0)
        curve.append(float(loss.mean() / voi.mean()))
    i = int(np.argmax(curve))
    e3b[nm] = {"loss_tau0": curve[0], "peak_loss": curve[i], "peak_tau": float(taus[i]),
               "loss_tau0.9": curve[18], "curve": curve}
dump("E3b_sycophancy_robustness.json", e3b)
summary["E3b_sycophancy_robustness"] = {k: {kk: vv for kk, vv in v.items() if kk != "curve"}
                                        for k, v in e3b.items()}
print("E3b", summary["E3b_sycophancy_robustness"])
print("E3", summary["E3_sycophancy"])


# ------------------------- E4: heterogeneous users; value of asking first
# Emotional sensitivity multiplier z_i ~ lognormal(0, sigma), mean-normalised.
N4u = 2000
e4 = {"taus": taus.tolist(), "sigmas": [0.5, 1.0, 1.5], "value_of_asking_over_meanVOI": {},
      "share_users_policy_wrong_uniform": {}}
sub = slice(0, 4000)
pi4, voi4, k04 = pi[sub], voi[sub], k0[sub]
for sigma in e4["sigmas"]:
    z = rng.lognormal(-sigma ** 2 / 2, sigma, N4u)  # E[z] = 1
    va, wrong = [], []
    for tau in taus:
        cost = (k04 * (1 - tau) * pi4 * (1 - pi4))[:, None] * z[None, :]
        g = voi4[:, None] - cost  # gain from disclosing to user i
        personalised = np.maximum(g, 0).mean(axis=1)
        uniform = np.maximum(g.mean(axis=1), 0)  # one policy, set on mean
        va.append(float((personalised - uniform).mean() / voi4.mean()))
        udisc = (g.mean(axis=1) >= 0)[:, None]
        wrong.append(float(((g >= 0) != udisc).mean()))
    e4["value_of_asking_over_meanVOI"][str(sigma)] = va
    e4["share_users_policy_wrong_uniform"][str(sigma)] = wrong
dump("E4_heterogeneity_curves.json", e4)
summary["E4_heterogeneity"] = {
    f"sigma{s}": {"value_of_asking_tau0": e4["value_of_asking_over_meanVOI"][str(s)][0],
                  "value_of_asking_tau0.5": e4["value_of_asking_over_meanVOI"][str(s)][10],
                  "value_of_asking_tau0.9": e4["value_of_asking_over_meanVOI"][str(s)][18],
                  "wrong_share_tau0": e4["share_users_policy_wrong_uniform"][str(s)][0],
                  "wrong_share_tau0.9": e4["share_users_policy_wrong_uniform"][str(s)][18]}
    for s in e4["sigmas"]}
print("E4", summary["E4_heterogeneity"])


# --------------------------------------- E5: three-state triage example
# States: none / minor / serious problem. Actions: nothing / light fix / major fix.
prior = np.array([0.6, 0.3, 0.1])           # assumed
U = np.array([[0.0, -1.0, -10.0],           # do nothing (assumed losses)
              [-0.3, -0.3, -10.3],          # light fix: cost 0.3, fixes minor only
              [-2.0, -2.0, -2.0]])          # major fix: cost 2, fixes both
b = np.array([0.0, 1.0, 4.0])               # emotional badness (assumed)
grid = m.simplex_grid(3, 60)
tau3 = np.linspace(0, 1, 21)
eta_list = [1.0, 2.0, 4.0]
e5 = {"taus": tau3.tolist(), "prior": prior.tolist(), "U": U.tolist(), "b": b.tolist(), "runs": {}}
for eta in eta_list:
    rec = []
    for tau in tau3:
        fv = m.finite_f(grid, prior, U, b, eta, LAM_TK, tau)
        disp = np.maximum(grid @ b - prior @ b, 0.0)
        val, sup, w = m.optimal_policy(grid, fv, prior, tie_break=disp)
        M, mi, ident = m.policy_stats(sup, w, prior, b)
        rec.append({"tau": float(tau), "welfare": float(val), "M": M, "MI_bits": mi,
                    "P_identify_none": ident[0], "P_identify_minor": ident[1],
                    "P_identify_serious": ident[2],
                    "support": np.round(sup, 4).tolist(), "weights": np.round(w, 4).tolist()})
    e5["runs"][str(eta)] = rec
dump("E5_triage.json", e5)
H = float(-(prior * np.log2(prior)).sum())
summary["E5_triage"] = {"prior_entropy_bits": H, "welfare_no_disclosure": float((U @ prior).max())}
for eta in eta_list:
    r = e5["runs"][str(eta)]
    summary["E5_triage"][f"eta{eta}"] = {
        f"tau{t['tau']:.2f}": {"MI": round(t["MI_bits"], 4), "Pid_minor": round(t["P_identify_minor"], 4),
                               "Pid_serious": round(t["P_identify_serious"], 4),
                               "messages": [[s_, w_] for s_, w_ in zip(t["support"], t["weights"]) if w_ > 1e-3]}
        for t in r if round(t["tau"], 2) in (0.0, 0.25, 0.5, 0.75, 1.0)}
for eta in eta_list:
    for t in e5["runs"][str(eta)]:
        print(f"E5 eta={eta} tau={t['tau']:.2f} W={t['welfare']:.4f} MI={t['MI_bits']:.4f} "
              f"id=({t['P_identify_none']:.3f},{t['P_identify_minor']:.3f},{t['P_identify_serious']:.3f})")


# ------------- E6: monotonicity of optimal dispersion in tact (Prop. 3)
N6 = 150
grid6 = m.simplex_grid(3, 30)
viol, max_drop, nondeg = 0, 0.0, 0
for j in range(N6):
    pr = rng.dirichlet([1, 1, 1])
    Uj = -rng.uniform(0, 10, (3, 3))
    bj = np.sort(rng.uniform(0, 5, 3))
    etaj, lamj = rng.uniform(0.2, 3), rng.uniform(1.2, 4)
    prev = -1.0
    Ms = []
    for tau in np.linspace(0, 1, 11):
        fv = m.finite_f(grid6, pr, Uj, bj, etaj, lamj, tau)
        disp = np.maximum(grid6 @ bj - pr @ bj, 0.0)
        _, sup, w = m.optimal_policy(grid6, fv, pr, tie_break=disp)
        Mv = float(w @ np.maximum(sup @ bj - pr @ bj, 0.0))
        Ms.append(Mv)
        if Mv < prev - 1e-6:
            viol += 1
            max_drop = max(max_drop, prev - Mv)
        prev = Mv
    nondeg += int(Ms[-1] - Ms[0] > 1e-6)
summary["E6_monotonicity"] = {"n_random_3state_problems": N6, "tau_steps": 11,
                              "violations": viol, "max_drop": max_drop,
                              "problems_where_M_strictly_rises": nondeg}
print("E6", summary["E6_monotonicity"])

dump("summary.json", summary)


# ------------------------------------------------------------- figures
fig, axes = plt.subplots(1, 3, figsize=(13, 3.8))
ax = axes[0]
for rho in rhos:
    ax.plot(taus, e3["loss_over_meanVOI"][str(rho)], label=f"rho = {rho}")
ax.set_xlabel("delivery tact tau")
ax.set_ylabel("welfare loss / mean VOI")
ax.set_title("(a) Proxy-reward under-disclosure loss")
ax.legend(frameon=False, loc="upper left")
ax = axes[1]
for s in e4["sigmas"]:
    ax.plot(taus, e4["value_of_asking_over_meanVOI"][str(s)], label=f"sigma = {s}")
ax.set_xlabel("delivery tact tau")
ax.set_ylabel("value of asking / mean VOI")
ax.set_title("(b) Value of eliciting preferences")
ax.legend(frameon=False)
ax = axes[2]
for eta in eta_list:
    r = e5["runs"][str(eta)]
    ax.plot(tau3, [t["MI_bits"] for t in r], label=f"eta = {eta}")
ax.axhline(H, color="grey", lw=0.8, ls=":")
ax.set_xlabel("delivery tact tau")
ax.set_ylabel("information disclosed I(theta; m) [bits]")
ax.set_title("(c) Three-state triage")
ax.legend(frameon=False)
for a in axes:
    a.spines[["top", "right"]].set_visible(False)
fig.tight_layout()
fig.savefig(os.path.join(OUT, "fig_main.png"), dpi=150)
print("done")
