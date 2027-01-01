"""minialgo 的检验：协议本身是否成立，以及钉住几个关键的正面与负面结果。

这些测试断言的是研究里的**主张**，不只是代码能跑：分布偏移确实存在、简约度
量得准、气候场景里那个解析反馈参数不是写错了、倒立摆规则的有效范围到哪里为止、
以及从权重提取算法在什么时候会失败。
"""

from __future__ import annotations

import json
import sys
from itertools import permutations
from pathlib import Path

import numpy as np
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "minialgo"))

from minialgo import extract  # noqa: E402
from minialgo.harness import BASELINE_SEED, HOLDOUT_SEED, TRAIN_SEED, complexity, run_scenario  # noqa: E402
from minialgo.registry import SCENARIOS, by_key  # noqa: E402
from minialgo.scenarios.climate_ebm import EnergyBalance, _equilibrium_T  # noqa: E402
from minialgo.scenarios.ctrl_cartpole import CartPole, HORIZON, _simulate  # noqa: E402
from minialgo.scenarios.opt_binpacking import CAPACITY, OnlineBinPacking, _pack  # noqa: E402
from minialgo.scenarios.sched_tardiness import _dispatch_cost, _optimal_cost  # noqa: E402


def test_complexity_counts_a_known_function_exactly():
    def example(x):
        """文档字符串不该算进描述长度。"""
        return 2.0 * x + 1.0

    measured = complexity(example)
    assert measured["numeric_literals"] == 2
    assert measured["bytes"] == len("def example(x):\n    return 2.0 * x + 1.0".encode("utf-8"))


def test_docstring_length_does_not_inflate_complexity():
    def fn_terse(x):
        return x + 1.0

    def fn_wordy(x):
        """一段很长很长的说明文字，写多少都不应该让这个函数看起来更复杂。"""
        return x + 1.0

    assert complexity(fn_terse) == complexity(fn_wordy)


@pytest.mark.parametrize("cls", SCENARIOS, ids=[c.key for c in SCENARIOS])
def test_every_scenario_declares_its_protocol(cls):
    scenario = cls()
    assert scenario.metric and scenario.task and scenario.discipline
    assert scenario.shift, "每个场景都必须声明留出段偏移了什么"
    assert scenario.falsifier, "失败判据必须预注册"
    assert scenario.tolerance >= 1.0


@pytest.mark.parametrize("cls", SCENARIOS, ids=[c.key for c in SCENARIOS])
def test_holdout_is_actually_shifted(cls):
    """留出段必须与训练段不同分布，否则“分布外检验”只是口号。"""
    scenario = cls()
    train = scenario.input_summary(scenario.build(np.random.default_rng(TRAIN_SEED), holdout=False))
    holdout = scenario.input_summary(scenario.build(np.random.default_rng(HOLDOUT_SEED), holdout=True))
    assert set(train) == set(holdout)
    assert any(
        abs(holdout[k] - train[k]) > 1e-9 * max(1.0, abs(train[k])) for k in train
    ), f"{scenario.key} 的留出段与训练段输入分布无差别"


def test_a_scenario_is_reproducible():
    first = run_scenario(by_key("physics_pendulum"))
    second = run_scenario(by_key("physics_pendulum"))
    assert first.as_json() == second.as_json()


def test_scoring_ignores_training_noise():
    """回归场景对无噪声真值打分，所以完美预测得 0 分，而不是被噪声垫高。"""
    scenario = by_key("physics_pendulum")
    data = scenario.build(np.random.default_rng(TRAIN_SEED), holdout=False)
    assert scenario.score(lambda X: data["clean"], data) == pytest.approx(0.0)
    assert scenario.score(lambda X: data["y"], data) > 0.0


def test_climate_linearisation_matches_the_local_derivative():
    """气候场景的解析反馈参数必须是真值的局部导数，否则那条公式就是写错了。

    留 15% 的余地：极简公式刻意在名义温度 288 K 处线性化，而平衡温度随发射率
    略有偏移——这个偏差是那个场景“未通过”的原因之一，不是实现缺陷。
    """
    scenario = EnergyBalance()
    eps = np.array([0.49])
    delta = _equilibrium_T(eps, np.array([0.01])) - _equilibrium_T(eps, np.array([0.0]))
    numerical = 0.01 / float(delta[0])
    analytic = 0.01 / float(scenario.minimal()(np.array([[0.01, 0.49]]))[0])
    assert analytic == pytest.approx(numerical, rel=0.15)


def test_pd_controller_has_a_stated_breaking_point():
    """倒立摆规则在留出段全胜，但再往外推会垮——把边界钉住。"""
    scenario = CartPole()
    rule = scenario.minimal()
    holdout = scenario.build(np.random.default_rng(HOLDOUT_SEED), holdout=True)
    assert np.mean(_simulate(holdout["state"], 0.5, 1.0, rule) < HORIZON) == 0.0
    beyond = np.random.default_rng(3).uniform(-0.18, 0.18, (40, 4))
    assert np.mean(_simulate(beyond, 1.0, 1.5, rule) < HORIZON) == 1.0


def test_best_fit_packing_respects_capacity():
    items = np.random.default_rng(5).uniform(0.05, 0.6, 40)
    used = _pack(items, OnlineBinPacking().minimal())
    assert int(np.ceil(items.sum() / CAPACITY)) <= used <= len(items)


def test_subset_dp_matches_brute_force_optimum():
    rng = np.random.default_rng(11)
    p, w, d = rng.uniform(1, 9, 6), rng.uniform(1, 5, 6), rng.uniform(2, 25, 6)
    brute = min(
        sum(w[j] * max(0.0, p[list(order)[: i + 1]].sum() - d[j]) for i, j in enumerate(order))
        for order in permutations(range(6))
    )
    assert _optimal_cost(p, w, d) == pytest.approx(brute)


def test_dispatch_rule_never_beats_the_optimum():
    rng = np.random.default_rng(13)
    p, w, d = rng.uniform(1, 9, 7), rng.uniform(1, 5, 7), rng.uniform(2, 30, 7)
    rule_cost = _dispatch_cost(p, w, d, by_key("sched_tardiness").minimal())
    assert rule_cost >= _optimal_cost(p, w, d) - 1e-9


def test_extraction_recovers_a_parity_state_machine_that_generalises():
    """网络学会奇偶校验后，应当能读出一个确定的状态机，
    而且读出来的程序在三倍长的序列上仍然全对。"""
    rng = np.random.default_rng(2)
    theta, accuracy = extract.train_rnn("parity", 2, rng, restarts=6, iterations=2500)
    assert accuracy == 1.0
    fsm = extract.extract_fsm(theta, 2, rng)
    assert fsm["states"] is not None
    assert fsm["determinism"] >= extract.DETERMINISM_FLOOR
    code = extract.emit_python(fsm, "parity_fsm")
    checked = extract.verify(code, "parity_fsm", "parity", np.random.default_rng(7))
    assert checked["program_long_accuracy"] == 1.0


def test_a_perfect_network_can_still_be_unextractable():
    """同样 100% 训练准确率，换一个解就读不出状态机了。

    这是路线 2 最硬的限制：能不能提取，取决于网络落到哪一个解，而不只是任务
    有多复杂。要求流水线在这种情况下明着失败，而不是悄悄输出一个错的状态机。
    """
    rng = np.random.default_rng(12345)
    theta, accuracy = extract.train_rnn("parity", 2, rng, restarts=3, iterations=1500)
    assert accuracy == 1.0
    fsm = extract.extract_fsm(theta, 2, rng)
    assert fsm["states"] is None
    assert fsm["determinism"] < extract.DETERMINISM_FLOOR


def test_recorded_extraction_results_show_the_reported_failures():
    """钉住提交进仓库的那份结果：容量过剩的网络读不出状态机，
    而种子扫描里端到端成功的比例是少数。"""
    recorded = json.loads((extract.RESULTS / "extract.json").read_text(encoding="utf-8"))
    oversized = next(c for c in recorded["configs"] if c["hidden"] == 16)
    assert oversized["rnn_train_accuracy"] == 1.0
    assert oversized["extracted_states"] is None
    sweep = recorded["sweep"]
    assert sweep["program_generalised"] <= sweep["fsm_extracted"] <= sweep["rnn_solved"]
    assert sweep["program_generalised"] < sweep["seeds"] / 2


def test_neural_packer_rediscovers_best_fit():
    """爬山搜出来的神经打分策略，决策与一行 Best-Fit 完全一致。

    这是报告里的一个主张：搜索出来的不是更好的算法，而是同一个算法的不可读版本。
    """
    scenario = OnlineBinPacking()
    train = scenario.build(np.random.default_rng(TRAIN_SEED), holdout=False)
    net = scenario.baselines(train, np.random.default_rng(BASELINE_SEED))["神经打分策略"]
    best_fit = scenario.minimal()
    rng = np.random.default_rng(1)
    compared = agreed = 0
    while compared < 300:
        caps = rng.uniform(0.05, 0.95, int(rng.integers(2, 8)))
        item = float(rng.uniform(0.05, min(0.9, caps.max())))
        feasible = caps[caps >= item - 1e-12]
        if len(feasible) < 2:
            continue
        compared += 1
        agreed += int(np.argmax(best_fit(feasible, item)) == np.argmax(net(feasible, item)))
    assert agreed == compared
