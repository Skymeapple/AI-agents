"""Tabulate every Comparator challenge in a clone of openai/math.

Usage: python -I tools/openai_challenges.py <openai_math clone> catalog/openai_challenges.csv

For each ComparatorChallenges/*.json it records the family that lists it in lean/docs/NNN.md,
the size of the trusted statement (non-Mathlib code transitively imported by the challenge
module), the size of the proof closure (OAI modules imported by challenge and solution),
whether nanoda is enabled, and any packages beyond Mathlib the closure needs. Every figure is
observed from the clone; nothing is estimated.
"""
import csv
import glob
import json
import os
import re
import sys

LIB = ('Mathlib', 'Batteries', 'Aesop', 'Qq', 'Lean', 'Std', 'Init', 'ProofWidgets',
       'Plausible', 'ImportGraph', 'LeanSearchClient')
IMPORT = re.compile(r"^\s*(?:public\s+)?(?:meta\s+)?import\s+(?:all\s+)?([\w.«»'\-]+)", re.M)
DEF = re.compile(r'^\s*(?:@\[[^\]]*\]\s*)?(?:private |protected |noncomputable |partial |unsafe )*'
                 r'(?:def|structure|inductive|abbrev|class|instance)\b', re.M)


def closure(root, mods):
    seen, stack = set(), list(mods)
    lines = defs = 0
    ext = set()
    while stack:
        m = stack.pop()
        if m in seen:
            continue
        seen.add(m)
        if m.split('.')[0] in LIB:
            continue
        path = os.path.join(root, m.replace('.', '/') + '.lean')
        if not os.path.exists(path):
            ext.add(m.split('.')[0])
            continue
        text = open(path, encoding='utf-8', errors='ignore').read()
        lines += len(text.splitlines())
        defs += len(DEF.findall(text))
        stack += IMPORT.findall(text)
    return lines, defs, sorted(ext)


def main(clone, out):
    root = os.path.join(clone, 'lean')
    family = {}
    for doc in glob.glob(os.path.join(root, 'docs', '*.md')):
        fam = os.path.basename(doc)[:-3]
        for name in re.findall(r'ComparatorChallenges/(\w+)\.lean', open(doc, encoding='utf-8').read()):
            family.setdefault(name, set()).add(fam)
    rows = []
    for cfg in sorted(glob.glob(os.path.join(root, 'ComparatorChallenges', '*.json'))):
        name = os.path.basename(cfg)[:-5]
        c = json.load(open(cfg))
        t_lines, t_defs, _ = closure(root, [c['challenge_module']])
        p_lines, _, ext = closure(root, [c['challenge_module'], c['solution_module']])
        rows.append({
            'challenge': name,
            'families': ';'.join(sorted(family.get(name, []))),
            'trusted_lines': t_lines,
            'trusted_defs': t_defs,
            'proof_closure_lines': p_lines,
            'n_theorems': len(c['theorem_names']),
            'n_definition_holes': len(c.get('definition_names', [])),
            'nanoda_enabled': bool(c.get('enable_nanoda', False)),
            'non_mathlib_deps': ';'.join(ext),
        })
    with open(out, 'w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    print(f'{len(rows)} challenges written to {out}')


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
