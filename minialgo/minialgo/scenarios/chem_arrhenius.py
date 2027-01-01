"""化学：反应速率常数随温度的变化。

真值用碰撞理论的形式 ``k = A (T/T0)^0.5 exp(-Ea/RT)``，比教科书的 Arrhenius 式多一个
随温度缓慢变化的前因子（在参考温度 300 K 处归一，所以差别是“缓慢偏离”而不是
一个平白加上去的大偏移）。极简算法只写 Arrhenius 式，所以它结构上**不完全正确**，
在温度外推时会带一个系统偏差。这是刻意的：场景要问的不是“公式对不对”，
而是“一个结构近似正确的公式，和一个结构完全不对但拟合得很好的网络，
在分布外谁输得少”。
"""

from __future__ import annotations

import numpy as np

from ._base import RegressionScenario

R_GAS = 8.314462618  # 摩尔气体常数，J/(mol·K)（CODATA 2018，SI 定义值）


class ArrheniusRate(RegressionScenario):
    key = "chem_arrhenius"
    discipline = "化学"
    task = "由温度、活化能与指前因子预测反应速率常数的对数"
    metric = "ln k 的均方根误差"
    shift = "训练段 300–450 K，留出段 450–700 K（外推到高温）"
    falsifier = "若极简公式在留出段的均方根误差高于最好基线，判为失败"
    feature_names = ("T", "Ea", "lnA")

    def sample_inputs(self, n: int, rng: np.random.Generator, holdout: bool) -> np.ndarray:
        T = rng.uniform(450.0, 700.0, n) if holdout else rng.uniform(300.0, 450.0, n)
        Ea = rng.uniform(40e3, 120e3, n)  # J/mol，常见的单分子反应范围
        lnA = rng.uniform(20.0, 30.0, n)
        return np.column_stack([T, Ea, lnA])

    def truth(self, X: np.ndarray) -> np.ndarray:
        T, Ea, lnA = X[:, 0], X[:, 1], X[:, 2]
        return lnA + 0.5 * np.log(T / 300.0) - Ea / (R_GAS * T)

    def noise(self, y: np.ndarray, rng: np.random.Generator) -> np.ndarray:
        # 动力学测量的典型复现性：ln k 上 ±0.05。
        return rng.normal(0.0, 0.05, y.shape)

    def minimal(self):
        def arrhenius(X):
            T, Ea, lnA = X[:, 0], X[:, 1], X[:, 2]
            return lnA - Ea / (8.314462618 * T)

        return arrhenius
