"""Is the single-residue localisation itself robust, or was it metric-specific?

For each sampled ruler x mistranslation weighting, bar each amino acid in turn
from being the worst-case culprit and record which residue, if any, collapses
the effect.
"""
import sys, json, numpy as np
sys.path.insert(0, ".")
import gcode as G
from robust import feature_matrix, sampled_metric, edge_list, weights_for, FEATNAMES

AA20 = G.AA20
N_RULERS = int(sys.argv[1]) if len(sys.argv) > 1 else 20
N_PERM = 60_000

rng = np.random.default_rng(777)
X = feature_matrix()
src_lab, e_src, e_dst, e_pos, e_ti, n_src = edge_list()
perms = np.argsort(rng.random((N_PERM, 20)), axis=1)
src_of_edge = src_lab[e_src]

rows = []
for k in range(N_RULERS):
    wfeat = rng.dirichlet(np.ones(7)) * 7.0
    D = sampled_metric(X, wfeat)
    w1 = rng.uniform(0.05, 1.0); w2 = rng.uniform(0.01, w1)
    kappa = rng.uniform(1.0, 6.0)
    ew = weights_for(e_pos, e_ti, np.array([w1, w2, 1.0]), kappa)

    def stats(P, bar=None):
        a = P[:, src_of_edge]; b = P[:, e_dst]
        d = D[a, b]
        mean = (d * ew).sum(1) / ew.sum()
        risk = d * ew
        if bar is not None:
            risk = np.where((a == bar) | (b == bar), 0.0, risk)
        cm = np.zeros((P.shape[0], n_src))
        np.maximum.at(cm.T, e_src, risk.T)
        return mean, cm.mean(1)

    ident = np.arange(20)[None, :]
    ms = []
    for i in range(0, N_PERM, 20_000):
        ms.append(stats(perms[i:i + 20_000])[0])
    m = np.concatenate(ms)
    sgc_m = float(stats(ident)[0][0])
    sel = np.abs(m - sgc_m) <= 0.02 * sgc_m
    if sel.sum() < 50:
        continue
    sub = perms[sel]
    base_sgc_c = float(stats(ident)[1][0])
    base_c = stats(sub)[1]
    base = float((base_c < base_sgc_c).mean())

    per = {}
    for li, L in enumerate(AA20):
        sgc_c = float(stats(ident, bar=li)[1][0])
        c = stats(sub, bar=li)[1]
        per[L] = float((c < sgc_c).mean())
    lo = min(per, key=per.get)
    rows.append({"base": base, "band_n": int(sel.sum()), "min_residue": lo,
                 "min_value": per[lo], "per_residue": per,
                 "mean_rank": float((m <= sgc_m).mean()),
                 "metric_weights": dict(zip(FEATNAMES, np.round(wfeat, 3).tolist()))})
    print(f"  ruler {k+1}/{N_RULERS}: base={base:.3f} collapses most on "
          f"{lo} ({per[lo]:.3f}), band n={int(sel.sum())}", flush=True)

json.dump(rows, open("./out/robust_jack.json", "w"), indent=1)
print(f"\nrulers with a testable band: {len(rows)}")
if rows:
    from collections import Counter
    cnt = Counter(r["min_residue"] for r in rows)
    print("  residue that collapses the effect most, by ruler:")
    for a, n in cnt.most_common():
        print(f"     {a}: {n}")
    base = np.array([r["base"] for r in rows])
    mv = np.array([r["min_value"] for r in rows])
    drop = base - mv
    print(f"  base fraction: median {np.median(base):.3f}")
    print(f"  after barring the single most load-bearing residue: median {np.median(mv):.3f}")
    print(f"  drop: median {np.median(drop):.3f}; "
          f"drop >0.4 in {(drop > 0.4).mean()*100:.0f}% of rulers; "
          f"falls below 0.5 in {(mv < 0.5).mean()*100:.0f}%")
    # how many residues does it take? count residues whose removal drops it below 0.5
    nres = [sum(1 for v in r["per_residue"].values() if v < 0.5) for r in rows]
    print(f"  number of residues whose single removal pushes it below 0.5: "
          f"median {np.median(nres):.1f}, max {max(nres)}")
