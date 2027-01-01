"""调度：单机加权延误最小化（1 || Σ w_j T_j）。

这是强 NP 难问题，但 8 个工件的精确最优可以用子集动态规划算出来
（Held–Karp 式的 2^n·n 递推），所以每个实例都有真正的最优值做分母，而不是
拿另一个启发式当参照。

极简算法是 ATC（Apparent Tardiness Cost）派工规则
（Vepsalainen & Morton 1987, Management Science, doi:10.1287/mnsc.33.8.1035）：
按 ``(w/p)·exp(-松弛/(K·平均工时))`` 取最大者。一行公式，一个前瞻参数 K。

留出段把工期压紧（更多工件注定迟交）并加大权重离散度。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

from ..baselines import mlp_policy_fit
from ..harness import Scenario

N_JOBS = 8
N_TRAIN_INSTANCES = 25
N_HOLDOUT_INSTANCES = 40
ATC_LOOKAHEAD = 2.0  # ATC 规则的前瞻参数 K，文献推荐区间 1.5–4.5 的中段


def _optimal_cost(p: np.ndarray, w: np.ndarray, d: np.ndarray) -> float:
    """子集动态规划求精确最优的加权延误和。

    f(S) = 在已加工完集合 S 的前提下的最小代价；完工时刻只取决于 S 的工时和。
    """
    n = len(p)
    best = np.full(1 << n, np.inf)
    best[0] = 0.0
    for mask in range(1 << n):
        if not np.isfinite(best[mask]):
            continue
        done = sum(p[j] for j in range(n) if mask >> j & 1)
        for j in range(n):
            if mask >> j & 1:
                continue
            finish = done + p[j]
            cost = best[mask] + w[j] * max(0.0, finish - d[j])
            nxt = mask | (1 << j)
            if cost < best[nxt]:
                best[nxt] = cost
    return float(best[(1 << n) - 1])


def _dispatch_cost(
    p: np.ndarray, w: np.ndarray, d: np.ndarray, rule: Callable[..., np.ndarray]
) -> float:
    """按派工规则依次选工件，返回加权延误和。"""
    remaining = list(range(len(p)))
    t, cost = 0.0, 0.0
    while remaining:
        idx = np.array(remaining)
        priority = rule(p[idx], w[idx], d[idx], t)
        pick = idx[int(np.argmax(priority))]
        t += p[pick]
        cost += w[pick] * max(0.0, t - d[pick])
        remaining.remove(pick)
    return cost


class WeightedTardiness(Scenario):
    key = "sched_tardiness"
    discipline = "运筹与调度"
    task = "单机加权延误最小化，8 工件，分母是子集动态规划算出的精确最优"
    metric = "派工规则代价与精确最优之比（越接近 1 越好）"
    shift = "训练段工期宽松（松弛因子 0.6），留出段工期紧张（0.3）且权重离散度更大"
    falsifier = "若极简规则在留出段的代价比高于最好基线的 1.02 倍，判为失败"
    tolerance = 1.02

    def build(self, rng: np.random.Generator, *, holdout: bool) -> list[dict[str, np.ndarray]]:
        count = N_HOLDOUT_INSTANCES if holdout else N_TRAIN_INSTANCES
        tightness = 0.3 if holdout else 0.6
        instances = []
        for _ in range(count):
            p = rng.uniform(1.0, 10.0, N_JOBS)
            w = rng.uniform(1.0, 20.0, N_JOBS) if holdout else rng.uniform(1.0, 5.0, N_JOBS)
            d = rng.uniform(0.2, 1.0, N_JOBS) * tightness * p.sum()
            instances.append({"p": p, "w": w, "d": d, "opt": _optimal_cost(p, w, d)})
        return instances

    def minimal(self) -> Callable[..., np.ndarray]:
        def apparent_tardiness_cost(p, w, d, t):
            slack = np.maximum(d - t - p, 0.0)
            return (w / p) * np.exp(-slack / (2.0 * p.mean()))

        return apparent_tardiness_cost

    def baselines(
        self, train: list[dict[str, np.ndarray]], rng: np.random.Generator
    ) -> dict[str, Callable[..., np.ndarray]]:
        def neural_objective(scorer: Callable[[np.ndarray], np.ndarray]) -> float:
            return self.score(_wrap_rule(scorer), train)

        net = mlp_policy_fit(4, neural_objective, rng)
        return {
            "最早交期优先": lambda p, w, d, t: -d,
            "最短工时优先": lambda p, w, d, t: -p,
            "加权最短工时优先": lambda p, w, d, t: w / p,
            "最大权重优先": lambda p, w, d, t: w,
            "神经打分策略": _wrap_rule(net),
        }

    def score(self, rule: Callable[..., np.ndarray], data: list[dict[str, np.ndarray]]) -> float:
        ratios = []
        for inst in data:
            cost = _dispatch_cost(inst["p"], inst["w"], inst["d"], rule)
            opt = inst["opt"]
            ratios.append(1.0 if opt <= 1e-9 else cost / opt)
        return float(np.mean(ratios))

    def input_summary(self, data: list[dict[str, np.ndarray]]) -> dict[str, float]:
        return {
            "mean_optimal_cost": float(np.mean([i["opt"] for i in data])),
            "mean_weight": float(np.mean([i["w"].mean() for i in data])),
        }


def _wrap_rule(scorer: Callable[[np.ndarray], np.ndarray]) -> Callable[..., np.ndarray]:
    """神经打分函数包成派工规则：每个待选工件给四个无量纲特征。"""

    def rule(p: np.ndarray, w: np.ndarray, d: np.ndarray, t: float) -> np.ndarray:
        scale = max(p.mean(), 1e-9)
        feats = np.column_stack([w / p, (d - t - p) / scale, p / scale, w / max(w.mean(), 1e-9)])
        return np.ravel(scorer(feats))

    return rule
