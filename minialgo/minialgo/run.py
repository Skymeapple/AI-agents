"""跑全部场景，把结果写进 ``minialgo/results/``。

用法：

    python -m minialgo.run                      # 全部场景
    python -m minialgo.run --scenario fin_option  # 单个场景
"""

from __future__ import annotations

import argparse
import json
import time
from pathlib import Path

from .harness import Outcome, run_scenario
from .registry import SCENARIOS, by_key

RESULTS = Path(__file__).resolve().parent.parent / "results"


def _table(outcomes: list[Outcome]) -> str:
    """结果总表（中文 Markdown）。"""
    head = (
        "| 学科 | 场景 | 指标 | 极简算法（训练段） | 极简算法（留出段） | 最好基线 | 基线值（留出段） | "
        "代码字节 | AST 节点 | 数值常量 | 判据 |\n"
        "| --- | --- | --- | ---: | ---: | --- | ---: | ---: | ---: | ---: | :---: |\n"
    )
    rows = []
    for o in outcomes:
        rows.append(
            f"| {o.discipline} | `{o.key}` | {o.metric} | {o.minimal_train:.4g} | {o.minimal_holdout:.4g} | "
            f"{o.best_baseline} | {o.baselines_holdout[o.best_baseline]:.4g} | "
            f"{o.complexity['bytes']} | {o.complexity['ast_nodes']} | {o.complexity['numeric_literals']} | "
            f"{'通过' if o.passed else '未通过'} |"
        )
    return head + "\n".join(rows) + "\n"


def _detail(o: Outcome) -> str:
    lines = [
        f"### {o.discipline}：`{o.key}`",
        "",
        f"- 任务：{o.task}",
        f"- 指标（越小越好）：{o.metric}",
        f"- 分布偏移：{o.shift}",
        f"- 预注册失败判据：{o.falsifier}",
        f"- 结果：极简算法训练段 {o.minimal_train:.4g}、留出段 {o.minimal_holdout:.4g}；"
        f"**{'通过' if o.passed else '未通过'}**",
        "",
        "| 算法 | 训练段 | 留出段 |",
        "| --- | ---: | ---: |",
        f"| 极简算法 | {o.minimal_train:.4g} | {o.minimal_holdout:.4g} |",
    ]
    for name in o.baselines_holdout:
        lines.append(
            f"| {name} | {o.baselines_train.get(name, float('nan')):.4g} | {o.baselines_holdout[name]:.4g} |"
        )
    lines.append("")
    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description="跑极简算法对照实验")
    parser.add_argument("--scenario", help="只跑这一个场景（见 registry.SCENARIOS）")
    args = parser.parse_args()

    scenarios = [by_key(args.scenario)] if args.scenario else [cls() for cls in SCENARIOS]
    RESULTS.mkdir(parents=True, exist_ok=True)

    outcomes: list[Outcome] = []
    for scenario in scenarios:
        started = time.time()
        outcome = run_scenario(scenario)
        elapsed = time.time() - started
        outcomes.append(outcome)
        payload = outcome.as_json()
        payload["seconds"] = round(elapsed, 2)
        (RESULTS / f"{outcome.key}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        print(
            f"{outcome.key:>18}  极简 {outcome.minimal_holdout:.4g}  "
            f"最好基线 {outcome.best_baseline} {outcome.baselines_holdout[outcome.best_baseline]:.4g}  "
            f"{'通过' if outcome.passed else '未通过'}  ({elapsed:.1f}s)"
        )

    if args.scenario:
        return

    passed = sum(1 for o in outcomes if o.passed)
    summary = {
        "scenarios": len(outcomes),
        "passed": passed,
        "failed": [o.key for o in outcomes if not o.passed],
    }
    (RESULTS / "summary.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    body = [
        "# 实验结果",
        "",
        "由 `python -m minialgo.run` 生成，不要手工编辑。协议与解读见 "
        "[`../README.md`](../README.md)。",
        "",
        f"十个场景中，极简算法在留出段通过预注册判据的有 **{passed} 个**，"
        f"未通过 {len(outcomes) - passed} 个"
        + (f"（{'、'.join(o.key for o in outcomes if not o.passed)}）" if passed < len(outcomes) else "")
        + "。",
        "",
        _table(outcomes),
        "## 逐场景明细",
        "",
    ]
    body.extend(_detail(o) for o in outcomes)
    (RESULTS / "RESULTS.md").write_text("\n".join(body), encoding="utf-8")
    print(f"\n通过 {passed}/{len(outcomes)}，结果写入 {RESULTS}")


if __name__ == "__main__":
    main()
