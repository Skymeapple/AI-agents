"""Does the result survive a whole family of tail measures, not just `cmax`?

Limit 2 of the note: the conclusion rests on one operationalisation of "tail",
chosen because it behaved consistently, which is not an independent reason. This
tests a family instead:

  CVaR_alpha  expected damage among the worst (1-alpha) fraction of substitutions
              - the standard coherent risk measure, alpha in {.5,.75,.9,.95,.99}
  Q_q         the q-th quantile of the damage distribution, q in {.75,.9,.95,.99}
  cmax        mean over codons of the worst damage in that codon's neighbourhood
  gmax        the single worst substitution in the code

All are computed exactly: the substitution damages form a multiset of 549 values
per code (block-pair damages with integer multiplicities), small enough to sort.

It also asks what the effect size means: among codes that match the SGC's mean,
what is the achievable RANGE of each tail measure, and where in that range does
the SGC sit? Bounds are heuristic (annealing), not proven optima.

Ruler: Woese polar requirement, sourced - Woese C.R., Naturwissenschaften
60:447-459 (1973), PMID 4588588, AAindex1 WOEC730101.
"""
import sys, json
import numpy as np
sys.path.insert(0, ".")
import gcode as G
from run2 import compact_neighbourhoods
from aaindex import aaindex1

AA20 = G.AA20
N = int(sys.argv[1]) if len(sys.argv) > 1 else 10_000_000
SQ = (len(sys.argv) > 2 and sys.argv[2] == "sq")
BATCH = 200_000
ALPHAS = [0.50, 0.75, 0.90, 0.95, 0.99]
QS = [0.75, 0.90, 0.95, 0.99]

W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(False, False)
src, narr, mult = compact_neighbourhoods(nbrs, frm)
n = nb + 1
Wn = W[:n, :n]
ij = np.argwhere(Wn > 0)
wcount = Wn[ij[:, 0], ij[:, 1]].astype(np.int64)
a_idx, b_idx = ij[:, 0], ij[:, 1]
# expand block pairs to one entry per substitution, so quantiles are exact
EXP_A = np.repeat(a_idx, wcount)
EXP_B = np.repeat(b_idx, wcount)
assert len(EXP_A) == n_sub, (len(EXP_A), n_sub)

rec = aaindex1["WOEC730101"]
pr = np.array([float(rec["values"][a]) for a in AA20])
d1 = np.abs(pr[:, None] - pr[None, :])
D20 = d1 ** 2 if SQ else d1
Df = G.make_D_full(D20, 0.0, nb)


def tail_stats(P):
    """P: (B, n) block -> label. Returns dict of tail measures."""
    d = np.sort(Df[P[:, EXP_A], P[:, EXP_B]], axis=1)      # (B, 549) ascending
    out = {"mean": d.mean(1)}
    for al in ALPHAS:
        k = int(np.floor(al * n_sub))
        out[f"CVaR{int(al*100)}"] = d[:, k:].mean(1)
    for q in QS:
        out[f"Q{int(q*100)}"] = d[:, min(int(np.floor(q * n_sub)), n_sub - 1)]
    s = P[:, src]
    nl = P[:, np.clip(narr, 0, None)]
    dd = Df[s[:, :, None], nl]
    dd = np.where(narr[None] >= 0, dd, -np.inf)
    m = dd.max(2)
    out["cmax"] = (m * mult).sum(1) / mult.sum()
    out["gmax"] = m.max(1)
    return out


def mean_only(P):
    return Df[P[:, a_idx], P[:, b_idx]].dot(wcount) / n_sub


def anneal(obj, iters, seed):
    rng = np.random.default_rng(seed)
    p = np.arange(n)
    cur = obj(p[None, :])[0]
    best, bp = cur, p.copy()
    for it in range(iters):
        T = (1 - it / iters) ** 2 + 1e-4
        i, j = rng.integers(0, 20, 2)
        if i == j:
            continue
        p[[i, j]] = p[[j, i]]
        new = obj(p[None, :])[0]
        if new <= cur or rng.random() < np.exp(-(new - cur) / (T * (abs(cur) + 1e-9))):
            cur = new
            if new < best:
                best, bp = new, p.copy()
        else:
            p[[i, j]] = p[[j, i]]
    return bp, float(best)


if __name__ == "__main__":
    G._check_formulas()
    ident = np.arange(n)[None, :]
    sgc = {k: float(v[0]) for k, v in tail_stats(ident).items()}
    sgc_mean = sgc["mean"]
    print(f"Woese polar requirement, {'squared (MS0)' if SQ else 'absolute'}, N={N}")
    print(f"  SGC mean = {sgc_mean:.5f}")

    rng = np.random.default_rng(20270102)
    below, band, done = 0, [], 0
    while done < N:
        B = min(BATCH, N - done)
        P = np.tile(np.arange(n), (B, 1))
        P[:, :20] = np.argsort(rng.random((B, 20)), axis=1)
        m = mean_only(P)
        below += int((m <= sgc_mean).sum())
        sel = np.abs(m - sgc_mean) <= 0.02 * sgc_mean
        if sel.any():
            band.append(P[sel])
        done += B
    band = np.concatenate(band)
    print(f"  mean rank = {below/N:.3e}   band n = {len(band)}\n")

    bs = {}
    for i in range(0, len(band), 20_000):
        s = tail_stats(band[i:i + 20_000])
        for k, v in s.items():
            bs.setdefault(k, []).append(v)
    bs = {k: np.concatenate(v) for k, v in bs.items()}

    print("  measure     SGC        band median   frac of mean-matched codes BETTER")
    res = {}
    for k in ["CVaR50", "CVaR75", "CVaR90", "CVaR95", "CVaR99",
              "Q75", "Q90", "Q95", "Q99", "cmax", "gmax"]:
        frac = float((bs[k] < sgc[k]).mean())
        res[k] = {"sgc": sgc[k], "band_median": float(np.median(bs[k])),
                  "frac_better": frac}
        flag = "  <-- SGC worse" if frac > 0.5 else ""
        print(f"  {k:10s} {sgc[k]:9.4f}  {np.median(bs[k]):11.4f}   {frac:8.4f}{flag}")

    # --- what was achievable at this mean? ---------------------------------
    print("\n  achievable range at the SGC's own mean (heuristic annealing bounds):")
    PEN = 1e6
    rng2 = np.random.default_rng(99)
    for k in ["CVaR90", "CVaR99", "cmax"]:
        def mk(sign, key=k):
            def f(P):
                mm = mean_only(P)
                pen = PEN * np.maximum(0.0, np.abs(mm - sgc_mean) - 0.02 * sgc_mean)
                return sign * tail_stats(P)[key] + pen
            return f
        _, lo = anneal(mk(+1.0), 12_000, 101)
        _, hi = anneal(mk(-1.0), 12_000, 202)
        hi = -hi
        pos = (sgc[k] - lo) / (hi - lo) if hi > lo else float("nan")
        print(f"     {k:7s} achievable [{lo:.4f}, {hi:.4f}]  SGC {sgc[k]:.4f}"
              f"  -> {pos*100:.1f}% of the way to the worst end")
        res[k]["achievable"] = [lo, hi]
        res[k]["position_in_range"] = pos

    json.dump({"squared": SQ, "n": N, "mean_rank": below / N,
               "band_n": int(len(band)), "measures": res},
              open(f"./out/tailfamily_{'sq' if SQ else 'abs'}.json", "w"), indent=1)
