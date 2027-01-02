"""Leave-one-amino-acid-out: is the SGC's excess worst-case damage driven by one residue?

For each amino acid L, recompute the per-codon worst case with L barred from ever
being the culprit (its distances set to -inf so it never wins a max), keeping the
mean statistic unchanged, and redo the band-matched test.
"""
import sys, numpy as np
sys.path.insert(0, ".")
import gcode as G
from run2 import compact_neighbourhoods, stats

W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(False, False)
src, narr, mult = compact_neighbourhoods(nbrs, frm)
n = nb + 1
Wn = W[:n, :n]; ij = np.argwhere(Wn > 0); w = Wn[ij[:, 0], ij[:, 1]]

for name, mfun in [("KD", G.metric_kd), ("Composition", G.metric_comp)]:
    D20 = mfun(); off = D20[np.triu_indices(20, 1)]
    th = {0.75: float(np.quantile(off, .75)), 0.90: float(np.quantile(off, .90))}
    print(f"\n=== {name} : fraction of mean-matched random codes with a BETTER "
          f"worst case, with each amino acid barred in turn ===")
    worst_frac, rows = 1.0, []
    for li, L in enumerate(G.AA20):
        Df = G.make_D_full(D20, 0.0, nb)
        # bar L with 0.0, not -inf: a codon whose whole neighbourhood involves L
        # must then score 0 (no non-L damage nearby), not -inf, which would make
        # cmax degenerate for every code.
        Df[li, :] = 0.0; Df[:, li] = 0.0
        Dm = G.make_D_full(D20, 0.0, nb)             # mean uses the full matrix
        kw_max = dict(Df=Df, ij=ij, w=w, n_sub=n_sub, thetas=th,
                      src=src, narr=narr, mult=mult)
        kw_mean = dict(Df=Dm, ij=ij, w=w, n_sub=n_sub, thetas=th,
                       src=src, narr=narr, mult=mult)
        ident = np.arange(n)[None, :]
        sgc_c = float(stats(ident, **kw_max)["cmax"][0])
        sgc_m = float(stats(ident, **kw_mean)["mean_abs"][0])
        rng = np.random.default_rng(11)
        cm, mm = [], []
        for _ in range(6):
            p = np.tile(np.arange(n), (50_000, 1))
            p[:, :20] = np.argsort(rng.random((50_000, 20)), axis=1)
            cm.append(stats(p, **kw_max)["cmax"])
            mm.append(stats(p, **kw_mean)["mean_abs"])
        cm = np.concatenate(cm); mm = np.concatenate(mm)
        sel = np.abs(mm - sgc_m) <= 0.02 * sgc_m
        frac = float((cm[sel] < sgc_c).mean()) if sel.sum() >= 50 else float("nan")
        rows.append((L, frac, int(sel.sum())))
        worst_frac = min(worst_frac, frac if frac == frac else 1.0)
    for L, frac, nsel in rows:
        print(f"   bar {L}: {frac:.4f}  (band n={nsel})")
    print(f"   --> minimum across all 20 jackknifes: {worst_frac:.4f}")
