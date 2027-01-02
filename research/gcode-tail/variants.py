"""Do the 27 natural genetic codes leave the trace the Arg/Ser result predicts?

Predictions fixed before running: PREREGISTRATION2.md.

  P1  Among SENSE codons reassigned in natural variant codes relative to NCBI
      table 1, the share belonging to the SGC's Arg or Ser blocks exceeds their
      share of sense codons (12/61 = 19.7%).  Bet: >= 40%.
  P2  Standardised against the block-preserving null, variant codes move the
      WORST-CASE statistic more than the MEAN statistic.

Data: all NCBI translation tables, via Bio.Data.CodonTable (sourced: NCBI).
"""
import sys, json, itertools
import numpy as np
sys.path.insert(0, ".")
import gcode as G
from robust import feature_matrix, sampled_metric, weights_for, FEATNAMES
from Bio.Data import CodonTable

AA20 = G.AA20
PURINES = set("AG")
CODONS = ["".join(p) for p in itertools.product("TCAG", repeat=3)]


def assignment(tid):
    t = CodonTable.unambiguous_dna_by_id[tid]
    return {c: ("*" if c in t.stop_codons else t.forward_table[c]) for c in CODONS}


def graph(asg):
    """Edges of the codon graph under an arbitrary assignment."""
    lab = {a: i for i, a in enumerate(AA20)}
    srcs = [c for c in CODONS if asg[c] != "*"]
    idx = {c: i for i, c in enumerate(srcs)}
    s_lab, d_lab, pos_, ti_, s_i = [], [], [], [], []
    for c in srcs:
        for pos in range(3):
            for b in "TCAG":
                if b == c[pos]:
                    continue
                c2 = c[:pos] + b + c[pos + 1:]
                if asg[c2] == "*":
                    continue
                s_i.append(idx[c]); s_lab.append(lab[asg[c]]); d_lab.append(lab[asg[c2]])
                pos_.append(pos); ti_.append(int((c[pos] in PURINES) == (b in PURINES)))
    return (np.array(s_i), np.array(s_lab), np.array(d_lab),
            np.array(pos_), np.array(ti_), len(srcs))


def evaluate(asg, D, w, kappa):
    s_i, s_lab, d_lab, pos_, ti_, n_src = graph(asg)
    ew = weights_for(pos_, ti_, w, kappa)
    d = D[s_lab, d_lab]
    mean = float((d * ew).sum() / ew.sum())
    risk = d * ew
    cm = np.zeros(n_src)
    np.maximum.at(cm, s_i, risk)
    return mean, float(cm.mean())


def sgc_null(D, w, kappa, n_perm, rng):
    """Block-preserving null over the SGC: permute the 20 amino acids."""
    asg = assignment(1)
    s_i, s_lab, d_lab, pos_, ti_, n_src = graph(asg)
    ew = weights_for(pos_, ti_, w, kappa)
    P = np.argsort(rng.random((n_perm, 20)), axis=1)
    a = P[:, s_lab]; b = P[:, d_lab]
    d = D[a, b]
    mean = (d * ew).sum(1) / ew.sum()
    risk = d * ew
    cm = np.zeros((n_perm, n_src))
    np.maximum.at(cm.T, s_i, risk.T)
    return mean, cm.mean(1)


# ----------------------------------------------------------------- P1 ------
def p1():
    base = assignment(1)
    arg_ser = {c for c in CODONS if base[c] in ("R", "S")}
    assert len(arg_ser) == 12, len(arg_ser)
    per_table, sense_hits, sense_tot = {}, 0, 0
    stop_involved = 0
    uniq_sense = set()
    for tid in sorted(CodonTable.unambiguous_dna_by_id):
        if tid == 1:
            continue
        a = assignment(tid)
        diff = [c for c in CODONS if a[c] != base[c]]
        ss = [c for c in diff if a[c] != "*" and base[c] != "*"]
        st = [c for c in diff if a[c] == "*" or base[c] == "*"]
        hit = [c for c in ss if c in arg_ser]
        per_table[tid] = {"name": CodonTable.unambiguous_dna_by_id[tid].names[0],
                          "sense_reassigned": ss, "in_arg_or_ser": hit,
                          "stop_involved": st,
                          "changes": {c: f"{base[c]}->{a[c]}" for c in diff}}
        sense_hits += len(hit); sense_tot += len(ss); stop_involved += len(st)
        for c in ss:
            uniq_sense.add((c, base[c], a[c]))
    uq = [x for x in uniq_sense if x[0] in arg_ser]
    return per_table, sense_hits, sense_tot, stop_involved, len(uq), len(uniq_sense)


# ----------------------------------------------------------------- P2 ------
def p2(n_rulers=30, n_perm=60_000, seed=4242):
    rng = np.random.default_rng(seed)
    X = feature_matrix()
    tids = [t for t in sorted(CodonTable.unambiguous_dna_by_id) if t != 1]
    zm = {t: [] for t in tids}
    zc = {t: [] for t in tids}
    for k in range(n_rulers):
        wfeat = rng.dirichlet(np.ones(7)) * 7.0
        D = sampled_metric(X, wfeat)
        w1 = rng.uniform(0.05, 1.0); w2v = rng.uniform(0.01, w1)
        w = np.array([w1, w2v, 1.0]); kappa = rng.uniform(1.0, 6.0)
        nm, nc = sgc_null(D, w, kappa, n_perm, rng)
        sm, sc = evaluate(assignment(1), D, w, kappa)
        for t in tids:
            vm, vc = evaluate(assignment(t), D, w, kappa)
            zm[t].append((vm - sm) / nm.std())
            zc[t].append((vc - sc) / nc.std())
        if (k + 1) % 10 == 0:
            print(f"  ruler {k+1}/{n_rulers}", flush=True)
    return zm, zc


if __name__ == "__main__":
    G._check_formulas()
    per_table, hits, tot, stops, uq_hits, uq_tot = p1()
    print("=== P1: are reassigned sense codons concentrated in Arg/Ser blocks? ===")
    print(f"  sense codons reassigned across the 26 variant tables: {tot}")
    print(f"     of which in the SGC's Arg or Ser blocks: {hits}"
          f"  = {100*hits/tot:.1f}%   (null expectation 12/61 = 19.7%)")
    print(f"  de-duplicated distinct sense reassignments: {uq_tot}, "
          f"in Arg/Ser: {uq_hits} = {100*uq_hits/uq_tot:.1f}%")
    print(f"  (changes involving a stop codon, counted separately: {stops})")
    print("\n  per table:")
    for tid, d in per_table.items():
        if d["sense_reassigned"]:
            marks = ", ".join(f"{c}:{d['changes'][c]}"
                              + ("*" if c in d["in_arg_or_ser"] else "")
                              for c in d["sense_reassigned"])
            print(f"     {tid:>2} {d['name'][:34]:34s} {marks}")
    json.dump({str(k): {kk: vv for kk, vv in v.items()} for k, v in per_table.items()},
              open("./out/variants_p1.json", "w"), indent=1)

    nr = int(sys.argv[1]) if len(sys.argv) > 1 else 30
    print(f"\n=== P2: do variants move the worst case more than the mean? "
          f"({nr} sampled rulers) ===")
    zm, zc = p2(n_rulers=nr)
    am = np.array([np.median(np.abs(zm[t])) for t in zm])
    ac = np.array([np.median(np.abs(zc[t])) for t in zc])
    print(f"  median over tables of |z_mean|      : {np.median(am):.3f}")
    print(f"  median over tables of |z_worstcase| : {np.median(ac):.3f}")
    print(f"  tables where |z_worstcase| > |z_mean|: {(ac > am).sum()}/{len(ac)}")
    print("\n  per table (median |z| over rulers):")
    for t, a, b in sorted(zip(zm.keys(), am, ac), key=lambda x: -x[2]):
        print(f"     {t:>2}  z_mean={a:6.2f}   z_worst={b:6.2f}"
              f"   {'WORST moves more' if b > a else ''}")
    json.dump({"z_mean": {str(k): list(map(float, v)) for k, v in zm.items()},
               "z_worst": {str(k): list(map(float, v)) for k, v in zc.items()}},
              open("./out/variants_p2.json", "w"), indent=1)
