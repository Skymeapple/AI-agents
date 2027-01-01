"""物理：大振幅单摆的周期。

真值是精确的——非线性单摆的周期有闭式解，等于第一类完全椭圆积分
``T = 4 sqrt(L/g) K(sin(theta0/2))``，用算术几何平均数值求值可以算到机器精度。

极简算法是它的二阶级数展开 ``T ≈ 2π sqrt(L/g) (1 + theta0²/16)``，任何一本
力学教材上都有。它在小角度下几乎精确，在大角度下系统性偏小——这正是要看的：
一段有正确结构但只展开到二阶的公式，在分布外偏移时怎么表现。
"""

from __future__ import annotations

import numpy as np

from ._base import RegressionScenario

G = 9.80665  # 标准重力加速度，m/s²（CGPM 第三届会议定义值）


def _elliptic_k(k: np.ndarray) -> np.ndarray:
    """第一类完全椭圆积分 K(k)，用算术几何平均迭代。"""
    a = np.ones_like(k)
    b = np.sqrt(1.0 - k**2)
    for _ in range(40):
        a, b = 0.5 * (a + b), np.sqrt(a * b)
    return np.pi / (2.0 * a)


class PendulumPeriod(RegressionScenario):
    key = "physics_pendulum"
    discipline = "物理"
    task = "由摆长与初始摆角预测非线性单摆的周期"
    metric = "周期的均方根误差（秒）"
    shift = "训练段摆角 0.1–0.8 rad（小角度），留出段 0.8–2.2 rad（大角度，分布外）"
    falsifier = "若极简公式在留出段的均方根误差高于最好基线，判为失败"
    feature_names = ("L", "theta0")

    def sample_inputs(self, n: int, rng: np.random.Generator, holdout: bool) -> np.ndarray:
        L = rng.uniform(0.2, 2.0, n)
        theta0 = rng.uniform(0.8, 2.2, n) if holdout else rng.uniform(0.1, 0.8, n)
        return np.column_stack([L, theta0])

    def truth(self, X: np.ndarray) -> np.ndarray:
        L, theta0 = X[:, 0], X[:, 1]
        return 4.0 * np.sqrt(L / G) * _elliptic_k(np.sin(theta0 / 2.0))

    def noise(self, y: np.ndarray, rng: np.random.Generator) -> np.ndarray:
        # 1% 的相对测量噪声，相当于用秒表计十个周期取平均的量级。
        return rng.normal(0.0, 0.01 * np.abs(y))

    def minimal(self):
        def pendulum_period(X):
            L, theta0 = X[:, 0], X[:, 1]
            return 2.0 * np.pi * np.sqrt(L / 9.80665) * (1.0 + theta0**2 / 16.0)

        return pendulum_period
