"""Summarise exp1_linear.json into results/exp1_summary.txt."""
import json, os
import numpy as np
from collections import defaultdict
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
d = json.load(open(os.path.join(R, "exp1_linear.json")))
rows = d["rows"]; out = []
methods = ["mean_ablate", "dom_projection", "probe_projection", "leace", "lmmse", "threshold_reader", "mlp_reader"]
def agg(key):
    g = defaultdict(list)
    for r in rows: g[(r["ratio"], r["p"], r["method"])].append(r[key])
    return {k: float(np.mean(v)) for k, v in g.items()}
fer, on, off, rc = agg("fer"), agg("fer_on"), agg("fer_off"), agg("resid_corr")
for p in d["config"]["ps"]:
    out.append(f"\n== FER (edit error / no-edit error), p={p}; mean over seeds x features ==")
    out.append("n/d    " + "".join(f"{m[:14]:>16}" for m in methods))
    for ratio in d["config"]["ratios"]:
        out.append(f"{ratio:<6} " + "".join(f"{fer[(ratio,p,m)]:16.3f}" for m in methods))
out.append("\n== off-target share of FER (error on inputs where feature is absent), p=0.05 ==")
out.append("n/d    " + "".join(f"{m[:14]:>16}" for m in methods))
for ratio in d["config"]["ratios"]:
    out.append(f"{ratio:<6} " + "".join(f"{off[(ratio,0.05,m)]:16.3f}" for m in methods))
out.append("\n== fraction of cases with FER > 1 (edit worse than no edit), all p ==")
for m in ["dom_projection", "probe_projection", "leace", "lmmse"]:
    out.append(f"{m:18s} " + " ".join(f"n/d={ratio}: {np.mean([r['fer']>1 for r in rows if r['method']==m and r['ratio']==ratio]):.2f}" for ratio in d["config"]["ratios"]))
out.append("\n== DoM projection FER vs random-embedding approximation ((n-1)/d)*var/E[f^2] ==")
for p in d["config"]["ps"]:
    out.append(f"p={p}: " + " ".join(f"n/d={ratio}: {fer[(ratio,p,'dom_projection')]:.2f} vs {(ratio*32-1)/32*(p/3-p*p/4)/(p/3):.2f};" for ratio in d["config"]["ratios"]))
# analytic vs MC
out.append("\n== analytic prediction vs Monte Carlo (all configs with a closed form) ==")
for m in ["mean_ablate", "dom_projection", "leace", "lmmse"]:
    a = np.array([[r["fer_pred"], r["fer"]] for r in rows if r["method"] == m and r["ratio"] > 1])
    rel = np.abs(a[:, 1] - a[:, 0]) / a[:, 0]
    out.append(f"{m:18s} n={len(a)}  median rel.err={np.median(rel):.4f}  max rel.err={rel.max():.4f}  corr={np.corrcoef(a[:,0],a[:,1])[0,1]:.5f}")
# LEACE / LMMSE ratio vs 1/rho2
a = defaultdict(dict)
for r in rows:
    if r["ratio"] > 1 and r["method"] in ("leace", "lmmse"):
        a[(r["ratio"], r["p"], r["seed"], r["feature"])][r["method"]] = (r["fer"], r["rho2"])
ratio_emp = np.array([v["leace"][0] / v["lmmse"][0] for v in a.values()])
ratio_th = np.array([1 / v["lmmse"][1] for v in a.values()])
out.append(f"\nLEACE/LMMSE FER ratio vs 1/rho^2: n={len(ratio_emp)}, median rel.err={np.median(np.abs(ratio_emp-ratio_th)/ratio_th):.4f}, max rel.err={np.max(np.abs(ratio_emp-ratio_th)/ratio_th):.4f}")
out.append("\n== conservation law: sum_i rho_i^2 vs d=32 ==")
g = defaultdict(list)
for c in d["conservation"]: g[c["ratio"]].append((c["sum_rho2"], c["mean_rho2"], c["d_over_n"]))
for k, v in g.items():
    v = np.array(v); out.append(f"n/d={k:<4} sum rho2: min={v[:,0].min():.6f} max={v[:,0].max():.6f}  mean rho2={v[:,1].mean():.4f}  d/n={v[0,2]:.4f}")
# ceiling: lmmse fer vs (1-d/n)*var/m2
out.append("\n== LMMSE FER vs homogeneous-case prediction (1-d/n)*var/E[f^2] and nonlinear gain ==")
out.append("p      n/d   pred_ceiling  lmmse   threshold  mlp    mlp/lmmse")
for p in d["config"]["ps"]:
    var, m2 = p/3 - p*p/4, p/3
    for ratio in d["config"]["ratios"]:
        pred = (1 - min(1, 1/ratio)) * var / m2
        l, t, m = fer[(ratio,p,"lmmse")], fer[(ratio,p,"threshold_reader")], fer[(ratio,p,"mlp_reader")]
        out.append(f"{p:<6} {ratio:<5} {pred:10.3f} {l:9.3f} {t:9.3f} {m:8.3f} {(m/l if l>1e-6 else float('nan')):8.3f}")
out.append("\n== write misalignment (LMMSE reader), MC vs decomposition ==")
g = defaultdict(list)
for w in d["write_misalignment"]:
    if w["ratio"] == 2.0 and w["p"] == 0.05: g[w["angle_deg"]].append((w["fer"], w["fer_pred"]))
for k, v in g.items():
    v = np.array(v); out.append(f"n/d=2,p=0.05 angle={k:>2} deg: FER MC={v[:,0].mean():.3f} pred={v[:,1].mean():.3f}")
allw = np.array([[w["fer"], w["fer_pred"]] for w in d["write_misalignment"] if w["ratio"] > 1])
out.append(f"all configs: max rel.err MC vs pred = {np.max(np.abs(allw[:,0]-allw[:,1])/allw[:,1]):.4f} (n={len(allw)})")
open(os.path.join(R, "exp1_summary.txt"), "w").write("\n".join(out) + "\n"); print("\n".join(out))
