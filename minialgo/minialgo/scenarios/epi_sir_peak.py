"""流行病学：SIR 模型的感染高峰时间。

真值是 SIR 方程组的数值解（四阶 Runge–Kutta，步长足够小）。极简算法是早期
指数增长的 logistic 近似：疫情在高峰前近似按 ``exp(gamma (R0-1) t)`` 增长，
高峰大约出现在感染者占比达到 ``1 - 1/R0`` 的时刻，整理得一个对数除法式。

留出段把 R0 压到接近 1。这是这个近似已知会失效的区域——增长慢到“早期指数”
阶段和高峰重叠，近似的前提不成立。选这个偏移就是为了让场景有输的可能。
"""

from __future__ import annotations

import numpy as np

from ._base import RegressionScenario

DT = 0.05  # 积分步长（天）
T_MAX = 2000.0  # 最长积分时间（天），足以覆盖 R0 接近 1 的慢疫情


def _sir_peak_day(R0: float, gamma: float, i0: float) -> float:
    """数值求解 SIR，返回感染者占比达到最大的时刻（天）。"""
    beta = R0 * gamma
    s, i = 1.0 - i0, i0
    t, best_i, best_t = 0.0, i, 0.0
    steps = int(T_MAX / DT)
    for _ in range(steps):
        ds1, di1 = -beta * s * i, beta * s * i - gamma * i
        s2, i2 = s + 0.5 * DT * ds1, i + 0.5 * DT * di1
        ds2, di2 = -beta * s2 * i2, beta * s2 * i2 - gamma * i2
        s3, i3 = s + 0.5 * DT * ds2, i + 0.5 * DT * di2
        ds3, di3 = -beta * s3 * i3, beta * s3 * i3 - gamma * i3
        s4, i4 = s + DT * ds3, i + DT * di3
        ds4, di4 = -beta * s4 * i4, beta * s4 * i4 - gamma * i4
        s += DT * (ds1 + 2 * ds2 + 2 * ds3 + ds4) / 6.0
        i += DT * (di1 + 2 * di2 + 2 * di3 + di4) / 6.0
        t += DT
        if i > best_i:
            best_i, best_t = i, t
        elif i < best_i * 0.5 and t > best_t:
            break
    return best_t


class SIRPeak(RegressionScenario):
    key = "epi_sir_peak"
    discipline = "流行病学"
    task = "由基本再生数、恢复率与初始感染比例预测流行高峰出现的天数"
    metric = "高峰时间的均方根误差（天）"
    shift = "训练段 R0 1.6–4.0，留出段 R0 1.05–1.6（逼近阈值，近似的前提失效）"
    falsifier = "若极简公式在留出段的均方根误差高于最好基线，判为失败"
    feature_names = ("R0", "gamma", "log10_i0")

    def sample_inputs(self, n: int, rng: np.random.Generator, holdout: bool) -> np.ndarray:
        R0 = rng.uniform(1.05, 1.6, n) if holdout else rng.uniform(1.6, 4.0, n)
        gamma = rng.uniform(0.1, 0.4, n)  # 1/天，对应 2.5–10 天的传染期
        log10_i0 = rng.uniform(-6.0, -3.0, n)
        return np.column_stack([R0, gamma, log10_i0])

    def truth(self, X: np.ndarray) -> np.ndarray:
        return np.array([_sir_peak_day(r, g, 10.0**li) for r, g, li in X])

    def minimal(self):
        def sir_peak_day(X):
            R0, gamma, log10_i0 = X[:, 0], X[:, 1], X[:, 2]
            growth = gamma * (R0 - 1.0)
            target = (1.0 - 1.0 / R0) / (10.0**log10_i0)
            return np.log(target) / growth

        return sir_peak_day
