"""Tail-vs-mean optimality of the standard genetic code.

Question: conditional on how extreme the standard genetic code (SGC) is on the
MEAN physicochemical damage of single-nucleotide substitutions, is it also
extreme in the TAIL of that damage distribution?

Provenance of every input:
  sourced  - NCBI translation table 1            (Bio.Data.CodonTable)
  sourced  - Kyte & Doolittle 1982 JMB 157:105   (Bio.SeqUtils.ProtParamData.kd)
  sourced  - McLachlan 1971 JMB 61:409           (Bio.Align.substitution_matrices MCLACHLAN)
  sourced  - Risler et al. 1988 JMB 204:1019     (ditto RISLER; flagged possibly circular)
  observed - side-chain atom counts, derived below from molecular formulas and
             checked against them in `_check_formulas`
  assumed  - net charge of His at pH 7.4 (taken as 0; sensitivity reported)

Deliberately NOT used: PAM/BLOSUM/GONNET/DAYHOFF/BENNER (derived from observed
substitution frequencies, hence circular w.r.t. the genetic code - Di Giulio
2001 JTB; Knight thesis), and the GENETIC matrix (derived from the code itself).
"""

import numpy as np
from Bio.Data import CodonTable
from Bio.SeqUtils import ProtParamData
from Bio.Align import substitution_matrices

AA20 = "ACDEFGHIKLMNPQRSTVWY"

# --- observed: side-chain composition, from the standard molecular formulas ---
# R-group atom counts (C, N, O, S).  Backbone of a free amino acid is C2 N1 O2,
# so R = formula - (C2,N1,O2).  Checked in _check_formulas below.
SIDECHAIN = {
    "G": (0, 0, 0, 0), "A": (1, 0, 0, 0), "S": (1, 0, 1, 0), "C": (1, 0, 0, 1),
    "T": (2, 0, 1, 0), "P": (3, 0, 0, 0), "V": (3, 0, 0, 0), "L": (4, 0, 0, 0),
    "I": (4, 0, 0, 0), "M": (3, 0, 0, 1), "N": (2, 1, 1, 0), "D": (2, 0, 2, 0),
    "Q": (3, 1, 1, 0), "E": (3, 0, 2, 0), "K": (4, 1, 0, 0), "R": (4, 3, 0, 0),
    "H": (4, 2, 0, 0), "F": (7, 0, 0, 0), "Y": (7, 0, 1, 0), "W": (9, 1, 0, 0),
}
# Published molecular formulas (C, N, O, S) of the free amino acids, used only
# to verify SIDECHAIN; any typo in either table shows up as a mismatch.
FORMULA = {
    "G": (2, 1, 2, 0), "A": (3, 1, 2, 0), "S": (3, 1, 3, 0), "C": (3, 1, 2, 1),
    "T": (4, 1, 3, 0), "P": (5, 1, 2, 0), "V": (5, 1, 2, 0), "L": (6, 1, 2, 0),
    "I": (6, 1, 2, 0), "M": (5, 1, 2, 1), "N": (4, 2, 3, 0), "D": (4, 1, 4, 0),
    "Q": (5, 2, 3, 0), "E": (5, 1, 4, 0), "K": (6, 2, 2, 0), "R": (6, 4, 2, 0),
    "H": (6, 3, 2, 0), "F": (9, 1, 2, 0), "Y": (9, 1, 3, 0), "W": (11, 2, 2, 0),
}
CHARGE = {a: 0.0 for a in AA20}
CHARGE.update({"D": -1.0, "E": -1.0, "K": 1.0, "R": 1.0})  # His assumed 0


def _check_formulas():
    bad = []
    for a in AA20:
        c, n, o, s = SIDECHAIN[a]
        if (c + 2, n + 1, o + 2, s) != FORMULA[a]:
            bad.append(a)
    if bad:
        raise AssertionError(f"side-chain/formula mismatch for {bad}")


# ---------------------------------------------------------------- metrics ---
def metric_kd():
    v = np.array([ProtParamData.kd[a] for a in AA20])
    return np.abs(v[:, None] - v[None, :])


def metric_from_matrix(name):
    m = substitution_matrices.load(name)
    idx = [m.alphabet.index(a) for a in AA20]
    sim = np.asarray(m)[np.ix_(idx, idx)].astype(float)
    if name == "RISLER":          # already a distance-like dissimilarity? no:
        sim = sim                 # RISLER is a similarity score, same handling
    d = sim.max() - sim
    np.fill_diagonal(d, 0.0)
    return d


def metric_comp(his_charge=0.0):
    ch = dict(CHARGE)
    ch["H"] = his_charge
    heavy, hetero, charge = [], [], []
    for a in AA20:
        c, n, o, s = SIDECHAIN[a]
        tot = c + n + o + s
        heavy.append(tot)
        hetero.append((n + o + s) / (1.0 + tot))
        charge.append(ch[a])
    X = np.stack([np.array(heavy, float), np.array(hetero, float),
                  np.array(charge, float)], axis=1)
    X = (X - X.mean(0)) / X.std(0)
    diff = X[:, None, :] - X[None, :, :]
    return np.sqrt((diff ** 2).sum(-1))


# ------------------------------------------------------------ code layout ---
def code_layout(mobile_stop=False):
    """Return block structure of NCBI table 1.

    blocks: list of label -> list of codons.  The first `n_aa` blocks are the
    amino-acid blocks of the SGC (Freeland & Hurst 'Space 0': one block per
    amino acid, so the two Ser blocks stay fused, as in the literature).
    If mobile_stop, the stop block is an extra permutable block.
    """
    t = CodonTable.unambiguous_dna_by_id[1]
    codons = ["".join(p) for p in __import__("itertools").product("TCAG", repeat=3)]
    assign = {}
    for c in codons:
        assign[c] = "*" if c in t.stop_codons else t.forward_table[c]
    labels = list(AA20) + ["*"]
    block_of = {c: labels.index(assign[c]) for c in codons}
    n_blocks = 21 if mobile_stop else 20
    return codons, assign, block_of, labels, n_blocks


def edge_structure(mobile_stop=False, include_nonsense=False):
    """Codon-graph edges as (block_a, block_b) pairs.

    Returns
      W      : (nb, nb) counts of ordered substitutions between blocks
      nbrs   : (n_from, 9) block index of each neighbour, for per-codon maxima
      frm    : (n_from,)  block index of each source codon
      n_sub  : total number of substitutions counted
    """
    codons, assign, block_of, labels, nb = code_layout(mobile_stop)
    stop_b = labels.index("*")
    srcs = [c for c in codons if assign[c] != "*"]
    W = np.zeros((nb + 1, nb + 1))
    frm, nbrs = [], []
    for c in srcs:
        row = []
        for pos in range(3):
            for base in "TCAG":
                if base == c[pos]:
                    continue
                c2 = c[:pos] + base + c[pos + 1:]
                if assign[c2] == "*" and not include_nonsense:
                    continue
                W[block_of[c], block_of[c2]] += 1
                row.append(block_of[c2])
        frm.append(block_of[c])
        nbrs.append(row)
    width = max(len(r) for r in nbrs)
    arr = np.full((len(nbrs), width), -1, dtype=np.int64)
    for i, r in enumerate(nbrs):
        arr[i, :len(r)] = r
    return W, arr, np.array(frm), int(W.sum()), stop_b, nb


# ------------------------------------------------------------- statistics ---
def make_D_full(D20, nonsense_cost, nb):
    """Embed the 20x20 amino-acid distance into a (nb+1) block-label space."""
    n = nb + 1
    Df = np.zeros((n, n))
    Df[:20, :20] = D20
    Df[20, :] = nonsense_cost
    Df[:, 20] = nonsense_cost
    Df[20, 20] = 0.0
    return Df


def stats_for(perm_labels, Df, W, nbrs, frm, n_sub, thetas):
    """perm_labels: (B, n) mapping block -> label index."""
    B = perm_labels.shape[0]
    n = Df.shape[0]
    # mean damage, from block-pair weights only (exact, cheap)
    Wn = W[:n, :n]
    ij = np.argwhere(Wn > 0)
    w = Wn[ij[:, 0], ij[:, 1]]
    a = perm_labels[:, ij[:, 0]]
    b = perm_labels[:, ij[:, 1]]
    d = Df[a, b]                               # (B, n_pairs)
    mean_abs = (d * w).sum(1) / n_sub
    mean_sq = ((d ** 2) * w).sum(1) / n_sub
    frac = {f"F{int(q*100)}": ((d > thetas[q]) * w).sum(1) / n_sub
            for q in thetas}
    # per-codon worst case
    src = perm_labels[:, frm]                  # (B, n_src)
    nb_lab = np.where(nbrs >= 0, perm_labels[:, np.clip(nbrs, 0, None)], 0)
    dd = Df[src[:, :, None], nb_lab]
    dd = np.where(nbrs[None, :, :] >= 0, dd, -np.inf)
    cmax = dd.max(2).mean(1)
    gmax = dd.max((1, 2))
    out = {"mean_abs": mean_abs, "mean_sq": mean_sq, "cmax": cmax, "gmax": gmax}
    out.update(frac)
    return out
