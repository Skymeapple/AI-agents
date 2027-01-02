"""The conditional test on the field's own ruler, at N=1e7.

Under Woese polar requirement the SGC's mean is so extreme that a +-2% band is
almost empty at N=2e5, so the conditional test could not be run there. Two-pass:
pass 1 computes the cheap mean for 1e7 codes and keeps only band members; pass 2
computes the worst case for those. Exact, not an approximation.
"""
import sys, json, numpy as np
sys.path.insert(0, ".")
import gcode as G
from run2 import compact_neighbourhoods, stats
from aaindex import aaindex1

AA20 = G.AA20
N = int(sys.argv[1]) if len(sys.argv) > 1 else 10_000_000
BATCH = 200_000
SQUARED = (len(sys.argv) > 2 and sys.argv[2] == "sq")

W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(False, False)
src, narr, mult = compact_neighbourhoods(nbrs, frm)
n = nb + 1
Wn = W[:n, :n]; ij = np.argwhere(Wn > 0); w = Wn[ij[:, 0], ij[:, 1]]

rec = aaindex1["WOEC730101"]
pr = np.array([float(rec["values"][a]) for a in AA20])
d1 = np.abs(pr[:, None] - pr[None, :])
D20 = d1 ** 2 if SQUARED else d1
off = D20[np.triu_indices(20, 1)]
Df = G.make_D_full(D20, 0.0, nb)
th = {0.75: float(np.quantile(off, .75)), 0.90: float(np.quantile(off, .90))}
kw = dict(Df=Df, ij=ij, w=w, n_sub=n_sub, thetas=th, src=src, narr=narr, mult=mult)

ident = np.arange(n)[None, :]
sgc = {k: float(v[0]) for k, v in stats(ident, **kw).items()}
print(f"ruler: Woese polar requirement {'squared (MS0)' if SQUARED else 'absolute'}")
print(f"  SGC mean={sgc['mean_abs']:.5f}  SGC cmax={sgc['cmax']:.5f}")

rng = np.random.default_rng(20270102)
a_idx, b_idx = ij[:, 0], ij[:, 1]
below, band, done = 0, [], 0
while done < N:
    B = min(BATCH, N - done)
    P = np.tile(np.arange(n), (B, 1))
    P[:, :20] = np.argsort(rng.random((B, 20)), axis=1)
    d = Df[P[:, a_idx], P[:, b_idx]]
    m = (d * w).sum(1) / n_sub
    below += int((m <= sgc["mean_abs"]).sum())
    sel = np.abs(m - sgc["mean_abs"]) <= 0.02 * sgc["mean_abs"]
    if sel.any():
        band.append(P[sel])
    done += B
    if done % 2_000_000 == 0:
        nb_ = sum(len(x) for x in band)
        print(f"  {done/1e6:.0f}e6 codes: below={below}, band={nb_}", flush=True)

band = np.concatenate(band) if band else np.zeros((0, n), dtype=np.int64)
print(f"\n  SGC mean rank = {below}/{N} = {below/N:.3e}")
print(f"  band (+-2% of SGC mean) size = {len(band)}")

res = {"n": N, "squared": SQUARED, "mean_rank": below / N, "band_n": int(len(band)),
       "sgc": sgc}
if len(band) >= 50:
    cs = []
    for i in range(0, len(band), 25_000):
        cs.append(stats(band[i:i + 25_000], **kw)["cmax"])
    c = np.concatenate(cs)
    frac = float((c < sgc["cmax"]).mean())
    print(f"  fraction of mean-matched codes with a BETTER worst case = {frac:.4f}")
    print(f"  SGC cmax={sgc['cmax']:.4f} vs band median={float(np.median(c)):.4f}")
    res["better_worstcase"] = frac
    res["band_median_cmax"] = float(np.median(c))

    per = {}
    for li, L in enumerate(AA20):
        Dj = G.make_D_full(D20, 0.0, nb); Dj[li, :] = 0.0; Dj[:, li] = 0.0
        kj = dict(kw); kj["Df"] = Dj
        sc = float(stats(ident, **kj)["cmax"][0])
        cc = np.concatenate([stats(band[i:i+25_000], **kj)["cmax"]
                             for i in range(0, len(band), 25_000)])
        per[L] = float((cc < sc).mean())
    lo = min(per, key=per.get)
    print(f"  leave-one-out: collapses most on {lo} ({per[lo]:.3f})")
    print(f"  residues that alone push it below 0.5: "
          f"{sorted(k for k, v in per.items() if v < 0.5)}")
    print("  full: " + ", ".join(f"{k}:{v:.2f}" for k, v in
                                 sorted(per.items(), key=lambda x: x[1])))
    res["jackknife"] = per; res["min_residue"] = lo
else:
    print("  band still too small for the conditional test")
json.dump(res, open(f"./out/polar_deep_{'sq' if SQUARED else 'abs'}.json", "w"), indent=1)
