"""Evaluate every pre-registered hypothesis (PROTOCOL.md) against the saved results and
print the numbers quoted in README.md. Thresholds are the protocol's, unchanged."""
from __future__ import annotations

import glob
import json

import numpy as np

from .common import RESULTS, load_json


def verdict(ok):
    return "PASS" if ok else "FAIL"


def ms(x):
    x = np.asarray(x, float)
    return f"{x.mean():.3f} ± {x.std():.3f}" if len(x) > 1 else f"{x.mean():.3f}"


def t1():
    print("## T1 deep linear networks")
    for dist, name in (("wide", "t1_linear_bias"), ("narrow", "t1_linear_bias_narrow")):
        r = load_json(name)
        print(f"\n### {dist}: lambda = {r['lambda']}, rho = {r['rho']}")
        print("| objective | L | init | Spearman(t*, lambda) | Spearman(t*, rho) | Spearman(t*, theory) |")
        print("|---|---|---|---|---|---|")
        groups = {}
        for x in r["runs"]:
            fam = "assumption-4.1" if x["init"].startswith(("diag", "orth")) else "gaussian"
            groups.setdefault((x["kind"], x["L"], fam), []).append(x)
        for (k, L, fam), xs in groups.items():
            f = lambda key: ms([v[key] for v in xs if v[key] is not None and np.isfinite(v[key])]) \
                if any(v[key] is not None and np.isfinite(v[key]) for v in xs) else "–"
            print(f"| {k} | {L} | {fam} | {f('spearman_t_lambda')} | {f('spearman_t_rho')} | {f('spearman_t_theory')} |")
        for fam in ("assumption-4.1", "gaussian"):
            g = lambda k, L: [v for v in groups[(k, L, fam)]]
            h1a = all(v["spearman_t_lambda"] <= -0.8 for L in (1, 2, 3, 4) for v in g("mae", L))
            h1b = all(v["spearman_t_rho"] <= -0.8 for L in (2, 3, 4) for v in g("jepa", L))
            m = lambda L: np.mean([v["spearman_t_rho"] for v in g("jepa", L)])
            h1c = m(4) < m(1)
            print(f"\n{dist}/{fam}: H1a {verdict(h1a)}, H1b {verdict(h1b)}, "
                  f"H1c {verdict(h1c)} (Spearman(t*,rho) L=1 {m(1):+.2f} -> L=4 {m(4):+.2f})")
    t1_convergence()


def t1_convergence():
    try:
        r = load_json("t1_convergence")
    except FileNotFoundError:
        return
    print(f"\n### Gaussian init continued to {r['max_steps']:,} steps (PROTOCOL amendment 3)")
    print("Features below 0.04 at 400k steps, by class at the end (F settled non-zero, Z zero, U undecided); "
          "kick = Z features pushed back to 0.01 and run 2M more steps.")
    print("| objective | L | runs | unlearned at 400k | -> F | -> Z | -> U | kicked: stable / unstable / neither "
          "| all features: F / Z / U | F within 3% of theory | max grad entry |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    tot = {}
    for kind in ("jepa", "mae"):
        for L in (1, 2, 3, 4):
            xs = [x for x in r["runs"] if x["kind"] == kind and x["L"] == L]
            if not xs:
                continue
            un = [c for x in xs for c, u in zip(x["class"], x["unlearned_at_400k"]) if u]
            al = [c for x in xs for c in x["class"]]
            ks = [v["amp"][-1] for x in xs for v in x["kick"].values()]
            st, us = sum(a < 1e-3 for a in ks), sum(a > 0.04 for a in ks)
            at = sum(sum(x["at_theory_fixed_point"]) for x in xs)
            c = {k: un.count(k) for k in "FZU"}
            t = tot.setdefault(kind, {"n": 0, "F": 0, "Z": 0, "U": 0, "kick": 0, "stable": 0})
            for k in "FZU":
                t[k] += c[k]
            t["n"] += len(un); t["kick"] += len(ks); t["stable"] += st
            print(f"| {kind} | {L} | {len(xs)} | {len(un)} | {c['F']} | {c['Z']} | {c['U']} | "
                  f"{st} / {us} / {len(ks) - st - us} | {al.count('F')} / {al.count('Z')} / {al.count('U')} | "
                  f"{at} of {al.count('F')} | {max(x['grad_max_final'] for x in xs):.1e} |")
    if "jepa" in tot:
        t = tot["jepa"]
        if t["n"] and t["Z"] == t["n"] and t["stable"] == t["kick"]:
            v = "SUPPORTED"
        elif t["n"] and t["F"] == t["n"]:
            v = "REFUTED (slow dynamics)"
        else:
            v = "MIXED"
        print(f"\nH1d {v}: of {t['n']} JEPA features below 0.04 at 400k steps, {t['Z']} end in Z, "
              f"{t['F']} in F, {t['U']} in U; {t['stable']} of {t['kick']} kicked Z features returned to zero.")
    if "mae" in tot:
        t = tot["mae"]
        print(f"MAE control: of {t['n']} features below 0.04 at 400k steps, {t['F']} end in F, "
              f"{t['Z']} in Z, {t['U']} in U.")


def ssl_rows(methods):
    rows = {}
    for f in sorted(glob.glob(str(RESULTS / "ssl_*.json"))):
        x = json.load(open(f))
        if x["method"] in methods:
            rows.setdefault(x["method"], []).append(x)
    return rows


def table(rows, keys):
    print("| method | seeds | " + " | ".join(keys) + " |")
    print("|---|---|" + "---|" * len(keys))
    for m, xs in rows.items():
        print(f"| {m} | {len(xs)} | " + " | ".join(ms([x[k] for x in xs]) for k in keys) + " |")


def t2():
    print("\n## T2 collapse ablation")
    rows = ssl_rows(("ijepa", "ijepa_noema", "ijepa_nosg", "ijepa_sigreg", "ijepa_vicreg"))
    table(rows, ("eff_rank", "linear", "linear_1pct", "mlp", "feat_std"))
    a = lambda m, k: np.mean([x[k] for x in rows.get(m, [])]) if m in rows else np.nan
    if "ijepa_nosg" in rows and "ijepa" in rows:
        print(f"H2a {verdict(a('ijepa_nosg', 'eff_rank') < 5 and a('ijepa', 'linear') - a('ijepa_nosg', 'linear') >= 0.20)}")
    if "ijepa" in rows:
        print(f"H2b {verdict(a('ijepa', 'eff_rank') > 10 and a('ijepa', 'linear') > 0.90)}")
    if "ijepa_sigreg" in rows:
        print(f"H2c {verdict(a('ijepa_sigreg', 'eff_rank') > 10 and abs(a('ijepa_sigreg', 'linear') - a('ijepa', 'linear')) <= 0.03)}")
    if "ijepa_noema" in rows:
        print(f"H2d (open): no-EMA rank {a('ijepa_noema', 'eff_rank'):.1f}, linear {a('ijepa_noema', 'linear'):.3f}")
    ref = ssl_rows(("lejepa_ref", "random_rerun", "random"))
    if "lejepa_ref" in ref and "random_rerun" in ref:
        print("\n### LeJEPA as the reference builds it (PROTOCOL amendment 3)")
        table(ref, ("eff_rank", "linear", "linear_1pct", "mlp", "feat_std", "pixel_r2", "sec_per_step"))
        by = lambda m: {x["seed"]: x["linear"] for x in ref[m]}
        le, ra = by("lejepa_ref"), by("random_rerun")
        seeds = sorted(set(le) & set(ra))               # amendment 4: compare on the same seeds
        b = lambda m, k: np.mean([x[k] for x in ref[m] if x["seed"] in seeds])
        print("per-seed linear probe, lejepa_ref vs random_rerun: "
              + ", ".join(f"s{s} {le[s]:.3f} vs {ra[s]:.3f}" for s in seeds))
        gap = b("lejepa_ref", "linear") - b("random_rerun", "linear")
        h2e = b("lejepa_ref", "eff_rank") > 10 and gap >= 0.03 and all(le[s] > ra[s] for s in seeds)
        print(f"H2e {verdict(h2e)} (seeds {seeds}: rank {b('lejepa_ref', 'eff_rank'):.1f}, "
              f"linear − random = {gap:+.3f})")
        if "ijepa" in rows:
            d = b("lejepa_ref", "linear") - a("ijepa", "linear")
            # amendment 3: "within 3 points of (A), i.e. >= 90.6%" -- a floor, not a band
            print(f"H2f {verdict(d >= -0.03)} (linear − I-JEPA = {d:+.3f})")


def t3():
    print("\n## T3 head-to-head")
    rows = ssl_rows(("ijepa", "mae", "vicreg", "lejepa", "random"))
    table(rows, ("linear", "linear_1pct", "mlp", "pixel_r2", "eff_rank", "sec_per_step"))
    a = lambda m, k: np.mean([x[k] for x in rows[m]])
    if "ijepa" in rows and "mae" in rows:
        g100 = a("ijepa", "linear") - a("mae", "linear")
        g1 = a("ijepa", "linear_1pct") - a("mae", "linear_1pct")
        gm = a("ijepa", "mlp") - a("mae", "mlp")
        print(f"H3a {verdict(g100 > 0)} (I-JEPA − MAE linear = {g100:+.3f})")
        print(f"H3b {verdict(a('mae', 'pixel_r2') > a('ijepa', 'pixel_r2'))} "
              f"(pixel R² MAE {a('mae', 'pixel_r2'):.3f} vs I-JEPA {a('ijepa', 'pixel_r2'):.3f})")
        print(f"H3c {verdict(g1 > g100)} (gap at 1% labels {g1:+.3f} vs all labels {g100:+.3f})")
        print(f"H3d {verdict(abs(gm) < abs(g100))} (gap under MLP probe {gm:+.3f} vs linear {g100:+.3f})")
        # not pre-registered: is the I-JEPA - MAE difference larger than seed noise? (paired by seed)
        from scipy.stats import ttest_rel
        by = lambda m: {x["seed"]: x for x in rows[m]}
        ij, ma = by("ijepa"), by("mae")
        common = sorted(set(ij) & set(ma))
        for k in ("linear", "linear_1pct", "mlp", "pixel_r2"):
            d = [ij[s][k] - ma[s][k] for s in common]
            p = ttest_rel([ij[s][k] for s in common], [ma[s][k] for s in common]).pvalue
            print(f"  paired I-JEPA − MAE {k}: per-seed {np.round(d, 3).tolist()}, paired t-test p = {p:.2f}")


def t4():
    print("\n## T4 planning")
    rows = [json.load(open(f)) for f in sorted(glob.glob(str(RESULTS / "t4" / "*.json")))
            if not f.endswith("_quick.json")]
    keys = ("all", "near<0.2", "mid0.2-0.5", "far>0.5", "plan_sec")
    print("| planner | distractor | seeds | " + " | ".join(keys) + " |")
    print("|---|---|---|" + "---|" * len(keys))
    agg = {}
    for kind in ("oracle", "random", "jepa", "pixel"):
        for d in (False, True):
            xs = [x for x in rows if x["kind"] == kind and x["distractor"] == d]
            if xs:
                agg[(kind, d)] = {k: np.mean([x[k] for x in xs if x[k] is not None]) for k in keys}
                print(f"| {kind} | {d} | {len(xs)} | " + " | ".join(
                    ms([x[k] for x in xs if x[k] is not None]) for k in keys) + " |")
    if ("pixel", False) in agg:
        p = agg[("pixel", False)]
        print(f"H4a {verdict(p['near<0.2'] - p['far>0.5'] >= 0.30)} (pixel near {p['near<0.2']:.2f}, far {p['far>0.5']:.2f})")
    if ("jepa", False) in agg and ("pixel", False) in agg:
        j, p = agg[("jepa", False)], agg[("pixel", False)]
        print(f"H4b {verdict(j['far>0.5'] - p['far>0.5'] >= 0.20)} (far: jepa {j['far>0.5']:.2f} vs pixel {p['far>0.5']:.2f})")
    if ("jepa", False) in agg and ("jepa", True) in agg:
        drop = agg[("jepa", False)]["all"] - agg[("jepa", True)]["all"]
        print(f"H4c {verdict(drop < 0.10)} (jepa success drop with distractor {drop:+.2f})")


if __name__ == "__main__":
    t1()
    t2()
    t3()
    t4()
