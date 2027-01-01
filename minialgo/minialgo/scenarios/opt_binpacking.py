"""组合优化：在线装箱。

物品一个一个到达，必须立刻决定放进哪个已开的箱子，放不下就开新箱，决定不可
撤回。这是 FunSearch 用来演示“语言模型写启发式”的同一道题
（Romera-Paredes 等 2024, Nature, doi:10.1038/s41586-023-06924-6），所以把它放在
这里当锚点：如果连这道题上极简规则都不灵，其余场景的结论就该打折扣。

极简算法是 Best-Fit：放进装得下它的、剩余容量最小的箱子。一行打分函数。

留出段换成更大、更离散的物品分布，并把每个实例的物品数翻倍。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

from ..baselines import mlp_policy_fit
from ..harness import Scenario

CAPACITY = 1.0
N_TRAIN_INSTANCES = 30
N_HOLDOUT_INSTANCES = 40


def _pack(items: np.ndarray, score: Callable[[np.ndarray, float], np.ndarray]) -> int:
    """按给定打分函数在线装箱，返回用掉的箱子数。

    Args:
        items: 依次到达的物品大小。
        score: 给定各箱剩余容量与当前物品大小，返回每个箱子的分数；取最大者。

    Returns:
        用掉的箱子数。
    """
    remaining: list[float] = []
    for item in items:
        caps = np.array(remaining)
        feasible = np.flatnonzero(caps >= item - 1e-12) if len(caps) else np.array([], dtype=int)
        if len(feasible) == 0:
            remaining.append(CAPACITY - float(item))
            continue
        chosen = feasible[int(np.argmax(score(caps[feasible], float(item))))]
        remaining[chosen] -= float(item)
    return len(remaining)


class OnlineBinPacking(Scenario):
    key = "opt_binpacking"
    discipline = "组合优化"
    task = "在线装箱：物品逐个到达，立刻决定放入哪个箱子"
    metric = "用箱数与下界之比（越接近 1 越好）"
    shift = "训练段物品 U(0.10,0.70)、每实例 50 件；留出段 U(0.20,0.90)、每实例 100 件"
    falsifier = "若极简规则在留出段的用箱比高于最好基线的 1.02 倍，判为失败"
    # 决策类场景给 2% 的容差：几个经典启发式之间的差距本来就在百分之几，
    # 要求极简规则严格不劣于所有基线会把名义差距也算成失败。
    tolerance = 1.02

    def build(self, rng: np.random.Generator, *, holdout: bool) -> list[np.ndarray]:
        count = N_HOLDOUT_INSTANCES if holdout else N_TRAIN_INSTANCES
        size = 100 if holdout else 50
        lo, hi = (0.20, 0.90) if holdout else (0.10, 0.70)
        return [rng.uniform(lo, hi, size) for _ in range(count)]

    def minimal(self) -> Callable[[np.ndarray, float], np.ndarray]:
        def best_fit(capacities, item):
            return -(capacities - item)

        return best_fit

    def baselines(
        self, train: list[np.ndarray], rng: np.random.Generator
    ) -> dict[str, Callable[[np.ndarray, float], np.ndarray]]:
        def neural_objective(scorer: Callable[[np.ndarray], np.ndarray]) -> float:
            return self.score(_wrap_scorer(scorer), train)

        net = mlp_policy_fit(4, neural_objective, rng)
        return {
            "首次适配": lambda caps, item: -np.arange(len(caps), dtype=float),
            "最差适配": lambda caps, item: caps - item,
            "随机适配": lambda caps, item: rng.random(len(caps)),
            "神经打分策略": _wrap_scorer(net),
        }

    def score(self, policy: Callable[[np.ndarray, float], np.ndarray], data: list[np.ndarray]) -> float:
        ratios = []
        for items in data:
            lower_bound = max(1, int(np.ceil(items.sum() / CAPACITY)))
            ratios.append(_pack(items, policy) / lower_bound)
        return float(np.mean(ratios))

    def input_summary(self, data: list[np.ndarray]) -> dict[str, float]:
        flat = np.concatenate(data)
        return {"item_mean": float(flat.mean()), "items_per_instance": float(len(data[0]))}


def _wrap_scorer(scorer: Callable[[np.ndarray], np.ndarray]) -> Callable[[np.ndarray, float], np.ndarray]:
    """把神经打分函数包成装箱打分接口：每个箱子给四个特征。"""

    def policy(capacities: np.ndarray, item: float) -> np.ndarray:
        feats = np.column_stack(
            [
                capacities,
                np.full(len(capacities), item),
                capacities - item,
                item / np.maximum(capacities, 1e-9),
            ]
        )
        return np.ravel(scorer(feats))

    return policy
