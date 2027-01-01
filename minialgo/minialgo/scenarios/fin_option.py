"""金融：欧式看涨期权定价。

真值是 Black–Scholes 闭式解，正态分布函数用标准库的 ``math.erf`` 算到机器精度
（Black & Scholes 1973, doi:10.1086/260062）。

极简算法是同一个公式，但把正态分布函数换成一个 logistic 近似
``Φ(x) ≈ 1/(1+exp(-1.702 x))``（心理测量学里常用的 logistic–正态匹配常数，
最大绝对误差约 0.01）。所以极简算法的结构完全正确、数值近似有限精度——
这是“知道定律、算得略糙”与“不知道定律、拟合得很准”的直接对照。

留出段把波动率和期限都推到训练范围之外。
"""

from __future__ import annotations

import math

import numpy as np

from ._base import RegressionScenario


def _norm_cdf(x: np.ndarray) -> np.ndarray:
    return np.array([0.5 * (1.0 + math.erf(v / math.sqrt(2.0))) for v in np.ravel(x)]).reshape(
        np.shape(x)
    )


class OptionPricing(RegressionScenario):
    key = "fin_option"
    discipline = "金融"
    task = "由标的价、行权价、期限、波动率与无风险利率给欧式看涨期权定价"
    metric = "期权价格的均方根误差（与行权价同单位）"
    shift = "训练段波动率 0.10–0.40、期限 0.1–1.0 年；留出段波动率 0.40–0.90、期限 1.0–3.0 年"
    falsifier = "若极简算法在留出段的均方根误差高于最好基线，判为失败"
    feature_names = ("S", "K", "T", "sigma", "r")

    def sample_inputs(self, n: int, rng: np.random.Generator, holdout: bool) -> np.ndarray:
        K = np.full(n, 100.0)
        S = rng.uniform(70.0, 130.0, n)
        if holdout:
            T = rng.uniform(1.0, 3.0, n)
            sigma = rng.uniform(0.40, 0.90, n)
        else:
            T = rng.uniform(0.1, 1.0, n)
            sigma = rng.uniform(0.10, 0.40, n)
        r = rng.uniform(0.0, 0.06, n)
        return np.column_stack([S, K, T, sigma, r])

    def truth(self, X: np.ndarray) -> np.ndarray:
        S, K, T, sigma, r = X.T
        d1 = (np.log(S / K) + (r + 0.5 * sigma**2) * T) / (sigma * np.sqrt(T))
        d2 = d1 - sigma * np.sqrt(T)
        return S * _norm_cdf(d1) - K * np.exp(-r * T) * _norm_cdf(d2)

    def minimal(self):
        def black_scholes_logistic(X):
            S, K, T, sigma, r = X.T
            vol = sigma * np.sqrt(T)
            d1 = (np.log(S / K) + (r + 0.5 * sigma**2) * T) / vol
            d2 = d1 - vol
            phi = lambda x: 1.0 / (1.0 + np.exp(-1.702 * x))
            return S * phi(d1) - K * np.exp(-r * T) * phi(d2)

        return black_scholes_logistic
