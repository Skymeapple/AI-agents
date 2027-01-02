"""v2: band-matched conditional test, positive controls printed, reproducible seeds."""
import json, sys, time
import numpy as np
sys.path.insert(0, ".")
import gcode as G

# argv is parsed in __main__ only: this module is imported by the other scripts,
# which pass their own arguments.
NPERM = 200_000
NCHEAP = 2_000_000
BATCH = 25_000
OUT = "./out/results_v2.json"

METRICS = {
    "KD_hydropathy": (G.metric_kd, "sourced: Kyte & Doolittle 1982 JMB 157:105"),
    "McLachlan_chem": (lambda: G.metric_from_matrix("MCLACHLAN"),
                       "sourced: McLachlan 1971 JMB 61:409 (property-based)"),
    "Risler_struct": (lambda: G.metric_from_matrix("RISLER"),
                      "sourced: Risler et al. 1988 JMB 204:1019 (FLAG: derived from "
                      "observed substitutions in structural alignments, may be circular)"),
    "Composition": (G.metric_comp,
                    "observed: side-chain (C,N,O,S) counts + net charge, His assumed 0"),
}
TAILS = ["cmax", "F75", "F90", "gmax"]


def compact_neighbourhoods(nbrs, frm):
    """max over neighbours depends only on the SET of distinct neighbour blocks."""
    pats = {}
    for i in range(len(frm)):
        s = tuple(sorted(set(int(x) for x in nbrs[i] if x >= 0)))
        pats[(int(frm[i]), s)] = pats.get((int(frm[i]), s), 0) + 1
    keys = list(pats)
    width = max(len(k[1]) for k in keys)
    arr = np.full((len(keys), width), -1, dtype=np.int64)
    src = np.empty(len(keys), dtype=np.int64)
    mult = np.empty(len(keys), dtype=np.float64)
    for i, k in enumerate(keys):
        src[i] = k[0]
        arr[i, :len(k[1])] = k[1]
        mult[i] = pats[k]
    return src, arr, mult


def stats(perm, Df, ij, w, n_sub, thetas, src, narr, mult, want_tail=True):
    a = perm[:, ij[:, 0]]
    b = perm[:, ij[:, 1]]
    d = Df[a, b]
    out = {"mean_abs": (d * w).sum(1) / n_sub,
           "mean_sq": ((d ** 2) * w).sum(1) / n_sub}
    for q in thetas:
        out[f"F{int(q*100)}"] = ((d > thetas[q]) * w).sum(1) / n_sub
    if want_tail:
        s = perm[:, src]
        nl = perm[:, np.clip(narr, 0, None)]
        dd = Df[s[:, :, None], nl]
        dd = np.where(narr[None] >= 0, dd, -np.inf)
        m = dd.max(2)
        out["cmax"] = (m * mult).sum(1) / mult.sum()
        out["gmax"] = m.max(1)
    return out


def anneal(f, nb, mobile_stop, iters, seed):
    rng = np.random.default_rng(seed)
    k = 21 if mobile_stop else 20
    p = np.arange(nb + 1)
    cur = f(p[None, :])[0]
    best, bestp = cur, p.copy()
    for it in range(iters):
        T = (1 - it / iters) ** 2 + 1e-4
        i, j = rng.integers(0, k, 2)
        if i == j:
            continue
        p[[i, j]] = p[[j, i]]
        new = f(p[None, :])[0]
        if new <= cur or rng.random() < np.exp(-(new - cur) / (T * (abs(cur) + 1e-9))):
            cur = new
            if new < best:
                best, bestp = new, p.copy()
        else:
            p[[i, j]] = p[[j, i]]
    return bestp, float(best)


def run(mobile_stop, include_nonsense, tag, rng):
    W, nbrs, frm, n_sub, stop_b, nb = G.edge_structure(mobile_stop, include_nonsense)
    src, narr, mult = compact_neighbourhoods(nbrs, frm)
    n = nb + 1
    res = {}
    for mname, (mfun, prov) in METRICS.items():
        D20 = mfun()
        off = D20[np.triu_indices(20, 1)]
        ncost = float(off.max()) if include_nonsense else 0.0
        Df = G.make_D_full(D20, ncost, nb)
        Wn = W[:n, :n]
        ij = np.argwhere(Wn > 0)
        w = Wn[ij[:, 0], ij[:, 1]]
        thetas = {0.75: float(np.quantile(off, 0.75)),
                  0.90: float(np.quantile(off, 0.90))}
        kw = dict(Df=Df, ij=ij, w=w, n_sub=n_sub, thetas=thetas,
                  src=src, narr=narr, mult=mult)
        ident = np.arange(n)[None, :]
        sgc = {k: float(v[0]) for k, v in stats(ident, **kw).items()}

        def draw(B):
            p = np.tile(np.arange(n), (B, 1))
            k = 21 if mobile_stop else 20
            p[:, :k] = np.argsort(rng.random((B, k)), axis=1)
            return p

        acc, done = None, 0
        while done < NPERM:
            b = min(BATCH, NPERM - done)
            s = stats(draw(b), **kw)
            acc = s if acc is None else {k: np.concatenate([acc[k], s[k]]) for k in s}
            done += b
        # cheap-only, much larger ensemble, for precise mean / F ranks
        cheap, done = None, 0
        while done < NCHEAP:
            b = min(100_000, NCHEAP - done)
            s = stats(draw(b), **kw, want_tail=False)
            cheap = s if cheap is None else {k: np.concatenate([cheap[k], s[k]]) for k in s}
            done += b

        e = {"provenance": prov, "sgc": sgc, "n_perm_tail": NPERM,
             "n_perm_cheap": NCHEAP, "thetas": thetas, "nonsense_cost": ncost,
             "n_sub": n_sub}
        for k, v in acc.items():
            e[f"rank_{k}"] = float((v <= sgc[k]).mean())
        for k, v in cheap.items():
            e[f"bigrank_{k}"] = float((v <= sgc[k]).mean())
        e["ties_cmax"] = float((acc["cmax"] == sgc["cmax"]).mean())
        e["cmax_sd_over_mean"] = float(acc["cmax"].std() / acc["cmax"].mean())

        m = acc["mean_abs"]
        # (1) one-sided: codes at least as good as SGC on the mean
        sel1 = m <= sgc["mean_abs"]
        # (2) band-matched: codes whose mean is within +-2% of SGC's
        band = 0.02 * sgc["mean_abs"]
        sel2 = np.abs(m - sgc["mean_abs"]) <= band
        e["n_onesided"], e["n_band"] = int(sel1.sum()), int(sel2.sum())
        for tk in TAILS:
            v = acc[tk]
            e[f"onesided_{tk}"] = (float((v[sel1] <= sgc[tk]).mean())
                                   if sel1.sum() >= 50 else None)
            e[f"band_{tk}"] = (float((v[sel2] <= sgc[tk]).mean())
                               if sel2.sum() >= 50 else None)
            A = np.stack([m, np.ones_like(m)], 1)
            coef, *_ = np.linalg.lstsq(A, v, rcond=None)
            r = v - A @ coef
            e[f"resid_{tk}"] = float((r <= sgc[tk] - (coef[0] * sgc["mean_abs"] + coef[1])).mean())
            e[f"spearman_mean_{tk}"] = float(np.corrcoef(
                np.argsort(np.argsort(m)), np.argsort(np.argsort(v)))[0, 1])

        ctrl = {}
        for i, key in enumerate(["mean_abs", "cmax", "F90"]):
            f = lambda p, key=key: stats(p, **kw)[key]
            p_opt, val = anneal(f, nb, mobile_stop, 25_000, seed=1000 + i)
            st = {k: float(v[0]) for k, v in stats(p_opt[None, :], **kw).items()}
            ctrl[f"min_{key}"] = {"stats": st,
                                  "ranks": {k: float((acc[k] <= st[k]).mean()) for k in acc}}
        e["controls"] = ctrl
        res[mname] = e
        print(f"[{tag}/{mname}] mean={e['bigrank_mean_abs']:.2e} "
              f"cmax={e['rank_cmax']:.3f} band_cmax={e['band_cmax']} "
              f"(n={e['n_band']}) resid_cmax={e['resid_cmax']:.3f} "
              f"rho={e['spearman_mean_cmax']:.2f} ties={e['ties_cmax']:.3f} "
              f"| ctrl min_cmax->cmax_rank={ctrl['min_cmax']['ranks']['cmax']:.4f}, "
              f"mean_rank={ctrl['min_cmax']['ranks']['mean_abs']:.3f} "
              f"| ctrl min_mean->cmax_rank={ctrl['min_mean_abs']['ranks']['cmax']:.3f}",
              flush=True)
    return res


if __name__ == "__main__":
    if len(sys.argv) > 1:
        NPERM = int(sys.argv[1])
    if len(sys.argv) > 2:
        NCHEAP = int(sys.argv[2])
    G._check_formulas()
    print("side-chain formulas verified", flush=True)
    rng = np.random.default_rng(20270102)
    out, t0 = {}, time.time()
    for ms, inn, tag in [(False, False, "space0_sense"),
                         (False, True, "space0_withstop"),
                         (True, True, "mobilestop_withstop")]:
        out[tag] = run(ms, inn, tag, rng)
        print(f"-- {tag} {time.time()-t0:.0f}s", flush=True)
    json.dump(out, open(OUT, "w"), indent=1)
    print("written", OUT)
