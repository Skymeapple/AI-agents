"""回归类场景的公共部分。

回归类场景长得都一样：抽一批输入，算出真值，加上噪声，然后问一段公式和一个
神经网络谁在留出段上更准。差别只在输入怎么抽、真值怎么算。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

from ..baselines import regression_baselines
from ..harness import Scenario

# 训练段与留出段的样本量。留出段取大一些，让留出误差本身的抽样噪声小于
# 算法之间的差距。
N_TRAIN = 600
N_HOLDOUT = 1200


class RegressionScenario(Scenario):
    """输入 -> 标量真值的场景。子类实现 ``sample_inputs`` 与 ``truth``。"""

    tolerance = 1.0
    feature_names: tuple[str, ...] = ()

    def sample_inputs(self, n: int, rng: np.random.Generator, holdout: bool) -> np.ndarray:
        raise NotImplementedError

    def truth(self, X: np.ndarray) -> np.ndarray:
        """无噪声的真值。"""
        raise NotImplementedError

    def noise(self, y: np.ndarray, rng: np.random.Generator) -> np.ndarray:
        """观测噪声。默认无噪声，子类按场景覆盖。"""
        return np.zeros_like(y)

    def build(self, rng: np.random.Generator, *, holdout: bool) -> dict[str, np.ndarray]:
        n = N_HOLDOUT if holdout else N_TRAIN
        X = self.sample_inputs(n, rng, holdout)
        clean = self.truth(X)
        return {"X": X, "y": clean + self.noise(clean, rng), "clean": clean}

    def baselines(
        self, train: dict[str, np.ndarray], rng: np.random.Generator
    ) -> dict[str, Callable[[np.ndarray], np.ndarray]]:
        return regression_baselines(train["X"], train["y"], rng)

    def score(self, predict: Callable[..., np.ndarray], data: dict[str, np.ndarray]) -> float:
        """对**无噪声真值**的均方根误差。

        对真值而不是对含噪观测打分，是因为这里问的是“算法有没有抓住规律”，
        而不是“算法有没有把噪声也背下来”。噪声只进训练段，用来考验拟合。
        """
        pred = np.asarray(predict(data["X"]), dtype=float).ravel()
        return float(np.sqrt(np.mean((pred - data["clean"]) ** 2)))

    def input_summary(self, data: dict[str, np.ndarray]) -> dict[str, float]:
        X = np.atleast_2d(data["X"])
        out: dict[str, float] = {}
        for i, name in enumerate(self.feature_names or tuple(f"x{i}" for i in range(X.shape[1]))):
            out[f"{name}_min"] = float(X[:, i].min())
            out[f"{name}_max"] = float(X[:, i].max())
        return out
