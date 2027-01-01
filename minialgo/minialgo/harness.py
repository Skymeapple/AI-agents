"""统一评测骨架。

每个学科场景都回答同一个问题：**一段极简的、人写得出也读得懂的算法，
在留出数据上能不能打过用同样样本预算训练出来的小型神经网络？**

为了让这个问题可证伪，骨架固定了四件事：

1. **训练段与留出段分开生成**，而且留出段的输入分布是**有意偏移**的
   （更高的温度、更大的振幅、更强的外强迫……）。极简算法的卖点正是在
   分布外仍然成立，所以不做偏移就等于不做检验。
2. **每个场景自带一条预注册的失败判据**（``falsifier``），在看结果之前写死在
   代码里。结果表照实打勾或打叉，不允许事后改判据。
3. **简约程度是测量出来的，不是形容出来的**：源码字节数、AST 节点数、
   数值字面量个数（自由参数的上界）。
4. **随机种子固定**，同一台机器上重复运行得到同一份 JSON。

指标一律“越小越好”，各场景自行说明单位。
"""

from __future__ import annotations

import ast
import inspect
import textwrap
from dataclasses import dataclass, field
from typing import Any, Callable

import numpy as np

# 评测协议中的固定选择。这些是方法学约定，不是从数据里估出来的量，
# 改动它们会改变所有场景的可比性，所以集中在这里声明。
TRAIN_SEED = 20260101  # 训练段的随机种子
HOLDOUT_SEED = 20270101  # 留出段的随机种子，与训练段不同流
BASELINE_SEED = 777  # 基线拟合（MLP 初始化、爬山搜索）的随机种子


def complexity(fn: Callable[..., Any]) -> dict[str, int]:
    """测量一个可调用对象的描述长度。

    三个指标都是 Kolmogorov 复杂度的**上界**，不是它本身——真正的
    Kolmogorov 复杂度不可计算，能报的只有某种具体编码下的长度。

    Args:
        fn: 任何可取到源码的 Python 函数。

    Returns:
        ``bytes``：源码的 UTF-8 字节数（去掉缩进与文档字符串后）。
        ``ast_nodes``：抽象语法树节点数，对排版不敏感。
        ``numeric_literals``：数值字面量个数，是自由参数个数的上界。
    """
    src = textwrap.dedent(inspect.getsource(fn))
    tree = ast.parse(src)
    stripped = _strip_docstrings(tree)
    nodes = sum(1 for _ in ast.walk(stripped))
    literals = sum(
        1
        for node in ast.walk(stripped)
        if isinstance(node, ast.Constant) and isinstance(node.value, (int, float))
    )
    return {
        "bytes": len(ast.unparse(stripped).encode("utf-8")),
        "ast_nodes": nodes,
        "numeric_literals": literals,
    }


def _strip_docstrings(tree: ast.AST) -> ast.AST:
    """删掉文档字符串，免得写注释写得越多看起来越“复杂”。"""
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef, ast.Module)):
            body = getattr(node, "body", [])
            if (
                body
                and isinstance(body[0], ast.Expr)
                and isinstance(body[0].value, ast.Constant)
                and isinstance(body[0].value.value, str)
            ):
                node.body = body[1:] or [ast.Pass()]
    return ast.fix_missing_locations(tree)


class Scenario:
    """一个学科场景。子类实现下面四个方法。

    Attributes:
        key: 场景标识，也是结果文件名。
        discipline: 学科（中文）。
        task: 任务的一句话描述。
        metric: 指标名与单位，越小越好。
        shift: 留出段相对训练段偏移了什么。
        falsifier: 预注册的失败判据，原文照录进结果。
    """

    key: str = ""
    discipline: str = ""
    task: str = ""
    metric: str = ""
    shift: str = ""
    falsifier: str = ""
    # 极简算法的留出误差若超过最好基线的这个倍数，判为失败。
    tolerance: float = 1.0

    def build(self, rng: np.random.Generator, *, holdout: bool) -> Any:
        """生成训练段（``holdout=False``）或留出段（``holdout=True``）的数据。"""
        raise NotImplementedError

    def minimal(self) -> Callable[..., Any]:
        """返回本场景的极简算法。描述长度就是对它测的。"""
        raise NotImplementedError

    def baselines(self, train: Any, rng: np.random.Generator) -> dict[str, Callable[..., Any]]:
        """在训练段上拟合出的对照算法。"""
        raise NotImplementedError

    def score(self, predict: Callable[..., Any], data: Any) -> float:
        """在给定数据上给一个算法打分，越小越好。"""
        raise NotImplementedError

    def input_summary(self, data: Any) -> dict[str, float]:
        """用于核对训练段与留出段确实不同分布。"""
        raise NotImplementedError


@dataclass
class Outcome:
    """一个场景跑完之后的全部结果。"""

    key: str
    discipline: str
    task: str
    metric: str
    shift: str
    falsifier: str
    tolerance: float
    minimal_train: float
    minimal_holdout: float
    baselines_train: dict[str, float]
    baselines_holdout: dict[str, float]
    complexity: dict[str, int]
    best_baseline: str = ""
    passed: bool = False
    notes: list[str] = field(default_factory=list)

    def as_json(self) -> dict[str, Any]:
        return {
            "key": self.key,
            "discipline": self.discipline,
            "task": self.task,
            "metric": self.metric,
            "shift": self.shift,
            "falsifier": self.falsifier,
            "tolerance": self.tolerance,
            "minimal": {"train": self.minimal_train, "holdout": self.minimal_holdout},
            "baselines": {
                name: {
                    "train": self.baselines_train.get(name, float("nan")),
                    "holdout": self.baselines_holdout[name],
                }
                for name in self.baselines_holdout
            },
            "best_baseline": self.best_baseline,
            "complexity": self.complexity,
            "passed": self.passed,
            "notes": self.notes,
        }


def run_scenario(scenario: Scenario) -> Outcome:
    """跑一个场景：拟合基线、在留出段上评分、判定失败判据。

    顺序是刻意的——极简算法是先写好的，拟合基线只用训练段，留出段在所有
    算法定稿之后才生成。
    """
    train = scenario.build(np.random.default_rng(TRAIN_SEED), holdout=False)
    minimal = scenario.minimal()
    fits = scenario.baselines(train, np.random.default_rng(BASELINE_SEED))
    holdout = scenario.build(np.random.default_rng(HOLDOUT_SEED), holdout=True)

    minimal_train = float(scenario.score(minimal, train))
    minimal_holdout = float(scenario.score(minimal, holdout))
    base_train = {name: float(scenario.score(fn, train)) for name, fn in fits.items()}
    base_holdout = {name: float(scenario.score(fn, holdout)) for name, fn in fits.items()}

    best = min(base_holdout, key=lambda name: base_holdout[name])
    passed = minimal_holdout <= scenario.tolerance * base_holdout[best]

    return Outcome(
        key=scenario.key,
        discipline=scenario.discipline,
        task=scenario.task,
        metric=scenario.metric,
        shift=scenario.shift,
        falsifier=scenario.falsifier,
        tolerance=scenario.tolerance,
        minimal_train=minimal_train,
        minimal_holdout=minimal_holdout,
        baselines_train=base_train,
        baselines_holdout=base_holdout,
        complexity=complexity(minimal),
        best_baseline=best,
        passed=bool(passed),
    )
