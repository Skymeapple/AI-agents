"""Does the conditional worst-case result survive the two gaps the note admits?

Gap 1: the field-standard ruler (Woese polar requirement) could not be obtained
       with provenance.
Gap 2: no mistranslation-bias weighting, which Freeland & Hurst's headline needs.

Both gaps are "we cannot get the right constants". Rather than invent them, sweep
the whole plausible region and report over what fraction of it the conclusion
holds.

  metric family    : random non-negative weightings of seven amino-acid features,
                     every one of which is derivable from the side-chain structure
                     and checkable by hand (atom counts, charge, aromaticity,
                     H-bond donors/acceptors, ring constraint).
  weighting family : per-codon-position mistranslation weights with w2 <= w1 <= w3
                     (position 2 least error-prone, position 3 most) and a
                     transition:transversion ratio kappa in [1, 6].

All of these are `assumed` with the rationale stated; none is presented as
sourced. The point is not to pick one, it is to see whether the answer depends
on the pick.
"""
import sys, json, itertools
import numpy as np
sys.path.insert(0, ".")
import gcode as G
from Bio.Data import CodonTable

AA20 = G.AA20
PURINES = set("AG")

# --- features, all derivable from the side chain and hand-checkable ----------
# aromatic ring in the side chain
AROMATIC = {a: 0 for a in AA20}
AROMATIC.update({"F": 1, "Y": 1, "W": 1, "H": 1})
# side-chain hydrogen-bond donors (N-H / O-H / S-H protons)
HB_DON = {"G": 0, "A": 0, "S": 1, "C": 1, "T": 1, "P": 0, "V": 0, "L": 0,
          "I": 0, "M": 0, "N": 2, "D": 1, "Q": 2, "E": 1, "K": 3, "R": 5,
          "H": 1, "F": 0, "Y": 1, "W": 1}
# side-chain hydrogen-bond acceptors (lone-pair-bearing N/O)
HB_ACC = {"G": 0, "A": 0, "S": 1, "C": 0, "T": 1, "P": 0, "V": 0, "L": 0,
          "I": 0, "M": 1, "N": 1, "D": 2, "Q": 1, "E": 2, "K": 1, "R": 1,
          "H": 1, "F": 0, "Y": 1, "W": 0}
RING_CONSTRAINT = {a: 0 for a in AA20}
RING_CONSTRAINT["P"] = 1           # only Pro locks the backbone


def feature_matrix():
    rows = []
    for a in AA20:
        c, n, o, s = G.SIDECHAIN[a]
        rows.append([c + n + o + s,            # size
                     (n + o + s) / (1.0 + c + n + o + s),   # heteroatom density
                     G.CHARGE[a],              # net charge (His assumed 0)
                     AROMATIC[a],
                     HB_DON[a],
                     HB_ACC[a],
                     RING_CONSTRAINT[a]])
    X = np.array(rows, float)
    return (X - X.mean(0)) / X.std(0)


FEATNAMES = ["size", "heteroatom_density", "charge", "aromatic",
             "hb_donors", "hb_acceptors", "ring_constraint"]


def sampled_metric(X, wfeat):
    Z = X * wfeat[None, :]
    diff = Z[:, None, :] - Z[None, :, :]
    return np.sqrt((diff ** 2).sum(-1))


# --- edge list carrying codon position and transition/transversion -----------
def edge_list():
    t = CodonTable.unambiguous_dna_by_id[1]
    codons = ["".join(p) for p in itertools.product("TCAG", repeat=3)]
    asg = {c: ("*" if c in t.stop_codons else t.forward_table[c]) for c in codons}
    lab = {a: i for i, a in enumerate(AA20)}
    srcs = [c for c in codons if asg[c] != "*"]
    src_block, edges = [], []          # edges: (src_idx, dst_label, pos, is_ti)
    for i, c in enumerate(srcs):
        src_block.append(lab[asg[c]])
        for pos in range(3):
            for b in "TCAG":
                if b == c[pos]:
                    continue
                c2 = c[:pos] + b + c[pos + 1:]
                if asg[c2] == "*":
                    continue
                is_ti = int((c[pos] in PURINES) == (b in PURINES))
                edges.append((i, lab[asg[c2]], pos, is_ti))
    e = np.array(edges, dtype=np.int64)
    return np.array(src_block), e[:, 0], e[:, 1], e[:, 2], e[:, 3], len(srcs)


def weights_for(pos, is_ti, w, kappa):
    return w[pos] * np.where(is_ti == 1, kappa, 1.0)


def run(n_metrics=120, n_perm=150_000, seed=20270102):
    rng = np.random.default_rng(seed)
    X = feature_matrix()
    src_lab, e_src, e_dst, e_pos, e_ti, n_src = edge_list()

    perms = np.tile(np.arange(20), (n_perm, 1))
    perms = np.argsort(rng.random((n_perm, 20)), axis=1)

    rows = []
    for k in range(n_metrics):
        wfeat = rng.dirichlet(np.ones(7)) * 7.0
        D = sampled_metric(X, wfeat)
        # mistranslation weighting: w2 <= w1 <= w3 = 1, kappa in [1,6]
        w1 = rng.uniform(0.05, 1.0)
        w2 = rng.uniform(0.01, w1)
        w = np.array([w1, w2, 1.0])
        kappa = rng.uniform(1.0, 6.0)
        ew = weights_for(e_pos, e_ti, w, kappa)

        def stats(P):
            a = P[:, src_lab[e_src]]
            b = P[:, e_dst]
            d = D[a, b]                              # (B, n_edges)
            mean = (d * ew).sum(1) / ew.sum()
            risk = d * ew                            # weighted per-channel risk
            cm = np.zeros((P.shape[0], n_src))
            np.maximum.at(cm.T, e_src, risk.T)       # per-codon worst channel
            return mean, cm.mean(1)

        sgc_mean, sgc_cmax = stats(np.arange(20)[None, :])
        sgc_mean, sgc_cmax = float(sgc_mean[0]), float(sgc_cmax[0])
        ms, cs = [], []
        for i in range(0, n_perm, 25_000):
            m, c = stats(perms[i:i + 25_000])
            ms.append(m); cs.append(c)
        m = np.concatenate(ms); c = np.concatenate(cs)

        mean_rank = float((m <= sgc_mean).mean())
        sel = np.abs(m - sgc_mean) <= 0.02 * sgc_mean
        band_n = int(sel.sum())
        better = float((c[sel] < sgc_cmax).mean()) if band_n >= 50 else None
        rows.append({"metric_weights": dict(zip(FEATNAMES, np.round(wfeat, 3).tolist())),
                     "w1": round(w1, 4), "w2": round(w2, 4), "kappa": round(kappa, 3),
                     "mean_rank": mean_rank, "band_n": band_n,
                     "frac_mean_matched_better_worstcase": better,
                     "cmax_rank": float((c <= sgc_cmax).mean())})
        if (k + 1) % 20 == 0:
            print(f"  {k+1}/{n_metrics}", flush=True)
    return rows


if __name__ == "__main__":
    G._check_formulas()
    nm = int(sys.argv[1]) if len(sys.argv) > 1 else 120
    rows = run(n_metrics=nm)
    json.dump(rows, open("./out/robust.json", "w"), indent=1)

    mr = np.array([r["mean_rank"] for r in rows])
    testable = [r for r in rows if r["frac_mean_matched_better_worstcase"] is not None]
    fr = np.array([r["frac_mean_matched_better_worstcase"] for r in testable])
    cr = np.array([r["cmax_rank"] for r in rows])
    print(f"\nsampled metric x mistranslation weightings: n = {len(rows)}")
    print(f"  SGC mean rank:       median {np.median(mr):.2e} "
          f"| < 0.05 in {(mr < 0.05).mean()*100:.0f}% | < 0.01 in {(mr < 0.01).mean()*100:.0f}%")
    print(f"  SGC worst-case rank: median {np.median(cr):.3f} "
          f"| < 0.05 in {(cr < 0.05).mean()*100:.0f}%")
    print(f"  band-matched testable: {len(testable)}/{len(rows)}")
    print(f"  fraction of mean-matched codes with a BETTER worst case:")
    print(f"     all sampled rulers      : median {np.median(fr):.3f}"
          f"  | >0.90 in {(fr > 0.90).mean()*100:.0f}%"
          f" | >0.50 in {(fr > 0.50).mean()*100:.0f}%")
    # The whole literature's premise is that the code LOOKS average-optimised.
    # A randomly weighted ruler usually is a bad ruler, so stratify on that.
    for thr in (0.05, 0.01, 0.001):
        sub = np.array([r["frac_mean_matched_better_worstcase"] for r in testable
                        if r["mean_rank"] < thr])
        if len(sub) >= 3:
            print(f"     rulers with mean rank <{thr:<6g}: median {np.median(sub):.3f}"
                  f"  | >0.90 in {(sub > 0.90).mean()*100:.0f}%"
                  f" | >0.50 in {(sub > 0.50).mean()*100:.0f}%   (n={len(sub)})")
        else:
            print(f"     rulers with mean rank <{thr:<6g}: n={len(sub)}, too few")
    # does the answer track any one feature weight or the weighting params?
    print("\n  Spearman of that fraction against each swept parameter:")
    def sp(x, y):
        return float(np.corrcoef(np.argsort(np.argsort(x)), np.argsort(np.argsort(y)))[0, 1])
    for f in FEATNAMES:
        v = np.array([r["metric_weights"][f] for r in testable])
        print(f"     {f:20s} {sp(v, fr):+.3f}")
    for pname in ["w1", "w2", "kappa"]:
        v = np.array([r[pname] for r in testable])
        print(f"     {pname:20s} {sp(v, fr):+.3f}")
