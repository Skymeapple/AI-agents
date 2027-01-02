"""The measure-dependence result, made general: tail-measure family x 548 rulers.

The note's only robust positive finding is that the standard code's tail
behaviour has no metric-free answer. That was established on one ruler (Woese
polar requirement) under two transforms. This generalises it: for every usable
published AAindex1 scale, run the whole tail-measure family and report, per
measure, on what fraction of real published rulers the code comes out worse than
the codes that match its mean.

Two-pass per scale: cheap mean over N codes, full tail measures over band
members only. Exact, not sampled twice.

Sourced: AAindex1 (Kawashima & Kanehisa) via the `aaindex` package; scales
derived from observed substitutions, mutability or the code itself are excluded
by keyword as circular (Di Giulio 2001).
"""
import sys, json
import numpy as np
sys.path.insert(0, ".")
import gcode as G
from run2 import compact_neighbourhoods
from aaindex_sweep import usable_scales

AA20 = G.AA20
N = int(sys.argv[1]) if len(sys.argv) > 1 else 500_000
BATCH = 250_000
ALPHAS = [0.50, 0.75, 0.90, 0.95, 0.99]
QS = [0.75, 0.90, 0.95, 0.99]
MEASURES = ([f"CVaR{int(a*100)}" for a in ALPHAS]
            + [f"Q{int(q*100)}" for q in QS] + ["cmax", "gmax"])

W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(False, False)
src, narr, mult = compact_neighbourhoods(nbrs, frm)
n = nb + 1
Wn = W[:n, :n]
ij = np.argwhere(Wn > 0)
wcount = Wn[ij[:, 0], ij[:, 1]].astype(np.int64)
a_idx, b_idx = ij[:, 0], ij[:, 1]
EXP_A = np.repeat(a_idx, wcount)
EXP_B = np.repeat(b_idx, wcount)
NARR_C = np.clip(narr, 0, None)
NARR_M = (narr[None] >= 0)


def tail_stats(P, Df):
    d = np.sort(Df[P[:, EXP_A], P[:, EXP_B]], axis=1)
    out = {}
    for al in ALPHAS:
        out[f"CVaR{int(al*100)}"] = d[:, int(np.floor(al * n_sub)):].mean(1)
    for q in QS:
        out[f"Q{int(q*100)}"] = d[:, min(int(np.floor(q * n_sub)), n_sub - 1)]
    dd = Df[P[:, src][:, :, None], P[:, NARR_C]]
    dd = np.where(NARR_M, dd, -np.inf)
    m = dd.max(2)
    out["cmax"] = (m * mult).sum(1) / mult.sum()
    out["gmax"] = m.max(1)
    return out


def one_scale(vals, squared, rng):
    d1 = np.abs(vals[:, None] - vals[None, :])
    D20 = d1 ** 2 if squared else d1
    Df = G.make_D_full(D20, 0.0, nb)
    ident = np.arange(n)[None, :]
    sgc_mean = float(Df[ident[:, a_idx], ident[:, b_idx]].dot(wcount)[0] / n_sub)
    if sgc_mean <= 0:
        return None
    sgc = {k: float(v[0]) for k, v in tail_stats(ident, Df).items()}
    below, band, done = 0, [], 0
    while done < N:
        B = min(BATCH, N - done)
        P = np.tile(np.arange(n), (B, 1))
        P[:, :20] = np.argsort(rng.random((B, 20)), axis=1)
        m = Df[P[:, a_idx], P[:, b_idx]].dot(wcount) / n_sub
        below += int((m <= sgc_mean).sum())
        sel = np.abs(m - sgc_mean) <= 0.02 * sgc_mean
        if sel.any():
            band.append(P[sel])
        done += B
    if not band:
        return {"mean_rank": below / N, "band_n": 0}
    band = np.concatenate(band)
    if len(band) < 50:
        return {"mean_rank": below / N, "band_n": int(len(band))}
    acc = {}
    for i in range(0, len(band), 20_000):
        s = tail_stats(band[i:i + 20_000], Df)
        for k, v in s.items():
            acc.setdefault(k, []).append(v)
    acc = {k: np.concatenate(v) for k, v in acc.items()}
    return {"mean_rank": below / N, "band_n": int(len(band)),
            "frac_better": {k: float((acc[k] < sgc[k]).mean()) for k in MEASURES}}


if __name__ == "__main__":
    G._check_formulas()
    scales = usable_scales()
    print(f"usable published scales: {len(scales)}; N={N} per scale per transform")
    rng = np.random.default_rng(20270102)
    rows = []
    for i, (acc_id, (vals, desc, ref, pmid)) in enumerate(sorted(scales.items())):
        for sq in (False, True):
            r = one_scale(vals, sq, rng)
            if r is None:
                continue
            r.update({"acc": acc_id, "squared": sq, "description": desc})
            rows.append(r)
        if (i + 1) % 50 == 0:
            print(f"  {i+1}/{len(scales)}", flush=True)
    json.dump(rows, open("./out/tailfamily_allscales.json", "w"), indent=1)

    usable = [r for r in rows if "frac_better" in r]
    print(f"\ntestable ruler x transform settings: {len(usable)} of {len(rows)}")
    for strat, name in [(lambda r: True, "all testable"),
                        (lambda r: r["mean_rank"] < 0.05, "mean rank < 0.05"),
                        (lambda r: r["mean_rank"] < 0.01, "mean rank < 0.01")]:
        sub = [r for r in usable if strat(r)]
        if len(sub) < 10:
            continue
        print(f"\n  {name}  (n = {len(sub)})")
        print("    measure     median frac_better   SGC worse (>0.5) in   SGC better (<0.5) in")
        for k in MEASURES:
            v = np.array([r["frac_better"][k] for r in sub])
            print(f"    {k:10s} {np.median(v):14.3f} {100*(v>0.5).mean():18.0f}% "
                  f"{100*(v<0.5).mean():21.0f}%")
