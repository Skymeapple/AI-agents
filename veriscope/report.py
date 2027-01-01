"""Markdown tables from the registry, the stored results and the domain map.

docs/FORMAL_VERIFICATION.md contains this output between markers; a test keeps
the two equal.
"""

from __future__ import annotations

from .claims import HERE, Grade, Registry

RESULTS = HERE / "results.json"


def scenarios(reg: Registry, results: dict) -> str:
    by_id = {r["scenario"]: r for r in results["scenarios"]}
    out = [f"检查所用：{results['lean']}", "", "| 场景 | 总等级 | 定理 | 代码比对 | 第二内核 | 植入错误被抓到 |",
           "|---|---|---|---|---|---|"]
    for s in reg.scenarios:
        r = by_id[s.id]
        counts = [f"{n} {g.value}" for g in reversed(Grade)
                  if (n := sum(c["grade"] == g.value for c in r["claims"]))]
        caught = sum(m["fault_is_real"] and m["proof_breaks"] and m["tests_notice"] for m in r["mutants"])
        out.append(f"| {s.name} | `{r['grade']}` | {'，'.join(counts)} | {r['code_matches']['samples']} 个样本一致 "
                   f"| {r['second_kernel']} | {caught}/{len(r['mutants'])} |")
    for s in reg.scenarios:
        grades = {c["theorem"]: c["grade"] for c in by_id[s.id]["claims"]}
        out += ["", f"### {s.name}", "", f"**需求。** {s.requirement}", "", "| 结论 | 等级 | 依赖的前提 |", "|---|---|---|"]
        used = set()
        for c in s.claims:
            needs = list(dict.fromkeys(c.assumes.values()))
            used.update(needs)
            out.append(f"| {c.says}（`{c.theorem}`） | `{grades[c.theorem]}` "
                       f"| {'；'.join(s.assumptions[a].text for a in needs) or '无'} |")
        model = [a for k, a in s.assumptions.items() if k not in used]
        out += ["", "建模假设（Lean 不检查）：" + "；".join(
            f"{a.text}（`{a.grade.value}`：{a.provenance.detail}）" for a in model) + "。",
            "", "不证明：" + "；".join(s.not_proved) + "。"]
    return "\n".join(out)


def domains(domain_map: list[dict], reg: Registry) -> str:
    here: dict[str, list[str]] = {}
    for s in reg.scenarios:
        here.setdefault(s.domain, []).append(f"{s.name}（场景）")
    for p in reg.projects:
        here.setdefault(p["domain"], []).append(f"`{p['path']}`")
    out = []
    for group, title in (("science", "科学"), ("industry", "行业")):
        out += [f"### {title}", "", "| 领域 | 可以形式化什么 | 已有成果（有出处） | 缺口（本研究判断） | 本仓库 |",
                "|---|---|---|---|---|"]
        for d in domain_map:
            if d["group"] == group:
                done = "<br>".join(f"{r['claim']} [出处]({r['reference']})" for r in d["results"]) or "未找到可靠出处"
                out.append(f"| {d['name']} | {d['objects']} | {done} | {d['gap']} | {'<br>'.join(here.get(d['id'], ['—']))} |")
        out.append("")
    return "\n".join(out).rstrip()
