"""Experiment 2: semi-synthetic test on the Statlog German Credit data.

Real applicants, real labels and a real (small-sample) logistic-regression
model; simulated lay users whose beliefs about a subset of "lay-knowable"
features are noisy copies of a population model fitted on a disjoint split.
The explainer does not know the model's true errors; it estimates a_j by
bootstrapping the model's own training set.

Outputs (results/): credit_results.csv, credit_summary.json
"""
import json, os, sys, csv
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression

sys.path.insert(0, os.path.dirname(__file__))
from model import select

HERE = os.path.dirname(__file__)
DATA = os.path.join(HERE, "..", "data_cache", "GermanCredit.csv")
OUT = os.path.join(HERE, "..", "results")

N_SPLITS = int(os.environ.get("N_SPLITS", 200))
N_POP = 500
N_BOOT = 30
USERS_PER_SPLIT = 20
# L2 regularisation (assumed, not tuned). "per_sample" keeps the penalty per training
# example fixed (C = 500 / n, i.e. C = 1 at n = 500) so that small-sample models are
# noisier but not more shrunk than the population model; "fixed" uses C = 1 for every
# fit, which shrinks the small-sample AI model more than the population model.
REG = os.environ.get("REG", "per_sample")
SUFFIX = "" if REG == "per_sample" else "_" + REG
ALPHA_SOURCED = 0.63  # 1 - 0.37, Bailey et al. (2023) neutral-advisor weight of advice
LAY_COLS = ["duration", "amount", "installment_rate", "age", "number_credits",
            "status", "savings", "employment_duration"]


def load():
    df = pd.read_csv(DATA)
    y = df.pop("credit_risk").values.astype(int)  # 1 = good credit
    num = df.select_dtypes("number").columns.tolist()
    cat = [c for c in df.columns if c not in num]
    X = pd.get_dummies(df, columns=cat, drop_first=True, dtype=float)
    lay = np.array([any(col == c or col.startswith(c + "_") for c in LAY_COLS) for col in X.columns])
    Xv = X.values
    Xv = (Xv - Xv.mean(0)) / Xv.std(0)
    return Xv, y, list(X.columns), lay


def fit(X, y):
    C = 500.0 / len(y) if REG == "per_sample" else 1.0
    m = LogisticRegression(C=C, max_iter=2000)
    m.fit(X, y)
    return m.coef_[0], m.intercept_[0]


def main():
    X, y, cols, lay = load()
    n, d = X.shape
    print("n, d, lay features:", n, d, int(lay.sum()))
    rules = ["none", "top_attr", "random", "known_top_attr", "complement", "complement_misspec"]
    rows = []
    for n_train in [100, 300]:
        for split in range(N_SPLITS):
            rng = np.random.default_rng(1000 * n_train + split)
            perm = rng.permutation(n)
            pop, rest = perm[:N_POP], perm[N_POP:]
            tr, te = rest[:n_train], rest[n_train:]
            w_pop, _ = fit(X[pop], y[pop])
            w_A, b0 = fit(X[tr], y[tr])
            boots = []
            for _ in range(N_BOOT):
                bi = rng.choice(tr, size=len(tr), replace=True)
                if y[bi].min() == y[bi].max():
                    continue
                boots.append(fit(X[bi], y[bi])[0])
            a_hat = np.std(boots, axis=0)
            Xt, yt = X[te], y[te]
            c = Xt * w_A
            m_A = c.sum(1) + b0
            ai_correct = ((m_A > 0) == yt)
            scale = np.median(a_hat)
            for rho in [0.5, 1.0, 2.0]:
                b_true = np.where(lay, rho * scale, np.inf)
                b_assumed = np.where(lay, 1.0 * scale, np.inf)
                for alpha in [ALPHA_SOURCED, 1.0]:
                    for rule in rules:
                        for k in ([0] if rule == "none" else [1, 3, 5]):
                            acc = over = harm = 0.0
                            for uu in range(USERS_PER_SPLIT):
                                urng = np.random.default_rng([n_train, split, uu])
                                u = w_pop + urng.normal(0, 1, d) * np.where(lay, rho * scale, 0)
                                srng = np.random.default_rng([n_train, split, uu, 7])
                                r = "complement" if rule == "complement_misspec" else rule
                                bsel = b_assumed if rule == "complement_misspec" else b_true
                                S = select(r, Xt, c, a_hat, bsel, alpha, k, srng)
                                S &= lay[None, :]
                                m = m_A + (alpha * (u - w_A)[None, :] * Xt * S).sum(1)
                                yhat = m > 0
                                acc += (yhat == yt).mean()
                                over += (yhat[~ai_correct] == (m_A[~ai_correct] > 0)).mean()
                                harm += (yhat[ai_correct] != (m_A[ai_correct] > 0)).mean()
                            rows.append(dict(n_train=n_train, split=split, rho=rho, alpha=alpha,
                                             rule=rule, k=k, acc=acc / USERS_PER_SPLIT,
                                             ai_acc=ai_correct.mean(),
                                             overreliance=over / USERS_PER_SPLIT,
                                             harmful_override=harm / USERS_PER_SPLIT))
            if split % 50 == 0:
                print(n_train, split, flush=True)
    with open(os.path.join(OUT, "credit_results" + SUFFIX + ".csv"), "w", newline="") as f:
        wr = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        wr.writeheader(); wr.writerows(rows)

    df = pd.DataFrame(rows)
    base = df[df.rule == "none"].set_index(["n_train", "split", "rho", "alpha"]).acc
    df = df.join(base.rename("acc_none"), on=["n_train", "split", "rho", "alpha"])
    df["gain"] = df.acc - df.acc_none
    g = df[df.rule != "none"].groupby(["n_train", "rho", "alpha", "rule", "k"]).agg(
        gain_mean=("gain", "mean"), gain_sd=("gain", "std"), acc=("acc", "mean"),
        overreliance=("overreliance", "mean"), harmful_override=("harmful_override", "mean"),
        frac_splits_harmed=("gain", lambda s: float((s < 0).mean())))
    g["gain_ci95"] = 1.96 * g.gain_sd / np.sqrt(N_SPLITS)
    g = g.reset_index()
    g.to_csv(os.path.join(OUT, "credit_summary_table" + SUFFIX + ".csv"), index=False)
    ai = df[df.rule == "none"].groupby("n_train").ai_acc.mean().to_dict()
    with open(os.path.join(OUT, "credit_summary" + SUFFIX + ".json"), "w") as f:
        json.dump(dict(n=n, d=d, n_lay_features=int(lay.sum()), n_splits=N_SPLITS,
                       users_per_split=USERS_PER_SPLIT, ai_acc_by_n_train=ai,
                       base_rate_good=float(y.mean()), reg=REG), f, indent=2)
    print(g.round(4).to_string())


if __name__ == "__main__":
    main()
