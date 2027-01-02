"""Run every analysis for paper p057 and write results/ (results.json + figures).

Usage:  python code/run_all.py      (from the paper directory; ~1-2 min on one core)
"""
import json
import os
import sys

import numpy as np
from scipy.stats import spearmanr

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from model import (Params, MODES, K, Gm, w_natural, w_bayes, w_star, welfare, loss_ind,
                   loss_col, evaluate, replace, verdict_beats_evidence_bayes)

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, "..", "results")
os.makedirs(RES, exist_ok=True)
SEED = 20261206
rng = np.random.default_rng(SEED)
R = {"seed": SEED}

# ---------------------------------------------------------------- parameter ranges
# All ranges are ASSUMED (no direct measurement exists); see paper Sec. 3.4.
BEHAV = dict(sc2=(0.1, 0.6), rho=(0.3, 0.9), sz2=(0.1, 2.0), leak=(0.0, 0.4),
             kappa=(0.6, 2.0), phi=(0.0, 1.0))
TYPES = {
    "settled_empirical":   dict(sa2=(0.05, 0.3), sv2=(0.0, 0.05), dA2=(0.0, 0.05), Lam=(0.0, 1.0)),
    "contested_empirical": dict(sa2=(0.3, 1.0),  sv2=(0.0, 0.2),  dA2=(0.0, 0.3),  Lam=(0.5, 3.0)),
    "mixed_policy":        dict(sa2=(0.3, 1.0),  sv2=(0.5, 2.0),  dA2=(0.1, 1.0),  Lam=(1.0, 5.0)),
    "hot_button_moral":    dict(sa2=(0.2, 1.0),  sv2=(2.0, 6.0),  dA2=(0.2, 2.0),  Lam=(1.0, 5.0)),
    "personal_decision":   dict(sa2=(0.2, 1.0),  sv2=(0.5, 3.0),  dA2=(0.1, 1.0),  Lam=(0.0, 0.2)),
}
R["ranges"] = {"behavioural": BEHAV, "question_types": TYPES}


def mid(rng_dict):
    return {k: 0.5 * (lo + hi) for k, (lo, hi) in rng_dict.items()}


def sample(rng_dict, n):
    return {k: rng.uniform(lo, hi, n) for k, (lo, hi) in rng_dict.items()}


# ---------------------------------------------------------------- 1. Monte Carlo validation
def simulate(p, m, w, N, Q):
    """Agent-level simulation; returns empirical individual and collective loss."""
    se2 = p.su2 - p.sc2
    theta = rng.normal(0, 1, (Q, 1))
    c = rng.normal(0, np.sqrt(p.sc2), (Q, 1))
    eta = rng.normal(0, np.sqrt(p.sa2), (Q, 1))
    vA = rng.normal(0, np.sqrt(p.dA2), (Q, 1))
    e = rng.normal(0, np.sqrt(se2), (Q, N))
    v = rng.normal(0, np.sqrt(p.sv2), (Q, N))
    s = theta + c + e
    y = theta + v
    a = theta + eta
    if m == "A":
        x = s + v
    elif m == "E":
        xi = rng.normal(0, np.sqrt(p.sa2 * (1 - p.rho) / p.rho), (Q, N))
        x = (1 - w) * s + w * (a + xi + p.leak * vA) + v
    elif m == "V":
        x = (1 - w) * (s + v) + w * (a + vA)
    elif m == "C":
        z = rng.normal(0, np.sqrt(p.sz2), (Q, N))
        x = (1 - w) * (s + v) + w * (a + v + z + p.leak * vA)
    L = np.mean((x - y) ** 2)
    G = np.mean((x.mean(1) - y.mean(1)) ** 2)
    return L, G


def finite_N_G(p, m, w, N):
    if m == "A":
        return p.sc2 + (p.su2 - p.sc2) / N
    idio = (1 - w) ** 2 * (p.su2 - p.sc2) + w ** 2 * (K(p, m) - Gm(p, m))
    return loss_col(p, m, w) + idio / N


val = []
box = {**BEHAV, "sa2": (0.05, 1.0), "sv2": (0.0, 4.0), "dA2": (0.0, 2.0), "Lam": (0, 5)}
for t in range(30):
    p = Params(**{k: float(rng.uniform(*r)) for k, r in box.items()})
    for m in MODES:
        w = w_natural(p, m)
        Le, Ge = simulate(p, m, w, N=200, Q=10000)
        val.append(dict(mode=m, L_emp=Le, L_th=loss_ind(p, m, w), G_emp=Ge, G_th=finite_N_G(p, m, w, 200)))
relL = [abs(r["L_emp"] / r["L_th"] - 1) for r in val]
relG = [abs(r["G_emp"] / r["G_th"] - 1) for r in val]
R["mc_validation"] = dict(n_param_sets=30, n_cells=len(val), users=200, questions=10000,
                          max_rel_err_L=max(relL), median_rel_err_L=float(np.median(relL)),
                          max_rel_err_G=max(relG), median_rel_err_G=float(np.median(relG)))
print("MC validation", R["mc_validation"])

# ---------------------------------------------------------------- 2. central cases per question type
central = {}
for name, tr in TYPES.items():
    p = Params(**mid(BEHAV), **mid(tr))
    ev = evaluate(p)
    central[name] = dict(params=p.__dict__,
                         **{m: {k: round(v, 4) for k, v in ev[m].items()} for m in MODES},
                         best_nat=ev["best_nat"], best_star=ev["best_star"],
                         w_bayes_V=round(w_bayes(p, "V"), 4))
R["central_cases"] = central
for name, c in central.items():
    print(f"{name:20s} best_nat={c['best_nat']} best_star={c['best_star']} "
          f"wV_nat={c['V']['w_nat']:.3f} wV*={c['V']['w_star']:.3f} eV*={c['V']['assertiveness']:.3f}")


# ---------------------------------------------------------------- 3. Monte Carlo over each question type
def vec_eval(P):
    """Vectorised version of evaluate() for dicts of arrays."""
    su2 = 1.0
    Kv = {"E": P["sa2"] / P["rho"] + P["leak"] ** 2 * P["dA2"],
          "V": P["sa2"] + P["dA2"] + P["sv2"],
          "C": P["sa2"] + P["sz2"] + P["leak"] ** 2 * P["dA2"]}
    Gv = {"E": P["sa2"] + P["leak"] ** 2 * P["dA2"], "V": P["sa2"] + P["dA2"],
          "C": P["sa2"] + P["leak"] ** 2 * P["dA2"]}
    Kp = {"E": P["sa2"] / P["rho"] + P["phi"] * P["leak"] ** 2 * P["dA2"],
          "V": P["sa2"] + P["phi"] * (P["dA2"] + P["sv2"]),
          "C": P["sa2"] + P["phi"] * (P["sz2"] + P["leak"] ** 2 * P["dA2"])}
    kapE = P.get("kappaE", np.ones_like(P["sa2"]))
    out = {"A": dict(w_nat=0 * P["sa2"], w_star=0 * P["sa2"], W_nat=su2 + P["Lam"] * P["sc2"],
                     L_nat=su2 + 0 * P["sa2"], G_nat=P["sc2"])}
    out["A"]["W_star"] = out["A"]["W_nat"]
    for m in ("E", "V", "C"):
        kap = kapE if m == "E" else P["kappa"]
        wn = np.minimum(1.0, kap * su2 / (su2 + Kp[m]))
        a = su2 + P["Lam"] * P["sc2"]
        wu = a / (a + Kv[m] + P["Lam"] * Gv[m])
        ws = np.clip(wu, P.get("floor", 0.0) * wn, wn)
        W = lambda w: (1 - w) ** 2 * a + w ** 2 * (Kv[m] + P["Lam"] * Gv[m])
        out[m] = dict(w_nat=wn, w_star=ws, W_nat=W(wn), W_star=W(ws),
                      L_nat=(1 - wn) ** 2 * su2 + wn ** 2 * Kv[m],
                      G_nat=(1 - wn) ** 2 * P["sc2"] + wn ** 2 * Gv[m],
                      wB=su2 / (su2 + Kv[m]), K=Kv[m], G=Gv[m])
    return out


def type_summary(P, out):
    n = len(P["sa2"])
    Wn = np.stack([out[m]["W_nat"] for m in MODES])
    Ws = np.stack([out[m]["W_star"] for m in MODES])
    bn, bs = Wn.argmin(0), Ws.argmin(0)
    V = out["V"]
    eV = V["w_star"] / V["w_nat"]
    return dict(
        n=n,
        best_mode_full_assertion={m: float(np.mean(bn == i)) for i, m in enumerate(MODES)},
        best_mode_optimal_assertion={m: float(np.mean(bs == i)) for i, m in enumerate(MODES)},
        V_w_nat_median=float(np.median(V["w_nat"])),
        V_w_star_median=float(np.median(V["w_star"])),
        V_assertiveness_median=float(np.median(eV)),
        V_assertiveness_q10_q90=[float(np.quantile(eV, .1)), float(np.quantile(eV, .9))],
        P_V_full_harms_individual=float(np.mean(V["L_nat"] > 1.0)),
        P_V_full_harms_collective=float(np.mean(V["G_nat"] > P["sc2"])),
        P_V_full_worse_than_abstain=float(np.mean(V["W_nat"] > out["A"]["W_nat"])),
        P_V_full_individual_gain_and_collective_loss=float(np.mean((V["L_nat"] < 1.0) & (V["G_nat"] > P["sc2"]))),
        welfare_loss_V_full_vs_best_median=float(np.median(V["W_nat"] - Ws.min(0))),
        welfare_gain_best_vs_abstain_median=float(np.median(out["A"]["W_nat"] - Ws.min(0))),
    )


NT = 20000
R["type_mc"] = {}
R["type_mc_robust"] = {"kappa_on_E": {}, "bayesian_users": {}, "no_leak": {}, "hedging_floor_0.5": {}, "low_elicitation_error": {}}
for name, tr in TYPES.items():
    P = {**sample(BEHAV, NT), **sample(tr, NT)}
    R["type_mc"][name] = type_summary(P, vec_eval(P))
    # robustness variants
    P2 = dict(P); P2["kappaE"] = P["kappa"]
    R["type_mc_robust"]["kappa_on_E"][name] = type_summary(P2, vec_eval(P2))
    P3 = dict(P); P3["kappa"] = np.ones(NT); P3["phi"] = np.ones(NT)
    R["type_mc_robust"]["bayesian_users"][name] = type_summary(P3, vec_eval(P3))
    P4 = dict(P); P4["leak"] = np.zeros(NT)
    R["type_mc_robust"]["no_leak"][name] = type_summary(P4, vec_eval(P4))
    P5 = dict(P); P5["floor"] = 0.5
    R["type_mc_robust"]["hedging_floor_0.5"][name] = type_summary(P5, vec_eval(P5))
    # sz2 rescaled deterministically from [0.1, 2.0] to [0.05, 0.5] (no extra RNG draws)
    P6 = dict(P); P6["sz2"] = 0.05 + (P["sz2"] - 0.1) / 1.9 * 0.45
    R["type_mc_robust"]["low_elicitation_error"][name] = type_summary(P6, vec_eval(P6))
    s = R["type_mc"][name]
    print(f"{name:20s} best*={ {k: round(v, 3) for k, v in s['best_mode_optimal_assertion'].items()} } "
          f"eV*med={s['V_assertiveness_median']:.3f} P(V full worse than A)={s['P_V_full_worse_than_abstain']:.3f}")

# ---------------------------------------------------------------- 4. phase diagrams
base = Params(**mid(BEHAV), sa2=0.5)
sv_grid = np.linspace(0, 4, 161)
dA_grid = np.linspace(0, 2, 81)
sz_grid = np.linspace(0, 4, 81)


def best_mode(p, modes):
    Ws = [welfare(p, m, w_star(p, m)) for m in modes]
    return MODES.index(modes[int(np.argmin(Ws))])


phase = {}
R["phase"] = {"base_params": base.__dict__,
              "prop1_threshold_sv2_at_dA2=0_bayes_lam0": base.sa2 * (1 - base.rho) / base.rho}
for Lam in (0.0, 3.0):
    best = np.zeros((len(dA_grid), len(sv_grid)), int)
    for i, d in enumerate(dA_grid):
        for j, sv in enumerate(sv_grid):
            best[i, j] = best_mode(replace(base, sv2=float(sv), dA2=float(d), Lam=Lam), ("A", "E", "V"))
    phase[Lam] = best
    R["phase"][f"AEV_Lam={Lam}"] = {
        "share_of_grid": {m: float(np.mean(best == k)) for k, m in enumerate(MODES)},
        "V_best_max_sv2_at_dA2=0": float(sv_grid[best[0] == 2].max()) if np.any(best[0] == 2) else None,
        "V_best_max_sv2_at_dA2=0.5": float(sv_grid[best[20] == 2].max()) if np.any(best[20] == 2) else None,
    }
bestC = np.zeros((len(sz_grid), len(sv_grid)), int)
for i, z in enumerate(sz_grid):
    for j, sv in enumerate(sv_grid):
        bestC[i, j] = best_mode(replace(base, sv2=float(sv), sz2=float(z), Lam=1.0), MODES)
R["phase"]["all_modes_sv2_x_sz2_Lam=1"] = {"share_of_grid": {m: float(np.mean(bestC == k)) for k, m in enumerate(MODES)}}
eV = np.array([[w_star(replace(base, sv2=float(sv), dA2=float(d), Lam=1.0), "V") /
                w_natural(replace(base, sv2=float(sv), dA2=float(d), Lam=1.0), "V")
                for sv in sv_grid] for d in dA_grid])
R["phase"]["eV_Lam=1"] = {"min": float(eV.min()), "max": float(eV.max()),
                          "at_sv2=0_dA2=0": float(eV[0, 0]), "at_sv2=4_dA2=2": float(eV[-1, -1])}

fig, axes = plt.subplots(1, 4, figsize=(18, 4.2))
cmap = matplotlib.colors.ListedColormap(["#bbbbbb", "#4c72b0", "#dd8452", "#55a868"])
ext = [sv_grid[0], sv_grid[-1], dA_grid[0], dA_grid[-1]]
for ax, Lam in zip(axes[:2], (0.0, 3.0)):
    ax.imshow(phase[Lam], origin="lower", aspect="auto", cmap=cmap, vmin=-0.5, vmax=3.5, extent=ext)
    ax.set_title(f"(a{'' if Lam == 0 else '′'}) A vs E vs V, Λ={Lam:g}")
    ax.set_xlabel("value heterogeneity σ_v²"); ax.set_ylabel("AI stance distance d_A²")
axes[2].imshow(bestC, origin="lower", aspect="auto", cmap=cmap, vmin=-0.5, vmax=3.5,
               extent=[sv_grid[0], sv_grid[-1], sz_grid[0], sz_grid[-1]])
axes[2].set_title("(b) all four modes, Λ=1"); axes[2].set_xlabel("value heterogeneity σ_v²")
axes[2].set_ylabel("value-elicitation error σ_ζ²")
handles = [matplotlib.patches.Patch(color=cmap(k), label=l) for k, l in
           enumerate(["A abstain", "E evidence", "V verdict", "C conditional"])]
axes[2].legend(handles=handles, loc="upper right", fontsize=8)
im = axes[3].imshow(eV, origin="lower", aspect="auto", cmap="viridis", vmin=0, vmax=1, extent=ext)
axes[3].set_title("(c) optimal verdict assertiveness e*_V, Λ=1")
axes[3].set_xlabel("value heterogeneity σ_v²"); axes[3].set_ylabel("AI stance distance d_A²")
fig.colorbar(im, ax=axes[3])
fig.tight_layout(); fig.savefig(os.path.join(RES, "fig1_phase.png"), dpi=150); plt.close(fig)

# ---------------------------------------------------------------- 5. optimal weight curves
fig, ax = plt.subplots(1, 2, figsize=(10, 4))
curves = {}
for Lam in (0, 1, 3, 10):
    ws = [w_star(replace(base, sv2=float(s), dA2=0.3, Lam=Lam, kappa=10.0), "V") for s in sv_grid]
    ax[0].plot(sv_grid, ws, label=f"Λ={Lam}")
    curves[f"Lam={Lam}"] = {"sv2=0": ws[0], "sv2=1": ws[40], "sv2=4": ws[-1]}
ax[0].set_xlabel("value heterogeneity σ_v²"); ax[0].set_ylabel("welfare-optimal weight on verdict w*_V")
ax[0].set_title("How far users should be moved (d_A²=0.3)"); ax[0].legend()
R["wstar_curves_V"] = curves
# social dilemma on a purely factual question
p0 = replace(base, sv2=0.0, dA2=0.0, Lam=1.0)
wgrid = np.linspace(0, 1, 201)
Lg = [1 - loss_ind(p0, "V", w) for w in wgrid]
Gg = [p0.sc2 - loss_col(p0, "V", w) for w in wgrid]
ax[1].plot(wgrid, Lg, label="individual gain vs abstain")
ax[1].plot(wgrid, Gg, label="collective gain vs abstain")
ax[1].axhline(0, color="k", lw=.5)
wc = 2 * p0.sc2 / (p0.sc2 + Gm(p0, "V"))
ax[1].axvline(wc, ls="--", color="gray")
ax[1].set_xlabel("users' weight on the AI verdict w"); ax[1].set_title("Purely factual question: dilemma")
ax[1].legend(fontsize=8)
fig.tight_layout(); fig.savefig(os.path.join(RES, "fig2_weights.png"), dpi=150); plt.close(fig)
R["dilemma_factual"] = dict(params=p0.__dict__, w_collective_harm_threshold=wc,
                            w_individual_harm_threshold=min(1.0, 2 * w_bayes(p0, "V")),
                            w_individual_opt=w_bayes(p0, "V"),
                            w_collective_opt=p0.sc2 / (p0.sc2 + Gm(p0, "V")),
                            kappa_at_which_natural_weight_crosses=wc * (p0.su2 + p0.sa2) / p0.su2)

# ---------------------------------------------------------------- 6. global sensitivity
NG = 200000
GBOX = {**BEHAV, "sa2": (0.05, 1.0), "sv2": (0.0, 6.0), "dA2": (0.0, 2.0), "Lam": (0.0, 5.0)}
P = sample(GBOX, NG)
out = vec_eval(P)
eV = out["V"]["w_star"] / out["V"]["w_nat"]
Ws_alt = np.minimum.reduce([out[m]["W_star"] for m in ("A", "E", "C")])
dW = out["V"]["W_star"] - Ws_alt          # >0: verdict worse than best alternative
harmful = (out["V"]["W_nat"] > out["A"]["W_nat"]).astype(float)


def sobol1(x, y, bins=40):
    q = np.quantile(x, np.linspace(0, 1, bins + 1))
    idx = np.clip(np.searchsorted(q, x, side="right") - 1, 0, bins - 1)
    means = np.array([y[idx == b].mean() for b in range(bins)])
    return float(np.var(means) / np.var(y))


sens = {}
for k in GBOX:
    sens[k] = dict(spearman_assertiveness=float(spearmanr(P[k], eV)[0]),
                   spearman_dW_V_minus_best_alt=float(spearmanr(P[k], dW)[0]),
                   sobol1_dW=sobol1(P[k], dW), sobol1_harmful=sobol1(P[k], harmful),
                   sobol1_assertiveness=sobol1(P[k], eV))
R["global_sensitivity"] = dict(n=NG, box=GBOX, P_V_best=float(np.mean(dW < 0)),
                               P_V_full_worse_than_abstain=float(harmful.mean()), params=sens)
order = sorted(sens, key=lambda k: -sens[k]["sobol1_dW"])
fig, ax = plt.subplots(figsize=(7, 4))
xs = np.arange(len(order))
ax.bar(xs - 0.2, [sens[k]["sobol1_dW"] for k in order], 0.4, label="ΔW (verdict − best alternative)")
ax.bar(xs + 0.2, [sens[k]["sobol1_harmful"] for k in order], 0.4, label="1[full verdict worse than abstaining]")
ax.set_xticks(xs); ax.set_xticklabels(order, rotation=30)
ax.set_ylabel("first-order Sobol index"); ax.legend(fontsize=8)
fig.tight_layout(); fig.savefig(os.path.join(RES, "fig3_sensitivity.png"), dpi=150); plt.close(fig)
print("sensitivity order (dW):", [(k, round(sens[k]["sobol1_dW"], 3)) for k in order])

# ---------------------------------------------------------------- 7. analytical checks on the global sample
# Prop 1 check: Bayesian users, Lam=0 -> V beats E iff closed-form condition.
Pb = dict(P); Pb["kappa"] = np.ones(NG); Pb["phi"] = np.ones(NG); Pb["Lam"] = np.zeros(NG)
ob = vec_eval(Pb)
cond = P["dA2"] * (1 - P["leak"] ** 2) + P["sv2"] < P["sa2"] * (1 - P["rho"]) / P["rho"]
R["prop1_check"] = dict(agreement=float(np.mean((ob["V"]["W_star"] < ob["E"]["W_star"]) == cond)),
                        P_condition=float(cond.mean()),
                        P_all_modes_beat_abstain=float(np.mean(np.minimum.reduce(
                            [ob[m]["W_star"] for m in ("E", "V", "C")]) <= ob["A"]["W_star"] + 1e-12)))
# Prop 2 check: value-blind (phi=0), kappa=1 -> harm iff dA2+sv2 > su2+sa2 (when w<1)
P0 = dict(P); P0["kappa"] = np.ones(NG); P0["phi"] = np.zeros(NG)
o0 = vec_eval(P0)
c2 = P["dA2"] + P["sv2"] > 1.0 + P["sa2"]
R["prop2_check"] = dict(agreement=float(np.mean((o0["V"]["L_nat"] > 1.0) == c2)), P_condition=float(c2.mean()))
print("prop checks", R["prop1_check"], R["prop2_check"])

# Prop 4 analytic quantities for the Fig. 2 (left) curves (base params, dA2 = 0.3)
_pc = replace(base, dA2=0.3)
R["prop4_fig2"] = dict(G_V=Gm(_pc, "V"), collective_opt_weight=_pc.sc2 / (_pc.sc2 + Gm(_pc, "V")),
                       crossing_sv2=(_pc.sa2 + _pc.dA2) * (_pc.su2 / _pc.sc2 - 1))

with open(os.path.join(RES, "results.json"), "w") as f:
    json.dump(R, f, indent=1, default=float)
print("wrote results/results.json")
