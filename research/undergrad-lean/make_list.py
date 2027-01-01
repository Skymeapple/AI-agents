"""List the entries of Mathlib's undergraduate list that name no Lean declaration.

Ids are positions in that order, so they are stable for source_undergrad.yaml.
"""
from pathlib import Path

import yaml


def missing():
    out = []

    def walk(x, path):
        if isinstance(x, dict):
            for k, v in x.items():
                walk(v, path + [k])
        elif not x or str(x).startswith("http"):
            out.append((len(out) + 1, " > ".join(path)))

    walk(yaml.safe_load(Path(__file__).with_name("source_undergrad.yaml").read_text(encoding="utf-8")), [])
    return out


if __name__ == "__main__":
    for i, p in missing():
        print(i, p)
