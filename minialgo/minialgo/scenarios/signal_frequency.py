"""信号处理：从一段含噪正弦里估计频率。

极简算法是频率估计的标准做法：做一次离散傅里叶变换，找幅度谱的峰，再用峰两侧
各一个点做抛物线插值，把频率细化到谱线间隔以下。三个点、一个除法。

基线拿到的是**幅度谱**（33 维），不是原始波形——这是刻意让基线占便宜：
直接喂原始波形的话，相位的平移不变性要网络自己学，比较的就不是算法而是表示。

留出段降低信噪比并把频率挪到另一个频段，用来看插值公式的偏差是否稳定。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

from ..baselines import knn_fit, linear_fit, mlp_fit
from ..harness import Scenario

N_SAMPLES = 64  # 每段波形的采样点数
N_TRAIN = 600
N_HOLDOUT = 1200


class FrequencyEstimation(Scenario):
    key = "signal_frequency"
    discipline = "信号处理"
    task = "从 64 点含噪正弦波形估计归一化频率（周/采样点）"
    metric = "频率的均方根误差（周/采样点）"
    shift = "训练段信噪比 12 dB、频率 0.10–0.20；留出段信噪比 4 dB、频率 0.25–0.40"
    falsifier = "若极简算法在留出段的均方根误差高于最好基线，判为失败"
    tolerance = 1.0

    def build(self, rng: np.random.Generator, *, holdout: bool) -> dict[str, np.ndarray]:
        n = N_HOLDOUT if holdout else N_TRAIN
        freq = rng.uniform(0.25, 0.40, n) if holdout else rng.uniform(0.10, 0.20, n)
        snr_db = 4.0 if holdout else 12.0
        phase = rng.uniform(0.0, 2.0 * np.pi, n)
        t = np.arange(N_SAMPLES)
        clean = np.sin(2.0 * np.pi * freq[:, None] * t[None, :] + phase[:, None])
        sigma = np.sqrt(0.5 / (10.0 ** (snr_db / 10.0)))
        waves = clean + rng.normal(0.0, sigma, clean.shape)
        return {"X": waves, "y": freq, "clean": freq}

    @staticmethod
    def _features(waves: np.ndarray) -> np.ndarray:
        return np.abs(np.fft.rfft(waves, axis=1))

    def minimal(self) -> Callable[[np.ndarray], np.ndarray]:
        def estimate_frequency(waves):
            spectrum = np.abs(np.fft.rfft(waves, axis=1))
            peak = np.argmax(spectrum[:, 1:-1], axis=1) + 1
            rows = np.arange(len(waves))
            left = spectrum[rows, peak - 1]
            centre = spectrum[rows, peak]
            right = spectrum[rows, peak + 1]
            delta = 0.5 * (left - right) / (left - 2.0 * centre + right)
            return (peak + delta) / waves.shape[1]

        return estimate_frequency

    def baselines(
        self, train: dict[str, np.ndarray], rng: np.random.Generator
    ) -> dict[str, Callable[[np.ndarray], np.ndarray]]:
        F = self._features(train["X"])
        y = train["y"]
        mean = float(y.mean())
        return {
            "常数": lambda W: np.full(len(W), mean),
            "谱峰取整": lambda W: np.argmax(self._features(W)[:, 1:-1], axis=1 ) / W.shape[1] + 1.0 / W.shape[1],
            "线性回归": _on_features(linear_fit(F, y), self._features),
            "k近邻": _on_features(knn_fit(F, y), self._features),
            "小型神经网络": _on_features(mlp_fit(F, y, rng), self._features),
        }

    def score(self, predict: Callable[..., np.ndarray], data: dict[str, np.ndarray]) -> float:
        pred = np.asarray(predict(data["X"]), dtype=float).ravel()
        return float(np.sqrt(np.mean((pred - data["clean"]) ** 2)))

    def input_summary(self, data: dict[str, np.ndarray]) -> dict[str, float]:
        return {"freq_min": float(data["y"].min()), "freq_max": float(data["y"].max())}


def _on_features(
    fitted: Callable[[np.ndarray], np.ndarray], featurise: Callable[[np.ndarray], np.ndarray]
) -> Callable[[np.ndarray], np.ndarray]:
    return lambda W: fitted(featurise(W))
