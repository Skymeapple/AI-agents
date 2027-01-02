"""Why does `cmax` point the opposite way from every risk measure?

`cmax` is a mean of maxima. Decompose it into two orthogonal quantities:

  breadth_theta  fraction of sense codons whose worst neighbour exceeds theta
                 -- how many sites are exposed at all
  depth_theta    mean worst-neighbour damage among those codons
                 -- how severe the exposure is where it happens

Prediction fixed first in PREREGISTRATION3.md: the SGC's cmax deficit is
breadth, not depth.

Ruler sourced: Woese polar requirement, Woese C.R., Naturwissenschaften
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

W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(False, False)
src, narr, mult = compact_neighbourhoods(nbrs, frm)
n = nb + 1
Wn = W[:n, :n]; ij = np.argwhere(Wn > 0)
wcount = Wn[ij[:, 0], ij[:, 1]].astype(np.int64)
a_idx, b_idx = ij[:, 0], ij[:, 1]
NC = np.clip(narr, 0, None); NM = (narr[None] >= 0)

rec = aaindex1["WOEC730101"]
pr = np.array([float(rec["values"][a]) for a in AA20])
d1 = np.abs(pr[:, None] - pr[None, :])
D20 = d1 ** 2 if SQ else d1
off = D20[np.triu_indices(20, 1)]
Df = G.make_D_full(D20, 0.0, nb)
THETAS = {75: float(np.quantile(off, .75)), 90: float(np.quantile(off, .90))}


def worst_per_codon(P):
    dd = Df[P[:, src][:, :, None], P[:, NC]]
    return np.where(NM, dd, -np.inf).max(2)          # (B, n_patterns)


def decomp(P):
    m = worst_per_codon(P)
    out = {"cmax": (m * mult).sum(1) / mult.sum()}
    for tag, th in THETAS.items():
        ex = (m > th).astype(float)
        nexp = (ex * mult).sum(1)
        out[f"breadth{tag}"] = nexp / mult.sum()
        with np.errstate(invalid="ignore", divide="ignore"):
            out[f"depth{tag}"] = np.where(nexp > 0, (m * ex * mult).sum(1) / nexp, np.nan)
    return out


if __name__ == "__main__":
    G._check_formulas()
    ident = np.arange(n)[None, :]
    sgc = {k: float(v[0]) for k, v in decomp(ident).items()}
    sgc_mean = float(Df[ident[:, a_idx], ident[:, b_idx]].dot(wcount)[0] / n_sub)
    print(f"Woese polar requirement, {'squared (MS0)' if SQ else 'absolute'}, N={N}")
    print(f"  thresholds (code-independent): " +
          ", ".join(f"p{k}={v:.3f}" for k, v in THETAS.items()))

    rng = np.random.default_rng(20270102)
    band, done = [], 0
    while done < N:
        B = min(BATCH, N - done)
        P = np.tile(np.arange(n), (B, 1))
        P[:, :20] = np.argsort(rng.random((B, 20)), axis=1)
        m = Df[P[:, a_idx], P[:, b_idx]].dot(wcount) / n_sub
        sel = np.abs(m - sgc_mean) <= 0.02 * sgc_mean
        if sel.any():
            band.append(P[sel])
        done += B
    band = np.concatenate(band)
    acc = {}
    for i in range(0, len(band), 20_000):
        for k, v in decomp(band[i:i + 20_000]).items():
            acc.setdefault(k, []).append(v)
    acc = {k: np.concatenate(v) for k, v in acc.items()}
    print(f"  band n = {len(band)}\n")
    print("  quantity     SGC      band median   frac of mean-matched codes BETTER")
    res = {}
    for k in ["cmax", "breadth75", "depth75", "breadth90", "depth90"]:
        v = acc[k]
        ok = np.isfinite(v)
        frac = float((v[ok] < sgc[k]).mean())
        res[k] = {"sgc": sgc[k], "band_median": float(np.nanmedian(v)),
                  "frac_better": frac, "n_finite": int(ok.sum())}
        flag = "  <-- SGC worse" if frac > 0.5 else ""
        print(f"  {k:11s} {sgc[k]:8.4f} {np.nanmedian(v):12.4f}   {frac:8.4f}{flag}")
    json.dump({"squared": SQ, "n": N, "band_n": int(len(band)),
               "thetas": THETAS, "quantities": res},
              open(f"./out/decompose_{'sq' if SQ else 'abs'}.json", "w"), indent=1)
