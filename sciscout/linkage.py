"""Exact average-linkage clustering from sparse rows, without a similarity matrix.

Discovery's dense method holds every pairwise similarity in memory, which grows
with the square of the number of works. This module clusters the same way from
the sparse feature rows instead: with dot-product similarity the total
similarity between two clusters is the dot product of their summed vectors, so
no works-by-works matrix is ever formed. Memory grows with the amount of text,
and the clusters match the dense method's except where similarities tie exactly.
"""

from __future__ import annotations

import numpy as np
import scipy.sparse as sp


# Two similarities closer than this are treated as tied. Far above floating
# point noise, far below any difference that means something.
_TIE = 1e-9


class _ChainLinkage:
    """State for clustering from sparse unit vectors without a similarity matrix.

    Rests on one identity: with dot-product similarity, the total similarity
    between two clusters is the dot product of their summed vectors. So a
    cluster is represented by its sum, and its similarity to every other
    cluster comes from one pass over the postings of the terms it contains.
    """

    def __init__(self, matrix: sp.csr_matrix) -> None:
        n = matrix.shape[0]
        self.n = n
        self.postings = matrix.tocsc()  # term -> the works containing it
        self.vectors = matrix.T.tocsc()  # column i is work i's vector
        # Summed vector per merged cluster; a singleton's is its own column.
        self.sums: dict[int, sp.csc_matrix] = {}
        self.members: dict[int, list[int]] = {i: [i] for i in range(n)}
        self.label = np.arange(n)  # work -> the cluster currently holding it
        self.sizes = np.ones(n, dtype=np.float64)
        # A cluster stops being mergeable once nothing reaches the threshold.
        self.mergeable = np.ones(n, dtype=bool)

    def _sum(self, cluster: int) -> sp.csc_matrix:
        total = self.sums.get(cluster)
        return self.vectors[:, cluster] if total is None else total

    def nearest(self, cluster: int, previous: int | None) -> tuple[int, float]:
        """The mergeable cluster most similar to ``cluster``, and that similarity.

        ``previous`` wins a tie. The chain depends on it: two clusters that are
        each other's nearest must recognise it from both sides.
        """
        to_works = self.postings @ self._sum(cluster)  # n x 1, sparse
        pair_sum = np.bincount(
            self.label[to_works.indices], weights=to_works.data, minlength=self.n
        )
        average = pair_sum / (self.sizes[cluster] * self.sizes)
        average[~self.mergeable] = -np.inf
        average[cluster] = -np.inf
        best = int(np.argmax(average))
        if previous is not None and average[previous] >= average[best] - _TIE:
            best = previous
        return best, float(average[best])

    def merge(self, a: int, b: int) -> None:
        """Merge two clusters, keeping the larger one's id so less is relabelled."""
        keep, drop = (a, b) if len(self.members[a]) >= len(self.members[b]) else (b, a)
        total = self._sum(keep) + self._sum(drop)
        self.sums.pop(drop, None)
        self.sums[keep] = total
        moved = self.members.pop(drop)
        self.label[moved] = keep
        self.members[keep].extend(moved)
        self.sizes[keep] += self.sizes[drop]
        self.mergeable[drop] = False

    def retire(self, cluster: int) -> None:
        """Mark a cluster final and free its summed vector."""
        self.mergeable[cluster] = False
        self.sums.pop(cluster, None)


def agglomerate_sparse(matrix: sp.csr_matrix, threshold: float) -> list[list[int]]:
    """Cluster from sparse row vectors, without forming a similarity matrix.

    ``matrix`` holds one L2-normalised row per work.

    This is the nearest-neighbour chain algorithm. Follow each cluster to its
    nearest neighbour, and that one to its own, until two clusters name each
    other; merge those and carry on from what is left of the chain. It reaches
    the same clusters as merging the globally closest pair each time because
    average linkage is reducible: merging two clusters never brings the result
    closer to a third than the closer of the two already was. That same
    property makes the threshold safe to apply early -- a cluster whose nearest
    neighbour is below the threshold can never merge above it, so it is retired
    on the spot.
    """
    linkage = _ChainLinkage(matrix)
    chain: list[int] = []
    start = 0
    while True:
        if not chain:
            # Every mergeable cluster has an id at or after ``start``.
            while start < linkage.n and not linkage.mergeable[start]:
                start += 1
            if start == linkage.n:
                break
            chain.append(start)
        tip = chain[-1]
        previous = chain[-2] if len(chain) > 1 else None
        nearest, value = linkage.nearest(tip, previous)
        if not np.isfinite(value) or value < threshold:
            linkage.retire(chain.pop())
        elif nearest == previous:
            del chain[-2:]
            linkage.merge(tip, nearest)
        else:
            chain.append(nearest)
    # Corpus order, within and between clusters, so the result does not depend
    # on the order merges happened to occur in.
    return sorted(sorted(members) for members in linkage.members.values())
