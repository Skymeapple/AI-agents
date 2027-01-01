"""控制工程：倒立摆稳定。

小车上的杆子初始略有偏角，控制器每 20 ms 输出一个方向的恒力，要让杆子在
整个时域内不倒、小车不出界。动力学用经典的 cart-pole 方程
（Barto, Sutton & Anderson 1983, IEEE SMC-13(5), doi:10.1109/TSMC.1983.6313077），
四阶显式积分，所有回合用 numpy 并行推进。

极简算法是一条比例微分规则：把角度、角速度、位移、速度加权求和，按符号出力。
四个增益是我定的（``assumed``），没有在数据上调过——调了就不算“直接写出”。

留出段把杆质量变成五倍、杆长变成两倍，并加大初始扰动。这是控制器最常遇到的
那种偏移：被控对象本身变了。再往外推，这条规则是会垮的——杆重 1.0 kg、半长
1.5 m 时失败率直接到 100%，``tests/test_minialgo.py`` 里钉住了这个边界，免得把
“在某个范围内有效”读成“普遍有效”。
"""

from __future__ import annotations

from typing import Callable

import numpy as np

from ..baselines import mlp_policy_fit
from ..harness import Scenario

GRAVITY = 9.80665  # m/s²
CART_MASS = 1.0  # kg
FORCE = 10.0  # N，控制力的幅值（只能正负切换）
DT = 0.02  # s，控制周期
HORIZON = 400  # 步，合 8 秒
ANGLE_LIMIT = 0.21  # rad，约 12°，超过判为倒下
POSITION_LIMIT = 2.4  # m，超过判为出界
N_TRAIN_EPISODES = 24
N_HOLDOUT_EPISODES = 60


def _simulate(
    state: np.ndarray, pole_mass: float, pole_half_length: float, policy: Callable[[np.ndarray], np.ndarray]
) -> np.ndarray:
    """并行推进所有回合，返回每个回合坚持的步数。

    Args:
        state: 形状 ``(m, 4)`` 的初始状态 ``[x, x', theta, theta']``。
        pole_mass: 杆质量（kg）。
        pole_half_length: 杆的半长（m）。
        policy: 给定状态数组返回实数分数，符号决定出力方向。

    Returns:
        每个回合在越界之前坚持的步数，上限 ``HORIZON``。
    """
    state = state.copy()
    alive = np.ones(len(state), dtype=bool)
    steps = np.zeros(len(state))
    total_mass = CART_MASS + pole_mass
    pole_ml = pole_mass * pole_half_length
    for _ in range(HORIZON):
        force = np.where(np.ravel(policy(state)) > 0, FORCE, -FORCE)
        x, x_dot, theta, theta_dot = state.T
        cos, sin = np.cos(theta), np.sin(theta)
        temp = (force + pole_ml * theta_dot**2 * sin) / total_mass
        theta_acc = (GRAVITY * sin - cos * temp) / (
            pole_half_length * (4.0 / 3.0 - pole_mass * cos**2 / total_mass)
        )
        x_acc = temp - pole_ml * theta_acc * cos / total_mass
        nxt = np.column_stack(
            [x + DT * x_dot, x_dot + DT * x_acc, theta + DT * theta_dot, theta_dot + DT * theta_acc]
        )
        state = np.where(alive[:, None], nxt, state)
        steps += alive
        alive &= (np.abs(state[:, 2]) <= ANGLE_LIMIT) & (np.abs(state[:, 0]) <= POSITION_LIMIT)
        if not alive.any():
            break
    return steps


class CartPole(Scenario):
    key = "ctrl_cartpole"
    discipline = "控制工程"
    task = "倒立摆稳定：每 20 ms 给一次正负恒力，让杆子 8 秒内不倒、小车不出界"
    metric = "失败率（未坚持满 8 秒的回合占比）"
    shift = "训练段杆重 0.1 kg、半长 0.5 m、初始扰动 ±0.05；留出段 0.5 kg、1.0 m、扰动 ±0.15"
    falsifier = "若极简规则在留出段的失败率高于最好基线，判为失败"
    tolerance = 1.0

    def build(self, rng: np.random.Generator, *, holdout: bool) -> dict[str, object]:
        n = N_HOLDOUT_EPISODES if holdout else N_TRAIN_EPISODES
        spread = 0.15 if holdout else 0.05
        return {
            "state": rng.uniform(-spread, spread, (n, 4)),
            "pole_mass": 0.5 if holdout else 0.1,
            "pole_half_length": 1.0 if holdout else 0.5,
        }

    def minimal(self) -> Callable[[np.ndarray], np.ndarray]:
        def pd_controller(state):
            x, x_dot, theta, theta_dot = state.T
            return 10.0 * theta + 2.0 * theta_dot + 0.5 * x + 1.0 * x_dot

        return pd_controller

    def baselines(
        self, train: dict[str, object], rng: np.random.Generator
    ) -> dict[str, Callable[[np.ndarray], np.ndarray]]:
        def neural_objective(scorer: Callable[[np.ndarray], np.ndarray]) -> float:
            # 爬山搜索用的是稠密的“平均存活步数”，不是 0/1 失败率：失败率在
            # 搜索初期恒为 1，没有任何梯度可言，拿它当目标等于不给基线机会。
            # 报告里的指标仍然是失败率。
            steps = _simulate(
                np.asarray(train["state"]),
                float(train["pole_mass"]),
                float(train["pole_half_length"]),
                lambda s: np.ravel(scorer(s)),
            )
            return -float(np.mean(steps)) / HORIZON

        net = mlp_policy_fit(4, neural_objective, rng, iterations=400)
        return {
            "恒向出力": lambda state: np.ones(len(state)),
            "仅看角度": lambda state: state[:, 2],
            "随机出力": lambda state: rng.normal(0.0, 1.0, len(state)),
            "神经控制器": lambda state: np.ravel(net(state)),
        }

    def score(self, policy: Callable[[np.ndarray], np.ndarray], data: dict[str, object]) -> float:
        steps = _simulate(
            np.asarray(data["state"]), float(data["pole_mass"]), float(data["pole_half_length"]), policy
        )
        return float(np.mean(steps < HORIZON))

    def input_summary(self, data: dict[str, object]) -> dict[str, float]:
        return {
            "pole_mass": float(data["pole_mass"]),
            "initial_spread": float(np.abs(np.asarray(data["state"])).max()),
        }
