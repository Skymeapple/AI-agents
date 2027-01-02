"""Draw the four report figures as SVG from data/results.json.

Usage:  python ai2027/figures.py        (offline, no plotting library)
"""
from __future__ import annotations

import datetime
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
INK, MUTED, GRID, PAPER = "#191919", "#666666", "#e4e4e4", "#ffffff"
BLUE, ORANGE, PALE = "#257de0", "#f47230", "#a9cdf5"
FONT = "'Noto Sans CJK SC','PingFang SC','Microsoft YaHei',sans-serif"

FIELDS = {
    "Computer Science": "计算机科学", "Decision Sciences": "决策科学",
    "Pharmacology, Toxicology and Pharmaceutics": "药理与毒理",
    "Business, Management and Accounting": "商业与管理", "Engineering": "工程",
    "Social Sciences": "社会科学", "Earth and Planetary Sciences": "地球与行星科学",
    "Arts and Humanities": "人文艺术", "Physics and Astronomy": "物理与天文",
    "Economics, Econometrics and Finance": "经济与金融", "Medicine": "医学",
    "Materials Science": "材料科学", "Psychology": "心理学", "Chemistry": "化学",
    "Biochemistry, Genetics and Molecular Biology": "生化与分子生物", "Mathematics": "数学",
}
SECTORS = {
    "Information": "信息业", "Professional services": "专业服务", "Finance and insurance": "金融保险",
    "Education": "教育", "Real estate": "房地产", "Health care": "医疗", "Manufacturing": "制造",
    "Wholesale": "批发", "Administrative support": "行政支持", "Arts and recreation": "文体娱乐",
    "Retail": "零售", "Construction": "建筑", "Accommodation and food": "住宿餐饮",
    "Transport and warehousing": "运输仓储",
}


def text(x: float, y: float, s: str, size: int = 13, fill: str = INK, anchor: str = "start", weight: int = 400) -> str:
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" fill="{fill}" '
            f'text-anchor="{anchor}" font-weight="{weight}">{s}</text>')


def line(x1: float, y1: float, x2: float, y2: float, stroke: str = GRID, width: float = 1) -> str:
    return f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{stroke}" stroke-width="{width}"/>'


def dot(x: float, y: float, fill: str, stroke: str = PAPER) -> str:
    return f'<circle cx="{x:.1f}" cy="{y:.1f}" r="5" fill="{fill}" stroke="{stroke}" stroke-width="2"/>'


def svg(name: str, height: int, title: str, subtitle: str, body: list[str]) -> None:
    head = text(20, 30, title, 18, weight=700) + text(20, 52, subtitle, 13, MUTED)
    (HERE / "figures").mkdir(exist_ok=True)
    (HERE / "figures" / f"{name}.svg").write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 820 {height}" font-family="{FONT}" role="img" '
        f'aria-label="{title}"><rect width="820" height="{height}" fill="{PAPER}"/>{head}{"".join(body)}</svg>\n')


def rows(items: list[tuple], top: int, xs, ticks: list[int]) -> list[str]:
    """Dot rows: (label, earlier, later, low, high, note). Low and high may be None."""
    bottom = top + 26 * len(items)
    out = [line(xs(t), top - 8, xs(t), bottom) + text(xs(t), bottom + 18, f"{t}%", 12, MUTED, "middle") for t in ticks]
    for i, (label, a, b, low, high, note) in enumerate(items):
        y = top + 26 * i + 8
        out.append(text(140, y + 4, label, 13, anchor="end"))
        if low is not None:
            out.append(line(xs(low), y, xs(high), y, PALE, 8))
        out.append(line(xs(a), y, xs(b), y, BLUE, 2) + dot(xs(a), y, PAPER, BLUE) + dot(xs(b), y, BLUE))
        out.append(text(xs(max(b, high or 0)) + 12, y + 4, note, 12, MUTED))
    return out


def disciplines(r: dict) -> None:
    f = r["disciplines"]["fields"]
    items = sorted(((zh, f[k]["shares"]["2025"], f[k]["shares"]["2026"], f[k]["p10"], f[k]["p90"],
                     f"{f[k]['shares']['2026']:.1f} → {f[k]['p50']:.1f}") for k, zh in FIELDS.items()), key=lambda t: -t[2])
    svg("disciplines", 540, "计算机科学接近平台期，多数学科仍在上升",
        "核心期刊中 AI 相关论文占比，1–9 月。空心 2025，实心 2026，浅色带为 2027 年 80% 区间；数字为 2026 → 2027 中位",
        rows(items, 84, lambda v: 156 + v * 10.2, [0, 10, 20, 30, 40, 50]))


def sectors(r: dict) -> None:
    s = r["adoption"]["us_sectors"]
    items = sorted(((zh, s[k]["start"], s[k]["end"], None, None, f"{s[k]['start']} → {s[k]['end']}")
                    for k, zh in SECTORS.items()), key=lambda t: -t[2])
    svg("sectors", 490, "美国各行业使用率都在上升，制造和建筑接近翻倍",
        "使用 AI 的企业占比。空心为 2025 年 11 月起六期均值，实心为截至 2026 年 11 月底六期均值（普查局 BTOS）",
        rows(items, 84, lambda v: 156 + v * 11, [0, 10, 20, 30, 40, 50]))


def timeline(start: str, end: str):
    a, b = (datetime.date.fromisoformat(d).toordinal() for d in (start, end))
    return lambda d: 60 + 640 * (datetime.date.fromisoformat(d).toordinal() - a) / (b - a)


def path(points: list[tuple[float, float]], stroke: str) -> str:
    d = "M" + "L".join(f"{x:.1f},{y:.1f}" for x, y in points)
    return f'<path d="{d}" fill="none" stroke="{stroke}" stroke-width="2" stroke-linejoin="round"/>'


def projection(x0: float, y0: float, x1: float, mid: float, low: float, high: float) -> str:
    return (f'<path d="M{x0:.1f},{y0:.1f}L{x1:.1f},{high:.1f}L{x1:.1f},{low:.1f}Z" fill="{PALE}" opacity="0.5"/>'
            + f'<path d="M{x0:.1f},{y0:.1f}L{x1:.1f},{mid:.1f}" stroke="{BLUE}" stroke-width="2" stroke-dasharray="6 4"/>')


def capability(r: dict) -> None:
    c = r["capability"]
    xs, ys = timeline("2024-01-01", "2027-12-31"), lambda v: 380 - (v - 100) * 2.7
    body = [line(60, ys(t), 700, ys(t)) + text(52, ys(t) + 4, str(t), 12, MUTED, "end") for t in range(100, 211, 20)]
    body += [text(xs(f"{y}-07-01"), 402, str(y), 12, MUTED, "middle") for y in range(2024, 2028)]
    us, cn = (c["curve"][k] + [["2026-12-31", c["year_end"]["2026"][k]]] for k in ("us", "china"))
    body.append(projection(xs(us[-1][0]), ys(us[-1][1]), xs("2027-12-31"), ys(c["p50"]), ys(c["p10"]), ys(c["p90"])))
    for pts, colour in ((us, BLUE), (cn, ORANGE)):
        body.append(path([(xs(d), ys(v)) for d, v in pts if v], colour))
    body.append(text(708, ys(c["p50"]) + 4, f"{c['p50']:.0f}（{c['p10']:.0f}–{c['p90']:.0f}）", 12, MUTED))
    body.append(text(xs(us[-1][0]) - 8, ys(us[-1][1]) - 10, f"美国 {us[-1][1]:.1f}", 13, anchor="end"))
    body.append(text(xs(cn[-1][0]) + 8, ys(cn[-1][1]) + 14, f"中国 {cn[-1][1]:.1f}", 13))
    svg("capability", 420, f"中国最强模型落后美国约 {c['year_end']['2026']['lag_months']} 个月，一年来没有明显缩小",
        "Epoch 能力指数，公开可用的最强模型。虚线与浅色区为 2027 年预测，区间宽度为假定", body)


def adoption(r: dict) -> None:
    a = r["adoption"]
    xs, ys = timeline("2025-11-01", "2027-12-31"), lambda v: 360 - v * 7
    pts = list(a["us_series"].items())
    end = a["us_end_2027"]
    body = [line(60, ys(t), 700, ys(t)) + text(52, ys(t) + 4, f"{t}%", 12, MUTED, "end") for t in (0, 10, 20, 30, 40)]
    body += [text(xs(d), 382, s, 12, MUTED, "middle") for d, s in
             (("2026-01-01", "2026 年 1 月"), ("2026-07-01", "7 月"), ("2027-01-01", "2027 年 1 月"), ("2027-07-01", "7 月"))]
    body.append(projection(xs(pts[-1][0]), ys(pts[-1][1]), xs("2027-12-31"), ys(end["p50"]), ys(end["p10"]), ys(end["p90"])))
    body.append(path([(xs(d), ys(v)) for d, v in pts], BLUE))
    body.append(text(xs(pts[0][0]), ys(pts[0][1]) + 22, f"{pts[0][1]}%") + text(xs(pts[-1][0]), ys(pts[-1][1]) + 24, f"{pts[-1][1]}%", anchor="middle"))
    body.append(text(708, ys(end["p50"]) + 4, f"{end['p50']}%", 13))
    body.append(text(708, ys(end["p50"]) + 20, f"{end['p10']}–{end['p90']}", 12, MUTED))
    svg("adoption", 400, "美国企业使用率在 2026 年下半年提速",
        "过去两周在任一业务环节使用 AI 的企业占比（普查局 BTOS）。虚线与浅色区为预测，区间宽度为假定", body)


def main() -> None:
    results = json.loads((HERE / "data" / "results.json").read_text())
    for draw in (disciplines, sectors, capability, adoption):
        draw(results)


if __name__ == "__main__":
    main()
