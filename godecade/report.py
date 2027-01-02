"""Run the forecast, write ``results/``, and refresh the tables in the README.

    python -m godecade.report
"""

from __future__ import annotations

import html
import json
import re
from pathlib import Path

from .model import (
    PACKAGE_DIR,
    RESULTS_DIR,
    Inputs,
    backtest,
    inside_view,
    load_inputs,
    sensitivity,
    simulate,
    summarise,
)

README = PACKAGE_DIR / "README.md"
STAGE_NAMES = {
    "adoption": "工具普及",
    "output": "水平与风格变化",
    "rebuild": "训练重构",
    "rules": "规则重写",
    "reprice": "职业重估",
    "settle": "新均衡",
}


def build_results(inputs: Inputs) -> dict:
    """Everything the report, the chart and the web page need, as plain data."""
    params = inputs.params
    runs = simulate(params)
    rows = []
    for name, domain in params["domains"].items():
        capability = domain["superhuman"]
        rows.append(
            {
                "key": f"{name}.superhuman",
                "domain": name,
                "kind": "capability",
                "title": "AI 达到顶尖水平：" + domain["core_task"],
                "criterion": capability["criterion"],
                "basis": capability["source"]["detail"],
                "forecast": summarise(runs[name]["superhuman"]),
            }
        )
        for m in domain["milestones"]:
            key = f"{name}.{m['id']}"
            generic = summarise(runs[name][m["id"]])
            row = {
                "key": key,
                "domain": name,
                "kind": "institution",
                "stage": STAGE_NAMES[m["stage"]],
                "title": m["title"],
                "criterion": m["criterion"],
                "basis": "可能不发生的理由：" + m["p_never"]["source"]["detail"],
                "forecast": generic,
            }
            if key in params["inside_view"]:
                row["forecast"] = summarise(inside_view(params, key))
                row["generic"] = generic
                row["basis"] = params["inside_view"][key]["source"]["detail"]
            rows.append(row)
    graded = [e for group in inputs.evidence.values() for e in group]
    return {
        "domains": {
            n: {k: d[k] for k in ("label", "core_task", "human_value", "evidence")}
            | {"friction": d["friction"]["value"]}
            for n, d in params["domains"].items()
        },
        "milestones": rows,
        "backtest": backtest(params),
        "sensitivity": sensitivity(params),
        "inputs": {
            "total": len(inputs.ledger.entries),
            "assumed_share": round(inputs.ledger.assumption_share(), 3),
            "evidence_total": len(graded),
            "evidence_checked": sum(not e["source"]["needs_review"] for e in graded),
        },
    }


def year(value: float) -> str:
    return str(int(value)) if value < 2041 else "2040 后"


def span(forecast: dict) -> str:
    low, high = year(forecast["p10"]), year(forecast["p90"])
    return low if low == high else f"{low}–{high}"


def percent(value: float) -> str:
    # Halves round up, as on the web page; format() would round them to even.
    if value < 0.01:
        return "<1%"
    return ">99%" if value > 0.99 else f"{int(value * 100 + 0.5)}%"


def forecast_table(results: dict) -> str:
    lines = [
        "| 领域 | 节点 | 若发生，中位年份 | 80% 区间 | 2030 年底前 | 2035 年底前 | 2040 年底前 |",
        "|---|---|---|---|---|---|---|",
    ]
    for row in results["milestones"]:
        f = row["forecast"]
        mark = "●" if row["kind"] == "capability" else "○"
        star = " †" if "generic" in row else ""
        label = results["domains"][row["domain"]]["label"]
        odds = " | ".join(percent(f["by"][y]) for y in ("2030", "2035", "2040"))
        lines.append(
            f"| {label} | {mark} {row['title']}{star} | {year(f['p50'])} | {span(f)} | {odds} |"
        )
    return "\n".join(lines)


def criteria_list(results: dict) -> str:
    lines = []
    for name, domain in results["domains"].items():
        lines.append(f"\n**{domain['label']}**\n")
        for row in results["milestones"]:
            if row["domain"] == name:
                lines.append(f"- {row['title']}：{row['criterion']}。")
    return "\n".join(lines).strip()


def backtest_table(results: dict, inputs: Inputs) -> str:
    lines = ["| 案例 | 阶段 | 用围棋时滞预测 | 实际 | 是否落在区间 |", "|---|---|---|---|---|"]
    for row in results["backtest"]:
        low, mid, high = (int(v) for v in row["predicted"])
        label = inputs.params["backtests"][row["case"]]["label"]
        seen = "尚未发生" if row["observed"] is None else row["observed"]
        verdict = "是" if row["hit"] else "否"
        lines.append(
            f"| {label} | {STAGE_NAMES[row['stage']]} | {mid}（{low}–{high}） | {seen} | {verdict} |"
        )
    return "\n".join(lines)


def sensitivity_table(results: dict) -> str:
    rows = [r for r in results["milestones"] if r["kind"] == "institution"]
    base = sum(r.get("generic", r["forecast"])["by"]["2035"] for r in rows) / len(rows)
    lines = [
        f"| 改动 | {len(rows)} 个行业节点在 2035 年底前发生的平均概率 |",
        "|---|---|",
        f"| 基准 | {base:.0%} |",
    ]
    for label, values in results["sensitivity"].items():
        lines.append(f"| {label} | {sum(values.values()) / len(values):.0%} |")
    return "\n".join(lines)


def timeline_svg(results: dict) -> str:
    """One row per milestone: the 80% span, and the median if it happens."""
    left, top, row_h, per_year = 430, 64, 24, 46
    first, last = 2027, 2041
    rows = results["milestones"]
    height = top + row_h * len(rows) + 30
    width = left + per_year * (last - first) + 130

    def x(value: float) -> float:
        return left + per_year * (min(max(value, first), last) - first)

    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" '
        'font-family="Noto Sans SC,PingFang SC,Microsoft YaHei,WenQuanYi Zen Hei,sans-serif" '
        'font-size="13" fill="#1c1a17">',
        f'<rect width="{width}" height="{height}" fill="#ffffff"/>',
        '<text x="16" y="24" font-size="16" font-weight="700">'
        "若发生，大约在哪一年（点为中位，线为 80% 区间）</text>",
        f'<circle cx="{left + 6}" cy="19" r="6" fill="#1c1a17"/>'
        f'<text x="{left + 18}" y="24">AI 能力</text>'
        f'<circle cx="{left + 96}" cy="19" r="5.5" fill="#fff" stroke="#1c1a17" stroke-width="1.5"/>'
        f'<text x="{left + 108}" y="24">行业变化</text>',
        f'<text x="{width - 16}" y="50" text-anchor="end">2040 年底前</text>',
    ]
    for y in range(first, last):
        out.append(
            f'<line x1="{x(y)}" x2="{x(y)}" y1="{top - 8}" y2="{height - 22}" stroke="#e4e0d8"/>'
        )
        if y % 2:
            out.append(f'<text x="{x(y)}" y="50" text-anchor="middle">{y}</text>')
    previous = None
    for i, row in enumerate(rows):
        f = row["forecast"]
        y = top + row_h * i + row_h / 2
        if row["domain"] != previous:
            label = html.escape(results["domains"][row["domain"]]["label"])
            out.append(f'<text x="16" y="{y + 5}" font-weight="700">{label}</text>')
            out.append(
                f'<line x1="16" x2="{width - 16}" y1="{y - row_h / 2}" y2="{y - row_h / 2}" '
                'stroke="#c9c3b6"/>'
            )
            previous = row["domain"]
        title = row["title"] if row["kind"] == "institution" else "AI 达到顶尖水平"
        out.append(f'<text x="116" y="{y + 5}">{html.escape(title)}</text>')
        out.append(
            f'<line x1="{x(f["p10"]):.1f}" x2="{x(f["p90"]):.1f}" y1="{y}" y2="{y}" '
            'stroke="#8a8374" stroke-width="2"/>'
        )
        fill = "#1c1a17" if row["kind"] == "capability" else "#ffffff"
        if f["p50"] < last:
            out.append(
                f'<circle cx="{x(f["p50"]):.1f}" cy="{y}" r="6" fill="{fill}" '
                'stroke="#1c1a17" stroke-width="1.5"/>'
            )
        else:
            out.append(f'<text x="{x(last) + 6}" y="{y + 5}">2040 后</text>')
        out.append(
            f'<text x="{width - 16}" y="{y + 5}" text-anchor="end">'
            f'{html.escape(percent(f["by"]["2040"]))}</text>'
        )
    return "\n".join([*out, "</svg>"]) + "\n"


def fill(text: str, name: str, body: str) -> str:
    """Replace the block between ``<!-- name -->`` and ``<!-- /name -->``."""
    pattern = re.compile(rf"(<!-- {name} -->\n).*?(<!-- /{name} -->)", re.S)
    filled, count = pattern.subn(lambda m: m[1] + body + "\n" + m[2], text)
    if count != 1:
        raise ValueError(f"README needs exactly one {name} block, found {count}")
    return filled


def render_readme(text: str, results: dict, inputs: Inputs) -> str:
    text = fill(text, "forecasts", forecast_table(results))
    text = fill(text, "criteria", criteria_list(results))
    text = fill(text, "backtest", backtest_table(results, inputs))
    return fill(text, "sensitivity", sensitivity_table(results))


def main(results_dir: Path = RESULTS_DIR) -> None:
    inputs = load_inputs()
    results = build_results(inputs)
    results_dir.mkdir(exist_ok=True)
    (results_dir / "results.json").write_text(
        json.dumps(results, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )
    (results_dir / "timeline.svg").write_text(timeline_svg(results), encoding="utf-8")
    README.write_text(
        render_readme(README.read_text(encoding="utf-8"), results, inputs), encoding="utf-8"
    )
    print(f"{len(results['milestones'])} milestones -> {results_dir}")


if __name__ == "__main__":
    main()
