"""气候：零维能量平衡模型里的升温量。

真值是解非线性的能量平衡方程 ``(1-α(T))S/4 + F = εσT⁴``，其中反照率 α 随温度
下降（冰反照率反馈），用二分法解到 1e-10 K。极简算法是教科书的线性化响应
``ΔT = F/λ``，反馈参数 λ 由在基准温度处对方程求导解析得到，没有拟合参数。

留出段把外强迫推到 12 W/m²（远超 CO₂ 翻倍的 3.7 W/m² 量级）。线性化在那里
必然低估，因为反照率反馈本身随温度变强。
"""

from __future__ import annotations

import numpy as np

from ._base import RegressionScenario

SIGMA = 5.670374419e-8  # Stefan–Boltzmann 常数，W/(m²·K⁴)（CODATA 2018）
S0 = 1361.0  # 太阳常数，W/m²（Kopp & Lean 2011, doi:10.1029/2010GL045777）
T_REF = 288.0  # 基准全球平均地表温度，K（约等于 20 世纪的观测均值）


def _albedo(T: np.ndarray) -> np.ndarray:
    """冰反照率反馈：温度越高反照率越低，过渡中心 295 K、宽度 8 K。

    取值使得在 288 K 附近净反馈参数约 1.6 W/(m²·K)，与 IPCC AR6 评估的
    总反馈量级相当（AR6 WG1 第七章给出 −1.16 W/(m²·K) 的净反馈，符号相反的
    记法），并且随升温而增强——这正是线性化会低估强强迫下升温的原因。
    """
    return 0.40 - 0.05 * np.tanh((T - 295.0) / 8.0)


def _equilibrium_T(eps: np.ndarray, F: np.ndarray) -> np.ndarray:
    """用二分法解非线性的能量平衡方程。"""
    lo = np.full_like(eps, 200.0)
    hi = np.full_like(eps, 400.0)
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        net = (1.0 - _albedo(mid)) * S0 / 4.0 + F - eps * SIGMA * mid**4
        lo = np.where(net > 0, mid, lo)
        hi = np.where(net > 0, hi, mid)
    return 0.5 * (lo + hi)


class EnergyBalance(RegressionScenario):
    key = "climate_ebm"
    discipline = "气候"
    task = "由辐射强迫与大气发射率预测零维能量平衡模型的平衡升温"
    metric = "升温量的均方根误差（K）"
    shift = "训练段强迫 0–4 W/m²，留出段 4–12 W/m²（强强迫，反馈非线性显著）"
    falsifier = "若极简公式在留出段的均方根误差高于最好基线，判为失败"
    feature_names = ("F", "eps")

    def sample_inputs(self, n: int, rng: np.random.Generator, holdout: bool) -> np.ndarray:
        F = rng.uniform(4.0, 12.0, n) if holdout else rng.uniform(0.0, 4.0, n)
        eps = rng.uniform(0.48, 0.50, n)  # 有效发射率，取值使基准温度落在 288 K 附近
        return np.column_stack([F, eps])

    def truth(self, X: np.ndarray) -> np.ndarray:
        F, eps = X[:, 0], X[:, 1]
        return _equilibrium_T(eps, F) - _equilibrium_T(eps, np.zeros_like(F))

    def minimal(self):
        def linear_response(X):
            F, eps = X[:, 0], X[:, 1]
            planck = 4.0 * eps * 5.670374419e-8 * 288.0**3
            albedo_feedback = 0.05 / 8.0 * 1361.0 / 4.0 / np.cosh(7.0 / 8.0) ** 2
            return F / (planck - albedo_feedback)

        return linear_response
