"""Experiment 1: Monte Carlo check of the substitution model on synthetic data.

Outputs (results/):
  synth_regimes.csv      accuracy / reliance by regime x rule x k x alpha
  synth_phase.csv        gain of showing one feature over (alpha, b/a) grid
  synth_summary.json     headline numbers quoted in the paper
"""
import json, os, sys
import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from model import select, analytic_accuracy, gain

OUT = os.path.join(os.path.dirname(__file__), "..", "results")
os.makedirs(OUT, exist_ok=True)

D = 12
SIGMA_EPS = 0.5
N_BLOCKS = 400        # one (model, user) draw per block
BLOCK = 500           # cases per block -> 200k cases per cell
ALPHA_SOURCED = 0.63  # 1 - 0.37: neutral-advisor weight of advice, Bailey et al. (2023)
INF = np.inf


def regimes():
    """a: model error sd per feature; b: user error sd (inf = user has no belief)."""
    r = {}
    # R1 aleatoric: model nearly exact, user knows 4 features moderately well
    a = np.full(D, 0.05); b = np.full(D, INF); b[:4] = 0.5
    r["R1_aleatoric"] = (a, b)
    # R2 complementary: model uncertain on 4 features the user knows well,
    # user also holds (poor) beliefs on 2 features the model knows well
    a = np.full(D, 0.15); a[:4] = 0.8
    b = np.full(D, INF); b[:4] = 0.3; b[4:6] = 0.6
    r["R2_complementary"] = (a, b)
    # R3 anti-complementary: user's beliefs are on features the model knows well
    a = np.full(D, 0.15); a[:4] = 0.8
    b = np.full(D, INF); b[4:8] = 0.4
    r["R3_anticomplementary"] = (a, b)
    return r


def run_cell(a, b, rule, k, alpha_user, alpha_explainer, seed):
    rng = np.random.default_rng(seed)
    rng_sel = np.random.default_rng(seed + 1)  # separate stream: all rules see identical cases
    w_star = rng.normal(0, 1, D)
    corr = tot = over_num = over_den = harm_num = harm_den = 0
    ai_corr = 0
    an_acc = 0.0
    for _ in range(N_BLOCKS):
        x = rng.normal(0, 1, (BLOCK, D))
        delta = rng.normal(0, 1, D) * a
        eta = np.where(np.isfinite(b), rng.normal(0, 1, D) * np.where(np.isfinite(b), b, 0), 0)
        w_A = w_star + delta
        u = w_star + eta
        mu = x @ w_star
        y = (mu + rng.normal(0, SIGMA_EPS, BLOCK)) > 0
        c = x * w_A
        m_A = c.sum(1)
        S = select(rule, x, c, a, b, alpha_explainer, k, rng_sel)
        S &= np.isfinite(b)[None, :]  # shown-but-unknown features are taken at face value
        m = m_A + (alpha_user * (u - w_A)[None, :] * x * S).sum(1)
        yhat = m > 0
        yai = m_A > 0
        corr += (yhat == y).sum(); ai_corr += (yai == y).sum(); tot += BLOCK
        ai_wrong = yai != y
        over_num += (yhat[ai_wrong] == yai[ai_wrong]).sum(); over_den += ai_wrong.sum()
        harm_num += (yhat[~ai_wrong] != yai[~ai_wrong]).sum(); harm_den += (~ai_wrong).sum()
        # analytic accuracy for the same x and S (expectation over delta, eta)
        bb = np.where(np.isfinite(b), b, 0.0)
        per = np.where(S, (1 - alpha_user) ** 2 * a ** 2 + alpha_user ** 2 * bb ** 2, a ** 2)
        v = (per * x ** 2).sum(1)
        an_acc += analytic_accuracy(mu, v, SIGMA_EPS).sum()
    return dict(acc=corr / tot, ai_acc=ai_corr / tot, analytic_acc=an_acc / tot,
                overreliance=over_num / over_den, harmful_override=harm_num / harm_den)


def main():
    rows = []
    rules = ["none", "top_attr", "random", "known_top_attr", "complement"]
    for name, (a, b) in regimes().items():
        bb = np.where(np.isfinite(b), b, 0.0)
        a_cal = np.where(np.isfinite(b), a ** 2 / (a ** 2 + bb ** 2), 0.0)  # Prop. 3
        for alpha_name, alpha in [(ALPHA_SOURCED, ALPHA_SOURCED), (1.0, 1.0), ("calibrated", a_cal)]:
            for rule in rules:
                for k in ([0] if rule == "none" else [1, 2, 3, 4, 6]):
                    res = run_cell(a, b, rule, k, alpha, alpha, seed=11)
                    rows.append(dict(regime=name, alpha=alpha_name, rule=rule, k=k, **res))
                    print(name, alpha_name, rule, k, {kk: round(vv, 4) for kk, vv in res.items()}, flush=True)
    import csv
    with open(os.path.join(OUT, "synth_regimes.csv"), "w", newline="") as f:
        wr = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        wr.writeheader(); wr.writerows(rows)

    # Phase diagram: one feature, show vs not. gain>0 iff b^2/a^2 < (2-alpha)/alpha
    rng = np.random.default_rng(5)
    phase = []
    n = 200_000
    a1 = 0.5
    for alpha in np.round(np.linspace(0.1, 1.0, 10), 2):
        for ratio in [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0, 4.0]:
            b1 = ratio * a1
            w_star = 1.0
            x = rng.normal(0, 1, n)
            other = rng.normal(0, 1, n)  # rest of the score, known exactly
            mu = w_star * x + other
            y = (mu + rng.normal(0, SIGMA_EPS, n)) > 0
            delta = rng.normal(0, a1, n); eta = rng.normal(0, b1, n)
            m_A = (w_star + delta) * x + other
            m = m_A + alpha * (eta - delta) * x
            g_emp = ((m > 0) == y).mean() - ((m_A > 0) == y).mean()
            thr = np.sqrt((2 - alpha) / alpha)
            phase.append(dict(alpha=float(alpha), b_over_a=ratio, acc_gain=float(g_emp),
                              predicted_helps=bool(ratio < thr), threshold_b_over_a=float(thr)))
    with open(os.path.join(OUT, "synth_phase.csv"), "w", newline="") as f:
        wr = csv.DictWriter(f, fieldnames=list(phase[0].keys()))
        wr.writeheader(); wr.writerows(phase)

    # sign agreement between theory and simulation (excluding near-boundary cells)
    agree = [((p["acc_gain"] > 0) == p["predicted_helps"]) for p in phase
             if abs(np.log(p["b_over_a"] / p["threshold_b_over_a"])) > 0.1]
    mad = float(np.max([abs(r["acc"] - r["analytic_acc"]) for r in rows]))
    summary = dict(n_cases_per_cell=N_BLOCKS * BLOCK, alpha_sourced=ALPHA_SOURCED,
                   phase_sign_agreement=float(np.mean(agree)), phase_cells_compared=len(agree),
                   max_abs_mc_minus_analytic=mad,
                   threshold_b_over_a_at_alpha_sourced=float(np.sqrt((2 - ALPHA_SOURCED) / ALPHA_SOURCED)))
    with open(os.path.join(OUT, "synth_summary.json"), "w") as f:
        json.dump(summary, f, indent=2)
    print(summary)


if __name__ == "__main__":
    main()
