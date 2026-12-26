"""Pilots behind research/question-ledger.md (run 1, 2026-12-26).

Usage:
    python research/question_ledger_pilots.py fetch DIR     # network: GitHub, Palomar registry
    python research/question_ledger_pilots.py analyse DIR   # offline, prints every pilot

`fetch` checks each source out at the commit the ledger cites, so `analyse`
reproduces the ledger's figures. The Palomar registry is not versioned by
commit: the script takes each entry's latest version, which can change. Proof
age is measured against AS_OF, the date of the run.

Needs git, curl and PyYAML. About 1.5 GB of disk, most of it one proof
repository.
"""
from __future__ import annotations

import collections
import csv
import datetime as dt
import glob
import json
import os
import re
import subprocess
import sys
import tomllib
from math import comb

import yaml

AS_OF = dt.date(2026, 12, 26)

SOURCES = {
    "erdosproblems": ("teorth/erdosproblems", "73d784cdcf6437a9f6964dbc903fcf424934d425"),
    "erdosproblems.wiki": ("teorth/erdosproblems.wiki", "c8ad4309d20120c67cb97faa86daa1443acee018"),
    "formal-conjectures": ("google-deepmind/formal-conjectures", "685248b9d6c7d694d8f07fa39723ebd7d4c32768"),
    "lean-census": ("project-numina/lean-census", "a5052ee6d00b74289874b0a3a150fa66d34aefe1"),
    "proofs_plby_lean-proofs": ("plby/lean-proofs", "8822f7ddef30fadbd92e1c6ab4ed897af356af5e"),
    "proofs_Jayyhk_erdos-lean": ("Jayyhk/erdos-lean", "5f4b1c5304e765fcad455b6dd15017464072ac88"),
    "proofs_williamjblair_lean-proofs": ("williamjblair/lean-proofs", "f297d710018270c66b296082766334974260bcbc"),
    "proofs_anatoliiohorodnyk_lean-fc-proofs": ("anatoliiohorodnyk/lean-fc-proofs", "576b09bf78a0acb0668689af96b900c3abc8e948"),
    "proofs_linrock_math-proofs": ("linrock/math-proofs", "994b4c04dc4cf77c4b27364e27f179622104c681"),
    "proofs_Woett_Lean-files": ("Woett/Lean-files", "64f0ff5a89f7e1deaff80f2af07d42e1649cd569"),
}
REGISTRY = "https://data.palomar-registry.org"
SOLVED = ("proved", "disproved", "solved")
ERDOS_NUM = re.compile(r"[Ee]rd[oő]s[_\-]?(?:[Pp]roblem[_\-]?)?0*(\d{1,4})(?!\d)")
IMPORT = re.compile(r"^\s*(?:public\s+)?import\s+(\S+)", re.M)


def norm_repo(url: str | None) -> str:
    return (url or "").lower().replace("https://github.com/", "").removesuffix(".git").rstrip("/")


def fisher(a: int, b: int, c: int, d: int) -> float:
    """Two-sided Fisher exact p for the table [[a, b], [c, d]]."""
    n, r, k = a + b + c + d, a + b, a + c
    prob = lambda x: comb(k, x) * comb(n - k, r - x) / comb(n, r)
    p0 = prob(a)
    return sum(prob(x) for x in range(max(0, r - (n - k)), min(r, k) + 1) if prob(x) <= p0 + 1e-12)


def curl(url: str, dest: str | None = None) -> str | None:
    cmd = ["curl", "-s", "-f", "--retry", "2", "--max-time", "40", url]
    out = subprocess.run(cmd, capture_output=True, text=True)
    if out.returncode != 0:
        return None
    if dest:
        with open(dest, "w") as fh:
            fh.write(out.stdout)
    return out.stdout


# ---------------------------------------------------------------- fetch

def fetch(root: str) -> None:
    os.makedirs(root, exist_ok=True)
    for name, (slug, sha) in SOURCES.items():
        dest = os.path.join(root, name)
        if os.path.isdir(os.path.join(dest, ".git")):
            continue
        subprocess.run(["git", "init", "-q", dest], check=True)
        subprocess.run(["git", "-C", dest, "fetch", "-q", "--depth", "1",
                        f"https://github.com/{slug}.git", sha], check=True)
        subprocess.run(["git", "-C", dest, "checkout", "-q", "FETCH_HEAD"], check=True)
        print("fetched", name)

    for sub in ("palomar/v", "palomar/e", "census"):
        os.makedirs(os.path.join(root, sub), exist_ok=True)
    ids = sorted(registry_ids(root))
    for i in ids:
        vpath = os.path.join(root, "palomar/v", f"{i}.json")
        epath = os.path.join(root, "palomar/e", f"{i}.json")
        if os.path.exists(epath):
            continue
        text = curl(f"{REGISTRY}/versions/{i}.json", vpath)
        if not text:
            continue
        latest = max(json.loads(text)["entries"], key=lambda e: e["version"])
        curl(f"{REGISTRY}/{latest['path']}", epath)
    print("registry entries", len(glob.glob(os.path.join(root, "palomar/e/*.json"))), "of", len(ids))

    for slug, (_, _, rev) in census_libraries(root).items():
        dest = os.path.join(root, "census", slug.replace("/", "__") + ".json")
        if not os.path.exists(dest):
            curl(f"https://raw.githubusercontent.com/{slug}/{rev}/lake-manifest.json", dest)
    print("census manifests", len(glob.glob(os.path.join(root, "census/*.json"))))


# ---------------------------------------------------------------- loaders

def problems(root: str) -> dict:
    with open(os.path.join(root, "erdosproblems/data/problems.yaml")) as fh:
        return {p["number"]: p for p in yaml.safe_load(fh)}


def digested(p: dict) -> bool:
    return p["informal_status"]["state"] in SOLVED


def has_prize(p: dict) -> bool:
    return p.get("prize", "no") != "no"


def registry_ids(root: str) -> dict:
    """Registry id -> Erdős problem numbers, from the formal statement files."""
    out = collections.defaultdict(set)
    for f in glob.glob(os.path.join(root, "formal-conjectures/FormalConjectures/ErdosProblems/*.lean")):
        number = re.sub(r"\D", "", os.path.basename(f).split(".")[0])
        with open(f) as fh:
            for i in re.findall(r"PALOMAR-[0-9-]+", fh.read()):
                out[i.rstrip("-")].add(number)
    return out


def census_libraries(root: str) -> dict:
    with open(os.path.join(root, "lean-census/corpora.toml"), "rb") as fh:
        corpora = tomllib.load(fh)["corpora"]
    return {norm_repo(v["repo"]): (v["title"], v["provenance"], v["rev"])
            for k, v in corpora.items() if k != "mathlib-archive"}


# ---------------------------------------------------------------- pilots

def backlog(root: str) -> None:
    print("== Q1: backlog of Lean-checked solutions to problems still open to humans")
    P = problems(root)
    ol = [p for p in P.values()
          if p["informal_status"]["state"] == "open" and p["formal_status"]["state"] == "Lean"]
    ages = sorted((AS_OF - dt.date.fromisoformat(p["formal_status"]["last_update"])).days for p in ol)
    print(f"open (Lean): {len(ol)}; median age {ages[len(ages) // 2]} days; under 60 days: {sum(a < 60 for a in ages)}")
    last = {}
    with open(os.path.join(root, "erdosproblems/data/statistics_history.csv")) as fh:
        for r in csv.DictReader(fh):
            last[r["date"][:7]] = (r["total_solved"], r["lean_solved"])
    for month in ("2026-10", "2026-12"):
        print(f"end of {month}: solved {last[month][0]}, Lean-checked {last[month][1]}")
    lean_solved = sum(1 for p in P.values() if digested(p) and p["formal_status"]["state"] == "Lean")
    print("Lean-checked and already solved by people:", lean_solved)


def prize(root: str) -> None:
    print("== Q3: AI-alone full solutions, prize against non-prize problems")
    P = problems(root)
    wiki = glob.glob(os.path.join(root, "erdosproblems.wiki/AI-contributions-to-Erd*problems.md"))[0]
    with open(wiki) as fh:
        sections = re.split(r"\n### ", fh.read())
    full = {}
    for s in sections:
        m = re.match(r"(1\([a-d]\))", s)
        if m:
            full[m.group(1)] = {x.group(1) for line in s.splitlines() if "🟢" in line
                                for x in [re.match(r"\| \[\[(\d+)\]\]", line)] if x}
    was_open = [p for p in P.values() if not digested(p)
                or p["informal_status"].get("last_update", "2025-08-31") > "2025-10-01"]
    for label, group in (("1(a)", full["1(a)"]), ("1(a)-1(d)", set().union(*full.values()))):
        a = sum(has_prize(p) and p["number"] in group for p in was_open)
        b = sum(has_prize(p) for p in was_open)
        c = sum(not has_prize(p) and p["number"] in group for p in was_open)
        d = sum(not has_prize(p) for p in was_open)
        print(f"{label}: prize {a}/{b}, non-prize {c}/{d}, ratio {(a / b) / (c / d):.2f}")


def repo_reuse(root: str) -> None:
    print("== Q1b: one problem's proof importing another's, by repository")
    P = problems(root)

    def scan(base: str):
        used, units = collections.defaultdict(set), set()
        for folder, _, files in os.walk(base):
            if "/.git" in folder or ".lake" in folder:
                continue
            for f in files:
                if not f.endswith(".lean"):
                    continue
                path = os.path.join(folder, f)
                nums = ERDOS_NUM.findall(path[len(base) + 1:])
                if not nums:
                    continue
                src = nums[0]
                units.add(src)
                with open(path, errors="ignore") as fh:
                    for mod in IMPORT.findall(fh.read()):
                        for target in ERDOS_NUM.findall(mod):
                            if target != src:
                                used[target].add(src)
        return used, units

    for repo in sorted(d for d in os.listdir(root) if d.startswith("proofs_")):
        used, units = scan(os.path.join(root, repo))
        print(f"{repo}: {len(units)} problems, {len(set(used) & units)} imported by another problem's proof")

    used, units = scan(os.path.join(root, "proofs_plby_lean-proofs/src/latest"))
    lean = [n for n in units if n in P and P[n]["formal_status"]["state"] == "Lean"
            and "last_update" in P[n]["formal_status"]]
    age = lambda n: (AS_OF - dt.date.fromisoformat(P[n]["formal_status"]["last_update"])).days
    for label, keep in (("all ages", lambda n: True), ("under 60 days", lambda n: age(n) < 60)):
        dg = [n for n in lean if digested(P[n]) and keep(n)]
        un = [n for n in lean if not digested(P[n]) and keep(n)]
        a, c = sum(n in used for n in dg), sum(n in used for n in un)
        print(f"plby src/latest, {label}: digested {a}/{len(dg)}, undigested {c}/{len(un)}, "
              f"Fisher p = {fisher(a, len(dg) - a, c, len(un) - c):.2f}")


def registry_reuse(root: str) -> None:
    print("== Q1b: registry entries depended on or built on by another entry")
    P, id2p = problems(root), registry_ids(root)
    entries = {}
    for f in glob.glob(os.path.join(root, "palomar/e/*.json")):
        with open(f) as fh:
            d = json.load(fh)
        entries[d["id"]] = d
    # An entry preserves its own repository together with its dependencies; its
    # own is the one it does not list as a dependency. Titles are free text and
    # cannot be used for this. Several entries can share one repository.
    own, builds_on = {}, collections.Counter()
    for i, d in entries.items():
        listed = {norm_repo(x.get("repository")) for x in d.get("formalization", {}).get("project_dependencies", [])}
        mine = [norm_repo(r.get("source_repository")) for r in d.get("preservation", {}).get("repositories", [])]
        mine = [r for r in mine if r and r not in listed]
        if len(mine) == 1:
            own[i] = mine[0]
    by_id = {i: own[i] for i in own}
    users = collections.defaultdict(set)  # repository -> repositories that use it
    for i, d in entries.items():
        if i not in own:
            continue
        deps = {norm_repo(x.get("repository")) for x in d.get("formalization", {}).get("project_dependencies", [])}
        for x in d.get("provenance", {}).get("related_formalizations", []):
            if x.get("relationship") != "builds-on":
                continue
            ident = x.get("identifier") or ""
            builds_on["formal-conjectures" if "formal-conjectures" in ident.lower() else "other"] += 1
            m = re.match(r"https?://github\.com/([^/]+/[^/#?]+)", ident)
            if m:
                deps.add(norm_repo(m.group(1)))
            m = re.search(r"PALOMAR-[0-9-]+", ident)
            if m and m.group(0) in by_id:
                deps.add(by_id[m.group(0)])
        for r in deps:
            if r != own[i]:
                users[r].add(own[i])
    org = lambda repo: repo.split("/")[0]
    reused = lambda i: bool(users.get(own[i]))
    cross = lambda i: any(org(u) != org(own[i]) for u in users.get(own[i], ()))
    rows = [(i, all(digested(P[n]) for n in ps)) for i in own
            for ps in [[n for n in id2p.get(i, ()) if n in P]] if ps]
    print(f"entries {len(entries)}; own repository identified: {len(own)}; distinct repositories: {len(set(own.values()))}")
    table = []
    for label, flag in (("digested", True), ("not digested", False)):
        group = [i for i, d in rows if d is flag]
        k = sum(map(cross, group))
        table += [k, len(group) - k]
        print(f"{label}: {sum(map(reused, group))}/{len(group)} in a repository another entry's repository uses; "
              f"{k}/{len(group)} used by another owner")
    print(f"used by another owner, digested against not: Fisher p = {fisher(*table):.2f}")
    print("builds-on targets:", dict(builds_on))


def census(root: str) -> None:
    print("== Q1c: census libraries required by another library in the set")
    libs = census_libraries(root)
    org = lambda slug: slug.split("/")[0]
    used = collections.defaultdict(set)
    for slug in libs:
        with open(os.path.join(root, "census", slug.replace("/", "__") + ".json")) as fh:
            for pkg in json.load(fh).get("packages", []):
                target = norm_repo(pkg.get("url"))
                if target in libs and target != slug:
                    used[target].add(slug)
    counts = {}
    for prov in ("human", "ai"):
        group = [s for s in libs if libs[s][1] == prov]
        any_ = sum(s in used for s in group)
        cross = sum(any(org(u) != org(s) for u in used.get(s, ())) for s in group)
        counts[prov] = (cross, len(group))
        print(f"{prov}: {any_}/{len(group)} required by another library; {cross}/{len(group)} by another organisation")
    (a, n1), (c, n2) = counts["human"], counts["ai"]
    print(f"cross-organisation, human against AI: Fisher p = {fisher(a, n1 - a, c, n2 - c):.4f}")


def main(argv: list[str]) -> int:
    if len(argv) != 3 or argv[1] not in ("fetch", "analyse"):
        print(__doc__)
        return 2
    if argv[1] == "fetch":
        fetch(argv[2])
    else:
        for pilot in (backlog, prize, repo_reuse, registry_reuse, census):
            pilot(argv[2])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
