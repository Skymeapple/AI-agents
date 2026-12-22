"""Summarise exp2_trained_seed*.json into results/exp2_summary.txt."""
import json, os, glob
import numpy as np
from collections import defaultdict
from scipy.stats import spearmanr
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")
rows, models = [], []
for fn in sorted(glob.glob(os.path.join(R, "exp2_trained_seed*.json"))):
    d = json.load(open(fn)); rows += d["rows"]; models += d["models"]
cfg = d["config"]
# Concepts with no measurable causal effect on the trained model (teacher does not use them, or the
# network dropped them) have nothing to edit and a 0/0 error ratio; they are excluded and counted.
EPS = 1e-4
n_all = len([r for r in rows if r["method"] == "lmmse"])
dropped = sorted(set((r["seed"], r["d"], r["feature"]) for r in rows if r["noedit"] < EPS))
rows = [r for r in rows if r["noedit"] >= EPS]
out = [f"excluded (seed, d, feature) cases with no-edit effect < {EPS}: {len(dropped)} of {n_all}: {dropped}",f"seeds loaded: {sorted(set(r['seed'] for r in rows))}; features per model: {cfg['K_EVAL']}; fine-tuned features per model: {cfg['K_FT']}"]
methods = ["mean_ablate", "dom_projection", "probe_projection", "leace", "lmmse", "threshold_reader", "mlp_reader",
           "sae_l1_0.01", "sae_l1_0.03", "sae_l1_0.1"]
DS = cfg["DS"]
out.append("\n== trained models ==")
for dd in DS:
    ms = [m for m in models if m["d"] == dd]
    s = f"d={dd:<3} n/d={64/dd:.2f} task R2={np.mean([m['task_r2'] for m in ms]):.3f}"
    for l1 in cfg["SAE_L1"]:
        s += f" | SAE l1={l1}: recon R2={np.mean([m['sae'][str(l1)]['recon_r2'] for m in ms]):.3f} L0={np.mean([m['sae'][str(l1)]['l0'] for m in ms]):.1f}"
    out.append(s)
def table(key, title, stat=np.median):
    out.append(f"\n== {title} ==")
    out.append("d    " + "".join(f"{m[:13]:>14}" for m in methods))
    for dd in DS:
        out.append(f"{dd:<4} " + "".join(f"{stat([r[key] for r in rows if r['d']==dd and r['method']==m]):14.3f}" for m in methods))
table("fer", "output-level FER, median over seeds x 16 features")
out.append("\n== pooled (effect-weighted) output-level FER: sum of edit errors / sum of no-edit errors ==")
out.append("d    " + "".join(f"{m[:13]:>14}" for m in methods))
for dd in DS:
    out.append(f"{dd:<4} " + "".join(f"{sum(r['fer']*r['noedit'] for r in rows if r['d']==dd and r['method']==m)/sum(r['noedit'] for r in rows if r['d']==dd and r['method']==m):14.3f}" for m in methods))
table("fer", "output-level FER, 25th percentile", lambda v: np.percentile(v, 25))
table("fer", "output-level FER, 75th percentile", lambda v: np.percentile(v, 75))
table("fer_off", "off-target part of FER (inputs without the concept), median")
table("fer_on", "on-target part of FER (inputs with the concept), median")
out.append("\n== fine-tuning comparison (first 4 features per model; median FER) ==")
fm = ["dom_projection", "leace", "lmmse", "finetune_l1", "finetune_all", "threshold_reader", "mlp_reader", "sae_l1_0.03"]
out.append("d    " + "".join(f"{m[:13]:>14}" for m in fm))
for dd in DS:
    out.append(f"{dd:<4} " + "".join(f"{np.median([r['fer'] for r in rows if r['d']==dd and r['method']==m and r['feature']<cfg['K_FT']]):14.3f}" for m in fm))
out.append("\n== fraction of (model, feature) cases with FER > 1 (edit worse than no edit) ==")
out.append("d    " + "".join(f"{m[:13]:>14}" for m in methods))
for dd in DS:
    out.append(f"{dd:<4} " + "".join(f"{np.mean([r['fer']>1 for r in rows if r['d']==dd and r['method']==m]):14.3f}" for m in methods))
out.append("\n== diagnostic: does activation-space identifiability predict output-level edit error? ==")
L = [r for r in rows if r["method"] == "lmmse"]
x = np.array([r["pred_lmmse"] for r in L]); y = np.array([r["fer"] for r in L])
sr = spearmanr(x, y)
out.append(f"LMMSE edit: predicted FER (1-rho^2)var/E[f^2] vs realised output FER: n={len(L)} Spearman={sr.statistic:.3f} Pearson={np.corrcoef(x,y)[0,1]:.3f} median pred={np.median(x):.3f} median realised={np.median(y):.3f} frac realised>pred={np.mean(y>x):.3f} median |diff|={np.median(np.abs(x-y)):.3f}")
for dd in DS:
    xx = np.array([r["pred_lmmse"] for r in L if r["d"] == dd]); yy = np.array([r["fer"] for r in L if r["d"] == dd])
    out.append(f"  d={dd:<3} mean rho2={np.mean([r['rho2'] for r in L if r['d']==dd]):.3f}  median pred={np.median(xx):.3f} median realised={np.median(yy):.3f}  Spearman={spearmanr(xx,yy).statistic:.3f}")
E = [r for r in rows if r["fer_hspace"] is not None and r["method"] in methods]
x = np.array([r["fer_hspace"] for r in E]); y = np.array([r["fer"] for r in E])
out.append(f"all activation edits: h-space FER vs output FER: n={len(E)} Spearman={spearmanr(x,y).statistic:.3f} Pearson(log)={np.corrcoef(np.log(x+1e-9),np.log(y+1e-9))[0,1]:.3f}")
H = [r for r in rows if r["method"] == "lmmse"]
out.append(f"LMMSE edit, activation-space FER (measured at h): median={np.median([r['fer_hspace'] for r in H]):.3f}; max={max(r['fer_hspace'] for r in H):.3f}; frac > 1 = {np.mean([r['fer_hspace']>1 for r in H]):.3f}")
out.append("\n== SAE latent quality vs edit error ==")
for l1 in cfg["SAE_L1"]:
    S = [r for r in rows if r["method"] == f"sae_l1_{l1}"]
    c = np.array([r["latent_corr"] for r in S]); f = np.array([r["fer"] for r in S]); cs = np.array([r["dec_cos"] for r in S])
    out.append(f"l1={l1}: median latent corr={np.median(c):.3f} median decoder cos={np.median(cs):.3f} Spearman(corr, FER)={spearmanr(c,f).statistic:.3f}; "
               f"frac beating LMMSE={np.mean([s['fer'] < l['fer'] for s, l in zip(S, L)]):.3f}")
    for dd in DS:
        Sd = [r for r in S if r["d"] == dd]; Ld = [r for r in L if r["d"] == dd]
        out.append(f"   d={dd:<3} median corr={np.median([r['latent_corr'] for r in Sd]):.3f} dec cos={np.median([r['dec_cos'] for r in Sd]):.3f} frac beating LMMSE={np.mean([s['fer'] < l['fer'] for s, l in zip(Sd, Ld)]):.3f}")
out.append(f"\nweight-edit equivalence: max |output(rank-one weight edit) - output(LMMSE activation edit)| over all cases = {max(r['weight_edit_maxdiff'] for r in L):.2e}")
out.append(f"write-vector estimate: min / median cosine(estimated a, true embedding column) = {min(r['write_cos'] for r in L):.4f} / {np.median([r['write_cos'] for r in L]):.4f}")
open(os.path.join(R, "exp2_summary.txt"), "w").write("\n".join(out) + "\n"); print("\n".join(out))
