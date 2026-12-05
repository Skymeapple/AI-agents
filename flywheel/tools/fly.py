#!/usr/bin/env python3
"""Flywheel memory and scheduler. Standard library only.

Stores three append-friendly JSONL files under knowledge/ and reads tag weights
from PROFILE.md. See PROTOCOL.md for how the daily and weekly runs use it.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KNOW = ROOT / "knowledge"
FILES = {"q": "questions.jsonl", "f": "findings.jsonl", "p": "predictions.jsonl"}
EXPLORE_EVERY = 5  # every 5th pick explores the least-covered tag
STOP = set("the a an of in on to for and or is are by with what how when which does do at as be from its it this that".split())


def today():
    return dt.date.today()


def parse_date(s):
    return dt.date.fromisoformat(s) if s else None


def load(kind, root=KNOW):
    path = root / FILES[kind]
    if not path.exists():
        return []
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]


def save(kind, rows, root=KNOW):
    root.mkdir(parents=True, exist_ok=True)
    text = "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows)
    (root / FILES[kind]).write_text(text, encoding="utf-8")


def next_id(rows, prefix):
    nums = [int(r["id"][1:]) for r in rows if re.fullmatch(prefix + r"\d+", r["id"])]
    return f"{prefix}{max(nums, default=0) + 1:03d}"


def weights(profile=ROOT / "PROFILE.md"):
    """Read `| \\`tag\\` | 0.24 |` rows from the profile's interest table."""
    w = {}
    for m in re.finditer(r"^\|\s*`([\w-]+)`\s*\|\s*([0-9.]+)\s*\|", profile.read_text(encoding="utf-8"), re.M):
        w[m.group(1)] = float(m.group(2))
    return w


def words(text):
    return {t for t in re.findall(r"[a-z0-9]+", text.lower()) if t not in STOP and len(t) > 2}


def related(question, findings, k=5):
    """Findings with the same tag that share at least two content words."""
    qw = words(question["text"])
    scored = []
    for f in findings:
        overlap = len(qw & words(f["claim"]))
        if f["tag"] == question["tag"] and overlap >= 2:
            scored.append((overlap, f))
    return [f for _, f in sorted(scored, key=lambda x: -x[0])[:k]]


def score(q, w, done, on):
    """profile weight x value x freshness x age bonus. Explained in PROTOCOL.md D2."""
    recent_same_tag = sum(
        1 for d in done if d["tag"] == q["tag"] and (on - parse_date(d["done_on"])).days <= 14
    )
    freshness = 1 / (1 + recent_same_tag)
    age = (on - parse_date(q["added"])).days
    age_bonus = 1 + min(max(age, 0), 30) / 60  # up to +50% for questions waiting a month
    return w.get(q["tag"], 0.02) * q["value"] * freshness * age_bonus


def pick(questions, w, on=None):
    on = on or today()
    open_q = [q for q in questions if q["status"] == "open"]
    if not open_q:
        return None, "queue empty"
    done = [q for q in questions if q["status"] == "done"]
    if len(done) % EXPLORE_EVERY == EXPLORE_EVERY - 1:
        coverage = {}
        for d in done:
            if (on - parse_date(d["done_on"])).days <= 30:
                coverage[d["tag"]] = coverage.get(d["tag"], 0) + 1
        least = min({q["tag"] for q in open_q}, key=lambda t: (coverage.get(t, 0), t))
        pool = [q for q in open_q if q["tag"] == least]
        best = max(pool, key=lambda q: (q["value"], q["id"]))
        return best, f"explore: least-covered tag '{least}' ({coverage.get(least, 0)} runs in 30 days)"
    best = max(open_q, key=lambda q: (score(q, w, done, on), q["value"], q["id"]))
    return best, f"exploit: score {score(best, w, done, on):.3f}"


def brier(preds):
    res = [p for p in preds if p.get("outcome") in ("hit", "miss")]
    if not res:
        return None, 0
    total = sum((p["p"] - (1 if p["outcome"] == "hit" else 0)) ** 2 for p in res)
    return total / len(res), len(res)


def due(on=None, root=KNOW):
    on = on or today()
    f_due = [f for f in load("f", root) if f.get("recheck_on") and parse_date(f["recheck_on"]) <= on]
    p_due = [p for p in load("p", root) if p.get("outcome") is None and parse_date(p["resolve_on"]) <= on]
    return f_due, p_due


# ---------- commands ----------

def cmd_status(a):
    qs, fs, ps = load("q"), load("f"), load("p")
    open_q = [q for q in qs if q["status"] == "open"]
    f_due, p_due = due()
    b, n = brier(ps)
    print(f"questions: {len(open_q)} open, {len(qs) - len(open_q)} done | findings: {len(fs)} | predictions: {len(ps)}")
    print(f"calibration: " + (f"Brier {b:.3f} over {n} resolved" if b is not None else "no resolved predictions yet"))
    if p_due:
        print("\npredictions to resolve today:")
        for p in p_due:
            print(f"  {p['id']}  p={p['p']}  {p['claim']}")
    if f_due:
        print("\nfindings due for re-check:")
        for f in f_due:
            print(f"  {f['id']}  [{f['tag']}] {f['claim'][:100]}")
    by_tag = {}
    for q in open_q:
        by_tag[q["tag"]] = by_tag.get(q["tag"], 0) + 1
    print("\nopen questions by tag: " + ", ".join(f"{t} {n}" for t, n in sorted(by_tag.items())))


def cmd_next(a):
    qs = load("q")
    q, why = pick(qs, weights())
    if not q:
        print(why)
        return
    print(f"{q['id']}  [{q['tag']}] value {q['value']}  ({why})")
    print(f"  {q['text']}")
    if q.get("playbook"):
        print(f"  playbook: playbooks/{q['playbook']}")
    rel = related(q, load("f"))
    if rel:
        print("  read first (related findings):")
        for f in rel:
            print(f"    {f['id']} {f['claim'][:110]}")


def cmd_add_question(a):
    qs = load("q")
    row = {"id": next_id(qs, "Q"), "tag": a.tag, "value": a.value, "text": a.text,
           "playbook": a.playbook, "added": str(today()), "status": "open"}
    qs.append(row)
    save("q", qs)
    print(row["id"])


def cmd_done(a):
    qs = load("q")
    for q in qs:
        if q["id"] == a.id:
            q.update(status="done", done_on=str(today()), output=a.output)
            save("q", qs)
            print(f"{a.id} done")
            return
    sys.exit(f"no question {a.id}")


def cmd_add_finding(a):
    fs = load("f")
    row = {"id": next_id(fs, "F"), "tag": a.tag, "claim": a.claim, "source": a.source,
           "confidence": a.confidence, "added": str(today()),
           "recheck_on": str(today() + dt.timedelta(days=a.recheck)) if a.recheck else None}
    fs.append(row)
    save("f", fs)
    print(row["id"])


def cmd_add_prediction(a):
    if not 0 <= a.p <= 1:
        sys.exit("--p must be between 0 and 1")
    ps = load("p")
    row = {"id": next_id(ps, "P"), "tag": a.tag, "claim": a.claim, "p": a.p,
           "made": str(today()), "resolve_on": a.resolve_on, "outcome": None, "note": None}
    ps.append(row)
    save("p", ps)
    print(row["id"])


def cmd_resolve(a):
    ps = load("p")
    for p in ps:
        if p["id"] == a.id:
            p.update(outcome=a.outcome, note=a.note, resolved=str(today()))
            save("p", ps)
            print(f"{a.id} {a.outcome}")
            return
    sys.exit(f"no prediction {a.id}")


def cmd_digest(a):
    since = today() - dt.timedelta(days=a.days)
    qs, fs, ps = load("q"), load("f"), load("p")
    new_f = [f for f in fs if parse_date(f["added"]) >= since]
    closed = [q for q in qs if q.get("done_on") and parse_date(q["done_on"]) >= since]
    opened = [q for q in qs if parse_date(q["added"]) >= since]
    resolved = [p for p in ps if p.get("resolved") and parse_date(p["resolved"]) >= since]
    b, n = brier(ps)
    out = [f"# Flywheel digest, {since} to {today()}", ""]
    out.append(f"{len(closed)} questions answered, {len(opened)} opened, {len(new_f)} findings added, "
               f"{len(resolved)} predictions resolved.")
    out.append("Calibration: " + (f"Brier {b:.3f} over {n} resolved predictions." if b is not None else "nothing resolved yet."))
    if closed:
        out += ["", "## Answered", *[f"- {q['id']} [{q['tag']}] {q['text']} → {q.get('output') or 'no link'}" for q in closed]]
    if new_f:
        out += ["", "## New findings"]
        for tag in sorted({f["tag"] for f in new_f}):
            out.append(f"### {tag}")
            out += [f"- {f['claim']} ({f['confidence']}; {f['source']})" for f in new_f if f["tag"] == tag]
    if resolved:
        out += ["", "## Predictions resolved", *[f"- {p['id']} {p['outcome']} (p={p['p']}): {p['claim']}" for p in resolved]]
    print("\n".join(out))


def main(argv=None):
    ap = argparse.ArgumentParser(prog="fly", description=__doc__)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("status").set_defaults(fn=cmd_status)
    sub.add_parser("next").set_defaults(fn=cmd_next)
    s = sub.add_parser("add-question"); s.add_argument("text"); s.add_argument("--tag", required=True)
    s.add_argument("--value", type=int, choices=range(1, 6), default=3); s.add_argument("--playbook")
    s.set_defaults(fn=cmd_add_question)
    s = sub.add_parser("done"); s.add_argument("id"); s.add_argument("--output"); s.set_defaults(fn=cmd_done)
    s = sub.add_parser("add-finding"); s.add_argument("--claim", required=True); s.add_argument("--tag", required=True)
    s.add_argument("--source", required=True); s.add_argument("--confidence", choices=["low", "med", "high"], default="med")
    s.add_argument("--recheck", type=int, default=90, help="days until re-check; 0 for never")
    s.set_defaults(fn=cmd_add_finding)
    s = sub.add_parser("add-prediction"); s.add_argument("--claim", required=True); s.add_argument("--tag", required=True)
    s.add_argument("--p", type=float, required=True); s.add_argument("--resolve-on", required=True)
    s.set_defaults(fn=cmd_add_prediction)
    s = sub.add_parser("resolve"); s.add_argument("id"); s.add_argument("--outcome", choices=["hit", "miss", "partial"], required=True)
    s.add_argument("--note"); s.set_defaults(fn=cmd_resolve)
    s = sub.add_parser("digest"); s.add_argument("--days", type=int, default=7); s.set_defaults(fn=cmd_digest)
    a = ap.parse_args(argv)
    a.fn(a)


if __name__ == "__main__":
    main()
