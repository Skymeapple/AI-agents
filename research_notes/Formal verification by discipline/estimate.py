"""Time to reach each level of formal verification, from inputs.csv.

Time = ramp + max(proof generation, human statement review, serial chain).
The three run in parallel, so the slowest sets the date. Most inputs are
assumptions: read the output as "what would have to be true", not a forecast.
`grade` in inputs.csv describes the central value; `detail` says where the two
ends come from. The optimistic and pessimistic cases move every input at once,
so they are outer bounds; the one-at-a-time sensitivity is the fairer range.

Run: python estimate.py
"""
import csv
import math
from pathlib import Path

CASES = ("optimistic", "central", "pessimistic")


def load():
    with open(Path(__file__).with_name("inputs.csv"), encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    return rows, {c: {r["key"]: float(r[c]) for r in rows} for c in CASES}


def generation_years(units, unit_cost, p):
    """Years to spend through the work when the unit cost halves every h years."""
    h = p["cost_halving"] / math.log(2)
    return h * math.log(1 + units * unit_cost / p["budget"] / h)


def review_years(items, p):
    hours = items * p["review_hours"] * p["reviews_per_item"]
    return hours / (p["reviewers"] * p["review_hours_per_year"])


def parts(level, p):
    """Return (generation, review, serial) in years."""
    if level == "L2 math":
        return (generation_years(p["l2_books"], p["cost_per_book"], p),
                review_years(p["l2_books"] * p["targets_per_book"], p), p["serial_l2"])
    if level.startswith("L3 math"):
        per_paper = {"no human review": 0, "headline review": p["headline_items"],
                     "every statement": p["items_per_paper"]}[level.split(", ")[1]]
        return (generation_years(p["l3_papers"], p["cost_per_paper"], p),
                review_years(p["l3_papers"] * per_paper, p), p["serial_l3"])
    if level == "L2 systems":  # effort here is the human part: specs and steering
        return 0.0, p["sys_components"] * p["sys_effort"] / p["sys_people"], p["serial_sys"]
    raise ValueError(level)


LEVELS = ("L2 math", "L3 math, no human review", "L3 math, headline review", "L3 math, every statement",
          "L2 systems")


def years(level, p):
    return p["ramp"] + max(parts(level, p))


def main():
    rows, cases = load()
    print("grades:", {g: sum(r["grade"] == g for r in rows) for g in ("observed", "sourced", "assumed")})
    print("\n| level | case | generation | review | serial | total years | binding |\n|---|---|---|---|---|---|---|")
    for level in LEVELS:
        for c in CASES:
            t = parts(level, cases[c])
            name = ("generation", "review", "serial")[t.index(max(t))]
            print(f"| {level} | {c} | {t[0]:.2f} | {t[1]:.2f} | {t[2]:.2f} | {years(level, cases[c]):.1f} | {name} |")
    mid = cases["central"]
    for level in LEVELS:
        print(f"\nsensitivity, {level} (central {years(level, mid):.1f} years; one input moved at a time)")
        swing = []
        for r in rows:
            lo, hi = (years(level, {**mid, r["key"]: cases[c][r["key"]]}) for c in ("optimistic", "pessimistic"))
            if abs(hi - lo) > 0.05:
                swing.append((abs(hi - lo), r["key"], lo, hi, r["grade"]))
        for _, k, lo, hi, g in sorted(swing, reverse=True)[:6]:
            print(f"  {k:22s} {lo:6.1f} .. {hi:6.1f}  ({g})")
    print("\nreviewers needed to finish L3 review in 3 years, other inputs central:")
    for level in LEVELS[2:4]:
        print(f"  {level}: {parts(level, mid)[1] * mid['reviewers'] / 3:,.0f}")
    print(f"generation cost at today's prices, central: L3 ${mid['l3_papers'] * mid['cost_per_paper'] / 1e9:.1f}B;"
          f" L2: ${mid['l2_books'] * mid['cost_per_book'] / 1e6:.0f}M")


if __name__ == "__main__":
    main()
