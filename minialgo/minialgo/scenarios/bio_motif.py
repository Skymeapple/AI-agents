"""分子生物学：在 DNA 序列里识别一段带突变的调控基序。

合成序列：一半序列在随机位置插入共识基序 ``TATAAT``（大肠杆菌 −10 区的共识
序列，Pribnow 盒），每个碱基以一定概率突变；另一半是纯背景。任务是二分类。

极简算法是生物信息学里最老的做法：滑窗数与共识序列匹配的碱基数，取最大值，
过阈值就判阳性。两个数值参数（窗长隐含在共识序列里，阈值一个）。

留出段提高突变率并改变背景碱基组成（GC 含量偏移）——这是跨物种迁移时真实会
发生的偏移。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

from ..baselines import knn_fit, linear_fit, mlp_fit
from ..harness import Scenario

CONSENSUS = np.array([3, 0, 3, 0, 0, 3])  # T A T A A T，用 0..3 表示 A C G T
SEQ_LEN = 40
N_TRAIN = 600
N_HOLDOUT = 1200


class MotifDetection(Scenario):
    key = "bio_motif"
    discipline = "分子生物学"
    task = "判断一条 40 bp 序列里是否含有带突变的 TATAAT 基序"
    metric = "分类错误率"
    shift = "训练段每碱基突变率 0.10、背景等概率；留出段突变率 0.22、GC 含量升至 0.62"
    falsifier = "若极简规则在留出段的错误率高于最好基线，判为失败"
    tolerance = 1.0

    def build(self, rng: np.random.Generator, *, holdout: bool) -> dict[str, np.ndarray]:
        n = N_HOLDOUT if holdout else N_TRAIN
        mutation = 0.22 if holdout else 0.10
        gc = 0.62 if holdout else 0.50
        probs = np.array([(1 - gc) / 2, gc / 2, gc / 2, (1 - gc) / 2])
        seqs = rng.choice(4, size=(n, SEQ_LEN), p=probs)
        labels = (rng.random(n) < 0.5).astype(float)
        for i in np.flatnonzero(labels):
            start = rng.integers(0, SEQ_LEN - len(CONSENSUS) + 1)
            motif = CONSENSUS.copy()
            hits = rng.random(len(motif)) < mutation
            motif[hits] = rng.choice(4, size=int(hits.sum()))
            seqs[i, start : start + len(motif)] = motif
        return {"X": seqs, "y": labels}

    @staticmethod
    def _kmer_features(seqs: np.ndarray, k: int = 4) -> np.ndarray:
        """4-mer 计数，共 256 维。这是生物信息学里的标准平移不变表示。

        只给独热编码对基线不公平：基序出现在随机位置，位置相关的独热特征
        很难表示“某处出现过某个短片段”。k-mer 计数不含答案，但把平移不变性
        直接交给了基线，所以这个对照比独热那一组强得多。
        """
        weights = 4 ** np.arange(k)
        n, L = seqs.shape
        codes = np.zeros((n, L - k + 1), dtype=int)
        for offset in range(L - k + 1):
            codes[:, offset] = seqs[:, offset : offset + k] @ weights
        counts = np.zeros((n, 4**k))
        for row in range(n):
            counts[row] = np.bincount(codes[row], minlength=4**k)
        return counts

    @staticmethod
    def _features(seqs: np.ndarray) -> np.ndarray:
        """独热编码展平成 160 维。基线拿到的是这个表示。"""
        one_hot = np.zeros((len(seqs), SEQ_LEN, 4))
        rows, cols = np.indices(seqs.shape)
        one_hot[rows, cols, seqs] = 1.0
        return one_hot.reshape(len(seqs), -1)

    def minimal(self) -> Callable[[np.ndarray], np.ndarray]:
        def motif_score(seqs):
            consensus = np.array([3, 0, 3, 0, 0, 3])
            best = np.zeros(len(seqs))
            for offset in range(seqs.shape[1] - 6 + 1):
                window = seqs[:, offset : offset + 6]
                best = np.maximum(best, (window == consensus).sum(axis=1))
            return (best >= 5).astype(float)

        return motif_score

    def baselines(
        self, train: dict[str, np.ndarray], rng: np.random.Generator
    ) -> dict[str, Callable[[np.ndarray], np.ndarray]]:
        F = self._features(train["X"])
        y = train["y"] * 2.0 - 1.0  # 线性/神经基线回归到 ±1，再按符号判类
        fits = {
            "常数": lambda Z: np.full(len(Z), float(train["y"].mean() > 0.5)),
            "线性分类": _threshold(linear_fit(F, y), self._features, 0.0),
            "k近邻": _threshold(knn_fit(F, y), self._features, 0.0),
            "小型神经网络": _threshold(mlp_fit(F, y, rng), self._features, 0.0),
            "4-mer+神经网络": _threshold(
                mlp_fit(self._kmer_features(train["X"]), y, rng), self._kmer_features, 0.0
            ),
        }
        return fits

    def score(self, predict: Callable[..., np.ndarray], data: dict[str, np.ndarray]) -> float:
        pred = np.asarray(predict(data["X"]), dtype=float).ravel()
        return float(np.mean((pred > 0.5) != (data["y"] > 0.5)))

    def input_summary(self, data: dict[str, np.ndarray]) -> dict[str, float]:
        seqs = data["X"]
        return {
            "gc_content": float(np.mean((seqs == 1) | (seqs == 2))),
            "positive_rate": float(data["y"].mean()),
        }


def _threshold(
    fitted: Callable[[np.ndarray], np.ndarray],
    featurise: Callable[[np.ndarray], np.ndarray],
    cut: float,
) -> Callable[[np.ndarray], np.ndarray]:
    """把回归基线包装成分类器：先做特征，再按阈值取 0/1。"""
    return lambda seqs: (fitted(featurise(seqs)) > cut).astype(float)
