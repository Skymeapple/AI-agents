"""Build the cross-lab verification ledger (catalog/ledger.csv) from committed files only.

Usage: python -I tools/ledger.py            (run from research/gao-math-study/)

Inputs, all in this folder:
  catalog/openai_families.csv, catalog/deepmind_items.csv, catalog/anthropic_projects.csv
      classification by this study, and each lab's own formalization status (sourced);
  catalog/openai_challenges.csv          challenge -> family map (observed from the clone);
  verification/comparator_runs.csv       Comparator runs made in this study (observed);
  verification/rebuilds.csv              rebuilds with axiom audits made in this study (observed);
  verification/fidelity_reviews.csv      statements read in full in this study (observed);
  verification/bridges.csv               theorems relating two labs' statements (observed).

Verification levels (SYSTEM.md section 3 defines them):
  V0 claim only; V1 partial formal statement; V2 lab reports a complete formal proof;
  V3 rebuilt here, axioms audited; V4 Comparator accepted here; V5 statement read here and
  faithful; V6 related by a proved bridge to another formulation.
A level counts only if the levels below it hold, except that V3 is implied by V4. For an
openai/math family, V4 needs every Comparator challenge of the family accepted.
V0-V2 rest on the lab's own report; V3-V6 on runs and readings recorded in this folder.
"""
import collections
import csv
import os

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    path = os.path.join(HERE, rel)
    if not os.path.exists(path):
        return []
    with open(path, newline='', encoding='utf-8') as f:
        return list(csv.DictReader(f))


def lab_level(formal):
    return {'no': 0, 'partial': 1, 'yes': 2}.get(formal.strip().lower(), 0)


def main():
    items = {}
    for r in read('catalog/openai_families.csv'):
        items['openai-math:' + r['family']] = dict(lab='OpenAI', repo='openai/math', title=r['title'],
                                                  classification=r['classification'],
                                                  lab_level=lab_level(r['formalized']))
    for r in read('catalog/deepmind_items.csv'):
        items['deepmind:' + r['item_id']] = dict(lab='Google DeepMind', repo=r['item_id'].split('-')[0],
                                                title=r['title'], classification=r['classification'],
                                                lab_level=lab_level(r['lean']))
    for r in read('catalog/anthropic_projects.csv'):
        items['anthropic:' + r['item_id']] = dict(lab='Anthropic', repo='anthropics/formal-math',
                                                 title=r['title'], classification=r['classification'],
                                                 lab_level=2)
    for r in read('verification/comparator_runs.csv'):
        if r['item'].startswith('openai-math-challenge:') or 'negative-control' in r['item']:
            continue  # challenges roll up into their families; negative controls must be rejected
        if r['item'] not in items:  # ten-proofs and this study's own results are not in the catalogs
            items[r['item']] = dict(lab=r['lab'], repo=r['repo'], title=r['item'].split(':', 1)[1],
                                    classification='', lab_level=2)

    family_of = collections.defaultdict(set)
    n_challenges = collections.Counter()  # challenges per family: V4 needs all of them accepted
    for r in read('catalog/openai_challenges.csv'):
        for fam in filter(None, r['families'].split(';')):
            family_of['openai-math-challenge:' + r['challenge']].add('openai-math:' + fam)
            n_challenges['openai-math:' + fam] += 1

    def targets(item):
        return family_of.get(item, {item})

    rebuilt, cmp_ok, cmp_fail, cmp_kernels = set(), collections.Counter(), collections.Counter(), {}
    for r in read('verification/rebuilds.csv'):
        if r['result'] == 'ok':
            rebuilt.update(targets(r['item']))
    for r in read('verification/comparator_runs.csv'):
        if 'negative-control' in r['item']:
            continue
        for t in targets(r['item']):
            if r['result'] == 'accepted':
                cmp_ok[t] += 1
                cmp_kernels[t] = r['kernels']
            else:
                cmp_fail[t] += 1
    fidelity = {r['item']: r['verdict'] for r in read('verification/fidelity_reviews.csv')}
    bridged = {}
    for r in read('verification/bridges.csv'):
        for side in ('from_item', 'to_item'):
            bridged[r[side]] = r['theorem']

    rows = []
    for key, it in sorted(items.items()):
        level = it['lab_level']
        v3 = key in rebuilt or cmp_ok[key] > 0
        v4 = cmp_ok[key] >= max(1, n_challenges[key]) and cmp_fail[key] == 0
        v5 = fidelity.get(key, '').startswith('faithful')
        v6 = key in bridged
        if level == 2 and v3:
            level = 3
            if v4:
                level = 4
                if v5:
                    level = 5
                    if v6:
                        level = 6
        rows.append(dict(item=key, lab=it['lab'], repo=it['repo'], title=it['title'],
                         classification=it['classification'], level=f'V{level}',
                         lab_reported=f"V{it['lab_level']}",
                         comparator=(f"{cmp_ok[key]}/{max(1, n_challenges[key])} accepted ({cmp_kernels.get(key, '')})"
                                     if cmp_ok[key] else '') + (f'; {cmp_fail[key]} failed' if cmp_fail[key] else ''),
                         rebuilt='yes' if key in rebuilt else '',
                         fidelity=fidelity.get(key, ''), bridge=bridged.get(key, '')))
    out = os.path.join(HERE, 'catalog', 'ledger.csv')
    with open(out, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)

    print(f'{len(rows)} items written to catalog/ledger.csv\n')
    labs = sorted({r['lab'] for r in rows})
    levels = [f'V{i}' for i in range(7)]
    print('| lab | ' + ' | '.join(levels) + ' |')
    print('|---|' + '---|' * len(levels))
    for lab in labs:
        c = collections.Counter(r['level'] for r in rows if r['lab'] == lab)
        print(f'| {lab} | ' + ' | '.join(str(c[v]) for v in levels) + ' |')
    flagged = [r for r in rows if r['fidelity'] not in ('', 'faithful')]
    if flagged:
        print('\nStatements read here that are weaker than, or different from, the headline:')
        for r in flagged:
            print(f"  {r['item']}: {r['fidelity']}")


if __name__ == '__main__':
    main()
