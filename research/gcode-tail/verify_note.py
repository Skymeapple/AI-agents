"""Cross-check every number quoted in the note against the archived output files.

The note was rewritten several times as later tests overturned earlier claims.
This guards against a number surviving a rewrite that its output file no longer
supports. Run it after any edit to the note or any rerun.

    python3 -I verify_note.py
"""
import json
import numpy as np

problems, checks = [], 0


def chk(label, claimed, actual, tol=0.006):
    global checks
    checks += 1
    if actual is None or abs(claimed - actual) > tol:
        problems.append(f"{label}: note says {claimed}, output says {actual}")


for tag, (mr, bw) in [("abs", (2.17e-05, 0.8953)), ("sq", (1.359e-04, 0.9808))]:
    d = json.load(open(f"out/polar_deep_{tag}.json"))
    chk(f"polar_deep[{tag}] mean_rank", mr, d["mean_rank"], tol=1e-6)
    chk(f"polar_deep[{tag}] better_worstcase", bw, d["better_worstcase"])

for tag, exp in [("abs", {"gmax": 0.069, "CVaR99": 0.142, "cmax": 0.8953, "Q90": 0.8041}),
                 ("sq", {"gmax": 0.2138, "CVaR99": 0.4560, "cmax": 0.9808, "Q90": 0.8959})]:
    d = json.load(open(f"out/tailfamily_{tag}.json"))["measures"]
    for k, v in exp.items():
        chk(f"tailfamily[{tag}].{k}", v, d[k]["frac_better"])

for tag, exp in [("abs", {"cmax": 0.8953, "breadth75": 0.9611, "depth75": 0.1520,
                          "breadth90": 0.4628, "depth90": 0.1102}),
                 ("sq", {"cmax": 0.9808, "breadth75": 0.9318, "depth75": 0.5353,
                         "breadth90": 0.8947, "depth90": 0.2761})]:
    d = json.load(open(f"out/decompose_{tag}.json"))["quantities"]
    for k, v in exp.items():
        chk(f"decompose[{tag}].{k}", v, d[k]["frac_better"])
for tag in ("abs", "sq"):
    d = json.load(open(f"out/decompose_{tag}.json"))["quantities"]
    chk(f"decompose[{tag}] SGC breadth75", 0.6066, d["breadth75"]["sgc"], 1e-3)
    chk(f"decompose[{tag}] SGC breadth90", 0.1967, d["breadth90"]["sgc"], 1e-3)

rows = [r for r in json.load(open("out/tailfamily_allscales.json")) if "frac_better" in r]
sub01 = [r for r in rows if r["mean_rank"] < 0.01]
for k, (a, b) in {"cmax": (82, 92), "CVaR90": (68, 71), "CVaR75": (68, 68),
                  "CVaR95": (64, 65), "CVaR50": (60, 43), "Q95": (55, 53),
                  "Q90": (52, 61), "CVaR99": (51, 55), "Q99": (45, 47),
                  "gmax": (40, 57), "Q75": (28, 24)}.items():
    chk(f"allscales.{k} all", a, 100 * np.mean([r["frac_better"][k] > 0.5 for r in rows]), 0.6)
    chk(f"allscales.{k} <0.01", b, 100 * np.mean([r["frac_better"][k] > 0.5 for r in sub01]), 0.6)
chk("allscales n_testable", 1062, len(rows), 0.5)
chk("allscales n_mean<0.01", 173, len(sub01), 0.5)

mr = np.array([r["mean_rank"] for r in json.load(open("out/aaindex_sweep.json"))["sweep"]])
chk("aaindex <0.05 pct", 35, 100 * (mr < 0.05).mean(), 0.6)
chk("aaindex <0.01 pct", 21, 100 * (mr < 0.01).mean(), 0.6)

v2 = json.load(open("out/variants_p2.json"))
chk("variants |z_mean|", 0.302,
    float(np.median([np.median(np.abs(v)) for v in v2["z_mean"].values()])), 0.002)
chk("variants |z_worst|", 0.207,
    float(np.median([np.median(np.abs(v)) for v in v2["z_worst"].values()])), 0.002)
chk("variants tables worst>mean", 8,
    sum(np.median(np.abs(v2["z_worst"][t])) > np.median(np.abs(v2["z_mean"][t]))
        for t in v2["z_mean"]), 0.5)

print(f"{checks} numbers cross-checked against archived output")
if problems:
    print("MISMATCHES:")
    for p in problems:
        print("  !", p)
    raise SystemExit(1)
print("no mismatches: every number quoted in the note matches its output file")
