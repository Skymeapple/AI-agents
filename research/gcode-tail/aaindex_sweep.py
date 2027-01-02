"""The ruler problem, answered with the real rulers.

The first note's largest admitted gap was that Woese's polar requirement - the
scale the field's headline results rest on - could not be obtained with
provenance, so a synthetic feature family stood in for it. Both are fixed here:

  sourced: Woese C.R., 'Evolution of genetic code', Naturwissenschaften 60:447-459
           (1973), PMID 4588588, via AAindex1 WOEC730101
  sourced: AAindex1 (Kawashima & Kanehisa), 566 published amino-acid property
           scales, via the `aaindex` package

Step 1 reproduces the literature's own setting on polar requirement, as a sanity
check against Haig & Hurst (1991) and Freeland & Hurst (1998).
Step 2 sweeps every usable published scale and reports the distribution of the
conditional worst-case statistic, instead of arguing about which scale is right.

Scales derived from observed substitutions or from the code itself are excluded
by keyword, because using them would be circular (Di Giulio 2001).
"""
import sys, json, re
import numpy as np
sys.path.insert(0, ".")
import gcode as G
from run2 import compact_neighbourhoods, stats
from aaindex import aaindex1

AA20 = G.AA20
EXCLUDE = re.compile(
    r"mutabilit|substitut|genetic code|codon|mutation|pam|dayhoff|"
    r"relative frequency of occurrence|exchange|replacement",
    re.I)


def usable_scales():
    """Published scales with all 20 values, excluding circular ones."""
    out = {}
    for acc in aaindex1.record_codes():
        r = aaindex1[acc]
        v = r["values"]
        try:
            vals = np.array([float(v[a]) for a in AA20])
        except (KeyError, TypeError, ValueError):
            continue
        if not np.all(np.isfinite(vals)) or vals.std() == 0:
            continue
        desc = r.get("description", "") or ""
        if EXCLUDE.search(desc):
            continue
        out[acc] = (vals, desc, r.get("references", ""), r.get("pmid", ""))
    return out


def setup(include_nonsense=False):
    W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(False, include_nonsense)
    src, narr, mult = compact_neighbourhoods(nbrs, frm)
    n = nb + 1
    Wn = W[:n, :n]
    ij = np.argwhere(Wn > 0)
    w = Wn[ij[:, 0], ij[:, 1]]
    return dict(ij=ij, w=w, n_sub=n_sub, src=src, narr=narr, mult=mult), nb, n


def analyse(vals, squared, base, nb, n, perms, jack=False):
    d1 = np.abs(vals[:, None] - vals[None, :])
    D20 = d1 ** 2 if squared else d1
    off = D20[np.triu_indices(20, 1)]
    Df = G.make_D_full(D20, 0.0, nb)
    th = {0.75: float(np.quantile(off, .75)), 0.90: float(np.quantile(off, .90))}
    kw = dict(Df=Df, thetas=th, **base)
    sgc = {k: float(v[0]) for k, v in stats(np.arange(n)[None, :], **kw).items()}
    ms, cs = [], []
    for i in range(0, len(perms), 25_000):
        s = stats(perms[i:i + 25_000], **kw)
        ms.append(s["mean_abs"]); cs.append(s["cmax"])
    m = np.concatenate(ms); c = np.concatenate(cs)
    sel = np.abs(m - sgc["mean_abs"]) <= 0.02 * sgc["mean_abs"]
    res = {"mean_rank": float((m <= sgc["mean_abs"]).mean()),
           "cmax_rank": float((c <= sgc["cmax"]).mean()),
           "band_n": int(sel.sum()),
           "better_worstcase": (float((c[sel] < sgc["cmax"]).mean())
                                if sel.sum() >= 50 else None),
           "sgc_cmax": sgc["cmax"],
           "band_median_cmax": (float(np.median(c[sel])) if sel.sum() >= 50 else None)}
    if jack and sel.sum() >= 50:
        sub = perms[sel]
        per = {}
        for li, L in enumerate(AA20):
            Dj = G.make_D_full(D20, 0.0, nb)
            Dj[li, :] = 0.0; Dj[:, li] = 0.0
            kj = dict(Df=Dj, thetas=th, **base)
            sc = float(stats(np.arange(n)[None, :], **kj)["cmax"][0])
            cc = stats(sub, **kj)["cmax"]
            per[L] = float((cc < sc).mean())
        res["jackknife"] = per
        res["min_residue"] = min(per, key=per.get)
        res["min_value"] = per[res["min_residue"]]
    return res


if __name__ == "__main__":
    G._check_formulas()
    NPERM = int(sys.argv[1]) if len(sys.argv) > 1 else 200_000
    rng = np.random.default_rng(20270102)
    perms = np.argsort(rng.random((NPERM, 20)), axis=1)
    base, nb, n = setup()

    # ---- step 1: the field's own ruler -------------------------------------
    r = aaindex1["WOEC730101"]
    pr = np.array([float(r["values"][a]) for a in AA20])
    print("=== Woese polar requirement (AAindex WOEC730101) ===")
    print(f"  {r['references']}  PMID {r['pmid']}")
    print(f"  values: " + ", ".join(f"{a}{pr[i]:g}" for i, a in enumerate(AA20)))
    out = {}
    for sq in (False, True):
        a = analyse(pr, sq, base, nb, n, perms, jack=True)
        tag = "squared (MS0, as Haig & Hurst)" if sq else "absolute"
        print(f"\n  -- {tag}, N={NPERM}")
        print(f"     SGC mean rank      : {a['mean_rank']:.2e}")
        print(f"     SGC worst-case rank: {a['cmax_rank']:.3f}")
        if a["better_worstcase"] is not None:
            print(f"     band n={a['band_n']}: mean-matched codes with a BETTER"
                  f" worst case = {a['better_worstcase']:.4f}")
            print(f"     SGC cmax={a['sgc_cmax']:.4f} vs band median"
                  f"={a['band_median_cmax']:.4f}")
            print(f"     leave-one-out collapses most on {a['min_residue']}"
                  f" ({a['min_value']:.3f}); residues that alone push it <0.5: "
                  f"{sorted(k for k,v in a['jackknife'].items() if v < 0.5)}")
        out["polar_requirement_sq" if sq else "polar_requirement_abs"] = a

    # ---- step 2: every usable published scale -------------------------------
    scales = usable_scales()
    print(f"\n=== sweep over published AAindex1 scales: {len(scales)} usable "
          f"of {aaindex1.num_records()} ===")
    rows = []
    for i, (acc, (vals, desc, ref, pmid)) in enumerate(sorted(scales.items())):
        a = analyse(vals, False, base, nb, n, perms)
        a.update({"acc": acc, "description": desc})
        rows.append(a)
        if (i + 1) % 100 == 0:
            print(f"  {i+1}/{len(scales)}", flush=True)
    json.dump({"polar_requirement": out, "sweep": rows},
              open("./out/aaindex_sweep.json", "w"), indent=1)

    mr = np.array([r_["mean_rank"] for r_ in rows])
    test = [r_ for r_ in rows if r_["better_worstcase"] is not None]
    fr = np.array([r_["better_worstcase"] for r_ in test])
    print(f"\n  SGC mean rank across published scales: median {np.median(mr):.2e}"
          f" | <0.05 in {(mr<0.05).mean()*100:.0f}% | <0.01 in {(mr<0.01).mean()*100:.0f}%")
    print(f"  band-matched testable: {len(test)}/{len(rows)}")
    print(f"  fraction of mean-matched codes with a BETTER worst case:")
    print(f"     all testable scales        : median {np.median(fr):.3f}"
          f" | >0.90 in {(fr>0.90).mean()*100:.0f}% | >0.50 in {(fr>0.50).mean()*100:.0f}%")
    for thr in (0.05, 0.01):
        sub = np.array([r_["better_worstcase"] for r_ in test if r_["mean_rank"] < thr])
        if len(sub) >= 3:
            print(f"     scales with mean rank <{thr:<5g}: median {np.median(sub):.3f}"
                  f" | >0.90 in {(sub>0.90).mean()*100:.0f}%"
                  f" | >0.50 in {(sub>0.50).mean()*100:.0f}%   (n={len(sub)})")
    top = sorted(test, key=lambda r_: r_["mean_rank"])[:12]
    print("\n  the 12 published scales on which the SGC looks most average-optimised:")
    for r_ in top:
        print(f"     {r_['acc']}  mean={r_['mean_rank']:.1e}  "
              f"better_worstcase={r_['better_worstcase']:.3f}  {r_['description'][:52]}")
