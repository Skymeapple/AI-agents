"""Pilots behind research/question-ledger.md (run 1, 2026-12-26).

Usage:
    python research/question_ledger_pilots.py fetch DIR     # network: GitHub, Palomar registry
    python research/question_ledger_pilots.py analyse DIR   # offline, prints every pilot

`fetch` checks each source out at the commit the ledger cites, so `analyse`
reproduces the ledger's figures. The Palomar registry is not versioned by
commit: the script takes each entry's latest version, which can change. Proof
age is measured against AS_OF, the date of the run.

Needs git, curl and PyYAML. About 2.2 GB of disk, most of it two
repositories (one proof repository, and Lean Pool).

The Q1c Lean Pool pilot (2026-12-27) reads only the `lean-pool` checkout:
    python research/question_ledger_pilots.py leanpool DIR
fetches that one repository at its pinned commit if it is missing, prints
the pilot, then fetches the repository's history (no file contents) to see
who committed each cross-party import. `analyse DIR` prints the offline part
when the checkout is present.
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
    "lean-pool": ("Vilin97/lean-pool", "01db1d7049cf9668bda1e9e106875ee1278b43e6"),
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

def checkout(root: str, names=None) -> None:
    os.makedirs(root, exist_ok=True)
    for name, (slug, sha) in SOURCES.items():
        if names is not None and name not in names:
            continue
        dest = os.path.join(root, name)
        if os.path.isdir(os.path.join(dest, ".git")):
            continue
        subprocess.run(["git", "init", "-q", dest], check=True)
        subprocess.run(["git", "-C", dest, "fetch", "-q", "--depth", "1",
                        f"https://github.com/{slug}.git", sha], check=True)
        subprocess.run(["git", "-C", dest, "checkout", "-q", "FETCH_HEAD"], check=True)
        print("fetched", name)


def fetch(root: str) -> None:
    checkout(root)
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


# ------------------------------------------------- Q1c Lean Pool pilot

LEAN_IMPORT = re.compile(r"^\s*(?:public\s+)?(?:meta\s+)?import\s+(?:all\s+)?(\S+)", re.M)
BLOCK_COMMENT = re.compile(r"/-.*?-/", re.S)
# Author strings on Lean Pool cards that name an AI system or an organisation,
# not a person. Used only for the stricter party definition (secondary).
NON_PERSON = {"openai", "aristotle", "opencode agent sessions", "math inc.", "frenzymath", "qudeleap team"}
POOL_MAINTAINER = {"vasily ilin", "vilin97"}  # owner of Vilin97/lean-pool


def wilson(k: int, n: int, z: float = 1.959964) -> tuple[float, float]:
    p, d = k / n, 1 + z * z / n
    mid, half = (p + z * z / (2 * n)) / d, z * ((p * (1 - p) / n + z * z / (4 * n * n)) ** 0.5) / d
    return max(0.0, mid - half), min(1.0, mid + half)


def newcombe(k1: int, n1: int, k2: int, n2: int) -> tuple[float, float, float]:
    """Risk difference p1 - p2 with Newcombe's hybrid-score 95% interval."""
    p1, p2 = k1 / n1, k2 / n2
    (l1, u1), (l2, u2) = wilson(k1, n1), wilson(k2, n2)
    diff = p1 - p2
    return diff, diff - ((p1 - l1) ** 2 + (u2 - p2) ** 2) ** 0.5, diff + ((u1 - p1) ** 2 + (p2 - l2) ** 2) ** 0.5


def person_key(name: str) -> str:
    """First and last name token, lower case, accents kept: 'David Barros Hulak' and 'David Hulak' agree."""
    low = " ".join(str(name).lower().split())
    if low in NON_PERSON or low.endswith("contributors"):
        return low
    parts = low.replace(".", " ").split()
    return f"{parts[0]} {parts[-1]}" if len(parts) > 1 else low


def lean_pool_graph(root: str):
    """Cards and the project-level import graph. Returns (cards by dir, edges).

    edges maps (provider dir, consumer dir) to the list of (importing file,
    imported module); the provider is the project whose file is imported.
    """
    base = os.path.join(root, "lean-pool")
    with open(os.path.join(base, "LeanPool/projects.yml")) as fh:
        cards = {p["entry_module"].split(".")[1]: p for p in yaml.safe_load(fh)["projects"]}
    edges = collections.defaultdict(list)
    for proj in cards:
        files = [os.path.join(base, "LeanPool", proj + ".lean")]
        for folder, _, names in os.walk(os.path.join(base, "LeanPool", proj)):
            files += [os.path.join(folder, n) for n in names if n.endswith(".lean")]
        for path in files:
            if not os.path.exists(path):
                continue
            with open(path, errors="ignore") as fh:
                text = BLOCK_COMMENT.sub("", fh.read())
            for mod in LEAN_IMPORT.findall(text):
                parts = mod.split(".")
                if len(parts) > 1 and parts[0] == "LeanPool" and parts[1] in cards and parts[1] != proj:
                    edges[(parts[1], proj)].append((os.path.relpath(path, base), mod))
    return cards, edges


def party(card: dict, strict: bool = False) -> set:
    names = {person_key(a) for a in list(card["authors"]) + list(card.get("contributors", []))}
    owner = (card["source"].get("github_repo") or "").split("/")[0].lower()
    if owner:
        names.add("gh:" + owner)
    if strict:
        names = {n for n in names if n not in NON_PERSON and not n.endswith("contributors") and n != "gh:openai"}
    return names


def lean_pool(root: str) -> None:
    print("== Q1c: Lean Pool projects built on by another party (file-level imports)")
    print("corpus: Vilin97/lean-pool at", SOURCES["lean-pool"][1])
    cards, edges = lean_pool_graph(root)
    prov = {d: c["provenance"] for d, c in cards.items()}
    print("projects:", len(cards), dict(collections.Counter(prov.values())),
          "; project-to-project import edges:", len(edges))

    def outcomes(strict=False, drop_maintainer=False, skip_entry=False):
        """dir -> (reused by anyone, reused by another party)."""
        P = {d: party(c, strict) for d, c in cards.items()}
        out = {d: [False, False] for d in cards}
        for (a, b), sites in edges.items():
            if skip_entry and all(f.count("/") == 1 or f.endswith("/Imports.lean") for f, _ in sites):
                continue
            if drop_maintainer and (P[b] & {person_key(m) for m in POOL_MAINTAINER} or "gh:vilin97" in P[b]):
                continue
            out[a][0] = True
            if not (P[a] & P[b]):
                out[a][1] = True
        return out

    def contrast(label, out, keep=lambda d: True):
        k, n, own = {}, {}, {}
        for g in ("human", "AI", "mix"):
            group = [d for d in cards if prov[d] == g and keep(d)]
            n[g], k[g] = len(group), sum(out[d][1] for d in group)
            own[g] = (sum(out[d][0] and not out[d][1] for d in group), sum(out[d][0] for d in group))
        diff, lo, hi = newcombe(k["human"], n["human"], k["AI"], n["AI"])
        p = fisher(k["human"], n["human"] - k["human"], k["AI"], n["AI"] - k["AI"])
        print(f"{label}: built on by another party: human {k['human']}/{n['human']}, AI {k['AI']}/{n['AI']}, "
              f"mix {k['mix']}/{n['mix']}; risk difference human-AI {100 * diff:+.1f} points "
              f"(95% {100 * lo:+.1f} to {100 * hi:+.1f}), Fisher p = {p:.2f}")
        print(f"{' ' * len(label)}  reused only inside own party / reused at all: human {own['human'][0]}/{own['human'][1]}, "
              f"AI {own['AI'][0]}/{own['AI'][1]}, mix {own['mix'][0]}/{own['mix'][1]}")
        return k, n

    primary = outcomes()
    any_reuse = sum(v[0] for v in primary.values())
    print(f"positive control (b): imported by some other project: {any_reuse}/{len(cards)} "
          f"({100 * any_reuse / len(cards):.1f}%; bar 5%)")
    kurosh = ("FiniteGraphFundamentalGroup", "Kurosh") in edges
    pfr = sorted(a for (a, b) in edges if b == "PFR")
    print(f"positive control (a): Kurosh imports FiniteGraphFundamentalGroup: {kurosh}; PFR imports: {pfr or 'no other project'}")
    k, n = contrast("primary", primary)
    print(f"events for the minimum-size rule (human + AI built on by another party): {k['human'] + k['AI']} (minimum 10); "
          f"smallest group {min(n['human'], n['AI'])} (minimum 30)")
    contrast("secondary, strict party (AI systems and organisations dropped)", outcomes(strict=True))
    contrast("secondary, edges into the maintainer's projects dropped", outcomes(drop_maintainer=True))
    contrast("secondary, edges made only by entry or Imports index files dropped", outcomes(skip_entry=True))
    size = {}
    for d in cards:
        size[d] = sum(n_.endswith(".lean") for _, _, names in
                      os.walk(os.path.join(root, "lean-pool", "LeanPool", d)) for n_ in names)
    median = sorted(size.values())[len(size) // 2]
    contrast(f"secondary, projects with at least {median} files", primary, lambda d: size[d] >= median)
    contrast(f"secondary, projects with fewer than {median} files", primary, lambda d: size[d] < median)

    print("every project-to-project edge (provider <- consumer; C = another party, S = same party):")
    P = {d: party(c) for d, c in cards.items()}
    for (a, b), sites in sorted(edges.items()):
        kind = "S" if P[a] & P[b] else "C"
        print(f"  {kind} {a} [{prov[a]}] <- {b} [{prov[b]}], {len(sites)} import lines, e.g. {sites[0][0]}")


def lean_pool_history(root: str) -> None:
    """Who committed the first import line behind each cross-party edge.

    Needs the network: a history-only clone (no file contents) in
    DIR/lean-pool-history; git then fetches the few blobs `log -S` needs.
    """
    print("== Q1c: who introduced each cross-party import (commit author, pinned history)")
    slug, sha = SOURCES["lean-pool"]
    hist = os.path.join(root, "lean-pool-history")
    if not os.path.isdir(hist):
        subprocess.run(["git", "clone", "-q", "--filter=blob:none", "--no-checkout", "--single-branch",
                        f"https://github.com/{slug}.git", hist], check=True)
    cards, edges = lean_pool_graph(root)
    P = {d: party(c) for d, c in cards.items()}
    tally = collections.Counter()
    for (a, b) in sorted(edges):
        if P[a] & P[b]:
            continue
        out = subprocess.run(["git", "-C", hist, "log", sha, "--reverse", f"-Simport LeanPool.{a}.",
                              "--format=%h | %an | %cs | %s", "--", f"LeanPool/{b}", f"LeanPool/{b}.lean"],
                             capture_output=True, text=True).stdout.splitlines()
        first = out[0] if out else "not found"
        author = first.split(" | ")[1] if out else ""
        # Commit names can be shorter than card names ("Juan Pablo Traverso" for
        # "Juan Pablo Traverso Gianini"): match when one name's words contain the other's.
        words = set(author.lower().split())
        by_consumer = bool(words) and any(
            words <= set(str(n).lower().split()) or set(str(n).lower().split()) <= words
            for n in list(cards[b]["authors"]) + list(cards[b].get("contributors", [])))
        tally["consumer's own party" if by_consumer else "someone else (archive maintainer or agent)"] += 1
        print(f"  {a} [{cards[a]['provenance']}] <- {b}: {first}")
    print("import line first committed by:", dict(tally))


def main(argv: list[str]) -> int:
    if len(argv) != 3 or argv[1] not in ("fetch", "analyse", "leanpool"):
        print(__doc__)
        return 2
    if argv[1] == "fetch":
        fetch(argv[2])
    elif argv[1] == "leanpool":
        checkout(argv[2], names=("lean-pool",))
        lean_pool(argv[2])
        lean_pool_history(argv[2])
    else:
        for pilot in (backlog, prize, repo_reuse, registry_reuse, census):
            pilot(argv[2])
        if os.path.isdir(os.path.join(argv[2], "lean-pool")):
            lean_pool(argv[2])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
